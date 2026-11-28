import Foundation

/// Tudo que é injetado dentro do YouTube: CSS que esconde a poluição, JS que
/// bloqueia Shorts/recomendações/ads e reporta o estado de login pro app.
enum Injection {
    /// Caminhos que nunca abrem dentro do app: voltam pras Inscrições.
    static func redirect(for url: URL) -> URL? {
        guard let host = url.host?.lowercased(), host == "youtube.com" || host.hasSuffix(".youtube.com") else { return nil }
        let path = url.path
        let blocked = path == "" || path == "/" || path.hasPrefix("/shorts")
            || path == "/feed/trending" || path == "/feed/explore" || path == "/feed/storefront"
            || path == "/gaming" || path == "/premium" || path.hasPrefix("/channel/UCYfdidRxbB8Qhf0Nx7ioOYw") // "Notícias"
        return blocked ? Section.subscriptions.url : nil
    }

    // MARK: CSS / JS
    // `css` e `scriptTemplate` vivem em InjectionAssets.swift, gerado por
    // Tools/gen-injection.py a partir de shared/tubo.css e shared/tubo.js.

    static let script = scriptTemplate.replacingOccurrences(of: "__TUBO_CSS__", with: jsonString(css))

    private static func jsonString(_ s: String) -> String {
        let data = try! JSONSerialization.data(withJSONObject: [s])
        var text = String(decoding: data, as: UTF8.self)
        text.removeFirst() // [
        text.removeLast()  // ]
        return text
    }

    // MARK: Bloqueador de conteúdo (WebKit Content Rules)

    static let contentRules = #"""
    [
      {"trigger":{"url-filter":"^https?://[^/]*doubleclick\\.net/"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*googlesyndication\\.com/"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*googleadservices\\.com/"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*google-analytics\\.com/"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*youtube\\.com/pagead/"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*youtube\\.com/api/stats/ads"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*youtube\\.com/ptracking"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*youtube\\.com/get_midroll_"},"action":{"type":"block"}},
      {"trigger":{"url-filter":"^https?://[^/]*youtube\\.com/youtubei/v1/log_event"},"action":{"type":"block"}}
    ]
    """#
}
