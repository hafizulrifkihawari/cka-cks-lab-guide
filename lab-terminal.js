/* Lab terminal — a docked browser terminal for the lab tutorials.
   Each tab is an iframe of the local ttyd server that start.sh runs:
     http://127.0.0.1:7681/?arg=<target>   (kube-lab/term.sh checks <target>)
   The VMs stay on the Mac (multipass). Nothing runs in the browser itself.
   Also adds a "copy to terminal" button to each bash code block. It copies the
   command and focuses the terminal; it never types into the terminal for you.
   Classic script, no build step. Usage: initLabTerminal({ guide: 'cka' }); */
(function () {
  'use strict';

  var TTYD = 'http://127.0.0.1:7681/';
  var TARGETS = {
    cka: ['cp', 'w1', 'w2', 'host'],
    cks: ['single', 'cks-cp', 'cks-w1', 'host'],
    sim: ['cp', 'w1', 'w2', 'cks-cp', 'cks-w1', 'host']
  };

  var CFG = null, SKEY = '', state = null;
  var panelEl, bodyEl, tabsEl, offlineEl, fabEl;
  var frames = {};
  var online = null;

  function load() {
    var s = { open: false, height: 340, tab: null };
    try { Object.assign(s, JSON.parse(localStorage.getItem(SKEY) || '{}')); } catch (e) { }
    return s;
  }

  function save() {
    try { localStorage.setItem(SKEY, JSON.stringify(state)); } catch (e) { }
  }

  function initLabTerminal(opts) {
    CFG = Object.assign({ guide: 'cka' }, opts || {});
    SKEY = CFG.guide + '-term';
    state = load();
    var targets = TARGETS[CFG.guide] || TARGETS.cka;
    if (targets.indexOf(state.tab) < 0) state.tab = targets[0];
    injectStyles();
    buildPanel(targets);
    addCopyButtons();
    document.addEventListener('keydown', function (e) {
      if (e.ctrlKey && e.key === '`') { e.preventDefault(); toggle(); }
    });
    if (state.open) open();
  }

  /* ---------------------------------------------------------------- panel */

  function buildPanel(targets) {
    fabEl = el('button', 'lt-fab', '⌨ Terminal');
    fabEl.title = 'Open the lab terminal (Ctrl+`)';
    fabEl.onclick = toggle;
    document.body.appendChild(fabEl);

    panelEl = el('div', 'lt-panel');
    var grip = el('div', 'lt-grip');
    grip.title = 'Drag to resize';
    grip.addEventListener('pointerdown', startResize);

    var bar = el('div', 'lt-bar');
    tabsEl = el('div', 'lt-tabs');
    targets.forEach(function (t) {
      var b = el('button', 'lt-tab', t === 'host' ? 'host · lab.sh' : t);
      b.dataset.target = t;
      b.onclick = function () { select(t); };
      tabsEl.appendChild(b);
    });
    var reload = el('button', 'lt-btn', '↻');
    reload.title = 'Reconnect this tab';
    reload.onclick = function () { reconnect(state.tab); };
    var close = el('button', 'lt-btn', '✕');
    close.title = 'Hide (Ctrl+`)';
    close.onclick = hide;
    bar.appendChild(tabsEl);
    bar.appendChild(reload);
    bar.appendChild(close);

    bodyEl = el('div', 'lt-body');
    offlineEl = el('div', 'lt-offline');
    offlineEl.innerHTML =
      '<strong>The terminal server is not running.</strong>' +
      '<p>Start the guides with the terminal from the repo folder:</p>' +
      '<pre><code>brew install ttyd   # once\n./start.sh</code></pre>' +
      '<p>Then build the cluster in the <em>host</em> tab, or in your own terminal:</p>' +
      '<pre><code>bash kube-lab/lab.sh up ' + (CFG.guide === 'cks' ? 'single' : CFG.guide === 'sim' ? 'cka   # or: up cks' : 'cka') +
      '</code></pre>';
    var retry = el('button', 'lt-btn lt-retry', 'Try again');
    retry.onclick = function () { online = null; open(); };
    offlineEl.appendChild(retry);
    bodyEl.appendChild(offlineEl);

    panelEl.appendChild(grip);
    panelEl.appendChild(bar);
    panelEl.appendChild(bodyEl);
    document.body.appendChild(panelEl);
  }

  function toggle() {
    if (panelEl.classList.contains('open')) hide(); else open();
  }

  function open() {
    panelEl.classList.add('open');
    fabEl.classList.add('hidden');
    applyHeight();
    state.open = true;
    save();
    probe().then(function (ok) {
      offlineEl.style.display = ok ? 'none' : 'block';
      if (ok) select(state.tab);
    });
  }

  function hide() {
    panelEl.classList.remove('open');
    fabEl.classList.remove('hidden');
    document.body.style.paddingBottom = '';
    state.open = false;
    save();
  }

  function select(target) {
    state.tab = target;
    save();
    Array.prototype.forEach.call(tabsEl.children, function (b) {
      b.classList.toggle('active', b.dataset.target === target);
    });
    if (online === false) return;
    if (!frames[target]) {
      var f = document.createElement('iframe');
      f.className = 'lt-frame';
      f.title = 'Terminal: ' + target;
      f.src = TTYD + '?arg=' + encodeURIComponent(target);
      frames[target] = f;
      bodyEl.appendChild(f);
    }
    Object.keys(frames).forEach(function (k) {
      frames[k].style.display = k === target ? 'block' : 'none';
    });
    frames[target].focus();
  }

  function reconnect(target) {
    if (frames[target]) {
      frames[target].remove();
      delete frames[target];
    }
    online = null;
    open();
  }

  // An opaque no-cors fetch resolves when ttyd answers and rejects when nothing listens.
  function probe() {
    if (online !== null) return Promise.resolve(online);
    return fetch(TTYD, { mode: 'no-cors', cache: 'no-store' })
      .then(function () { online = true; return true; })
      .catch(function () { online = false; return false; });
  }

  function applyHeight() {
    var max = Math.round(window.innerHeight * 0.8);
    var h = Math.max(160, Math.min(state.height, max));
    panelEl.style.height = h + 'px';
    document.body.style.paddingBottom = h + 'px';
  }

  function startResize(e) {
    e.preventDefault();
    var startY = e.clientY, startH = panelEl.offsetHeight;
    panelEl.classList.add('resizing');
    function move(ev) {
      state.height = startH + (startY - ev.clientY);
      applyHeight();
    }
    function up() {
      panelEl.classList.remove('resizing');
      document.removeEventListener('pointermove', move);
      document.removeEventListener('pointerup', up);
      save();
    }
    document.addEventListener('pointermove', move);
    document.addEventListener('pointerup', up);
  }

  /* --------------------------------------------------------- copy buttons */

  function addCopyButtons() {
    document.querySelectorAll('pre').forEach(function (pre) {
      var lang = pre.querySelector('.lang');
      var code = pre.querySelector('code');
      if (!code || !lang || !/^(bash|sh|shell)$/i.test(lang.textContent.trim())) return;
      var b = el('button', 'lt-copy', '⧉ to terminal');
      b.title = 'Copy, then open the terminal. Paste with Cmd+V.';
      b.onclick = function () {
        copy(code.innerText).then(function () {
          b.textContent = '✓ copied — paste with ⌘V';
          setTimeout(function () { b.textContent = '⧉ to terminal'; }, 2200);
          if (!panelEl.classList.contains('open')) open();
          else if (frames[state.tab]) frames[state.tab].focus();
        });
      };
      pre.classList.add('lt-has-copy');
      pre.appendChild(b);
    });
  }

  function copy(text) {
    if (navigator.clipboard && window.isSecureContext) {
      return navigator.clipboard.writeText(text).catch(function () { return legacyCopy(text); });
    }
    return Promise.resolve(legacyCopy(text));
  }

  function legacyCopy(text) {
    var ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    try { document.execCommand('copy'); } catch (e) { }
    ta.remove();
  }

  /* --------------------------------------------------------------- helpers */

  function el(tag, cls, text) {
    var n = document.createElement(tag);
    if (cls) n.className = cls;
    if (text) n.textContent = text;
    return n;
  }

  function injectStyles() {
    var css =
      '.lt-fab{position:fixed;right:84px;bottom:26px;z-index:900;padding:8px 14px;border-radius:999px;' +
      'border:1px solid var(--border);background:var(--code-bg);color:var(--text);font:600 13px/1 system-ui,sans-serif;' +
      'cursor:pointer;box-shadow:0 2px 8px rgba(0,0,0,.18)}' +
      '.lt-fab.hidden{display:none}' +
      '.lt-panel{position:fixed;left:0;right:0;bottom:0;z-index:950;display:none;flex-direction:column;' +
      'background:#111418;border-top:1px solid var(--border);box-shadow:0 -4px 16px rgba(0,0,0,.25)}' +
      '.lt-panel.open{display:flex}' +
      '.lt-panel.resizing .lt-frame{pointer-events:none}' +
      '.lt-grip{height:6px;cursor:ns-resize;background:transparent}' +
      '.lt-grip:hover{background:var(--blue)}' +
      '.lt-bar{display:flex;align-items:center;gap:6px;padding:4px 8px;background:#1b1f24;' +
      'border-bottom:1px solid #2b3036}' +
      '.lt-tabs{display:flex;gap:4px;flex:1;overflow-x:auto}' +
      '.lt-tab,.lt-btn{border:1px solid #2b3036;background:transparent;color:#c9d1d9;padding:4px 10px;' +
      'border-radius:6px;font:12px/1.4 ui-monospace,Menlo,monospace;cursor:pointer;white-space:nowrap}' +
      '.lt-tab.active{background:#2d333b;color:#fff;border-color:#444c56}' +
      '.lt-btn:hover,.lt-tab:hover{background:#2d333b}' +
      '.lt-body{position:relative;flex:1;min-height:0}' +
      '.lt-frame{position:absolute;inset:0;width:100%;height:100%;border:0;background:#111418}' +
      '.lt-offline{display:none;padding:16px 20px;color:#c9d1d9;font:14px/1.5 system-ui,sans-serif;' +
      'overflow:auto;height:100%;box-sizing:border-box}' +
      '.lt-offline pre{background:#1b1f24;padding:8px 12px;border-radius:6px;margin:6px 0 10px}' +
      '.lt-offline code{color:#e6edf3}' +
      '.lt-retry{margin-top:4px}' +
      'pre.lt-has-copy{position:relative}' +
      '.lt-copy{position:absolute;bottom:6px;right:8px;padding:2px 8px;border-radius:6px;' +
      'border:1px solid var(--border);background:var(--bg);color:var(--muted);' +
      'font:11px/1.6 system-ui,sans-serif;cursor:pointer;opacity:0;transition:opacity .15s}' +
      'pre.lt-has-copy:hover .lt-copy,.lt-copy:focus{opacity:1}' +
      '@media (hover:none){.lt-copy{opacity:1}}';
    var s = document.createElement('style');
    s.textContent = css;
    document.head.appendChild(s);
  }

  window.initLabTerminal = initLabTerminal;
})();
