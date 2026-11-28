import SwiftUI
import WebKit

struct ContentView: View {
    @EnvironmentObject private var model: WebViewModel

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            YouTubeWebView(webView: model.webView)
                .navigationTitle(model.pageTitle)
                .navigationSubtitle("")
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button { model.goBack() } label: { Image(systemName: "chevron.left") }
                    .help("Voltar")
                    .disabled(!model.canGoBack)
                Button { model.goForward() } label: { Image(systemName: "chevron.right") }
                    .help("Avançar")
                    .disabled(!model.canGoForward)
            }
            ToolbarItemGroup(placement: .primaryAction) {
                if model.isLoading {
                    ProgressView().controlSize(.small).frame(width: 24)
                } else {
                    Button { model.reload() } label: { Image(systemName: "arrow.clockwise") }
                        .help("Recarregar")
                }
                Button { model.openInBrowser() } label: { Image(systemName: "safari") }
                    .help("Abrir esta página no navegador")
            }
        }
    }

    private var sidebar: some View {
        List(selection: Binding(
            get: { model.section },
            set: { if let s = $0 { model.select(s) } }
        )) {
            SwiftUI.Section("Meu YouTube") {
                ForEach(Section.allCases) { section in
                    Label(section.title, systemImage: section.icon).tag(section)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: 190, ideal: 210, max: 280)
        .safeAreaInset(edge: .bottom) {
            if !model.isSignedIn {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                    Text("Entre pra ver os vídeos dos canais que você segue.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button {
                        model.signIn()
                    } label: {
                        Label("Entrar com Google", systemImage: "person.crop.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .controlSize(.large)
                    .buttonStyle(.borderedProminent)
                }
                .padding(12)
            }
        }
    }
}

struct YouTubeWebView: NSViewRepresentable {
    let webView: WKWebView

    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
