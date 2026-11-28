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
    @Published var section: Section? = .subscriptions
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
    func select(_ section: Section) {
        self.section = section
        if !section.matches(webView.url) {
            load(section.url)
        }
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
        // Sincroniza a seleção da barra lateral com a página; vídeo/canal => nada selecionado.
        let match = Section.matching(url)
        if match != section { section = match }
    }

    private static func cleanTitle(_ raw: String?) -> String {
        guard var t = raw, !t.isEmpty else { return "" }
        if t.hasSuffix(" - YouTube") { t.removeLast(" - YouTube".count) }
        if t == "YouTube" { return "" }
        return t
    }

    // MARK: - Injeção

    private func installUserScripts() {
        contentController.removeAllUserScripts()
        let settings = WKUserScript(
            source: "window.__tubo = { showComments: \(showComments ? "true" : "false") };",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        let main = WKUserScript(source: Injection.script, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        contentController.addUserScript(settings)
        contentController.addUserScript(main)
    }

    private func applySettings() {
        installUserScripts()
        let js = "window.__tubo = { showComments: \(showComments ? "true" : "false") }; window.__tuboApply && window.__tuboApply();"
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
        guard message["type"] as? String == "state" else { return }
        if let signed = message["signedIn"] as? Bool { isSignedIn = signed }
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
