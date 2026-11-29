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
                Button("Buscar") { model.focusSearch() }
                    .keyboardShortcut("f", modifiers: .command)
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
                Toggle("Modo teatro", isOn: Binding(
                    get: { model.theater },
                    set: { model.theater = $0 }
                ))
                .keyboardShortcut("t", modifiers: .command)
                Toggle("Mostrar comentários", isOn: Binding(
                    get: { model.showComments },
                    set: { model.showComments = $0 }
                ))
                .keyboardShortcut("c", modifiers: [.command, .shift])
            }

            CommandMenu("Fila") {
                Button(model.currentVideoID.map { model.isQueued($0) } == true
                       ? "Remover vídeo atual da fila" : "Adicionar vídeo atual à fila") {
                    model.toggleCurrentInQueue()
                }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(model.currentVideoID == nil)
                Button("Reproduzir fila") { model.playQueue() }
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                    .disabled(model.queue.isEmpty)
                Button("Próximo da fila") { model.playNext() }
                    .keyboardShortcut("n", modifiers: [.command, .shift])
                    .disabled(model.nextInQueue == nil)
                Divider()
                Button("Limpar fila") { model.clearQueue() }
                    .disabled(model.queue.isEmpty)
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
