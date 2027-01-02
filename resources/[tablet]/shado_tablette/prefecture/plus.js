'use strict';

/* Interface « Moderne / Moins moderne », barre en bas à gauche et modules en plus. */
const SKIN_KEY = 'shado_pv.skin.v2';
let skin = 'secours';
try { if (localStorage.getItem(SKIN_KEY) === 'classic') skin = 'classic'; } catch (e) {}
document.documentElement.dataset.skin = skin;

/* Taille et forme identiques à la tablette police. */
function fitTablet() {
    const vw = window.innerWidth, vh = window.innerHeight;
    const th = Math.min(vh * 0.78, (vw * 0.88) * 3 / 4.25, vh * 0.96);
    const tw = th * 4.25 / 3;
    const scale = (th - 12.8) * 0.98 / 857;
    const root = document.documentElement.style;
    root.setProperty('--th', `${th.toFixed(2)}px`);
    root.setProperty('--tw', `${tw.toFixed(2)}px`);
    root.setProperty('--s', scale.toFixed(5));
    root.setProperty('--dw', `${((tw - 12.8) * 0.985 / scale).toFixed(2)}px`);
}
window.addEventListener('resize', fitTablet);
fitTablet();

Object.assign(ICONS, {
    home: 'M3 11.5 12 4l9 7.5M5 10v10h14V10',
    refresh: 'M20 12a8 8 0 1 1-2.3-5.6M20 3v5h-5',
    key: 'M8 19a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM11 12l9-9M16 7l3 3',
    moon: 'M21 13A9 9 0 1 1 11 3a7 7 0 0 0 10 10z',
    sun: 'M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.5 1.5M17.5 17.5 19 19M5 19l1.5-1.5M17.5 6.5 19 5',
    calc: 'M6 3h12v18H6zM9 7h6M9 12h0M12 12h0M15 12h0M9 16h0M12 16h0M15 16h0',
    book: 'M5 4h13v16H7a2 2 0 0 1-2-2zM5 18a2 2 0 0 1 2-2h11',
    task: 'M9 11l3 3 8-9M20 12v8H4V4h11',
    desk: 'M4 5h16v11H9l-5 4z',
});

MODULES.splice(MODULES.findIndex((m) => m.k === 'settings'), 0,
    { k: 'rh', l: 'Ressources humaines', d: 'Dossiers, salaires et candidatures', i: 'users', chef: true },
    { k: 'profile', l: 'Mon profil', d: 'Photo et coordonnées', i: 'user' },
    { k: 'directory', l: 'Annuaire', d: 'Agents et coordonnées', i: 'users' },
    { k: 'activity', l: 'Mon activité', d: 'Encaissements et temps de service', i: 'chart' },
    { k: 'messages', l: 'Messagerie', d: 'Messages entre agents', i: 'desk' },
    { k: 'claims', l: 'Réclamations', d: 'Contestations et demandes de remise', i: 'alert' },
    { k: 'contacts', l: 'Contacts utiles', d: 'Partenaires et numéros', i: 'book' },
    { k: 'desk', l: 'Accueil du public', d: 'Demandes reçues au guichet', i: 'desk' },
    { k: 'tasks', l: 'Tâches', d: 'Choses à faire dans le service', i: 'task' },
    { k: 'calc', l: 'Simulateur', d: 'Cotisation, majoration et échéances', i: 'calc' },
    { k: 'guide', l: 'Procédures', d: 'Comment traiter un dossier', i: 'book' });

const counts = {};
const isDarkTheme = () => document.documentElement.dataset.theme === 'dark';
const redrawView = () => { if (S.open && S.view !== 'login') go(S.view); };
function setSkin(v) {
    skin = v === 'classic' ? 'classic' : 'secours';
    document.documentElement.dataset.skin = skin;
    try { localStorage.setItem(SKIN_KEY, skin); } catch (e) {}
    redrawView();
}
window.addEventListener('storage', (e) => {
    if (e.key === SKIN_KEY && e.newValue) setSkin(e.newValue);
    if (e.key === THEME_KEY && e.newValue) { document.documentElement.dataset.theme = e.newValue; redrawView(); }
});

const initialsOf = (n) => String(n || '').split(/\s+/).map((w) => w.charAt(0)).join('').slice(0, 2).toUpperCase();
function sideBar() {
    const tool = (ic, title, fn) => h('button', { type: 'button', class: 'btn icon', title, 'aria-label': title, onclick: fn }, icon(ic));
    return h('div', { class: 'ubar side' },
        h('button', { type: 'button', class: 'ub-who', title: 'Mon profil', onclick: () => go('profile') },
            S.me.photo ? h('img', { class: 'ub-img', src: S.me.photo, alt: '' }) : h('span', { class: 'avatar' }, initialsOf(S.me.name)),
            h('span', {}, h('b', {}, S.me.name), h('small', {}, S.me.grade || ''))),
        h('div', { class: 'ub-tools' },
            tool('refresh', 'Actualiser', () => { redrawView(); toast('Données actualisées'); }),
            tool('badge', 'Mon profil', () => go('profile')),
            tool('key', 'Mon mot de passe', () => changePassword(false)),
            tool('gear', 'Paramètres', () => go('settings')),
            tool(isDarkTheme() ? 'sun' : 'moon', isDarkTheme() ? 'Mode clair' : 'Mode sombre', () => { setTheme(isDarkTheme() ? 'light' : 'dark'); redrawView(); }),
            tool('lock', 'Verrouiller', lock)));
}

const plainShell = shell;
shell = (...kids) => {
    const list = kids.flat(3).filter(Boolean);
    app.classList.remove('sk', 'u-classic');
    app.parentElement.querySelectorAll(':scope > .u-bottom').forEach((n) => n.remove());
    if (S.view === 'login') return plainShell(...list);
    if (skin === 'classic') {
        app.classList.add('u-classic');
        plainShell(...list);
        const bar = sideBar();
        bar.classList.add('u-bottom');
        app.after(bar);
        return;
    }
    const scroll = S.drawn === S.view ? (app.querySelector('.sk-body') || {}).scrollTop : 0;
    S.drawn = S.view;
    app.classList.add('sk');
    const item = (m) => h('button', { type: 'button', class: `sk-item ${S.view === m.k ? 'on' : ''}`, onclick: () => go(m.k) },
        icon(m.i), h('span', {}, m.l), m.c && counts[m.c] ? h('em', { class: 'u-nb' }, counts[m.c]) : null);
    const body = h('div', { class: 'sk-body' }, list.filter((n) => !n.matches('.tb-head, .tb-me')));
    app.replaceChildren(h('div', { class: 'sk-app' },
        h('aside', { class: 'sk-side persist' },
            h('div', { class: 'sk-city' }, h('img', { src: '../web/logo.png', alt: '' }), h('b', {}, 'PARISLIFE')),
            h('nav', { class: 'sk-nav' }, h('div', { class: 'sk-group' }, 'Applications'),
                item({ k: 'home', l: 'Tableau de bord', i: 'home' }),
                MODULES.filter((m) => !m.chef || S.me.chef).map(item)),
            h('div', { class: 'sk-user' }, sideBar())),
        h('section', { class: 'sk-main' },
            h('header', { class: 'sk-head' },
                h('div', { class: 'tb-rf' }, 'République', h('br'), 'Française', h('i', {}, 'Liberté · Égalité · Fraternité')),
                h('div', { class: 'tb-brand' }, 'Parislife', h('small', {}, 'URSSAF · Préfecture')),
                h('div', { class: 'spacer' }),
                h('span', { class: 'sk-clock', id: 'u-clock' }, clockText()),
                closeButton()),
            body)));
    body.scrollTop = scroll || 0;
};

/* Tableau de bord complet */
const card = (title, ic, view, rows, none) => h('div', { class: 'u-pane u-card' },
    h('div', { class: 'u-card-h' }, h('h3', {}, icon(ic), title), view ? btn('Tout voir', () => go(view)) : null),
    rows.length ? rows : empty(none));

VIEWS.home = async (token) => {
    const get = (n, p) => api(n, p);
    const d = await get('home');
    if (d.error || token !== S.token) return;
    const [bills, plans, controls, news, tasks] = await Promise.all([get('bills'), get('plans'), get('controls'), get('news'), get('items', { type: 'tasks' })]);
    const [me, activity, messages] = await Promise.all([get('profile'), get('activity'), get('items', { type: 'messages' })]);
    if (token !== S.token) return;
    Object.assign(counts, { bills: d.bills, plans: d.plans, controls: d.controls, unread: d.unread });
    const top = (r, n) => A(r.list).slice(0, n);
    shell(head(closeButton()), userBar(d.since),
        skin === 'classic' ? h('div', { class: 'u-grid' }, MODULES.filter((m) => !m.chef || S.me.chef).map((m) => h('button', { type: 'button', class: 'tb-cat', onclick: () => go(m.k) },
            h('div', { class: 'u-pict' }, icon(m.i)), h('div', {}, h('b', {}, m.l), h('span', {}, m.d))))) : null,
        h('div', { class: 'u-kpis' },
            kpi('Impayés', eur(d.due), `${d.bills} facture(s), ${d.debtors} redevable(s)`, 'u-due'),
            kpi("Encaissé aujourd'hui", eur(d.today), `${eur(d.week)} sur 7 jours`, 'u-ok'),
            kpi('Échéanciers actifs', d.plans, `${d.controls} contrôle(s) ouvert(s)`),
            kpi('Agents en service', d.onDuty, 'À cet instant')),
        h('div', { class: 'u-duty u-pane' },
            h('div', {}, h('b', {}, d.since ? `En service depuis ${dateTime(d.since).slice(-5)}` : 'Hors service'), h('div', { class: 'u-muted' }, d.since ? 'Votre temps de service est décompté.' : 'Prenez votre service pour commencer.')),
            btn(d.since ? 'Terminer le service' : 'Prendre le service', () => act('duty', { toggle: true }, () => go('home')), 'primary')),
        h('div', { class: 'u-two' },
            profileCard(me.profile || {}),
            card('Mon activité', 'chart', 'activity', [row('Encaissé sur 7 jours', `${activity.ops || 0} opération(s)`, money(activity.week || 0, 'u-ok')), row('Temps de service sur 7 jours', '', h('b', {}, duration(activity.secs || 0))), row('Contrôles ouverts à mon nom', '', h('b', {}, activity.controls || 0))], ''),
            card('Messagerie', 'desk', 'messages', top(messages, 4).map((x) => row(x.title, [x.agent, x.detail].filter(Boolean).join(' · '))), 'Aucun message.'),
            card('Impayés à traiter', 'file', 'bills', top(bills, 4).map((b) => row(b.name, b.label, money(b.amount, 'u-due'))), 'Aucune facture en attente.'),
            card('Prochains prélèvements', 'calendar', 'plans', top(plans, 4).map((p) => row(p.name, `${p.label} · ${dateTime(p.next_at)}`, money(p.part))), 'Aucun échéancier.'),
            card('Tâches', 'task', 'tasks', top(tasks, 4).map((x) => row(x.title, x.due || x.detail)), 'Rien à faire.'),
            card('Contrôles', 'search', 'controls', top(controls, 4).map((c) => row(c.label, `n°${c.id} · ${c.kind}`, tag(c.state === 'ouvert' ? 'Ouvert' : 'Clos', c.state === 'ouvert' ? 'warn' : 'good'))), 'Aucun contrôle.'),
            card('Notes de service', 'bell', 'news', top(news, 3).map((n) => row(n.title, n.agent, tag(Number(n.mine) ? 'Lue' : 'À lire', Number(n.mine) ? 'good' : 'bad'))), 'Aucune note.')));
};

/* Listes partagées : guichet, tâches, messages… */
const ITEM_VIEWS = {
    desk: { add: 'Nouvelle demande', when: 'Personne concernée', done: 'Traitée', none: 'Aucune demande en attente.' },
    tasks: { add: 'Nouvelle tâche', when: 'Échéance', done: 'Faite', none: 'Aucune tâche.' },
    messages: { add: 'Nouveau message', when: 'Destinataire', done: 'Archiver', none: 'Aucun message.' },
    claims: { add: 'Nouvelle réclamation', when: 'Redevable', done: 'Traitée', none: 'Aucune réclamation.' },
    contacts: { add: 'Nouveau contact', when: 'Numéro ou adresse', done: 'Retirer', none: 'Aucun contact.' },
};
for (const [type, cfg] of Object.entries(ITEM_VIEWS)) {
    VIEWS[type] = async (token) => {
        const r = await api('items', { type });
        if (r.error || token !== S.token) return;
        const add = async () => {
            const v = await form({ title: cfg.add, ok: 'Ajouter', fields: [{ key: 'title', label: 'Objet', max: 80 }, { key: 'due', label: cfg.when, max: 60, required: false }, { key: 'detail', label: 'Détails', type: 'textarea', max: 240, required: false }] });
            if (v) act('itemAdd', { type, ...v }, () => go(type));
        };
        page(type, h('div', { class: 'u-bar' }, btn(cfg.add, add, 'primary')),
            h('div', { class: 'u-pane' }, A(r.list).length ? A(r.list).map((x) => row(x.title, [x.due, x.detail, x.agent].filter(Boolean).join(' · '),
                btn(cfg.done, () => act('itemDone', { id: x.id }, () => go(type)), 'primary'),
                S.me.chef ? btn('Supprimer', async () => { if (await confirmBox('Supprimer', x.title, 'Supprimer', true)) act('itemDelete', { id: x.id }, () => go(type)); }, 'danger') : null)) : empty(cfg.none)));
    };
}

VIEWS.calc = () => {
    const out = h('div', { class: 'u-kpis' });
    const field = (label, value) => h('input', { class: 'u-in', type: 'number', min: 0, value, 'aria-label': label, oninput: () => draw() });
    const mass = field('Masse salariale', 24000), debt = field('Montant dû', 3000), parts = field('Nombre d’échéances', 3);
    const draw = () => {
        const n = Math.min(S.me.maxParts, Math.max(1, Math.floor(Number(parts.value) || 1)));
        const due = Number(debt.value) || 0;
        const late = due * (1 + Number(S.me.penalty || 0) / 100);
        out.replaceChildren(kpi('Cotisation', eur((Number(mass.value) || 0) * S.me.rate / 100), `${S.me.rate} % de la masse salariale`),
            kpi('Après majoration', eur(late), `+ ${S.me.penalty || 0} %`, 'u-due'),
            kpi('Par échéance', eur(Math.ceil(due / n)), `${n} échéance(s), ${S.me.maxParts} au maximum`, 'u-ok'));
    };
    draw();
    page('calc', h('div', { class: 'u-pane u-form' },
        h('label', {}, 'Masse salariale (€)', mass), h('label', {}, 'Montant dû (€)', debt), h('label', {}, 'Nombre d’échéances', parts)), out);
};

VIEWS.guide = () => page('guide', h('div', { class: 'u-pane' }, [
    ['Traiter un impayé', 'Ouvrez « Impayés », puis le dossier de la personne. Proposez un échéancier avant de prélever.'],
    ['Créer un échéancier', 'Depuis la liste des impayés, bouton « Échéancier » : choisissez le nombre d’échéances et l’intervalle.'],
    ['Encaisser une cotisation', 'Dans « Entreprises », vérifiez la masse salariale puis appuyez sur « Encaisser ».'],
    ['Mener un contrôle', 'Ouvrez le contrôle depuis un dossier ou une entreprise, ajoutez vos observations, puis concluez.'],
    ['Informer le service', 'Publiez une note de service. Chaque agent la signe après lecture.'],
].map(([t, d]) => row(t, d))));

VIEWS.settings = () => {
    const rename = async () => {
        const v = await form({ title: "Changer d'identifiant", ok: 'Enregistrer', fields: [{ key: 'login', label: 'Nouvel identifiant', value: S.me.login, max: 24 }, { key: 'password', label: 'Mot de passe actuel', type: 'password', max: 64 }] });
        if (v) act('rename', v, (r) => { S.me.login = r.login; go('settings'); });
    };
    const choice = (label, on, fn) => btn(label, fn, on ? 'primary' : '', { 'aria-pressed': String(on) });
    page('settings', h('div', { class: 'u-pane' },
        h('h3', {}, 'Apparence'),
        row('Thème', 'Partagé avec les autres tablettes', choice('Clair', !isDarkTheme(), () => { setTheme('light'); redrawView(); }), choice('Sombre', isDarkTheme(), () => { setTheme('dark'); redrawView(); })),
        row('Interface', 'Moderne : menu à icônes. Moins moderne : accueil avec grille.', choice('Moins moderne', skin === 'classic', () => setSkin('classic')), choice('Moderne', skin !== 'classic', () => setSkin('secours'))),
        h('h3', {}, 'Compte'),
        row('Identifiant', S.me.login, btn('Modifier', rename)),
        row('Mot de passe', S.me.hasPassword ? 'Défini' : 'Non défini', btn('Changer', () => changePassword(false))),
        row('Session', 'Revenir à l’écran de connexion', btn('Verrouiller', lock))));
};

/* Profil (le même que sur les autres tablettes), annuaire et activité */
const duration = (secs) => `${Math.floor(secs / 3600)} h ${String(Math.floor(secs % 3600 / 60)).padStart(2, '0')}`;
const face = (p, name) => (/^(https:\/\/|data:image\/)/.test(p.photo || '') ? h('img', { src: p.photo, alt: '' }) : h('span', { class: 'avatar' }, initialsOf(name)));
const pline = (label, value) => h('div', { class: 'sk-pline' }, h('small', {}, label), h('span', {}, value || 'Non renseigné'));

async function editProfile(p) {
    const v = await form({ title: 'Modifier mon profil', ok: 'Enregistrer', fields: [
        { key: 'email', label: 'Adresse mail', value: p.email, max: 80, required: false },
        { key: 'address', label: 'Adresse', value: p.address, max: 120, required: false },
        { key: 'bio', label: 'Présentation', type: 'textarea', value: p.bio, max: 300, required: false },
        { key: 'photo', label: 'Photo (lien https)', value: /^https:/.test(p.photo || '') ? p.photo : '', max: 400, required: false }] });
    if (!v) return;
    if (!v.photo) v.photo = p.photo || '';
    act('profileSave', v, (r) => { S.me.photo = r.profile.photo; go(S.view); });
}

const profileCard = (p) => h('div', { class: 'u-pane u-card' },
    h('div', { class: 'u-card-h' }, h('h3', {}, icon('user'), 'Mon profil'), btn('Modifier', () => editProfile(p))),
    h('div', { class: 'u-who' }, face(p, S.me.name), h('div', {}, h('b', {}, S.me.name), h('div', { class: 'u-muted' }, `${S.me.grade} · ${S.me.matricule}`))),
    pline('Téléphone', p.phone), pline('Adresse mail', p.email), pline('Adresse', p.address), pline('Présentation', p.bio));

VIEWS.profile = async (token) => {
    const r = await api('profile');
    if (r.error || token !== S.token) return;
    page('profile', profileCard(r.profile || {}));
};

VIEWS.directory = async (token) => {
    const r = await api('directory');
    if (r.error || token !== S.token) return;
    page('directory', h('div', { class: 'u-pane' }, A(r.list).length ? A(r.list).map((a) => row(a.name, [a.grade, a.phone, a.email].filter(Boolean).join(' · '), tag(a.duty ? 'En service' : 'Absent', a.duty ? 'good' : ''))) : empty('Aucun agent.')));
};

VIEWS.activity = async (token) => {
    const r = await api('activity');
    if (r.error || token !== S.token) return;
    page('activity', h('div', { class: 'u-kpis' }, kpi('Encaissé', eur(r.week), '7 derniers jours', 'u-ok'), kpi('Opérations', r.ops, '7 derniers jours'), kpi('Temps de service', duration(r.secs), '7 derniers jours'), kpi('Contrôles ouverts', r.controls, 'À mon nom')),
        h('div', { class: 'u-pane' }, h('h3', {}, 'Mes dernières actions'), A(r.list).length ? A(r.list).map((x) => row(x.text, `${x.kind} · ${dateTime(x.at)}`)) : empty('Aucune action récente.')));
};

/* Ressources humaines, présentées comme sur les tablettes police */
const KINDS = { rh_warn: ['Avertissement', 'bad'], rh_train: ['Formation', 'good'], rh_note: ['Note', ''] };
const rhF = { q: '', st: '' };

function sheet(title, ...body) {
    if (closeModal) closeModal(null);
    const done = () => { closeModal = null; modalRoot.className = ''; modalRoot.replaceChildren(); };
    closeModal = done;
    modalRoot.replaceChildren(h('form', { onsubmit: (e) => e.preventDefault() }, h('h3', {}, title), body, h('div', { class: 'u-acts' }, btn('Fermer', done))));
    modalRoot.className = 'on';
}
const staffAct = (id, what, extra, after) => act('staffAct', { id, act: what, ...extra }, after || (() => go('rh')));

async function rhHire(grades) {
    const n = await api('nearby');
    if (n.error) return;
    if (!A(n.list).length) return toast('Aucune personne recrutable à proximité.', 'error');
    const v = await form({ title: 'Recruter', ok: 'Recruter', fields: [
        { key: 'target', label: 'Personne à proximité', type: 'select', options: A(n.list).map((x) => [x.id, x.name]) },
        { key: 'grade', label: 'Grade', type: 'select', options: grades.map((g) => [g.grade, g.label]) }] });
    if (v) act('hire', v, () => go('rh'));
}

async function rhMove(m, up, d) {
    const list = A(d.grades).filter((g) => (up ? g.grade > m.level : g.grade < m.level) && (d.boss || g.grade < d.me));
    if (!list.length) return toast('Aucun grade disponible.', 'error');
    const v = await form({ title: up ? 'Promouvoir' : 'Rétrograder', text: m.name, fields: [{ key: 'grade', label: 'Nouveau grade', type: 'select', options: list.map((g) => [g.grade, g.label]) }] });
    if (v) staffAct(m.id, 'grade', v);
}

async function rhStats(m) {
    const r = await api('rhStats', { id: m.id });
    if (r.error) return;
    sheet(`Service de ${m.name}`, h('div', { class: 'rh-stats' }, [['Jour', r.day], ['7 jours', r.week], ['30 jours', r.month], ['Total', r.total]].map(([l, v]) => h('div', {}, h('b', {}, duration(v || 0)), h('span', {}, l)))),
        A(r.sessions).length ? A(r.sessions).map((x) => row(dateTime(x.start_at), x.end_at ? `Fin : ${dateTime(x.end_at)}` : 'En cours')) : empty('Aucun service enregistré.'));
}

async function rhAccount(m) {
    const r = await api('rhAccount', { id: m.id });
    if (r.error) return;
    const again = () => { go('rh'); rhAccount(m); };
    sheet(`Compte de ${m.name}`,
        row('Identifiant', r.login), row('Carte professionnelle', String(r.cardNo || '—')), row('Dernière connexion', r.lastLogin ? dateTime(r.lastLogin) : 'Jamais'),
        row('Accès', r.status === 'suspended' ? 'Suspendu' : 'Actif'),
        m.reset ? row('Demande de mot de passe', m.resetMsg || 'Sans message', btn('Classer', () => { m.reset = false; staffAct(m.id, 'dismiss', {}, again); })) : null,
        m.self ? null : h('div', { class: 'u-bar' },
            btn('Mot de passe provisoire', async () => { const x = await api('staffAct', { id: m.id, act: 'reset' }); if (!x.error) sheet('Mot de passe provisoire', row(m.name, 'À transmettre à l’agent', h('b', {}, x.password))); }),
            btn(r.status === 'suspended' ? 'Réactiver' : 'Suspendre', () => staffAct(m.id, r.status === 'suspended' ? 'restore' : 'suspend', {}, again)),
            btn('Nouvelle carte', () => staffAct(m.id, 'newcard', {}, again)),
            btn('Fermer sa session', () => staffAct(m.id, 'close', {}, again))),
        h('h3', {}, 'Historique'), A(r.history).length ? A(r.history).map((x) => row(x.text, `${x.kind} · ${dateTime(x.at)}`)) : empty('Aucun historique.'));
}

async function rhSalary(m, d) {
    const g = A(d.grades).find((x) => x.grade === m.level);
    if (!g) return;
    if (!d.boss) return sheet('Salaire', row(g.label, m.name, money(g.salary)));
    const v = await form({ title: 'Salaire du grade', text: `${g.label} (tous les agents de ce grade)`, fields: [{ key: 'salary', label: 'Montant (€)', type: 'number', min: 0, value: g.salary }] });
    if (v) act('rhSalary', { grade: g.grade, ...v }, () => go('rh'));
}

async function rhFile(m) {
    const r = await api('rhFile', { id: m.id });
    if (r.error) return;
    const add = async () => {
        const v = await form({ title: 'Ajouter au dossier', text: r.name, ok: 'Ajouter', fields: [
            { key: 'kind', label: 'Type', type: 'select', options: Object.entries(KINDS).map(([k, x]) => [k, x[0]]) },
            { key: 'text', label: 'Détail', type: 'textarea', max: 240 }] });
        if (v) act('rhAdd', { id: m.id, ...v }, () => rhFile(m));
    };
    sheet(`Dossier de ${r.name}`, m.self ? null : h('div', { class: 'u-bar' }, btn('Ajouter au dossier', add, 'primary')),
        A(r.list).length ? A(r.list).map((x) => row(x.text, `${x.agent} · ${dateTime(x.at)}`, tag(...KINDS[x.scope]),
            btn('Supprimer', () => act('rhDelete', { id: x.id }, () => rhFile(m)), 'danger'))) : empty('Dossier vide.'));
}

VIEWS.rh = async (token) => {
    const [d, apply] = await Promise.all([api('rhOverview'), api('items', { type: 'apply' })]);
    if (d.error || token !== S.token) return;
    const all = A(d.list), requests = all.filter((m) => m.reset);
    const rows = h('div', { class: 'rh-rows' });
    const sq = (color, ic, title, fn, disabled) => h('button', { type: 'button', class: `rh-sq ${color}`, title, 'aria-label': title, disabled: !!disabled, onclick: fn }, icon(ic));
    const draw = () => {
        const q = rhF.q.toLowerCase().trim();
        if (rhF.st === 'apply') {
            const list = A(apply.list);
            rows.replaceChildren(...(list.length ? list.map((x) => row(x.title, [x.due, x.detail].filter(Boolean).join(' · '),
                btn('Accepter', () => act('itemDone', { id: x.id }, () => go('rh')), 'primary'),
                btn('Refuser', () => act('itemDelete', { id: x.id }, () => go('rh')), 'danger'))) : [empty('Aucune demande.')]));
            return;
        }
        const list = all.filter((m) => (!q || `${m.name} ${m.matricule} ${m.grade}`.toLowerCase().includes(q)) && (!rhF.st || (rhF.st === 'online' ? m.online : m.suspended)));
        rows.replaceChildren(...(list.length ? list.map((m) => {
            const ok = !m.self && (d.boss || m.level < d.me);
            return h('div', { class: `rh-row${m.suspended ? ' sus' : ''}` }, h('span', { class: 'avatar' }, initialsOf(m.name)),
                h('div', { class: 'rh-id' }, h('b', {}, m.name), h('span', {}, `${m.grade} · ${m.matricule}`)),
                h('div', { class: 'rh-chips' }, m.self ? tag('Vous') : null, m.online ? tag('En ligne', 'good') : null, m.suspended ? tag('Suspendu', 'bad') : null,
                    m.temp ? tag('Mdp provisoire', 'warn') : null, m.reset ? tag('Demande mdp', 'warn') : null, m.warns ? tag(`${m.warns} avert.`, 'bad') : null),
                h('div', { class: 'rh-acts' },
                    sq('c-blue', 'clock', 'Statistiques de service', () => rhStats(m)),
                    sq('c-violet', 'badge', 'Compte et carte', () => rhAccount(m)),
                    sq('c-teal', 'file', 'Salaire', () => rhSalary(m, d)),
                    sq('c-blue', 'book', 'Dossier', () => rhFile(m), !m.self && !ok),
                    sq('c-green', 'up', 'Promouvoir', () => rhMove(m, true, d), !ok),
                    sq('c-orange', 'down', 'Rétrograder', () => rhMove(m, false, d), !ok),
                    sq('c-red', 'x', 'Licencier', async () => { if (await confirmBox('Licencier', `Licencier ${m.name} ?`, 'Licencier', true)) staffAct(m.id, 'fire'); }, !ok)));
        }) : [empty('Aucun agent ne correspond.')]));
    };
    const seg = (k, l) => btn(l, () => { rhF.st = k; go('rh'); }, rhF.st === k ? 'primary' : '');
    draw();
    page('rh', h('div', { class: 'u-split u-rh' },
        h('div', { class: 'u-pane' }, h('h3', {}, 'Effectifs du service'),
            h('input', { class: 'u-in', placeholder: 'Nom, matricule, grade', value: rhF.q, oninput: (e) => { rhF.q = e.target.value; draw(); } }),
            h('div', { class: 'u-bar u-seg' }, seg('', 'Tous'), seg('online', 'En ligne'), seg('suspended', 'Suspendus')),
            h('div', { class: 'rh-stats' }, [['Agents', all.length], ['En ligne', all.filter((m) => m.online).length], ['Suspendus', all.filter((m) => m.suspended).length], ['Demandes', requests.length]].map(([l, n]) => h('div', {}, h('b', {}, n), h('span', {}, l)))),
            h('div', { class: 'u-bar u-seg' }, seg('apply', `Candidatures (${A(apply.list).length})`))),
        h('div', { class: 'u-pane' },
            h('div', { class: 'u-head' }, tag(`${all.length} agent(s)`), h('div', { class: 'u-acts' },
                rhF.st === 'apply' ? btn('Nouvelle candidature', async () => {
                    const v = await form({ title: 'Nouvelle candidature', ok: 'Ajouter', fields: [{ key: 'title', label: 'Nom du candidat', max: 80 }, { key: 'due', label: 'Téléphone', max: 60, required: false }, { key: 'detail', label: 'Motivation', type: 'textarea', max: 240, required: false }] });
                    if (v) act('itemAdd', { type: 'apply', ...v }, () => go('rh'));
                }) : null,
                btn('Recruter', () => rhHire(A(d.grades).filter((g) => d.boss || g.grade < d.me)), 'primary'))),
            requests.length ? h('div', { class: 'rh-alert' }, icon('alert'), h('div', {}, h('b', {}, `${requests.length} demande(s) de mot de passe`), h('small', {}, requests.map((x) => x.name).join(', '))),
                h('button', { type: 'button', class: 'rh-treat', onclick: () => rhAccount(requests[0]) }, 'Traiter')) : null,
            rows)));
};
Object.assign(ICONS, { up: 'M12 19V5M6 11l6-6 6 6', down: 'M12 5v14M6 13l6 6 6-6' });
