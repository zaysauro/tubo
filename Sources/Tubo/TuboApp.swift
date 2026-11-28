import SwiftUI

@main
struct TuboApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = WebViewModel()

    var body: some Scene {
        WindowGroup("Tubo") {
            ContentView()
                .environmentObject(model)
                .frame(minWidth: 900, minHeight: 560)
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified)
        .commands {
            // Uma janela só: o WKWebView é compartilhado.
            CommandGroup(replacing: .newItem) {}

            CommandMenu("Navegar") {
                Button("Voltar") { model.goBack() }
                    .keyboardShortcut("[", modifiers: .command)
                    .disabled(!model.canGoBack)
                Button("Avançar") { model.goForward() }
                    .keyboardShortcut("]", modifiers: .command)
                    .disabled(!model.canGoForward)
                Button("Recarregar") { model.reload() }
                    .keyboardShortcut("r", modifiers: .command)
                Divider()
                ForEach(Array(Section.allCases.enumerated()), id: \.element) { index, section in
                    Button(section.title) { model.select(section) }
                        .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                }
                Divider()
                Button("Abrir no navegador") { model.openInBrowser() }
                    .keyboardShortcut("o", modifiers: [.command, .shift])
            }

            CommandMenu("Exibir") {
                Toggle("Mostrar comentários", isOn: Binding(
                    get: { model.showComments },
                    set: { model.showComments = $0 }
                ))
                .keyboardShortcut("c", modifiers: [.command, .shift])
            }

            CommandMenu("Conta") {
                Button("Entrar com Google") { model.signIn() }
                Button("Sair da conta") { model.signOut() }
                    .disabled(!model.isSignedIn)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Garante que o app venha pra frente quando lançado via `open`/duplo clique
        // mesmo sem bundle assinado por desenvolvedor.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
