// =====================================================================
//  Société (farm) — module « farm » du PRLF_Core, même design que la banque.
//  Tourne dans un cadre (iframe) de l'interface du PRLF_Core.
// =====================================================================
function resourceName() {
    if (typeof GetParentResourceName === 'function') return GetParentResourceName();
    try { return window.parent.GetParentResourceName(); } catch (e) { return 'PRLF_Core'; }
}
const RES = resourceName();
const $ = (id) => document.getElementById(id);

function post(name, body = {}) {
    return fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(body),
    }).then((r) => r.json()).catch(() => null);
}
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const euro = (v) => `${Math.round(Number(v) || 0).toLocaleString('fr-FR')} €`;
const cleanAmount = (v) => { const n = Math.floor(Number(String(v).replace(/\s|€/g, '').replace(',', '.'))); return Number.isFinite(n) && n > 0 ? n : 0; };

const S = {
    data: null,
    page: 'home',
    ptFilter: 'all',
    nearby: [],
    target: null,
    cdEnd: 0,
    cdTotal: 1,
    cdTimer: null,
    nearTimer: null,
    modal: null,
    society: null,
    chartOffset: 0,
};

const TITLES = { home: 'Accueil', points: 'Points de travail', announce: 'Annonces', billing: 'Facturation', mission: 'Missions', society: 'Société', staff: 'Employés' };
const TYPES = {
    havrest: { label: 'Récolte', icon: '<svg viewBox="0 0 24 24"><path d="M12 21V10"/><path d="M12 13c-4 0-6-2.5-6-6 3.5 0 6 2 6 6zM12 10c0-3.5 2.5-6 6-6 0 3.5-2 6-6 6z"/></svg>' },
    transform: { label: 'Traitement', icon: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/></svg>' },
    sell: { label: 'Vente', icon: '<svg viewBox="0 0 24 24"><path d="M17 6.5A6.5 6.5 0 1017 17.5"/><path d="M5 10.5h8M5 13.5h8"/></svg>' },
};
const typeOf = (t) => TYPES[t] || { label: 'Point', icon: TYPES.havrest.icon };
const ANN = {
    open: { title: "Annonce d'ouverture", desc: 'Le service est ouvert', cls: 'green', icon: '<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>' },
    close: { title: 'Annonce de fermeture', desc: 'Le service est fermé', cls: 'red', icon: '<svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></svg>' },
    recruit: { title: 'Annonce de recrutement', desc: 'La société recrute', cls: 'blue', icon: '<svg viewBox="0 0 24 24"><circle cx="10" cy="8" r="3.5"/><path d="M3.5 20a6.5 6.5 0 0113 0M19 8v6M16 11h6"/></svg>' },
};

/* ---------- Navigation ---------- */
function goto(page) {
    if (page === 'mission' && !(S.data && S.data.mission)) return;
    if (page === 'society' && !(S.data && S.data.showBalance)) return;
    if (page === 'society') loadSociety();
    if (page === 'staff' && !(S.data && S.data.showEmployees)) return;
    if (page === 'staff') loadStaff();
    S.page = page;
    document.querySelectorAll('#sideList button').forEach((b) => b.classList.toggle('active', b.dataset.page === page));
    document.querySelectorAll('.page').forEach((p) => p.classList.toggle('hidden', p.id !== `page-${page}`));
    $('pageTitle').textContent = TITLES[page] || '';
    $('dutyWarn').classList.toggle('hidden', onDuty() || !DUTY_PAGES.includes(page));

    clearInterval(S.nearTimer);
    if (page === 'billing') {
        refreshNearby();
        S.nearTimer = setInterval(refreshNearby, 1500);
    } else {
        setHover(null);
    }
}

/* ---------- Points ---------- */
function pointRow(p) {
    const t = typeOf(p.type);
    return `<div class="row">
        <div class="ico ${esc(p.type)}">${t.icon}</div>
        <div class="main-txt"><b>${esc(p.label)}</b><small>${esc(p.detail || t.label)}</small></div>
        <div class="tag">${t.label}</div>
        <div class="dist">${p.distance >= 1000 ? (p.distance / 1000).toFixed(1) + ' km' : p.distance + ' m'}</div>
        <div class="row-btns"><button class="btn blue" data-gps="${p.index}">GPS</button></div>
    </div>`;
}
function renderPoints() {
    const pts = (S.data && S.data.points) || [];
    const empty = '<div class="empty">Aucun point de travail configuré pour cette société.</div>';
    $('homePoints').innerHTML = pts.length ? pts.slice(0, 6).map(pointRow).join('') : empty;
    const list = S.ptFilter === 'all' ? pts : pts.filter((p) => p.type === S.ptFilter);
    $('pointList').innerHTML = list.length ? list.map(pointRow).join('') : (pts.length ? '<div class="empty">Aucun point de ce type.</div>' : empty);
}

/* ---------- Annonces ---------- */
function renderAnnounces() {
    const a = (S.data && S.data.announces) || {};
    $('annList').innerHTML = Object.keys(ANN).filter((k) => a[k]).map((k) => `
        <button class="ann" data-announce="${k}" data-preview="${k}">
            <span class="ico ${ANN[k].cls}">${ANN[k].icon}</span>
            <div><b>${ANN[k].title}</b><small>${ANN[k].desc}</small></div>
        </button>`).join('') || '<div class="empty">Aucune annonce configurée.</div>';
    const first = Object.keys(ANN).find((k) => a[k]);
    if (first) preview(first);
    updateCooldown();
}
function preview(k) {
    const a = S.data && S.data.announces && S.data.announces[k];
    if (!a) return;
    $('prevTitle').textContent = a.title || (S.data && S.data.label) || '';
    $('prevAuthor').textContent = (S.data && S.data.name) || '';
    $('prevMsg').textContent = a.message || '';
}
function updateCooldown() {
    const left = Math.max(0, S.cdEnd - Date.now());
    const sec = Math.ceil(left / 1000);
    const waiting = left > 0;
    document.querySelectorAll('[data-announce]').forEach((b) => (b.disabled = waiting || !onDuty()));
    $('cdLabel').textContent = waiting ? `Prochaine annonce possible dans ${sec} s` : 'Annonces disponibles';
    $('homeCooldown').textContent = waiting ? `Prochaine annonce dans ${sec} s` : 'Annonces disponibles';
    $('cdBar').style.width = waiting ? `${(left / S.cdTotal) * 100}%` : '100%';
    $('cdBar').parentElement.classList.toggle('wait', waiting);
    $('bCooldown').classList.toggle('hidden', !waiting);
    $('bCooldown').textContent = waiting ? `${sec}s` : '';
    if (!waiting) { clearInterval(S.cdTimer); S.cdTimer = null; }
}
function startCooldown(ms, total) {
    S.cdEnd = Date.now() + ms;
    S.cdTotal = total || ms || 1;
    clearInterval(S.cdTimer);
    S.cdTimer = ms > 0 ? setInterval(updateCooldown, 1000) : null;
    updateCooldown();
}
function announce(k) {
    const a = ANN[k];
    if (!a) return;
    openModal({
        title: a.title,
        desc: 'Cette annonce sera envoyée à toute la ville. Confirmer ?',
        onOk: async () => {
            const r = await post('farm_announce', { type: k });
            if (r && r.cooldown) startCooldown(r.cooldown, r.total);
        },
    });
}

/* ---------- Facturation ---------- */
async function refreshNearby() {
    const r = await post('farm_nearby');
    S.nearby = Array.isArray(r) ? r : [];
    if (S.target && !S.nearby.some((p) => p.id === S.target.id)) S.target = null;
    renderNearby();
}
function renderNearby() {
    $('nearList').innerHTML = S.nearby.length ? S.nearby.map((p) => `
        <button class="row pick${S.target && S.target.id === p.id ? ' sel' : ''}" data-player="${p.id}">
            <div class="ico"><svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="3.6"/><path d="M5 20a7 7 0 0114 0"/></svg></div>
            <div class="main-txt"><b>${esc(p.name)}</b><small>ID ${p.id}</small></div>
            <div class="dist">${p.distance} m</div>
        </button>`).join('') : '<div class="empty">Aucun joueur à proximité.</div>';
    $('billTarget').textContent = S.target ? `${S.target.name} (ID ${S.target.id})` : 'Aucun';
    checkBill();
}
function checkBill() {
    $('billSend').disabled = !(onDuty() && S.target && cleanAmount($('billAmount').value) > 0 && $('billLabel').value.trim());
}
let hovered = null;
function setHover(id) {
    if (hovered === id) return;
    hovered = id;
    post('farm_hover', { id: id ?? (S.target ? S.target.id : null) });
}
function sendBill() {
    if (!S.target) return;
    const amount = cleanAmount($('billAmount').value);
    const label = $('billLabel').value.trim();
    if (!amount || !label) return;
    const t = S.target;
    openModal({
        title: 'Envoyer la facture',
        desc: `${label} — ${euro(amount)} à ${t.name} (ID ${t.id}) ?`,
        onOk: () => { post('farm_bill', { target: t.id, amount, label }); },
    });
}

/* ---------- Missions ---------- */
function renderMission() {
    const m = S.data && S.data.mission;
    $('navMission').classList.toggle('hidden', !m);
    if (!m) return;
    $('msStatus').textContent = m.started ? 'En cours' : 'Aucune mission';
    $('msStatus').style.color = m.started ? 'var(--green)' : '';
    $('bMission').classList.toggle('hidden', !m.started);
    $('msDelay').textContent = `Délai de ${m.cooldown || 30} s entre deux actions`;
    const btn = $('msToggle');
    btn.className = `act ${m.started ? 'red' : 'green'}`;
    btn.querySelector('span').textContent = m.started ? 'Arrêter la mission' : 'Lancer la mission';
    btn.disabled = !m.started && !onDuty();
    btn.querySelector('svg').innerHTML = m.started ? '<rect x="6.5" y="6.5" width="11" height="11" rx="1"/>' : '<path d="M7 5l11 7-11 7z"/>';
}
async function toggleMission() {
    const m = S.data && S.data.mission;
    if (!m) return;
    const r = await post('farm_mission', { start: !m.started });
    if (r && typeof r.started === 'boolean') { m.started = r.started; renderMission(); }
}

/* ---------- Société (solde + graphique, comme la banque) ---------- */
const DAYS = ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'];
const pad = (n) => String(n).padStart(2, '0');
const dayKey = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
function niceMax(v) {
    if (v <= 500) return 500;
    const p = Math.pow(10, Math.floor(Math.log10(v)));
    for (const m of [1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10]) if (m * p >= v) return m * p;
    return 10 * p;
}
function shortNum(v) {
    if (v >= 1e6) return `${+(v / 1e6).toFixed(1)}M`;
    if (v >= 1e4) return `${+(v / 1e3).toFixed(1)}k`;
    return String(Math.round(v));
}

let societyLoading = null;
async function loadSociety() {
    if (societyLoading) return societyLoading;
    societyLoading = post('farm_society').then((r) => {
        S.society = r || {};
        renderSociety();
        societyLoading = null;
    });
    return societyLoading;
}

function renderSociety() {
    const so = S.society || {};
    const has = typeof so.balance === 'number';
    $('socBalance').textContent = has ? euro(so.balance) : 'Indisponible';
    $('socAccount').textContent = so.society ? `Compte ${so.society}` : '';
    $('homeBalance').textContent = has ? euro(so.balance) : '—';
    $('homeBalanceLine').classList.toggle('hidden', !(S.data && S.data.showBalance));
    renderChart();
    renderDays();
}

function renderChart() {
    const hist = {};
    ((S.society && S.society.history) || []).forEach((h) => { hist[h.day] = h; });

    const end = new Date();
    end.setHours(0, 0, 0, 0);
    end.setDate(end.getDate() - S.chartOffset * 7);
    const days = [];
    for (let k = 6; k >= 0; k--) {
        const d = new Date(end);
        d.setDate(end.getDate() - k);
        const h = hist[dayKey(d)];
        days.push({ d, in: h ? Number(h.income) || 0 : 0, out: h ? Number(h.expense) || 0 : 0 });
    }
    const max = niceMax(Math.max(0, ...days.map((x) => Math.max(x.in, x.out))));
    const steps = [1, 0.8, 0.6, 0.4, 0.2, 0];

    $('chart').innerHTML = `
        <div class="ch-axis">${steps.map((st) => `<span>${shortNum(max * st)}</span>`).join('')}</div>
        <div class="ch-plot">
            <div class="ch-grid">${steps.map(() => '<span></span>').join('')}</div>
            <div class="ch-bars">${days.map((x) => `
                <div class="ch-day">
                    <div class="ch-bar in" style="height:${(x.in / max) * 100}%" data-v="+ ${euro(x.in)}"></div>
                    <div class="ch-bar out" style="height:${(x.out / max) * 100}%" data-v="- ${euro(x.out)}"></div>
                </div>`).join('')}
            </div>
            <div class="ch-labels">${days.map((x) => `<span>${DAYS[x.d.getDay()]} ${x.d.getDate()}</span>`).join('')}</div>
        </div>`;

    const f = (d) => d.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' });
    $('chartWeek').textContent = S.chartOffset === 0 ? 'Cette semaine' : `Du ${f(days[0].d)} au ${f(days[6].d)}`;
    $('chNext').disabled = S.chartOffset === 0;
    $('chPrev').disabled = S.chartOffset >= 7; // 8 semaines d'historique

    const tin = days.reduce((a, x) => a + x.in, 0);
    const tout = days.reduce((a, x) => a + x.out, 0);
    $('wkIn').textContent = `+ ${euro(tin)}`;
    $('wkOut').textContent = `- ${euro(tout)}`;
    $('wkNet').textContent = `${tin - tout >= 0 ? '+' : '-'} ${euro(Math.abs(tin - tout))}`;
    $('wkNet').className = tin - tout >= 0 ? 'pos' : 'neg';
}
$('chPrev').addEventListener('click', () => { if (S.chartOffset < 7) { S.chartOffset++; renderChart(); } });
$('chNext').addEventListener('click', () => { if (S.chartOffset > 0) { S.chartOffset--; renderChart(); } });

function renderDays() {
    const rows = ((S.society && S.society.history) || []).slice().reverse();
    $('dayList').innerHTML = rows.length ? rows.map((h) => {
        const [y, m, d] = String(h.day).split('-').map(Number);
        const date = new Date(y, m - 1, d);
        const net = (Number(h.income) || 0) - (Number(h.expense) || 0);
        return `<div class="row">
            <div class="ico ${net >= 0 ? 'in' : 'out'}">${net >= 0
                ? '<svg viewBox="0 0 24 24"><path d="M12 19V5M6 11l6-6 6 6"/></svg>'
                : '<svg viewBox="0 0 24 24"><path d="M12 5v14M6 13l6 6 6-6"/></svg>'}</div>
            <div class="main-txt"><b>${date.toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' })}</b>
                <small>+ ${euro(h.income)} / - ${euro(h.expense)}</small></div>
            <div class="amount${net < 0 ? ' neg' : ''}">${net >= 0 ? '+' : '-'} ${euro(Math.abs(net))}</div>
        </div>`;
    }).join('') : '<div class="empty">Aucun mouvement enregistré pour le moment.</div>';
}

/* ---------- Employés ---------- */
S.staffPeriod = 'week';
async function loadStaff() {
    $('staffList').innerHTML = '<div class="empty">Chargement…</div>';
    const r = await post('farm_employees', { period: S.staffPeriod });
    const list = (r && Array.isArray(r.list)) ? r.list : [];
    let ts = 0, tb = 0;
    list.forEach((e) => { ts += e.sales || 0; tb += e.bills || 0; });
    $('stSales').textContent = euro(ts);
    $('stBills').textContent = euro(tb);
    $('stTotal').textContent = euro(ts + tb);
    const medal = ['gold', 'silver', 'bronze'];
    $('staffList').innerHTML = list.length ? list.map((e, i) => `
        <div class="row${e.former ? ' former' : ''}">
            <div class="ico ${e.total > 0 && i < 3 ? medal[i] : ''}">${i + 1}</div>
            <div class="main-txt"><b>${esc(e.name || 'Inconnu')}${e.duty ? '<span class="online">En service</span>' : (e.online ? '<span class="online idle">En ligne</span>' : '')}</b><small>${esc(e.grade)}</small></div>
            <div class="num">${euro(e.sales)}</div>
            <div class="num">${euro(e.bills)}</div>
            <div class="amount${e.total > 0 ? '' : ' zero'}">${euro(e.total)}</div>
        </div>`).join('') : '<div class="empty">Aucun employé.</div>';
}

/* ---------- Prise de service ---------- */
const DUTY_PAGES = ['home', 'announce', 'billing', 'mission', 'points'];
function onDuty() { return !!(S.data && S.data.duty); }
function renderDuty() {
    const on = onDuty();
    $('dutyBtn').classList.toggle('on', on);
    $('dutyLabel').textContent = on ? 'En service' : 'Hors service';
    $('dutyHint').textContent = on ? 'Cliquer pour finir son service' : 'Cliquer pour prendre son service';
    $('dutyWarn').classList.toggle('hidden', on || !DUTY_PAGES.includes(S.page));
    updateCooldown();   // grise les annonces si hors service
    checkBill();        // grise l'envoi de facture
    renderMission();    // grise le lancement de mission
}
let dutyBusy = false;
async function toggleDuty(state) {
    if (dutyBusy) return;
    dutyBusy = true;
    $('dutyBtn').disabled = true;
    const r = await post('farm_duty', { state: state ?? !onDuty() });
    dutyBusy = false;
    $('dutyBtn').disabled = false;
    if (r && S.data) {
        S.data.duty = !!r.duty;
        if (S.data.mission && typeof r.mission === 'boolean') S.data.mission.started = r.mission;
        renderDuty();
    }
}
$('dutyBtn').addEventListener('click', () => toggleDuty());
$('dutyWarnBtn').addEventListener('click', () => toggleDuty(true));

/* ---------- Fenêtre ---------- */
function openModal(o) {
    S.modal = o;
    $('mTitle').textContent = o.title || '';
    $('mDesc').textContent = o.desc || '';
    $('modal').classList.remove('hidden');
}
function closeModal() { S.modal = null; $('modal').classList.add('hidden'); }
$('mCancel').addEventListener('click', closeModal);
$('mOk').addEventListener('click', () => { const o = S.modal; closeModal(); if (o && o.onOk) o.onOk(); });

/* ---------- Ouverture / fermeture ---------- */
function open(d) {
    S.data = d || {};
    S.target = null;
    S.nearby = [];
    S.ptFilter = 'all';
    document.querySelectorAll('#ptFilter button').forEach((b) => b.classList.toggle('active', b.dataset.f === 'all'));

    const label = S.data.label || 'Société';
    $('hdJob').textContent = label;
    $('hdGrade').textContent = S.data.grade || '—';
    $('homeJob').textContent = label;
    $('billSociety').textContent = label;
    // Aperçu des annonces : même logo que la notif dNotif du métier
    const logoUrl = S.data.logo ? `nui://dNotif/WebApp/wNotif/dist/${encodeURIComponent(S.data.logo)}` : null;
    const logo = $('prevLogo');
    logo.onerror = () => { logo.onerror = null; logo.src = '../bank/img/logo.png'; };
    logo.src = logoUrl || '../bank/img/logo.png';
    // Logo du métier à côté du badge en haut (caché s'il est introuvable)
    const hd = $('hdLogo');
    hd.classList.toggle('hidden', !logoUrl);
    hd.onerror = () => hd.classList.add('hidden');
    if (logoUrl) hd.src = logoUrl;
    $('billAmount').value = S.data.billAmount || '';
    $('billLabel').value = 'Service';

    S.society = null;
    S.chartOffset = 0;
    $('navSociety').classList.toggle('hidden', !S.data.showBalance);
    $('navStaff').classList.toggle('hidden', !S.data.showEmployees);
    $('homeBalanceLine').classList.toggle('hidden', !S.data.showBalance);
    $('homeBalance').textContent = '…';
    if (S.data.showBalance) loadSociety();

    renderPoints();
    renderAnnounces();
    renderMission();
    startCooldown(S.data.cooldown || 0, S.data.cooldownTotal);
    renderDuty();
    closeModal();
    goto('home');
    $('farm').classList.remove('hidden');
}
function hide() {
    if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
    typing = false;
    $('farm').classList.add('hidden');
    closeModal();
    clearInterval(S.nearTimer);
    hovered = null;
}
function closeUI() { hide(); post('farm_close'); }

/* ---------- Événements ---------- */
document.addEventListener('click', (e) => {
    const el = (sel) => e.target.closest(sel);
    let b;
    if ((b = el('#sideList button'))) return goto(b.dataset.page);
    if ((b = el('[data-goto]'))) return goto(b.dataset.goto);
    if ((b = el('[data-close]'))) return closeUI();
    if ((b = el('[data-gps]'))) return post('farm_gps', { index: Number(b.dataset.gps) });
    if ((b = el('[data-announce]'))) return b.disabled ? null : announce(b.dataset.announce);
    if ((b = el('#stPeriod button'))) {
        S.staffPeriod = b.dataset.p;
        document.querySelectorAll('#stPeriod button').forEach((x) => x.classList.toggle('active', x === b));
        return loadStaff();
    }
    if ((b = el('#ptFilter button'))) {
        S.ptFilter = b.dataset.f;
        document.querySelectorAll('#ptFilter button').forEach((x) => x.classList.toggle('active', x === b));
        return renderPoints();
    }
    if ((b = el('[data-player]'))) {
        const id = Number(b.dataset.player);
        S.target = S.nearby.find((p) => p.id === id) || null;
        hovered = null;
        setHover(S.target ? S.target.id : null);
        return renderNearby();
    }
});
document.addEventListener('mouseover', (e) => {
    const p = e.target.closest('[data-player]');
    if (p) return setHover(Number(p.dataset.player));
    const a = e.target.closest('[data-preview]');
    if (a) preview(a.dataset.preview);
});
$('nearList').addEventListener('mouseleave', () => setHover(null));
$('nearRefresh').addEventListener('click', refreshNearby);
$('billAmount').addEventListener('input', checkBill);
$('billLabel').addEventListener('input', checkBill);
$('billSend').addEventListener('click', sendBill);
$('msToggle').addEventListener('click', toggleMission);

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        if (S.modal) return closeModal();
        if (!$('farm').classList.contains('hidden')) closeUI();
        return;
    }
    if (e.key === 'Enter' && S.modal) $('mOk').click();
});

/* ---------- Messages Lua ---------- */
window.addEventListener('message', (event) => {
    const d = event.data || {};
    if (d.action === 'farmOpen') open(d.data);
    else if (d.action === 'farmClose') hide();
    else if (d.action === 'farmMission' && S.data && S.data.mission) { S.data.mission.started = !!d.started; renderMission(); }
    else if (d.action === 'farmDuty' && S.data) {
        S.data.duty = !!d.duty;
        if (S.data.mission && typeof d.mission === 'boolean') S.data.mission.started = d.mission;
        renderDuty();
    }
});

/* ---------- Déplacement libre pendant que le menu est ouvert ----------
   Le joueur peut marcher menu ouvert ; pendant qu'il écrit dans un champ
   (montant, motif...), le clavier est rendu au menu pour ne pas le faire bouger. */
let typing = false;
function setTyping(state) {
    if (typing === state) return;
    typing = state;
    post('farm_typing', { state });
}
document.addEventListener('focusin', (e) => { if (e.target.matches('input, textarea')) setTyping(true); });
document.addEventListener('focusout', (e) => { if (e.target.matches('input, textarea')) setTyping(false); });
