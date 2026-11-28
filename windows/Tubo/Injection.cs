using System.IO;
using System.Reflection;
using System.Text.Json;

namespace Tubo;

/// <summary>CSS e JS compartilhados com o app macOS (shared/tubo.css e shared/tubo.js).</summary>
internal static class Injection
{
    public static readonly string Css = Read("tubo.css");

    public static readonly string Script =
        Read("tubo.js").Replace("__TUBO_CSS__", JsonSerializer.Serialize(Css));

    /// <summary>Padrões de URL de anúncios/telemetria bloqueados antes de sair do app.</summary>
    public static readonly string[] AdFilters =
    {
        "*://*.doubleclick.net/*",
        "*://*.googlesyndication.com/*",
        "*://*.googleadservices.com/*",
        "*://*.google-analytics.com/*",
        "*://*.youtube.com/pagead/*",
        "*://youtube.com/pagead/*",
        "*://*.youtube.com/api/stats/ads*",
        "*://*.youtube.com/ptracking*",
        "*://*.youtube.com/get_midroll_*",
        "*://*.youtube.com/youtubei/v1/log_event*",
    };

    private static readonly string[] AllowedHostSuffixes =
    {
        "youtube.com", "youtu.be", "google.com", "google.com.br", "googleapis.com",
        "gstatic.com", "googleusercontent.com", "ggpht.com", "googlevideo.com", "ytimg.com",
        "youtube-nocookie.com",
    };

    public static bool IsAllowedHost(string host)
    {
        host = host.ToLowerInvariant();
        foreach (var suffix in AllowedHostSuffixes)
        {
            if (host == suffix || host.EndsWith("." + suffix, StringComparison.Ordinal)) return true;
        }
        return false;
    }

    private static bool IsYouTube(Uri uri) =>
        uri.Host.Equals("youtube.com", StringComparison.OrdinalIgnoreCase)
        || uri.Host.EndsWith(".youtube.com", StringComparison.OrdinalIgnoreCase);

    /// <summary>Início, Shorts, Em alta etc. nunca abrem dentro do app.</summary>
    public static bool IsBlockedPath(Uri uri)
    {
        if (!IsYouTube(uri)) return false;
        var path = uri.AbsolutePath;
        return path is "" or "/" or "/feed/trending" or "/feed/explore" or "/feed/storefront" or "/gaming" or "/premium"
            || path.StartsWith("/shorts", StringComparison.Ordinal);
    }

    private static string Read(string name)
    {
        using var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name)
            ?? throw new FileNotFoundException($"Recurso embutido ausente: {name}");
        using var reader = new StreamReader(stream);
        return reader.ReadToEnd();
    }
}
