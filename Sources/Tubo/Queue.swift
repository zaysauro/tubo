import Foundation

/// Um vídeo na fila de reprodução.
struct QueueItem: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var channel: String
    var duration: String

    var thumbnailURL: URL { URL(string: "https://i.ytimg.com/vi/\(id)/mqdefault.jpg")! }
    var watchURL: URL { URL(string: "https://www.youtube.com/watch?v=\(id)")! }

    /// IDs do YouTube: 11 caracteres de [A-Za-z0-9_-]. Tudo que vem da página passa por aqui.
    static func isValidID(_ id: String) -> Bool {
        id.count == 11 && id.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }
    }
}

/// Item da barra lateral: uma seção fixa ou um vídeo da fila.
enum SidebarItem: Hashable {
    case section(Section)
    case queued(String)
}

/// Fila salva entre aberturas do app.
enum QueueStore {
    private static let key = "queue"

    static func load() -> [QueueItem] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let items = try? JSONDecoder().decode([QueueItem].self, from: data)
        else { return [] }
        return items.filter { QueueItem.isValidID($0.id) }
    }

    static func save(_ items: [QueueItem]) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
