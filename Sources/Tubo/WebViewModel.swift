import AppKit
import Combine
import WebKit

/// Seções nativas da barra lateral. Só o que é "meu": nada de Início, Em alta, Shorts.
enum Section: String, CaseIterable, Identifiable, Hashable {
    case subscriptions
    case watchLater
    case history
    case playlists

    var id: String { rawValue }

    var title: String {
        switch self {
        case .subscriptions: return "Inscrições"
        case .watchLater: return "Assistir mais tarde"
        case .history: return "Histórico"
        case .playlists: return "Playlists"
        }
    }

    var icon: String {
        switch self {
        case .subscriptions: return "rectangle.stack"
        case .watchLater: return "clock"
        case .history: return "clock.arrow.circlepath"
        case .playlists: return "music.note.list"
        }
    }

    var url: URL {
        switch self {
        case .subscriptions: return URL(string: "https://www.youtube.com/feed/subscriptions")!
        case .watchLater: return URL(string: "https://www.youtube.com/playlist?list=WL")!
        case .history: return URL(string: "https://www.youtube.com/feed/history")!
        case .playlists: return URL(string: "https://www.youtube.com/feed/playlists")!
        }
    }

    /// Verdadeiro se a URL dada é a página desta seção.
    func matches(_ other: URL?) -> Bool {
        guard let other, let host = other.host, host.hasSuffix("youtube.com") else { return false }
        guard other.path == url.path else { return false }
        if self == .watchLater {
            let comps = URLComponents(url: other, resolvingAgainstBaseURL: false)
            return comps?.queryItems?.first(where: { $0.name == "list" })?.value == "WL"
        }
        return true
    }

    static func matching(_ url: URL?) -> Section? {
        allCases.first { $0.matches(url) }
    }
}

@MainActor
final class WebViewModel: NSObject, ObservableObject {
    @Published var selection: SidebarItem? = .section(.subscriptions)
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var pageTitle = ""
    @Published var currentURL: URL?
    /// Otimista até a página reportar; evita o botão "Entrar" piscar pra quem já está logado.
    @Published var isSignedIn = true

    @Published var showComments: Bool = UserDefaults.standard.bool(forKey: "showComments") {
        didSet {
            UserDefaults.standard.set(showComments, forKey: "showComments")
            applySettings()
        }
    }

    /// Modo teatro: esconde a barra lateral e põe o player do YouTube na largura toda.
    @Published var theater: Bool = UserDefaults.standard.bool(forKey: "theater") {
        didSet {
            guard theater != oldValue else { return }
            UserDefaults.standard.set(theater, forKey: "theater")
            applySettings()
        }
    }

    @Published var searchText = ""
    /// Incrementado pelo ⌘F; a ContentView observa e foca o campo de busca.
    @Published private(set) var searchFocusRequest = 0

    @Published private(set) var queue: [QueueItem] = QueueStore.load() {
        didSet {
            QueueStore.save(queue)
            applySettings()
            syncSelection()
        }
    }

    /// Vídeo aberto agora (só na página /watch), com título e canal vindos do player.
    @Published private(set) var nowPlaying: QueueItem?

    var currentVideoID: String? {
        guard let url = currentURL, url.path == "/watch",
              let id = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "v" })?.value,
              QueueItem.isValidID(id)
        else { return nil }
        return id
    }

    let webView: WKWebView
    private let contentController = WKUserContentController()
    private var observers: [NSKeyValueObservation] = []

    override init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // cookies persistem entre aberturas: login fica salvo
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.isElementFullscreenEnabled = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        // O Google recusa login em "navegadores embutidos" sem a assinatura do Safari no UA.
        config.applicationNameForUserAgent = "Version/17.5 Safari/605.1.15"
        config.userContentController = contentController

        webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        contentController.add(ScriptMessageProxy(target: self), name: "tubo")
        installUserScripts()
        installContentBlocker()

        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsMagnification = false
        webView.setValue(false, forKey: "drawsBackground")

        observers = [
            webView.observe(\.canGoBack, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.canGoBack = wv.canGoBack }
            },
            webView.observe(\.canGoForward, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.canGoForward = wv.canGoForward }
            },
            webView.observe(\.isLoading, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.isLoading = wv.isLoading }
            },
            webView.observe(\.title, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.pageTitle = Self.cleanTitle(wv.title) }
            },
            webView.observe(\.url, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.urlDidChange(wv.url) }
            },
        ]

        load(Section.subscriptions.url)
    }

    // MARK: - Navegação

    func load(_ url: URL) {
        webView.load(URLRequest(url: url))
    }

    /// Chamado pela barra lateral e pelos atalhos. Não recarrega se já está lá.
    func select(_ item: SidebarItem) {
        selection = item
        switch item {
        case .section(let section):
            searchText = ""
            if !section.matches(webView.url) { load(section.url) }
        case .queued(let id):
            if currentVideoID != id, let video = queue.first(where: { $0.id == id }) {
                load(video.watchURL)
            }
        }
    }

    func select(_ section: Section) { select(.section(section)) }

    // MARK: - Busca

    func search() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        var comps = URLComponents(string: "https://www.youtube.com/results")!
        comps.queryItems = [.init(name: "search_query", value: query)]
        if let url = comps.url { load(url) }
    }

    func focusSearch() { searchFocusRequest += 1 }

    // MARK: - Fila

    func isQueued(_ id: String) -> Bool { queue.contains { $0.id == id } }

    func toggleQueue(_ item: QueueItem) {
        if let index = queue.firstIndex(where: { $0.id == item.id }) {
            queue.remove(at: index)
        } else {
            queue.append(item)
        }
    }

    /// Botão da toolbar / ⌘E na página de um vídeo.
    func toggleCurrentInQueue() {
        guard let id = currentVideoID else { return }
        let item = nowPlaying?.id == id
            ? nowPlaying!
            : QueueItem(id: id, title: pageTitle, channel: "", duration: "")
        toggleQueue(item)
    }

    func removeFromQueue(_ id: String) {
        queue.removeAll { $0.id == id }
    }

    func moveQueue(from source: IndexSet, to destination: Int) {
        queue.move(fromOffsets: source, toOffset: destination)
    }

    func moveToTop(_ id: String) {
        guard let index = queue.firstIndex(where: { $0.id == id }), index > 0 else { return }
        queue.move(fromOffsets: [index], toOffset: 0)
    }

    func clearQueue() { queue.removeAll() }

    func play(_ item: QueueItem) { select(.queued(item.id)) }

    func playQueue() {
        if let first = queue.first { play(first) }
    }

    /// Próximo depois do vídeo atual; se o atual não está na fila, o primeiro.
    var nextInQueue: QueueItem? {
        guard let id = currentVideoID, let index = queue.firstIndex(where: { $0.id == id }) else {
            return queue.first
        }
        return index + 1 < queue.count ? queue[index + 1] : nil
    }

    func playNext() {
        if let next = nextInQueue { play(next) }
    }

    private func videoEnded(_ id: String) {
        guard let index = queue.firstIndex(where: { $0.id == id }), index + 1 < queue.count else { return }
        let next = queue[index + 1]
        // Pequena pausa pra não parecer um corte seco.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self, self.currentVideoID == id else { return } // o usuário já saiu do vídeo
            self.play(next)
        }
    }

    /// Mantém título/canal da fila atualizados com o que o player informa.
    private func updateNowPlaying(id: String, title: String, channel: String) {
        guard currentVideoID == id else { return }
        nowPlaying = QueueItem(id: id, title: title, channel: channel, duration: nowPlaying?.id == id ? nowPlaying!.duration : "")
        guard let index = queue.firstIndex(where: { $0.id == id }) else { return }
        var item = queue[index]
        if !title.isEmpty { item.title = title }
        if !channel.isEmpty { item.channel = channel }
        if item != queue[index] { queue[index] = item }
    }

    func goBack() { webView.goBack() }
    func goForward() { webView.goForward() }
    func reload() { webView.reload() }

    func openInBrowser() {
        if let url = webView.url { NSWorkspace.shared.open(url) }
    }

    func signIn() {
        var comps = URLComponents(string: "https://accounts.google.com/ServiceLogin")!
        comps.queryItems = [
            .init(name: "service", value: "youtube"),
            .init(name: "uilel", value: "3"),
            .init(name: "passive", value: "true"),
            .init(name: "hl", value: "pt-BR"),
            .init(name: "continue", value: "https://www.youtube.com/signin?action_handle_signin=true&app=desktop&next=%2Ffeed%2Fsubscriptions"),
        ]
        load(comps.url!)
    }

    func signOut() {
        load(URL(string: "https://www.youtube.com/logout")!)
    }

    private func urlDidChange(_ url: URL?) {
        currentURL = url
        if nowPlaying?.id != currentVideoID { nowPlaying = nil }
        // Na página de resultados, o campo de busca mostra o termo buscado.
        if let url, url.path == "/results",
           let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?.first(where: { $0.name == "search_query" })?.value {
            if searchText != query { searchText = query }
        }
        syncSelection()
    }

    /// Seleção da barra lateral segue a página: seção, vídeo da fila ou nada.
    private func syncSelection() {
        let match: SidebarItem?
        if let section = Section.matching(currentURL) {
            match = .section(section)
        } else if let id = currentVideoID, isQueued(id) {
            match = .queued(id)
        } else {
            match = nil
        }
        if match != selection { selection = match }
    }

    private static func cleanTitle(_ raw: String?) -> String {
        guard var t = raw, !t.isEmpty else { return "" }
        if t.hasSuffix(" - YouTube") { t.removeLast(" - YouTube".count) }
        if t == "YouTube" { return "" }
        return t
    }

    // MARK: - Injeção

    /// Estado que a página precisa conhecer (ver `settings()` em shared/tubo.js).
    private func settingsScript() -> String {
        let payload: [String: Any] = [
            "showComments": showComments,
            "queue": true,
            "queueIds": queue.map(\.id),
            "theater": theater,
        ]
        let data = (try? JSONSerialization.data(withJSONObject: payload)) ?? Data("{}".utf8)
        return "window.__tubo = \(String(decoding: data, as: UTF8.self));"
    }

    private func installUserScripts() {
        contentController.removeAllUserScripts()
        let settings = WKUserScript(
            source: settingsScript(),
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        let main = WKUserScript(source: Injection.script, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        contentController.addUserScript(settings)
        contentController.addUserScript(main)
    }

    private func applySettings() {
        installUserScripts()
        let js = settingsScript() + " window.__tuboApply && window.__tuboApply();"
        webView.evaluateJavaScript(js)
    }

    private func installContentBlocker() {
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "tubo-ads",
            encodedContentRuleList: Injection.contentRules
        ) { [weak self] list, error in
            guard let list else {
                if let error { NSLog("Tubo: falha ao compilar bloqueador: \(error)") }
                return
            }
            Task { @MainActor in self?.contentController.add(list) }
        }
    }

    // MARK: - Mensagens da página

    fileprivate func handle(message: [String: Any]) {
        let id = message["id"] as? String ?? ""
        let title = (message["title"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let channel = (message["channel"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        switch message["type"] as? String {
        case "state":
            if let signed = message["signedIn"] as? Bool { isSignedIn = signed }
        case "queueToggle":
            guard QueueItem.isValidID(id) else { return }
            let duration = message["duration"] as? String ?? ""
            toggleQueue(QueueItem(id: id, title: title, channel: channel, duration: duration))
        case "nowPlaying":
            guard QueueItem.isValidID(id) else { return }
            updateNowPlaying(id: id, title: title, channel: channel)
        case "ended":
            guard QueueItem.isValidID(id) else { return }
            videoEnded(id)
        case "theater":
            if let on = message["on"] as? Bool, on != theater { theater = on }
        default:
            break
        }
    }
}

// MARK: - WKNavigationDelegate

extension WebViewModel: WKNavigationDelegate {
    nonisolated private static let allowedHostSuffixes = [
        "youtube.com", "youtu.be", "google.com", "google.com.br", "googleapis.com",
        "gstatic.com", "googleusercontent.com", "ggpht.com", "googlevideo.com", "ytimg.com",
        "youtube-nocookie.com", "accounts.google.com", "myaccount.google.com",
    ]

    nonisolated private static func isAllowed(host: String) -> Bool {
        allowedHostSuffixes.contains { host == $0 || host.hasSuffix("." + $0) }
    }

    nonisolated func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url,
              navigationAction.targetFrame?.isMainFrame ?? true
        else { decisionHandler(.allow); return }

        // Links externos (descrição, comentários) abrem no navegador padrão.
        if let host = url.host?.lowercased(), url.scheme?.hasPrefix("http") == true, !Self.isAllowed(host: host) {
            DispatchQueue.main.async { NSWorkspace.shared.open(url) }
            decisionHandler(.cancel)
            return
        }

        // Início, Em alta, Shorts: redireciona pras Inscrições.
        if let redirect = Injection.redirect(for: url) {
            DispatchQueue.main.async { webView.load(URLRequest(url: redirect)) }
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }
}

// MARK: - WKUIDelegate

extension WebViewModel: WKUIDelegate {
    nonisolated func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        // target=_blank: YouTube abre na mesma janela, o resto vai pro navegador.
        guard let url = navigationAction.request.url else { return nil }
        DispatchQueue.main.async {
            if let host = url.host?.lowercased(), Self.isAllowed(host: host) {
                webView.load(URLRequest(url: url))
            } else {
                NSWorkspace.shared.open(url)
            }
        }
        return nil
    }

    nonisolated func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = message
            alert.runModal()
            completionHandler()
        }
    }

    nonisolated func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = message
            alert.addButton(withTitle: "OK")
            alert.addButton(withTitle: "Cancelar")
            completionHandler(alert.runModal() == .alertFirstButtonReturn)
        }
    }
}

/// Evita o ciclo de retenção WKUserContentController -> handler -> model.
private final class ScriptMessageProxy: NSObject, WKScriptMessageHandler {
    weak var target: WebViewModel?
    init(target: WebViewModel) { self.target = target }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else { return }
        Task { @MainActor in self.target?.handle(message: body) }
    }
}
