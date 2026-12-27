// =====================================================================
//  GARDE À VUE : panneau policier, HUD du gardé à vue, bulle « E »
//  Design repris du lecteur PMMS (noir transparent, anneau bleu)
// =====================================================================
(() => {
    const root = document.getElementById('gavRoot');
    if (!root) return;

    const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'PRLF_discordRPC';
    const post = (name, body = {}) => fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    }).then((r) => r.json()).catch(() => null);

    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const mmss = (sec) => {
        sec = Math.max(0, Math.floor(sec));
        const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60), s = sec % 60;
        return h > 0 ? `${h}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}` : `${m}:${String(s).padStart(2, '0')}`;
    };

    root.innerHTML = `
      <div class="gav-panel" id="gavPanel" hidden role="dialog" aria-label="Garde à vue">
        <div class="gav-tag">Garde à vue · <span id="gavStation"></span></div>

        <section id="gavDetainees" hidden>
          <div class="gav-list" id="gavList"></div>
        </section>

        <header class="gav-header">
          <div class="gav-header-left">
            <select class="gav-select empty" id="gavTarget" aria-label="Cible"></select>
            <select class="gav-select empty" id="gavCell" aria-label="Cellule"></select>
          </div>
          <button type="button" class="gav-btn-main" id="gavPlace" disabled><span>Placer en GAV</span></button>
        </header>

        <section class="gav-shell" aria-label="Durée">
          <div class="gav-transport">
            <button type="button" class="gav-tx" data-step="-5">−5 min</button>
            <div class="gav-dial"><b id="gavDialVal">10</b><small>MINUTES</small></div>
            <button type="button" class="gav-tx" data-step="5">+5 min</button>
          </div>
          <div class="gav-seek">
            <button type="button" class="gav-seek-btn" data-step="-1" aria-label="-1 minute">−1</button>
            <span class="gav-time l">1 min</span>
            <input type="range" class="gav-range" id="gavRange" min="1" max="180" value="10" aria-label="Durée en minutes">
            <span class="gav-time" id="gavMax">180 min</span>
            <button type="button" class="gav-seek-btn" data-step="1" aria-label="+1 minute">+1</button>
          </div>
          <div class="gav-presets" id="gavPresets"></div>
          <div class="gav-msg" id="gavMsg"></div>
        </section>

        <footer class="gav-footer">
          <button type="button" class="gav-text-btn" id="gavToggleList">Détenus <span class="gav-count" id="gavCount">0</span></button>
          <button type="button" class="gav-close" id="gavClose">Fermer</button>
          <button type="button" class="gav-text-btn" id="gavRefresh">Actualiser</button>
        </footer>
      </div>

      <div class="gav-hud" id="gavHud" hidden>
        <div class="gav-tag">Garde à vue <span id="gavHudCell"></span></div>
        <div class="gav-hud-bar">
          <span class="gav-time big" id="gavHudLeft">0:00</span>
          <div class="gav-progress"><i id="gavHudFill"></i></div>
          <span class="gav-time" id="gavHudTotal">0:00</span>
        </div>
      </div>

      <div class="gav-prompt off" id="gavPrompt"><div class="gav-key" id="gavPromptKey">E</div><div class="gav-prompt-txt" id="gavPromptTxt">Garde à vue</div></div>
    `;

    const $ = (id) => document.getElementById(id);
    const panel = $('gavPanel'), selTarget = $('gavTarget'), selCell = $('gavCell'), range = $('gavRange');

    let st = { station: null, players: [], cells: [], detainees: [], max: 180, presets: [] };
    let minutes = 10;
    let busy = false;

    // ---------------- Rendu ----------------
    function setMinutes(v) {
        minutes = Math.min(st.max, Math.max(1, Math.round(Number(v) || 1)));
        range.value = minutes;
        range.style.setProperty('--pct', `${((minutes - 1) / Math.max(1, st.max - 1)) * 100}%`);
        $('gavDialVal').textContent = minutes;
        document.querySelectorAll('#gavPresets .gav-chip').forEach((c) => c.classList.toggle('on', Number(c.dataset.min) === minutes));
        updatePlace();
    }

    function fillSelect(sel, placeholder, items, keep) {
        const prev = keep ? sel.value : '';
        sel.innerHTML = `<option value="">${esc(placeholder)}</option>` + items.map((it) =>
            `<option value="${esc(it.value)}"${it.disabled ? ' disabled' : ''}>${esc(it.label)}</option>`).join('');
        if (prev && items.some((it) => String(it.value) === prev && !it.disabled)) sel.value = prev;
        sel.classList.toggle('empty', !sel.value);
    }

    function renderSelects(keep) {
        fillSelect(selTarget, st.players.length ? 'Sélectionner la cible…' : 'Aucune personne à proximité',
            st.players.map((p) => ({ value: p.id, label: `${p.name} (${p.id})` })), keep);
        fillSelect(selCell, 'Sélectionner la cellule…',
            st.cells.map((c) => ({ value: c.index, label: c.occupied ? `${c.label} — occupée` : c.label, disabled: c.occupied })), keep);
    }

    function renderList() {
        const list = $('gavList');
        const n = st.detainees.length;
        $('gavCount').textContent = n;
                if (!n) { list.innerHTML = '<div class="gav-empty">Personne en cellule dans ce poste.</div>'; return; }
        list.innerHTML = st.detainees.map((d) => `
          <div class="gav-row">
            <span class="gav-row-name">${esc(d.name)}<small>${d.id ? '#' + esc(d.id) : 'hors ligne'}</small></span>
            <span class="gav-row-cell">${esc(d.cell)}</span>
            <span class="gav-row-time">${esc(d.time)} min</span>
            <button type="button" class="gav-row-btn" data-release="${esc(d.key)}">Libérer</button>
          </div>`).join('');
    }

    function renderPresets() {
        $('gavPresets').innerHTML = st.presets.filter((m) => m <= st.max)
            .map((m) => `<button type="button" class="gav-chip" data-min="${m}">${m} min</button>`).join('');
    }

    function updatePlace() {
        $('gavPlace').disabled = busy || !selTarget.value || !selCell.value;
    }

    function msg(t) { $('gavMsg').textContent = t || ''; }

    function applyData(d, keep) {
        st = { ...st, ...d };
        $('gavStation').textContent = st.stationLabel || '';
        range.max = st.max;
        $('gavMax').textContent = `${st.max} min`;
        renderPresets();
        renderSelects(keep);
        renderList();
        setMinutes(minutes);
    }

    function close(notify = true) {
        panel.hidden = true;
        msg('');
        if (notify) post('gav_close');
    }

    // ---------------- Événements UI ----------------
    root.addEventListener('click', async (e) => {
        const step = e.target.closest('[data-step]');
        if (step) return setMinutes(minutes + Number(step.dataset.step));

        const chip = e.target.closest('.gav-chip');
        if (chip) return setMinutes(Number(chip.dataset.min));

        const rel = e.target.closest('[data-release]');
        if (rel && !busy) {
            busy = true; rel.disabled = true;
            const res = await post('gav_release', { key: rel.dataset.release });
            busy = false;
            if (res && res.data) applyData(res.data, true);
            if (res && res.error) msg(res.error);
            return;
        }
    });

    range.addEventListener('input', () => setMinutes(range.value));
    selTarget.addEventListener('change', () => { selTarget.classList.toggle('empty', !selTarget.value); msg(''); updatePlace(); });
    selCell.addEventListener('change', () => { selCell.classList.toggle('empty', !selCell.value); msg(''); updatePlace(); });

    $('gavToggleList').addEventListener('click', () => {
        const sec = $('gavDetainees');
        sec.hidden = !sec.hidden;
        $('gavToggleList').classList.toggle('on', !sec.hidden);
    });

    $('gavRefresh').addEventListener('click', async () => {
        const res = await post('gav_refresh');
        if (res && res.data) applyData(res.data, true);
    });

    $('gavPlace').addEventListener('click', async () => {
        if (busy) return;
        busy = true; updatePlace();
        const res = await post('gav_place', { target: Number(selTarget.value), cell: Number(selCell.value), time: minutes });
        busy = false;
        if (res && res.ok) return close(false);
        if (res && res.data) applyData(res.data, true);
        msg((res && res.error) || 'Action impossible.');
        updatePlace();
    });

    $('gavClose').addEventListener('click', () => close());
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !panel.hidden) close(); });

    // ---------------- HUD gardé à vue ----------------
    let hudTimer = null, hudLeft = 0, hudTotal = 0;
    function hudTick() {
        $('gavHudLeft').textContent = mmss(hudLeft);
        $('gavHudFill').style.width = `${hudTotal > 0 ? ((hudTotal - hudLeft) / hudTotal) * 100 : 0}%`;
    }
    function hudShow(d) {
        hudLeft = Number(d.left) || 0;
        hudTotal = Math.max(hudLeft, Number(d.total) || hudLeft);
        $('gavHudCell').textContent = d.cell || '';
        $('gavHudTotal').textContent = mmss(hudTotal);
        $('gavHud').hidden = false;
        hudTick();
        clearInterval(hudTimer);
        hudTimer = setInterval(() => { hudLeft = Math.max(0, hudLeft - 1); hudTick(); }, 1000);
    }
    function hudHide() { clearInterval(hudTimer); $('gavHud').hidden = true; }

    // ---------------- Messages Lua ----------------
    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || !d.action || d.action.indexOf('gav') !== 0) return;

        switch (d.action) {
            case 'gavOpen':
                minutes = Number(d.data && d.data.defaultTime) || minutes;
                $('gavDetainees').hidden = true;
                $('gavToggleList').classList.remove('on');
                msg('');
                selTarget.value = ''; selCell.value = '';
                applyData(d.data || {}, false);
                panel.hidden = false;
                window.focus();
                break;
            case 'gavClose': close(false); break;
            case 'gavHudShow': hudShow(d); break;
            case 'gavHudSync': hudLeft = Number(d.left) || 0; hudTick(); break;
            case 'gavHudHide': hudHide(); break;
            case 'gavPromptShow': {
                const p = $('gavPrompt');
                if (d.key) $('gavPromptKey').textContent = d.key;
                if (d.label) $('gavPromptTxt').textContent = d.label;
                p.style.left = `${d.x * 100}%`;
                p.style.top = `${d.y * 100}%`;
                p.classList.remove('off');
                break;
            }
            case 'gavPromptHide': $('gavPrompt').classList.add('off'); break;
        }
    });
})();
