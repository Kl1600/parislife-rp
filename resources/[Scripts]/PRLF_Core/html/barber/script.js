// Coiffeur — tourne dans un cadre (iframe) de l'interface du PRLF_Core
function resourceName() {
    if (typeof GetParentResourceName === 'function') return GetParentResourceName();
    return window.parent.GetParentResourceName();
}

const prompt = document.getElementById('prompt');
const shop = document.getElementById('shop');
const catsEl = document.getElementById('bCats');
const fieldsEl = document.getElementById('bFields');
const buyBtn = document.getElementById('bBuy');
const buyLabel = document.getElementById('bBuyLabel');

const ICONS = {
    hair: '<path d="M5 13c0-5 3.2-8 7-8s7 3 7 8M5 13c1.5-1.5 3-2.5 4.5-2.8M19 13c-2-1.2-4.5-2.8-6-5"/><path d="M5 13v4M19 13v4"/>',
    beard: '<path d="M6 7v5c0 4 2.7 7 6 7s6-3 6-7V7"/><path d="M9 14c1 .8 2 1.2 3 1.2s2-.4 3-1.2"/>',
    brows: '<path d="M3.5 10c2-2 4.5-2.5 7-1.5M13.5 8.5c2.5-1 5-.5 7 1.5"/><circle cx="7" cy="14" r="1.6"/><circle cx="17" cy="14" r="1.6"/>',
    makeup: '<path d="M9 21V11h6v10z"/><path d="M10 11V6.5L14 4v7"/>',
    body: '<circle cx="12" cy="4.5" r="2"/><path d="M12 7v8M7 9.5l5 1.5 5-1.5M9.5 21l2.5-6 2.5 6"/>',
    face: '<path d="M12 3c4 0 6.5 3 6.5 7.5S16 20 12 20 5.5 15 5.5 10.5 8 3 12 3z"/><circle cx="9.5" cy="10.5" r=".6"/><circle cx="14.5" cy="10.5" r=".6"/><path d="M9.8 14.5c1.4 1 3 1 4.4 0"/>',
};
const PREV = '<svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg>';
const NEXT = '<svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg>';

let state = { categories: [], palettes: {}, values: {}, cat: 0, price: 0, busy: false };

function post(name, body = {}) {
    return fetch(`https://${resourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    }).catch(() => {});
}

const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

function change(key, value) {
    state.values[key] = value;
    post('barber_change', { key, value });
}

/* ---------- Catégories ---------- */
function renderCats() {
    catsEl.innerHTML = state.categories.map((c, i) => `
        <button class="b-cat ${i === state.cat ? 'active' : ''}" data-i="${i}" type="button">
            <svg viewBox="0 0 24 24">${ICONS[c.icon] || ICONS.hair}</svg>${esc(c.label)}
        </button>`).join('');
}

/* ---------- Réglages de la catégorie ---------- */
function renderFields() {
    const cat = state.categories[state.cat];
    if (!cat) { fieldsEl.innerHTML = ''; return; }

    fieldsEl.innerHTML = cat.fields.map((f) => {
        const v = state.values[f.key] ?? 0;
        if (f.type === 'style') {
            return `
            <div class="b-field" data-key="${f.key}">
                <div class="b-field-head">
                    <h3>${esc(f.label)}</h3>
                    <div class="b-stepper">
                        <button data-step="-1" type="button" aria-label="Précédent">${PREV}</button>
                        <span class="b-count">${v}<small> / ${f.max - 1}</small></span>
                        <button data-step="1" type="button" aria-label="Suivant">${NEXT}</button>
                    </div>
                </div>
                <div class="b-range"><input type="range" min="0" max="${f.max - 1}" value="${v}"></div>
            </div>`;
        }
        if (f.type === 'fade') {
            const opt = (f.options || [])[v] || { label: 'Aucun' };
            return `
            <div class="b-field" data-key="${f.key}">
                <div class="b-field-head">
                    <h3>${esc(f.label)}</h3>
                    <div class="b-stepper">
                        <button data-step="-1" type="button" aria-label="Précédent">${PREV}</button>
                        <span class="b-count">${v}<small> / ${f.max - 1}</small></span>
                        <button data-step="1" type="button" aria-label="Suivant">${NEXT}</button>
                    </div>
                </div>
                <div class="b-range"><input type="range" min="0" max="${f.max - 1}" value="${v}"></div>
                <div class="b-fade-name">${esc(opt.label)}</div>
            </div>`;
        }
        if (f.type === 'opacity') {
            return `
            <div class="b-field" data-key="${f.key}">
                <div class="b-field-head"><h3>${esc(f.label)}</h3><span class="b-count">${v * 10} %</span></div>
                <div class="b-range"><input type="range" min="0" max="10" value="${v}"></div>
            </div>`;
        }
        // palette
        const colors = state.palettes[f.palette] || [];
        return `
            <div class="b-field" data-key="${f.key}">
                <div class="b-field-head"><h3>${esc(f.label)}</h3></div>
                <div class="b-palette">${colors.map((c, i) =>
                    `<div class="b-swatch ${i === v ? 'selected' : ''}" data-color="${i}" style="background:rgb(${c[0]},${c[1]},${c[2]})"></div>`).join('')}
                </div>
            </div>`;
    }).join('');
}

function findField(key) {
    for (const c of state.categories) for (const f of c.fields) if (f.key === key) return f;
    return null;
}

function setStyle(key, value) {
    const f = findField(key);
    if (!f) return;
    value = ((value % f.max) + f.max) % f.max;
    if (f.type === 'fade') { change(key, value); renderFields(); return; }
    change(key, value);
    // Un style choisi avec une opacité à 0 ne se verrait pas : on la remet à fond
    if (f.opacityKey && (state.values[f.opacityKey] ?? 0) === 0) change(f.opacityKey, 10);
    renderFields();
}

catsEl.addEventListener('click', (e) => {
    const b = e.target.closest('.b-cat');
    if (!b) return;
    state.cat = Number(b.dataset.i);
    renderCats();
    renderFields();
});

fieldsEl.addEventListener('click', (e) => {
    const field = e.target.closest('.b-field');
    if (!field) return;
    const key = field.dataset.key;
    const step = e.target.closest('[data-step]');
    if (step) return setStyle(key, (state.values[key] ?? 0) + Number(step.dataset.step));
    const sw = e.target.closest('.b-swatch');
    if (sw) {
        change(key, Number(sw.dataset.color));
        field.querySelectorAll('.b-swatch').forEach((s) => s.classList.toggle('selected', s === sw));
    }
});

fieldsEl.addEventListener('input', (e) => {
    if (e.target.type !== 'range') return;
    const field = e.target.closest('.b-field');
    const key = field.dataset.key;
    const f = findField(key);
    const v = Number(e.target.value);
    if (f && f.type === 'fade') {
        change(key, v);
        field.querySelector('.b-count').innerHTML = `${v}<small> / ${f.max - 1}</small>`;
        field.querySelector('.b-fade-name').textContent = ((f.options || [])[v] || { label: 'Aucun' }).label;
    } else if (f && f.type === 'style') {
        change(key, v);
        if (f.opacityKey && (state.values[f.opacityKey] ?? 0) === 0) change(f.opacityKey, 10);
        field.querySelector('.b-count').innerHTML = `${v}<small> / ${f.max - 1}</small>`;
    } else {
        change(key, v);
        field.querySelector('.b-count').textContent = `${v * 10} %`;
    }
});

/* ---------- Valider / Annuler ---------- */
function setBusy(busy) {
    state.busy = busy;
    buyBtn.disabled = busy;
    buyLabel.textContent = busy ? 'Paiement…' : `Valider · ${state.price} €`;
}

function buy() {
    if (state.busy) return;
    setBusy(true);
    post('barber_buy');
}

function close(notify = true) {
    if (shop.classList.contains('hidden')) return;
    shop.classList.add('hidden');
    if (notify) post('barber_close');
}

buyBtn.addEventListener('click', buy);
document.getElementById('bReset').addEventListener('click', () => { if (!state.busy) post('barber_reset'); });
document.getElementById('bCancel').addEventListener('click', () => close());

document.addEventListener('keydown', (e) => {
    if (shop.classList.contains('hidden')) return;
    if (e.key === 'Escape') close();
    else if (e.key === 'Enter') buy();
});

/* ---------- Messages Lua ---------- */
window.addEventListener('message', (event) => {
    const d = event.data;
    if (!d || !d.action) return;

    if (d.action === 'showPrompt') {
        document.getElementById('promptKey').innerText = d.key || 'E';
        document.getElementById('promptLabel').innerText = d.label || 'Coiffeur';
        prompt.style.left = `${d.x * 100}%`;
        prompt.style.top = `${d.y * 100}%`;
        prompt.classList.remove('hidden');
    } else if (d.action === 'hidePrompt') {
        prompt.classList.add('hidden');
    } else if (d.action === 'barberOpen') {
        state = {
            categories: d.categories || [],
            palettes: d.palettes || {},
            values: d.values || {},
            cat: 0,
            price: d.price || 0,
            busy: false,
        };
        document.getElementById('bPrice').textContent = `${state.price} €`;
        renderCats();
        renderFields();
        setBusy(false);
        shop.classList.remove('hidden');
        window.focus();
    } else if (d.action === 'barberValues') {
        state.values = d.values || state.values;
        renderFields();
    } else if (d.action === 'barberClose') {
        close(false);
    } else if (d.action === 'barberUnlock') {
        setBusy(false);
    }
});

/* ---------- Rotation du personnage (cliquer-glisser, comme le magasin de vêtements) ---------- */
(() => {
    const layer = document.getElementById('rotateLayer');
    let dragging = false, lastX = 0, pending = 0, timer = null;

    function flush() {
        timer = null;
        if (pending !== 0) {
            post('barber_rotate', { dx: pending });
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
    layer.addEventListener('wheel', (e) => { post('barber_rotate', { dx: e.deltaY > 0 ? 25 : -25 }); });
})();
