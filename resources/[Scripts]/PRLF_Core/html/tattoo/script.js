// Salon de tatouage — tourne dans un cadre (iframe) de l'interface du PRLF_Core
function resourceName() {
    if (typeof GetParentResourceName === 'function') return GetParentResourceName();
    return window.parent.GetParentResourceName();
}

const $ = (id) => document.getElementById(id);
const prompt = $('prompt');
const shop = $('shop');

// Images d'aperçu des tatouages (dépôt public, même source que la base)
const IMG_URL = (path) => `https://raw.githubusercontent.com/Ekinoxx0/txds-tattoo/main/${path}`;

const ZONE_NAMES = {
    ZONE_HEAD: 'Tête', ZONE_TORSO: 'Torse',
    ZONE_LEFT_ARM: 'Bras gauche', ZONE_RIGHT_ARM: 'Bras droit',
    ZONE_LEFT_LEG: 'Jambe gauche', ZONE_RIGHT_LEG: 'Jambe droite',
};

const S = { tattoos: [], zones: [], zone: null, buy: [], remove: [], max: 3, busy: false };
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const euro = (n) => Number(n || 0).toLocaleString('fr-FR') + ' €';

function post(name, body = {}) {
    return fetch(`https://${resourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    }).catch(() => {});
}

const find = (hash) => S.tattoos.find((t) => t.hash === hash);
const total = () => S.buy.reduce((sum, h) => sum + ((find(h) || {}).price || 0), 0);

function sendPreview() {
    post('tattoo_preview_set', { buy: S.buy, remove: S.remove });
}

/* ---------- Compteurs + bouton Valider ---------- */
function renderCounters() {
    $('tCountZones').textContent = `Tatouages : ${S.buy.length}/${S.max}`;
    $('tCountList').textContent = `Sélectionnez un tatouage ${S.buy.length}/${S.max} :`;

    const v = $('tValidate');
    const changes = S.buy.length + S.remove.length;
    v.disabled = S.busy || changes === 0;
    if (S.busy) $('tValidateLabel').textContent = 'Paiement…';
    else if (S.buy.length) $('tValidateLabel').textContent = `Valider · ${euro(total())}`;
    else if (S.remove.length) $('tValidateLabel').textContent = 'Valider (retrait)';
    else $('tValidateLabel').textContent = 'Valider';

    // zones qui contiennent une sélection
    document.querySelectorAll('.t-part').forEach((p) => {
        const z = p.dataset.zone;
        const has = S.buy.concat(S.remove).some((h) => (find(h) || {}).zone === z);
        p.classList.toggle('has-selection', has);
    });
}

/* ---------- Page 2 : grille ---------- */
function renderGrid() {
    const list = S.tattoos.filter((t) => t.zone === S.zone);
    $('tZoneName').textContent = `${ZONE_NAMES[S.zone] || S.zone} · ${list.length} tatouage(s)`;

    if (!list.length) {
        $('tGrid').innerHTML = '<div class="t-empty">Aucun tatouage disponible pour cette zone.</div>';
        return;
    }

    $('tGrid').innerHTML = list.map((t) => {
        let cls = 't-card';
        let tag = euro(t.price);
        if (t.owned) {
            cls += S.remove.includes(t.hash) ? ' remove' : ' owned';
            tag = S.remove.includes(t.hash) ? 'À retirer' : 'Possédé';
        } else if (S.buy.includes(t.hash)) {
            cls += ' selected';
        }
        return `
            <div class="${cls}" data-hash="${esc(t.hash)}" title="${esc(t.label)}">
                ${t.img
                    ? `<img src="${esc(IMG_URL(t.img))}" alt="" loading="lazy" onerror="this.outerHTML='<span class=&quot;t-q&quot;>?</span>'">`
                    : '<span class="t-q">?</span>'}
                <div class="t-price">${tag}</div>
            </div>`;
    }).join('');
}

function toggle(hash) {
    const t = find(hash);
    if (!t || S.busy) return;
    if (t.owned) {
        const i = S.remove.indexOf(hash);
        if (i >= 0) S.remove.splice(i, 1); else S.remove.push(hash);
    } else {
        const i = S.buy.indexOf(hash);
        if (i >= 0) S.buy.splice(i, 1);
        else if (S.buy.length < S.max) S.buy.push(hash);
        else return; // maximum atteint
    }
    renderGrid();
    renderCounters();
    sendPreview();
}

/* ---------- Navigation ---------- */
function openZone(zone) {
    S.zone = zone;
    $('pageZones').classList.add('hidden');
    $('pageList').classList.remove('hidden');
    $('tGrid').scrollTop = 0;
    renderGrid();
    post('tattoo_zone', { zone });
}

function backToZones() {
    $('pageList').classList.add('hidden');
    $('pageZones').classList.remove('hidden');
    post('tattoo_zone', { zone: 'ZONE_TORSO' });
}

function reset() {
    if (S.busy) return;
    S.buy = [];
    S.remove = [];
    renderCounters();
    if (!$('pageList').classList.contains('hidden')) renderGrid();
    sendPreview();
}

function validate() {
    if (S.busy || (S.buy.length + S.remove.length) === 0) return;
    S.busy = true;
    renderCounters();
    post('tattoo_validate', { buy: S.buy, remove: S.remove });
}

function close(notify = true) {
    if (shop.classList.contains('hidden')) return;
    shop.classList.add('hidden');
    if (notify) post('tattoo_close');
}

document.querySelectorAll('.t-part').forEach((p) => {
    p.addEventListener('click', () => openZone(p.dataset.zone));
    p.addEventListener('mouseenter', () => {
        const n = S.tattoos.filter((t) => t.zone === p.dataset.zone).length;
        $('tZoneLabel').textContent = `${ZONE_NAMES[p.dataset.zone] || ''} · ${n} tatouage(s)`;
    });
    p.addEventListener('mouseleave', () => { $('tZoneLabel').textContent = 'Survole une partie du corps'; });
});
$('tGrid').addEventListener('click', (e) => { const c = e.target.closest('.t-card'); if (c) toggle(c.dataset.hash); });
$('tBack').addEventListener('click', backToZones);
$('tReset').addEventListener('click', reset);
$('tView').addEventListener('click', () => post('tattoo_view'));
$('tValidate').addEventListener('click', validate);
shop.addEventListener('click', (e) => { if (e.target.closest('[data-close]')) close(); });

document.addEventListener('keydown', (e) => {
    if (shop.classList.contains('hidden')) return;
    if (e.key === 'Escape') {
        if (!$('pageList').classList.contains('hidden')) backToZones();
        else close();
    } else if (e.key === 'Enter') validate();
    else if (e.key.toLowerCase() === 'c') post('tattoo_view');
});

/* ---------- Messages Lua ---------- */
window.addEventListener('message', (event) => {
    const d = event.data;
    if (!d || !d.action) return;

    if (d.action === 'showPrompt') {
        $('promptKey').innerText = d.key || 'E';
        $('promptLabel').innerText = d.label || 'Salon de tatouage';
        prompt.style.left = `${d.x * 100}%`;
        prompt.style.top = `${d.y * 100}%`;
        prompt.classList.remove('hidden');
    } else if (d.action === 'hidePrompt') {
        prompt.classList.add('hidden');
    } else if (d.action === 'tattooOpen') {
        S.tattoos = (d.tattoos || []).sort((a, b) => a.label.localeCompare(b.label, 'fr'));
        S.zones = d.zones || [];
        S.max = d.max || 3;
        S.buy = [];
        S.remove = [];
        S.busy = false;
        $('pageList').classList.add('hidden');
        $('pageZones').classList.remove('hidden');
        renderCounters();
        shop.classList.remove('hidden');
        window.focus();
    } else if (d.action === 'tattooUpdate') {
        // après validation : liste à jour, sélection vidée
        S.tattoos = (d.tattoos || []).sort((a, b) => a.label.localeCompare(b.label, 'fr'));
        S.buy = [];
        S.remove = [];
        S.busy = false;
        renderCounters();
        if (!$('pageList').classList.contains('hidden')) renderGrid();
    } else if (d.action === 'tattooUnlock') {
        S.busy = false;
        renderCounters();
    } else if (d.action === 'tattooClose') {
        close(false);
    }
});

/* ---------- Rotation du personnage (cliquer-glisser, comme le magasin de vêtements) ---------- */
(() => {
    const layer = document.getElementById('rotateLayer');
    let dragging = false, lastX = 0, pending = 0, timer = null;

    function flush() {
        timer = null;
        if (pending !== 0) {
            post('tattoo_rotate', { dx: pending });
            pending = 0;
        }
    }

    layer.addEventListener('mousedown', (e) => {
        if (e.button !== 0) return;
        dragging = true;
        lastX = e.clientX;
        layer.classList.add('dragging');
    });
    window.addEventListener('mousemove', (e) => {
        if (!dragging) return;
        pending += e.clientX - lastX;
        lastX = e.clientX;
        if (!timer) timer = setTimeout(flush, 30);
    });
    window.addEventListener('mouseup', () => {
        if (!dragging) return;
        dragging = false;
        layer.classList.remove('dragging');
        flush();
    });
    // Molette sur la zone libre : petite rotation aussi
    layer.addEventListener('wheel', (e) => { post('tattoo_rotate', { dx: e.deltaY > 0 ? 25 : -25 }); });
})();
