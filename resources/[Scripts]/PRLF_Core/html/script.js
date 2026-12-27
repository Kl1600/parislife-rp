// =====================================================================
//  PROMPTS « E » — un par module (location, péage, événements...)
//  pour qu'ils ne se cachent pas les uns les autres
// =====================================================================
const promptTemplate = document.getElementById('prompt');
const prompts = {};

function getPrompt(id) {
    id = id || 'default';
    if (!prompts[id]) {
        const el = promptTemplate.cloneNode(true);
        el.removeAttribute('id');
        el.dataset.module = id;
        document.body.appendChild(el);
        prompts[id] = el;
    }
    return prompts[id];
}

function showPrompt(data) {
    const el = getPrompt(data.id);
    const keyEl = el.querySelector('.key');
    if (data.key === '') {
        keyEl.style.display = 'none';
    } else {
        keyEl.style.display = 'flex';
        keyEl.innerText = data.key || 'E';
    }
    el.querySelector('.text').innerText = data.label || 'Interagir';
    el.style.left = `${data.x * 100}%`;
    el.style.top = `${data.y * 100}%`;
    el.classList.remove('hidden');
}

function hidePrompt(data) {
    const el = prompts[data.id || 'default'];
    if (el) el.classList.add('hidden');
}

// =====================================================================
//  MENU DE LOCATION (même design que la supérette)
// =====================================================================
const menu = document.getElementById('locMenu');
const catsEl = document.getElementById('lcCats');
const gridEl = document.getElementById('lcGrid');
const rentBtn = document.getElementById('lcRent');

const ICONS = {
    Voitures: '<path d="M4 16v-3l2-5h12l2 5v3M4 16h16M4 16v2h2.5v-2M17.5 16v2H20v-2"/><circle cx="7.5" cy="13" r="0.6"/><circle cx="16.5" cy="13" r="0.6"/>',
    Motos: '<circle cx="5.5" cy="16" r="3"/><circle cx="18.5" cy="16" r="3"/><path d="M5.5 16l4-6h5l4 6M9.5 10 8 7H6M14.5 10l1.5-3h2.5"/>',
    Bateaux: '<path d="M3 17c1.5 1.3 3 1.3 4.5 0s3-1.3 4.5 0 3 1.3 4.5 0 3-1.3 4.5 0M5 14l1-4h12l1 4M9 10V6h5l2 4"/>',
};

let state = { categories: [], tab: 0, sel: 0, busy: false };

function post(name, data = {}) {
    return fetch(`https://${GetParentResourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data),
    }).catch(() => {});
}

function escapeHtml(s) {
    return String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

function formatPrice(n) {
    return Number(n || 0).toLocaleString('fr-FR') + ' €';
}

// Photo : html/img/<nom>.png|.jpg|.jpeg|.webp, ou le champ "image" de la config
function photoCandidates(v) {
    return v.image ? [`img/${v.image}`] : ['png', 'jpg', 'jpeg', 'webp'].map((ext) => `img/${v.name}.${ext}`);
}

// Met la photo du véhicule dans « box » (sinon l'icône de la catégorie reste)
function fillMedia(box, v, catName) {
    box.innerHTML = `<svg class="lc-icon" viewBox="0 0 24 24">${ICONS[catName] || ICONS.Voitures}</svg>`;
    const list = photoCandidates(v);
    let i = 0;
    const tryNext = () => {
        if (i >= list.length) return;
        const src = list[i++];
        const probe = new Image();
        probe.onload = () => { box.innerHTML = `<img src="${src}" alt="">`; };
        probe.onerror = tryNext;
        probe.src = src;
    };
    tryNext();
}

function currentCat() { return state.categories[state.tab]; }
function currentVehicle() { const c = currentCat(); return c ? c.vehicles[state.sel] : null; }

function renderCats() {
    catsEl.innerHTML = state.categories.map((c, i) => `
        <button class="lc-cat ${i === state.tab ? 'active' : ''}" data-tab="${i}" type="button">${escapeHtml(c.label)}</button>`).join('');
}

function renderGrid() {
    const cat = currentCat();
    const vehicles = cat ? cat.vehicles : [];
    if (!vehicles.length) {
        gridEl.innerHTML = '<div class="lc-empty">Aucun véhicule disponible ici.</div>';
        renderDetail();
        return;
    }
    gridEl.innerHTML = vehicles.map((v, i) => `
        <div class="lc-card ${i === state.sel ? 'selected' : ''}" data-index="${i}" role="option" aria-selected="${i === state.sel}">
            <div class="lc-card-media"></div>
            <div class="lc-card-price">${formatPrice(v.price)}</div>
            <div class="lc-card-name">${escapeHtml(v.label)}</div>
        </div>`).join('');
    gridEl.querySelectorAll('.lc-card').forEach((el, i) => fillMedia(el.querySelector('.lc-card-media'), vehicles[i], cat.name));
    renderDetail();
}

function renderDetail() {
    const cat = currentCat();
    const v = currentVehicle();
    const media = document.getElementById('lcDetailMedia');
    if (!v) {
        media.innerHTML = '';
        document.getElementById('lcDetailName').textContent = '—';
        document.getElementById('lcDetailPrice').textContent = formatPrice(0);
        document.getElementById('lcDetailCat').textContent = '—';
        rentBtn.disabled = true;
        rentBtn.textContent = 'Louer';
        return;
    }
    fillMedia(media, v, cat.name);
    document.getElementById('lcDetailName').textContent = v.label;
    document.getElementById('lcDetailPrice').textContent = formatPrice(v.price);
    document.getElementById('lcDetailCat').textContent = cat.label;
    refreshButtons();
}

function refreshSelection() {
    gridEl.querySelectorAll('.lc-card').forEach((el, i) => {
        el.classList.toggle('selected', i === state.sel);
        el.setAttribute('aria-selected', i === state.sel);
    });
    const selected = gridEl.querySelector('.lc-card.selected');
    if (selected) selected.scrollIntoView({ block: 'nearest' });
    renderDetail();
}

function refreshButtons() {
    const v = currentVehicle();
    rentBtn.disabled = state.busy || !v;
    rentBtn.textContent = state.busy ? 'Patiente…' : (v ? `Louer — ${formatPrice(v.price)}` : 'Louer');
}

function render() { renderCats(); renderGrid(); }

function select(index) {
    if (state.busy || index === state.sel) return;
    state.sel = index;
    refreshSelection();
}

function setTab(tab) {
    if (state.busy || tab === state.tab) return;
    state.tab = tab;
    state.sel = 0;
    render();
}

function setBusy(busy) {
    state.busy = busy;
    gridEl.classList.toggle('busy', busy);
    refreshButtons();
}

function rent() {
    if (state.busy) return;
    const v = currentVehicle();
    if (!v) return;
    setBusy(true);
    post('loc_rent', { name: v.name });
}

function openMenu(data) {
    state = { categories: data.categories || [], tab: 0, sel: 0, busy: false };
    document.getElementById('lcTitle').textContent = data.label || 'Location';
    gridEl.classList.remove('busy');
    render();
    menu.classList.remove('hidden');
    window.focus();
}

function closeMenu(notify = true) {
    if (menu.classList.contains('hidden')) return;
    menu.classList.add('hidden');
    if (notify) post('loc_close');
}

catsEl.addEventListener('click', (e) => {
    const b = e.target.closest('.lc-cat');
    if (b) setTab(Number(b.dataset.tab));
});

gridEl.addEventListener('click', (e) => {
    const card = e.target.closest('.lc-card');
    if (card) select(Number(card.dataset.index));
});

// Double-clic sur une carte = louer directement
gridEl.addEventListener('dblclick', (e) => {
    const card = e.target.closest('.lc-card');
    if (card) { select(Number(card.dataset.index)); rent(); }
});

rentBtn.addEventListener('click', rent);
document.getElementById('lcCancel').addEventListener('click', () => closeMenu());
document.getElementById('lcQuit').addEventListener('click', () => closeMenu());

// Clavier : flèches dans la grille, Tab pour changer de catégorie, Entrée, Échap
document.addEventListener('keydown', (e) => {
    if (menu.classList.contains('hidden')) return;
    const cat = currentCat();
    const count = cat ? cat.vehicles.length : 0;
    const move = { ArrowRight: 1, ArrowLeft: -1, ArrowDown: 3, ArrowUp: -3 }[e.key];

    if (e.key === 'Escape' || e.key === 'Backspace') {
        closeMenu();
    } else if (move !== undefined) {
        if (count) select(Math.min(count - 1, Math.max(0, state.sel + move)));
        e.preventDefault();
    } else if (e.key === 'Tab') {
        const n = state.categories.length;
        if (n > 1) setTab((state.tab + (e.shiftKey ? n - 1 : 1)) % n);
        e.preventDefault();
    } else if (e.key === 'Enter') {
        rent();
        e.preventDefault();
    }
});

// =====================================================================
//  Messages Lua
// =====================================================================
window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'showPrompt') {
        showPrompt(data);
    } else if (data.action === 'hidePrompt') {
        hidePrompt(data);
    } else if (data.action === 'openMenu') {
        openMenu(data);
    } else if (data.action === 'closeMenu') {
        closeMenu(false);
    } else if (data.action === 'rentFailed') {
        setBusy(false);
    }
});

// =====================================================================
//  BOUTIQUE : les messages Lua de la boutique (clé "type") sont
//  transmis au cadre de la boutique. Les autres modules utilisent "action".
// =====================================================================
const boutiqueFrame = document.getElementById('boutiqueFrame');

window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || data.type === undefined) return;
    if (boutiqueFrame.contentWindow && event.source === boutiqueFrame.contentWindow) return;

    if (data.type === 'toggleState') {
        boutiqueFrame.classList.toggle('active', !!data.state);
        if (data.state) {
            setTimeout(() => boutiqueFrame.contentWindow && boutiqueFrame.contentWindow.focus(), 50);
        } else {
            boutiqueFrame.blur();
            window.focus();
        }
    }

    if (boutiqueFrame.contentWindow) {
        boutiqueFrame.contentWindow.postMessage(data, '*');
    }
});

// =====================================================================
//  ARMURERIE (module ammu)
// =====================================================================
(() => {
    const root = document.getElementById('ammu');
    const catsEl = document.getElementById('amCats');
    const itemsEl = document.getElementById('amItems');
    const detailEl = document.getElementById('amDetail');

    const LOCK = '<svg class="am-lock" viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>';
    const CROWN = '<svg class="am-crown" viewBox="0 0 24 24"><path d="M3 8l4.5 4L12 5l4.5 7L21 8l-2 11H5z"/></svg>';
    const PLACEHOLDER = '<svg viewBox="0 0 24 24"><path d="M3 10h13l2-2h3v4h-3l-1 1v3h-3l-1 3H9l1-3H6l-1-2H3z"/></svg>';

    let data = null;
    let cat = null;
    let sel = null;
    let busy = false;

    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const price = (n) => Number(n || 0).toLocaleString('fr-FR') + ' €';

    function gta(text) {
        let out = '', open = 0;
        for (const p of String(text ?? '').split(/(~[a-z]~|\n)/i)) {
            if (p === '\n') { out += '<br>'; continue; }
            const m = p.match(/^~([a-z])~$/i);
            if (m) {
                const c = m[1].toLowerCase();
                out += '</span>'.repeat(open); open = 0;
                if ('rgbyoph'.includes(c)) { out += `<span class="c-${c}">`; open = 1; }
                continue;
            }
            out += esc(p);
        }
        return out + '</span>'.repeat(open);
    }

    // Photos : champ « Image » de la config, sinon les images d'ox_inventory
    function imageUrls(i) {
        const list = [];
        if (i.imageUrl) list.push(i.imageUrl); // adresse calculée comme ox_inventory
        if (i.image && !list.length) list.push(/^[a-z][a-z0-9+.-]*:/i.test(i.image) ? i.image : `nui://ox_inventory/web/images/${i.image}`);
        if (i.name) {
            // deux adresses possibles selon la version de FiveM
            for (const base of ['nui://ox_inventory/web/images/', 'https://cfx-nui-ox_inventory/web/images/']) {
                for (const n of [i.name, i.name.toLowerCase(), i.name.toUpperCase()]) {
                    const u = `${base}${n}.png`;
                    if (!list.includes(u)) list.push(u);
                }
            }
        }
        return list;
    }

    function photo(i, cls) {
        const urls = imageUrls(i);
        return `<div class="${cls}">${urls.length ? `<img alt="" data-urls="${esc(JSON.stringify(urls))}" data-n="0" src="${esc(urls[0])}">` : ''}<span class="am-ph">${PLACEHOLDER}</span></div>`;
    }

    // Essaie l'image suivante si une photo ne charge pas
    root.addEventListener('error', (e) => {
        const img = e.target;
        if (img.tagName !== 'IMG' || !img.dataset.urls) return;
        const urls = JSON.parse(img.dataset.urls);
        const n = Number(img.dataset.n) + 1;
        if (n < urls.length) { img.dataset.n = n; img.src = urls[n]; }
        else img.remove();
    }, true);

    function post(name, body = {}) {
        return fetch(`https://${GetParentResourceName()}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(body),
        }).catch(() => {});
    }

    const category = () => data.categories.find((c) => c.key === cat);
    const itemsOf = (key) => data.items.filter((i) => i.category === key);
    const selected = () => data.items.find((i) => i.index === sel);

    function catButton(c) {
        let badge = '';
        if (c.vip) badge = c.locked ? LOCK : '<span class="am-ok">Débloqué</span>';
        return `<button class="am-cat ${c.vip ? 'vip' : ''} ${c.key === cat ? 'active' : ''} ${c.locked ? 'locked' : ''}" data-key="${esc(c.key)}" type="button">
                    <span>${gta(c.label)}</span>${badge}
                </button>`;
    }

    function renderCats() {
        const free = data.categories.filter((c) => !c.vip);
        const vip = data.categories.filter((c) => c.vip);
        let html = '';
        if (free.length) html += '<div class="am-group">ACCÈS LIBRE</div>' + free.map(catButton).join('');
        if (vip.length) {
            html += `<div class="am-group vip">${CROWN} RÉSERVÉ VIP (RSA)</div>`;
            html += vip.map(catButton).join('');
            html += data.myVip
                ? `<div class="am-myvip">Ton VIP : <b>${esc(data.myVip)}</b></div>`
                : '<div class="am-myvip">Tu n\'as pas encore de VIP</div>';
        }
        catsEl.innerHTML = html;
    }

    function tagsFor(i) {
        if (i.locked) {
            const n = lowestVip(i.vipNames) || 'VIP';
            return `<span class="am-tag vip">${i.vipNames && i.vipNames.length > 1 ? 'Dès ' : ''}${esc(n)}</span>`;
        }
        if (i.perm) return '<span class="am-tag perm">Permanente</span>';
        if (i.daily) return `<span class="am-tag ${i.dailyUsed >= i.daily ? 'full' : ''}">${i.dailyUsed}/${i.daily} aujourd'hui</span>`;
        if (i.limit) return `<span class="am-tag ${i.used >= i.limit ? 'full' : ''}">${Math.max(i.limit - i.used, 0)}/${i.limit} slots</span>`;
        return '';
    }

    const VIP_RANK = { 'GOLD': 1, 'DIAMOND': 2, 'SECRET': 3, 'SECRET+': 4 };
    function lowestVip(names) {
        return (names || []).slice().sort((a, b) => (VIP_RANK[a] || 99) - (VIP_RANK[b] || 99))[0];
    }

    function vipBanner(c) {
        const min = lowestVip(c.vipNames);
        const chips = min ? `<span class="am-chip">${esc(min)}</span>` : '';
        return `<div class="am-promo">
                    ${CROWN}
                    <div class="am-promo-text">
                        <strong>Catégorie réservée aux VIP</strong>
                        <span>${(c.vipNames || []).length > 1 ? 'Accessible à partir du VIP :' : 'Accessible uniquement avec le VIP :'}</span>
                        <div class="am-chips">${chips}</div>
                    </div>
                    ${data.shop ? '<button class="am-promo-btn" id="amShop" type="button">Obtenir le VIP</button>' : ''}
                </div>`;
    }

    function renderItems() {
        const c = category();
        const list = itemsOf(cat);
        let html = '';

        if (c && c.locked) html += vipBanner(c);

        html += list.length ? list.map((i) => `
            <button class="am-row ${i.index === sel ? 'selected' : ''} ${i.locked ? 'locked' : ''}" data-index="${i.index}" type="button" role="option">
                ${photo(i, 'am-thumb')}
                <span class="name">${gta(i.label)}</span>
                ${tagsFor(i)}
                <span class="price">${price(i.price)}</span>
            </button>`).join('') : '<div class="am-empty">Aucun article dans cette catégorie.</div>';

        const permsCats = Array.isArray(data.permsCategory) ? data.permsCategory : [data.permsCategory];
        if (permsCats.includes(cat) && data.perms.length) {
            html += '<div class="am-section">DANS TON INVENTAIRE</div>';
            html += data.perms.map((p) => `
                <button class="am-row" data-slot="${p.slot}" type="button">
                    <span class="name">${esc(p.label)}</span>
                    <span class="am-tag">Déposer</span>
                </button>`).join('');
        }

        itemsEl.innerHTML = html;
    }

    function renderDetail() {
        const i = selected();
        const c = category();
        if (!i) {
            detailEl.innerHTML = `<h2>${c ? gta(c.label) : ''}</h2><p>${c ? gta(c.description) : ''}</p><p>Choisis un article dans la liste.</p>`;
            return;
        }

        let html = photo(i, 'am-photo') + `<h2>${gta(i.label)}</h2><div class="am-price">${price(i.price)}</div>`;
        let canBuy = !i.locked && !busy;
        let btn = 'Acheter';

        if (i.locked) {
            const list = (i.vipNames && i.vipNames.length) ? i.vipNames : (c && c.vipNames) || [];
            const names = list.length ? list.join(', ') : 'VIP';
            const min = lowestVip(list) || 'VIP';
            html += `<div class="am-note vip">${CROWN}<span>${list.length === 1 ? `Réservé au VIP <b>${esc(min)}</b> uniquement.` : `Accessible à partir du VIP <b>${esc(min)}</b>.`}</span></div>`;
            html += `<button class="am-buy vip" id="amShopBtn" type="button" ${data.shop ? '' : 'disabled'}>Obtenir le VIP</button>`;
            detailEl.innerHTML = html;
            return;
        }

        if (i.perm) {
            html += '<div class="am-note warn">Arme <b>permanente</b> : personne ne pourra te la prendre, elle restera toujours dans ton inventaire.</div>';
            btn = 'Acheter l\'arme permanente';
        } else if (i.daily) {
            const left = Math.max(i.daily - i.dailyUsed, 0);
            html += `<div class="am-note">Limite journalière : <b>${i.dailyUsed}/${i.daily}</b></div>`;
            html += `<div class="am-qty"><label for="amQty">Quantité</label><input id="amQty" type="number" min="1" max="${left}" value="${left ? 1 : 0}"></div>`;
            if (!left) canBuy = false;
        } else if (i.limit) {
            html += `<div class="am-note">Slots disponibles : <b>${Math.max(i.limit - i.used, 0)}/${i.limit}</b></div>`;
            if (i.slots) {
                html += '<div class="am-slots">' + i.slots.map((s, n) => `
                    <div class="am-slot"><b>#${n + 1}</b>${s ? `<span class="taken">Expire dans ${esc(s)}</span>` : '<span class="free">Libre</span>'}</div>`).join('') + '</div>';
            }
            if (i.used >= i.limit) canBuy = false;
        }

        html += `<button class="am-buy ${i.perm ? 'danger' : ''}" id="amBuy" type="button" ${canBuy ? '' : 'disabled'}>${busy ? 'Patiente…' : btn}</button>`;
        detailEl.innerHTML = html;
    }

    function render() { renderCats(); renderItems(); renderDetail(); }

    function selectCat(key) {
        cat = key;
        const first = itemsOf(key)[0];
        sel = first ? first.index : null;
        render();
        itemsEl.scrollTop = 0;
    }

    function buy() {
        const i = selected();
        if (!i || busy || i.locked) return;
        const body = { index: i.index };
        if (i.daily) {
            const q = Math.floor(Number(document.getElementById('amQty')?.value || 0));
            if (q < 1) return;
            body.qty = q;
        }
        busy = true;
        renderDetail();
        post('ammu_buy', body);
        setTimeout(() => { busy = false; if (data) renderDetail(); }, 1200);
    }

    function close(notify = true) {
        if (root.classList.contains('hidden')) return;
        root.classList.add('hidden');
        if (notify) post('ammu_close');
    }

    function openShop() {
        root.classList.add('hidden');
        post('ammu_shop');
    }

    catsEl.addEventListener('click', (e) => {
        const b = e.target.closest('.am-cat');
        if (b) selectCat(b.dataset.key);
    });

    itemsEl.addEventListener('click', (e) => {
        if (e.target.closest('#amShop')) return openShop();
        const r = e.target.closest('.am-row');
        if (!r) return;
        if (r.dataset.slot) { post('ammu_drop', { slot: Number(r.dataset.slot) }); return; }
        sel = Number(r.dataset.index);
        renderItems();
        renderDetail();
    });

    detailEl.addEventListener('click', (e) => {
        if (e.target.closest('#amBuy')) buy();
        else if (e.target.closest('#amShopBtn')) openShop();
    });
    document.getElementById('amClose').addEventListener('click', () => close());
    document.getElementById('amX').addEventListener('click', () => close());

    document.addEventListener('keydown', (e) => {
        if (root.classList.contains('hidden')) return;
        if (e.key === 'Escape') close();
        else if (e.key === 'Enter' && e.target.tagName !== 'BUTTON') buy();
    });

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || !d.action) return;

        if (d.action === 'ammuOpen') {
            data = d;
            data.perms = data.perms || [];
            document.getElementById('amTitle').textContent = d.title || 'Ammunation';
            document.getElementById('amSub').textContent = d.subtitle || '';
            busy = false;
            selectCat((d.categories.find((c) => !c.locked) || d.categories[0] || {}).key);
            root.classList.remove('hidden');
            window.focus();
        } else if (d.action === 'ammuUpdate' && data) {
            const keepCat = cat, keepSel = sel;
            data = d;
            data.perms = data.perms || [];
            cat = keepCat; sel = keepSel;
            busy = false;
            render();
        } else if (d.action === 'ammuClose') {
            close(false);
        }
    });
})();

// =====================================================================
//  PÔLE EMPLOI (module pole)
// =====================================================================
(() => {
    const root = document.getElementById('pole');
    const ICONS = {
        trash: '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v6M14 11v6"/>',
        box: '<path d="M3 7.5 12 3l9 4.5v9L12 21l-9-4.5z"/><path d="M3 7.5 12 12l9-4.5M12 12v9"/>',
        car: '<path d="M4 16v-3l2-5h12l2 5v3M4 16h16M4 16v2h2.5v-2M17.5 16v2H20v-2"/>',
        work: '<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M3 12h18"/>',
    };
    const LABELS = { 1: 'Quitter mon métier', 2: 'Quitter ma cité / mon groupe' };
    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

    function post(name, body = {}) {
        return fetch(`https://${GetParentResourceName()}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(body),
        }).catch(() => {});
    }

    let timer = null;
    function resetConfirm() {
        clearTimeout(timer);
        root.querySelectorAll('.pl-quit').forEach((b) => {
            b.classList.remove('confirm');
            b.textContent = LABELS[b.dataset.quit];
        });
    }

    function open(d) {
        document.getElementById('plJob').textContent = d.job || '—';
        document.getElementById('plJob2').textContent = d.job2 || 'Aucun';
        document.getElementById('plJobs').innerHTML = (d.jobs || []).map((j) => `
            <div class="pl-job ${j.current ? 'current' : ''}">
                <div class="pl-job-head">
                    <div class="pl-icon"><svg viewBox="0 0 24 24">${ICONS[j.icon] || ICONS.work}</svg></div>
                    <h2>${esc(j.label)}</h2>
                </div>
                <p>${esc(j.description)}</p>
                ${j.current
                    ? '<button class="pl-btn done" type="button" disabled>Ton métier actuel ✓</button>'
                    : `<button class="pl-btn primary" data-job="${j.index}" type="button">Choisir ce métier</button>`}
            </div>`).join('');
        resetConfirm();
        root.classList.remove('hidden');
        window.focus();
    }

    function close(notify = true) {
        if (root.classList.contains('hidden')) return;
        root.classList.add('hidden');
        resetConfirm();
        if (notify) post('pole_close');
    }

    root.addEventListener('click', (e) => {
        if (e.target.closest('[data-close]')) return close();

        const job = e.target.closest('[data-job]');
        if (job) {
            root.classList.add('hidden');
            post('pole_choose', { index: Number(job.dataset.job) });
            return;
        }

        const quit = e.target.closest('[data-quit]');
        if (quit) {
            if (!quit.classList.contains('confirm')) {
                resetConfirm();
                quit.classList.add('confirm');
                quit.textContent = 'Confirmer la démission';
                timer = setTimeout(resetConfirm, 4000);
                return;
            }
            root.classList.add('hidden');
            resetConfirm();
            post('pole_quit', { which: Number(quit.dataset.quit) });
        }
    });

    document.addEventListener('keydown', (e) => {
        if (!root.classList.contains('hidden') && e.key === 'Escape') close();
    });

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || !d.action) return;
        if (d.action === 'poleOpen') open(d);
        else if (d.action === 'poleClose') close(false);
    });
})();

// =====================================================================
//  COIFFEUR, TATOUAGE, BANQUE ET SOCIÉTÉ (farm) : chacun dans son cadre (iframe).
//  Les messages « barber… », « tattoo… » et « bank… » leur sont transmis ;
//  le cadre ne capte les clics que pendant que son menu est ouvert.
// =====================================================================
(() => {
    const frames = {
        barber: { el: document.getElementById('barberFrame'), open: 'barberOpen', close: 'barberClose' },
        tattoo: { el: document.getElementById('tattooFrame'), open: 'tattooOpen', close: 'tattooClose' },
        bank: { el: document.getElementById('bankFrame'), open: ['bankOpen', 'bankCreate', 'bankAtm'], close: 'bankClose' },
        farm: { el: document.getElementById('farmFrame'), open: 'farmOpen', close: 'farmClose' },
        garage: { el: document.getElementById('garageFrame'), open: 'garageOpen', close: 'garageClose' },
        staffdash: { el: document.getElementById('staffdashFrame'), open: 'staffdashOpen', close: 'staffdashClose' },
        ltd: { el: document.getElementById('ltdFrame'), open: 'ltdOpen', close: 'ltdClose' },
    };
    const isOpen = (f, a) => (Array.isArray(f.open) ? f.open.includes(a) : f.open === a);

    window.addEventListener('message', (event) => {
        const d = event.data;
        if (!d || typeof d.action !== 'string') return;

        for (const key in frames) {
            const f = frames[key];
            if (!f.el || !d.action.startsWith(key)) continue;
            if (f.el.contentWindow && event.source === f.el.contentWindow) return;

            if (isOpen(f, d.action)) {
                f.el.classList.add('active');
                setTimeout(() => f.el.contentWindow && f.el.contentWindow.focus(), 50);
            } else if (d.action === f.close) {
                f.el.classList.remove('active');
                f.el.blur();
                window.focus();
            }

            if (f.el.contentWindow) f.el.contentWindow.postMessage(d, '*');
        }
    });
})();


// ParislifeRP : ouverture d'une adresse dans le navigateur de Windows (demandée par TAZE)
window.addEventListener('message', (event) => {
    const d = event.data || {};
    if (d.action !== 'prlfOpenUrl' || typeof d.url !== 'string' || !/^https?:\/\//.test(d.url)) return;
    try {
        if (typeof window.invokeNative === 'function') window.invokeNative('openUrl', d.url);
    } catch (e) { /* rien */ }
});


// =====================================================================
//  ACCIDENTS : sons (airbag, vitre) joués à la demande du module « accidents »
// =====================================================================
window.addEventListener('message', (event) => {
    const d = event.data || {};
    if (d.action !== 'accidentSound' || !d.file) return;
    try {
        const a = new Audio(d.file);
        a.volume = Math.max(0, Math.min(1, Number(d.volume) || 0));
        a.play().catch(() => {});
    } catch (e) {}
});
