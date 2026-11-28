using System.Diagnostics;
using System.IO;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using Microsoft.Web.WebView2.Core;

namespace Tubo;

public partial class MainWindow : Window
{
    private const string HomeUrl = "https://www.youtube.com/feed/subscriptions";

    private static readonly (string Tag, string Url)[] Sections =
    {
        ("subscriptions", HomeUrl),
        ("watchLater", "https://www.youtube.com/playlist?list=WL"),
        ("history", "https://www.youtube.com/feed/history"),
        ("playlists", "https://www.youtube.com/feed/playlists"),
    };

    private CoreWebView2Environment? _env;
    private CoreWebView2? _core;
    private string? _settingsScriptId;
    private readonly Settings _settings = Settings.Load();
    private bool _syncingNav;

    private bool _fullscreen;
    private WindowState _prevState;
    private WindowStyle _prevStyle;
    private ResizeMode _prevResize;

    public MainWindow()
    {
        InitializeComponent();
        CommentsMenuItem.IsChecked = _settings.ShowComments;
        Loaded += async (_, _) => await InitWebViewAsync();
    }

    // ---------------------------------------------------------------- WebView2

    private async Task InitWebViewAsync()
    {
        try
        {
            var userData = Path.Combine(Settings.Folder, "WebView2"); // login persiste aqui
            var options = new CoreWebView2EnvironmentOptions("--autoplay-policy=no-user-gesture-required");
            _env = await CoreWebView2Environment.CreateAsync(null, userData, options);
            Web.DefaultBackgroundColor = System.Drawing.Color.FromArgb(0x0F, 0x0F, 0x0F);
            await Web.EnsureCoreWebView2Async(_env);
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "O Tubo precisa do WebView2 Runtime (vem com o Microsoft Edge).\n\n" +
                "Instale em https://developer.microsoft.com/microsoft-edge/webview2/ e abra o app de novo.\n\n" + ex.Message,
                "Tubo", MessageBoxButton.OK, MessageBoxImage.Error);
            Close();
            return;
        }

        var core = _core = Web.CoreWebView2;
        core.Settings.IsStatusBarEnabled = false;
        core.Settings.AreDevToolsEnabled = false;
        core.Settings.IsZoomControlEnabled = false;
        core.Settings.AreDefaultContextMenusEnabled = false;

        _settingsScriptId = await core.AddScriptToExecuteOnDocumentCreatedAsync(SettingsScript());
        await core.AddScriptToExecuteOnDocumentCreatedAsync(Injection.Script);

        core.NavigationStarting += Core_NavigationStarting;
        core.NewWindowRequested += Core_NewWindowRequested;
        core.WebMessageReceived += Core_WebMessageReceived;
        core.SourceChanged += (_, _) => SyncSidebarWithSource();
        core.HistoryChanged += (_, _) =>
        {
            BackButton.IsEnabled = core.CanGoBack;
            ForwardButton.IsEnabled = core.CanGoForward;
        };
        core.DocumentTitleChanged += (_, _) => UpdateTitle(core.DocumentTitle);
        core.ContainsFullScreenElementChanged += (_, _) => SetFullscreen(core.ContainsFullScreenElement);

        foreach (var filter in Injection.AdFilters)
            core.AddWebResourceRequestedFilter(filter, CoreWebView2WebResourceContext.All);
        core.WebResourceRequested += (_, e) =>
        {
            e.Response = _env!.CreateWebResourceResponse(null, 403, "Blocked", "");
        };

        core.Navigate(HomeUrl);
    }

    private string SettingsScript() =>
        $"window.__tubo = {{ showComments: {(_settings.ShowComments ? "true" : "false")} }};";

    private void Core_NavigationStarting(object? sender, CoreWebView2NavigationStartingEventArgs e)
    {
        if (!Uri.TryCreate(e.Uri, UriKind.Absolute, out var uri)) return;

        // Links externos (descrição, comentários) abrem no navegador padrão.
        if ((uri.Scheme == "http" || uri.Scheme == "https") && !Injection.IsAllowedHost(uri.Host))
        {
            e.Cancel = true;
            OpenExternal(uri);
            return;
        }

        // Início, Em alta, Shorts: volta pras Inscrições.
        if (Injection.IsBlockedPath(uri))
        {
            e.Cancel = true;
            _ = Dispatcher.InvokeAsync(() => _core?.Navigate(HomeUrl));
        }
    }

    private void Core_NewWindowRequested(object? sender, CoreWebView2NewWindowRequestedEventArgs e)
    {
        e.Handled = true; // nunca abre janela nova
        if (!Uri.TryCreate(e.Uri, UriKind.Absolute, out var uri)) return;
        if (Injection.IsAllowedHost(uri.Host)) _core?.Navigate(e.Uri);
        else OpenExternal(uri);
    }

    private void Core_WebMessageReceived(object? sender, CoreWebView2WebMessageReceivedEventArgs e)
    {
        try
        {
            using var doc = JsonDocument.Parse(e.WebMessageAsJson);
            var root = doc.RootElement;
            if (root.ValueKind != JsonValueKind.Object) return;
            if (root.TryGetProperty("type", out var type) && type.GetString() == "state"
                && root.TryGetProperty("signedIn", out var signedIn))
            {
                var isSignedIn = signedIn.ValueKind == JsonValueKind.True;
                SignInPanel.Visibility = isSignedIn ? Visibility.Collapsed : Visibility.Visible;
                SignOutMenuItem.IsEnabled = isSignedIn;
            }
        }
        catch (JsonException)
        {
            // mensagem que não é nossa
        }
    }

    // ---------------------------------------------------------------- Navegação

    private void Navigate(string url) => _core?.Navigate(url);

    private static int SectionIndex(Uri? uri)
    {
        if (uri is null || !uri.Host.EndsWith("youtube.com", StringComparison.OrdinalIgnoreCase)) return -1;
        for (var i = 0; i < Sections.Length; i++)
        {
            var target = new Uri(Sections[i].Url);
            if (!string.Equals(uri.AbsolutePath, target.AbsolutePath, StringComparison.Ordinal)) continue;
            if (Sections[i].Tag == "watchLater" && !uri.Query.Contains("list=WL", StringComparison.Ordinal)) continue;
            return i;
        }
        return -1;
    }

    private void SyncSidebarWithSource()
    {
        Uri.TryCreate(_core?.Source, UriKind.Absolute, out var uri);
        var index = SectionIndex(uri);
        if (NavList.SelectedIndex == index) return;
        _syncingNav = true;
        NavList.SelectedIndex = index;
        _syncingNav = false;
    }

    private void NavList_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_syncingNav || _core is null) return;
        if (NavList.SelectedItem is not ListBoxItem item || item.Tag is not string tag) return;
        foreach (var section in Sections)
        {
            if (section.Tag != tag) continue;
            Uri.TryCreate(_core.Source, UriKind.Absolute, out var current);
            if (SectionIndex(current) != NavList.SelectedIndex) Navigate(section.Url);
            return;
        }
    }

    private void SelectSection(int index)
    {
        if (index < 0 || index >= Sections.Length) return;
        NavList.SelectedIndex = index; // dispara NavList_SelectionChanged
    }

    private void UpdateTitle(string? raw)
    {
        var title = raw ?? "";
        if (title.EndsWith(" - YouTube", StringComparison.Ordinal)) title = title[..^" - YouTube".Length];
        if (title == "YouTube") title = "";
        TitleText.Text = title;
        Title = string.IsNullOrEmpty(title) ? "Tubo" : $"{title} — Tubo";
    }

    private static void OpenExternal(Uri uri)
    {
        try
        {
            Process.Start(new ProcessStartInfo(uri.ToString()) { UseShellExecute = true });
        }
        catch
        {
            // sem navegador padrão: ignora
        }
    }

    // ---------------------------------------------------------------- Tela cheia

    private void SetFullscreen(bool on)
    {
        if (on == _fullscreen) return;
        _fullscreen = on;
        if (on)
        {
            _prevState = WindowState;
            _prevStyle = WindowStyle;
            _prevResize = ResizeMode;
            SidebarColumn.Width = new GridLength(0);
            ToolbarRow.Height = new GridLength(0);
            WindowStyle = WindowStyle.None;
            ResizeMode = ResizeMode.NoResize;
            WindowState = WindowState.Normal;
            WindowState = WindowState.Maximized;
        }
        else
        {
            SidebarColumn.Width = new GridLength(220);
            ToolbarRow.Height = new GridLength(44);
            WindowStyle = _prevStyle;
            ResizeMode = _prevResize;
            WindowState = _prevState;
        }
    }

    // ---------------------------------------------------------------- Ações

    private void Back_Click(object sender, RoutedEventArgs e) { if (_core?.CanGoBack == true) _core.GoBack(); }
    private void Forward_Click(object sender, RoutedEventArgs e) { if (_core?.CanGoForward == true) _core.GoForward(); }
    private void Reload_Click(object sender, RoutedEventArgs e) => _core?.Reload();

    private void OpenInBrowser_Click(object sender, RoutedEventArgs e)
    {
        if (Uri.TryCreate(_core?.Source, UriKind.Absolute, out var uri)) OpenExternal(uri);
    }

    private void Menu_Click(object sender, RoutedEventArgs e)
    {
        var menu = MenuButton.ContextMenu!;
        menu.PlacementTarget = MenuButton;
        menu.Placement = System.Windows.Controls.Primitives.PlacementMode.Bottom;
        menu.IsOpen = true;
    }

    private async void Comments_Click(object sender, RoutedEventArgs e)
    {
        _settings.ShowComments = CommentsMenuItem.IsChecked;
        _settings.Save();
        await ApplySettingsAsync();
    }

    private async Task ApplySettingsAsync()
    {
        if (_core is null) return;
        // Páginas futuras
        if (_settingsScriptId is not null) _core.RemoveScriptToExecuteOnDocumentCreated(_settingsScriptId);
        _settingsScriptId = await _core.AddScriptToExecuteOnDocumentCreatedAsync(SettingsScript());
        // Página atual
        await _core.ExecuteScriptAsync(SettingsScript() + " window.__tuboApply && window.__tuboApply();");
    }

    private void SignIn_Click(object sender, RoutedEventArgs e)
    {
        const string next = "https%3A%2F%2Fwww.youtube.com%2Fsignin%3Faction_handle_signin%3Dtrue%26app%3Ddesktop%26next%3D%252Ffeed%252Fsubscriptions";
        Navigate("https://accounts.google.com/ServiceLogin?service=youtube&uilel=3&passive=true&hl=pt-BR&continue=" + next);
    }

    private void SignOut_Click(object sender, RoutedEventArgs e) => Navigate("https://www.youtube.com/logout");

    // ---------------------------------------------------------------- Atalhos

    private void Window_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        var key = e.Key == Key.System ? e.SystemKey : e.Key;
        var ctrl = Keyboard.Modifiers.HasFlag(ModifierKeys.Control);
        var shift = Keyboard.Modifiers.HasFlag(ModifierKeys.Shift);
        var alt = Keyboard.Modifiers.HasFlag(ModifierKeys.Alt);

        var handled = true;
        switch (key)
        {
            case Key.D1 when ctrl && !shift: SelectSection(0); break;
            case Key.D2 when ctrl && !shift: SelectSection(1); break;
            case Key.D3 when ctrl && !shift: SelectSection(2); break;
            case Key.D4 when ctrl && !shift: SelectSection(3); break;
            case Key.R when ctrl && !shift:
            case Key.F5: _core?.Reload(); break;
            case Key.Left when alt: if (_core?.CanGoBack == true) _core.GoBack(); break;
            case Key.Right when alt: if (_core?.CanGoForward == true) _core.GoForward(); break;
            case Key.C when ctrl && shift:
                CommentsMenuItem.IsChecked = !CommentsMenuItem.IsChecked;
                Comments_Click(this, new RoutedEventArgs());
                break;
            case Key.O when ctrl && shift: OpenInBrowser_Click(this, new RoutedEventArgs()); break;
            case Key.Escape when _fullscreen:
                _ = _core?.ExecuteScriptAsync("document.exitFullscreen && document.exitFullscreen();");
                break;
            default: handled = false; break;
        }
        if (handled) e.Handled = true;
    }
}
