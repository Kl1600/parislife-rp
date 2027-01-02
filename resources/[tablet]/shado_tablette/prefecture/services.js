'use strict';
/* Outils Préfecture sur l'accueil, outils de recouvrement regroupés dans leur rubrique. */
Object.assign(ICONS, { car: 'M5 11l2-5h10l2 5M4 11h16v7H4zM7 18v2M17 18v2M7.5 14.5h0M16.5 14.5h0' });

MODULES.unshift(
    { k: 'companyLog', l: 'Journal entreprises', d: 'Argent, recrutements, grades et départs', i: 'list' },
    { k: 'citizens', l: 'Dossiers citoyens', d: 'Identité, permis, véhicules et observations', i: 'users', s: 'pref' },
    { k: 'vehicles', l: 'Cartes grises', d: 'Plaques, titulaires, assurance et oppositions', i: 'car', s: 'pref' });

const URSSAF_KEYS = ['companyLog', 'people', 'bills', 'plans', 'companies', 'controls', 'stats', 'claims', 'calc'];
MODULES.forEach((m) => { if (URSSAF_KEYS.includes(m.k)) { m.s = 'urssaf'; m.sub = true; } });
['messages', 'staff', 'activity'].forEach((k) => { const i = MODULES.findIndex((m) => m.k === k); if (i >= 0) MODULES.splice(i, 1); });
// Même menu resserré que les autres tablettes (le profil reste accessible en bas à gauche).
const HIDDEN = ['profile', 'journal', 'stats', 'claims', 'calc', 'guide', 'contacts', 'tasks'];
const allowed = (m) => !HIDDEN.includes(m.k) && (!m.chef || S.me.chef) && (!m.s || S.me[m.s]);

const tile = (m) => h('button', { type: 'button', class: 'tb-cat', onclick: () => go(m.k) },
    h('div', { class: 'u-pict' }, icon(m.i)), h('div', {}, h('b', {}, m.l), h('span', {}, m.d)),
    m.c && counts[m.c] ? h('i', { class: 'u-count' }, counts[m.c]) : null);
const grid = (sub) => h('div', { class: 'u-grid' }, MODULES.filter((m) => !!m.sub === sub && allowed(m)).map(tile));
const section = (t) => h('h3', { class: 'u-section' }, t);

/* Menu de gauche : outils Préfecture, puis la rubrique de recouvrement, puis les outils communs. */
const baseShell = shell;
shell = (...kids) => {
    const all = MODULES.splice(0);
    MODULES.push(...all.filter(allowed));
    try { baseShell(...kids); } finally { MODULES.splice(0, MODULES.length, ...all); }
    document.querySelectorAll('.tb-brand small').forEach((e) => { e.textContent = 'Préfecture'; });
    const nav = app.querySelector('.sk-nav');
    if (!nav || !S.me.urssaf) return;
    const items = [...nav.querySelectorAll('.sk-item')];
    const labelled = (keys) => items.filter((b) => all.some((m) => keys(m) && b.querySelector('span').textContent === m.l));
    const urssaf = labelled((m) => m.sub);
    const next = labelled((m) => !m.sub && !m.s)[0];
    if (!urssaf.length || !next) return;
    [h('div', { class: 'sk-group' }, 'URSSAF'), ...urssaf, h('div', { class: 'sk-group' }, 'Service')].forEach((n) => nav.insertBefore(n, next));
};

VIEWS.home = async (token) => {
    const [d, p, news, bills] = await Promise.all([api('home'), S.me.pref ? api('prefHome') : {}, api('news'), S.me.urssaf ? api('bills') : { list: [] }]);
    if (d.error || token !== S.token) return;
    Object.assign(counts, { bills: d.bills, plans: d.plans, controls: d.controls, unread: d.unread });
    const top = (r, n) => A(r.list).slice(0, n);
    const classic = skin === 'classic';
    shell(head(closeButton()), userBar(d.since),
        h('div', { class: 'u-duty u-pane' },
            h('b', {}, d.since ? `En service depuis ${dateTime(d.since).slice(-5)}` : 'Hors service'),
            btn(d.since ? 'Terminer le service' : 'Prendre le service', () => act('duty', { toggle: true }, () => go('home')), 'primary')),
        S.me.pref ? h('div', { class: 'u-kpis' },
            kpi('Véhicules immatriculés', p.vehicles || 0, `${p.pound || 0} en fourrière`),
            kpi('Permis sous mesure', p.suspended || 0, 'Retenus, suspendus ou annulés'),
            kpi('Guichet', p.desk || 0, 'Demandes en attente'),
            kpi('Agents en service', d.onDuty, 'À cet instant')) : null,
        classic ? grid(false) : null,
        S.me.urssaf ? [section('URSSAF'),
            h('div', { class: 'u-kpis' },
                kpi('Impayés', eur(d.due), `${d.bills} facture(s), ${d.debtors} redevable(s)`, 'u-due'),
                kpi("Encaissé aujourd'hui", eur(d.today), `${eur(d.week)} sur 7 jours`, 'u-ok'),
                kpi('Échéanciers actifs', d.plans, 'En cours'),
                kpi('Contrôles ouverts', d.controls, 'À traiter')),
            classic ? grid(true) : null] : null,
        h('div', { class: 'u-two' },
            S.me.urssaf ? card('Impayés à traiter', 'file', 'bills', top(bills, 4).map((x) => row(x.name, x.label, money(x.amount, 'u-due'))), 'Aucune facture en attente.') : null,
            card('Notes de service', 'bell', 'news', top(news, 3).map((n) => row(n.title, n.agent, tag(Number(n.mine) ? 'Lue' : 'À lire', Number(n.mine) ? 'good' : 'bad'))), 'Aucune note.')));
};

/* Recherche commune : liste à gauche, fiche à droite. */
function searchView(token, key, placeholder, search, line, open) {
    const list = h('div', {});
    const file = h('section', { class: 'u-pane' }, empty('Lancez une recherche puis sélectionnez un résultat.'));
    let timer = null, seq = 0, fileSeq = 0;
    const load = async (q) => {
        const mine = ++seq;
        const r = await search(q);
        if (r.error || mine !== seq) return;
        list.replaceChildren(...(A(r.list).length ? A(r.list).map((x) => h('button', { type: 'button', class: 'u-row', onclick: () => show(x) }, line(x))) : [empty(q.length < 2 ? 'Personne en ville. Saisissez au moins 2 caractères.' : 'Aucun résultat.')]));
    };
    const show = async (x) => {
        const mine = ++fileSeq;
        S[`sel_${key}`] = x;
        const nodes = await open(x, () => show(x));
        if (nodes && mine === fileSeq && token === S.token) file.replaceChildren(...nodes.flat(3).filter(Boolean));
    };
    const input = h('input', { class: 'u-in', type: 'search', placeholder, value: S[`q_${key}`] || '', 'aria-label': placeholder,
        oninput: (e) => { S[`q_${key}`] = e.target.value.trim(); clearTimeout(timer); timer = setTimeout(() => load(S[`q_${key}`]), 300); } });
    page(key, h('div', { class: 'u-split' }, h('aside', { class: 'u-pane' }, input, list), file));
    load(input.value);
    if (S[`sel_${key}`]) show(S[`sel_${key}`]);
}

const ask = async (opts, name, data, after) => { const v = await form(opts); if (v) act(name, { ...data, ...v }, after); };
const why = { key: 'motif', label: 'Motif', type: 'textarea', max: 300 };

async function citizenFile(x, refresh) {
    const f = await api('citizen', { id: x.id });
    if (f.error) return null;
    const lic = (l) => ({ key: 'license', label: 'Catégorie', type: 'select', options: A(f.licenses).filter((y) => l(y)).map((y) => [y.key, y.label]) });
    const licence = (what, title, keep, extra = []) => {
        const field = lic(keep);
        if (!field.options.length) return toast('Aucune catégorie concernée.', 'error');
        return ask({ title, text: f.name, fields: [field, ...extra, why] }, 'licenseAct', { id: f.id, act: what }, refresh);
    };
    const points = (what, title) => ask({ title, text: f.name, fields: [{ key: 'points', label: 'Points', type: 'number', min: 1, max: f.maxPoints }, why] }, 'licenseAct', { id: f.id, act: what }, refresh);
    return [
        h('div', { class: 'u-head' }, h('div', {}, h('h2', {}, f.name), h('div', { class: 'u-muted' }, [f.birth, f.job].filter(Boolean).join(' · '))), tag(`${f.points} / ${f.maxPoints} points`, f.points > 6 ? 'good' : 'bad')),
        h('div', { class: 'u-bar' },
            btn('Délivrer un permis', () => licence('grant', 'Délivrer un permis', (y) => !y.valid), 'primary'),
            btn('Suspendre', () => licence('suspend', 'Suspendre un permis', (y) => y.valid, [{ key: 'months', label: 'Durée (mois)', type: 'number', min: 1, max: 36, value: 3 }])),
            btn('Restituer', () => licence('restore', 'Restituer un permis', (y) => !y.valid)),
            btn('Retirer des points', () => points('points', 'Retirer des points')),
            btn('Rendre des points', () => points('givePoints', 'Rendre des points')),
            btn('Imprimer le relevé', () => act('prefPrint', { kind: 'permis', id: f.id })),
            btn('Relevé complet', () => act('releveTotal', { id: f.id }))),
        h('h3', {}, 'Identité'),
        row('Situation', [f.job, f.grade].filter(Boolean).join(' · '), tag(f.online ? 'En ville' : 'Absent', f.online ? 'good' : '')),
        row('Sexe et taille', [f.sex === 'f' ? 'Femme' : f.sex === 'm' ? 'Homme' : f.sex, f.height ? `${f.height} cm` : ''].filter(Boolean).join(' · ') || 'Non renseigné'),
        row('Téléphone', f.phone || 'Non renseigné'),
        f.bank === null || f.bank === undefined ? null : row('Compte bancaire', null, money(f.bank, Number(f.bank) < 0 ? 'u-due' : 'u-ok')),
        h('h3', {}, 'Permis'), A(f.licenses).map((l) => row(l.label, null, tag(l.valid ? 'Valide' : 'Non détenu', l.valid ? 'good' : ''))),
        h('h3', {}, 'Historique du permis'), A(f.history).length ? A(f.history).map((e) => row(e.motif || e.kind, `${e.author} · ${dateTime(e.at)}`, tag(e.delta ? `${e.kind} ${e.delta}` : e.kind))) : empty('Aucun.'),
        [
            h('h3', {}, 'Police et justice'),
            f.wanted ? row('Personne inscrite au fichier des recherchés', 'Prévenez la police.', tag('Recherché', 'bad')) : null,
            A(f.casier).length ? A(f.casier).map((c) => row(c.infraction, c.verdict)) : empty('Casier : néant.'),
            h('h3', {}, 'Véhicules'), A(f.vehicles).length ? A(f.vehicles).map((v) => row(vehName(v), v.plate, v.pound ? tag('Fourrière', 'bad') : null, btn('Carte grise', () => { S.sel_vehicles = v; S.q_vehicles = v.plate; go('vehicles'); }))) : empty('Aucun.'),
            h('h3', {}, 'Observations'), A(f.notes).map((n) => row(n.text, `${n.agent} · ${dateTime(n.at)}`)),
            btn('Ajouter une observation', () => ask({ title: 'Observation', fields: [{ key: 'text', label: 'Texte', type: 'textarea' }] }, 'prefNote', { id: f.id }, refresh))],
    ];
}

const vehName = (v) => v.name || 'Véhicule';
const person = (x) => [h('div', {}, x.name, x.phone ? h('small', {}, x.phone) : null), x.online ? tag('En ville', 'good') : null];
const findPeople = (q) => api('citizens', { q });
VIEWS.citizens = (token) => searchView(token, 'citizens', 'Nom ou prénom', findPeople, person, (x, r) => citizenFile(x, r));

async function transfer(v, refresh) {
    const options = await findByName('Nouveau titulaire', 'citizens');
    if (options) ask({ title: 'Confirmer la mutation', text: v.plate, ok: 'Transférer', fields: [{ key: 'owner', label: 'Nouveau titulaire', type: 'select', options }] }, 'vehicleTransfer', { plate: v.plate }, refresh);
}

VIEWS.vehicles = (token) => searchView(token, 'vehicles', 'Plaque', (q) => api('vehicleSearch', { q }),
    (x) => [h('div', {}, x.plate, h('small', {}, x.ownerName)), x.flags ? tag('Opposition', 'bad') : x.pound ? tag('Fourrière', 'warn') : null],
    async (x, refresh) => {
        const v = await api('vehicle', { plate: x.plate });
        if (v.error) return null;
        const i = v.insurance;
        return [
            h('div', { class: 'u-head' }, h('div', {}, h('h2', {}, v.plate), h('div', { class: 'u-muted' }, `${vehName(v)} · Titulaire : ${v.ownerName}`)), v.pound ? tag('En fourrière', 'warn') : null),
            h('div', { class: 'u-bar' },
                btn('Changer de titulaire', () => transfer(v, refresh), 'primary'),
                btn('Assurance', () => ask({ title: 'Assurance', text: v.plate, fields: [{ key: 'insurer', label: 'Assureur', max: 60, value: i ? i.insurer : '' }, { key: 'policy', label: 'N° de contrat', max: 40, required: false, value: i ? i.policy : '' }, { key: 'status', label: 'État', type: 'select', options: [['valide', 'Valide'], ['expiree', 'Expirée'], ['resiliee', 'Résiliée']] }] }, 'vehicleInsurance', { plate: v.plate }, refresh)),
                btn('Faire opposition', () => ask({ title: 'Opposition', text: v.plate, fields: [why] }, 'vehicleOppose', { plate: v.plate }, refresh), 'danger'),
                btn('Imprimer la carte grise', () => act('prefPrint', { kind: 'carte', plate: v.plate }))),
            h('h3', {}, 'Assurance'), i ? row(i.insurer, i.policy, tag(i.status, i.status === 'valide' ? 'good' : 'bad')) : empty('Non renseignée.'),
            h('h3', {}, 'Oppositions'), A(v.opposition).length ? A(v.opposition).map((f) => row(f.motif, `${f.by_name} · ${dateTime(f.at)}`, btn('Lever', () => act('vehicleLift', { id: f.id }, refresh)))) : empty('Aucune.'),
            h('h3', {}, 'Historique'), A(v.history).length ? A(v.history).map((e) => row(e.text, `${e.agent} · ${dateTime(e.at)}`)) : empty('Aucun.'),
        ];
    });

/* Ressources humaines : affectation Préfecture / URSSAF. */
const baseRh = VIEWS.rh;
VIEWS.rh = async (token) => {
    await baseRh(token);
    const r = await api('staff');
    if (r.error || token !== S.token || !S.me.chef) return;
    const host = app.querySelector('.sk-body') || app.querySelector('.tb-wrap');
    host.append(h('div', { class: 'u-pane' }, h('h3', {}, 'Affectation des agents'), A(r.list).filter((m) => !m.me).map((m) =>
        row(m.name, m.gradeLabel, tag(m.service === 'urssaf' ? 'URSSAF' : 'Préfecture'),
            btn(m.service === 'urssaf' ? 'Passer en Préfecture' : 'Passer à l’URSSAF', () => act('staffAct', { id: m.id, act: 'service', service: m.service === 'urssaf' ? 'prefecture' : 'urssaf' }, () => go('rh')))))));
};

/* Pointeuse, comme sur la tablette police. */
let dutyTimer = null, dutyTab = 'me';
const clock = (s) => [Math.floor(s / 3600), Math.floor(s % 3600 / 60), Math.floor(s % 60)].map((n) => String(n).padStart(2, '0')).join(':');
const periods = (x) => h('div', { class: 'u-kpis' }, [['Aujourd’hui', x.day], ['Cette semaine', x.week], ['Ce mois', x.month], ['Total', x.total]].map(([l, v]) => kpi(l, duration(v || 0), '')));
const sessionRows = (list) => (A(list).length ? A(list).map((x) => row(dateTime(x.start), x['end'] ? `Fin : ${dateTime(x['end'])}${x.endedBy ? ` · par ${x.endedBy}` : ''}${x.auto ? ' · automatique' : ''}` : 'En cours', h('b', {}, duration(x.secs)))) : [empty('Aucun service.')]);

async function memberSheet(m) {
    const r = await api('dutyMember', { id: m.id });
    if (!r.error) sheet(`Service de ${m.name}`, periods(r.secs), sessionRows(r.sessions));
}

VIEWS.duty = async (token) => {
    clearInterval(dutyTimer);
    const d = await api('dutyState');
    if (d.error || token !== S.token) return;
    const team = d.canAll && dutyTab === 'team' ? await api('dutyAll') : null;
    if (token !== S.token) return;
    const start = Date.now();
    const live = h('b', { class: 'u-clockbig' }, clock(d.on ? d.at - d.since : 0));
    if (d.on) dutyTimer = setInterval(() => { if (token !== S.token) return clearInterval(dutyTimer); live.textContent = clock(d.at - d.since + (Date.now() - start) / 1000); }, 1000);
    const tab = (k, l) => btn(l, () => { dutyTab = k; go('duty'); }, dutyTab === k ? 'primary' : '');
    page('duty', d.canAll ? h('div', { class: 'u-bar' }, tab('me', 'Mon service'), tab('team', 'Équipe')) : null,
        team ? h('div', { class: 'u-pane' }, A(team.list).length ? A(team.list).map((m) => row(m.name, `${m.grade} · jour ${duration(m.day)} · semaine ${duration(m.week)} · mois ${duration(m.month)}`,
            tag(m.on ? 'En service' : 'Absent', m.on ? 'good' : ''), btn('Détail', () => memberSheet(m)),
            m.on ? btn('Fin de service', async () => { if (await confirmBox('Fin de service', m.name, 'Terminer', true)) act('dutyForce', { id: m.id }, () => go('duty')); }, 'danger') : null)) : empty('Aucun pointage.'))
            : [h('div', { class: 'u-duty u-pane' }, h('div', {}, live, h('div', { class: 'u-muted' }, d.on ? `En service depuis ${dateTime(d.since)}` : 'Hors service')),
                btn(d.on ? 'Fin de service' : 'Prendre mon service', () => act('dutyToggle', {}, () => go('duty')), d.on ? 'danger' : 'primary')),
            periods(d.secs), h('div', { class: 'u-pane' }, h('h3', {}, 'Mes services'), sessionRows(d.sessions))]);
};

/* Photo de profil prise en jeu. */
const shrink = (src) => new Promise((done) => {
    const img = new Image();
    img.onload = () => {
        const c = document.createElement('canvas'), w = 400, hh = 500, r = Math.max(w / img.width, hh / img.height);
        c.width = w; c.height = hh;
        c.getContext('2d').drawImage(img, (w - img.width * r) / 2, (hh - img.height * r) / 2, img.width * r, img.height * r);
        done(c.toDataURL('image/jpeg', 0.8));
    };
    img.onerror = () => done('');
    img.src = src;
});

async function takeProfilePhoto() {
    let r;
    try { r = await (await fetch(`https://${RES}/takePhoto`, { method: 'POST', body: '{}' })).json(); } catch (e) { r = { error: 'La photo en jeu fonctionne uniquement dans FiveM.' }; }
    if (r.error) return toast(r.error, 'error');
    if (!r.image) return;
    const photo = await shrink(r.image);
    const cur = await api('profile');
    if (cur.error || !photo) return;
    act('profileSave', { ...cur.profile, photo }, (x) => { S.me.photo = x.profile.photo; go(S.view); });
}

const baseProfile = VIEWS.profile;
VIEWS.profile = async (token) => {
    await baseProfile(token);
    if (token !== S.token) return;
    const card = app.querySelector('.u-card');
    if (card) card.append(btn('Prendre une photo en jeu', takeProfilePhoto, 'primary'));
};

const LOG_KINDS = { entree: ['Entrée', 'good'], sortie: ['Sortie', 'bad'], recrutement: ['Recrutement', 'good'], promotion: ['Promotion', 'good'], retrogradation: ['Rétrogradation', 'warn'], depart: ['Départ', 'bad'] };
const logF = { job: '', kind: '' };
VIEWS.companyLog = async (token) => {
    const r = await api('companyLog', logF);
    if (r.error || token !== S.token) return;
    const select = (key, label, options) => {
        const el = h('select', { class: 'u-in', 'aria-label': label, onchange: (e) => { logF[key] = e.target.value; go('companyLog'); } }, options.map((o) => h('option', { value: o[0] }, o[1])));
        el.value = logF[key];
        return el;
    };
    page('companyLog', h('div', { class: 'u-bar' },
        select('job', 'Entreprise', [['', 'Toutes les entreprises'], ...A(r.companies).map((c) => [c.job, c.label])]),
        select('kind', 'Type', [['', 'Tout'], ['argent', 'Argent'], ['personnel', 'Personnel']]),
        btn('Actualiser', () => go('companyLog'))),
        h('div', { class: 'u-pane' }, A(r.list).length ? A(r.list).map((x) => row(x.company, `${x.text} · ${dateTime(x.at)}`, tag(...(LOG_KINDS[x.kind] || [x.kind])))) : empty('Aucune entrée pour le moment.')));
};
