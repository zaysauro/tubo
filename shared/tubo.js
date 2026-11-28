// Tubo: injetado no YouTube pelos apps macOS e Windows. O marcador TUBO_CSS (entre underscores) é trocado pelo CSS de shared/tubo.css como string JSON.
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
  function post(msg) {
    try {
      if (window.webkit && webkit.messageHandlers && webkit.messageHandlers.tubo) {
        webkit.messageHandlers.tubo.postMessage(msg);          // macOS (WKWebView)
      } else if (window.chrome && chrome.webview) {
        chrome.webview.postMessage(msg);                       // Windows (WebView2)
      }
    } catch (e) {}
  }
  function report() {
    post({ type: 'state', signedIn: signedIn(), path: location.pathname });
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
