// =====================================================================
//  ParislifeRP : onglet « Revendications » du menu illégal, design « Mes missions »
//  Une carte par zone : qui la contrôle, quand elle est attaquable, prise de zone libre (GPS retiré).
//  Hors de React (comme missions.js) : lit les mêmes messages NUI que le menu
//  (groups:set, groups:updateOne, territories:cooldowns, player:set)
//  et utilise les mêmes callbacks (territories/waypoint, territories/assign).
// =====================================================================
(function () {
  var RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'resource';
  var groups = [], cooldowns = {}, myGroupId = null, player = null, timer = null;

  var I = function (d) {
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">' + d + '</svg>';
  };
  var ICONS = {
    snow: I('<path d="M12 2v20M4.9 4.9l14.2 14.2M2 12h20M4.9 19.1L19.1 4.9"/><path d="M9 3.5l3 2 3-2M9 20.5l3-2 3 2M3.5 9l2 3-2 3M20.5 9l-2 3 2 3"/>'),
    flask: I('<path d="M9 3h6M10 3v6L4.5 18.5A2 2 0 0 0 6.2 21.5h11.6a2 2 0 0 0 1.7-3L14 9V3"/><path d="M7 15h10"/>'),
    leaf: I('<path d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.5 19 2c1 2 2 4.2 2 8 0 5.5-4.8 10-10 10z"/><path d="M2 21c0-3 1.9-5.4 5.2-6"/>'),
    gem: I('<path d="M6 3h12l4 6-10 12L2 9z"/><path d="M2 9h20M12 21L8 9l4-6 4 6z"/>'),
    bank: I('<path d="M3 21h18M5 21V10M19 21V10M9 21V10M15 21V10M2 10l10-6 10 6z"/>'),
    key: I('<circle cx="8" cy="15" r="4"/><path d="M11 12l9-9M17 6l3 3M14 9l2 2"/>'),
    ammo: I('<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="3"/>'),
    box: I('<path d="M3 7l9-4 9 4v10l-9 4-9-4z"/><path d="M3 7l9 4 9-4M12 11v10"/>'),
    cross: I('<circle cx="12" cy="12" r="8"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>'),
    target: I('<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1"/>'),
    bomb: I('<circle cx="11" cy="14" r="7"/><path d="M15.5 8.5L18 6M17 3l1 1M21 7l-1-1M19 2v1.5M22 5h-1.5"/>'),
    pin: I('<path d="M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>'),
  };

  // mêmes zones que le menu (TerritoriesManager)
  var ZONES = [
    { id: 'coke_drugs', name: 'Coke', cat: 'Drogue', icon: 'snow' },
    { id: 'meth_drugs', name: 'Meth', cat: 'Drogue', icon: 'flask' },
    { id: 'weed_drugs', name: 'Weed', cat: 'Drogue', icon: 'leaf' },
    { id: 'crack_drugs', name: 'Crack', cat: 'Drogue', icon: 'gem' },
    { id: 'rev_pistolet', name: 'Revendication Pistolet', cat: 'Armes', icon: 'cross' },
    { id: 'rev_sns', name: 'Revendication SNS', cat: 'Armes', icon: 'target' },
    { id: 'ammo_pistolet', name: 'Munitions Pistolet', cat: 'Munitions', icon: 'ammo' },
    { id: 'ammo_lourdes', name: 'Munitions Lourdes', cat: 'Munitions', icon: 'box' },
    { id: 'bank_atm', name: 'Boîter ATM', cat: 'Divers', icon: 'bank' },
    { id: 'rich_district', name: 'Kit de crochetage', cat: 'Divers', icon: 'key' },
    { id: 'rev_c4', name: 'Revendication C4', cat: 'Divers', icon: 'bomb' },
  ];

  // logo de chaque zone (assets/zones/<id>.png)
  function img(z) { return 'assets/zones/' + z.id + '.png'; }

  function post(name, body) {
    return fetch('https://' + RES + '/' + name, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body || {}),
    }).then(function (r) { return r.json(); }).catch(function () { return null; });
  }
  function esc(t) {
    return String(t == null ? '' : t).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }
  function shortName(name) { return String(name || '').replace(/^\[(Cité|Groupe)\]\s*/, ''); }
  function fmt(sec) {
    sec = Math.max(0, Math.ceil(sec));
    var d = Math.floor(sec / 86400), h = Math.floor((sec % 86400) / 3600), m = Math.floor((sec % 3600) / 60), s = sec % 60;
    var p = function (n) { return (n < 10 ? '0' : '') + n; };
    if (d > 0) return d + ' j ' + h + ' h';
    return h > 0 ? h + ' h ' + p(m) + ' min' : (m > 0 ? m + ' min ' + p(s) + ' s' : s + ' s');
  }
  function controllerOf(id) {
    for (var i = 0; i < groups.length; i++) if ((groups[i].territories || []).indexOf(id) !== -1) return groups[i];
    return null;
  }
  function myGroup() {
    if (myGroupId != null) for (var i = 0; i < groups.length; i++) if (groups[i].id === myGroupId) return groups[i];
    var label = player && player.jobLabel;
    if (label) for (var j = 0; j < groups.length; j++) if (groups[j].name === label || shortName(groups[j].name) === shortName(label)) return groups[j];
    return null;
  }

  // ---------- éléments ----------
  var panel = document.createElement('div');
  panel.className = 'pl-rv-panel';
  panel.innerHTML =
    '<div class="pl-mym-scroll pl-rv-scroll"><div class="pl-mym-inner">' +
    '  <p class="pl-mym-intro">Les zones à contrôler en ville : qui les tient, quand elles sont attaquables.<br>' +
    '  Seul le <b class="pl-rv-lead">lead (boss)</b> peut lancer une attaque, accompagné de son équipe.</p>' +
    '  <div class="pl-mym-top"><div class="pl-mym-summary pl-rv-summary"></div></div>' +
    '  <div class="pl-mym-grid pl-rv-grid"></div>' +
    '</div></div>';
  var grid = panel.querySelector('.pl-rv-grid');
  var summary = panel.querySelector('.pl-rv-summary');

  grid.addEventListener('click', function (e) {
    var b = e.target.closest && e.target.closest('button[data-act]');
    if (!b || b.disabled) return;
    e.stopPropagation();
    var id = b.getAttribute('data-id');
    if (b.getAttribute('data-act') === 'take') { b.disabled = true; post('territories/assign', { groupId: 0, territoryId: id }); }
  });

  function render() {
    var mine = myGroup();
    var now = Date.now() / 1000;
    var free = 0, held = 0, mineN = 0;
    grid.innerHTML = ZONES.map(function (z) {
      var g = controllerOf(z.id);
      var isMine = g && mine && g.id === mine.id;
      if (!g) free++; else held++;
      if (isMine) mineN++;
      var left = cooldowns[z.id] ? cooldowns[z.id] - now : 0;
      var state, rows;
      if (!g) {
        rows = '<div class="pl-mym-row"><span>Contrôlée par</span><b class="ok-free">Personne · zone libre</b></div>';
        state = '<span class="pl-mym-state ready">🟢 Libre : prends-la avant les autres</span>';
      } else {
        rows = '<div class="pl-mym-row"><span>Contrôlée par</span><b class="' + (isMine ? 'pl-mym-gain' : '') + '">#' + g.rank + ' · ' + esc(shortName(g.name)) + (isMine ? ' (toi)' : '') + '</b></div>';
        state = left > 0
          ? '<span class="pl-mym-state wait" data-cd="' + z.id + '">⏳ Attaquable dans <b>' + fmt(left) + '</b></span>'
          : '<span class="pl-mym-state ' + (isMine ? 'ko' : 'ready') + '">' + (isMine ? '⚠️ Attaquable : défends ta zone' : '✅ Attaquable dès maintenant') + '</span>';
      }
      return '<div class="pl-mym-card' + (isMine ? ' pl-rv-mine' : '') + '">' +
        '<span class="pl-mym-bgicon pl-rv-bgimg" style="background-image:url(\'' + img(z) + '\')"></span>' +
        '<div class="pl-mym-head"><span class="pl-mym-icon pl-rv-logo" style="background-image:url(\'' + img(z) + '\')"></span>' +
        '<div class="pl-mym-name"><div>' + esc(z.name) + '</div><span class="pl-mym-cat">' + esc(z.cat) + '</span></div></div>' +
        '<div class="pl-mym-rows">' + rows + '</div>' +
        '<div class="pl-mym-status">' + state + '</div>' +
        '<div class="pl-rv-actions">' +
        (!g ? '<button type="button" class="pl-mym-go pl-rv-take" data-act="take" data-id="' + z.id + '">Prendre la zone</button>' : '') +
        '</div></div>';
    }).join('');
    summary.innerHTML = '<b>' + free + '</b> zone' + (free > 1 ? 's' : '') + ' libre' + (free > 1 ? 's' : '') +
      ' · ' + held + ' contrôlée' + (held > 1 ? 's' : '') +
      (mine ? ' · ton groupe en tient <b>' + mineN + '</b>' : '');
  }

  // compte à rebours (sans tout redessiner)
  function tick() {
    var now = Date.now() / 1000, redraw = false;
    Array.prototype.forEach.call(grid.querySelectorAll('[data-cd]'), function (el) {
      var left = (cooldowns[el.getAttribute('data-cd')] || 0) - now;
      if (left <= 0) redraw = true;
      else el.querySelector('b').textContent = fmt(left);
    });
    if (redraw) render();
  }

  // ---------- données (mêmes messages que le menu React) ----------
  window.addEventListener('message', function (e) {
    var d = e.data || {};
    if (d.type === 'groups:set' && Array.isArray(d.groups)) {
      groups = d.groups;
      if (typeof d.myGroupId !== 'undefined') myGroupId = d.myGroupId;
      render();
    } else if (d.type === 'groups:updateOne' && d.group && typeof d.group.id === 'number') {
      var found = false;
      for (var i = 0; i < groups.length; i++) if (groups[i].id === d.group.id) { groups[i] = d.group; found = true; }
      if (!found) groups.push(d.group);
      render();
    } else if (d.type === 'territories:cooldowns' && d.cooldowns) {
      cooldowns = d.cooldowns;
      render();
    } else if (d.type === 'player:set' && d.info) {
      player = d.info;
      render();
    } else if (d.type === 'ui:setOpen') {
      clearInterval(timer);
      if (d.value) timer = setInterval(tick, 1000);
    }
  });

  // ---------- insertion dans le menu ----------
  function ensure() {
    var surface = document.querySelector('#root .app-surface');
    if (surface && !surface.contains(panel)) { surface.appendChild(panel); render(); }
  }
  var queued = false;
  new MutationObserver(function () {
    if (queued) return;
    queued = true;
    requestAnimationFrame(function () { queued = false; ensure(); });
  }).observe(document.documentElement, { childList: true, subtree: true });
  ensure();
})();
