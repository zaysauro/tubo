// GERADO por Tools/gen-injection.py a partir de shared/tubo.css e shared/tubo.js.
// Não edite à mão: edite os arquivos em shared/ e rode ./build.sh.
import Foundation

extension Injection {
    static let css = ##"""
/* Tubo: CSS injetado no YouTube pelos apps macOS e Windows. Fonte única: shared/tubo.css */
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

/* ---- Busca: só os resultados (sem prateleiras "As pessoas também assistiram", "Para você" etc.) ---- */
ytd-search ytd-shelf-renderer, ytd-search ytd-horizontal-card-list-renderer, ytd-search-pyv-renderer,
ytd-search ytd-background-promo-renderer, ytd-search-refinement-card-renderer,
ytd-search ytd-universal-watch-card-renderer ytd-watch-card-rhs-panel-video-renderer { display: none !important; }
ytd-search #container.ytd-search { padding-top: 8px !important; }

/* Pré-visualização automática ao passar o mouse: desligada (atrapalha o "+ Fila") */
ytd-video-preview, #video-preview { display: none !important; }

/* ---- Modo teatro: player ocupa a largura toda, sem reservar espaço pra barra do YouTube ---- */
ytd-watch-flexy { --ytd-watch-flexy-masthead-height: 0px !important; }
ytd-watch-flexy[theater]:not([fullscreen]) #full-bleed-container.ytd-watch-flexy {
    height: min(calc(100vw * 9 / 16), 100vh) !important;
    max-height: 100vh !important; min-height: 0 !important; background: #000 !important;
}

/* ---- Fila: botão "+ Fila" nas miniaturas ---- */
.tubo-q-btn {
    position: absolute; top: 8px; right: 8px; z-index: 50;
    display: inline-flex; align-items: center; gap: 4px;
    padding: 6px 10px; border-radius: 999px;
    font: 600 12px/1 "Roboto", "YouTube Sans", -apple-system, "Segoe UI", sans-serif;
    letter-spacing: .2px; color: #fff; background: rgba(15, 15, 15, .78);
    -webkit-backdrop-filter: blur(10px); backdrop-filter: blur(10px);
    box-shadow: 0 1px 3px rgba(0, 0, 0, .35);
    opacity: 0; transform: translateY(-3px);
    transition: opacity .14s ease, transform .14s ease, background-color .14s ease;
    cursor: pointer; user-select: none; -webkit-user-select: none; pointer-events: auto;
}
[tubo-card]:hover .tubo-q-btn, .tubo-q-host:hover .tubo-q-btn, .tubo-q-btn.is-queued { opacity: 1; transform: none; }
.tubo-q-btn:hover { background: rgba(0, 0, 0, .94); }
.tubo-q-btn.is-queued { color: #0f0f0f; background: rgba(255, 255, 255, .95); }
.tubo-q-btn.is-queued:hover { background: #fff; }

"""##

    static let scriptTemplate = ##"""
// Tubo: injetado no YouTube pelos apps macOS e Windows. O marcador TUBO_CSS (entre underscores) é trocado pelo CSS de shared/tubo.css como string JSON.
(function () {
  'use strict';
  if (!/(^|\.)youtube\.com$/.test(location.hostname)) return;

  var HOME = '/feed/subscriptions';
  // Casa "/", "/shorts", "/shorts/<id>", "/feed/trending|explore|storefront", "/gaming", "/premium".
  var BLOCKED = /^\/(?:$|shorts(?:\/|$)|feed\/(?:trending|explore|storefront)\/?$|gaming\/?$|premium\/?$)/;

  var CSS = __TUBO_CSS__;

  // Preenchido pelo app nativo antes da página carregar:
  // { showComments, queue (app suporta fila), queueIds: [...], theater }
  function settings() {
    if (!window.__tubo) window.__tubo = { showComments: false };
    return window.__tubo;
  }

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
    paintQueueButtons();
    syncTheater(0);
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
    // Chips de filtro "Shorts" (busca, canais) não têm atributo estável: casa pelo texto.
    var chips = document.querySelectorAll('yt-chip-cloud-chip-renderer, chip-shape');
    for (var c = 0; c < chips.length; c++) {
      if (chips[c].textContent.trim() === 'Shorts') {
        var chip = chips[c].closest('yt-chip-cloud-chip-renderer') || chips[c];
        chip.style.display = 'none';
      }
    }
    addQueueButtons();
    watchTheaterAttribute();
    // Autoplay (próximo vídeo recomendado) sempre desligado.
    var toggle = document.querySelector('.ytp-autonav-toggle-button');
    if (toggle && toggle.getAttribute('aria-checked') === 'true') toggle.click();
  }

  // ---------- Fila: botão "+ Fila" nas miniaturas ----------
  var THUMB_SELECTOR = 'a#thumbnail[href*="/watch?v="], a[class*="ContentImage"][href*="/watch?v="], a[class*="content-image"][href*="/watch?v="]';
  var CARD_SELECTOR = 'yt-lockup-view-model, ytd-rich-item-renderer, ytd-video-renderer, ytd-grid-video-renderer, ytd-playlist-video-renderer, ytd-compact-video-renderer';

  function queueEnabled() { return settings().queue === true; }
  function queueIds() { return settings().queueIds || []; }

  function videoIdFrom(href) {
    try {
      var u = new URL(href, location.href);
      return u.pathname === '/watch' ? u.searchParams.get('v') : null;
    } catch (e) { return null; }
  }
  function text(el) { return el ? (el.getAttribute('title') || el.textContent || '').trim() : ''; }

  function cardInfo(anchor) {
    var id = videoIdFrom(anchor.href);
    if (!id) return null;
    var card = anchor.closest(CARD_SELECTOR) || anchor.parentElement;
    var title = text(card.querySelector('#video-title')) ||
      text(card.querySelector('h3 a, h3')) ||
      text(card.querySelector('a[class*="Title"]'));
    var channelEl = card.querySelector('ytd-channel-name a, a[href^="/@"]:not(:empty), a[href^="/channel/"]:not(:empty)');
    var channel = text(channelEl);
    if (!channel && /^\/@[^/]+/.test(location.pathname)) channel = decodeURIComponent(location.pathname.split('/')[1]);
    var m = (anchor.textContent || '').match(/\b\d{1,2}(?::\d{2}){1,2}\b/);
    return { id: id, title: title, channel: channel, duration: m ? m[0] : '' };
  }

  function addQueueButtons() {
    if (!queueEnabled()) return;
    var anchors = document.querySelectorAll(THUMB_SELECTOR);
    for (var i = 0; i < anchors.length; i++) {
      var a = anchors[i];
      if (a.closest('#movie_player')) continue;
      var card = a.closest(CARD_SELECTOR);
      var btn = a.querySelector(':scope > .tubo-q-btn');
      // Mix/playlist automática: o link só aponta pro primeiro vídeo, então não entra na fila.
      var isMix = /[?&]list=/.test(a.getAttribute('href') || '') && !(card && card.tagName === 'YTD-PLAYLIST-VIDEO-RENDERER');
      if (isMix) { if (btn) btn.remove(); continue; }
      if (!btn) {
        btn = document.createElement('span');
        btn.className = 'tubo-q-btn';
        btn.setAttribute('role', 'button');
        a.classList.add('tubo-q-host');
        // Algumas miniaturas já são absolutas (busca): só cria contexto se não houver.
        if (getComputedStyle(a).position === 'static') a.style.position = 'relative';
        a.appendChild(btn);
        if (card) card.setAttribute('tubo-card', '');
      }
      paintButton(btn, videoIdFrom(a.href));
    }
  }
  function paintButton(btn, id) {
    var queued = !!id && queueIds().indexOf(id) !== -1;
    if (btn.__tuboState === (id + queued)) return;
    btn.__tuboState = id + queued;
    btn.classList.toggle('is-queued', queued);
    btn.textContent = queued ? '✓ Na fila' : '+ Fila';
    btn.title = queued ? 'Remover da fila' : 'Adicionar à fila';
  }
  function paintQueueButtons() {
    var btns = document.querySelectorAll('.tubo-q-btn');
    for (var i = 0; i < btns.length; i++) {
      var a = btns[i].closest('a');
      if (a) paintButton(btns[i], videoIdFrom(a.href));
    }
    if (queueEnabled()) addQueueButtons();
  }
  window.__tuboSetQueue = function (ids) { settings().queueIds = ids || []; paintQueueButtons(); };

  // O clique no botão não pode abrir o vídeo: captura antes do YouTube.
  ['click', 'mousedown', 'mouseup', 'pointerdown', 'pointerup'].forEach(function (type) {
    window.addEventListener(type, function (e) {
      var btn = e.target && e.target.closest && e.target.closest('.tubo-q-btn');
      if (!btn) return;
      e.preventDefault();
      e.stopImmediatePropagation();
      if (type !== 'click') return;
      var info = cardInfo(btn.closest('a'));
      if (!info) return;
      // Feedback imediato; o app confirma devolvendo a lista.
      var ids = queueIds().slice(), at = ids.indexOf(info.id);
      if (at === -1) ids.push(info.id); else ids.splice(at, 1);
      settings().queueIds = ids;
      paintButton(btn, info.id);
      info.type = 'queueToggle';
      post(info);
    }, true);
  });

  // ---------- Modo teatro (sincronizado com o app) ----------
  var theaterObserved = null;
  function flexy() { return document.querySelector('ytd-watch-flexy'); }
  function syncTheater(tries) {
    var f = flexy();
    if (!f || location.pathname !== '/watch' || typeof settings().theater !== 'boolean') return;
    if (f.hasAttribute('theater') === settings().theater) return;
    var btn = document.querySelector('#movie_player .ytp-size-button');
    if (btn) btn.click();
    else if (tries < 15) setTimeout(function () { syncTheater(tries + 1); }, 300);
  }
  // Se o usuário apertar "t" ou o botão do player, o app acompanha.
  function watchTheaterAttribute() {
    var f = flexy();
    if (!f || f === theaterObserved) return;
    theaterObserved = f;
    new MutationObserver(function () {
      if (location.pathname !== '/watch' || typeof settings().theater !== 'boolean') return;
      var on = f.hasAttribute('theater');
      if (on === settings().theater) return;
      settings().theater = on;
      post({ type: 'theater', on: on });
    }).observe(f, { attributes: true, attributeFilter: ['theater'] });
  }

  // ---------- Vídeo atual e fim de vídeo (avanço da fila) ----------
  var playback = { key: null, endedFor: null };
  function watchPlayback(player, adShowing) {
    var urlId = location.pathname === '/watch' ? new URLSearchParams(location.search).get('v') : null;
    if (!urlId || adShowing || typeof player.getVideoData !== 'function') {
      if (!urlId) playback.key = null;
      return;
    }
    var data = player.getVideoData() || {};
    if (data.video_id !== urlId) return;
    var key = urlId + '|' + (data.title || '') + '|' + (data.author || '');
    if (key !== playback.key) {
      playback.key = key;
      post({ type: 'nowPlaying', id: urlId, title: data.title || '', channel: data.author || '' });
    }
    var ended = typeof player.getPlayerState === 'function' && player.getPlayerState() === 0;
    if (ended && playback.endedFor !== urlId) {
      playback.endedFor = urlId;
      post({ type: 'ended', id: urlId });
    } else if (!ended && playback.endedFor === urlId) {
      playback.endedFor = null; // reassistindo
    }
  }

  // Evento nativo de fim do <video>: chega antes de o YouTube trocar de vídeo (ex.: dentro de um Mix).
  document.addEventListener('ended', function (e) {
    var player = document.getElementById('movie_player');
    if (!player || !player.contains(e.target)) return;
    if (player.classList.contains('ad-showing') || player.classList.contains('ad-interrupting')) return;
    var urlId = location.pathname === '/watch' ? new URLSearchParams(location.search).get('v') : null;
    if (!urlId || playback.endedFor === urlId) return;
    playback.endedFor = urlId;
    post({ type: 'ended', id: urlId });
  }, true);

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
    watchPlayback(player, showing);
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
    setTimeout(function () { syncTheater(0); }, 400);
    clean();
    setTimeout(clean, 600);
    setTimeout(report, 500);
  });
  window.addEventListener('yt-page-data-updated', scheduleClean);
})();

"""##
}
