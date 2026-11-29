import SwiftUI
import WebKit

struct ContentView: View {
    @EnvironmentObject private var model: WebViewModel
    @FocusState private var searchFocused: Bool

    var body: some View {
        NavigationSplitView(columnVisibility: columnVisibility) {
            Sidebar()
                .navigationSplitViewColumnWidth(min: 240, ideal: 270, max: 360)
                .toolbar(removing: .sidebarToggle) // o modo teatro é quem esconde a barra
        } detail: {
            YouTubeWebView(webView: model.webView)
                .navigationTitle(model.pageTitle)
                .navigationSubtitle("")
        }
        .searchable(text: $model.searchText, placement: .toolbar, prompt: "Buscar no YouTube")
        .searchFocused($searchFocused)
        .onSubmit(of: .search) {
            model.search()
            searchFocused = false
        }
        .onChange(of: model.searchFocusRequest) { searchFocused = true }
        .toolbar { toolbarContent }
        .animation(.easeInOut(duration: 0.22), value: model.theater)
    }

    private var columnVisibility: Binding<NavigationSplitViewVisibility> {
        Binding(
            get: { model.theater ? .detailOnly : .all },
            set: { model.theater = ($0 == .detailOnly) }
        )
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button { model.goBack() } label: { Label("Voltar", systemImage: "chevron.left") }
                .help("Voltar (⌘[)")
                .disabled(!model.canGoBack)
            Button { model.goForward() } label: { Label("Avançar", systemImage: "chevron.right") }
                .help("Avançar (⌘])")
                .disabled(!model.canGoForward)
        }

        ToolbarItemGroup(placement: .primaryAction) {
            if let id = model.currentVideoID {
                let queued = model.isQueued(id)
                Button { model.toggleCurrentInQueue() } label: {
                    Label(queued ? "Na fila" : "Adicionar à fila",
                          systemImage: queued ? "checkmark.circle.fill" : "text.badge.plus")
                }
                .help(queued ? "Remover este vídeo da fila (⌘E)" : "Adicionar este vídeo à fila (⌘E)")

                if model.isQueued(id), let next = model.nextInQueue {
                    Button { model.playNext() } label: { Label("Próximo da fila", systemImage: "forward.end.fill") }
                        .help("Próximo: \(next.title.isEmpty ? "vídeo da fila" : next.title)")
                }
            }

            Toggle(isOn: $model.theater) {
                Label("Modo teatro", systemImage: "rectangle.inset.filled")
            }
            .toggleStyle(.button)
            .help(model.theater ? "Sair do modo teatro (⌘T)" : "Modo teatro (⌘T)")

            if model.isLoading {
                ProgressView().controlSize(.small).frame(width: 24)
            } else {
                Button { model.reload() } label: { Label("Recarregar", systemImage: "arrow.clockwise") }
                    .help("Recarregar (⌘R)")
            }
        }
    }
}

// MARK: - Barra lateral

private struct Sidebar: View {
    @EnvironmentObject private var model: WebViewModel

    var body: some View {
        List(selection: Binding(
            get: { model.selection },
            set: { if let item = $0 { model.select(item) } }
        )) {
            SwiftUI.Section("Meu YouTube") {
                ForEach(Section.allCases) { section in
                    Label(section.title, systemImage: section.icon)
                        .tag(SidebarItem.section(section))
                }
            }

            SwiftUI.Section {
                if model.queue.isEmpty {
                    QueueEmptyHint()
                        .selectionDisabled()
                } else {
                    ForEach(model.queue) { item in
                        QueueRow(item: item, isPlaying: model.currentVideoID == item.id)
                            .tag(SidebarItem.queued(item.id))
                            .contextMenu { rowMenu(item) }
                    }
                    .onMove { model.moveQueue(from: $0, to: $1) }
                }
            } header: {
                QueueHeader()
            }
        }
        .listStyle(.sidebar)
        .onDeleteCommand {
            if case .queued(let id) = model.selection { model.removeFromQueue(id) }
        }
        .safeAreaInset(edge: .bottom) {
            if !model.isSignedIn { SignInPanel() }
        }
    }

    @ViewBuilder
    private func rowMenu(_ item: QueueItem) -> some View {
        Button("Reproduzir") { model.play(item) }
        Button("Mover para o topo") { model.moveToTop(item.id) }
            .disabled(model.queue.first?.id == item.id)
        Divider()
        Button("Remover da fila", role: .destructive) { model.removeFromQueue(item.id) }
    }
}

private struct QueueHeader: View {
    @EnvironmentObject private var model: WebViewModel

    var body: some View {
        HStack(spacing: 6) {
            Text("Fila")
            if !model.queue.isEmpty {
                Text("\(model.queue.count)")
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            if !model.queue.isEmpty {
                Button { model.playQueue() } label: { Image(systemName: "play.fill") }
                    .help("Reproduzir a fila do início")
                Button { model.clearQueue() } label: { Image(systemName: "trash") }
                    .help("Limpar a fila")
            }
        }
        .buttonStyle(.borderless)
        .imageScale(.small)
    }
}

private struct QueueRow: View {
    let item: QueueItem
    let isPlaying: Bool

    var body: some View {
        HStack(spacing: 10) {
            thumbnail
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title.isEmpty ? "Vídeo" : item.title)
                    .font(.system(size: 12, weight: isPlaying ? .semibold : .regular))
                    .lineLimit(2)
                if !item.channel.isEmpty {
                    Text(item.channel)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 3)
        .help(item.title)
    }

    private var thumbnail: some View {
        AsyncImage(url: item.thumbnailURL) { phase in
            if let image = phase.image {
                image.resizable().aspectRatio(contentMode: .fill)
            } else {
                Rectangle().fill(.quaternary)
            }
        }
        .frame(width: 76, height: 43)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay {
            if isPlaying {
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous).fill(.black.opacity(0.55))
                    Image(systemName: "waveform")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .symbolEffect(.variableColor.iterative, options: .repeating)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !isPlaying, !item.duration.isEmpty {
                Text(item.duration)
                    .font(.system(size: 9, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 3)
                    .padding(.vertical, 1)
                    .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 3, style: .continuous))
                    .padding(3)
            }
        }
    }
}

private struct QueueEmptyHint: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Nada na fila")
                .font(.callout)
                .foregroundStyle(.secondary)
            Text("Passe o mouse sobre um vídeo e clique em **+ Fila**. Eles tocam em sequência.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}

private struct SignInPanel: View {
    @EnvironmentObject private var model: WebViewModel

    var body: some View {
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

struct YouTubeWebView: NSViewRepresentable {
    let webView: WKWebView

    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
