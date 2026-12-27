const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'esx_shop';

const $ = (id) => document.getElementById(id);
const state = {
  items: [],        // { name, price, category, image }
  categories: [],   // { id, name }
  category: 'all',
  basket: new Map(), // name -> quantity
  payment: 'cash',
  busy: false,
};

const MAX_PER_LINE = 100;

function post(name, data = {}) {
  return fetch(`https://${RES}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data),
  }).then((r) => r.json()).catch(() => null);
}

const money = (n) => `${Number(n).toLocaleString('fr-FR')} €`;
const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const imgPath = (p) => {
  if (!p) return '';
  if (p.startsWith('img/') || p.startsWith('nui://') || p.startsWith('http')) return p;
  return 'img/' + p.replace('assets/', '');
};
const imgFallback = "this.style.visibility='hidden'";

/* ---------- Catégories ---------- */
function renderCategories() {
  const box = $('cats');
  box.innerHTML = '';
  state.categories.forEach((c) => {
    const b = document.createElement('button');
    b.className = 'cat' + (c.id === state.category ? ' active' : '');
    b.textContent = c.name;
    b.onclick = () => { state.category = c.id; renderCategories(); renderGrid(); };
    box.appendChild(b);
  });
}

/* ---------- Articles ---------- */
function renderGrid() {
  const q = $('search').value.trim().toLowerCase();
  const sort = $('sort').value;

  let list = state.items.filter((it) => {
    if (q) return it.name.toLowerCase().includes(q);
    return state.category === 'all' || it.category === state.category;
  });

  list.sort((a, b) => {
    if (sort === 'za') return b.name.localeCompare(a.name, 'fr');
    if (sort === 'pa') return a.price - b.price;
    if (sort === 'pd') return b.price - a.price;
    return a.name.localeCompare(b.name, 'fr');
  });

  const grid = $('grid');
  grid.innerHTML = '';
  list.forEach((it) => {
    const el = document.createElement('div');
    el.className = 'item';
    el.innerHTML = `
      <img src="${esc(imgPath(it.image))}" onerror="${imgFallback}" alt="">
      <div class="price">${money(it.price)}</div>
      <div class="name">${esc(it.name)}</div>`;
    el.onclick = () => addToBasket(it.name, 1);
    grid.appendChild(el);
  });
}

/* ---------- Panier ---------- */
function addToBasket(name, delta) {
  const cur = state.basket.get(name) || 0;
  const next = Math.max(0, Math.min(MAX_PER_LINE, cur + delta));
  if (next === 0) state.basket.delete(name); else state.basket.set(name, next);
  renderBasket();
}

function findItem(name) { return state.items.find((x) => x.name === name); }

function total() {
  let t = 0;
  state.basket.forEach((n, name) => { const it = findItem(name); if (it) t += it.price * n; });
  return t;
}

function renderBasket() {
  const box = $('lines');
  if (state.basket.size === 0) {
    box.innerHTML = '<div class="empty">Votre panier est vide</div>';
  } else {
    box.innerHTML = '';
    state.basket.forEach((n, name) => {
      const it = findItem(name);
      if (!it) return;
      const row = document.createElement('div');
      row.className = 'line';
      row.innerHTML = `
        <img src="${esc(imgPath(it.image))}" onerror="${imgFallback}" alt="">
        <span class="lname">${esc(it.name)}</span>
        <button class="qbtn" data-a="-">−</button>
        <span class="qty">${n}</span>
        <button class="qbtn" data-a="+">+</button>
        <span class="lprice">${money(it.price * n)}</span>
        <button class="del" data-a="x">✖</button>`;
      row.querySelector('[data-a="-"]').onclick = () => addToBasket(name, -1);
      row.querySelector('[data-a="+"]').onclick = () => addToBasket(name, 1);
      row.querySelector('[data-a="x"]').onclick = () => addToBasket(name, -9999);
      box.appendChild(row);
    });
  }
  const t = total();
  $('pay').textContent = `Total : ${money(t)}`;
  $('pay').disabled = t === 0 || state.busy;
}

$('pay').onmouseenter = () => { if (total() > 0 && !state.busy) $('pay').textContent = `Payer ${money(total())}`; };
$('pay').onmouseleave = () => { $('pay').textContent = `Total : ${money(total())}`; };

$('pay').onclick = async () => {
  if (state.busy || state.basket.size === 0) return;
  state.busy = true;
  renderBasket();
  const items = [...state.basket.entries()].map(([name, quantity]) => ({ name, quantity }));
  const res = await post('buyItems', { items, payment: state.payment });
  state.busy = false;
  if (res && res.ok) state.basket.clear();
  renderBasket();
};

$('method').onclick = () => {
  state.payment = state.payment === 'cash' ? 'card' : 'cash';
  $('method').textContent = state.payment === 'cash' ? 'En espèces' : 'Par carte';
};

/* ---------- Ouverture / fermeture ---------- */
function resetUI() {
  state.basket.clear();
  state.payment = 'cash';
  state.busy = false;
  state.category = 'all';
  $('search').value = '';
  $('sort').value = 'az';
  $('method').textContent = 'En espèces';
}

async function loadCategories() {
  const cfg = await post('getConfig');
  if (cfg && Array.isArray(cfg.Categories) && cfg.Categories.length) {
    state.categories = cfg.Categories.map((c) => ({ id: c.id, name: c.name }));
  } else {
    state.categories = [{ id: 'all', name: 'Tout' }];
  }
  if (!state.categories.some((c) => c.id === state.category)) state.category = state.categories[0].id;
  renderCategories();
  renderGrid();
}

function openShop() {
  resetUI();
  renderBasket();
  $('shop').classList.remove('hidden');
  loadCategories();
}

function closeShop() {
  $('shop').classList.add('hidden');
  state.basket.clear();
}

$('close').onclick = () => post('close');
$('quit').onclick = () => post('close');
$('search').oninput = renderGrid;
$('sort').onchange = renderGrid;

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && !$('shop').classList.contains('hidden')) post('close');
});

window.addEventListener('message', (e) => {
  const m = e.data || {};

  switch (m.action) {
    case 'showShopPrompt': {
      const p = $('shopPrompt');
      $('shopPromptKey').innerText = m.key || 'E';
      $('shopPromptLabel').innerText = m.label || 'Boutique';
      p.style.left = `${m.x * 100}%`;
      p.style.top = `${m.y * 100}%`;
      p.classList.remove('hidden');
      break;
    }
    case 'hideShopPrompt':
      $('shopPrompt').classList.add('hidden');
      break;
    case 'open':
      openShop();
      break;
    case 'loadProducts':
      state.items = (m.items || []).map((p) => ({
        name: p.name, price: Number(p.price) || 0, category: p.category || 'all', image: p.image,
      }));
      if (m.shopName) $('title').textContent = m.shopName;
      renderGrid();
      renderBasket();
      break;
    case 'close':
      closeShop();
      break;
  }
});
