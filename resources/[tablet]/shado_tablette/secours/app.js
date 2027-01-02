'use strict';

const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'shado_tablette';

const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const A = x => Array.isArray(x) ? x : (x && typeof x === 'object' ? Object.values(x) : []);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const pad = n => String(n).padStart(2, '0');
const fmtTime = t => { if (!t) return '--:--'; const d = new Date(t * 1000); return `${pad(d.getHours())}:${pad(d.getMinutes())}`; };
const fmtDate = t => { if (!t) return '—'; const d = new Date(t * 1000); return `${pad(d.getDate())}/${pad(d.getMonth() + 1)}/${d.getFullYear()}`; };
const fmtDT = t => t ? `${fmtDate(t)} ${fmtTime(t)}` : '—';
const now = () => Math.floor(Date.now() / 1000);
const ago = t => {
    if (!t) return '';
    const s = Math.max(0, now() - t);
    if (s < 60) return 'à l\'instant';
    if (s < 3600) return `il y a ${Math.floor(s / 60)} min`;
    if (s < 86400) return `il y a ${Math.floor(s / 3600)} h`;
    return `il y a ${Math.floor(s / 86400)} j`;
};
const initials = n => String(n || '?').split(/\s+/).filter(Boolean).slice(0, 2).map(p => p[0].toUpperCase()).join('');
const clone = o => JSON.parse(JSON.stringify(o));

async function post(endpoint, body) {
    if (window.__MOCK__) return window.__MOCK__(endpoint, body);
    try {
        const r = await fetch(`https://${RES}/${endpoint === 'takePhoto' ? '' : 'sec_'}${endpoint}`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(body || {}) });
        return await r.json();
    } catch (e) { return {}; }
}
const api = (name, data) => post('action', { name, data: data || {} });
const cli = (name, data) => post('client', { name, data: data || {} });

function play(file, volume = 1) {
    if (!file) return;
    try {
        const a = new Audio(`sounds/${file}`);
        a.volume = Math.max(0, Math.min(1, volume));
        a.play().catch(() => { });
    } catch (e) { }
}

const S = {
    open: false,
    me: null,
    cfg: null,
    live: { vehicles: [], posts: [], interventions: [], calls: [], stationnaires: [], settings: {} },
    pos: {},
    page: 'home',
    bips: [],
    ps: {},
    personnel: null,
};

function normalize(st) {
    st = st || {};
    const vehicles = A(st.vehicles).map(v => ({
        ...v,
        crew: { conducteur: v.crew?.conducteur || null, chef: v.crew?.chef || null, equipiers: A(v.crew?.equipiers) },
        astreinte: A(v.astreinte),
    }));
    return {
        vehicles,
        posts: A(st.posts).map(p => ({ ...p, armement: A(p.armement), astreinte: A(p.astreinte) })),
        interventions: A(st.interventions).map(i => ({ ...i, vehicles: A(i.vehicles), agents: A(i.agents), timeline: A(i.timeline), pending: A(i.pending), renforts: (i.renforts && !Array.isArray(i.renforts)) ? i.renforts : {} })),
        calls: A(st.calls),
        stationnaires: A(st.stationnaires),
        settings: st.settings || {},
        others: A(st.others),
        fires: A(st.fires),
        annonces: A(st.annonces),
        hydrants: Number(st.hydrants) || 0,
    };
}

const statusOf = code => A(S.cfg?.statusList).find(s => s.code === Number(code)) || { code, label: '?', short: '?', color: '#888' };
const conduiteOf = id => A(S.cfg?.conduites).find(c => c.id === id) || { id, label: (id || '—').toUpperCase(), color: '#ddd', text: '#222' };
const vtype = t => (S.cfg?.vehicleTypes || {})[t] || { label: t, icon: 'fa-truck', equipiers: 2 };
const vehById = id => S.live.vehicles.find(v => v.id === id);
const interById = id => S.live.interventions.find(i => Number(i.id) === Number(id));
const jobCfg = j => (S.cfg?.jobs || {})[j] || {};
const crewMembers = v => [v.crew.chef, v.crew.conducteur, ...v.crew.equipiers].filter(Boolean);
const isAvailable = v => A(S.cfg?.availableStatus).includes(Number(v.status)) && !v.intervention;
const myVehicle = () => S.me && S.live.vehicles.find(v => crewMembers(v).some(m => m.identifier === S.me.identifier));
const myRole = v => !v ? null : v.crew.chef?.identifier === S.me.identifier ? 'Chef d\'agrès' : v.crew.conducteur?.identifier === S.me.identifier ? 'Conducteur' : 'Équipier';
const amStationnaire = () => S.live.stationnaires.some(s => Number(s.src) === Number(S.me?.src));
const stationnaireMode = () => S.live.settings.stationnaireEnabled && S.live.stationnaires.length > 0;
const canManage = () => S.me?.isManager || amStationnaire();
const interColor = i => conduiteOf(i.conduite).color === '#f4f1ea' ? '#7a7366' : conduiteOf(i.conduite).color;

function toast(msg, kind = 'success') {
    const icons = { success: 'fa-circle-check', error: 'fa-circle-xmark', warning: 'fa-triangle-exclamation', info: 'fa-circle-info' };
    const el = document.createElement('div');
    el.className = `toast ${kind}`;
    el.innerHTML = `<i class="fa-solid ${icons[kind] || icons.info}"></i><span>${esc(msg)}</span>`;
    $('#toasts').appendChild(el);
    setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 300); }, 3200);
}

function result(r, okMsg) {
    if (r && r.ok) { if (okMsg) toast(okMsg, 'success'); return true; }
    toast(r?.msg || 'Action impossible.', 'error');
    return false;
}

const Modals = [];
function modal({ title, body, foot = '', size = '', light = false, onSync = null, onClose = null }) {
    const bg = document.createElement('div');
    bg.className = 'modal-bg';
    bg.innerHTML = `<div class="modal ${size}">
        <div class="modal-head ${light ? 'light' : ''}"><h3>${title}</h3><button class="x" data-x><i class="fa-solid fa-xmark"></i></button></div>
        <div class="modal-body">${body}</div>
        ${foot ? `<div class="modal-foot">${foot}</div>` : ''}
    </div>`;
    $('#modal-root').appendChild(bg);
    const m = { el: bg, onSync, onClose, close: () => { bg.remove(); const i = Modals.indexOf(m); if (i >= 0) Modals.splice(i, 1); if (m.onClose) m.onClose(); } };
    Modals.push(m);
    bg.querySelector('[data-x]').onclick = m.close;
    bg.addEventListener('mousedown', e => { if (e.target === bg) m.close(); });
    return m;
}

function confirmBox(text, okLabel = 'Confirmer') {
    return new Promise(res => {
        const m = modal({
            title: 'Confirmation', size: 'sm',
            body: `<p style="font-size:calc(13 * var(--px));line-height:1.5">${text}</p>`,
            foot: `<button class="btn" data-no>Annuler</button><button class="btn primary" data-yes>${esc(okLabel)}</button>`,
            onClose: () => res(false),
        });
        m.el.querySelector('[data-no]').onclick = () => m.close();
        m.el.querySelector('[data-yes]').onclick = () => { m.onClose = null; m.close(); res(true); };
    });
}

function promptBox(title, label, placeholder = '', multiline = false) {
    return new Promise(res => {
        const m = modal({
            title, size: 'sm',
            body: `<div class="field"><label>${esc(label)}</label>${multiline ? `<textarea class="inp" rows="4" placeholder="${esc(placeholder)}"></textarea>` : `<input class="inp" placeholder="${esc(placeholder)}">`}</div>`,
            foot: `<button class="btn" data-no>Annuler</button><button class="btn primary" data-yes>Valider</button>`,
            onClose: () => res(null),
        });
        const inp = m.el.querySelector('.inp');
        setTimeout(() => inp.focus(), 50);
        m.el.querySelector('[data-no]').onclick = () => m.close();
        m.el.querySelector('[data-yes]').onclick = () => { const v = inp.value.trim(); m.onClose = null; m.close(); res(v); };
    });
}

function statusChip(code) {
    const s = statusOf(code);
    return `<span class="st-chip" style="color:${s.color}"><i style="background:${s.color}"></i>${esc(s.short || s.label)}</span>`;
}
function conduiteBadge(id) {
    const c = conduiteOf(id);
    return `<span class="badge" style="background:${c.color};color:${c.text};box-shadow:inset 0 0 0 1px rgba(0,0,0,.12)">${esc(c.label)}</span>`;
}
function emptyState(icon, text) { return `<div class="empty"><i class="fa-solid ${icon}"></i>${text}</div>`; }

function statusMenu(anchor, vehicle) {
    closeDropdowns();
    const dd = document.createElement('div');
    dd.className = 'dropdown';
    dd.innerHTML = A(S.cfg.statusList).map(s => `<button data-c="${s.code}" class="${Number(vehicle.status) === s.code ? 'cur' : ''}"><span class="code" style="background:${s.color}">${s.code}</span>${esc(s.label)}</button>`).join('');
    anchor.appendChild(dd);
    dd.addEventListener('click', async e => {
        e.stopPropagation();
        const b = e.target.closest('button[data-c]');
        if (!b) return;
        closeDropdowns();
        result(await api('setStatus', { vehicleId: vehicle.id, code: Number(b.dataset.c) }), `${vehicle.label} : statut ${b.dataset.c}`);
    });
}
function closeDropdowns() { $$('.dropdown').forEach(d => d.remove()); }
document.addEventListener('click', e => { if (!e.target.closest('.dropdown') && !e.target.closest('[data-dd]')) closeDropdowns(); });

function emblem(job) {
    const jc = jobCfg(job);
    if (jc.logo) return `<img src="${esc(jc.logo)}" alt="">`;
    if (jc.canAccessMedical) {
        return `<svg viewBox="0 0 40 40"><g fill="var(--main)" transform="translate(20 20)">
            <rect x="-4.5" y="-17" width="9" height="34" rx="1.5"/>
            <rect x="-4.5" y="-17" width="9" height="34" rx="1.5" transform="rotate(60)"/>
            <rect x="-4.5" y="-17" width="9" height="34" rx="1.5" transform="rotate(-60)"/></g>
            <path d="M20 9v22M17 13c4-2 6 1 3 3s-1 5 3 3" stroke="#fff" stroke-width="1.6" fill="none" stroke-linecap="round"/></svg>`;
    }
    return `<svg viewBox="0 0 40 40"><path d="M20 3l14 5v10c0 9-6 16-14 19C12 34 6 27 6 18V8z" fill="var(--main)"/>
        <path d="M20 10c3 4 6 6 6 11a6 6 0 01-12 0c0-2 1-4 2-5 0 2 1 3 2 3 0-3 0-6 2-9z" fill="#fff"/></svg>`;
}

const canFire = () => !!(S.cfg?.incendie?.enabled && S.me && S.me.canIncendie !== false);
const fireCats = () => canFire() ? A(S.cfg?.incendie?.categories) : [];
const fireCat = id => fireCats().find(c => c.id === id) || null;
const activeFires = () => A(S.live.fires).filter(f => f.status === 'actif');
function catBadge(id) {
    const c = canFire() ? fireCat(id) : null;
    if (!c) return '';
    return `<span class="badge" style="background:${c.color};color:#fff"><i class="fa-solid ${c.icon}"></i>${esc(c.short)}</span>`;
}
const dist = (a, b) => (a && b && a.x !== undefined && b.x !== undefined) ? Math.hypot(Number(a.x) - Number(b.x), Number(a.y) - Number(b.y)) : null;
const fmtDist = d => d === null || d === undefined ? '—' : d < 1000 ? `${Math.round(d)} m` : `${(d / 1000).toFixed(1).replace('.', ',')} km`;
function vehPos(v) {
    if (S.pos[v.id]) return S.pos[v.id];
    const c = (S.cfg?.casernes || {})[v.caserne];
    return c ? { x: c.x, y: c.y, atBase: true } : null;
}

const NAV = [
    { g: 'Opérations' },
    { id: 'home', icon: 'fa-house', label: 'Tableau de bord' },
    { id: 'interventions', icon: 'fa-tower-broadcast', label: 'Interventions', nb: () => S.live.interventions.filter(i => i.status === 'attente').length || S.live.interventions.length, nbSoft: () => !S.live.interventions.some(i => i.status === 'attente') },
    { id: 'sta', icon: 'fa-headset', label: () => jobCfg(S.me.jobKey).staLabel || 'Golf / STA', nb: () => S.live.calls.length },
    { id: 'stationnaire', icon: 'fa-desktop', label: 'Stationnaire', nb: () => S.live.interventions.filter(i => i.status === 'attente' && i.own).length },
    { id: 'carte', icon: 'fa-map-location-dot', label: 'Carte' },
    { id: 'incendie', icon: 'fa-fire', label: 'Incendie', nb: () => activeFires().length, hide: () => !canFire() },
    { id: 'engins', icon: 'fa-truck-field', label: 'Engins' },
    { id: 'operationnel', icon: 'fa-truck-medical', label: 'Mon engin' },
    { id: 'garde', icon: 'fa-clipboard-list', label: 'Garde' },
    { g: 'Médical' },
    { id: 'patients', icon: 'fa-folder-open', label: 'Patients & bilans', hide: () => !(S.me.canPatients || S.me.canMedical) },
    { id: 'bilan', icon: 'fa-file-waveform', label: 'Fiche bilan' },
    { id: 'protocoles', icon: 'fa-book-medical', label: 'Protocoles' },
    { g: 'Gestion' },
    { id: 'stats', icon: 'fa-chart-column', label: 'Statistiques' },
    { id: 'archives', icon: 'fa-box-archive', label: 'Archives' },
    { id: 'bipper', icon: 'fa-pager', label: 'Bipeur', nb: () => S.unread || 0 },
    { id: 'rh', icon: 'fa-users-gear', label: 'Ressources humaines', hide: () => !S.me.isBoss },
];
const callv = (v) => typeof v === 'function' ? v() : v;

function navGroups() {
    const groups = [];
    NAV.forEach(n => {
        if (n.g) groups.push({ label: n.g, items: [] });
        else if (!(n.hide && n.hide())) groups[groups.length - 1].items.push(n);
    });
    return groups.filter(g => g.items.length);
}

function renderSidebar() {
    const jc = jobCfg(S.me.jobKey);
    const cur = S.page === 'medical' ? 'patients' : S.page;
    const groups = navGroups();
    const active = groups.find(g => g.items.some(n => n.id === cur)) || groups[0];
    const count = n => (n.nb ? n.nb() : 0);
    const tabs = groups.map((g, i) => {
        const alert = g !== active && g.items.some(n => count(n) && !(n.nbSoft && n.nbSoft()));
        return `<button type="button" class="rf-group ${g === active ? 'on' : ''}" data-group="${i}">${esc(g.label)}${alert ? '<i></i>' : ''}</button>`;
    }).join('');
    const items = active.items.map(n => {
        const nb = count(n);
        return `<button class="sb-item ${cur === n.id ? 'on' : ''}" data-nav="${n.id}"><i class="fa-solid ${n.icon}"></i><span>${esc(callv(n.label))}</span>${nb ? `<em class="${n.nbSoft && n.nbSoft() ? 'soft' : ''}">${nb}</em>` : ''}</button>`;
    }).join('');
    $('#sidebar').innerHTML = `
        <div class="sb-city"><img src="img/parislife.png" alt=""><b>PARISLIFE</b></div>
        <div class="sb-brand"><div class="emblem">${emblem(S.me.jobKey)}</div>
            <div class="txt"><b>${esc(jc.shortLabel || jc.label || '')}</b><small>${esc(jc.staLabel || 'CTA')}</small></div></div>
        <div class="rf-groups">${tabs}</div>
        <nav class="sb-nav">${items}</nav>
        ${userFooter()}`;
    $$('[data-nav]', $('#sidebar')).forEach(b => b.onclick = () => go(b.dataset.nav));
    $$('[data-group]', $('#sidebar')).forEach(b => b.onclick = () => go(groups[Number(b.dataset.group)].items[0].id));
    bindFooter();
}

function renderHeader() {
    if (!S.me) return;
    renderSidebar();
    const v = myVehicle();
    const st = v ? statusOf(v.status) : null;
    $('#header').innerHTML = `
        <div class="h-right">
            ${Reglages.skin() === 'classic' && S.page !== 'home' ? '<button class="hb-pill" id="hd-home"><i class="fa-solid fa-house"></i>Accueil</button>' : ''}
            ${v ? `<button class="affect-pill" data-dd id="hd-veh" style="background:${st.color}"><span class="dot"></span>${esc(v.label)} · ${st.code} ${esc(st.short)}</button>`
            : `<button class="hb-pill" id="hd-veh"><i class="fa-solid fa-truck"></i>Aucun engin</button>`}
            <span class="hb-pill clock" id="hd-clock">${clockTxt()}</span>
            <button class="hb-pill sq" id="hd-ref" title="Actualiser"><i class="fa-solid fa-rotate-right"></i></button>
            <button class="hb-pill sq" id="hd-close" title="Fermer"><i class="fa-solid fa-xmark"></i></button>
        </div>`;
    $('#sb-left').textContent = `${S.me.name} — ${S.me.gradeLabel || ''}`;
    $('#hd-veh').onclick = e => { e.stopPropagation(); if (v) statusMenu($('#hd-veh'), v); else openPickVehicle(); };
    $('#hd-ref').onclick = refreshData;
    if ($('#hd-home')) $('#hd-home').onclick = () => go('home');
    $('#hd-close').onclick = closeTablet;
}
const clockTxt = () => { const d = new Date(); return `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`; };

function openPickVehicle() {
    const m = modal({
        title: '<i class="fa-solid fa-truck"></i> Choisir un engin', size: 'sm',
        body: `<div class="pick-list">${S.live.vehicles.map(v => {
            const s = statusOf(v.status), t = vtype(v.type), crew = crewMembers(v);
            return `<button class="pick-row" data-pk="${v.id}"><span class="ico"><i class="fa-solid ${t.icon}"></i></span><span class="bd"><b>${esc(v.label)}</b><small>${esc(v.type)} · ${crew.length ? esc(crew.map(c => c.name).join(', ')) : 'aucun équipage'}</small></span><span class="st-chip" style="color:${s.color}"><i style="background:${s.color}"></i>${esc(s.short)}</span></button>`;
        }).join('') || emptyState('fa-truck', 'Aucun engin')}</div>`,
    });
    $$('[data-pk]', m.el).forEach(b => b.onclick = async () => { if (result(await api('crewAdd', { vehicleId: b.dataset.pk }), 'Affectation enregistrée')) m.close(); });
}

function applyTheme() {
    const t = jobCfg(S.me.jobKey).theme || {};
    const r = document.documentElement.style;
    if (t.main) r.setProperty('--main', t.main);
    if (t.dark) r.setProperty('--dark', t.dark);
    if (t.soft) r.setProperty('--soft', t.soft);
}

const Pages = {};
let currentPage = null;

function dutyScreen() {
    if (currentPage && currentPage.unmount) currentPage.unmount();
    currentPage = null;
    Modals.slice().forEach(m => m.close());
    $('#content').innerHTML = '<div style="display:flex;flex-direction:column;align-items:center;justify-content:center;height:100%;gap:16px;text-align:center"><h2>Hors service</h2><p>Prenez votre service pour utiliser la tablette.</p><button type="button" style="padding:14px 28px;font-weight:700;cursor:pointer;border:0;border-radius:10px;background:#1f8b4c;color:#fff">Prendre le service</button></div>';
    $('#content button').onclick = async () => {
        const r = await api('dutySet', { on: true });
        if (r && r.on) { S.onDuty = true; go(S.page && Pages[S.page] ? S.page : 'home'); }
        else toast((r && r.error) || 'Prise de service impossible.', 'error');
    };
}

async function enter() {
    const r = await api('dutyState');
    S.onDuty = !!(r && r.on);
    go(S.page && Pages[S.page] ? S.page : 'home');
}

function go(name, params) {
    if (!S.onDuty) return dutyScreen();
    if (name === 'medical') name = 'patients';
    if (!Pages[name]) name = 'home';
    if (currentPage && currentPage.unmount) currentPage.unmount();
    Modals.slice().forEach(m => m.close());
    S.page = name;
    const el = document.createElement('div');
    el.className = `page page-${name}`;
    $('#content').innerHTML = '';
    $('#content').appendChild(el);
    currentPage = Reglages.pageFor(name);
    if (name === 'bipper') S.unread = 0;
    currentPage.mount(el, params || {});
    if (S.me) renderHeader();
}

function onLive() {
    renderHeader();
    if (currentPage && currentPage.update) currentPage.update();
    Modals.forEach(m => m.onSync && m.onSync());
}

async function init() {
    const r = await api('init');
    if (!r || !r.me) { toast('Accès refusé.', 'error'); return false; }
    S.me = r.me;
    S.cfg = r.config;
    S.live = normalize(r.state);
    S.account = r.account || {};
    applyTheme();
    renderHeader();
    return true;
}

function scaleTablet() {
    const vw = window.innerWidth, vh = window.innerHeight;
    const th = Math.min(vh * 0.78, (vw * 0.88) * 3 / 4.25);
    const tw = th * 4.25 / 3;
    const u = Math.min((tw - 12.8) * 0.985 / 1328, (th - 12.8) * 0.98 / 857);
    const r = document.documentElement.style;
    r.setProperty('--th', `${th.toFixed(2)}px`);
    r.setProperty('--tw', `${tw.toFixed(2)}px`);
    r.setProperty('--px', `${u.toFixed(4)}px`);
}
scaleTablet();
window.addEventListener('resize', scaleTablet);

async function openTablet() {
    $('#tablet-wrap').classList.remove('hidden');
    scaleTablet();
    S.open = true;
    hideLogin();
    const ok = await init();
    if (ok) showLogin();
}

function closeTablet() {
    S.open = false;
    if (currentPage && currentPage.unmount) currentPage.unmount();
    currentPage = null;
    $('#content').innerHTML = '';
    Modals.slice().forEach(m => m.close());
    $('#tablet-wrap').classList.add('hidden');
    post('close');
}

document.addEventListener('keydown', e => {
    if (e.key !== 'Escape' || !S.open) return;
    if (Modals.length) return Modals[Modals.length - 1].close();
    closeTablet();
});

setInterval(() => {
    const d = new Date();
    const el = $('#sb-clock');
    if (el) el.textContent = `${pad(d.getHours())}:${pad(d.getMinutes())}`;
    const hc = $('#hd-clock');
    if (hc) hc.textContent = clockTxt();
}, 1000);

function hideLogin() { const el = $('#login'); if (el) el.remove(); }

function proCard(c) {
    const num = String(c.number || '').replace(/(\d{4})(\d{4})/, '$1 $2');
    return `<button class="procard" id="lg-card" title="Appuyez sur la carte pour vous authentifier">
        <span class="pc-band"></span>
        <span class="pc-title"><b>${esc(c.title || 'Secours')}</b><span>Carte professionnelle</span></span>
        <span class="pc-seal">${emblem(S.me.jobKey)}</span>
        <span class="pc-info"><span class="pc-name">${esc(c.name)}</span><span class="pc-lbl">Grade</span><span class="pc-val">${esc(c.grade || '—')}</span><span class="pc-lbl">Matricule</span><span class="pc-val">${esc(c.matricule || '—')}</span></span>
        <span class="pc-photo">${S.account.profile && S.account.profile.photo ? `<img src="${esc(S.account.profile.photo)}" alt="" style="width:100%;height:100%;object-fit:cover">` : '<i class="fa-solid fa-user"></i>'}</span>
        <span class="pc-num">${esc(num)}</span><span class="pc-rf">RF</span>
        <span class="pc-fine">Carte strictement personnelle, réservée aux besoins du service.</span></button>`;
}

function showLogin() {
    hideLogin();
    Modals.slice().forEach(m => m.close());
    const acc = S.account || {};
    const el = document.createElement('div');
    el.id = 'login';
    el.innerHTML = `
        <div class="lg-head"><img src="img/parislife.png" alt=""><div><b>Parislife</b><small>${esc(jobCfg(S.me.jobKey).label || '')}</small></div>
            <button class="btn" id="lg-close" title="Fermer"><i class="fa-solid fa-xmark"></i></button></div>
        <div class="lg-alert"><i class="fa-solid fa-triangle-exclamation"></i>Veuillez vous authentifier</div>
        <div class="lg-grid">
            <div class="lg-col"><h3>Par carte professionnelle</h3>${proCard(acc.card || {})}<p>Appuyez sur la carte pour vous authentifier.</p></div>
            <div class="lg-col"><h3>Par identifiant / matricule</h3>
                <div class="field"><label>Identifiant ou matricule</label><input class="inp" id="lg-id" value="${esc(acc.login || '')}" autocomplete="off" spellcheck="false"></div>
                <div class="field"><label>Mot de passe</label><input class="inp" id="lg-pw" type="password" autocomplete="off" placeholder="${acc.hasPassword ? 'Mot de passe' : 'Aucun mot de passe défini'}"></div>
                <div class="lg-actions"><button class="link" id="lg-forgot">Mot de passe oublié ?</button><button class="btn primary" id="lg-go"><i class="fa-solid fa-check"></i>Se connecter</button></div></div>
        </div>
        <div class="lg-foot"><i class="fa-solid fa-lock"></i> Poste sécurisé — accès réservé aux agents habilités</div>`;
    $('#modal-root').parentElement.appendChild(el);

    let busy = false;
    const login = async (data, typed) => {
        if (busy) return;
        busy = true;
        const isCard = data.method !== 'password';
        const pc = el.querySelector('#lg-card');
        if (isCard && pc) pc.classList.add('scanning');
        const wait = document.createElement('div');
        wait.className = 'lg-busy';
        wait.setAttribute('role', 'status');
        wait.innerHTML = `<div class="lg-spin"></div><b>Connexion en cours…</b><small>${isCard ? 'Lecture de la carte professionnelle…' : 'Vérification de vos accès…'}</small>`;
        el.parentElement.appendChild(wait);
        const t0 = Date.now();
        const r = await api('accLogin', data);
        const left = 1200 - (Date.now() - t0);
        if (left > 0) await new Promise(res => setTimeout(res, left));
        wait.remove();
        if (pc) pc.classList.remove('scanning');
        busy = false;
        if (!el.isConnected || !S.open) return;
        if (!result(r)) return;
        if (r.mustChange && !(await changePassword(typed, typed === undefined))) return api('accLogout');
        hideLogin();
        enter();
    };
    const setup = async () => {
        if (await setupAccount()) { hideLogin(); enter(); }
    };
    const submit = () => {
        if (!acc.hasPassword) return setup();
        const id = $('#lg-id').value.trim(), pw = $('#lg-pw').value;
        if (!id || !pw) return toast('Saisissez votre identifiant et votre mot de passe.', 'error');
        login({ method: 'password', login: id, password: pw }, pw);
    };
    $('#lg-card').onclick = () => (acc.hasPassword ? login({ method: 'card' }) : setup());
    $('#lg-go').onclick = submit;
    $('#lg-pw').onkeydown = e => { if (e.key === 'Enter') submit(); };
    $('#lg-close').onclick = closeTablet;
    $('#lg-forgot').onclick = async () => {
        const msg = await promptBox('Mot de passe oublié', 'Message à votre hiérarchie (facultatif)', '', true);
        if (msg !== null) result(await api('accRequestReset', { message: msg }), 'Demande transmise à votre hiérarchie.');
    };
    if (!acc.hasPassword) setup();
}

function accountForm(title, rows, okLabel, save) {
    return new Promise(res => {
        const m = modal({
            title, size: 'sm',
            body: rows.map(([id, label, type, value]) => `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>${label}</label><input class="inp" type="${type}" id="${id}" value="${esc(value || '')}" maxlength="${type === 'text' ? 24 : 64}" autocomplete="off" spellcheck="false"></div>`).join(''),
            foot: `<button class="btn" data-no>Annuler</button><button class="btn primary" data-yes>${okLabel}</button>`,
            onClose: () => res(false),
        });
        m.el.querySelector('[data-no]').onclick = () => m.close();
        m.el.querySelector('[data-yes]').onclick = async () => {
            if (!(await save(id => m.el.querySelector(id)?.value || ''))) return;
            m.onClose = null; m.close(); res(true);
        };
    });
}

function setupAccount() {
    return accountForm('Créer votre compte', [['su-id', 'Identifiant (3 à 24 caractères)', 'text', S.account.login], ['su-pw', 'Mot de passe (6 caractères minimum)', 'password'], ['su-pw2', 'Confirmation', 'password']], 'Créer mon compte', async v => {
        if (v('#su-pw') !== v('#su-pw2')) { toast('Les deux saisies ne correspondent pas.', 'error'); return false; }
        const r = await api('accSetup', { login: v('#su-id'), new: v('#su-pw') });
        if (!result(r, 'Compte créé.')) return false;
        S.account.login = r.login; S.account.hasPassword = true;
        return true;
    });
}

function changeLogin() {
    if (!S.account.hasPassword) return toast("Créez d'abord un mot de passe.", 'error');
    accountForm("Changer d'identifiant", [['cl-id', 'Nouvel identifiant', 'text', S.account.login], ['cl-pw', 'Mot de passe actuel', 'password']], 'Enregistrer', async v => {
        const r = await api('accSetLogin', { login: v('#cl-id'), password: v('#cl-pw') });
        if (!result(r, 'Identifiant modifié.')) return false;
        S.account.login = r.login;
        return true;
    });
}

function openProfile() {
    const p = S.account.profile || {};
    const shot = /^data:/.test(p.photo || '');
    const field = (id, label, value, max) => `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>${label}</label><input class="inp" type="text" id="${id}" maxlength="${max}" value="${esc(value || '')}" autocomplete="off" spellcheck="false"></div>`;
    const m = modal({
        title: 'Mon profil', size: 'sm',
        body: field('pf-photo', shot ? 'Lien photo (vide = garder la photo actuelle)' : 'Lien de la photo (https://…)', shot ? '' : p.photo, 400)
            + field('pf-email', 'Adresse mail', p.email, 80)
            + field('pf-address', 'Adresse', p.address, 120) + field('pf-bio', 'Présentation', p.bio, 300),
        foot: '<button class="btn" data-shot>Prendre une photo en jeu</button><button class="btn" data-no>Annuler</button><button class="btn primary" data-yes>Enregistrer</button>',
    });
    m.el.querySelector('[data-no]').onclick = () => m.close();
    m.el.querySelector('[data-shot]').onclick = async () => {
        const s = await post('takePhoto', {});
        if (!s || !s.image) { if (s && s.error) result(s); return; }
        const img = new Image();
        img.onload = async () => {
            const c = document.createElement('canvas'), k = Math.max(400 / img.width, 500 / img.height);
            c.width = 400; c.height = 500;
            c.getContext('2d').drawImage(img, (400 - img.width * k) / 2, (500 - img.height * k) / 2, img.width * k, img.height * k);
            const r = await api('accProfileSave', { ...p, photo: c.toDataURL('image/jpeg', 0.8) });
            if (!result(r, 'Photo enregistrée.')) return;
            S.account.profile = r.profile;
            m.close(); renderSidebar();
        };
        img.src = s.image;
    };
    m.el.querySelector('[data-yes]').onclick = async () => {
        const v = id => m.el.querySelector(id).value.trim();
        const r = await api('accProfileSave', { photo: v('#pf-photo') || (shot ? p.photo : ''), email: v('#pf-email'), address: v('#pf-address'), bio: v('#pf-bio') });
        if (!result(r, 'Profil enregistré.')) return;
        S.account.profile = r.profile;
        m.close(); renderSidebar();
    };
}

function changePassword(old, first) {
    const askOld = old === undefined && !first && !!S.account.hasPassword;
    const field = (id, label) => `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>${label}</label><input class="inp" type="password" id="${id}" maxlength="64"></div>`;
    return new Promise(res => {
        const m = modal({
            title: S.account.hasPassword ? 'Changer le mot de passe' : 'Créer votre mot de passe', size: 'sm',
            body: (askOld ? field('pw-old', 'Mot de passe actuel') : '') + field('pw-new', 'Nouveau mot de passe (6 caractères minimum)') + field('pw-new2', 'Confirmation'),
            foot: '<button class="btn" data-no>Annuler</button><button class="btn primary" data-yes>Enregistrer</button>',
            onClose: () => res(false),
        });
        m.el.querySelector('[data-no]').onclick = () => m.close();
        m.el.querySelector('[data-yes]').onclick = async () => {
            const v = id => m.el.querySelector(id)?.value || '';
            if (v('#pw-new') !== v('#pw-new2')) return toast('Les deux saisies ne correspondent pas.', 'error');
            if (!result(await api('accSetPassword', { old: askOld ? v('#pw-old') : old, new: v('#pw-new') }), 'Mot de passe enregistré.')) return;
            S.account.hasPassword = true;
            m.onClose = null; m.close(); res(true);
        };
    });
}

let pagerTimer = null;
function showPager(data, silent) {
    const t = now();
    if (!silent) {
        S.bips.unshift({ ...data, t });
        S.bips = S.bips.slice(0, 40);
        if (!(S.open && S.page === 'bipper')) S.unread = (S.unread || 0) + 1;
        playNotif(S.cfg?.bipSound || 'bip.ogg', S.cfg?.bipVolume ?? 0.6);
        if (S.open && S.me) renderSidebar();
    }
    $('#pager-title').textContent = data.title || 'BIP';
    $('#pager-time').textContent = fmtTime(t);
    $('#pager-msg').textContent = data.message || '';
    const p = $('#pager');
    p.classList.remove('hidden', 'shake');
    void p.offsetWidth;
    p.classList.add('shake');
    clearTimeout(pagerTimer);
    pagerTimer = setTimeout(() => p.classList.add('hidden'), 15000);
    $('#pager-count').textContent = S.bips.length ? `${S.bips.length} MSG` : '';
    if (S.open && S.page === 'bipper' && currentPage.update) currentPage.update();
}
$('#pager').addEventListener('click', () => $('#pager').classList.add('hidden'));

let bannerTimer = null;
function showCallBanner(data) {
    const b = $('#call-banner');
    b.className = data.type === '15' ? 't15' : '';
    b.innerHTML = `<div class="ty">${esc(data.type)}</div><div><b>APPEL ENTRANT — ${esc(data.type)}</b><p>${esc(data.street || '')}</p><p>${esc((data.message || '').slice(0, 90))}</p></div>`;
    playNotif(S.cfg?.callSound || 'appel.ogg', 0.6);
    clearTimeout(bannerTimer);
    bannerTimer = setTimeout(() => b.classList.add('hidden'), 7000);
}

function showInterPopup(d) {
    const root = $('#inter-pop');
    const el = document.createElement('div');
    el.className = `ipop ${d.fire ? 'fire' : ''}`;
    const col = d.catColor || 'var(--main, #ce1126)';
    el.style.setProperty('--c', col);
    const prio = d.priorite || (d.conduite === 'rouge' ? 'Urgence absolue' : '');
    el.innerHTML = `
        <div class="ip-top"><span class="ip-ico"><i class="fa-solid ${d.catIcon || (d.fire ? 'fa-fire' : 'fa-tower-broadcast')}"></i></span>
            <span class="ip-svc">${esc(d.service || '')} · INTERVENTION #${esc(d.id)}</span><span class="ip-now">maintenant</span></div>
        <h4>${esc(d.catLabel && d.fire ? d.catLabel : d.motif || '')}</h4>
        <p class="ip-sub">${esc(d.renfort ? d.note : (d.fire ? 'Nouvelle intervention' : (d.note || 'Nouvelle intervention')))}</p>
        <div class="ip-tags">${prio ? `<span class="ip-prio"><i></i>${esc(prio)}</span>` : ''}<span class="ip-time">${fmtTime(d.time || now())}</span>${d.numero ? `<span class="ip-time">N° ${esc(d.numero)}</span>` : ''}</div>
        <div class="ip-box"><div><i class="fa-solid fa-location-dot"></i>${esc(d.adresse || 'Adresse non renseignée')}</div>
            ${d.distance !== undefined ? `<div><i class="fa-solid fa-location-arrow"></i>À <b>${fmtDist(d.distance)}</b> de vous</div>` : ''}</div>
        <div class="ip-foot">${esc(d.fire ? 'Départ de feu détecté' : (d.renfort ? 'Engagez vos moyens depuis la tablette' : 'Ouvrez la tablette pour le détail'))}</div>`;
    root.prepend(el);
    while (root.children.length > 3) root.lastElementChild.remove();
    playNotif(d.fire ? (S.cfg?.bipSound || 'bip.mp3') : (S.cfg?.callSound || 'appel.ogg'), 0.55);
    const t = (S.cfg?.interPopupTime || 12) * 1000;
    setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 400); }, t);
    el.onclick = () => el.remove();
}

window.addEventListener('message', e => {
    const d = e.data || {};
    switch (d.type) {
        case 'open': openTablet(); break;
        case 'close':
            if (S.open) { S.open = false; if (currentPage && currentPage.unmount) currentPage.unmount(); currentPage = null; $('#content').innerHTML = ''; Modals.slice().forEach(m => m.close()); $('#tablet-wrap').classList.add('hidden'); }
            break;
        case 'sync':
            if (!S.cfg) return;
            S.live = normalize(d.state);
            if (S.open) onLive();
            break;
        case 'positions':
            S.pos = d.positions || {};
            if (d.me) S.myPos = d.me;
            if (S.open && currentPage && currentPage.positions) currentPage.positions();
            break;
        case 'bip': showPager(d.data || {}, d.silent); break;
        case 'call': showCallBanner(d.data || {}); break;
        case 'sound': play(d.file, d.volume); break;
        case 'inter': showInterPopup(d.data || {}); break;
    }
});
