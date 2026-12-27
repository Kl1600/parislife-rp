// esx_clothe — interface au design SeedClothes, branchée sur la logique esx_clothe
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'esx_clothe';

function post(name, data = {}) {
    return fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    }).then(r => r.json()).catch(() => null);
}

const $ = sel => document.querySelector(sel);
const $$ = sel => document.querySelectorAll(sel);

const IMG_BASE = 'https://raw.githubusercontent.com/toadrouge/library/master/items';
const IMG_FOLDER = {
    torso: 'torso', tshirt: 'tshirt', arms: 'arms', pants: 'pants', shoes: 'shoes',
    helmet: 'helmet', glasses: 'glasses', ears: 'ears', watches: 'watches',
    bracelets: 'bracelets', bproof: 'bproof', mask: 'mask', bags: 'Bags', chain: 'Accessories'
};

const state = {
    gender: 'm',
    currency: '€',
    prices: { item: 50, outfit: 100, duplicate: 100 },
    cart: [],
    category: null,
    confirmAction: null
};

function price(n) {
    return `${n}${state.currency}`;
}

function imageUrl(category, drawable) {
    const folder = IMG_FOLDER[category];
    if (!folder) return 'icons/undefined.png';
    return `${IMG_BASE}/${folder}/${state.gender === 'f' ? 'f' : 'm'}/${drawable}_.png`;
}

function cartEntry(category) {
    return state.cart.find(c => c.category === category);
}

/* ---------- Vues ---------- */

function showHome() {
    $('.create-outfit-menu').classList.add('hidden');
    $('.create-outfit').style.display = '';
    $('.saved-outfits').style.display = 'grid';
    renderHomeCards();
}

function showShop() {
    $('.create-outfit').style.display = 'none';
    $('.saved-outfits').style.display = 'none';
    $('.create-outfit-menu').classList.remove('hidden');
    if (!state.category) selectCategory('torso');
}

function renderHomeCards() {
    const cards = [];
    if (state.cart.length > 0) {
        const lines = state.cart.map(c => c.label).join('<br>');
        cards.push(`
            <div class="outfit-item">
                <div class="outfit-preview"></div>
                <div class="outfit-name">Mon panier</div>
                <div class="outfit-lines">${lines}</div>
                <div class="outfit-actions">
                    <button data-act="edit">Modifier</button>
                    <button data-act="clear">Vider</button>
                </div>
            </div>`);
    }
    cards.push(`
        <div class="outfit-item">
            <div class="outfit-preview duplicate"></div>
            <div class="outfit-name">Dupliquer</div>
            <div class="outfit-lines">Copie de la tenue que vous portez</div>
            <div class="outfit-price">${price(state.prices.duplicate)}</div>
            <div class="outfit-actions">
                <button data-act="duplicate">Dupliquer</button>
            </div>
        </div>`);
    $('.saved-outfits').innerHTML = cards.join('');
}

/* ---------- Catégories ---------- */

function selectCategory(category) {
    state.category = category;
    $$('.category').forEach(c => {
        const isAcc = c.dataset.group === 'accessories';
        const active = isAcc ? $(`.subcategory[data-category="${category}"]`) !== null : c.dataset.category === category;
        c.classList.toggle('active', active);
    });
    const isAccessory = $(`.subcategory[data-category="${category}"]`) !== null;
    $('.subcategories').classList.toggle('hidden', !isAccessory);
    $$('.subcategory').forEach(s => s.classList.toggle('active', s.dataset.category === category));

    const grid = $('.items-grid');
    grid.innerHTML = '';
    $('.items-container').scrollTop = 0;

    post('getItems', { category }).then(items => {
        if (state.category !== category) return;
        if (!items || items.length === 0) {
            grid.innerHTML = '<div class="items-empty">Aucun article disponible</div>';
            return;
        }
        const sel = cartEntry(category);
        grid.innerHTML = items.map(item => {
            const selected = sel && sel.drawable === item.drawable;
            return `
                <div class="item${selected ? ' selected' : ''}" data-drawable="${item.drawable}" data-max="${item.maxTextures}">
                    <span class="item-id">#${item.drawable}</span>
                    <span class="item-price">${price(state.prices.item)}</span>
                    <img loading="lazy" src="${imageUrl(category, item.drawable)}" onerror="this.onerror=null;this.src='icons/undefined.png'">
                    <span class="item-color">${selected ? colorLabel(sel.texture, item.maxTextures) : ''}</span>
                </div>`;
        }).join('');
    });
}

function colorLabel(texture, max) {
    return max > 1 ? `Couleur ${texture + 1}/${max}` : '';
}

function refreshSelection() {
    const sel = cartEntry(state.category);
    $$('.items-grid .item').forEach(el => {
        const isSel = sel && sel.drawable === parseInt(el.dataset.drawable);
        el.classList.toggle('selected', !!isSel);
        el.querySelector('.item-color').textContent = isSel ? colorLabel(sel.texture, parseInt(el.dataset.max)) : '';
    });
}

$$('.category[data-category]').forEach(c => c.addEventListener('click', () => selectCategory(c.dataset.category)));
$('.category[data-group="accessories"]').addEventListener('click', () => selectCategory('helmet'));
$$('.subcategory').forEach(s => s.addEventListener('click', () => selectCategory(s.dataset.category)));

$('.items-grid').addEventListener('click', e => {
    const el = e.target.closest('.item');
    if (!el || !state.category) return;
    post('selectItem', { category: state.category, drawable: parseInt(el.dataset.drawable) }).then(res => {
        if (res && res.cart) {
            state.cart = res.cart;
            refreshSelection();
        }
    });
});

/* ---------- Couleur (flèches) ---------- */

document.addEventListener('keydown', e => {
    if (document.body.classList.contains('hidden')) return;
    if (!$('.outfit-name-modal').classList.contains('hidden')) return;
    if (e.key !== 'ArrowLeft' && e.key !== 'ArrowRight') return;
    if (!state.category || !cartEntry(state.category)) return;
    e.preventDefault();
    post('changeTexture', { category: state.category, dir: e.key === 'ArrowRight' ? 1 : -1 }).then(res => {
        if (res && res.cart) {
            state.cart = res.cart;
            refreshSelection();
        }
    });
});

/* ---------- Boutons ---------- */

$('.create-outfit').addEventListener('click', showShop);
$('.cancel-create-button').addEventListener('click', showHome);
$('.emoji-create-button').addEventListener('click', () => post('handsUp'));
$('.cancel-btn').addEventListener('click', () => post('close'));

$('.create-button').addEventListener('click', () => {
    if (state.cart.length === 0) return post('notify', { msg: 'Sélectionnez ~r~au moins un article~s~.' });
    $('.price-outfit').textContent = price(state.prices.outfit);
    $('.modal-error').textContent = '';
    $('.outfit-name-modal').classList.remove('hidden');
    $('.outfit-name-input').focus();
});

$('.save-outfit-btn').addEventListener('click', () => {
    const name = $('.outfit-name-input').value.trim();
    if (name.length < 4 || name.length > 16) {
        $('.modal-error').textContent = 'Le nom doit faire entre 4 et 16 caractères.';
        return;
    }
    $('.outfit-name-modal').classList.add('hidden');
    $('.outfit-name-input').value = '';
    post('buyOutfit', { name });
});

$('.outfit-name-input').addEventListener('keydown', e => {
    if (e.key === 'Enter') $('.save-outfit-btn').click();
});

function buyItemsSeparately() {
    if (state.cart.length === 0) return post('notify', { msg: 'Votre panier est ~r~vide~s~ !' });
    const total = state.cart.length * state.prices.item;
    askConfirm(`Acheter ${state.cart.length} article(s) séparément — ${price(total)} ?`, () => post('buyItems'));
}
$('.buy-items-button').addEventListener('click', buyItemsSeparately);

$('.validate-btn').addEventListener('click', () => {
    if (state.cart.length === 0) return post('notify', { msg: 'Votre panier est ~r~vide~s~ !' });
    const total = state.cart.length * state.prices.item;
    askConfirm(`Acheter ${state.cart.length} article(s) séparément — ${price(total)} ?`, () => post('buyItems'));
});

$('.saved-outfits').addEventListener('click', e => {
    const btn = e.target.closest('button[data-act]');
    if (!btn) return;
    const act = btn.dataset.act;
    if (act === 'edit') showShop();
    if (act === 'clear') post('clearCart').then(res => {
        if (res && res.cart) { state.cart = res.cart; renderHomeCards(); }
    });
    if (act === 'duplicate') {
        askConfirm(`Dupliquer votre tenue actuelle — ${price(state.prices.duplicate)} ?`, () => post('duplicate'));
    }
});

function askConfirm(text, cb) {
    state.confirmAction = cb;
    $('.confirm-text').textContent = text;
    $('.confirm-modal').classList.remove('hidden');
}
$('.confirm-no').addEventListener('click', () => {
    state.confirmAction = null;
    $('.confirm-modal').classList.add('hidden');
});
$('.confirm-yes').addEventListener('click', () => {
    $('.confirm-modal').classList.add('hidden');
    const cb = state.confirmAction;
    state.confirmAction = null;
    if (cb) cb();
});

document.addEventListener('keyup', e => {
    if (e.key !== 'Escape' || document.body.classList.contains('hidden')) return;
    if (!$('.outfit-name-modal').classList.contains('hidden')) return $('.outfit-name-modal').classList.add('hidden');
    if (!$('.confirm-modal').classList.contains('hidden')) return $('.confirm-no').click();
    post('close');
});

/* ---------- Caméra : glisser = rotation, molette = zoom ---------- */

const UI_ZONES = '.background-outfit, .sidebar, .sidebar-logo, .bottom-buttons, .outfit-name-modal, .confirm-modal, .outfits-section, h1';
let dragging = false;
let lastX = 0;

window.addEventListener('mousedown', e => {
    if (e.button !== 0 || e.target.closest(UI_ZONES)) return;
    dragging = true;
    lastX = e.clientX;
});
window.addEventListener('mouseup', () => { dragging = false; });
window.addEventListener('mousemove', e => {
    if (!dragging) return;
    const dx = e.clientX - lastX;
    lastX = e.clientX;
    if (dx !== 0) post('rotate', { delta: dx });
});
window.addEventListener('wheel', e => {
    if (e.target.closest(UI_ZONES)) return;
    post('zoom', { delta: e.deltaY });
});

/* ---------- Messages Lua ---------- */

window.addEventListener('message', e => {
    const d = e.data;
    if (!d || !d.action) return;
    if (d.action === 'open') {
        state.gender = d.gender || 'm';
        state.currency = d.currency || '€';
        state.prices = d.prices || state.prices;
        state.cart = d.cart || [];
        state.category = null;
        $('.outfit-name-modal').classList.add('hidden');
        $('.confirm-modal').classList.add('hidden');
        document.body.classList.remove('hidden');
        showHome();
    } else if (d.action === 'close') {
        document.body.classList.add('hidden');
        dragging = false;
    } else if (d.action === 'cart') {
        state.cart = d.cart || [];
        refreshSelection();
        renderHomeCards();
    }
});

/* ---------- Bulle « E » ---------- */

window.addEventListener('message', e => {
    const d = e.data;
    if (!d || !d.action) return;
    const el = document.getElementById('prompt');
    if (d.action === 'showPrompt') {
        const key = el.querySelector('.prompt-key');
        key.style.display = d.key === '' ? 'none' : 'flex';
        key.textContent = d.key || 'E';
        el.querySelector('.prompt-text').textContent = d.label || 'Magasin de vêtements';
        el.style.left = `${d.x * 100}%`;
        el.style.top = `${d.y * 100}%`;
        el.classList.remove('prompt-off');
    } else if (d.action === 'hidePrompt' || d.action === 'open') {
        el.classList.add('prompt-off');
    }
});
