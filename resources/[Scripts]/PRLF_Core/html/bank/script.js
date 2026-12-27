// =====================================================================
//  Banque Parislife — module « bank » du PRLF_Core (design de la banque de la base)
//  Tourne dans un cadre (iframe) de l'interface du PRLF_Core.
// =====================================================================
function resourceName() {
    if (typeof GetParentResourceName === 'function') return GetParentResourceName();
    try { return window.parent.GetParentResourceName(); } catch (e) { return 'PRLF_Core'; }
}
const RES = resourceName();
const $ = (id) => document.getElementById(id);
const PIN_MAX = 6;
const TX_PER_PAGE = 9;

const S = {
    locales: null,
    loginLimit: 3,
    allowOther: false,
    info: {},
    tx: [],
    bills: [],
    page: 'home',
    chartOffset: 0,
    txPage: 0,
    txFilter: 'all',
    atm: null,
    atmChoice: null,
    create: null,
    pin: null,      // { title, min, onDone, onCancel }
    pinValue: '',
    pinLocked: false,
    modal: null,
};

/* ---------- Outils ---------- */
function post(name, body = {}) {
    return fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(body),
    }).catch(() => {});
}
const notify = (message, type = 'error') => post('bank_notify', { message, type });
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const num = (v) => { const n = Number(v); return Number.isFinite(n) ? n : 0; };
const euro = (v) => (v === '-' || v === undefined || v === null) ? '—' : `${Math.round(num(v)).toLocaleString('fr-FR')} €`;
const cleanAmount = (v) => { const n = Math.floor(Number(String(v).replace(/\s|€/g, '').replace(',', '.'))); return Number.isFinite(n) && n > 0 ? n : 0; };
const isOwner = () => S.info.AccountOwner !== false;

function show(id) {
    $('prompt').classList.add('hidden');
    ['create', 'atm', 'pin', 'bank'].forEach((s) => $(s).classList.toggle('hidden', s !== id));
}
function hideAll() {
    ['create', 'atm', 'pin', 'bank'].forEach((s) => $(s).classList.add('hidden'));
    closeModal();
}
function closeUI() {
    hideAll();
    S.pin = null;
    post('bank_close');
}

const ICONS = {
    in: '<svg viewBox="0 0 24 24"><path d="M12 19V5M6 13l6 6 6-6"/></svg>',
    out: '<svg viewBox="0 0 24 24"><path d="M12 5v14M6 11l6-6 6 6"/></svg>',
    transfer: '<svg viewBox="0 0 24 24"><path d="M4 8h13l-3-3M20 16H7l3 3"/></svg>',
    bill: '<svg viewBox="0 0 24 24"><path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6"/></svg>',
    bell: '<svg viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0112 0v5l2 2H4z"/><path d="M10 20a2 2 0 004 0"/></svg>',
    user: '<svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4"/><path d="M4 21c1-4.5 4.5-6.5 8-6.5s7 2 8 6.5"/></svg>',
};
const TX_LABELS = {
    deposit: 'Dépôt', withdraw: 'Retrait', 'transfer-given': 'Virement envoyé', 'transfer-income': 'Virement reçu',
    salary: 'Salaire', market: 'Achat', sidehustle: 'Revenu secondaire', otherexpenses: 'Facture',
};

function parseDate(d) {
    const m = /^(\d{1,2})[./-](\d{1,2})[./-](\d{4})/.exec(String(d || ''));
    if (!m) return null;
    return new Date(Number(m[3]), Number(m[2]) - 1, Number(m[1]));
}
const sameDay = (a, b) => a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();

/* =====================================================================
   Ouverture de compte
   ===================================================================== */
const CONTRACT_FALLBACK = [
    ['Services', "La Banque Parislife fournit la gestion de compte, les virements, les distributeurs automatiques et les services financiers convenus avec le Client."],
    ['Responsabilités du client', "Fournir des informations exactes, utiliser les services légalement et signaler toute transaction non autorisée."],
    ['Sécurité', "Le Client protège son code PIN. La Banque n'est pas responsable des pertes résultant d'une négligence du Client."],
];

function contractHtml() {
    const a = S.locales && S.locales.bankAgreement;
    if (!a) return CONTRACT_FALLBACK.map(([h, t]) => `<h4>${esc(h)}</h4><p>${esc(t)}</p>`).join('');
    const parts = [];
    if (a.services) parts.push(`<h4>${esc(a.header || 'Contrat bancaire')}</h4><p>${esc(a.services)}</p>`);
    if (a.customer) parts.push(`<h4>${esc(a.customer.header)}</h4><p>${esc([a.customer.provide, a.customer.usage, a.customer.notify].filter(Boolean).join(' '))}</p>`);
    ['account', 'banking', 'functions', 'security'].forEach((k) => {
        if (a[k]) parts.push(`<h4>${esc(a[k].header)}</h4><p>${esc(a[k].description)}</p>`);
    });
    return parts.join('');
}

function openCreate(data) {
    S.create = data || {};
    $('cFirst').textContent = S.create.Firstname || '—';
    $('cLast').textContent = S.create.Lastname || '—';
    $('cContract').innerHTML = contractHtml();
    $('cContract').scrollTop = 0;
    $('cAgree').checked = false;
    $('cNext').disabled = true;
    show('create');
}
$('cAgree').addEventListener('change', () => { $('cNext').disabled = !$('cAgree').checked; });
$('cNext').addEventListener('click', () => {
    askNewPin('Choisissez votre code PIN (6 chiffres)', (pin) => {
        post('bank_register', Number(pin));
        hideAll();
    }, () => show('create'));
});

/* =====================================================================
   Clavier PIN
   ===================================================================== */
function openPin(opts) {
    S.pin = opts;
    S.pinValue = '';
    S.pinLocked = false;
    $('pinTitle').textContent = opts.title;
    renderPin();
    show('pin');
}
function renderPin() {
    $('pinDots').innerHTML = Array.from({ length: PIN_MAX }, (_, i) => `<span class="${i < S.pinValue.length ? 'on' : ''}"></span>`).join('');
}
function pinError() {
    S.pinValue = '';
    S.pinLocked = false;
    renderPin();
    const d = $('pinDots');
    d.classList.remove('shake');
    void d.offsetWidth;
    d.classList.add('shake');
}
function pinKey(k) {
    if (!S.pin || S.pinLocked) return;
    if (k === 'back') S.pinValue = S.pinValue.slice(0, -1);
    else if (k === 'ok') {
        if (S.pinValue.length < (S.pin.min || PIN_MAX)) return pinError();
        const value = S.pinValue;
        if (S.pin.lock) S.pinLocked = true;
        S.pin.onDone(value);
        return;
    } else if (/^\d$/.test(k) && S.pinValue.length < PIN_MAX) S.pinValue += k;
    renderPin();
}
function pinCancel() {
    const p = S.pin;
    S.pin = null;
    if (p && p.onCancel) p.onCancel(); else closeUI();
}
$('pinGrid').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) pinKey(b.dataset.k); });
$('pinCancel').addEventListener('click', pinCancel);

// Nouveau code : saisie + confirmation
function askNewPin(title, onDone, onCancel) {
    openPin({
        title,
        min: PIN_MAX,
        onCancel,
        onDone: (first) => {
            openPin({
                title: 'Confirmez votre code PIN',
                min: PIN_MAX,
                onCancel,
                onDone: (second) => {
                    if (second !== first) {
                        notify('Les deux codes PIN ne correspondent pas.');
                        return askNewPin(title, onDone, onCancel);
                    }
                    S.pin = null;
                    onDone(second);
                },
            });
        },
    });
}

/* =====================================================================
   Distributeur
   ===================================================================== */
function openAtm(data) {
    S.atm = data || {};
    S.atmChoice = null;
    const items = [];
    if (S.atm.AccountExist) items.push({ v: 'own', label: `Compte courant - IBAN ${S.atm.iban}` });
    if (S.allowOther) items.push({ v: 'other', label: 'Autre compte (IBAN + code PIN)' });
    if (!items.length) return;
    $('atmItems').innerHTML = items.map((i) => `<div data-v="${i.v}">${esc(i.label)}</div>`).join('');
    $('atmSelected').textContent = 'Aucun';
    $('atmSelect').classList.remove('open');
    $('atmIbanBox').classList.add('hidden');
    $('atmIban').value = '';
    show('atm');
}
$('atmSelect').querySelector('.select-head').addEventListener('click', () => $('atmSelect').classList.toggle('open'));
$('atmItems').addEventListener('click', (e) => {
    const it = e.target.closest('[data-v]');
    if (!it) return;
    $('atmSelect').classList.remove('open');
    $('atmSelected').textContent = it.textContent;
    S.atmChoice = it.dataset.v;
    if (S.atmChoice === 'own') {
        $('atmIbanBox').classList.add('hidden');
        openPin({
            title: 'Entrez le code PIN du compte',
            min: 1,
            lock: true,
            onCancel: () => openAtm(S.atm),
            onDone: (pin) => post('bank_atm_login', { password: Number(pin) }),
        });
    } else {
        $('atmIbanBox').classList.remove('hidden');
        setTimeout(() => $('atmIban').focus(), 30);
    }
});
function atmOther() {
    if (!S.allowOther) return;
    const iban = $('atmIban').value.replace(/\D/g, '');
    if (!iban) return notify('Veuillez entrer un IBAN.');
    openPin({
        title: `Code PIN du compte ${iban}`,
        min: 1,
        lock: true,
        onCancel: () => openAtm(S.atm),
        onDone: (pin) => post('bank_atm_other', { iban, password: Number(pin) }),
    });
}
$('atmIbanOk').addEventListener('click', atmOther);
$('atmIban').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.stopPropagation(); atmOther(); } });

/* =====================================================================
   Banque
   ===================================================================== */
const PAGE_TITLES = { home: 'Accueil', tx: 'Transactions', bills: 'Factures', req: 'Demandes', notif: 'Notifications', options: 'Options' };

function openBank(d) {
    S.info = d.PlayerInformation || {};
    S.tx = Array.isArray(d.Transactions) ? d.Transactions : [];
    S.bills = Array.isArray(d.Invoices) ? d.Invoices : [];
    S.chartOffset = 0;
    S.txPage = 0;
    S.txFilter = 'all';
    $('txSearch').value = '';
    document.querySelectorAll('#txFilter button').forEach((b) => b.classList.toggle('active', b.dataset.f === 'all'));
    S.pin = null;
    setPage('home');
    renderAll();
    show('bank');
}

function setPage(p) {
    if (!isOwner() && !['home', 'tx'].includes(p)) p = 'home';
    S.page = p;
    document.querySelectorAll('#sideList button').forEach((b) => b.classList.toggle('active', b.dataset.page === p));
    document.querySelectorAll('.page').forEach((el) => el.classList.toggle('hidden', el.id !== `page-${p}`));
    $('pageTitle').textContent = PAGE_TITLES[p] || '';
    $('hackWarn').dataset.page = p;
    updateWarn();
    if (p === 'tx') renderTx();
}

function renderAll() {
    const i = S.info;
    const owner = isOwner();
    const name = `${i.Firstname || ''} ${i.Lastname || ''}`.trim() || '—';

    document.querySelectorAll('[data-owner]').forEach((el) => el.classList.toggle('hidden', !owner));
    $('roNote').classList.toggle('hidden', owner);

    const badge = $('accBadge');
    badge.classList.toggle('ext', !owner);
    if (owner) {
        $('accLine1').textContent = `Compte n°${i.IBAN ?? '—'}`;
        $('accLine2').textContent = 'Compte courant';
    } else {
        $('accLine1').textContent = `Compte de ${name}`;
        $('accLine2').textContent = 'Accès externe';
    }

    updateWarn();

    $('balance').textContent = euro(i.Balance);
    $('cash').textContent = euro(i.Cash);
    $('ibanInfo').textContent = i.IBAN ?? '—';
    $('cardIban').textContent = i.IBAN ?? '—';
    $('cardName').textContent = name;
    const y = (new Date().getFullYear() + 4) % 100;
    $('cardExp').textContent = `01/${String(y).padStart(2, '0')}`;

    $('optName').textContent = name;
    $('optId').textContent = i.ID ?? '—';
    $('optIban').textContent = i.IBAN ?? '—';
    $('optLogins').textContent = `${num((i.AccountUsed || {}).loginlimit ?? S.loginLimit)} / ${S.loginLimit}`;

    setBadge('bBills', S.bills.length);
    setBadge('bReq', (i.Requests || []).length);
    setBadge('bNotif', (i.Notification || []).length);

    renderChart();
    renderRecent();
    renderTx();
    renderBills();
    renderRequests();
    renderNotifs();
}
// Alerte de piratage (accueil et options uniquement)
function updateWarn() {
    const i = S.info;
    const owner = isOwner();
    const used = i.AccountUsed || {};
    const left = num(used.loginlimit ?? S.loginLimit);
    const warn = $('hackWarn');
    const onPage = ['home', 'options'].includes(S.page);
    if (onPage && owner && S.allowOther && left < S.loginLimit) {
        const n = S.loginLimit - left;
        warn.textContent = `Votre compte a été consulté ${n} fois depuis un autre accès. Changez votre code PIN dans Options.`;
        warn.classList.remove('hidden');
    } else if (!owner) {
        warn.textContent = `Accès externe au compte IBAN ${i.IBAN}. Connexions restantes sur ce compte : ${left}.`;
        warn.classList.remove('hidden');
    } else warn.classList.add('hidden');
}

function setBadge(id, n) {
    $(id).textContent = n > 99 ? '99+' : n;
    $(id).classList.toggle('hidden', !n);
}

/* ---------- Graphique ---------- */
const DAYS = ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'];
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
function renderChart() {
    const end = new Date();
    end.setHours(0, 0, 0, 0);
    end.setDate(end.getDate() - S.chartOffset * 7);
    const days = [];
    for (let k = 6; k >= 0; k--) {
        const d = new Date(end);
        d.setDate(end.getDate() - k);
        days.push({ d, in: 0, out: 0 });
    }
    S.tx.forEach((t) => {
        const td = parseDate(t.date);
        if (!td) return;
        const slot = days.find((x) => sameDay(x.d, td));
        if (!slot) return;
        if (t.type === 'add') slot.in += num(t.amount); else slot.out += num(t.amount);
    });
    const max = niceMax(Math.max(0, ...days.map((x) => Math.max(x.in, x.out))));
    const steps = [1, 0.8, 0.6, 0.4, 0.2, 0];

    $('chart').innerHTML = `
        <div class="ch-axis">${steps.map((s) => `<span>${shortNum(max * s)}</span>`).join('')}</div>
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
}
$('chPrev').addEventListener('click', () => { S.chartOffset++; renderChart(); });
$('chNext').addEventListener('click', () => { if (S.chartOffset > 0) { S.chartOffset--; renderChart(); } });

/* ---------- Transactions ---------- */
function txRow(t) {
    const add = t.type === 'add';
    const transfer = String(t.source || '').startsWith('transfer');
    const label = TX_LABELS[t.source] || t.label || (add ? 'Crédit' : 'Débit');
    const sub = t.transferDescription || t.description || '';
    return `
        <div class="row">
            <div class="ico ${add ? 'in' : 'out'}">${transfer ? ICONS.transfer : (t.source === 'otherexpenses' ? ICONS.bill : (add ? ICONS.in : ICONS.out))}</div>
            <div class="main-txt"><b>${esc(label)}</b><small title="${esc(t.description || '')}">${esc(sub)}</small></div>
            <div class="date">${esc(t.date || '')}</div>
            <div class="amount ${add ? '' : 'neg'}">${add ? '+' : '-'} ${euro(t.amount)}</div>
        </div>`;
}
const newestFirst = () => S.tx.slice().reverse();

function renderRecent() {
    const list = newestFirst().slice(0, 6);
    $('recentList').innerHTML = list.length ? list.map(txRow).join('') : '<div class="empty">Vous n\'avez aucune transaction</div>';
}

function renderTx() {
    const q = $('txSearch').value.trim().toLowerCase();
    let list = newestFirst();
    if (S.txFilter !== 'all') list = list.filter((t) => t.type === S.txFilter);
    if (q) list = list.filter((t) => [t.label, t.description, t.transferDescription, t.date, TX_LABELS[t.source], t.amount].join(' ').toLowerCase().includes(q));

    const pages = Math.max(1, Math.ceil(list.length / TX_PER_PAGE));
    if (S.txPage >= pages) S.txPage = pages - 1;
    const slice = list.slice(S.txPage * TX_PER_PAGE, (S.txPage + 1) * TX_PER_PAGE);
    $('txList').innerHTML = slice.length ? slice.map(txRow).join('') : '<div class="empty">Aucune transaction</div>';

    let html = '';
    if (pages > 1) {
        html += `<button data-p="${Math.max(0, S.txPage - 1)}">&lsaquo;</button>`;
        for (let p = 0; p < pages; p++) {
            if (pages > 7 && Math.abs(p - S.txPage) > 2 && p !== 0 && p !== pages - 1) {
                if (!html.endsWith('…</button>')) html += '<button disabled>…</button>';
                continue;
            }
            html += `<button data-p="${p}" class="${p === S.txPage ? 'active' : ''}">${p + 1}</button>`;
        }
        html += `<button data-p="${Math.min(pages - 1, S.txPage + 1)}">&rsaquo;</button>`;
    }
    $('txPaging').innerHTML = html;
}
$('txSearch').addEventListener('input', () => { S.txPage = 0; renderTx(); });
$('txFilter').addEventListener('click', (e) => {
    const b = e.target.closest('button');
    if (!b) return;
    S.txFilter = b.dataset.f;
    S.txPage = 0;
    document.querySelectorAll('#txFilter button').forEach((x) => x.classList.toggle('active', x === b));
    renderTx();
});
$('txPaging').addEventListener('click', (e) => {
    const b = e.target.closest('[data-p]');
    if (!b) return;
    S.txPage = Number(b.dataset.p);
    renderTx();
});

/* ---------- Factures ---------- */
function renderBills() {
    $('billList').innerHTML = S.bills.length ? S.bills.map((b, i) => `
        <div class="row">
            <div class="ico">${ICONS.bill}</div>
            <div class="main-txt"><b>${esc(b.label || 'Facture')}</b><small>${esc(b.description || '')}</small></div>
            <div class="date">${esc(b.date || '')}</div>
            <div class="amount neg">${euro(b.amount)}</div>
            <div class="row-btns"><button class="btn blue" data-bill="${i}">Payer</button></div>
        </div>`).join('') : '<div class="empty">Vous n\'avez aucune facture</div>';
}
$('billList').addEventListener('click', (e) => {
    const b = e.target.closest('[data-bill]');
    if (!b) return;
    const bill = S.bills[Number(b.dataset.bill)];
    if (!bill) return;
    if (num(S.info.Balance) < num(bill.amount)) return notify('Solde insuffisant pour payer cette facture.');
    openModal({
        title: 'Payer la facture',
        desc: `${bill.label || 'Facture'} — ${euro(bill.amount)} seront débités de votre compte.`,
        ok: 'Payer',
        onOk: () => { post('bank_pay_invoice', bill); return true; },
    });
});

/* ---------- Demandes ---------- */
function renderRequests() {
    const reqs = S.info.Requests || [];
    $('reqList').innerHTML = reqs.length ? reqs.map((r, i) => `
        <div class="row">
            <div class="ico">${ICONS.user}</div>
            <div class="main-txt"><b>${esc(r.name || 'Inconnu')}</b><small>IBAN ${esc(r.sender)} vous demande ${euro(r.amount)}</small></div>
            <div class="row-btns">
                <button class="btn green" data-acc="${i}">Accepter</button>
                <button class="btn red" data-rej="${i}">Refuser</button>
            </div>
        </div>`).join('') : '<div class="empty">Il n\'y a pas encore de demandes.</div>';
}
$('reqList').addEventListener('click', (e) => {
    const reqs = S.info.Requests || [];
    const a = e.target.closest('[data-acc]');
    const r = e.target.closest('[data-rej]');
    if (a) {
        const i = Number(a.dataset.acc);
        const q = reqs[i];
        if (!q) return;
        if (num(S.info.Balance) < num(q.amount)) return notify("Vous n'avez pas assez d'argent.");
        openModal({
            title: 'Accepter la demande',
            desc: `Envoyer ${euro(q.amount)} à ${q.name || 'IBAN ' + q.sender} ?`,
            ok: 'Envoyer',
            onOk: () => { post('bank_accept', { id: i, sender: q.sender, amount: q.amount }); return true; },
        });
    } else if (r) {
        const i = Number(r.dataset.rej);
        const q = reqs[i];
        if (q) post('bank_reject', { id: i, iban: q.sender });
    }
});

let reqMode = 'iban';
$('reqMode').addEventListener('click', (e) => {
    const b = e.target.closest('button');
    if (!b) return;
    reqMode = b.dataset.m;
    document.querySelectorAll('#reqMode button').forEach((x) => x.classList.toggle('active', x === b));
    $('reqTargetLabel').textContent = reqMode === 'iban' ? 'IBAN destinataire' : 'ID du joueur';
});
$('reqSend').addEventListener('click', () => {
    const target = $('reqTarget').value.replace(/\D/g, '');
    const amount = cleanAmount($('reqAmount').value);
    if (!target) return notify('Veuillez entrer un IBAN ou un ID.');
    if (!amount) return notify('Veuillez entrer un montant valide.');
    if (reqMode === 'iban') post('bank_request_iban', { amount, iban: target, playerIBAN: S.info.IBAN });
    else post('bank_request_id', { amount, id: Number(target) });
    $('reqTarget').value = '';
    $('reqAmount').value = '';
});

/* ---------- Notifications ---------- */
function renderNotifs() {
    const list = (S.info.Notification || []).slice().reverse();
    $('notifList').innerHTML = list.length ? list.map((n) => `
        <div class="row">
            <div class="ico">${ICONS.bell}</div>
            <div class="main-txt"><b>${esc(n.label)}</b><small>${esc(n.description)}</small></div>
        </div>`).join('') : '<div class="empty">Aucune notification</div>';
}
$('notifClear').addEventListener('click', () => post('bank_clear_notifications'));

/* ---------- Options ---------- */
$('optPin').addEventListener('click', () => {
    askNewPin('Nouveau code PIN (6 chiffres)', (pin) => {
        post('bank_change_password', Number(pin));
        show('bank');
    }, () => show('bank'));
});
$('optClearTx').addEventListener('click', () => openModal({
    title: "Effacer l'historique",
    desc: 'Toutes vos transactions seront supprimées. Cette action est définitive.',
    ok: 'Effacer',
    onOk: () => { post('bank_clear_transactions'); return true; },
}));
$('optClearNotif').addEventListener('click', () => post('bank_clear_notifications'));

/* =====================================================================
   Fenêtres : transférer / déposer / retirer
   ===================================================================== */
function openModal(m) {
    S.modal = m;
    $('mTitle').textContent = m.title;
    $('mDesc').textContent = m.desc || '';
    $('mBody').innerHTML = m.body || '';
    $('mBody').classList.toggle('hidden', !m.body);
    $('mOk').textContent = m.ok || 'Confirmer';
    $('modal').classList.remove('hidden');
    if (m.mount) m.mount();
    const first = $('mBody').querySelector('input');
    if (first) setTimeout(() => first.focus(), 30);
}
function closeModal() {
    S.modal = null;
    $('modal').classList.add('hidden');
}
$('mCancel').addEventListener('click', closeModal);
$('mOk').addEventListener('click', () => { if (S.modal && S.modal.onOk() !== false) closeModal(); });
$('modal').addEventListener('mousedown', (e) => { if (e.target === $('modal')) closeModal(); });

function moneyModal(kind) {
    const dep = kind === 'deposit';
    const avail = dep ? num(S.info.Cash) : num(S.info.Balance);
    openModal({
        title: dep ? "Déposer de l'argent" : "Retirer de l'argent",
        desc: dep ? 'Les espèces que vous avez sur vous sont versées sur votre compte.' : 'Le montant est retiré de votre compte et donné en espèces.',
        ok: dep ? 'Déposer' : 'Retirer',
        body: `
            <div class="field"><label>Montant</label><input class="input" id="mAmount" inputmode="numeric" placeholder="0 €"></div>
            <div class="chips"><button data-v="100">100 €</button><button data-v="500">500 €</button><button data-v="1000">1 000 €</button><button data-v="all">Tout</button></div>
            <div class="avail">${dep ? 'Espèces disponibles' : 'Solde disponible'} : ${euro(avail)}</div>`,
        mount: () => {
            $('mBody').querySelector('.chips').addEventListener('click', (e) => {
                const b = e.target.closest('button');
                if (b) $('mAmount').value = b.dataset.v === 'all' ? Math.floor(avail) : b.dataset.v;
            });
        },
        onOk: () => moneyAction(kind, $('mAmount').value),
    });
}
function moneyAction(kind, raw) {
    const amount = cleanAmount(raw);
    if (!amount) { notify('Veuillez entrer un montant valide.'); return false; }
    if (kind === 'deposit') {
        if (amount > num(S.info.Cash)) { notify("Vous n'avez pas assez d'argent sur vous."); return false; }
        post('bank_deposit', amount);
    } else {
        if (amount > num(S.info.Balance)) { notify("Vous n'avez pas assez d'argent sur votre compte bancaire."); return false; }
        post('bank_withdraw', amount);
    }
    return true;
}

function transferModal() {
    let mode = 'iban';
    openModal({
        title: 'Transférer',
        desc: "Envoyez de l'argent à un joueur par son IBAN ou son ID.",
        ok: 'Confirmer',
        body: `
            <div class="seg" id="mMode"><button data-m="iban" class="active">Par IBAN</button><button data-m="id">Par ID</button></div>
            <div class="field"><label id="mTargetLabel">IBAN destinataire</label><input class="input" id="mTarget" inputmode="numeric"></div>
            <div class="field"><label>Montant</label><input class="input" id="mAmount" inputmode="numeric" placeholder="0 €"></div>
            <div class="field"><label>Description</label><input class="input" id="mDescIn" maxlength="80" placeholder="Joyeux anniversaire..."></div>
            <div class="avail">Solde disponible : ${euro(S.info.Balance)}</div>`,
        mount: () => {
            $('mMode').addEventListener('click', (e) => {
                const b = e.target.closest('button');
                if (!b) return;
                mode = b.dataset.m;
                $('mMode').querySelectorAll('button').forEach((x) => x.classList.toggle('active', x === b));
                $('mTargetLabel').textContent = mode === 'iban' ? 'IBAN destinataire' : 'ID du joueur';
            });
        },
        onOk: () => {
            const target = $('mTarget').value.replace(/\D/g, '');
            const amount = cleanAmount($('mAmount').value);
            const description = $('mDescIn').value.trim();
            if (!target) { notify('Veuillez entrer un IBAN ou un ID.'); return false; }
            if (!amount) { notify('Veuillez entrer un montant valide.'); return false; }
            if (amount > num(S.info.Balance)) { notify("Vous n'avez pas assez d'argent sur votre compte bancaire."); return false; }
            if (mode === 'iban') {
                if (String(target) === String(S.info.IBAN)) { notify("Vous ne pouvez pas envoyer de l'argent à vous-même."); return false; }
                post('bank_transfer_iban', { amount, description, iban: target, playerIBAN: S.info.IBAN });
            } else {
                post('bank_transfer_id', { amount, description, id: Number(target) });
            }
            return true;
        },
    });
}

/* ---------- Liaisons ---------- */
$('sideList').addEventListener('click', (e) => { const b = e.target.closest('[data-page]'); if (b) setPage(b.dataset.page); });
document.addEventListener('click', (e) => {
    const go = e.target.closest('[data-goto]');
    if (go) return setPage(go.dataset.goto);
    const m = e.target.closest('[data-modal]');
    if (m && isOwner()) {
        if (m.dataset.modal === 'transfer') transferModal();
        else moneyModal(m.dataset.modal);
        return;
    }
    const q = e.target.closest('[data-quick]');
    if (q && isOwner()) {
        const v = Number(q.dataset.quick);
        moneyAction(v > 0 ? 'deposit' : 'withdraw', Math.abs(v));
        return;
    }
    if (e.target.closest('[data-close]')) closeUI();
    if (!e.target.closest('#atmSelect')) $('atmSelect').classList.remove('open');
});

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        if (S.modal) return closeModal();
        if (!$('pin').classList.contains('hidden')) return pinCancel();
        if ($('create').classList.contains('hidden') && $('atm').classList.contains('hidden') && $('bank').classList.contains('hidden')) return;
        return closeUI();
    }
    if (!$('pin').classList.contains('hidden')) {
        if (/^\d$/.test(e.key)) pinKey(e.key);
        else if (e.key === 'Backspace') pinKey('back');
        else if (e.key === 'Enter') pinKey('ok');
        return;
    }
    if (e.key === 'Enter' && S.modal && e.target.tagName === 'INPUT') $('mOk').click();
});

/* =====================================================================
   Messages Lua
   ===================================================================== */
window.addEventListener('message', (event) => {
    const d = event.data || {};
    switch (d.action) {
        case 'bankShowPrompt':
            $('promptKey').textContent = d.key || 'E';
            $('promptLabel').textContent = d.label || 'Banque';
            $('prompt').style.left = `${d.x * 100}%`;
            $('prompt').style.top = `${d.y * 100}%`;
            $('prompt').classList.remove('hidden');
            break;
        case 'bankHidePrompt':
            $('prompt').classList.add('hidden');
            break;
        case 'bankSetup':
            if (d.loginLimit) S.loginLimit = num(d.loginLimit);
            S.allowOther = d.allowOtherAccounts === true;
            document.querySelectorAll('[data-ext]').forEach((el) => el.classList.toggle('hidden', !S.allowOther));
            break;
        case 'bankCreate':
            openCreate(d.data);
            break;
        case 'bankOpen':
            openBank(d);
            break;
        case 'bankUpdate':
            if (d.PlayerInformation) S.info = d.PlayerInformation;
            if (Array.isArray(d.Transactions)) S.tx = d.Transactions;
            if (Array.isArray(d.Invoices)) S.bills = d.Invoices;
            renderAll();
            break;
        case 'bankTransactions':
            if (Array.isArray(d.data)) { S.tx = d.data; renderChart(); renderRecent(); renderTx(); }
            break;
        case 'bankNotifications':
            if (Array.isArray(d.data)) { S.info.Notification = d.data; setBadge('bNotif', d.data.length); renderNotifs(); }
            break;
        case 'bankAccountUsed':
            if (d.data) { S.info.AccountUsed = d.data; renderAll(); }
            break;
        case 'bankAtm':
            openAtm(d.data);
            break;
        case 'bankLoginFailed':
            if (S.pin) { show('pin'); pinError(); }
            break;
        case 'bankClose':
            hideAll();
            S.pin = null;
            break;
    }
});
