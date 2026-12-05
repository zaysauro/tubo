<div align="center">

# 📺 Tubo

### YouTube, but only the channels you actually follow.

**No Shorts. No recommendations. No "Trending". No ads.** Just your subscriptions, in a clean native app for macOS and Windows.

[![macOS](https://img.shields.io/badge/macOS-15+-000000?style=for-the-badge&logo=apple&logoColor=white)](#-download)
[![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D6?style=for-the-badge&logo=windows&logoColor=white)](#-download)
[![Swift](https://img.shields.io/badge/Swift-5.9-F05138?style=for-the-badge&logo=swift&logoColor=white)](Sources/Tubo)
[![.NET](https://img.shields.io/badge/.NET-8-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](windows/Tubo)

[**⬇️ Download the latest release**](https://github.com/zaysauro/tubo/releases)

</div>

---

## Why Tubo?

YouTube is designed to keep you scrolling. Tubo is designed to let you **watch what you came for and leave**.

It wraps the system's own browser engine (WebKit on Mac, WebView2/Edge on Windows) around YouTube and injects a thin CSS/JS layer that strips out everything that isn't content from the channels you subscribe to.

- 🔑 **No Google API, no keys, no setup.** Sign in with your normal account and you're done.
- 🪶 **Native and lightweight.** A single `.exe` on Windows, a regular `.app` on macOS.
- 🧠 **Zero algorithm.** Autoplay of the "next video" is always off.

## ✨ Features

| | |
|---|---|
| 🧭 **Native sidebar** | Subscriptions, Watch Later, History and Playlists |
| 🚫 **No Shorts** | Removed from shelves, feeds, channel tabs and links. `/shorts` redirects to Subscriptions |
| 🙈 **No recommendations** | Home, Trending, "Up next", end screens, pause overlay: all gone |
| 🛑 **No ads** | Ad domains blocked via WebKit content rules, plus an in-player skipper (mutes, seeks, clicks "Skip") |
| 🧹 **No clutter** | Top bar, Premium banners, merch, tickets and "context" panels are hidden |
| 💬 **Comments off by default** | Turn them on with `View › Show comments` (⌘⇧C) |
| 🔍 **Clean search** | Native search (⌘F) with no Shorts, ads or "For you" shelves |
| 🎭 **Theater mode** (macOS) | ⌘T hides the sidebar and gives the player full width |
| 📋 **Queue** (macOS) | Hover a video → **+ Queue**, or ⌘E. Reorder by dragging; the queue is saved |
| 🔐 **Stay signed in** | Persistent cookies between launches. External links open in your default browser |

## ⬇️ Download

Grab the latest build from [**Releases**](https://github.com/zaysauro/tubo/releases):

- **Windows:** `Tubo.exe` (single file, nothing to install). Requires the WebView2 Runtime, which ships with Microsoft Edge on Windows 10/11.
  SmartScreen may warn that the app is unsigned: click *More info › Run anyway*.
- **macOS:** `Tubo-macos.zip`. Unzip and drag to Applications. Since the app isn't notarized, right-click › *Open* the first time.

## ⌨️ Shortcuts

| Action | macOS | Windows |
|---|---|---|
| Subscriptions, Watch Later, History, Playlists | ⌘1 … ⌘4 | Ctrl+1 … Ctrl+4 |
| Back / Forward | ⌘[ / ⌘] | Alt+← / Alt+→ |
| Reload | ⌘R | F5 or Ctrl+R |
| Show/hide comments | ⌘⇧C | Ctrl+Shift+C |
| Search | ⌘F | |
| Theater mode | ⌘T | |
| Add/remove current video from queue | ⌘E | |
| Play queue / Next in queue | ⌘⇧P / ⌘⇧N | |
| Open current page in browser | ⌘⇧O | Ctrl+Shift+O |
| Player (play, fullscreen, seek…) | Space, K, F, J, L, ←, → | same |

On Windows, "Show comments", "Sign in" and "Sign out" live in the **⋯** button on the top bar.

## 🛠️ Build from source

### macOS

Requires macOS 15+ and Xcode (or Command Line Tools) with Swift 5.9+.

```bash
./build.sh            # builds dist/Tubo.app
./build.sh --install  # installs straight into /Applications
```

You can also open `Package.swift` in Xcode and run with ⌘R.

### Windows

Requires the [.NET 8 SDK](https://dotnet.microsoft.com/download). Produces a single `Tubo.exe` in `out/`:

```powershell
dotnet publish windows/Tubo/Tubo.csproj -c Release -o out
```

### CI / Releases

Every push to `main` builds both versions (artifacts in the *Actions* tab). A `v*` tag publishes a Release with `Tubo.exe`, `Tubo-windows-x64.zip` and `Tubo-macos.zip`:

```bash
git tag v1.0.1 && git push origin v1.0.1
```

## 🧩 How it's organized

```
shared/tubo.css, shared/tubo.js   ← ALL injected CSS/JS, shared by both platforms
Sources/Tubo/                     ← macOS (SwiftUI + WKWebView)
  WebViewModel.swift              ← web view, navigation, URL blocking, login
  ContentView.swift               ← sidebar and toolbar
windows/Tubo/                     ← Windows (WPF + WebView2)
  MainWindow.xaml(.cs)            ← window, navigation, blocking, fullscreen
  Injection.cs                    ← allowed hosts and ad filters
```

If YouTube renames an element and something reappears, the fix almost always goes in `shared/`. `build.sh` regenerates `Sources/Tubo/InjectionAssets.swift` from it; the Windows project embeds the files directly.

## ⚠️ Known limitations

- YouTube changes its HTML often, so selector-based filters may need tweaking from time to time.
- The ad skipper acts a fraction of a second *after* an ad starts; it doesn't prevent the request. If YouTube shows an ad-blocker warning, remove the `contentRules` in `Injection.swift` (Mac) / `AdFilters` in `Injection.cs` (Windows) and keep only the skipper.
- Binaries are unsigned (no paid Apple/Microsoft developer certificate), hence the first-launch warnings.

## 🤝 Contributing

Spotted something YouTube sneaked back in? [Open an issue](https://github.com/zaysauro/tubo/issues) with a screenshot, or send a PR touching `shared/tubo.css` / `shared/tubo.js`.

<div align="center">

**If Tubo gave you some of your time back, consider leaving a ⭐. It helps other people find it.**

<sub>Not affiliated with YouTube or Google.</sub>

</div>
