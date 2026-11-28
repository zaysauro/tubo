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

    // MARK: CSS

    static let css = #"""
    /* ---- Estrutura: sem barra superior, sem menu lateral do YouTube ---- */
    #masthead-container, ytd-masthead, #guide, #guide-button, ytd-mini-guide-renderer,
    tp-yt-app-drawer#guide, #frosted-glass, #masthead-ad { display: none !important; }
    ytd-app { --ytd-masthead-height: 0px !important; }
    ytd-app #page-manager.ytd-app, #page-manager.ytd-app { margin-top: 0 !important; }
    ytd-browse #primary.ytd-two-column-browse-results-renderer { padding-top: 12px !important; }
    ytd-browse[page-subtype="subscriptions"] ytd-rich-grid-renderer { padding-top: 8px !important; }
    html { overscroll-behavior: none; }

    /* Logo/links "Início" que apareçam fora do masthead */
    a[href="/"][id="logo"], ytd-topbar-logo-renderer { display: none !important; }

    /* ---- Shorts: shelves, itens e abas ---- */
    ytd-rich-shelf-renderer[is-shorts], ytd-reel-shelf-renderer, ytd-rich-section-renderer,
    ytd-shorts, ytd-reel-video-renderer, ytd-shorts-shelf-renderer,
    grid-shelf-view-model, ytm-shorts-lockup-view-model, ytm-shorts-lockup-view-model-v2,
    ytd-rich-item-renderer:has(a[href^="/shorts/"]),
    ytd-rich-item-renderer:has(ytm-shorts-lockup-view-model),
    ytd-video-renderer:has(a[href^="/shorts/"]),
    ytd-grid-video-renderer:has(a[href^="/shorts/"]),
    ytd-compact-video-renderer:has(a[href^="/shorts/"]),
    yt-lockup-view-model:has(a[href^="/shorts/"]),
    ytd-guide-entry-renderer:has(a[title="Shorts"]),
    yt-tab-shape[tab-title="Shorts"], tp-yt-paper-tab:has(> .tab-content[title="Shorts"]),
    yt-chip-cloud-chip-renderer:has(yt-formatted-string[title="Shorts"]) { display: none !important; }

    /* ---- Anúncios, promoções, "premium", merch, ingressos ---- */
    ytd-ad-slot-renderer, ytd-in-feed-ad-layout-renderer, ytd-display-ad-renderer,
    ytd-promoted-sparkles-web-renderer, ytd-promoted-video-renderer, ytd-compact-promoted-video-renderer,
    ytd-banner-promo-renderer, ytd-statement-banner-renderer, ytd-player-legacy-desktop-watch-ads-renderer,
    #player-ads, ytd-merch-shelf-renderer, ytd-brand-video-shelf-renderer, ytd-brand-video-singleton-renderer,
    yt-mealbar-promo-renderer, ytd-mealbar-promo-renderer, ytd-ticket-shelf-renderer, #ticket-shelf,
    ytd-rich-item-renderer:has(ytd-ad-slot-renderer), ytd-action-companion-ad-renderer,
    ytd-engagement-panel-section-list-renderer[target-id="engagement-panel-ads"],
    .ytp-ad-overlay-container, .ytp-ad-image-overlay, .ytp-ad-text-overlay, .ytp-paid-content-overlay,
    ytd-clarification-renderer, ytd-info-panel-container-renderer, #clarify-box,
    ytd-popup-container tp-yt-paper-dialog:has(yt-mealbar-promo-renderer),
    ytd-popup-container tp-yt-paper-dialog:has(ytd-mealbar-promo-renderer),
    yt-notification-action-renderer:has([aria-label*="Premium"]),
    ytd-enforcement-message-view-model { display: none !important; }

    /* ---- Página do vídeo: sem relacionados, sem telas finais, sem overlay de pausa ---- */
    ytd-watch-flexy #secondary, ytd-watch-flexy #related, ytd-watch-next-secondary-results-renderer,
    ytd-watch-flexy #panels ytd-engagement-panel-section-list-renderer[target-id="engagement-panel-structured-description"] ytd-reel-shelf-renderer,
    .ytp-ce-element, .ytp-endscreen-content, .ytp-pause-overlay, .ytp-pause-overlay-container,
    .ytp-suggestion-set, .ytp-upnext, .ytp-autonav-endscreen-countdown-overlay,
    ytd-watch-flexy #donation-shelf, ytd-watch-flexy ytd-merch-shelf-renderer,
    #chips-wrapper.ytd-watch-flexy, ytd-watch-flexy #chat-template[collapsed] { display: none !important; }
    .ytp-autonav-toggle-button-container { display: none !important; }

    /* Layout centralizado quando a coluna lateral some */
    ytd-watch-flexy[flexy]:not([theater]):not([fullscreen]) #columns.ytd-watch-flexy {
        max-width: 1280px !important; margin: 0 auto !important; justify-content: center !important;
    }
    ytd-watch-flexy[flexy]:not([theater]):not([fullscreen]) #primary.ytd-watch-flexy {
        max-width: 100% !important; padding-right: 0 !important; margin-right: 0 !important;
    }
    ytd-watch-flexy[flexy]:not([theater]):not([fullscreen]) {
        --ytd-watch-flexy-max-player-width: 1280px !important;
    }
    ytd-watch-flexy[theater] #below.ytd-watch-flexy { max-width: 1280px; margin: 0 auto; }

    /* Comentários: controlado pelo menu Exibir */
    html[tubo-comments="off"] ytd-watch-flexy #comments,
    html[tubo-comments="off"] ytd-comments#comments { display: none !important; }

    /* Fim de página de vídeo: nada de "Mais vídeos" */
    ytd-watch-flexy #secondary-inner, ytd-watch-flexy ytd-compact-autoplay-renderer,
    ytd-item-section-renderer[static-comments-header] ~ ytd-item-section-renderer { display: none !important; }

    /* Página de canal: sem aba Shorts e sem shelves de shorts/"para você" */
    ytd-browse[page-subtype="channels"] ytd-reel-shelf-renderer,
    ytd-browse[page-subtype="channels"] ytd-shelf-renderer:has(a[href*="/shorts"]) { display: none !important; }
    """#

    // MARK: JavaScript

    static let script = #"""
    (function () {
      'use strict';
      if (!/(^|\.)youtube\.com$/.test(location.hostname)) return;

      var HOME = '/feed/subscriptions';
      // Casa "/", "/shorts", "/shorts/<id>", "/feed/trending|explore|storefront", "/gaming", "/premium".
      var BLOCKED = /^\/(?:$|shorts(?:\/|$)|feed\/(?:trending|explore|storefront)\/?$|gaming\/?$|premium\/?$)/;

      var CSS = __TUBO_CSS__;

      function settings() { return window.__tubo || { showComments: false }; }

      // ---------- CSS ----------
      function addStyle() {
        var s = document.getElementById('tubo-style');
        if (!s) {
          s = document.createElement('style');
          s.id = 'tubo-style';
          s.textContent = CSS;
        }
        if (!s.isConnected) (document.head || document.documentElement).appendChild(s);
      }
      function applySettings() {
        document.documentElement.setAttribute('tubo-comments', settings().showComments ? 'on' : 'off');
      }
      window.__tuboApply = applySettings;
      addStyle();
      applySettings();

      // ---------- Bloqueio de navegação (SPA) ----------
      function blockedPath(href) {
        try {
          var u = new URL(href, location.href);
          if (!/(^|\.)youtube\.com$/.test(u.hostname)) return false;
          return BLOCKED.test(u.pathname);
        } catch (e) { return false; }
      }
      function guard() {
        if (BLOCKED.test(location.pathname)) location.replace(HOME);
      }
      // Cliques em links pra Início/Shorts/Em alta: cancelados antes do roteador do YouTube.
      document.addEventListener('click', function (e) {
        var a = e.target && e.target.closest && e.target.closest('a[href]');
        if (a && blockedPath(a.href)) {
          e.preventDefault();
          e.stopImmediatePropagation();
        }
      }, true);
      // Navegações internas (pushState) pra páginas bloqueadas.
      var push = history.pushState;
      history.pushState = function (state, title, url) {
        if (url != null && blockedPath(url)) { location.replace(HOME); return; }
        return push.apply(this, arguments);
      };
      var replace = history.replaceState;
      history.replaceState = function (state, title, url) {
        if (url != null && blockedPath(url)) { location.replace(HOME); return; }
        return replace.apply(this, arguments);
      };
      guard();

      // ---------- Limpeza do DOM (complemento ao CSS) ----------
      var ITEM_SELECTOR = 'ytd-rich-item-renderer, ytd-video-renderer, ytd-grid-video-renderer, ytd-compact-video-renderer, yt-lockup-view-model, ytd-rich-section-renderer, ytd-reel-shelf-renderer, ytd-rich-shelf-renderer';
      function clean() {
        var items = document.querySelectorAll(ITEM_SELECTOR);
        for (var i = 0; i < items.length; i++) {
          var el = items[i];
          if (el.__tuboHidden) continue;
          var isShort = el.hasAttribute('is-shorts') ||
            el.tagName === 'YTD-REEL-SHELF-RENDERER' || el.tagName === 'YTD-RICH-SECTION-RENDERER' ||
            el.querySelector('a[href^="/shorts/"], ytm-shorts-lockup-view-model, ytm-shorts-lockup-view-model-v2, ytd-ad-slot-renderer, ytd-in-feed-ad-layout-renderer');
          if (isShort) { el.style.display = 'none'; el.__tuboHidden = true; }
        }
        // Autoplay (próximo vídeo recomendado) sempre desligado.
        var toggle = document.querySelector('.ytp-autonav-toggle-button');
        if (toggle && toggle.getAttribute('aria-checked') === 'true') toggle.click();
      }

      // ---------- Anúncios no player ----------
      var adState = { active: false, prevMuted: false };
      function skipAds() {
        var player = document.getElementById('movie_player');
        if (!player) return;
        var video = player.querySelector('video');
        var showing = player.classList.contains('ad-showing') || player.classList.contains('ad-interrupting');
        if (showing) {
          if (!adState.active) { adState.active = true; adState.prevMuted = video ? video.muted : false; }
          if (video) {
            video.muted = true;
            if (isFinite(video.duration) && video.duration > 0) video.currentTime = video.duration;
            else video.playbackRate = 16;
          }
          var btns = document.querySelectorAll('.ytp-skip-ad-button, .ytp-ad-skip-button, .ytp-ad-skip-button-modern, .ytp-ad-skip-button-slot button, .ytp-ad-survey-answer-skip');
          for (var i = 0; i < btns.length; i++) btns[i].click();
        } else if (adState.active) {
          adState.active = false;
          if (video) { video.muted = adState.prevMuted; video.playbackRate = 1; }
        }
        var closes = document.querySelectorAll('.ytp-ad-overlay-close-button, .ytp-ad-overlay-close-container');
        for (var j = 0; j < closes.length; j++) closes[j].click();
      }

      // ---------- Estado pro app nativo ----------
      function signedIn() {
        try {
          if (window.ytcfg && typeof ytcfg.get === 'function') {
            var v = ytcfg.get('LOGGED_IN');
            if (typeof v === 'boolean') return v;
          }
        } catch (e) {}
        return !!document.querySelector('#avatar-btn, ytd-masthead #avatar-btn, ytd-topbar-menu-button-renderer #avatar');
      }
      function report() {
        try {
          webkit.messageHandlers.tubo.postMessage({ type: 'state', signedIn: signedIn(), path: location.pathname });
        } catch (e) {}
      }

      // ---------- Agendamento ----------
      var cleanTimer = null;
      function scheduleClean() {
        if (cleanTimer) return;
        cleanTimer = setTimeout(function () { cleanTimer = null; clean(); }, 150);
      }
      function onReady() {
        addStyle();
        applySettings();
        clean();
        new MutationObserver(function () { addStyle(); scheduleClean(); })
          .observe(document.body, { childList: true, subtree: true });
        setInterval(skipAds, 400);
        setTimeout(report, 800);
        setTimeout(report, 3000);
      }
      if (document.body) onReady(); else document.addEventListener('DOMContentLoaded', onReady);

      window.addEventListener('yt-navigate-finish', function () {
        guard();
        applySettings();
        clean();
        setTimeout(clean, 600);
        setTimeout(report, 500);
      });
      window.addEventListener('yt-page-data-updated', scheduleClean);
    })();
    """#
        .replacingOccurrences(of: "__TUBO_CSS__", with: jsonString(css))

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
