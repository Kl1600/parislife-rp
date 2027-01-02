const app = document.getElementById('app');
const modalRoot = document.getElementById('modal');
const RES = window.GetParentResourceName ? GetParentResourceName() : 'shado_tablette';
const S = { me: null, open: false, view: 'home', token: 0, debtors: true, q: '', person: null, control: null };

const ICONS = {
    users: 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21a7 7 0 0 1 14 0M17 11a3.5 3.5 0 0 0 0-7M22 20a6 6 0 0 0-4-5.6',
    file: 'M14 3H6v18h12V7zM14 3v4h4M9 12h6M9 16h6',
    calendar: 'M4 6h16v15H4zM4 10h16M8 3v5M16 3v5',
    building: 'M4 21V4h10v17M14 9h6v12M2 21h20M8 8h2M8 12h2M8 16h2M17 13h0M17 17h0',
    search: 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4',
    clock: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2',
    bell: 'M6 16v-5a6 6 0 0 1 12 0v5l2 2H4zM10 21h4',
    badge: 'M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6zM9 12l2 2 4-4',
    chart: 'M4 20V4M4 20h16M8 16v-5M12 16V8M16 16v-8',
    list: 'M8 6h12M8 12h12M8 18h12M4 6h0M4 12h0M4 18h0',
    gear: 'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM12 2v3M12 19v3M4.2 4.2l2.1 2.1M17.7 17.7l2.1 2.1M2 12h3M19 12h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1',
    lock: 'M6 11h12v10H6zM8 11V7a4 4 0 0 1 8 0v4',
    x: 'M6 6l12 12M18 6L6 18',
    back: 'M15 5l-7 7 7 7',
    user: 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0',
    alert: 'M12 3l10 18H2zM12 10v4M12 17h0',
    check: 'M5 12l5 5 9-10',
};

const icon = (n) => {
    const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('class', 'u-ic');
    const p = document.createElementNS('http://www.w3.org/2000/svg', 'path');
    p.setAttribute('d', ICONS[n] || ICONS.file);
    svg.appendChild(p);
    return svg;
};

function h(tag, attrs, ...kids) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
        if (v === null || v === undefined || v === false) continue;
        if (v === false || v === null || v === undefined) continue;
        if (k.startsWith('on')) el[k] = v;
        else if (k === 'class') el.className = v;
        else if (k === 'value') el.value = v;
        else el.setAttribute(k, v === true ? '' : v);
    }
    el.append(...kids.flat(3).filter((k) => k !== null && k !== undefined && k !== false));
    return el;
}

const A = (v) => (Array.isArray(v) ? v : []);
const eurFmt = new Intl.NumberFormat('fr-FR', { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 });
const eur = (n) => eurFmt.format(Number(n || 0));
const money = (n, cls) => h('span', { class: `u-money ${cls || ''}` }, eur(n));
const dateTime = (t) => (t ? new Date(t * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : 'Jamais');
const hours = (s) => `${Math.floor(Number(s || 0) / 3600)} h ${String(Math.floor((Number(s || 0) % 3600) / 60)).padStart(2, '0')}`;
const empty = (t) => h('p', { class: 'u-muted' }, t);
const tag = (t, cls) => h('span', { class: `u-tag ${cls || ''}` }, t);
const btn = (label, onclick, cls, attrs) => h('button', { type: 'button', class: `u-btn ${cls || ''}`, onclick, ...attrs }, label);
const row = (title, sub, ...right) => h('div', { class: 'u-row' }, h('div', {}, title, sub ? h('small', {}, sub) : null), h('div', { class: 'u-acts' }, right));
const FLAGS = { normal: ['Normal', 'good'], surveillance: ['Sous surveillance', 'warn'], contentieux: ['Contentieux', 'bad'] };

let toastTimer = null;
function toast(msg, type) {
    const t = document.getElementById('toast');
    t.textContent = msg;
    t.className = `on ${type || ''}`;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { t.className = ''; }, 3500);
}

const inflight = new Map();
function api(name, data) {
    const key = name + JSON.stringify(data || {});
    if (inflight.has(key)) return inflight.get(key);
    const p = send(name, data).finally(() => inflight.delete(key));
    inflight.set(key, p);
    return p;
}

async function send(name, data) {
    let r;
    try {
        const call = fetch(`https://${RES}/urssaf`, { method: 'POST', body: JSON.stringify({ name, data: data || {} }) }).then((x) => x.json());
        let timer;
        const late = new Promise((res) => { timer = setTimeout(() => res({ error: `Le serveur ne répond pas (${name}). Regardez la console serveur.` }), 10000); });
        r = await Promise.race([call, late]);
        clearTimeout(timer);
    } catch (e) {
        r = { error: 'Serveur injoignable.' };
    }
    if (r && r.error) {
        toast(r.error, 'error');
        if (r.login) loginScreen();
    }
    return r || { error: true };
}

let closeModal = null;
function form({ title, text, fields = [], ok = 'Valider', danger }) {
    if (closeModal) closeModal(null);
    return new Promise((resolve) => {
        const inputs = {};
        const done = (v) => { closeModal = null; modalRoot.className = ''; modalRoot.replaceChildren(); resolve(v); };
        closeModal = done;
        const body = fields.map((f, i) => {
            const id = `f-${f.key}`;
            let el;
            if (f.type === 'select') el = h('select', { id }, f.options.map((o) => h('option', { value: o[0] }, o[1])));
            else if (f.type === 'textarea') el = h('textarea', { id, maxlength: f.max || 240 });
            else el = h('input', { id, type: f.type || 'text', maxlength: f.max || 100, min: f.min, max: f.type === 'number' ? f.max : null, autocomplete: 'off' });
            if (f.value !== undefined) el.value = f.value;
            if (f.required !== false) el.required = true;
            inputs[f.key] = el;
            if (i === 0) setTimeout(() => el.focus(), 30);
            return [h('label', { for: id }, f.label), el];
        });
        modalRoot.replaceChildren(h('form', { onsubmit: (e) => { e.preventDefault(); done(Object.fromEntries(Object.entries(inputs).map(([k, el]) => [k, el.value]))); } },
            h('h3', {}, title), text ? h('p', {}, text) : null, body,
            h('div', { class: 'u-acts' }, btn('Annuler', () => done(null)), h('button', { type: 'submit', class: `u-btn ${danger ? 'danger' : 'primary'}` }, ok))));
        modalRoot.className = 'on';
    });
}
const confirmBox = async (title, text, ok, danger) => !!(await form({ title, text, ok, danger }));

async function act(name, data, after) {
    const r = await api(name, data);
    if (r.error) return r;
    if (r.msg) toast(r.msg);
    if (after) await after(r);
    return r;
}
const reload = () => go(S.view);

const clockText = () => new Date().toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' });
setInterval(() => { const c = document.getElementById('u-clock'); if (c) c.textContent = clockText(); }, 1000);

const head = (right) => h('header', { class: 'tb-head' },
    h('img', { class: 'tb-logo', src: '../web/logo.png', alt: 'Parislife' }),
    h('div', { class: 'tb-rf' }, 'République', h('br'), 'Française', h('i', {}, 'Liberté · Égalité · Fraternité')),
    h('div', { class: 'tb-brand' }, 'Parislife', h('small', {}, 'URSSAF · Préfecture')),
    h('div', { class: 'spacer' }),
    h('div', { class: 'tb-clock' }, h('span', { id: 'u-clock' }, clockText()), h('small', {}, new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' }))),
    right);

let shell = (...kids) => {
    app.replaceChildren(h('div', { class: 'tb-top' }), h('div', { class: 'tb-wrap' }, kids,
        h('div', { class: 'tb-foot' }, icon('lock'), 'Poste sécurisé — accès réservé aux agents habilités')));
    if (S.drawn !== S.view) {
        S.drawn = S.view;
        app.scrollTop = 0;
    }
};

const closeButton = () => btn(icon('x'), () => close(), '', { title: 'Fermer', 'aria-label': 'Fermer' });

function proCard() {
    const me = S.me;
    return h('button', { type: 'button', class: 'procard mj', title: 'Appuyez sur la carte pour vous authentifier', onclick: () => (me.hasPassword ? login({ method: 'card' }) : setup()) },
        h('div', { class: 'pc-band' }),
        h('div', { class: 'pc-title' }, h('b', {}, 'Préfecture'), h('span', {}, 'Carte professionnelle')),
        h('div', { class: 'pc-seal' }, icon('badge')),
        h('div', { class: 'pc-info' }, h('div', { class: 'pc-name' }, me.name),
            h('div', { class: 'pc-lbl' }, 'Grade'), h('div', { class: 'pc-val' }, me.grade || '—'),
            h('div', { class: 'pc-lbl' }, 'Matricule'), h('div', { class: 'pc-val' }, me.matricule || '—')),
        h('div', { class: 'pc-photo' }, me.photo ? h('img', { src: me.photo, alt: '' }) : icon('user')),
        h('div', { class: 'pc-num' }, String(me.cardNo || '').replace(/(\d{4})(\d{4})/, '$1 $2')),
        h('div', { class: 'pc-rf' }, 'RF'),
        h('div', { class: 'pc-fine' }, 'Carte strictement personnelle, réservée aux besoins du service.'));
}

let busy = false;
function loginScreen() {
    if (!S.me) return;
    S.view = 'login';
    S.token++;
    const me = S.me;
    const id = h('input', { id: 'u-id', type: 'text', value: me.login || '', autocomplete: 'off', spellcheck: 'false' });
    const pw = h('input', { id: 'u-pw', type: 'password', autocomplete: 'off', placeholder: me.hasPassword ? 'Mot de passe' : 'Aucun mot de passe défini' });
    const submit = (e) => {
        e.preventDefault();
        if (!me.hasPassword) return setup();
        if (!id.value.trim() || !pw.value) return toast('Saisissez votre identifiant et votre mot de passe.', 'error');
        login({ method: 'password', login: id.value, password: pw.value });
    };
    shell(head(closeButton()),
        h('div', { class: 'tb-alert' }, icon('alert'), 'Veuillez vous authentifier'),
        h('div', { class: 'tb-login' },
            h('div', { class: 'tb-col' }, h('h3', {}, 'Par carte professionnelle'), proCard(), h('div', { class: 'tb-hint' }, 'Appuyez sur la carte pour vous authentifier.')),
            h('form', { class: 'tb-col', onsubmit: submit }, h('h3', {}, 'Par identifiant / matricule'),
                h('div', { class: 'tb-field' }, h('label', { for: 'u-id' }, 'Identifiant ou matricule'), id),
                h('div', { class: 'tb-field' }, h('label', { for: 'u-pw' }, 'Mot de passe'), pw),
                h('div', { class: 'tb-actions' }, h('button', { type: 'button', class: 'tb-link', onclick: forgot }, 'Mot de passe oublié ?'),
                    h('button', { type: 'submit', class: 'tb-btn' }, icon('check'), 'Se connecter')))),
        h('p', { class: 'tb-legal' }, "Des données nominatives vous concernant sont enregistrées pendant votre connexion. En vertu de la loi n°78-17 du 6 janvier 1978, vous disposez d'un droit d'accès et de rectification auprès de votre hiérarchie."));
}

async function login(data) {
    if (busy) return;
    busy = true;
    const card = app.querySelector('.procard');
    if (card && data.method === 'card') card.classList.add('scanning');
    const wait = h('div', { class: 'tb-busy', role: 'status' }, h('div', { class: 'tb-spin' }), h('b', {}, 'Connexion en cours…'), h('small', {}, data.method === 'card' ? 'Lecture de la carte professionnelle…' : 'Vérification de vos accès…'));
    app.parentElement.appendChild(wait);
    const [r] = await Promise.all([api('login', data), new Promise((res) => setTimeout(res, 1100))]);
    wait.remove();
    busy = false;
    if (card) card.classList.remove('scanning');
    if (r.error || !S.open) return;
    if (r.mustChange && !(await changePassword(true))) return api('logout');
    go('home');
}

async function setup() {
    const v = await form({ title: 'Créer votre compte', text: 'Votre carte professionnelle doit être sur vous.', ok: 'Créer le compte', fields: [
        { key: 'login', label: 'Identifiant', value: S.me.login, max: 24 }, { key: 'nw', label: 'Mot de passe (6 caractères minimum)', type: 'password', max: 64 },
        { key: 'nw2', label: 'Confirmation', type: 'password', max: 64 }] });
    if (!v) return;
    if (v.nw !== v.nw2) return toast('Les deux saisies ne correspondent pas.', 'error');
    const r = await api('setup', { login: v.login, new: v.nw });
    if (r.error) return;
    Object.assign(S.me, { login: r.login, hasPassword: true });
    go('home');
}

async function changePassword(forced) {
    const fields = [{ key: 'nw', label: 'Nouveau mot de passe', type: 'password', max: 64 }, { key: 'nw2', label: 'Confirmation', type: 'password', max: 64 }];
    if (!forced && S.me.hasPassword) fields.unshift({ key: 'old', label: 'Mot de passe actuel', type: 'password', max: 64 });
    const v = await form({ title: forced ? 'Choisissez un nouveau mot de passe' : 'Changer le mot de passe', fields, ok: 'Enregistrer' });
    if (!v) return false;
    if (v.nw !== v.nw2) { toast('Les deux saisies ne correspondent pas.', 'error'); return false; }
    const r = await act('password', { old: v.old, new: v.nw });
    if (!r.error) S.me.hasPassword = true;
    return !r.error;
}

async function forgot() {
    const v = await form({ title: 'Mot de passe oublié', ok: 'Envoyer', fields: [{ key: 'message', label: 'Message à la hiérarchie (facultatif)', type: 'textarea', required: false, max: 190 }] });
    if (v) act('forgot', v);
}

const MODULES = [
    { k: 'people', l: 'Redevables', d: 'Dossiers, factures, relances et documents', i: 'users' },
    { k: 'bills', l: 'Impayés', d: 'Toutes les factures en attente', i: 'file', c: 'bills' },
    { k: 'plans', l: 'Échéanciers', d: 'Paiements en plusieurs fois, prélèvements automatiques', i: 'calendar', c: 'plans' },
    { k: 'companies', l: 'Entreprises', d: 'Effectifs, masse salariale et cotisations', i: 'building' },
    { k: 'controls', l: 'Contrôles', d: 'Enquêtes, observations et redressements', i: 'search', c: 'controls' },
    { k: 'duty', l: 'Pointeuse', d: 'Prise de service et temps des agents', i: 'clock' },
    { k: 'news', l: 'Notes de service', d: 'Consignes à lire et signer', i: 'bell', c: 'unread' },
    { k: 'staff', l: 'Effectif', d: 'Annuaire, grades, recrutements et comptes', i: 'badge' },
    { k: 'stats', l: 'Statistiques', d: 'Encaissements et plus gros débiteurs', i: 'chart' },
    { k: 'journal', l: 'Journal', d: 'Historique de toutes les actions', i: 'list', chef: true },
    { k: 'settings', l: 'Paramètres', d: 'Thème, identifiant et mot de passe', i: 'gear' },
];

const userBar = (since) => h('div', { class: 'tb-me' },
    h('div', {}, h('h2', {}, S.me.name), h('p', {}, `${S.me.grade || ''} · ${S.me.matricule || ''}`)),
    h('span', { class: 'spacer' }),
    h('span', { class: `tb-state ${since ? 'on' : ''}` }, h('i', {}), since ? `En service depuis ${dateTime(since).slice(-5)}` : 'Hors service'),
    h('div', { class: 'tb-tools' }, h('button', { type: 'button', class: 'btn', onclick: () => act('duty', { toggle: true }, () => go('home')) }, since ? 'Fin de service' : 'Prendre mon service'),
        h('button', { type: 'button', class: 'btn', onclick: lock }, 'Verrouiller'),
        h('button', { type: 'button', class: 'btn', onclick: () => close() }, 'Fermer')));

async function lock() {
    await api('logout');
    await refreshMe();
    loginScreen();
}

const kpi = (label, value, sub, cls) => h('div', { class: 'u-kpi' }, h('span', {}, label), h('b', { class: cls || '' }, value), h('small', {}, sub));

async function home(token) {
    const d = await api('home');
    if (d.error || token !== S.token) return;
    shell(head(), userBar(d.since),
        h('div', { class: 'u-kpis' },
            kpi('Impayés', eur(d.due), `${d.bills} facture(s), ${d.debtors} redevable(s)`, 'u-due'),
            kpi("Encaissé aujourd'hui", eur(d.today), `${eur(d.week)} sur 7 jours`, 'u-ok'),
            kpi('Échéanciers actifs', d.plans, `${d.controls} contrôle(s) ouvert(s)`),
            kpi('Agents en service', d.onDuty, 'À cet instant')),
        h('div', { class: 'u-grid' }, MODULES.filter((m) => !m.chef || S.me.chef).map((m) => h('button', { type: 'button', class: 'tb-cat', onclick: () => go(m.k) },
            h('div', { class: 'u-pict' }, icon(m.i)), h('div', {}, h('b', {}, m.l), h('span', {}, m.d)),
            m.c && d[m.c] ? h('i', { class: 'u-count' }, d[m.c]) : null))));
}

const page = (k, ...kids) => {
    const m = MODULES.find((x) => x.k === k);
    shell(head(closeButton()), h('div', { class: 'u-bar' }, btn([icon('back'), 'Accueil'], () => go('home')), h('div', { class: 'tb-brand' }, m.l)), kids);
};

async function people(token) {
    const list = h('div', {});
    const file = h('section', { class: 'u-pane' }, empty('Sélectionnez une personne pour ouvrir son dossier.'));
    let timer = null, seq = 0, fileSeq = 0;
    const loadList = async () => {
        const mine = ++seq;
        const r = await api('people', { q: S.q, debtors: S.debtors });
        if (r.error || mine !== seq) return;
        list.replaceChildren(...(A(r.list).length ? A(r.list).map((p) => h('button', { type: 'button', class: `u-row ${p.id === S.person ? 'sel' : ''}`, onclick: () => { S.person = p.id; loadList(); loadFile(); } },
            h('div', {}, p.name, p.flag && p.flag !== 'normal' ? h('small', {}, tag(FLAGS[p.flag][0], FLAGS[p.flag][1])) : null),
            p.total ? money(p.total, 'u-due') : null)) : [empty('Aucun résultat.')]));
    };
    const loadFile = async () => {
        const mine = ++fileSeq;
        if (!S.person) return;
        const f = await api('file', { id: S.person });
        if (f.error || mine !== fileSeq || token !== S.token) return;
        renderFile(file, f, async () => { await loadList(); await loadFile(); });
    };
    page('people', h('div', { class: 'u-split' },
        h('aside', { class: 'u-pane' },
            h('input', { class: 'u-in', type: 'search', placeholder: 'Nom ou prénom', value: S.q, 'aria-label': 'Rechercher', oninput: (e) => { S.q = e.target.value.trim(); clearTimeout(timer); timer = setTimeout(loadList, 300); } }),
            h('div', { class: 'u-bar' }, h('label', { class: 'u-muted' }, h('input', { type: 'checkbox', checked: S.debtors, onchange: (e) => { S.debtors = e.target.checked; loadList(); } }), ' Seulement les impayés')),
            list), file));
    loadList();
    loadFile();
}

const amountField = { key: 'amount', label: 'Montant (€)', type: 'number', min: 1 };

function renderFile(box, f, refresh) {
    const bills = A(f.bills);
    const total = bills.reduce((s, b) => s + Number(b.amount), 0);
    const flag = FLAGS[f.flag] || FLAGS.normal;
    const run = (name, data) => act(name, data, refresh);
    const block = (title, s, line) => (!s ? null : [h('h3', {}, title), s.missing ? empty('Table introuvable (config_prefecture.lua).') : (A(s.rows).length ? A(s.rows).map(line) : empty('Aucun.'))]);
    const createBill = async () => {
        const v = await form({ title: 'Nouvelle facture', ok: 'Créer', fields: [{ key: 'label', label: 'Motif', max: 90 }, amountField] });
        if (v) run('bill', { id: f.id, ...v });
    };
    const discount = async (b) => {
        const v = await form({ title: 'Accorder une remise', text: b.label, ok: 'Appliquer', fields: [{ key: 'percent', label: 'Remise (%)', type: 'number', min: 1, max: 100, value: 10 }] });
        if (v) run('discount', { bill: b.id, ...v });
    };
    box.replaceChildren(
        h('div', { class: 'u-head' }, h('div', {}, h('h2', {}, f.name), h('div', { class: 'u-muted' }, `${f.job || 'Sans emploi'} · Déjà réglé : ${eur(f.paid)}`), tag(flag[0], flag[1])),
            h('div', { class: 'u-acts' },
                btn('Statut', async () => { const v = await form({ title: 'Statut du dossier', fields: [{ key: 'status', label: 'Statut', type: 'select', value: f.flag, options: Object.entries(FLAGS).map(([k, x]) => [k, x[0]]) }] }); if (v) run('flag', { id: f.id, ...v }); }),
                btn('Ouvrir un contrôle', async () => { const v = await form({ title: 'Ouvrir un contrôle', text: f.name, ok: 'Ouvrir', fields: [{ key: 'motif', label: 'Motif', type: 'textarea', max: 190 }] }); if (v) run('controlOpen', { kind: 'personne', target: f.id, ...v }); }),
                S.me.canBill ? btn('Nouvelle facture', createBill, 'primary') : null)),
        h('div', { class: 'u-bar' },
            btn('Envoyer une relance', () => run('remind', { id: f.id }), '', { disabled: !total }),
            btn('Imprimer un relevé', () => run('print', { id: f.id, kind: 'releve' }), '', { disabled: !total }),
            btn('Mise en demeure', async () => { if (await confirmBox('Mise en demeure', `${f.name} sera notifié et le document imprimé.`, 'Émettre')) run('print', { id: f.id, kind: 'demeure' }); }, '', { disabled: !total }),
            btn('Attestation de régularité', () => run('print', { id: f.id, kind: 'attestation' }), '', { disabled: !!total })),
        h('h3', {}, 'Factures impayées · ', money(total, total ? 'u-due' : 'u-ok')),
        ...(bills.length ? bills.map((b) => row(b.label, null, money(b.amount, 'u-due'),
            S.me.canDiscount ? btn('Remise', () => discount(b)) : null,
            S.me.canLevy ? [
                btn('Majorer', async () => { if (await confirmBox('Majoration', `Ajouter ${S.me.penalty} % sur « ${b.label} » ?`, 'Majorer', true)) run('penalty', { bill: b.id }); }),
                btn('Échéancier', () => planForm(b, refresh)),
                btn('Prélever', async () => { if (await confirmBox('Prélèvement', `Prélever ${eur(b.amount)} sur le compte de ${f.name} ?`, 'Prélever', true)) run('levy', { bill: b.id }); }, 'primary'),
            ] : null)) : [empty('Aucune facture en attente.')]),
        bills.length > 1 && S.me.canLevy ? btn('Tout prélever', async () => { if (await confirmBox('Tout prélever', `Prélever ${eur(total)} sur le compte de ${f.name} ?`, 'Prélever', true)) run('levyAll', { id: f.id }); }, 'danger') : null,
        h('h3', {}, 'Observations'),
        ...A(f.notes).map((n) => row(n.text, `${n.agent} · ${dateTime(n.at)}`)),
        btn('Ajouter une observation', async () => { const v = await form({ title: 'Observation', fields: [{ key: 'text', label: 'Texte', type: 'textarea' }] }); if (v) run('note', { scope: 'personne', ref: f.id, ...v }); }),
        ...[block('Véhicules', f.vehicles, (v) => row(v.name || 'Véhicule', null, tag(v.plate))),
            block('Appartements et maisons', f.homes, (x) => row(x.label)),
            block('Historique', { rows: f.history }, (x) => row(x.text, `${x.agent} · ${dateTime(x.at)}`, tag(x.kind)))].flat(3).filter(Boolean));
}

async function planForm(b, after) {
    const pending = form({ title: 'Créer un échéancier', text: `${b.label} · ${eur(b.amount)}`, ok: 'Créer', fields: [
        { key: 'parts', label: `Nombre d'échéances (2 à ${S.me.maxParts})`, type: 'number', min: 2, max: S.me.maxParts, value: 3 },
        { key: 'hours', label: 'Un prélèvement toutes les (heures)', type: 'number', min: 1, max: 720, value: 24 }] });
    const input = modalRoot.querySelector('input[type="number"]');
    if (input) {
        const sum = h('p', { class: 'u-muted' });
        const draw = () => {
            const n = Math.floor(Number(input.value) || 0), total = Number(b.amount), part = n > 1 ? Math.floor(total / n) : 0;
            const last = total - part * (n - 1);
            sum.textContent = n >= 2 && n <= S.me.maxParts && part > 0
                ? `Total ${eur(total)} : ${n - 1} × ${eur(part)} puis ${eur(last)}` : `Total ${eur(total)}`;
        };
        input.addEventListener('input', draw);
        input.after(sum);
        draw();
    }
    const v = await pending;
    if (v) act('planCreate', { bill: b.id, ...v }, after);
}

async function bills(token) {
    const r = await api('bills');
    if (r.error || token !== S.token) return;
    const all = A(r.list);
    const box = h('div', {});
    const draw = (q) => {
        const items = all.filter((b) => `${b.name} ${b.label}`.toLowerCase().includes(q.toLowerCase()));
        box.replaceChildren(...(items.length ? items.map((b) => row(b.name, b.label, money(b.amount, 'u-due'),
            btn('Dossier', () => { if (String(b.person).startsWith('job:')) return go('companies'); S.person = b.person; S.q = b.name; S.debtors = false; go('people'); }),
            S.me.canLevy ? btn('Échéancier', () => planForm(b, reload)) : null,
            S.me.canLevy ? btn('Prélever', async () => { if (await confirmBox('Prélèvement', `Prélever ${eur(b.amount)} à ${b.name} ?`, 'Prélever', true)) act('levy', { bill: b.id }, reload); }, 'primary') : null)) : [empty('Aucune facture en attente.')]));
    };
    page('bills', h('div', { class: 'u-bar' }, h('input', { class: 'u-in', type: 'search', placeholder: 'Filtrer par nom ou motif', 'aria-label': 'Filtrer', oninput: (e) => draw(e.target.value) }),
        h('span', { class: 'u-muted' }, `${all.length} facture(s) · `, money(all.reduce((s, b) => s + Number(b.amount), 0), 'u-due'))), h('div', { class: 'u-pane' }, box));
    draw('');
}

async function plans(token) {
    const r = await api('plans');
    if (r.error || token !== S.token) return;
    const state = { actif: ['Actif', 'good'], suspendu: ['Suspendu', 'bad'], termine: ['Terminé', ''], annule: ['Annulé', ''] };
    const list = A(r.list);
    page('plans', h('div', { class: 'u-pane' }, list.length ? list.map((p) => {
        const live = p.state === 'actif' || p.state === 'suspendu';
        const act2 = (a) => act('planAct', { id: p.id, act: a }, reload);
        const total = Number(p.total), due = Number(p.due) || 0, paid = Math.max(0, total - due);
        const meter = h('i', {});
        meter.style.width = `${total ? Math.round(paid / total * 100) : 0}%`;
        return row(h('span', {}, `${p.name} · ${p.label} `, tag(state[p.state][0], state[p.state][1]),
            h('small', {}, `Total ${eur(total)} · prélevé ${eur(paid)} · reste ${eur(due)}`), h('div', { class: 'u-meter' }, meter)),
            `${eur(p.total)} en échéances de ${eur(p.part)}, toutes les ${p.every_h} h · ${p.remaining} restante(s)${p.state === 'actif' ? ` · prochain le ${dateTime(p.next_at)}` : ''}${p.fails ? ` · ${p.fails} échec(s)` : ''}`,
            live && S.me.canLevy ? [p.state === 'suspendu' ? btn('Relancer', () => act2('resume')) : btn('Prélever maintenant', () => act2('now')),
                btn('Annuler', async () => { if (await confirmBox("Annuler l'échéancier", `${p.name} · ${p.label}`, 'Annuler l\'échéancier', true)) act2('cancel'); }, 'danger')] : null);
    }) : empty("Aucun échéancier. Créez-en un depuis le dossier d'un redevable ou la liste des impayés.")));
}

async function companies(token) {
    const r = await api('companies');
    if (r.error || token !== S.token) return;
    const list = A(r.list);
    page('companies', h('div', { class: 'u-pane' }, h('p', { class: 'u-muted' }, `Cotisation : ${S.me.rate} % de la masse salariale, prélevée sur le compte de la société.`),
        list.length ? list.map((c) => row(c.label, `${c.staff} salarié(s) · masse salariale ${eur(c.mass)} · trésorerie ${c.balance === undefined || c.balance === null ? 'sans compte' : eur(c.balance)} · dernière cotisation : ${dateTime(c.last)}${c.unpaid ? ` · factures impayées ${eur(c.unpaid)}` : ''}`,
            money(c.due),
            S.me.canBill ? btn('Facturer', async () => { const v = await form({ title: 'Facture à une entreprise', text: c.label, ok: 'Envoyer', fields: [{ key: 'label', label: 'Motif', max: 90 }, amountField] }); if (v) act('billCompany', { job: c.job, ...v }, reload); }) : null,
            btn('Contrôler', async () => { const v = await form({ title: 'Contrôle d\'entreprise', text: c.label, ok: 'Ouvrir', fields: [{ key: 'motif', label: 'Motif', type: 'textarea', max: 190 }] }); if (v) act('controlOpen', { kind: 'entreprise', target: c.job, ...v }, reload); }),
            S.me.canLevy ? btn(c.ready ? 'Encaisser' : 'Déjà cotisé', async () => { if (await confirmBox('Cotisation', `Prélever ${eur(c.due)} à ${c.label} ?`, 'Encaisser')) act('contribute', { job: c.job }, reload); }, 'primary', { disabled: !c.ready || !c.due }) : null)) : empty('Aucune entreprise.')));
}

async function controls(token) {
    const r = await api('controls');
    if (r.error || token !== S.token) return;
    const list = h('aside', { class: 'u-pane' });
    const file = h('section', { class: 'u-pane' }, empty('Sélectionnez un contrôle ou créez-en un.'));
    const show = async (id) => {
        S.control = id;
        const c = await api('control', { id });
        if (c.error || token !== S.token) return;
        list.querySelectorAll('.u-row').forEach((b) => b.classList.toggle('sel', Number(b.dataset.id) === id));
        const open = c.state === 'ouvert';
        file.replaceChildren(
            h('div', { class: 'u-head' }, h('div', {}, h('h2', {}, `Contrôle n°${c.id} · ${c.label}`), h('div', { class: 'u-muted' }, `Ouvert par ${c.agent} le ${dateTime(c.at)}`)), tag(open ? 'Ouvert' : 'Clos', open ? 'warn' : 'good')),
            h('h3', {}, 'Motif'), row(c.motif),
            h('h3', {}, 'Observations'), ...(A(c.notes).length ? A(c.notes).map((n) => row(n.text, `${n.agent} · ${dateTime(n.at)}`)) : [empty('Aucune observation.')]),
            open ? h('div', { class: 'u-bar' },
                btn('Ajouter une observation', async () => { const v = await form({ title: 'Observation', fields: [{ key: 'text', label: 'Texte', type: 'textarea' }] }); if (v) act('note', { scope: 'controle', ref: String(c.id), ...v }, () => show(id)); }),
                S.me.canLevy ? btn('Clore le contrôle', async () => { const v = await form({ title: 'Clore le contrôle', ok: 'Clore', fields: [{ key: 'conclusion', label: 'Conclusion', type: 'textarea' }, { key: 'amount', label: 'Redressement (€), 0 si aucun', type: 'number', min: 0, value: 0 }] }); if (v) act('controlClose', { id: c.id, ...v }, reload); }, 'primary') : null)
                : h('div', {}, h('h3', {}, 'Conclusion'), row(c.conclusion, `Clos le ${dateTime(c.closed_at)}`, money(c.amount))));
    };
    list.append(...(A(r.list).length ? A(r.list).map((c) => h('button', { type: 'button', class: 'u-row', 'data-id': c.id, onclick: () => show(c.id) },
        h('div', {}, c.label, h('small', {}, `n°${c.id} · ${c.kind} · ${dateTime(c.at)}`)), tag(c.state === 'ouvert' ? 'Ouvert' : 'Clos', c.state === 'ouvert' ? 'warn' : 'good'))) : [empty('Aucun contrôle.')]));
    page('controls', h('div', { class: 'u-bar' }, btn('Contrôler une personne', controlPerson, 'primary'), btn('Contrôler une entreprise', controlCompany, 'primary')),
        h('div', { class: 'u-split' }, list, file));
    if (S.control && A(r.list).some((c) => c.id === S.control)) show(S.control);
}

async function openControl(kind, options, title) {
    if (!options.length) return toast('Aucun résultat.', 'error');
    const v = await form({ title, ok: 'Ouvrir', fields: [{ key: 'target', label: kind === 'personne' ? 'Personne' : 'Entreprise', type: 'select', options },
        { key: 'motif', label: 'Motif', type: 'textarea', max: 190 }] });
    if (v) act('controlOpen', { kind, ...v }, (r) => { S.control = Number(r.id); go('controls'); });
}

async function findByName(title, action) {
    const s = await form({ title, ok: 'Rechercher', fields: [{ key: 'nom', label: 'Nom', max: 50 }, { key: 'prenom', label: 'Prénom', max: 50 }] });
    if (!s) return null;
    const r = await api(action, { nom: s.nom.trim(), prenom: s.prenom.trim(), debtors: false });
    if (r.error) return null;
    if (!A(r.list).length) { toast('Aucune personne trouvée.', 'error'); return null; }
    return A(r.list).map((x) => [x.id, x.name]);
}

async function controlPerson() {
    const options = await findByName('Contrôler une personne', S.me.pref ? 'citizens' : 'people');
    if (options) openControl('personne', options, 'Contrôler une personne');
}

async function controlCompany() {
    const r = await api('companyList');
    if (!r.error) openControl('entreprise', A(r.list).map((c) => [c.job, c.label]), 'Contrôler une entreprise');
}

async function duty(token) {
    const d = await api('duty');
    if (d.error || token !== S.token) return;
    const max = Math.max(1, ...A(d.totals).map((t) => Number(t.secs)));
    page('duty', userBar(d.since), h('div', { class: 'u-two' },
        h('div', { class: 'u-pane' }, h('h3', {}, S.me.chef ? 'Temps des agents sur 7 jours' : 'Mon temps sur 7 jours'),
            A(d.totals).length ? A(d.totals).map((t) => h('div', { class: 'u-row' }, h('div', { style: 'flex:1' }, t.name, ' ', Number(t.live) ? tag('En service', 'good') : null, h('div', { class: 'u-meter' }, h('i', { style: `width:${(Number(t.secs) / max) * 100}%` }))), h('b', {}, hours(t.secs)))) : empty('Aucun service enregistré.')),
        h('div', { class: 'u-pane' }, h('h3', {}, 'Mes derniers services'),
            A(d.mine).length ? A(d.mine).map((s) => row(dateTime(s.start_at), s.end_at ? `Fin : ${dateTime(s.end_at)}` : 'En cours', h('b', {}, hours((s.end_at || Math.floor(Date.now() / 1000)) - s.start_at)))) : empty('Aucun service.'))));
}

async function news(token) {
    const r = await api('news');
    if (r.error || token !== S.token) return;
    const add = async () => {
        const v = await form({ title: 'Nouvelle note de service', ok: 'Publier', fields: [{ key: 'title', label: 'Titre', max: 75 }, { key: 'body', label: 'Texte', type: 'textarea', max: 1400 }] });
        if (v) act('newsAdd', v, reload);
    };
    page('news', S.me.chef ? h('div', { class: 'u-bar' }, btn('Publier une note', add, 'primary')) : null,
        h('div', { class: 'u-pane u-news' }, A(r.list).length ? A(r.list).map((n) => h('article', { class: 'u-row' }, h('div', { style: 'flex:1' },
            h('b', {}, n.title), ' ', Number(n.mine) ? tag('Lue', 'good') : tag('À lire', 'bad'), h('small', {}, `${n.agent} · ${dateTime(n.at)} · ${n.readers} signature(s)`), h('p', {}, n.body),
            A(n.names).length ? h('small', {}, `Signée par : ${A(n.names).map((x) => x.name).join(', ')}`) : null),
            h('div', { class: 'u-acts' }, Number(n.mine) ? null : btn('Signer la lecture', () => act('newsRead', { id: n.id }, reload), 'primary'),
                S.me.chef ? btn('Supprimer', async () => { if (await confirmBox('Supprimer la note', n.title, 'Supprimer', true)) act('newsDelete', { id: n.id }, reload); }, 'danger') : null))) : empty('Aucune note de service.')));
}

async function staff(token) {
    const r = await api('staff');
    if (r.error || token !== S.token) return;
    const grades = A(r.grades).map((g) => [g.grade, g.label]);
    const hire = async () => {
        const n = await api('nearby');
        if (n.error) return;
        if (!A(n.list).length) return toast('Aucune personne sans emploi à proximité.', 'error');
        const v = await form({ title: 'Recruter', ok: 'Recruter', fields: [{ key: 'target', label: 'Personne', type: 'select', options: A(n.list).map((x) => [x.id, x.name]) }, { key: 'grade', label: 'Grade', type: 'select', options: grades }] });
        if (v) act('hire', v, reload);
    };
    const manage = (m) => [
        btn('Grade', async () => { const v = await form({ title: 'Changer le grade', text: m.name, fields: [{ key: 'grade', label: 'Grade', type: 'select', options: grades, value: m.grade }] }); if (v) act('staffAct', { id: m.id, act: 'grade', ...v }, reload); }),
        btn('Mot de passe', async () => {
            if (!(await confirmBox('Réinitialiser le mot de passe', m.name, 'Réinitialiser'))) return;
            const x = await api('staffAct', { id: m.id, act: 'reset' });
            if (x.error) return;
            await form({ title: 'Mot de passe provisoire', text: `À transmettre à ${m.name} : ${x.password}`, ok: 'Compris' });
            reload();
        }),
        btn(m.status === 'suspended' ? 'Rétablir' : 'Suspendre', () => act('staffAct', { id: m.id, act: m.status === 'suspended' ? 'restore' : 'suspend' }, reload)),
        btn('Licencier', async () => { if (await confirmBox('Licencier', `Licencier ${m.name} ?`, 'Licencier', true)) act('staffAct', { id: m.id, act: 'fire' }, reload); }, 'danger'),
    ];
    page('staff', S.me.chef ? h('div', { class: 'u-bar' }, btn('Recruter une personne proche', hire, 'primary')) : null,
        h('div', { class: 'u-pane' }, A(r.list).map((m) => row(h('span', {}, `${m.name} `, tag(m.duty ? 'En service' : m.online ? 'En ville' : 'Absent', m.duty ? 'good' : m.online ? 'warn' : ''), ' ', m.status === 'suspended' ? tag('Suspendu', 'bad') : null, m.reset ? tag('Mot de passe demandé', 'warn') : null),
            `${m.gradeLabel} · ${m.matricule}${m.login ? ` · ${m.login} · dernière connexion : ${dateTime(m.lastLogin)}` : ''}${m.reset && m.resetMsg ? ` · « ${m.resetMsg} »` : ''}`,
            S.me.chef && !m.me ? manage(m) : null))));
}

async function stats(token) {
    const d = await api('stats');
    if (d.error || token !== S.token) return;
    const bars = (title, items, cls) => {
        const max = Math.max(1, ...A(items).map((i) => Number(i.amount)));
        return h('div', { class: 'u-pane' }, h('h3', {}, title), A(items).length ? A(items).map((i) => h('div', { class: 'u-row' }, h('div', { style: 'flex:1' }, i.label, h('div', { class: 'u-meter' }, h('i', { style: `width:${(Number(i.amount) / max) * 100}%` }))), money(i.amount, cls))) : empty('Aucune donnée.'));
    };
    const max = Math.max(1, ...A(d.days).map((x) => Number(x.amount)));
    page('stats', h('div', { class: 'u-pane' }, h('h3', {}, 'Encaissements des 7 derniers jours'),
        h('div', { class: 'u-chart' }, A(d.days).map((x) => h('div', {}, h('b', {}, eur(x.amount)), h('i', { style: `height:${(Number(x.amount) / max) * 130}px` }), x.label)))),
        h('div', { class: 'u-two' }, bars('Par type', d.kinds, 'u-ok'), bars('Plus gros débiteurs', d.debtors, 'u-due'), S.me.chef ? bars('Par agent (7 jours)', d.agents, 'u-ok') : null));
}

async function journal(token) {
    const box = h('div', { class: 'u-pane' });
    let seq = 0, timer = null;
    const load = async (q) => {
        const mine = ++seq;
        const r = await api('journal', { q });
        if (r.error || mine !== seq) return;
        box.replaceChildren(...(A(r.list).length ? A(r.list).map((x) => row(x.text, `${x.agent} · ${dateTime(x.at)}`, tag(x.kind))) : [empty('Aucune entrée.')]));
    };
    page('journal', h('div', { class: 'u-bar' }, h('input', { class: 'u-in', type: 'search', placeholder: 'Rechercher une action, un agent', 'aria-label': 'Rechercher', oninput: (e) => { clearTimeout(timer); timer = setTimeout(() => load(e.target.value), 300); } })), box);
    if (token === S.token) load('');
}

const THEME_KEY = 'shado_pv.theme';
const setTheme = (t) => { document.documentElement.dataset.theme = t; try { localStorage.setItem(THEME_KEY, t); } catch (e) {} };
try { document.documentElement.dataset.theme = localStorage.getItem(THEME_KEY) || 'light'; } catch (e) {}

async function settings() {
    const rename = async () => {
        const v = await form({ title: "Changer d'identifiant", ok: 'Enregistrer', fields: [{ key: 'login', label: 'Nouvel identifiant', value: S.me.login, max: 24 }, { key: 'password', label: 'Mot de passe actuel', type: 'password', max: 64 }] });
        if (v) act('rename', v, (r) => { S.me.login = r.login; go('settings'); });
    };
    page('settings', h('div', { class: 'u-pane' },
        row('Apparence', 'Thème clair ou sombre, partagé avec les autres tablettes', btn('Clair', () => setTheme('light')), btn('Sombre', () => setTheme('dark'))),
        row('Identifiant', S.me.login, btn('Modifier', rename)),
        row('Mot de passe', S.me.hasPassword ? 'Défini' : 'Non défini', btn('Changer', () => changePassword(false))),
        row('Session', 'Revenir à l\'écran de connexion', btn('Verrouiller', lock))));
}

const VIEWS = { home, people, bills, plans, companies, controls, duty, news, staff, stats, journal, settings };
async function go(view) {
    S.view = view;
    const token = ++S.token;
    if (view !== S.drawn && MODULES.some((m) => m.k === view)) page(view);
    await VIEWS[view](token);
}

async function refreshMe() {
    const r = await api('init');
    if (!r.error) S.me = r;
    return !r.error;
}

async function open() {
    S.open = true;
    document.getElementById('tab').classList.add('on');
    app.replaceChildren();
    if (await refreshMe()) loginScreen();
}

function hide() {
    S.open = false;
    S.token++;
    busy = false;
    if (closeModal) closeModal(null);
    document.querySelectorAll('.tb-busy').forEach((e) => e.remove());
    document.getElementById('tab').classList.remove('on');
}

function close() {
    hide();
    api('close');
}

window.addEventListener('keydown', (e) => {
    if (e.key !== 'Escape' || !S.open) return;
    if (closeModal) return closeModal(null);
    close();
});
window.addEventListener('message', (e) => {
    if (e.data.urssaf === 'open') open();
    if (e.data.urssaf === 'close') hide();
});
