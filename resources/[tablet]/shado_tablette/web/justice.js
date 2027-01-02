'use strict';

const Justice = (() => {
    const JS = {
        module: 'pv',
        list: [],
        dossier: null,
        filters: { q: '', status: '', view: '', mine: false },
        audiences: [],
        aScope: 'upcoming',
        aSel: null,
        aDossier: null,
        casier: { nom: '', prenom: '', naissance: '', results: null, sel: null, searched: false, meta: {} },
    };

    const info = () => S.justice || {};
    const conf = () => info().conf || {};
    const role = () => info().role;
    const can = (a) => !!(JS.dossier && (JS.dossier.actions || []).includes(a));
    const isJustice = () => ['parquet', 'siege', 'greffier'].includes(role());
    const isMag = () => role() === 'parquet' || role() === 'siege';
    const nowTs = () => Math.floor(Date.now() / 1000);

    const ST = {
        enquete: 'Enquête',
        parquet: 'Parquet',
        instruction: 'Instruction',
        audience: 'Audience',
        juge: 'Jugé',
        classe: 'Classé',
    };
    const STEPS = [['enquete', 'Enquête'], ['parquet', 'Parquet'], ['instruction', 'Instruction'], ['audience', 'Audience'], ['juge', 'Jugement']];

    const ROLE_CHIP = { opj: 'Enquêteur', parquet: 'Parquet', siege: 'Siège', greffier: 'Greffe', avocat: 'Barreau' };

    const EV = {
        create: ['folder', 'info'], pv_link: ['link', 'info'], edit: ['pen', 'info'], note: ['message', 'info'],
        observation: ['scale', 'blue'], conclusions: ['scale', 'blue'], liberty: ['flag', 'violet'], interview: ['users', 'info'],
        requisitions: ['gavel', 'warn'], ordonnance: ['gavel', 'violet'], gav_start: ['handcuffs', 'danger'],
        gav_prolong_req: ['clock', 'warn'], gav_prolong: ['clock', 'warn'], gav_end: ['handcuffs', 'ok'],
        rights: ['shield', 'info'], lawyer_request: ['briefcase', 'warn'], lawyer_designate: ['briefcase', 'info'],
        lawyer_accept: ['briefcase', 'ok'], lawyer_decline: ['briefcase', 'grey'], transmit: ['send', 'warn'],
        take: ['user-check', 'info'], decision: ['gavel', 'violet'], audience: ['calendar', 'blue'],
        jugement: ['gavel', 'ok'], mandat: ['badge', 'danger'], defense: ['eye', 'info'], reopen: ['undo', 'warn'], notify: ['bell', 'warn'],
    };

    const VIS = { private: ['Privé', 'eye-off'], justice: ['Interne justice', 'lock'], police: ['Confidentiel', 'shield'] };

    const pad = (n) => String(n).padStart(2, '0');
    const dateFR = (ts) => { const d = new Date(ts * 1000); return `${pad(d.getDate())}/${pad(d.getMonth() + 1)}/${d.getFullYear()}`; };
    const timeFR = (ts) => { const d = new Date(ts * 1000); return `${pad(d.getHours())}:${pad(d.getMinutes())}`; };
    const dtFR = (ts) => `${dateFR(ts)} à ${timeFR(ts)}`;
    const DAYS = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'];
    const cap = (s) => s.charAt(0).toUpperCase() + s.slice(1);
    const dayLabel = (ts) => { const d = new Date(ts * 1000); return `${cap(DAYS[d.getDay()])} ${d.getDate()} ${MONTHS[d.getMonth()]}`; };
    const dayKey = (ts) => { const d = new Date(ts * 1000); return `${d.getFullYear()}-${d.getMonth()}-${d.getDate()}`; };
    function ago(ts) {
        const s = nowTs() - ts;
        if (s < 60) return "à l'instant";
        if (s < 3600) return `il y a ${Math.floor(s / 60)} min`;
        if (s < 86400) return `il y a ${Math.floor(s / 3600)} h`;
        if (s < 7 * 86400) return `il y a ${Math.floor(s / 86400)} j`;
        return dateFR(ts);
    }
    const hms = (sec) => { sec = Math.max(0, sec); return `${pad(Math.floor(sec / 3600))}:${pad(Math.floor((sec % 3600) / 60))}:${pad(sec % 60)}`; };
    const short = (sec) => {
        if (sec <= 0) return 'Échue';
        const hh = Math.floor(sec / 3600), mm = Math.floor((sec % 3600) / 60);
        return hh ? `${hh} h ${pad(mm)}` : `${mm} min`;
    };
    function defaultDT(days = 1, hour = 9) {
        const d = new Date(Date.now() + days * 86400000);
        d.setHours(hour, 0, 0, 0);
        return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
    }
    const toTs = (v) => Math.floor(new Date(v).getTime() / 1000);

    const nameOf = (p) => [p && p.prenom, p && (p.nom || '').toUpperCase()].filter(Boolean).join(' ') || 'Non identifié';
    const orgName = (key) => ((S.config.orgs || {})[key] || {}).label || key || '';
    const labelIn = (list, key) => ((list || []).find((x) => x.key === key) || {}).label || key;

    const chip = (text, cls = '', ic = null) => h('span', { class: `chip ${cls}` }, ic && icon(ic), text);
    const stBadge = (st) => h('span', { class: `badge st-${st}` }, ST[st] || st);
    const avatar = (name, cls = '') => h('div', { class: `avatar ${cls}` }, initials(name));

    function emptyState(ic, title, text, cta) {
        return h('div', { class: 'jempty' },
            h('div', { class: 'jempty-ic' }, icon(ic)),
            h('h3', {}, title),
            text && h('p', {}, text),
            cta,
            h('div', { class: 'jtips' }, [['user', 'Vérifier l’identité', 'Contrôlez le nom et la date de naissance avant d’enregistrer.'],
                ['clock', 'Noter l’heure et le lieu', 'Des repères précis évitent de reprendre la saisie.'],
                ['eye', 'Relire avant de valider', 'Vérifiez les faits et l’orthographe avant de clôturer.']]
                .map(([i, t, d]) => h('div', { class: 'jtip' }, icon(i), h('b', {}, t), h('small', {}, d)))));
    }

    function card(title, ic, body, actions, cls = '') {
        return h('section', { class: `card ${cls}` },
            h('header', { class: 'card-h' },
                h('div', { class: 'card-t' }, ic && icon(ic), title),
                actions && h('div', { class: 'card-a' }, actions)),
            body);
    }

    const miniBtn = (label, ic, fn, cls = '') => h('button', {
        class: `btn sm ${cls}`, onclick: () => run(fn), title: label,
    }, ic && icon(ic), label);

    function tick() {
        const t = nowTs();
        document.querySelectorAll('[data-cd]').forEach((el) => {
            const end = Number(el.dataset.cd);
            const start = Number(el.dataset.start || 0);
            const left = end - t;
            const mode = el.dataset.fmt;
            if (mode === 'short') el.textContent = left <= 0 ? 'GAV échue' : `GAV ${short(left)}`;
            else el.textContent = left <= 0 ? `Échue depuis ${short(-left).replace('Échue', '0 min')}` : hms(left);
            const state = left <= 0 ? 'late' : left <= 3600 ? 'warn' : 'ok';
            el.classList.remove('late', 'warn', 'ok');
            el.classList.add(state);
            if (el.dataset.bar && start) {
                const bar = document.getElementById(el.dataset.bar);
                if (bar) {
                    bar.style.width = `${Math.min(100, Math.max(0, ((t - start) / (end - start)) * 100))}%`;
                    bar.className = `bar-fill ${state}`;
                }
                const gt = el.closest('.gav-timer');
                if (gt) { const pc = Math.min(100, Math.max(0, ((t - start) / (end - start)) * 100)); gt.style.setProperty('--p', `${pc * 3.6}deg`); gt.dataset.st = state; const b = gt.querySelector('.gt-ring b'); if (b) b.textContent = `${Math.round(pc)}%`; }
            }
        });
    }
    setInterval(tick, 1000);

    function formDialog({ title, sub, icon: ic, fields, okLabel = 'Valider', okIcon = 'check', tone, wide, intro }) {
        return dialog((finish) => {
            const inputs = {};
            const grid = h('div', { class: 'form-grid' });
            for (const f of fields) {
                if (f.section) { grid.append(h('div', { class: 'section-title' }, h('span', {}, f.section))); continue; }
                if (f.warning) { grid.append(h('div', { class: 'form-warning' }, f.warning)); continue; }
                let el;
                const common = { placeholder: f.placeholder || '', maxlength: f.max || null };
                if (f.type === 'textarea') el = h('textarea', { rows: f.rows || 4, ...common }, f.value || '');
                else if (f.type === 'select') {
                    el = h('select', {}, (f.options || []).map((o) => {
                        const [v, l] = Array.isArray(o) ? o : [o, o];
                        return h('option', { value: v, selected: v === f.value }, l);
                    }));
                } else if (f.type === 'check') el = h('input', { type: 'checkbox', checked: !!f.value });
                else if (f.type === 'datetime') el = h('input', { type: 'datetime-local', value: f.value || defaultDT() });
                else if (f.type === 'number') el = h('input', { type: 'number', value: f.value ?? '', min: f.min, max: f.max, step: f.step || 1 });
                else el = h('input', { type: f.type === 'password' ? 'password' : 'text', value: f.value || '', ...(f.type === 'password' ? { autocomplete: 'new-password' } : {}), ...common });
                if (f.readonly) el.disabled = true;
                const box = f.type === 'check'
                    ? h('div', { class: `field fcheck c${f.span || 6}` }, h('label', { class: 'chk' }, el, h('span', {}, f.label)), f.hint && h('div', { class: 'hint' }, f.hint))
                    : h('div', { class: `field c${f.span || 6}` },
                        h('label', {}, f.label, f.required && h('span', { class: 'req' }, ' *')), el,
                        f.hint && h('div', { class: 'hint' }, f.hint));
                inputs[f.key] = { el, f, box };
                grid.append(box);
            }
            const rawVal = ({ el, f }) => (f.type === 'check' ? el.checked : el.value);
            const syncFields = () => {
                for (const { f, box } of Object.values(inputs)) {
                    if (!f.showWhen) continue;
                    const src = inputs[f.showWhen.key];
                    box.classList.toggle('hidden', !src || src.box.classList.contains('hidden') || rawVal(src) !== f.showWhen.value);
                }
            };
            const fx = {
                get: (k) => (inputs[k] ? rawVal(inputs[k]) : undefined),
                set: (k, v) => {
                    const it = inputs[k];
                    if (!it) return;
                    if (it.f.type === 'check') it.el.checked = !!v; else it.el.value = v == null ? '' : v;
                    syncFields();
                },
            };
            for (const it of Object.values(inputs)) {
                it.el.addEventListener('change', () => { syncFields(); if (it.f.onChange) it.f.onChange(rawVal(it), fx); });
            }
            syncFields();
            const worth = fields.some((f) => f.type === 'textarea') || fields.filter((f) => f.key && !f.readonly).length >= 4;
            let dkey = null;
            if (worth && !fields.some((f) => f.type === 'password')) {
                const sig = `${title}|${fields.map((f) => (f.key ? `${f.key}:${f.type === 'datetime' ? '' : (f.value ?? '')}` : '')).join(';')}`;
                let hh = 5381; for (let i = 0; i < sig.length; i++) hh = ((hh << 5) + hh + sig.charCodeAt(i)) | 0;
                dkey = `shado_draft:${(hh >>> 0).toString(36)}`;
            }
            const snap = () => { const o = {}; for (const [k, it] of Object.entries(inputs)) if (!it.f.readonly) o[k] = rawVal(it); return o; };
            const initial = snap();
            let banner = null;
            const draftRead = () => { try { const r = JSON.parse(localStorage.getItem(dkey) || 'null'); return r && Date.now() - r.t < 86400000 ? r : null; } catch (e) { return null; } };
            const draftClear = () => { try { localStorage.removeItem(dkey); } catch (e) { } };
            if (dkey) {
                const d = draftRead();
                if (d && d.v && Object.keys(d.v).some((k) => inputs[k] && d.v[k] !== initial[k])) {
                    for (const [k, v] of Object.entries(d.v)) if (inputs[k] && !inputs[k].f.readonly) fx.set(k, v);
                    banner = h('div', { class: 'draft-note' }, icon('clock'), h('span', {}, `Brouillon restauré — saisie du ${dateFR(Math.floor(d.t / 1000))} à ${timeFR(Math.floor(d.t / 1000))}.`),
                        h('button', { type: 'button', class: 'btn sm ghost', onclick: () => { for (const [k, v] of Object.entries(initial)) fx.set(k, v); draftClear(); banner.remove(); } }, 'Effacer'));
                }
                let tm = null;
                const keep = () => {
                    clearTimeout(tm);
                    tm = setTimeout(() => {
                        const cur = snap();
                        try {
                            if (Object.keys(cur).some((k) => cur[k] !== initial[k])) localStorage.setItem(dkey, JSON.stringify({ t: Date.now(), v: cur }));
                            else localStorage.removeItem(dkey);
                        } catch (e) { }
                    }, 400);
                };
                grid.addEventListener('input', keep);
                grid.addEventListener('change', keep);
            }
            const submit = () => {
                const values = {};
                for (const [key, { el, f, box }] of Object.entries(inputs)) {
                    if (box.classList.contains('hidden')) continue;
                    let v = f.type === 'check' ? el.checked : el.value;
                    if (f.type === 'number') v = el.value === '' ? null : Number(el.value);
                    if (f.type === 'datetime') v = toTs(el.value);
                    if (f.required && (v === '' || v == null || Number.isNaN(v))) {
                        toast(`« ${f.label} » est obligatoire.`, 'error');
                        el.focus();
                        return;
                    }
                    values[key] = v;
                }
                if (dkey) window.__draftPending = dkey;
                finish(values);
            };
            return {
                title, sub, icon: ic, tone, wide,
                body: [banner, intro && h('div', { class: 'intro' }, intro), grid],
                foot: [
                    button('Annuler', 'ghost', () => finish(null)),
                    button([icon(okIcon), okLabel], tone === 'danger' ? 'solid-danger' : 'primary', submit),
                ],
            };
        });
    }

    const personFields = (p = {}, prefix = 'p_') => [
        { key: `${prefix}civilite`, label: 'Civilité', type: 'select', options: [['M.', 'Monsieur'], ['Mme', 'Madame']], value: p.civilite || 'M.', span: 2 },
        { key: `${prefix}nom`, label: 'Nom', value: p.nom || '', span: 2, max: 60 },
        { key: `${prefix}prenom`, label: 'Prénom', value: p.prenom || '', span: 2, max: 60 },
        { key: `${prefix}naissance`, label: 'Date de naissance', value: p.naissance || '', placeholder: 'JJ/MM/AAAA', span: 2, max: 20 },
        { key: `${prefix}lieu_naissance`, label: 'Lieu de naissance', value: p.lieu_naissance || '', span: 2, max: 80 },
        { key: `${prefix}nationalite`, label: 'Nationalité', value: p.nationalite || 'française', span: 2, max: 40 },
        { key: `${prefix}adresse`, label: 'Adresse', value: p.adresse || '', span: 4, max: 160 },
        { key: `${prefix}telephone`, label: 'Téléphone', value: p.telephone || '', span: 2, max: 30 },
    ];
    const pickPerson = (v, prefix = 'p_') => {
        const out = {};
        for (const k of ['civilite', 'nom', 'prenom', 'naissance', 'lieu_naissance', 'nationalite', 'adresse', 'telephone']) out[k] = v[prefix + k] || '';
        out.profession = '';
        return out;
    };

    const fmtDur = (s) => { const h = Math.floor(s / 3600); const m = Math.floor((s % 3600) / 60); return h === 0 ? `${m} min` : (m === 0 ? `${h} h` : `${h} h ${String(m).padStart(2, '0')}`); };
    const durOptions = (list, def) => ((list && list.length) ? list : [def]).map((x) => [String(x), fmtDur(x)]);

    const hearingFields = () => [
        { key: 'kind', label: "Type d'audience", type: 'select', options: (conf().hearings || []).map((x) => [x.key, x.label]), span: 3 },
        { key: 'startsAt', label: 'Date et heure', type: 'datetime', value: defaultDT(3, 9), span: 3, required: true },
        { key: 'room', label: 'Salle', value: 'Salle 1 — Tribunal judiciaire', span: 6, max: 80 },
    ];

    const MODS = [
        { k: 'pv', l: 'PV', i: 'file' },
        { k: 'dossiers', l: 'Dossiers', i: 'folder' },
        { k: 'audiences', l: 'Audiences', i: 'calendar' },
        { k: 'plaintes', l: 'Plaintes', i: 'message' },
        { k: 'rapports', l: 'Rapports', i: 'file' },
        { k: 'casier', l: 'Casier', i: 'scale', t: 'Casier judiciaire' },
        { k: 'permis', l: 'Permis', i: 'badge', t: 'Permis de conduire' },
        { k: 'siv', l: 'SIV', i: 'car', t: "Système d'immatriculation des véhicules" },
        { k: 'cabinet', l: 'Cabinet', i: 'briefcase', t: "Cabinet d'avocat" },
        { k: 'cic', l: 'Opérations', i: 'users', t: 'Centre opérationnel' },
        { k: 'rh', l: 'RH', i: 'users', t: 'Ressources humaines' },
        { k: 'habil', l: 'Habilitations', i: 'badge', t: 'Habilitations et recrutement' },
        { k: 'mega', l: 'Mégaphone', i: 'bell', t: 'Messages vocaux' },
        { k: 'journal', l: 'Main courante', i: 'file', t: 'Main courante' },
        { k: 'fiche', l: 'Fichier', i: 'user-search', t: 'Casier & fichier des personnes' },
        { k: 'fpr', l: 'FPR', i: 'flag', t: 'Fichier des personnes recherchées' },
        { k: 'amendes', l: 'Amendes', i: 'scale', t: 'Suivi des amendes' },
        { k: 'training', l: 'Formations', i: 'badge', t: 'Formations et habilitations' },
        { k: 'stats', l: 'Statistiques', i: 'chart', t: 'Statistiques de service' },
        { k: 'consult', l: 'Consultations', i: 'shield', t: 'Journal de consultation' },
        { k: 'pointeuse', l: 'Service', i: 'clock', t: 'Pointeuse de service' },
        { k: 'cellule', l: 'Cellules', i: 'lock', t: 'Gestion des cellules' },
        { k: 'transfert', l: 'Transferts', i: 'send', t: 'Transfèrement de détenus' },
        { k: 'cj', l: 'Contrôle jud.', i: 'calendar', t: 'Contrôle judiciaire et pointage' },
        { k: 'arme', l: 'Armes', i: 'shield', t: 'Registre des armes' },
        { k: 'lien', l: 'Liens', i: 'link', t: 'Liens d\'enquête' },
        { k: 'renseignement', l: 'Renseign.', i: 'eye', t: 'Notes de renseignement' },
        { k: 'requisition', l: 'Réquis.', i: 'scale', t: 'Réquisitions' },
        { k: 'objet', l: 'Objets', i: 'archive', t: 'Objets trouvés et perdus' },
        { k: 'constat', l: 'Constats', i: 'car', t: 'Constats d\'accident' },
        { k: 'scelle', l: 'Scellés', i: 'archive', t: 'Scellés et chaîne de garde' },
        { k: 'mandat', l: 'Mandats', i: 'gavel', t: 'Mandats' },
        { k: 'note', l: 'Notes', i: 'message', t: 'Notes de service' },
        { k: 'inspection', l: 'Inspection', i: 'eye-off', t: 'Inspection interne' },
        { k: 'heat', l: 'Carte', i: 'flag', t: 'Carte de chaleur' },
    ];
    const EXT = {};
    const hasPv = () => !['parquet', 'siege', 'greffier', 'avocat'].includes(role());

    function renderNav() {
        const nav = $('#modnav');
        const allowed = info().modules || [];
        const items = MODS.filter((m) => ((m.k === 'pv' && hasPv()) || allowed.includes(m.k)) && (!JS.cat || JS.cat.includes(m.k)));
        nav.classList.toggle('hidden', items.length < 2);
        nav.classList.toggle('dense', items.length >= 5);
        nav.style.setProperty('--n', items.length);
        nav.replaceChildren(...items.map((m) => h('button', {
            class: `mod${JS.module === m.k ? ' on' : ''}`, title: m.t || m.l, onclick: () => run(() => setModule(m.k)),
        }, icon(m.i), h('span', {}, m.l))));
    }

    function applyModuleLayout() {
        const pv = JS.module === 'pv';
        $('#side-pv').classList.toggle('hidden', !pv);
        $('#side-j').classList.toggle('hidden', pv);
        $('#toolbar').classList.toggle('hidden', !pv);
        $('#sheet-scroll').classList.toggle('hidden', !pv);
        $('#jws').classList.toggle('hidden', pv);
        $('#app').classList.toggle('show-ws', pv ? !!S.current : false);
        renderNav();
        if (pv) {
            renderSheet();
            renderToolbar();
        }
    }

    async function setModule(m) {
        if (m === JS.module) return;
        if (JS.module === 'pv' && !(await discardOk())) return;
        JS.module = m;
        applyModuleLayout();
        if (m === 'dossiers') { renderDossierSide(); await loadDossiers(); renderDossier(); }
        else if (m === 'audiences') { renderAudienceSide(); await loadAudiences(); }
        else if (m === 'casier') { renderCasierSide(); renderCasierDoc(); }
        else if (EXT[m]) { await EXT[m].enter(); }
        else if (m === 'pointeuse') { DU.view = 'me'; DU.sel = null; DU.member = null; DU.all = null; DU.state = null; renderDutySide(); startDutyTimer(); await loadDuty(); }
    }

    function decorateHeader() {
        const r = role();
        if (!r || r === 'opj') return;
        const chipEl = $('#archive-org');
        chipEl.textContent = ROLE_CHIP[r] || '';
        chipEl.title = info().label || '';
        $('#archive-role').textContent = info().label || '';
    }

    const setShowWs = (v) => $('#app').classList.toggle('show-ws', !!v);

    function viewOptions() {
        const r = role();
        if (r === 'avocat') return [['', 'Mes dossiers'], ['requests', "Demandes d'avocat"]];
        if (r === 'parquet') return [['', 'Tous'], ['todo', 'À traiter'], ['gav', 'GAV']];
        if (r === 'siege') return [['', 'Tous'], ['todo', 'À juger'], ['gav', 'GAV']];
        if (r === 'greffier') return [['', 'Tous'], ['todo', 'À planifier']];
        return [['', 'Tous'], ['todo', 'En enquête'], ['gav', 'GAV']];
    }

    function renderDossierSide() {
        const side = $('#side-j');
        const views = viewOptions();
        const seg = h('div', { class: 'seg', style: `grid-template-columns:repeat(${views.length},1fr)` },
            views.map(([v, l]) => h('button', {
                type: 'button', class: JS.filters.view === v ? 'on' : '',
                onclick: (e) => {
                    JS.filters.view = v;
                    seg.querySelectorAll('button').forEach((b) => b.classList.toggle('on', b === e.currentTarget));
                    loadDossiers();
                },
            }, l)));

        const search = h('input', { type: 'text', placeholder: 'N°, nom, intitulé', maxlength: 80, value: JS.filters.q, autocomplete: 'off' });
        let timer;
        search.addEventListener('input', () => {
            clearTimeout(timer);
            timer = setTimeout(() => { JS.filters.q = search.value; loadDossiers(); }, 250);
        });

        const statusSel = h('select', {}, [['', 'Tous les statuts'], ...Object.entries(ST)].map(([v, l]) => h('option', { value: v, selected: v === JS.filters.status }, l)));
        statusSel.addEventListener('change', () => { JS.filters.status = statusSel.value; loadDossiers(); });

        const mine = h('input', { type: 'checkbox', checked: JS.filters.mine });
        mine.addEventListener('change', () => { JS.filters.mine = mine.checked; loadDossiers(); });

        side.replaceChildren(
            h('div', { class: 'side-title' },
                h('div', { class: 'side-h' }, 'Dossiers de procédure'),
                h('div', { class: 'side-sub' }, conf().tribunal || '')),
            h('div', { class: 'archive-filters' },
                h('label', { class: 'search' }, icon('search'), search),
                seg,
                h('div', { class: 'row' },
                    h('div', { class: 'select-wrap' }, statusSel),
                    h('label', { class: 'switch', title: 'Dossiers dont je suis acteur' }, mine, h('span', { class: 'track' }, h('span', { class: 'thumb' })), h('span', { class: 'switch-lbl' }, 'Les miens')))),
            ...(info().canCreate ? [button([icon('plus'), 'Nouveau dossier'], 'primary block', () => run(newDossier))] : []),
            h('div', { class: 'list-head' }, h('span', {}, 'Dossiers'), h('span', { class: 'count', id: 'jcount' }, '0')),
            h('div', { class: 'archive-list', id: 'jlist' }));
    }

    async function loadDossiers() {
        const res = await api('j_list', JS.filters);
        if (!res.list) return;
        JS.list = res.list;
        renderDossierList();
    }

    function renderDossierList() {
        const box = $('#jlist');
        if (!box) return;
        $('#jcount').textContent = JS.list.length;
        if (!JS.list.length) {
            box.replaceChildren(h('div', { class: 'list-empty' },
                JS.filters.view === 'requests' ? "Aucune demande d'avocat en attente." : 'Aucun dossier ne correspond.',
                h('br'), 'Modifiez les filtres ou patientez.'));
            return;
        }
        box.replaceChildren(...JS.list.map((d, i) => {
            const gavOn = d.gav && d.gav.status === 'active';
            return h('div', {
                class: `item jitem st-${d.status}${JS.dossier && JS.dossier.id === d.id ? ' active' : ''}`,
                style: `animation-delay:${Math.min(i, 12) * 18}ms`,
                onclick: () => run(() => selectDossier(d.id)),
            },
                h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, d.number), stBadge(d.status)),
                h('div', { class: 'item-type' }, d.title),
                h('div', { class: 'item-sub' }, nameOf(d.suspect), d.infractions ? ` · ${d.infractions}` : ''),
                h('div', { class: 'item-chips' },
                    gavOn && h('span', { class: 'chip gav', 'data-cd': d.gav.endsAt, 'data-start': d.gav.startedAt, 'data-fmt': 'short' }, 'GAV'),
                    d.lawyerRequest && chip('Avocat demandé', 'warn', 'briefcase'),
                    d.pvCount ? chip(`${d.pvCount} PV`, '', 'file') : null,
                    d.lawyerCount ? chip('Défense', 'ok', 'briefcase') : null,
                    d.nextAudience ? chip(dateFR(d.nextAudience), 'blue', 'calendar') : null),
                h('div', { class: 'item-meta' }, `${orgName(d.org)} · ${ago(d.updatedAt)}`));
        }));
        tick();
    }

    async function selectDossier(id) {
        const res = await api('j_get', { id });
        if (!res.dossier) return;
        JS.dossier = res.dossier;
        renderDossierList();
        renderDossier();
        setShowWs(true);
        $('#jscroll').scrollTop = 0;
    }

    async function reloadDossier() {
        if (!JS.dossier) return;
        const id = JS.dossier.id;
        const res = await post('request', { name: 'j_get', payload: { id } });
        if (res && res.dossier && JS.dossier && JS.dossier.id === id) JS.dossier = res.dossier;
        else if (res && res.error) JS.dossier = null;
        if (JS.aDossier && JS.aDossier.id === id) JS.aDossier = JS.dossier && JS.dossier.id === id ? JS.dossier : null;
        if (JS.module === 'audiences') renderAudienceDetail();
        if (JS.module === 'dossiers') {
            const list = await post('request', { name: 'j_list', payload: JS.filters });
            if (list && list.list) JS.list = list.list;
            renderDossierList();
            renderDossier();
        }
    }

    async function act(name, payload, okMsg) {
        const res = await api(name, { id: JS.dossier.id, ...payload });
        if (res.error) return false;
        if (okMsg) toast(okMsg, 'success');
        await reloadDossier();
        return true;
    }

    function pipeline(d) {
        const idx = STEPS.findIndex(([k]) => k === d.status);
        const skipped = (k) => k === 'instruction' && idx > 2 && !(d.events || []).some((e) => /information judiciaire/i.test(e.text || ''));
        const closed = d.status === 'classe';
        return h('div', { class: `pipe${closed ? ' is-closed' : ''}` }, STEPS.map(([k, l], i) => {
            const done = !closed && (i < idx || (d.status === 'juge' && i <= idx));
            const cur = !closed && i === idx && d.status !== 'juge';
            return h('div', { class: `pstep${done ? ' done' : ''}${cur ? ' cur' : ''}${skipped(k) ? ' skip' : ''}` },
                h('div', { class: 'pdot' }, done ? icon('check') : String(i + 1)),
                h('div', { class: 'plabel' }, l));
        }));
    }

    function heroCard(d) {
        const lawyers = (d.lawyers || []).filter((l) => l.status === 'accepted').map((l) => `Me ${l.name}`);
        const parties = [
            ['Enquêteur', d.createdBy, 'user'],
            ['Parquet', d.parquet || 'Non affecté', 'scale'],
            ["Juge d'instruction / siège", d.juge || '—', 'gavel'],
            ['Défense', lawyers.length ? lawyers.join(', ') : d.lawyerRequest ? 'Avocat demandé' : '—', 'briefcase'],
        ];
        const s = d.suspect || {};
        return h('section', { class: 'card hero' },
            h('div', { class: 'hero-top' },
                h('div', { class: 'hero-main' },
                    h('div', { class: 'hero-no' }, d.number, ' · ', orgName(d.org)),
                    h('h2', { class: 'hero-title' }, d.title),
                    h('div', { class: 'hero-chips' },
                        d.procedure && chip(`Procédure ${d.procedure}`, '', 'file'),
                        d.infractions && chip(d.infractions, 'warn', 'alert'),
                        chip(`Ouvert le ${dateFR(d.createdAt)}`, '', 'calendar'))),
                h('div', { class: 'hero-suspect' },
                    avatar(nameOf(s), 'lg'),
                    h('div', {},
                        h('div', { class: 'hs-label' }, 'Personne mise en cause'),
                        h('div', { class: 'hs-name' }, nameOf(s)),
                        h('div', { class: 'hs-meta' }, [s.naissance && `né(e) le ${s.naissance}`, s.profession].filter(Boolean).join(' · ') || 'Identité à compléter')))),
            pipeline(d),
            d.status === 'classe' && h('div', { class: 'banner muted' }, icon('minus'), 'Dossier classé — plus aucune suite judiciaire.'),
            h('div', { class: 'parties' }, parties.map(([l, v, ic]) => h('div', { class: 'party' },
                h('div', { class: 'party-ic' }, icon(ic)),
                h('div', {}, h('div', { class: 'party-l' }, l), h('div', { class: 'party-v' }, v))))));
    }

    function gavCard(d) {
        const g = d.gav;
        if (!g || d.limited) return null;
        const active = g.status === 'active';
        const total = (g.endsAt || 0) - (g.startedAt || 0);
        const items = (g.rights && g.rights.items) || {};
        const editable = can('gavRights');

        const timer = active ? h('div', { class: 'gav-timer' },
            h('div', { class: 'gt-ring' }, h('b', {}, '0%')),
            h('div', { class: 'gt-body' },
                h('div', { class: 'gt-label' }, g.expired || (g.endsAt - nowTs()) <= 0 ? 'Garde à vue échue' : 'Temps restant'),
                h('div', { class: 'gt-time', 'data-cd': g.endsAt, 'data-start': g.startedAt, 'data-bar': 'gavbar' }, hms(g.endsAt - nowTs())),
                h('div', { class: 'bar' }, h('div', { class: 'bar-fill', id: 'gavbar' })),
                h('div', { class: 'gt-sub' }, `Échéance le ${dtFR(g.endsAt)} · durée ${Math.round(total / 3600)} h`))) : null;

        const outcome = !active && h('div', { class: 'banner ok' }, icon('check'),
            `${labelIn((conf().gav || {}).outcomes, g.outcome)} — ${g.endedAt ? dtFR(g.endedAt) : ''}${g.releasedBy ? ` · libéré(e) par ID ${g.releasedBy}` : ''}`);

        const rights = h('div', { class: 'rights' }, ((conf().gav || {}).rights || []).map((r) => {
            const it = items[r.key] || {};
            const pill = (field, text) => h('button', {
                type: 'button', class: `pillchk${it[field] ? ' on' : ''}`, disabled: !editable || !active,
                onclick: () => run(async () => { await act('j_gavRights', { key: r.key, field, value: !it[field] }); }),
            }, icon(it[field] ? 'check' : 'minus'), text);
            return h('div', { class: 'right-row' }, h('div', { class: 'right-l' }, r.label), h('div', { class: 'right-p' }, pill('notified', 'Notifié'), pill('requested', 'Demandé')));
        }));

        const actions = [];
        if (active) {
            if (can('gavDecide')) actions.push(miniBtn('Autoriser', 'check', () => gavDecide(true), 'ok'), miniBtn('Refuser', 'ban', () => gavDecide(false), 'danger'));
            if (can('gavProlong') || can('gavLift') || can('gavRights')) actions.push(miniBtn('Gérer la garde à vue', 'handcuffs', gavManage, 'primary'));
        }

        return h('section', { class: `card gav ${active ? 'active' : 'ended'}` },
            h('header', { class: 'card-h' },
                h('div', { class: 'card-t' }, icon('handcuffs'), 'Garde à vue'),
                h('span', { class: `badge ${active ? 'st-gav' : 'closed'}` }, active ? 'En cours' : 'Terminée')),
            h('div', { class: 'gav-grid' },
                h('div', { class: 'gav-left' },
                    timer, outcome,
                    active && g.prolongPending && h('div', { class: 'banner warn' }, icon('clock'), 'Prolongation demandée — en attente de la décision du parquet.'),
                    h('dl', { class: 'kv' },
                        h('dt', {}, 'Personne'), h('dd', {}, nameOf(g.person)),
                        h('dt', {}, 'Motif'), h('dd', {}, g.motif),
                        h('dt', {}, 'Début'), h('dd', {}, dtFR(g.startedAt)),
                        h('dt', {}, 'Prolongations'), h('dd', {}, `${g.prolongations || 0} / ${(conf().gav || {}).maxProlongations ?? 1}`),
                        h('dt', {}, 'Placée par'), h('dd', {}, g.by || d.createdBy))),
                h('div', { class: 'gav-right' },
                    h('div', { class: 'sub-h' }, icon('shield'), 'Droits de la personne gardée à vue'),
                    rights)),
            actions.length && h('footer', { class: 'card-f' }, actions));
    }

    function composerOptions() {
        const A = JS.dossier.actions || [];
        const r = role();
        const o = [];
        if (r === 'avocat') {
            if (A.includes('note')) o.push(['observation:all', 'Observation au dossier (visible des parties)']);
            o.push(['note:private', 'Note privée — secret professionnel']);
            return o;
        }
        if (r === 'parquet') o.push(['requisitions:all', 'Réquisitions du parquet']);
        if (r === 'siege') o.push(['ordonnance:all', 'Ordonnance / décision motivée']);
        if (A.includes('note')) o.push(['note:all', 'Note au dossier (visible de tous)']);
        if (r === 'opj' || isMag()) o.push(['note:police', 'Note confidentielle (enquêteurs et magistrats)']);
        if (A.includes('noteJustice')) o.push(['note:justice', 'Note interne à la justice']);
        o.push(['note:private', 'Note privée']);
        return o;
    }

    function composer() {
        const opts = composerOptions();
        const ta = h('textarea', { rows: 3, placeholder: 'Ajouter une note, une observation ou une décision au fil du dossier…', maxlength: 4000 });
        const sel = h('select', {}, opts.map(([v, l]) => h('option', { value: v }, l)));
        const send = button([icon('send'), 'Publier'], 'primary', () => run(async () => {
            const text = ta.value.trim();
            if (!text) return toast('Le texte est vide.', 'error');
            const [kind, vis] = sel.value.split(':');
            if (await act('j_note', { kind, vis, text }, 'Publié au dossier.')) ta.value = '';
        }));
        return h('div', { class: 'composer' }, ta, h('div', { class: 'composer-row' }, sel, send));
    }

    function eventNode(e) {
        const [ic, tone] = EV[e.kind] || ['message', 'info'];
        const vis = VIS[e.vis];
        let extra = null;
        if (e.kind === 'jugement' && e.data) extra = verdictBlock(e.data, true);
        return h('div', { class: `ev tone-${tone}${e.mine ? ' mine' : ''}` },
            h('div', { class: 'ev-ic' }, icon(ic)),
            h('div', { class: 'ev-body' },
                h('div', { class: 'ev-head' },
                    h('b', {}, e.author), e.role && h('span', { class: 'ev-role' }, e.role),
                    vis && chip(vis[0], 'vis', vis[1]),
                    h('span', { class: 'ev-time', title: dtFR(e.at) }, ago(e.at))),
                h('div', { class: 'ev-text' }, e.text),
                extra));
    }

    function timelineCard(d) {
        const canWrite = (d.actions || []).some((a) => a === 'note' || a === 'noteJustice');
        const events = d.events || [];
        return card('Fil de la procédure', 'clock',
            h('div', {},
                canWrite && composer(),
                events.length ? h('div', { class: 'timeline' }, events.map(eventNode)) : h('div', { class: 'muted-note' }, 'Aucun événement visible.')),
            h('span', { class: 'count' }, events.length));
    }

    function pvCard(d) {
        const pvs = d.pvs || [];
        const actions = can('link') ? [miniBtn('Lier un PV', 'plus', linkPv)] : null;
        const body = pvs.length ? h('div', { class: 'plist' }, pvs.map((p) => h('div', { class: 'prow' },
            h('div', { class: 'prow-main', onclick: () => run(() => openPv(p.id)), title: 'Ouvrir le procès-verbal' },
                h('div', { class: 'prow-no' }, p.number, stBadge2(p.status)),
                h('div', { class: 'prow-t' }, (typeOf(p.type) || {}).label || p.type),
                h('div', { class: 'prow-s' }, p.objet)),
            can('defense') ? h('button', {
                class: `iconbtn${p.defense ? ' on' : ''}`, title: p.defense ? 'Communiqué à la défense — cliquer pour retirer' : 'Non communiqué à la défense — cliquer pour communiquer',
                onclick: () => run(() => act('j_defense', { pvId: p.id, value: !p.defense })),
            }, icon(p.defense ? 'eye' : 'eye-off')) : (p.defense && role() !== 'avocat' ? h('span', { class: 'iconbtn static on', title: 'Communiqué à la défense' }, icon('eye')) : null))))
            : h('div', { class: 'muted-note' }, role() === 'avocat' ? "Aucune pièce communiquée pour l'instant." : 'Aucun PV rattaché.');
        return card('Pièces de procédure', 'file', body, actions);
    }
    const stBadge2 = (status) => h('span', { class: `badge ${status === 'closed' ? 'closed' : 'draft'}` }, status === 'closed' ? 'Clôturé' : 'Brouillon');

    function audCard(d) {
        const list = d.audiences || [];
        const actions = can('audienceNew') ? [miniBtn('Programmer', 'plus', () => audienceNew(d))] : null;
        const body = list.length ? h('div', { class: 'alist' }, list.map((a) => audRow(a, true))) : h('div', { class: 'muted-note' }, 'Aucune audience programmée.');
        return card('Audiences', 'calendar', body, actions);
    }

    const AUD_ST = { prevue: ['Prévue', 'info'], tenue: ['Tenue', 'ok'], renvoyee: ['Renvoyée', 'warn'], annulee: ['Annulée', 'grey'] };
    function audRow(a, compact) {
        const d = new Date(a.startsAt * 1000);
        const [l, tone] = AUD_ST[a.status] || ['', ''];
        return h('div', { class: `arow st-${a.status}` },
            h('div', { class: 'adate' }, h('b', {}, d.getDate()), h('span', {}, MONTHS[d.getMonth()].slice(0, 4).replace(/\.$/, ''))),
            h('div', { class: 'ainfo' },
                h('div', { class: 'at' }, labelIn(conf().hearings, a.kind)),
                h('div', { class: 'as' }, `${timeFR(a.startsAt)}${a.room ? ' · ' + a.room : ''}`)),
            h('span', { class: `badge t-${tone}` }, l));
    }

    const MD_ST = { actif: ['Actif', 'danger'], execute: ['Exécuté', 'ok'], annule: ['Annulé', 'grey'], expire: ['Expiré', 'grey'] };
    function mandatCard(d) {
        const list = d.mandats || [];
        const actions = can('mandat') ? [miniBtn('Décerner', 'plus', () => mandatNew(d))] : null;
        const body = list.length ? h('div', { class: 'mlist' }, list.map((m) => {
            const [l, tone] = MD_ST[m.status] || ['', ''];
            const btns = [];
            if (m.status === 'actif' && can('mandatExec')) btns.push(miniBtn('Exécuter', 'check', () => mandatExec(m), 'ok'));
            if (m.status === 'actif' && isMag()) btns.push(miniBtn('Annuler', 'x', () => mandatCancel(m), 'danger'));
            return h('div', { class: `mrow st-${m.status}` },
                h('div', { class: 'mrow-top' }, h('b', {}, labelIn(conf().mandatKinds, m.kind)), h('span', { class: `badge t-${tone}` }, l)),
                h('div', { class: 'mrow-s' }, `${nameOf(m.person)} · ${m.issuerRole || m.issuedBy}`),
                m.note && h('div', { class: 'mrow-n' }, m.note),
                h('div', { class: 'mrow-d' }, `Décerné le ${dateFR(m.issuedAt)}${m.expiresAt ? ` · valable jusqu'au ${dateFR(m.expiresAt)}` : ''}`),
                btns.length && h('div', { class: 'mrow-a' }, btns));
        })) : h('div', { class: 'muted-note' }, 'Aucun mandat.');
        return card('Mandats', 'badge', body, actions);
    }

    function defenseCard(d) {
        const list = d.lawyers || [];
        const actions = can('designate') ? [miniBtn('Désigner', 'plus', designate)] : null;
        const L = { pending: ['En attente', 'warn'], accepted: ['Désigné', 'ok'], declined: ['Décliné', 'grey'] };
        const body = h('div', {},
            d.lawyerRequest && h('div', { class: 'banner warn' }, icon('briefcase'), "Demande d'avocat commis d'office en attente de réponse du barreau."),
            list.length ? h('div', { class: 'llist' }, list.map((l) => h('div', { class: 'lrow' },
                avatar(l.name),
                h('div', { class: 'lmain' }, h('b', {}, `Me ${l.name}`), h('span', {}, l.kind === 'commis' ? "Commis d'office" : 'Avocat choisi')),
                h('span', { class: `badge t-${(L[l.status] || [])[1]}` }, (L[l.status] || [])[0])))) : (!d.lawyerRequest && h('div', { class: 'muted-note' }, 'Aucun avocat désigné.')));
        return card('Défense', 'briefcase', body, actions);
    }

    function verdictBlock(dec, inline) {
        const V = { culpabilite: ['Déclaré(e) coupable', 'danger'], relaxe: ['Relaxe', 'ok'], dispense: ['Dispense de peine', 'info'] };
        const [l, tone] = V[dec.verdict] || ['', ''];
        return h('div', { class: `verdict${inline ? ' inline' : ''}` },
            h('div', { class: 'v-head' }, h('span', { class: `badge t-${tone}` }, l), !inline && h('span', { class: 'v-by' }, `${dec.magistrat} · ${dec.at ? dtFR(dec.at) : ''}`)),
            (dec.peines || []).length ? h('ul', { class: 'peines' }, dec.peines.map((p) => h('li', {}, peineLabel(p)))) : null,
            dec.motifs && !inline ? h('p', { class: 'v-motifs' }, dec.motifs) : null);
    }

    function peineLabel(p) {
        const label = labelIn(conf().peineKinds, p.kind);
        const sursis = p.sursis ? ' avec sursis' : '';
        if (p.kind === 'amende') return `${label} : ${Number(p.amount || 0).toLocaleString('fr-FR')} €${sursis}`;
        if (p.kind === 'prison') return `${label} : ${p.months} mois ${p.sursis ? 'avec sursis' : 'ferme'}`;
        if (p.kind === 'permis') return `${label} : ${p.months} mois${sursis}`;
        if (p.kind === 'tig') return `${label} : ${p.hours} heures`;
        if (p.kind === 'texte') return p.text || '';
        return label + (p.text ? ` : ${p.text}` : '');
    }

    function decisionCard(d) {
        if (!d.decision) return null;
        return card('Décision rendue', 'gavel', verdictBlock(d.decision, false), null, 'decision');
    }

    const TB_GROUPS = [
        ['edit', 'link', 'designate', 'gavPlace', 'notify'],
        ['print', 'assign', 'take', 'prosecute', 'instruct', 'complement', 'dismiss', 'refer', 'nonlieu', 'audienceNew', 'mandat', 'judge', 'alertParquet', 'transmit', 'reopen', 'remove'],
        ['conclusions', 'liberty', 'interview'],
    ];

    function actionSpec() {
        return {
            edit: ['Infos', 'pen', editDossier, '', 'Modifier les informations du dossier'],
            link: ['Lier un PV', 'link', linkPv],
            designate: ['Avocat', 'briefcase', designate, '', 'Désigner un avocat'],
            gavPlace: ['Placer en GAV', 'handcuffs', gavPlace, 'danger'],
            take: ['Prendre en charge', 'user-check', take],
            prosecute: ['Poursuivre', 'gavel', () => decide('poursuite'), 'primary keep-label', 'Engager des poursuites et fixer une audience'],
            instruct: ['Info. judiciaire', 'scale', () => decide('information'), '', "Ouvrir une information judiciaire (instruction)"],
            complement: ["Compléter l'enquête", 'undo', () => decide('complement')],
            dismiss: ['Classer', 'minus', () => decide('classement'), 'danger'],
            refer: ['Renvoyer au tribunal', 'arrow-right', () => decide('renvoi')],
            nonlieu: ['Non-lieu', 'minus', () => decide('nonlieu'), 'danger'],
            audienceNew: ['Audience', 'calendar', () => audienceNew(JS.dossier), '', 'Programmer une audience'],
            mandat: ['Mandat', 'badge', () => mandatNew(JS.dossier), '', 'Décerner un mandat'],
            judge: ['Rendre le jugement', 'gavel', judge, 'primary keep-label'],
            print: ['Imprimer', 'printer', printDossier, '', 'Imprimer un document du dossier'],
            notify: ['Prévenir', 'alert', notifyDlg, '', 'Prévenir un intervenant du dossier (parquet, siège, enquêteur, défense, greffe)'],
            alertParquet: ['Prévenir le parquet', 'bell', alertParquet, '', 'Envoyer une alerte au parquet'],
            transmit: ['Transmettre au parquet', 'send', transmit, 'primary keep-label'],
            reopen: ['Rouvrir', 'undo', reopen],
            remove: ['Supprimer', 'trash', removeDossier, 'danger', 'Supprimer le dossier'],
            assign: ['Commettre un avocat', 'briefcase', assignLawyer, 'primary keep-label', "Désigner un avocat commis d'office"],
            conclusions: ['Conclusions', 'scale', () => noteDialog('conclusions')],
            liberty: ['Mise en liberté', 'flag', () => noteDialog('liberty'), '', 'Demande de mise en liberté'],
            interview: ['Entretien', 'users', () => noteDialog('interview'), '', 'Demander un entretien confidentiel'],
        };
    }

    function renderDossierToolbar() {
        const tb = $('#jtoolbar');
        tb.replaceChildren();
        const d = JS.dossier;
        const back = button(icon('back'), 'ghost icon tb-back', () => { JS.dossier = null; renderDossierList(); renderDossier(); setShowWs(false); }, { title: 'Retour à la liste' });
        if (!d) {
            tb.append(h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, 'Dossiers de procédure'), h('div', { class: 'tb-l2' }, 'Sélectionnez un dossier dans la liste')),
                h('div', { class: 'spacer' }), button(icon('x'), 'ghost icon', () => run(requestClose), { title: 'Fermer (Échap)' }));
            return;
        }
        const spec = actionSpec();
        const A = d.actions || [];
        const mk = (k) => {
            const [label, ic, fn, cls, title] = spec[k];
            return button([icon(ic), h('span', { class: 't' }, label)], cls || '', () => run(fn), { title: title || label });
        };
        tb.append(back, h('div', { class: 'tb-title' },
            h('div', { class: 'tb-l1' }, h('span', { class: 'tb-no' }, d.number), stBadge(d.status),
                d.gav && d.gav.status === 'active' && h('span', { class: 'chip gav', 'data-cd': d.gav.endsAt, 'data-start': d.gav.startedAt, 'data-fmt': 'short' }, 'GAV')),
            h('div', { class: 'tb-l2' }, d.title)));

        if (d.limited) {
            tb.append(h('div', { class: 'spacer' }),
                h('div', { class: 'grp' },
                    A.includes('assign') && mk('assign'),
                    button([icon('check'), h('span', { class: 't' }, 'Accepter la défense')], 'primary keep-label', () => run(() => respondLawyer(true)))));
        } else {
            for (const g of TB_GROUPS) {
                const items = g.filter((k) => A.includes(k) && spec[k]);
                if (items.length) tb.append(h('div', { class: 'grp' }, items.map(mk)));
            }
            if (A.includes('respond')) {
                tb.append(h('div', { class: 'grp' },
                    button([icon('check'), h('span', { class: 't' }, 'Accepter')], 'primary keep-label', () => run(() => respondLawyer(true))),
                    button([icon('ban'), h('span', { class: 't' }, 'Décliner')], 'danger', () => run(() => respondLawyer(false)))));
            }
            tb.append(h('div', { class: 'spacer' }));
        }
        tb.append(button(icon('undo'), 'ghost icon', () => run(reloadDossier), { title: 'Actualiser' }),
            button(icon('x'), 'ghost icon', () => run(requestClose), { title: 'Fermer (Échap)' }));
        fitBar(tb);
    }

    function fitBar(tb) {
        if (!tb.offsetParent) return;
        const wrapped = () => {
        const mids = [...tb.children].filter((c) => !c.classList.contains('spacer')).map((c) => c.offsetTop + c.offsetHeight / 2);
        return Math.max(...mids) - Math.min(...mids) > 16;
    };
        tb.classList.remove('c1', 'c2');
        if (!wrapped()) return;
        tb.classList.add('c1');
        if (wrapped()) tb.classList.remove('c1');
    }

    function renderDossier() {
        renderDossierToolbar();
        const box = $('#jscroll');
        const d = JS.dossier;
        if (!d) {
            box.replaceChildren(emptyState('folder', 'Aucun dossier sélectionné',
                role() === 'avocat' ? 'Choisissez un dossier dans la liste ou consultez les demandes d\'avocat en attente.' : 'Sélectionnez un dossier de procédure dans la liste de gauche.',
                info().canCreate && button([icon('plus'), 'Nouveau dossier'], 'primary', () => run(newDossier))));
            return;
        }
        if (d.limited) {
            box.replaceChildren(h('div', { class: 'djs' }, heroLimited(d)));
            tick();
            return;
        }
        const left = [gavCard(d), decisionCard(d), friseCard(d), timelineCard(d)].filter(Boolean);
        const right = [pvCard(d), audCard(d), mandatCard(d), defenseCard(d), typeof Attach !== 'undefined' ? Attach.card('dossier', d.id) : null].filter(Boolean);
        box.replaceChildren(h('div', { class: 'djs' }, heroCard(d), h('div', { class: 'dgrid' }, h('div', { class: 'dcol' }, left), h('div', { class: 'dcol side' }, right))));
        tick();
    }

    function heroLimited(d) {
        return h('section', { class: 'card hero' },
            h('div', { class: 'hero-top' },
                h('div', { class: 'hero-main' },
                    h('div', { class: 'hero-no' }, d.number, ' · ', orgName(d.org)),
                    h('h2', { class: 'hero-title' }, "Demande d'avocat commis d'office"),
                    h('div', { class: 'hero-chips' }, chip('Garde à vue en cours', 'danger', 'handcuffs'), d.gav && d.gav.motif && chip(d.gav.motif, 'warn', 'alert'))),
                h('div', { class: 'hero-suspect' }, avatar(nameOf(d.suspect), 'lg'),
                    h('div', {}, h('div', { class: 'hs-label' }, 'Personne gardée à vue'), h('div', { class: 'hs-name' }, nameOf(d.suspect))))),
            d.gav && h('div', { class: 'gav-timer inline' },
                h('div', { class: 'gt-label' }, 'Temps restant'),
                h('div', { class: 'gt-time', 'data-cd': d.gav.endsAt, 'data-start': d.gav.startedAt, 'data-bar': 'gavbar' }, hms(d.gav.endsAt - nowTs())),
                h('div', { class: 'bar' }, h('div', { class: 'bar-fill', id: 'gavbar' }))),
            h('div', { class: 'banner info' }, icon('info'), "Acceptez la demande pour accéder au dossier et assister la personne. Les pièces vous seront communiquées au fur et à mesure."));
    }

    async function newDossier(prefill = {}) {
        const v = await formDialog({
            title: 'Nouveau dossier de procédure', sub: 'Ouverture par un officier de police judiciaire', icon: 'folder', wide: true,
            okLabel: 'Ouvrir le dossier', okIcon: 'folder',
            fields: [
                { key: 'title', label: 'Intitulé du dossier', value: prefill.title || '', span: 6, required: true, max: 200, placeholder: 'Ex. Vol avec violence — Bd Haussmann' },
                { key: 'procedure', label: 'N° de procédure', value: prefill.procedure || '', span: 3, max: 64, placeholder: 'Automatique si laissé vide' },
                { key: 'infractions', label: 'Infractions reprochées', value: prefill.infractions || '', span: 3, max: 300 },
                { section: 'Personne mise en cause' },
                ...personFields(prefill.suspect || {}),
            ],
        });
        if (!v) return;
        const res = await api('j_create', {
            pvId: prefill.pvId, another: prefill.another === true, title: v.title, procedure: v.procedure, infractions: v.infractions, suspect: pickPerson(v),
        });
        if (!res.dossierId) return;
        toast(res.existing ? 'Ce PV est déjà rattaché à un dossier.' : 'Dossier ouvert.', 'success');
        if (JS.module !== 'dossiers') await setModule('dossiers');
        await loadDossiers();
        await selectDossier(res.dossierId);
    }

    async function editDossier() {
        const d = JS.dossier;
        const v = await formDialog({
            title: 'Informations du dossier', sub: d.number, icon: 'pen', wide: true, okLabel: 'Enregistrer', okIcon: 'save',
            fields: [
                { key: 'title', label: 'Intitulé', value: d.title, span: 6, required: true, max: 200 },
                { key: 'procedure', label: 'N° de procédure', value: d.procedure || '', span: 3, max: 64 },
                { key: 'infractions', label: 'Infractions', value: d.infractions || '', span: 3, max: 300 },
                { section: 'Personne mise en cause' },
                ...personFields(d.suspect || {}),
            ],
        });
        if (!v) return;
        await act('j_update', { title: v.title, procedure: v.procedure, infractions: v.infractions, suspect: pickPerson(v) }, 'Dossier mis à jour.');
    }

    async function removeDossier() {
        const d = JS.dossier;
        if (!(await confirmDialog('Supprimer le dossier', `Le dossier ${d.number} et tout son historique seront définitivement supprimés.`, 'Supprimer', true))) return;
        const res = await api('j_delete', { id: d.id });
        if (res.error) return;
        toast('Dossier supprimé.', 'success');
        JS.dossier = null;
        await loadDossiers();
        renderDossier();
        setShowWs(false);
    }

    async function linkPv() {
        const res = await api('j_pvlist', { id: JS.dossier.id });
        if (!res.list) return;
        if (!res.list.length) return toast('Aucun procès-verbal clôturé disponible à rattacher.', 'info');
        const picked = await dialog((finish) => ({
            title: 'Lier un procès-verbal', sub: 'PV clôturés de votre service non rattachés à un dossier', icon: 'link',
            body: h('div', { class: 'pick-list' }, res.list.map((p) => h('button', { type: 'button', class: 'pick-row', onclick: () => finish(p.id) },
                h('div', { class: 'pick-main' }, h('b', {}, p.number), h('span', {}, (typeOf(p.type) || {}).label || p.type)),
                h('div', { class: 'pick-sub' }, [p.objet, p.procedure && `Proc. ${p.procedure}`].filter(Boolean).join(' · ') || '—'),
                icon('plus')))),
            foot: [button('Fermer', 'ghost', () => finish(null))],
        }));
        if (picked) await act('j_link', { pvId: picked }, 'PV rattaché au dossier.');
    }

    async function openPv(id) {
        if (JS.module !== 'pv') await setModule('pv');
        await selectPv(id);
    }

    async function openFromPv(pv) {
        if (!pv) return;
        const res = await api('j_forPv', { pvId: pv.id });
        if (res.error) return;
        const list = res.dossiers || (res.dossierId ? [{ id: res.dossierId }] : []);
        const create = () => newDossier({
            pvId: pv.id, another: list.length > 0, title: pv.objet || '', procedure: pv.procedure || '', infractions: pv.infraction || '', suspect: pv.person || {},
        });
        if (!list.length) {
            if (!info().canCreate) return toast("Ce procès-verbal n'est rattaché à aucun dossier.", 'info');
            return create();
        }
        const open = async (id) => {
            if (!(await discardOk())) return;
            await setModule('dossiers');
            await loadDossiers();
            await selectDossier(id);
        };
        if (list.length === 1 && !info().canCreate) return open(list[0].id);
        const picked = await dialog((finish) => ({
            title: 'Dossiers de ce procès-verbal', sub: `PV n° ${pv.number} · ${list.length} dossier${list.length > 1 ? 's' : ''}`, icon: 'folder',
            body: h('div', { class: 'pick-list' },
                list.map((x) => h('button', { type: 'button', class: 'pick-row', onclick: () => finish(x.id) },
                    h('div', { class: 'pick-main' }, h('b', {}, x.number || 'Dossier'), h('span', {}, x.title || '')), icon('arrow-right'))),
                info().canCreate && h('button', { type: 'button', class: 'pick-row new', onclick: () => finish('new') },
                    h('div', { class: 'pick-main' }, h('b', {}, 'Nouveau dossier'), h('span', {}, 'Plainte, autre victime, autre mis en cause…')), icon('plus'))),
            foot: [button('Fermer', 'ghost', () => finish(null))],
        }));
        if (picked === 'new') await create();
        else if (picked) await open(picked);
    }

    async function noteDialog(kind) {
        const T = {
            conclusions: ['Conclusions de la défense', 'scale', 'Rédigez les conclusions versées au dossier.', 'Visibles de toutes les parties.'],
            liberty: ['Demande de mise en liberté', 'flag', 'Exposez les garanties de représentation et les motifs de la demande.', 'Transmise au parquet et au siège.'],
            interview: ['Entretien confidentiel', 'users', "Précisez le créneau souhaité pour l'entretien avec la personne gardée à vue.", "Notifiée à l'enquêteur."],
        }[kind];
        const v = await formDialog({
            title: T[0], sub: JS.dossier.number, icon: T[1], intro: T[3], okLabel: 'Verser au dossier', okIcon: 'send',
            fields: [{ key: 'text', label: 'Texte', type: 'textarea', rows: 7, placeholder: T[2], required: true, span: 6, max: 4000 }],
        });
        if (v) await act('j_note', { kind, vis: 'all', text: v.text }, 'Versé au dossier.');
    }

    async function printDoc(key) {
        const res = await api('j_print', { id: JS.dossier.id, doc: key });
        if (res.error) return;
        toast('Document imprimé : il est dans votre inventaire.', 'success');
        if (res.preview) showDocument(res.preview);
    }

    async function printDossier() {
        const res = await api('j_printables', { id: JS.dossier.id });
        if (res.error) return;
        await dialog((finish) => ({
            title: 'Imprimer un document', sub: JS.dossier.number, icon: 'printer',
            body: h('div', { class: 'pick-list' }, (res.list || []).map((it) => h('button', { type: 'button', class: 'pick-row', onclick: () => printDoc(it.key) },
                icon('file'), h('div', { class: 'pick-main' }, h('b', {}, it.label), h('span', {}, it.sub || '')), icon('printer')))),
            foot: [button('Fermer', 'ghost', () => finish(null))],
        }));
    }

    async function notifyDlg() {
        const C = (conf().tablette || {}).notify || { targets: [], reasons: [] };
        if (!C.targets.length) return toast("Aucun destinataire n'est disponible pour votre rôle.", 'error');
        const v = await formDialog({
            title: 'Prévenir un intervenant', sub: JS.dossier.number, icon: 'bell', okLabel: 'Envoyer', okIcon: 'send',
            intro: 'Les destinataires reçoivent aussitôt une notification liée à ce dossier. L\u2019envoi est inscrit au fil du dossier.',
            fields: [
                { section: 'Destinataires' },
                ...C.targets.map((t) => ({ key: `t_${t.key}`, label: t.label, type: 'check', span: 2, value: t.key === 'parquet' })),
                { section: 'Message' },
                { key: 'reason', label: 'Motif', type: 'select', options: C.reasons.map((x) => [x.key, x.label]), span: 4 },
                { key: 'urgent', label: 'Priorité', type: 'select', options: [['0', 'Normale'], ['1', 'Urgente']], span: 2 },
                { key: 'text', label: 'Précisions', type: 'textarea', rows: 3, span: 6, max: 300, placeholder: 'Heure de fin de garde à vue, éléments nouveaux, personne à présenter…' },
            ],
        });
        if (!v) return;
        const targets = C.targets.filter((t) => v[`t_${t.key}`]).map((t) => t.key);
        if (!targets.length) return toast('Choisissez au moins un destinataire.', 'error');
        const res = await api('j_notify', { id: JS.dossier.id, targets, reason: v.reason, urgent: v.urgent === '1', text: v.text });
        if (res.error) return;
        toast(res.online ? 'Destinataires prévenus.' : 'Personne en ligne : la mention est inscrite au dossier.', 'success');
        await reloadDossier();
    }

    const FZ_LABEL = {
        create: 'Ouverture', pv_link: 'PV rattaché', edit: 'Modification', note: 'Note', observation: 'Défense', conclusions: 'Conclusions', liberty: 'Mise en liberté',
        interview: 'Entretien', requisitions: 'Réquisitions', ordonnance: 'Ordonnance', gav_start: 'Début de GAV', gav_prolong_req: 'Prolongation demandée', gav_prolong: 'Prolongation',
        gav_end: 'Fin de GAV', rights: 'Droits notifiés', lawyer_request: 'Avocat demandé', lawyer_designate: 'Avocat désigné', lawyer_accept: 'Avocat accepté', lawyer_decline: 'Avocat décliné',
        transmit: 'Transmission', take: 'Prise en charge', decision: 'Décision', audience: 'Audience', jugement: 'Jugement', mandat: 'Mandat', defense: 'Communication', reopen: 'Réouverture', notify: 'Alerte',
    };
    let fzTip = null;
    function fzShow(node, e) {
        if (!fzTip) { fzTip = h('div', { class: 'fz-tip' }); document.body.append(fzTip); }
        fzTip.replaceChildren(
            h('div', { class: 'fz-tip-h' }, h('span', { class: `fz-b tone-${(EV[e.kind] || [0, 'info'])[1]}` }, FZ_LABEL[e.kind] || e.kind), h('time', {}, dtFR(e.at))),
            h('div', { class: 'fz-tip-t' }, String(e.text || '').slice(0, 360)),
            h('div', { class: 'fz-tip-m' }, e.author, e.role ? ` · ${e.role}` : ''));
        const r = node.getBoundingClientRect();
        fzTip.classList.add('on');
        const w = fzTip.offsetWidth;
        fzTip.style.left = `${Math.max(8, Math.min(window.innerWidth - w - 8, r.left + r.width / 2 - w / 2))}px`;
        const below = r.top < fzTip.offsetHeight + 16;
        fzTip.style.top = below ? `${r.bottom + 10}px` : `${r.top - fzTip.offsetHeight - 10}px`;
    }
    const fzHide = () => { if (fzTip) fzTip.classList.remove('on'); };
    function friseCard(d) {
        const all = (d.events || []).filter((e) => e.vis !== 'private').slice().sort((a, b) => a.at - b.at);
        if (all.length < 2) return null;
        const MAX = 14;
        const ev = all.slice(-MAX);
        const STEP = 116;
        const nodes = ev.map((e, i) => {
            const tone = (EV[e.kind] || ['message', 'info'])[1];
            const up = i % 2 === 0;
            const x = 40 + i * STEP;
            return h('div', { class: `fz-ev tone-${tone} ${up ? 'up' : 'down'}`, style: `left:${x}px` },
                h('div', { class: 'fz-lbl' }, h('b', {}, FZ_LABEL[e.kind] || e.kind), h('small', {}, `${dateFR(e.at).slice(0, 5)} ${timeFR(e.at)}`)),
                h('div', { class: 'fz-stem' }),
                h('button', { type: 'button', class: 'fz-dot', 'aria-label': FZ_LABEL[e.kind] || e.kind, onmouseenter: (ev2) => fzShow(ev2.currentTarget, e), onmouseleave: fzHide, onfocus: (ev2) => fzShow(ev2.currentTarget, e), onblur: fzHide, onclick: (ev2) => fzShow(ev2.currentTarget, e) }, icon((EV[e.kind] || ['message'])[0])));
        });
        const w = 80 + ev.length * STEP;
        const body = h('div', { class: 'fz-wrap' },
            h('div', { class: 'fz-sum' }, h('b', {}, `${all.length} évènement${all.length > 1 ? 's' : ''}`), `du ${dateFR(all[0].at)} au ${dateFR(all[all.length - 1].at)}`, all.length > MAX ? ` · ${MAX} derniers affichés` : ''),
            h('div', { class: 'fz-scroll' }, h('div', { class: 'fz-track', style: `width:${w}px` }, h('div', { class: 'fz-line' }), nodes)));
        const c = card('Frise chronologique', 'clock', body, null, 'frise');
        requestAnimationFrame(() => { const sc = c.querySelector('.fz-scroll'); if (sc) sc.scrollLeft = sc.scrollWidth; });
        return c;
    }

    async function alertParquet() {
        const v = await formDialog({
            title: 'Prévenir le parquet', sub: JS.dossier.number, icon: 'bell', okLabel: 'Envoyer l\u2019alerte', okIcon: 'send',
            intro: 'Le parquet reçoit aussitôt une notification avec le motif de votre demande. L\u2019alerte est aussi inscrite au dossier.',
            fields: [
                { key: 'reason', label: 'Motif', type: 'select', options: (conf().parquetAlerts || []).map((x) => [x.key, x.label]), span: 4 },
                { key: 'urgent', label: 'Priorité', type: 'select', options: [['0', 'Normale'], ['1', 'Urgente']], span: 2 },
                { key: 'text', label: 'Précisions', type: 'textarea', rows: 4, placeholder: 'Heure de fin de garde à vue, éléments nouveaux, personne à présenter…', span: 6, max: 300 },
            ],
        });
        if (!v) return;
        const res = await api('j_alertParquet', { id: JS.dossier.id, reason: v.reason, urgent: v.urgent === '1', text: v.text });
        if (res.error) return;
        toast(res.online ? 'Le parquet a été prévenu.' : 'Aucun magistrat du parquet en ligne : l\u2019alerte est inscrite au dossier.', 'success');
        await reloadDossier();
    }

    async function transmit() {
        const v = await formDialog({
            title: 'Transmettre au parquet', sub: JS.dossier.number, icon: 'send', okLabel: 'Transmettre', okIcon: 'send',
            intro: "Le dossier passera sous la direction du parquet. Vous ne pourrez plus le modifier tant qu'il n'est pas renvoyé en enquête.",
            fields: [{ key: 'text', label: 'Rapport de transmission', type: 'textarea', rows: 6, placeholder: 'Résumé des faits, actes accomplis, éléments à charge et à décharge…', span: 6, max: 2000 }],
        });
        if (v) await act('j_transmit', { text: v.text }, 'Dossier transmis au parquet.');
    }

    async function reopen() {
        const v = await formDialog({
            title: 'Rouvrir le dossier', sub: JS.dossier.number, icon: 'undo', okLabel: 'Rouvrir', okIcon: 'undo',
            intro: 'Le dossier retournera au parquet pour une nouvelle décision.',
            fields: [{ key: 'text', label: 'Motif', type: 'textarea', rows: 4, required: true, span: 6, max: 300 }],
        });
        if (v) await act('j_reopen', { text: v.text }, 'Dossier rouvert.');
    }

    async function take() {
        await act('j_take', {}, 'Dossier pris en charge.');
    }

    async function respondLawyer(accept) {
        if (!accept && !(await confirmDialog('Décliner la défense', 'Vous ne serez plus rattaché à ce dossier.', 'Décliner', true))) return;
        const res = await api('j_lawyerRespond', { id: JS.dossier.id, accept });
        if (res.error) return;
        toast(accept ? 'Vous assurez la défense.' : 'Demande déclinée.', 'success');
        await reloadDossier();
        if (!accept) { JS.dossier = null; renderDossier(); setShowWs(false); }
    }

    const dtLocal = (ts) => {
        const d = new Date(ts * 1000);
        return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
    };
    const PERSON_KEYS = ['civilite', 'nom', 'prenom', 'naissance', 'lieu_naissance', 'nationalite', 'adresse', 'telephone'];
    const rightFields = (items, editable = true) => ((conf().gav || {}).rights || []).map((r) => ({
        key: `r_${r.key}`, label: r.label, type: 'check', value: !!(items[r.key] && items[r.key].notified), span: 3, readonly: !editable,
    }));

    async function gavPlace() {
        const d = JS.dossier;
        const g = conf().gav || {};
        const res = await api('j_gavPvs', { id: d.id });
        if (res.error) return;
        const pvs = res.list || [];
        const byId = Object.fromEntries(pvs.map((x) => [String(x.id), x]));
        const t0 = nowTs();
        const recalc = (val, fx) => {
            const start = toTs(fx.get('startsAt'));
            const dur = Number(fx.get('duration'));
            if (start && dur) fx.set('endsAt', dtLocal(start + dur));
        };
        const v = await formDialog({
            title: 'Garde à vue', sub: `${d.number} · placement`, icon: 'handcuffs', tone: 'danger', wide: true,
            okLabel: 'Placer en garde à vue', okIcon: 'handcuffs',
            intro: 'Choisissez le PV : la personne mise en cause est reprise automatiquement. Début, fin et droits se règlent dans cette même fenêtre.',
            fields: [
                {
                    key: 'pvId', label: 'Procès-verbal', type: 'select', span: 6,
                    options: [['', '— Aucun (saisie manuelle) —'], ...pvs.map((x) => [String(x.id), `${x.number} · ${(typeOf(x.type) || {}).label || x.type}${x.objet ? ` — ${x.objet}` : ''}`])],
                    onChange: (val, fx) => {
                        const x = byId[val];
                        if (!x) return;
                        for (const k of PERSON_KEYS) fx.set(`p_${k}`, (x.person && x.person[k]) || (k === 'civilite' ? 'M.' : k === 'nationalite' ? 'française' : ''));
                        if (!fx.get('motif')) fx.set('motif', x.infraction || x.objet || '');
                    },
                },
                { key: 'motif', label: 'Motif et infraction', value: d.infractions || '', required: true, span: 6, max: 300 },
                { key: 'startsAt', label: 'Début de la GAV', type: 'datetime', value: dtLocal(t0), span: 2, required: true, onChange: recalc },
                { key: 'duration', label: 'Durée', type: 'select', options: durOptions(g.durations, g.duration), value: String(g.duration), span: 2, onChange: recalc },
                { key: 'endsAt', label: 'Fin de la GAV', type: 'datetime', value: dtLocal(t0 + g.duration), span: 2, required: true },
                { section: 'Personne mise en cause' },
                ...personFields(d.suspect || {}),
                { section: 'Droits notifiés à la personne' },
                ...rightFields({}),
                { warning: '⚠️ ATTENTION : tout abus, ou toute garde à vue placée ailleurs que dans votre commissariat ou brigade, sera sévèrement sanctionné.' },
            ],
        });
        if (!v) return;
        const rights = (g.rights || []).filter((r) => v[`r_${r.key}`]).map((r) => r.key);
        await act('j_gavPlace', {
            pvId: v.pvId ? Number(v.pvId) : undefined, motif: v.motif, startsAt: v.startsAt, endsAt: v.endsAt,
            duration: Number(v.duration), person: pickPerson(v), rights,
        }, 'Garde à vue débutée.');
    }

    async function gavManage() {
        const d = JS.dossier;
        const g = d.gav;
        const c = conf().gav || {};
        const items = (g.rights && g.rights.items) || {};
        const canRights = can('gavRights'), canLift = can('gavLift');
        const canProlong = can('gavProlong') && !g.prolongPending && (g.prolongations || 0) < (c.maxProlongations || 1);
        const outcomes = c.outcomes || [];
        const v = await formDialog({
            title: 'Garde à vue', sub: `${d.number} · ${nameOf(g.person || d.suspect)}`, icon: 'handcuffs', tone: 'danger', wide: true,
            okLabel: 'Enregistrer', okIcon: 'check',
            fields: [
                { key: 'startsAt', label: 'Début de la GAV', type: 'datetime', value: dtLocal(g.startedAt), span: 3, readonly: true },
                { key: 'endsAt', label: 'Fin de la GAV', type: 'datetime', value: dtLocal(g.endsAt), span: 3, readonly: true },
                { section: 'Droits notifiés à la personne' },
                ...rightFields(items, canRights),
                ...(canLift ? [
                    { section: 'Libération' },
                    { key: 'lift', label: 'Libérer la personne', type: 'check', value: false, span: 6 },
                    { key: 'outcome', label: 'Issue de la mesure', type: 'select', options: outcomes.map((o) => [o.key, o.label]), span: 4, showWhen: { key: 'lift', value: true } },
                    { key: 'kind', label: 'Type d’audience', type: 'select', options: (conf().hearings || []).filter((x) => x.key !== 'delibere').map((x) => [x.key, x.label]), value: 'correctionnelle', span: 2, showWhen: { key: 'outcome', value: 'convocation' } },
                    { key: 'hStart', label: 'Date et heure de la convocation', type: 'datetime', value: defaultDT(3, 9), span: 2, required: true, showWhen: { key: 'outcome', value: 'convocation' } },
                    { key: 'room', label: 'Salle', value: 'Salle 1 — Tribunal judiciaire', span: 2, max: 80, showWhen: { key: 'outcome', value: 'convocation' } },
                    { key: 'liftText', label: 'Observations', type: 'textarea', rows: 2, span: 6, max: 500, showWhen: { key: 'lift', value: true } },
                ] : []),
                ...(canProlong ? [
                    { section: 'Prolongation' },
                    { key: 'prolong', label: 'Demande de prolongation (notifie le tribunal judiciaire)', type: 'check', value: false, span: 6, showWhen: canLift ? { key: 'lift', value: false } : undefined },
                    { key: 'pDuration', label: 'Durée demandée', type: 'select', options: durOptions(c.prolongations, c.prolongation), value: String(c.prolongation), span: 2, showWhen: { key: 'prolong', value: true } },
                    { key: 'pText', label: 'Éléments justifiant la prolongation', type: 'textarea', rows: 2, span: 4, required: true, max: 1000, showWhen: { key: 'prolong', value: true } },
                ] : []),
            ],
        });
        if (!v) return;
        for (const r of (c.rights || [])) {
            const want = !!v[`r_${r.key}`];
            const was = !!(items[r.key] && items[r.key].notified);
            if (canRights && want !== was) {
                const res = await api('j_gavRights', { id: d.id, key: r.key, field: 'notified', value: want });
                if (res.error) return;
            }
        }
        if (v.prolong) {
            const res = await api('j_gavProlong', { id: d.id, text: v.pText, duration: Number(v.pDuration) });
            if (res.error) { await reloadDossier(); return; }
            toast('Prolongation demandée — tribunal judiciaire notifié.', 'success');
        }
        if (v.lift) {
            const res = await api('j_gavLift', {
                id: d.id, outcome: v.outcome, text: v.liftText,
                hearing: v.outcome === 'convocation' ? { kind: v.kind, startsAt: v.hStart, room: v.room } : undefined,
            });
            if (res.error) { await reloadDossier(); return; }
            toast('Garde à vue levée.', 'success');
        }
        await reloadDossier();
    }

    async function gavDecide(accept) {
        const v = await formDialog({
            title: accept ? 'Autoriser la prolongation' : 'Refuser la prolongation', sub: JS.dossier.number, icon: accept ? 'check' : 'ban',
            tone: accept ? '' : 'danger', okLabel: accept ? 'Autoriser' : 'Refuser', okIcon: accept ? 'check' : 'ban',
            fields: [
                ...(accept ? [{ key: 'duration', label: 'Durée accordée', type: 'select', options: durOptions((conf().gav || {}).prolongations, (conf().gav || {}).prolongation), value: String(JS.dossier.gav.prolongProposed || (conf().gav || {}).prolongation), span: 6, hint: 'Proposée par l\u2019OPJ : vous restez libre de la modifier.' }] : []),
                { key: 'text', label: 'Observations', type: 'textarea', rows: 3, span: 6, max: 500 },
            ],
        });
        if (v) await act('j_gavDecide', { accept, duration: v.duration ? Number(v.duration) : undefined, text: v.text }, accept ? 'Prolongation autorisée.' : 'Prolongation refusée.');
    }

    async function pickLawyer(title, sub) {
        const res = await api('j_lawyers', {});
        const list = res.list || [];
        return dialog((finish) => ({
            title, sub, icon: 'briefcase',
            body: list.length ? h('div', { class: 'pick-list' }, list.map((l) => h('button', { type: 'button', class: 'pick-row', onclick: () => finish(l.id) },
                avatar(l.name), h('div', { class: 'pick-main' }, h('b', {}, `Me ${l.name}`), h('span', {}, 'Barreau de Paris · disponible')), icon('plus'))))
                : h('div', { class: 'muted-note' }, "Aucun avocat n'est disponible en ville pour le moment."),
            foot: [button('Fermer', 'ghost', () => finish(null))],
        }));
    }

    async function designate() {
        const mode = await dialog((finish) => ({
            title: 'Désigner un avocat', sub: JS.dossier.number, icon: 'briefcase',
            body: h('div', { class: 'choice-list' },
                h('button', { type: 'button', class: 'choice', onclick: () => finish('choisi') },
                    h('div', { class: 'choice-ic' }, icon('user-check')), h('div', {}, h('b', {}, 'Avocat choisi'), h('span', {}, 'La personne choisit un avocat inscrit au barreau.'))),
                h('button', { type: 'button', class: 'choice', onclick: () => finish('commis') },
                    h('div', { class: 'choice-ic' }, icon('briefcase')), h('div', {}, h('b', {}, "Commis d'office"), h('span', {}, 'Demande transmise au barreau qui désigne un avocat.')))),
            foot: [button('Annuler', 'ghost', () => finish(null))],
        }));
        if (!mode) return;
        if (mode === 'commis') return void (await act('j_designate', { mode }, "Demande d'avocat commis d'office envoyée."));
        const target = await pickLawyer('Avocat choisi', JS.dossier.number);
        if (target) await act('j_designate', { mode, target }, 'Avocat sollicité.');
    }

    async function assignLawyer() {
        const target = await pickLawyer("Commettre d'office", JS.dossier.number);
        if (target) await act('j_assign', { target }, 'Avocat commis désigné.');
    }

    async function decide(decision) {
        const motifs = conf().classementMotifs || [];
        const T = {
            poursuite: ['Engager des poursuites', 'gavel', "Le dossier sera renvoyé devant le tribunal à l'audience fixée ci-dessous.", true, false, 'Poursuivre'],
            renvoi: ['Renvoi devant le tribunal', 'arrow-right', "Fixez l'audience de jugement.", true, false, 'Renvoyer'],
            information: ["Ouvrir une information judiciaire", 'scale', "Le dossier sera confié à un juge d'instruction.", false, false, 'Ouvrir'],
            complement: ["Compléter l'enquête", 'undo', "Le dossier retourne à l'enquêteur avec vos instructions.", false, false, 'Renvoyer'],
            classement: ['Classement sans suite', 'minus', 'Le dossier est clos sans suite judiciaire.', false, true, 'Classer'],
            nonlieu: ['Ordonnance de non-lieu', 'minus', "Le dossier est clos : il n'y a pas lieu de poursuivre.", false, true, 'Prononcer'],
        }[decision];
        const fields = [];
        if (T[3]) fields.push({ section: 'Audience' }, ...hearingFields());
        if (T[4]) fields.push({ key: 'motif', label: 'Motif', type: 'select', options: motifs, span: 6 });
        fields.push({ key: 'text', label: decision === 'complement' ? "Actes d'enquête demandés" : 'Observations / motivation', type: 'textarea', rows: 4, span: 6, max: 2000, required: decision === 'complement' });
        const v = await formDialog({
            title: T[0], sub: JS.dossier.number, icon: T[1], intro: T[2], okLabel: T[5], okIcon: 'check', wide: !!T[3],
            tone: T[4] ? 'danger' : '', fields,
        });
        if (!v) return;
        const payload = { decision, text: v.text, motif: v.motif };
        if (T[3]) payload.hearing = { kind: v.kind, startsAt: v.startsAt, room: v.room };
        await act('j_decide', payload, 'Décision enregistrée.');
    }

    async function audienceNew(d) {
        d = d || JS.dossier;
        const v = await formDialog({
            title: 'Programmer une audience', sub: d.number, icon: 'calendar',
            fields: [...hearingFields(), { key: 'note', label: 'Précisions', span: 6, max: 300 }], okLabel: 'Programmer', okIcon: 'calendar',
        });
        if (!v) return;
        const res = await api('j_audienceSave', { dossierId: d.id, kind: v.kind, startsAt: v.startsAt, room: v.room, note: v.note });
        if (res.error) return;
        toast('Audience programmée.', 'success');
        if (JS.module === 'audiences') await loadAudiences();
        if (JS.dossier && JS.dossier.id === d.id) await reloadDossier();
    }

    async function audienceAction(a, status) {
        let payload = { id: a.id, status };
        if (status === 'renvoyee') {
            const v = await formDialog({
                title: 'Renvoyer l\'audience', sub: `${labelIn(conf().hearings, a.kind)} — ${a.number}`, icon: 'calendar',
                intro: 'Une nouvelle audience sera programmée à la date choisie.',
                fields: [
                    { key: 'startsAt', label: 'Nouvelle date', type: 'datetime', value: defaultDT(7, 9), span: 3, required: true },
                    { key: 'room', label: 'Salle', value: a.room || '', span: 3, max: 80 },
                    { key: 'text', label: 'Motif du renvoi', span: 6, max: 300 },
                ], okLabel: 'Renvoyer', okIcon: 'check',
            });
            if (!v) return;
            payload = { ...payload, startsAt: v.startsAt, room: v.room, text: v.text };
        } else if (status === 'annulee' && !(await confirmDialog('Annuler l\'audience', `${labelIn(conf().hearings, a.kind)} du ${dateFR(a.startsAt)}.`, 'Annuler l\'audience', true))) return;
        const res = await api('j_audienceSet', payload);
        if (res.error) return;
        toast('Audience mise à jour.', 'success');
        await loadAudiences();
        if (JS.dossier && JS.dossier.id === a.dossierId) await reloadDossier();
    }

    function renderAudienceSide() {
        const side = $('#side-j');
        const scopes = [['upcoming', 'À venir'], ['past', 'Passées'], ['all', 'Toutes']];
        const seg = h('div', { class: 'seg', style: 'grid-template-columns:repeat(3,1fr)' }, scopes.map(([v, l]) => h('button', {
            type: 'button', class: JS.aScope === v ? 'on' : '',
            onclick: (e) => {
                JS.aScope = v;
                seg.querySelectorAll('button').forEach((b) => b.classList.toggle('on', b === e.currentTarget));
                loadAudiences();
            },
        }, l)));
        side.replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Rôle des audiences'), h('div', { class: 'side-sub' }, conf().tribunal || '')),
            h('div', { class: 'archive-filters' }, seg),
            h('div', { class: 'list-head' }, h('span', {}, 'Audiences'), h('span', { class: 'count', id: 'acount' }, '0')),
            h('div', { class: 'archive-list', id: 'alist' }));
        renderAudienceDetail();
    }

    async function loadAudiences() {
        const res = await api('j_audiences', { scope: JS.aScope });
        if (!res.list) return;
        JS.audiences = res.list;
        if (JS.aSel && !JS.audiences.some((a) => a.id === JS.aSel)) { JS.aSel = null; JS.aDossier = null; JS.dossier = null; }
        renderAudienceList();
        renderAudienceDetail();
    }

    function renderAudienceList() {
        const box = $('#alist');
        if (!box) return;
        $('#acount').textContent = JS.audiences.length;
        if (!JS.audiences.length) {
            box.replaceChildren(h('div', { class: 'list-empty' }, 'Aucune audience.', h('br'), 'Le rôle est vide pour cette période.'));
            return;
        }
        const nodes = [];
        let last = '';
        for (const a of JS.audiences) {
            const k = dayKey(a.startsAt);
            if (k !== last) { nodes.push(h('div', { class: 'day-sep' }, dayLabel(a.startsAt))); last = k; }
            const [l, tone] = AUD_ST[a.status] || ['', ''];
            nodes.push(h('div', {
                class: `item aitem${JS.aSel === a.id ? ' active' : ''}`, onclick: () => run(() => selectAudience(a.id)),
            },
                h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, `${timeFR(a.startsAt)} · ${labelIn(conf().hearings, a.kind)}`), h('span', { class: `badge t-${tone}` }, l)),
                h('div', { class: 'item-type' }, a.title),
                h('div', { class: 'item-sub' }, `${a.number}${a.suspect ? ' · ' + nameOf(a.suspect) : ''}`),
                h('div', { class: 'item-meta' }, a.room || '—')));
        }
        box.replaceChildren(...nodes);
    }

    async function selectAudience(id) {
        JS.aSel = id;
        const a = JS.audiences.find((x) => x.id === id);
        JS.aDossier = null;
        JS.dossier = null;
        if (a) {
            const res = await post('request', { name: 'j_get', payload: { id: a.dossierId } });
            if (res && res.dossier) JS.aDossier = JS.dossier = res.dossier;
        }
        if (JS.aSel !== id) return;
        renderAudienceList();
        renderAudienceDetail();
        setShowWs(true);
    }

    function renderAudienceDetail() {
        const tb = $('#jtoolbar');
        const box = $('#jscroll');
        tb.replaceChildren();
        const a = JS.audiences.find((x) => x.id === JS.aSel);
        const closeBtn = button(icon('x'), 'ghost icon', () => run(requestClose), { title: 'Fermer (Échap)' });
        if (!a) {
            tb.append(h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, 'Rôle des audiences'), h('div', { class: 'tb-l2' }, 'Sélectionnez une audience')), h('div', { class: 'spacer' }), closeBtn);
            box.replaceChildren(emptyState('calendar', 'Aucune audience sélectionnée', "Choisissez une audience dans le rôle pour consulter le dossier correspondant.",
                info().canAudience && button([icon('plus'), 'Programmer une audience'], 'primary', () => run(audienceFromList))));
            return;
        }
        const d = JS.aDossier;
        const [l, tone] = AUD_ST[a.status] || ['', ''];
        const mine = d && (d.actions || []);
        tb.append(button(icon('back'), 'ghost icon tb-back', () => { JS.aSel = null; JS.aDossier = null; JS.dossier = null; renderAudienceList(); renderAudienceDetail(); setShowWs(false); }, { title: 'Retour' }),
            h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, h('span', { class: 'tb-no' }, labelIn(conf().hearings, a.kind)), h('span', { class: `badge t-${tone}` }, l)), h('div', { class: 'tb-l2' }, `${dtFR(a.startsAt)} · ${a.room || 'salle à préciser'}`)));
        if (a.status === 'prevue' && isJustice()) {
            tb.append(h('div', { class: 'grp' },
                button([icon('check'), h('span', { class: 't' }, 'Tenue')], '', () => run(() => audienceAction(a, 'tenue'))),
                button([icon('calendar'), h('span', { class: 't' }, 'Renvoyer')], '', () => run(() => audienceAction(a, 'renvoyee'))),
                button([icon('ban'), h('span', { class: 't' }, 'Annuler')], 'danger', () => run(() => audienceAction(a, 'annulee')))));
        }
        tb.append(h('div', { class: 'spacer' }),
            ...(d ? [button([icon('folder'), h('span', { class: 't' }, 'Ouvrir le dossier')], 'primary keep-label', () => run(async () => { await setModule('dossiers'); await loadDossiers(); await selectDossier(d.id); }))] : []),
            closeBtn);
        fitBar(tb);

        const hearingCard = h('section', { class: 'card hero' },
            h('div', { class: 'hero-top' },
                h('div', { class: 'hero-main' },
                    h('div', { class: 'hero-no' }, `${a.number} · ${conf().tribunal || ''}`),
                    h('h2', { class: 'hero-title' }, labelIn(conf().hearings, a.kind)),
                    h('div', { class: 'hero-chips' }, chip(dtFR(a.startsAt), 'blue', 'calendar'), a.room && chip(a.room, '', 'scale'), a.note && chip(a.note, '', 'message'))),
                d && h('div', { class: 'hero-suspect' }, avatar(nameOf(d.suspect), 'lg'), h('div', {}, h('div', { class: 'hs-label' }, 'Prévenu(e)'), h('div', { class: 'hs-name' }, nameOf(d.suspect)), h('div', { class: 'hs-meta' }, d.infractions || '')))),
            d && pipeline(d));
        const body = [hearingCard];
        if (d && !d.limited) {
            body.push(h('div', { class: 'dgrid' }, h('div', { class: 'dcol' }, [decisionCard(d), timelineCard(d)].filter(Boolean)), h('div', { class: 'dcol side' }, [pvCard(d), defenseCard(d), mandatCard(d)].filter(Boolean))));
        } else if (!d) body.push(h('div', { class: 'muted-note' }, "Le dossier n'est pas accessible avec votre rôle."));
        box.replaceChildren(h('div', { class: 'djs' }, ...body));
        tick();
    }

    async function audienceFromList() {
        const res = await api('j_list', { view: 'todo' });
        const list = (res.list || []).filter((d) => ['parquet', 'instruction', 'audience'].includes(d.status));
        if (!list.length) return toast('Aucun dossier en cours de procédure à programmer.', 'info');
        const id = await dialog((finish) => ({
            title: 'Choisir un dossier', sub: 'Dossiers pouvant recevoir une audience', icon: 'folder',
            body: h('div', { class: 'pick-list' }, list.map((d) => h('button', { type: 'button', class: 'pick-row', onclick: () => finish(d.id) },
                h('div', { class: 'pick-main' }, h('b', {}, d.number), stBadge(d.status)), h('div', { class: 'pick-sub' }, `${d.title} · ${nameOf(d.suspect)}`), icon('arrow-right')))),
            foot: [button('Annuler', 'ghost', () => finish(null))],
        }));
        if (id) await audienceNew({ id, number: (list.find((d) => d.id === id) || {}).number });
    }

    async function mandatNew(d) {
        d = d || JS.dossier;
        const kinds = (conf().mandatKinds || []).filter((k) => (k.roles || []).includes(role()));
        const v = await formDialog({
            title: 'Décerner un mandat', sub: d.number, icon: 'badge', tone: 'danger', wide: true, okLabel: 'Décerner', okIcon: 'badge',
            intro: 'Le mandat est notifié aux enquêteurs et inscrit au fichier des personnes recherchées.',
            fields: [
                { key: 'kind', label: 'Nature du mandat', type: 'select', options: kinds.map((k) => [k.key, k.label]), span: 4 },
                { key: 'days', label: 'Validité (jours)', type: 'number', value: 30, min: 1, max: 60, span: 2 },
                { key: 'note', label: 'Motivation', type: 'textarea', rows: 3, span: 6, max: 400 },
                { section: 'Personne visée' },
                ...personFields(d.suspect || {}),
            ],
        });
        if (!v) return;
        await act('j_mandatSave', { kind: v.kind, days: v.days, note: v.note, person: pickPerson(v) }, 'Mandat décerné.');
    }

    async function mandatExec(m) {
        const v = await formDialog({
            title: 'Exécution du mandat', sub: labelIn(conf().mandatKinds, m.kind), icon: 'check', okLabel: 'Constater l\'exécution', okIcon: 'check',
            fields: [{ key: 'text', label: "Circonstances de l'exécution", type: 'textarea', rows: 4, span: 6, max: 400 }],
        });
        if (!v) return;
        const res = await api('j_mandatSet', { id: m.id, status: 'execute', text: v.text });
        if (!res.error) { toast('Mandat exécuté.', 'success'); await reloadDossier(); }
    }

    async function mandatCancel(m) {
        if (!(await confirmDialog('Annuler le mandat', `${labelIn(conf().mandatKinds, m.kind)} visant ${nameOf(m.person)}.`, 'Annuler le mandat', true))) return;
        const res = await api('j_mandatSet', { id: m.id, status: 'annule', text: '' });
        if (!res.error) { toast('Mandat annulé.', 'success'); await reloadDossier(); }
    }

    function peineRow(kind, onRemove) {
        const kinds = conf().peineKinds || [];
        const sel = h('select', {}, kinds.map((k) => h('option', { value: k.key, selected: k.key === kind }, k.label)));
        const amount = h('input', { type: 'number', min: 0, step: 50, placeholder: 'Montant (€)' });
        const months = h('input', { type: 'number', min: 1, step: 1, placeholder: 'Mois' });
        const hours = h('input', { type: 'number', min: 1, step: 1, placeholder: 'Heures' });
        const text = h('input', { type: 'text', placeholder: 'Précisions', maxlength: 200 });
        const sursis = h('input', { type: 'checkbox' });
        const sursisLbl = h('label', { class: 'check' }, sursis, h('span', {}, 'Avec sursis'));
        const slot = h('div', { class: 'peine-vals' });
        const sync = () => {
            const k = sel.value;
            const parts = k === 'amende' ? [amount, sursisLbl] : k === 'prison' ? [months, sursisLbl] : k === 'permis' ? [months, sursisLbl] : k === 'tig' ? [hours] : [text];
            slot.replaceChildren(...parts);
        };
        sel.addEventListener('change', sync);
        sync();
        const row = h('div', { class: 'peine-row' }, sel, slot, h('button', { type: 'button', class: 'iconbtn', title: 'Retirer', onclick: () => onRemove(row) }, icon('x')));
        row.read = () => {
            const k = sel.value;
            const o = { kind: k };
            if (k === 'amende') { o.amount = Number(amount.value) || 0; o.sursis = sursis.checked; }
            else if (k === 'prison' || k === 'permis') { o.months = Number(months.value) || 0; o.sursis = sursis.checked; }
            else if (k === 'tig') o.hours = Number(hours.value) || 0;
            else o.text = text.value.trim();
            return o;
        };
        return row;
    }

    async function judge() {
        const d = JS.dossier;
        const aud = (d.audiences || []).find((a) => a.status === 'prevue');
        const v = await dialog((finish) => {
            const mode = h('select', {}, [['statuer', 'Statuer maintenant'], ['delibere', 'Mettre en délibéré']].map(([k, l]) => h('option', { value: k }, l)));
            const verdict = h('select', {}, [['culpabilite', 'Déclaré(e) coupable'], ['relaxe', 'Relaxe'], ['dispense', 'Dispense de peine']].map(([k, l]) => h('option', { value: k }, l)));
            const list = h('div', { class: 'peine-list' });
            const wrap = h('div', { class: 'field c6' }, h('label', {}, 'Peines prononcées'), list,
                h('button', { type: 'button', class: 'btn sm', onclick: () => list.append(peineRow('prison', (r) => r.remove())) }, icon('plus'), 'Ajouter une peine'));
            list.append(peineRow('prison', (r) => r.remove()));
            const motifs = h('textarea', { rows: 5, placeholder: 'Motivation de la décision…', maxlength: 3000 });
            const dlbDate = h('input', { type: 'datetime-local', value: defaultDT(3, 14) });
            const verdictBox = h('div', { class: 'field c6' }, h('label', {}, 'Décision'), verdict);
            const dlbBox = h('div', { class: 'field c6 hidden' }, h('label', {}, 'Décision attendue le'), dlbDate,
                h('div', { class: 'hint' }, 'Une audience de délibéré est inscrite au rôle à cette date ; la décision sera rendue à ce moment-là.'));
            const submit = button([icon('gavel'), 'Prononcer'], 'primary', () => {
                if (mode.value === 'delibere') {
                    const ts = toTs(dlbDate.value);
                    if (!ts) return toast('Indiquez la date du délibéré.', 'error');
                    return finish({ mode: 'delibere', startsAt: ts, motifs: motifs.value });
                }
                const peines = verdict.value === 'culpabilite' ? [...list.children].map((r) => r.read()) : [];
                if (verdict.value === 'culpabilite' && !peines.length) return toast('Prononcez au moins une peine.', 'error');
                return finish({ mode: 'statuer', verdict: verdict.value, peines, motifs: motifs.value });
            });
            const sync = () => {
                const dl = mode.value === 'delibere';
                verdictBox.classList.toggle('hidden', dl);
                dlbBox.classList.toggle('hidden', !dl);
                wrap.classList.toggle('hidden', dl || verdict.value !== 'culpabilite');
                submit.lastChild.textContent = dl ? 'Mettre en délibéré' : 'Prononcer';
            };
            mode.addEventListener('change', sync);
            verdict.addEventListener('change', sync);
            return {
                title: 'Rendre la décision', sub: `${d.number} — ${nameOf(d.suspect)}`, icon: 'gavel', wide: true,
                body: [h('div', { class: 'intro' }, 'Vous pouvez statuer immédiatement ou mettre l\u2019affaire en délibéré à la date de votre choix. Une condamnation est inscrite au casier judiciaire.'),
                    h('div', { class: 'form-grid' },
                        h('div', { class: 'field c6' }, h('label', {}, 'Mode'), mode), verdictBox, dlbBox, wrap,
                        h('div', { class: 'field c6' }, h('label', {}, 'Motifs'), motifs))],
                foot: [button('Annuler', 'ghost', () => finish(null)), submit],
            };
        });
        if (v) await act('j_judge', { ...v, audienceId: aud && aud.id }, v.mode === 'delibere' ? 'Affaire mise en délibéré.' : 'Jugement rendu.');
    }

    const KIND_LABEL = { culpabilite: 'Condamnation', contravention: 'Contravention', mention: 'Mention', avertissement: 'Avertissement' };

    async function casierSearch(keepSel) {
        const c = JS.casier;
        const res = await api('j_casier', { nom: c.nom, prenom: c.prenom, naissance: c.naissance });
        if (res.error) return false;
        c.results = res.list || [];
        c.meta = { limited: !!res.limited, canAdd: !!res.canAdd, canDelete: !!res.canDelete };
        c.sel = keepSel != null && c.results[keepSel] ? keepSel : (c.results.length === 1 ? 0 : null);
        c.searched = true;
        return true;
    }

    function renderCasierSide() {
        const side = $('#side-j');
        const limited = !!(info().casierLimited || (JS.casier.meta && JS.casier.meta.limited));
        const nom = h('input', { type: 'text', placeholder: 'Nom', value: JS.casier.nom, maxlength: 60, autocomplete: 'off' });
        const prenom = h('input', { type: 'text', placeholder: 'Prénom', value: JS.casier.prenom, maxlength: 60, autocomplete: 'off' });
        const naiss = h('input', { type: 'text', placeholder: 'Naissance JJ/MM/AAAA', value: JS.casier.naissance, maxlength: 20, autocomplete: 'off' });
        const go = () => run(async () => {
            JS.casier.nom = nom.value.trim(); JS.casier.prenom = prenom.value.trim(); JS.casier.naissance = naiss.value.trim();
            if (!(await casierSearch())) return;
            renderCasierSide();
            renderCasierDoc();
            setShowWs(JS.casier.sel !== null);
        });
        for (const i of [nom, prenom, naiss]) i.addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); });
        const results = JS.casier.results;
        side.replaceChildren(
            h('div', { class: 'side-title' },
                h('div', { class: 'side-h' }, limited ? 'Fichier des personnes' : 'Casier & fichier des personnes'),
                h('div', { class: 'side-sub' }, 'Identité, permis, PV et antécédents · consultation tracée')),
            h('div', { class: 'archive-filters' }, nom, prenom, naiss, button([icon('search'), 'Rechercher'], 'primary block', go)),
            h('div', { class: 'list-head' }, h('span', {}, 'Résultats'), h('span', { class: 'count' }, results ? results.length : 0)),
            h('div', { class: 'archive-list' }, !results ? h('div', { class: 'list-empty' }, 'Saisissez un nom', h('br'), 'pour rechercher une personne.')
                : !results.length ? h('div', { class: 'list-empty' }, 'Aucune personne ne correspond.')
                : results.map((r, i) => h('div', { class: `item citem${JS.casier.sel === i ? ' active' : ''}`, onclick: () => { JS.casier.sel = i; renderCasierSide(); renderCasierDoc(); setShowWs(true); } },
                    h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, nameOf(r.person)), r.wanted ? h('span', { class: 'badge t-danger' }, 'Recherché') : null),
                    h('div', { class: 'item-sub' }, [r.person.naissance ? `Né(e) le ${r.person.naissance}` : 'Naissance inconnue', r.age != null ? `${r.age} ans` : null].filter(Boolean).join(' · ')),
                    h('div', { class: 'item-chips' },
                        r.game ? chip('Citoyen', 'blue', 'user-check') : null,
                        limited ? null : (r.sentences.length ? chip(`${r.sentences.length} inscription${r.sentences.length > 1 ? 's' : ''}`, 'warn', 'gavel') : chip('Aucun antécédent', 'ok', 'check')),
                        r.pvs.length ? chip(`${r.pvs.length} PV`, '', 'file') : null,
                        r.dossiers.length ? chip(`${r.dossiers.length} en cours`, 'blue', 'folder') : null)))));
    }

    function addInscription(r) {
        return dialog((finish) => {
            const kind = h('select', {}, [['condamnation', 'Condamnation'], ['contravention', 'Contravention'], ['mention', 'Mention'], ['avertissement', 'Avertissement']].map(([k, l]) => h('option', { value: k }, l)));
            const dt = h('input', { type: 'date', value: new Date().toISOString().slice(0, 10) });
            const inf = h('input', { type: 'text', maxlength: 300, placeholder: 'Ex. : Conduite sans permis, vol aggravé…' });
            const juri = h('input', { type: 'text', maxlength: 120, placeholder: conf().tribunal || 'Juridiction ou service', value: '' });
            const peine = h('input', { type: 'text', maxlength: 200, placeholder: 'Ex. : 2 mois avec sursis, amende de 450 €…' });
            const fld = (l, cls, el) => h('div', { class: `field ${cls}` }, h('label', {}, l), el);
            return {
                title: 'Ajouter une inscription', sub: nameOf(r.person), icon: 'gavel', wide: true,
                body: [h('div', { class: 'intro' }, 'L\u2019inscription sera ajoutée au casier de cette personne et visible lors de toute recherche.'),
                    h('div', { class: 'form-grid' }, fld('Type', 'c3', kind), fld('Date', 'c3', dt), fld('Infraction / motif', 'c6', inf), fld('Juridiction ou service', 'c3', juri), fld('Sanction', 'c3', peine))],
                foot: [button('Annuler', 'ghost', () => finish(null)), button([icon('plus'), 'Inscrire'], 'primary', () => {
                    if (!inf.value.trim()) return toast('Indiquez l\u2019infraction ou le motif.', 'error');
                    finish({ kind: kind.value, at: Math.floor(new Date(`${dt.value}T12:00:00`).getTime() / 1000), infraction: inf.value, juridiction: juri.value, peine: peine.value });
                })],
            };
        });
    }

    function renderCasierDoc() {
        const tb = $('#jtoolbar');
        const box = $('#jscroll');
        tb.replaceChildren();
        const r = JS.casier.results && JS.casier.sel !== null ? JS.casier.results[JS.casier.sel] : null;
        const closeBtn = button(icon('x'), 'ghost icon', () => run(requestClose), { title: 'Fermer (Échap)' });
        if (!r) {
            tb.append(h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, 'Fichier des personnes'), h('div', { class: 'tb-l2' }, 'Aucune personne sélectionnée')), h('div', { class: 'spacer' }), closeBtn);
            box.replaceChildren(emptyState('user-search', JS.casier.searched ? 'Sélectionnez une personne' : 'Rechercher une personne', JS.casier.searched ? 'Choisissez un résultat dans la liste.' : 'Saisissez au minimum le nom de famille dans le panneau de gauche.'));
            return;
        }
        const meta = JS.casier.meta || {};
        const idx = JS.casier.sel;
        const p = r.person;
        const limited = !!r.limited;
        tb.append(button(icon('back'), 'ghost icon tb-back', () => { JS.casier.sel = null; renderCasierSide(); renderCasierDoc(); setShowWs(false); }, { title: 'Retour' }),
            h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, nameOf(p)), h('div', { class: 'tb-l2' }, limited ? 'Fiche d\u2019identification' : 'Fiche personne & casier judiciaire')),
            h('div', { class: 'spacer' }),
            button([icon('printer'), 'Imprimer'], '', () => run(async () => {
                const res = await api('j_print', { doc: 'casier', person: { nom: p.nom, prenom: p.prenom, naissance: p.naissance } });
                if (res.error) return;
                toast('Fiche imprimée : elle est dans votre inventaire.', 'success');
                if (res.preview) showDocument(res.preview);
            }), { title: 'Imprimer cette fiche' }),
            meta.canAdd ? button([icon('plus'), 'Ajouter une inscription'], 'primary', () => run(async () => {
                const v = await addInscription(r);
                if (!v) return;
                const res = await api('j_casierAdd', { person: { nom: p.nom, prenom: p.prenom, naissance: p.naissance }, ...v });
                if (res.error) return;
                toast('Inscription ajoutée au casier.', 'success');
                if (await casierSearch(idx)) { renderCasierSide(); renderCasierDoc(); }
            })) : null,
            closeBtn);

        const stat = (n, l, cls = '') => h('div', { class: `pstat ${cls}` }, h('b', {}, String(n)), h('span', {}, l));
        const licenseChips = [];
        if (r.game) {
            if (r.licenses) {
                licenseChips.push(r.driving ? chip('Permis de conduire', 'ok', 'check') : chip('Pas de permis de conduire', '', 'ban'));
                r.licenses.filter((l) => !/^drive/.test(l.type)).forEach((l) => licenseChips.push(chip(l.label || l.type, 'blue', 'badge')));
            } else licenseChips.push(chip('Permis non consultables', '', 'info'));
        }
        const identity = h('section', { class: 'pcard' },
            h('div', { class: 'pavatar' }, initials(`${p.prenom || ''} ${p.nom || ''}`)),
            h('div', { class: 'pmain' },
                h('div', { class: 'pname' }, nameOf(p), r.wanted ? h('span', { class: 'badge t-danger' }, 'Recherché') : null),
                h('div', { class: 'pmeta' }, [p.naissance ? `Né(e) le ${p.naissance}` : null, r.age != null ? `${r.age} ans` : null, p.sexe, p.taille ? `${p.taille} cm` : null, p.nationalite].filter(Boolean).join(' · ') || 'Identité partiellement renseignée'),
                h('div', { class: 'pchips' },
                    r.game ? chip('Citoyen enregistré', 'blue', 'user-check') : chip('Hors fichier population', '', 'user-search'),
                    ...licenseChips,
                    limited ? null : (r.sentences.length ? null : chip('Aucun antécédent', 'ok', 'check')))));

        const stats = h('div', { class: 'pstats' },
            limited ? null : stat(r.sentences.length, 'Inscriptions', r.sentences.length ? 'warn' : ''),
            stat(r.pvs.length, 'Procès-verbaux'),
            limited ? null : stat(r.dossiers.length, 'Procédures en cours', r.dossiers.length ? 'blue' : ''),
            limited ? null : stat(r.mandats.length, 'Mandats actifs', r.mandats.length ? 'danger' : ''));

        const sec = (title, n, body) => h('section', { class: 'psec' }, h('h4', {}, title, n != null ? h('span', { class: 'set-n' }, String(n)) : null), body);
        const mandats = r.mandats.map((m) => h('div', { class: 'cs-alert' }, icon('alert'),
            h('div', {}, h('b', {}, labelIn(conf().mandatKinds, m.kind)), h('span', {}, ` — ${m.issuerRole || m.issuedBy} · dossier ${m.dossierNo} · jusqu\u2019au ${m.expiresAt ? dateFR(m.expiresAt) : '—'}`))));
        const sentences = r.sentences.map((s) => h('div', { class: 'cs-row' },
            h('div', { class: 'cs-date' }, dateFR(s.at)),
            h('div', { class: 'cs-main' },
                h('div', { class: 'cs-juri' }, s.juridiction, ' ', chip(KIND_LABEL[s.kind || s.verdict] || 'Inscription', s.manual ? '' : 'warn')),
                h('div', { class: 'cs-inf' }, s.infraction || 'Infraction non précisée'),
                (s.peines || []).length ? h('ul', { class: 'peines' }, s.peines.map((x) => h('li', {}, peineLabel(x)))) : null,
                h('div', { class: 'cs-ref' }, s.manual ? `Inscription manuelle · ${s.magistrat}` : `Dossier ${s.dossierNo} · ${s.magistrat}`)),
            meta.canDelete && s.manual ? button(icon('trash'), 'ghost icon sm', () => run(async () => {
                if (!(await confirmDialog('Supprimer l\u2019inscription', 'Cette inscription manuelle sera retirée du casier.', 'Supprimer', true))) return;
                const res = await api('j_casierDelete', { id: s.id });
                if (res.error) return;
                toast('Inscription supprimée.', 'success');
                if (await casierSearch(idx)) { renderCasierSide(); renderCasierDoc(); }
            }), { title: 'Supprimer' }) : null));
        const pvs = r.pvs.map((x) => h('div', { class: 'pv-row', onclick: () => run(() => openPv(x.id)), title: 'Ouvrir le procès-verbal' },
            h('span', { class: 'pv-no' }, x.number),
            h('span', { class: 'pv-ty' }, x.typeLabel, x.objet ? h('small', {}, x.objet) : null),
            h('span', { class: 'pv-org' }, x.orgShort),
            h('span', { class: 'pv-dt' }, dateFR(x.at))));
        const dossiers = r.dossiers.map((d) => h('div', { class: 'cs-proc' }, stBadge(d.status), h('span', {}, `${d.number} — ${d.title}`)));

        box.replaceChildren(h('div', { class: 'djs narrow pfile' },
            identity, stats,
            mandats.length ? sec('Mandats en vigueur', mandats.length, mandats) : null,
            limited ? null : sec('Casier judiciaire', r.sentences.length, sentences.length ? sentences : h('p', { class: 'cs-none' }, 'Néant \u2014 aucune inscription au casier.')),
            sec('Procès-verbaux', r.pvs.length, pvs.length ? pvs : h('p', { class: 'cs-none' }, 'Aucun procès-verbal visible pour cette personne.')),
            dossiers.length ? sec('Procédures en cours', dossiers.length, dossiers) : null,
            h('footer', { class: 'paper-foot' }, `Fiche éditée le ${dtFR(nowTs())} par ${S.me.name || ''} · Consultation tracée · Document confidentiel`)));
    }

    const DU = { view: 'me', period: 'week', state: null, all: null, sel: null, member: null, q: '', timer: null, tick: 0 };
    const PERIODS = [['day', "Aujourd'hui"], ['week', 'Semaine'], ['month', 'Mois'], ['total', 'Total']];
    const fmtHM = (s) => {
        s = Math.max(0, Math.round(s));
        const hh = Math.floor(s / 3600), mm = Math.floor((s % 3600) / 60);
        return hh ? `${hh} h ${pad(mm)}` : `${mm} min`;
    };
    const dutyJobLabel = () => (DU.state && DU.state.jobLabel) || (info().duty || {}).jobLabel || info().jobLabel || '';

    function startDutyTimer() {
        if (DU.timer) return;
        DU.timer = setInterval(() => {
            document.querySelectorAll('[data-since]').forEach((el) => { el.textContent = hms(nowTs() - Number(el.dataset.since)); });
            if (JS.module === 'pointeuse' && ++DU.tick % 30 === 0) loadDuty(true);
        }, 1000);
    }

    async function loadDuty(silent) {
        const res = silent ? await post('request', { name: 'duty_state', payload: {} }) : await api('duty_state', {});
        if (!res || res.error) return;
        if (JS.module !== 'pointeuse') return;
        DU.state = res;
        if (!res.canAll) { DU.view = 'me'; DU.all = null; DU.sel = null; DU.member = null; }
        if (DU.view === 'all' && res.canAll) {
            const a = silent ? await post('request', { name: 'duty_all', payload: {} }) : await api('duty_all', {});
            if (a && !a.error) DU.all = a.list;
            if (DU.sel) {
                const m = await post('request', { name: 'duty_member', payload: { id: DU.sel } });
                if (m && !m.error) DU.member = m;
            }
        }
        if (JS.module !== 'pointeuse') return;
        renderDuty();
    }

    async function dutyToggle() {
        const res = await api('duty_toggle', {});
        if (res.error) return;
        toast(res.on ? 'Service pris. Bon courage !' : `Service terminé — ${fmtHM(res.session || 0)}.`, 'success');
        await loadDuty();
    }

    async function dutySetView(v) {
        DU.view = v;
        DU.sel = null;
        DU.member = null;
        await loadDuty();
    }

    async function dutySelect(id) {
        const res = await api('duty_member', { id });
        if (res.error) return;
        DU.sel = id;
        DU.member = res;
        renderDuty();
        setShowWs(true);
    }

    async function dutyForce(m) {
        if (!(await confirmDialog('Mettre fin au service', `Le service de ${m.name} sera terminé immédiatement et l'agent en sera informé.`, 'Mettre fin au service', true))) return;
        const res = await api('duty_force', { id: m.id });
        if (res.error) return;
        toast('Service terminé.', 'success');
        await loadDuty();
    }

    function renderDutySide() {
        const side = $('#side-j');
        side.replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Pointeuse de service'), h('div', { class: 'side-sub' }, dutyJobLabel())),
            h('div', { id: 'dview' }),
            h('div', { id: 'dsearch' }),
            h('div', { class: 'list-head', id: 'dhead' }, h('span', { id: 'dlist-t' }, ''), h('span', { class: 'count', id: 'dcount' }, '0')),
            h('div', { class: 'archive-list', id: 'dlist' }));
    }

    function sessionRow(x) {
        const open = x['end'] == null;
        const meta = [x.auto ? 'clôturé automatiquement' : '', x.endedBy ? `terminé par ${x.endedBy}` : ''].filter(Boolean).join(' · ');
        return h('div', { class: `dsess${open ? ' open' : ''}` },
            h('div', { class: 'dsess-d' }, h('b', {}, dateFR(x.start).slice(0, 5)), h('span', {}, DAYS[new Date(x.start * 1000).getDay()].slice(0, 3))),
            h('div', { class: 'dsess-m' },
                h('div', { class: 'dsess-t' }, `${timeFR(x.start)} → ${open ? 'en cours' : timeFR(x['end'])}`),
                meta ? h('div', { class: 'dsess-s' }, meta) : null),
            h('div', { class: 'dsess-r' },
                open ? h('span', { class: 'dsess-dur', 'data-since': x.start }, hms(nowTs() - x.start)) : h('span', { class: 'dsess-dur' }, fmtHM(x.secs)),
                open ? h('span', { class: 'badge t-ok' }, 'En cours') : (x.auto ? h('span', { class: 'badge t-warn' }, 'Auto') : null)));
    }

    function dutyWeekCard() {
        const s = DU.state;
        const t0 = new Date();
        t0.setHours(0, 0, 0, 0);
        const today = t0.getTime() / 1000;
        const days = [];
        for (let i = 6; i >= 0; i--) {
            const a = today - i * 86400, b = a + 86400;
            let sec = 0;
            for (const x of s.sessions) sec += Math.max(0, Math.min(x['end'] || nowTs(), b) - Math.max(x.start, a));
            days.push({ a, sec });
        }
        const max = Math.max(3600, ...days.map((d) => d.sec));
        const sum = days.reduce((n, d) => n + d.sec, 0);
        return h('div', { class: 'dweek' },
            h('div', { class: 'dweek-h' }, h('span', {}, '7 derniers jours'), h('b', {}, fmtHM(sum))),
            h('div', { class: 'dweek-bars' }, days.map((d) => h('div', { class: `dw${d.a === today ? ' today' : ''}`, title: fmtHM(d.sec) },
                h('div', { class: 'dw-v' }, d.sec ? `${(d.sec / 3600).toFixed(1).replace('.0', '')}h` : ''),
                h('div', { class: 'dw-bar' }, h('i', { style: `height:${Math.max(d.sec ? 4 : 0, Math.round(d.sec / max * 100))}%` })),
                h('div', { class: 'dw-d' }, DAYS[new Date(d.a * 1000).getDay()].charAt(0).toUpperCase())))),
            h('div', { class: 'dweek-f' }, h('span', {}, 'Moyenne par jour travaillé'), h('b', {}, fmtHM(sum / Math.max(1, days.filter((d) => d.sec > 0).length)))));
    }

    function renderDutyChrome() {
        const s = DU.state;
        if (!s || !$('#dview')) return;
        $('#dview').replaceChildren(...(s.canAll ? [h('div', { class: 'archive-filters' }, h('div', { class: 'seg', style: 'grid-template-columns:repeat(2,1fr)' },
            [['me', 'Ma pointeuse'], ['all', 'Tout le monde']].map(([v, l]) => h('button', { type: 'button', class: DU.view === v ? 'on' : '', onclick: () => run(() => dutySetView(v)) }, l))))] : []));
        const box = $('#dlist');
        if (DU.view === 'all' && s.canAll) {
            $('#dsearch').replaceChildren(h('div', { class: 'archive-filters' }, h('label', { class: 'search' }, icon('search'),
                h('input', { type: 'text', placeholder: 'Rechercher un agent', maxlength: 60, value: DU.q, oninput: (e) => { DU.q = e.target.value; renderDutyMain(); } }))));
            const on = (DU.all || []).filter((m) => m.on);
            $('#dlist-t').textContent = 'En service maintenant';
            $('#dcount').textContent = on.length;
            box.replaceChildren(...(on.length ? on.map((m) => h('div', { class: `item${DU.sel === m.id ? ' active' : ''}`, onclick: () => run(() => dutySelect(m.id)) },
                h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, m.name), h('span', { class: 'badge t-ok' }, 'En service')),
                h('div', { class: 'item-sub' }, `${m.grade || '—'} · depuis ${timeFR(m.since)}`))) : [h('div', { class: 'list-empty' }, 'Personne en service.')]));
        } else {
            $('#dsearch').replaceChildren(dutyWeekCard());
            box.replaceChildren();
        }
        const showList = DU.view === 'all' && s.canAll;
        $('#dhead').classList.toggle('hidden', !showList);
        box.classList.toggle('hidden', !showList);
    }

    const dtile = (l, v, sub, cls = '') => h('div', { class: `dtile ${cls}` }, h('div', { class: 'dtile-l' }, l), h('div', { class: 'dtile-v' }, v), sub && h('div', { class: 'dtile-s' }, sub));

    function renderDutyMain() {
        const s = DU.state;
        const tb = $('#jtoolbar');
        const box = $('#jscroll');
        if (!s) return;
        const closeBtn = button(icon('x'), 'ghost icon', () => run(requestClose), { title: 'Fermer (Échap)' });
        tb.replaceChildren();
        const all = DU.view === 'all' && s.canAll;
        const sel = all && DU.sel && DU.member ? (DU.all || []).find((m) => m.id === DU.sel) || { id: DU.sel, name: '—' } : null;
        tb.append(button(icon('back'), 'ghost icon tb-back', () => { if (sel) { DU.sel = null; DU.member = null; renderDuty(); } else setShowWs(false); }, { title: 'Retour' }),
            h('div', { class: 'tb-title' },
                h('div', { class: 'tb-l1' }, h('span', { class: 'tb-no' }, sel ? sel.name : all ? 'Effectifs du service' : 'Ma pointeuse'), s.on && !all ? h('span', { class: 'badge t-ok' }, 'En service') : null),
                h('div', { class: 'tb-l2' }, sel ? 'Détail des pointages' : dutyJobLabel())),
            h('div', { class: 'spacer' }));
        if (s.canAll) {
            tb.append(all ? button([icon('clock'), h('span', { class: 't' }, 'Ma pointeuse')], '', () => run(() => dutySetView('me')), { title: 'Ma pointeuse' })
                : button([icon('users'), h('span', { class: 't' }, 'Voir tout le monde')], 'primary keep-label', () => run(() => dutySetView('all')), { title: 'Voir tout le monde' }));
        }
        tb.append(closeBtn);
        fitBar(tb);

        if (!all) {
            const secs = (k) => (s.secs[k] || 0) + (s.on ? Math.max(0, nowTs() - s.at) : 0);
            const hero = h('section', { class: `card hero dhero ${s.on ? 'on' : 'off'}` },
                h('div', { class: 'dhero-in' },
                    h('div', { class: 'dhero-st' }, h('span', { class: 'ddot' }), s.on ? 'En service' : 'Hors service'),
                    s.on ? h('div', { class: 'dhero-t', 'data-since': s.since }, hms(nowTs() - s.since)) : h('div', { class: 'dhero-t idle' }, '00:00:00'),
                    h('div', { class: 'dhero-s' }, s.on ? `Service pris à ${timeFR(s.since)} · ${dutyJobLabel()}` : `Vous n'êtes pas en service · ${dutyJobLabel()}`),
                    button([icon(s.on ? 'ban' : 'check'), s.on ? 'Terminer mon service' : 'Prendre mon service'], s.on ? 'solid-danger dhero-btn' : 'primary dhero-btn', () => run(dutyToggle))));
            box.replaceChildren(h('div', { class: 'djs' }, hero,
                h('div', { class: 'dtiles' }, PERIODS.map(([k, l]) => dtile(l, fmtHM(k === 'total' ? secs(k) : secs(k)), k === 'total' ? `${s.count} pointage${s.count > 1 ? 's' : ''}` : null))),
                card('Historique', 'clock', s.sessions.length ? h('div', { class: 'dsess-list' }, s.sessions.slice(0, 20).map(sessionRow)) : h('div', { class: 'muted-note' }, 'Aucun pointage pour le moment.'), null, '')));
            return;
        }
        if (sel) return renderDutyMember(box, sel);

        const q = DU.q.trim().toLowerCase();
        const p = DU.period;
        const rows = (DU.all || []).filter((m) => !q || m.name.toLowerCase().includes(q) || (m.grade || '').toLowerCase().includes(q))
            .sort((a, b) => (b[p] - a[p]) || (Number(b.on) - Number(a.on)) || a.name.localeCompare(b.name));
        const everyone = DU.all || [];
        const onCount = everyone.filter((m) => m.on).length;
        const totalP = everyone.reduce((a, m) => a + (m[p] || 0), 0);
        const active = everyone.filter((m) => (m[p] || 0) > 0).length;
        const pl = (PERIODS.find((x) => x[0] === p) || [])[1];
        const seg = h('div', { class: 'seg dperiod' }, PERIODS.map(([k, l]) => h('button', { type: 'button', class: p === k ? 'on' : '', onclick: () => { DU.period = k; renderDutyMain(); } }, l)));
        const head = h('div', { class: 'dtr dth' }, h('div', {}, 'Agent'), h('div', {}, 'Statut'), ...PERIODS.map(([k, l]) => h('div', { class: `n${p === k ? ' cur' : ''}` }, l)));
        const body = rows.length ? rows.map((m) => h('div', { class: `dtr${DU.sel === m.id ? ' sel' : ''}`, onclick: () => run(() => dutySelect(m.id)) },
            h('div', { class: 'dag' }, avatar(m.name), h('div', {}, h('div', { class: 'dag-n' }, m.name), h('div', { class: 'dag-g' }, m.grade || '—'))),
            h('div', {}, m.on ? h('span', { class: 'badge t-ok' }, `Depuis ${timeFR(m.since)}`) : h('span', { class: 'dlast' }, m.lastEnd ? ago(m.lastEnd) : '—')),
            ...PERIODS.map(([k]) => h('div', { class: `n${p === k ? ' cur' : ''}${!m[k] ? ' zero' : ''}` }, m[k] ? fmtHM(m[k]) : '—'))))
            : [h('div', { class: 'muted-note' }, everyone.length ? 'Aucun agent ne correspond.' : "Personne n'a encore pointé.")];
        box.replaceChildren(h('div', { class: 'djs' },
            h('div', { class: 'dtiles' },
                dtile('En service', String(onCount), `sur ${everyone.length} agent${everyone.length > 1 ? 's' : ''} ayant pointé`, onCount ? 'ok' : ''),
                dtile(`Temps cumulé · ${pl}`, fmtHM(totalP), 'tous agents confondus'),
                dtile('Agents actifs', String(active), pl)),
            card('Temps de service de chacun', 'users', h('div', { class: 'dtable' }, head, ...body), seg, 'dcard')));
    }

    function renderDutyMember(box, m) {
        const d = DU.member;
        const info1 = (DU.all || []).find((x) => x.id === m.id);
        const tiles = info1 ? PERIODS.map(([k, l]) => dtile(l, fmtHM(info1[k] || 0))) : [dtile('Total', fmtHM(d.secs.total))];
        box.replaceChildren(h('div', { class: 'djs' },
            h('section', { class: 'card hero' }, h('div', { class: 'hero-top' },
                h('div', { class: 'hero-suspect' }, avatar(m.name, 'lg'), h('div', {},
                    h('div', { class: 'hs-label' }, m.grade || 'Agent'), h('div', { class: 'hs-name' }, m.name),
                    h('div', { class: 'hs-meta' }, `${d.count} pointage${d.count > 1 ? 's' : ''} · ${dutyJobLabel()}`))),
                d.on ? h('div', { class: 'dmem-on' }, h('span', { class: 'badge t-ok' }, `En service depuis ${timeFR(d.since)}`),
                    button([icon('ban'), 'Forcer la fin de service'], 'danger', () => run(() => dutyForce(m)))) : h('span', { class: 'badge t-grey' }, 'Hors service'))),
            h('div', { class: 'dtiles' }, tiles),
            card('Pointages', 'clock', d.sessions.length ? h('div', { class: 'dsess-list' }, d.sessions.map(sessionRow)) : h('div', { class: 'muted-note' }, 'Aucun pointage.'), null, '')));
    }

    function renderDuty() {
        renderDutyChrome();
        renderDutyMain();
        tick();
    }

    async function openCategory(keys, first) {
        JS.cat = keys;
        if (JS.module === 'pv' && !(await discardOk())) return;
        const mods = info().modules || [];
        const ok = (k) => (k === 'pv' ? hasPv() : mods.includes(k));
        const target = first && ok(first) ? first : keys.find(ok);
        if (!target) return;
        if (target === JS.module) { applyModuleLayout(); }
        else await setModule(target);
        renderNav();
    }
    function registerModule(k, impl) { EXT[k] = impl; }
    const showHome = () => typeof Tablette !== 'undefined' && Tablette.home();
    const hideHome = () => typeof Tablette !== 'undefined' && Tablette.hideHome();
    $('#btn-home').addEventListener('click', () => run(async () => {
        if (JS.module === 'pv' && !(await discardOk())) return;
        showHome();
    }));

    function onOpen(data, fromOpen) {
        S.justice = data.justice || null;
        const mods = (info().modules || []);
        const start = data.module && data.module !== 'pv' && mods.includes(data.module) ? data.module : null;
        JS.module = 'pv';
        JS.cat = null;
        JS.dossier = null;
        JS.aSel = null;
        DU.view = 'me'; DU.sel = null; DU.member = null; DU.all = null; DU.state = null;
        JS.casier = { nom: '', prenom: '', naissance: '', results: null, sel: null, searched: false, meta: {} };
        JS.filters = { q: '', status: '', view: '', mine: false };
        renderNav();
        applyModuleLayout();
        decorateHeader();
        if (start) setModule(start);
        else if (fromOpen && typeof Tablette !== 'undefined') Tablette.start(data);
        else hideHome();
    }

    async function onRefresh(data) {
        if (JS.module === 'dossiers') {
            if (JS.dossier && data && JS.dossier.id === data.id) await reloadDossier();
            else {
                const list = await post('request', { name: 'j_list', payload: JS.filters });
                if (list && list.list) { JS.list = list.list; renderDossierList(); }
            }
        } else if (JS.module === 'audiences') await loadAudiences();
    }

    const available = () => !!(S.justice && S.justice.role);

    async function gotoDossier(id) {
        await setModule('dossiers');
        await loadDossiers();
        await selectDossier(id);
    }

    const kit = {
        JS, info, conf, role, personFields, pickPerson, formDialog, card, miniBtn, emptyState, avatar, dateFR, timeFR, dtFR, ago, fmtHM, hms, setShowWs, fitBar, defaultDT, toTs, dtLocal, nowTs, orgName, pad,
    };
    return { hasPv, kit, openCategory, registerModule, showHome, hideHome, onOpen, onRefresh, openFromPv, decorateHeader, available, module: () => JS.module, setModule, newDossier, gotoDossier, gotoPv: openPv, casierAdd: async (person) => { const v = await addInscription({ person }); if (!v) return false; const res = await api('j_casierAdd', { person, ...v }); if (res.error) return false; toast('Inscription ajoutée au casier.', 'success'); return true; } };
})();

const JusticeMock = (() => {
    const H = 3600;
    const D = 86400;
    const now = () => Math.floor(Date.now() / 1000);
    const copy = (o) => JSON.parse(JSON.stringify(o));
    const norm = (s) => String(s || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().replace(/[^a-z0-9]/g, '');
    const digits = (s) => String(s || '').replace(/\D/g, '');
    const fail = (error) => ({ error });
    const YY = String(new Date().getFullYear()).slice(2);

    const USERS = {
        police: { id: 'opj1', name: 'Arnaud RYCKEWAERT', org: 'police', grade: 5, label: 'Brigadier-Chef' },
        police_chef: { id: 'chef1', name: 'Paul LEFÈVRE', org: 'police', grade: 6, boss: true, label: 'Commissaire de Police' },
        gendarmerie: { id: 'gn1', name: 'Julie MARCHAND', org: 'gendarmerie', grade: 5, label: 'Adjudant' },
        municipale: { id: 'pm1', name: 'Karim BENSAÏD', org: 'municipale', grade: 0, label: 'Agent de police municipale' },
        municipale_apj: { id: 'pm2', name: 'Sophie LEGRAND', org: 'municipale', grade: 2, label: 'Brigadier-chef principal' },
        gendarmerie_chef: { id: 'gnchef1', name: 'Thierry LAMBERT', org: 'gendarmerie', grade: 6, boss: true, label: 'Colonel' },
        parquet: { id: 'sub1', name: 'Hélène MARTIN', role: 'parquet', label: 'Substitut du Procureur' },
        procureur: { id: 'proc1', name: 'Édouard VASSEUR', role: 'parquet', chief: true, label: 'Procureur de la République' },
        siege: { id: 'juge1', name: 'Marc DUBOIS', role: 'siege', label: 'Juge' },
        president: { id: 'pres1', name: 'Anne CHARPENTIER', role: 'siege', chief: true, boss: true, label: 'Président du Tribunal judiciaire' },
        greffier: { id: 'greff1', name: 'Camille ROUSSEAU', role: 'greffier', label: 'Greffier' },
        avocat: { id: 'av1', name: 'Alice BERNARD', role: 'avocat', label: 'Avocat' },
        batonnier: { id: 'bat1', name: 'Louis FAURE', role: 'avocat', boss: true, label: 'Bâtonnier' },
    };
    const LAWYERS = [
        { id: 21, key: 'av1', name: 'Alice BERNARD' },
        { id: 22, key: 'av2', name: 'Bruno LEROY' },
        { id: 23, key: 'av3', name: 'Nadia SAIDI' },
    ];
    const SHARED = { police: ['gendarmerie'], gendarmerie: ['police'] };
    const AVOCAT_KEYS = { av1: 'av1', av2: 'av2', av3: 'av3', bat1: 'bat1' };

    let cur = 'police';
    let conf = null;
    let dossiers = [];
    let casier = [];
    let seq = 0;
    let eseq = 0;
    let aseq = 0;
    let mseq = 0;
    let seeded = false;

    const U = () => USERS[cur];
    const isOpj = (u) => !!u.org;
    const isJustice = (u) => ['parquet', 'siege', 'greffier'].includes(u.role);
    const isMag = (u) => u.role === 'parquet' || u.role === 'siege';
    const nameOf = (p) => `${(p && p.prenom) || ''} ${((p && p.nom) || '').toUpperCase()}`.trim();
    const label = (list, key) => ((list || []).find((x) => x.key === key) || {}).label || key;
    const has = (d, k) => (d.actionsCache || []).includes(k);

    function ev(d, kind, u, text, vis = 'all', data = null, at = now()) {
        d.events.unshift({ id: ++eseq, kind, vis, author: u.name, authorId: u.id, role: u.label, text, data, at });
    }

    const gavActive = (d) => !!(d.gav && d.gav.status === 'active');
    const lawyerRow = (d, id) => d.lawyers.find((l) => l.id === id);

    function accessOf(u, d) {
        if (isOpj(u)) {
            if (d.org === u.org) return ['full'];
            if ((SHARED[u.org] || []).includes(d.org) && d.status !== 'enquete') return ['full'];
            return [null];
        }
        if (isJustice(u)) return [d.status !== 'enquete' || gavActive(d) ? 'full' : null];
        if (u.role === 'avocat') {
            const w = lawyerRow(d, u.id);
            if (w && w.status !== 'declined') return ['full', w];
            if (d.lawyerRequest && gavActive(d)) return ['limited', w];
        }
        return [null];
    }

    const canWrite = (u, d) => isOpj(u) && d.org === u.org;

    function actionsOf(u, d, access, w) {
        const a = new Set();
        const st = d.status;
        const open = ['parquet', 'instruction', 'audience'].includes(st);
        const active = gavActive(d);
        if (access === 'limited') {
            if (u.role === 'avocat') { a.add('accept'); if (u.boss) a.add('assign'); }
            return [...a];
        }
        if (canWrite(u, d)) {
            ['note', 'defense', 'mandatExec'].forEach((k) => a.add(k));
            if (u.boss && st === 'enquete') a.add('remove');
            if (st === 'enquete') {
                ['edit', 'link', 'transmit', 'designate'].forEach((k) => a.add(k));
                if (!active && (u.boss || u.grade >= 4)) a.add('gavPlace');
            }
            if (active) {
                ['gavRights', 'designate', 'gavLift'].forEach((k) => a.add(k));
                if ((u.boss || u.grade >= 4) && !d.gav.prolongPending && (d.gav.prolongations || 0) < 1) a.add('gavProlong');
            }
        }
        if (access === 'full' && (canWrite(u, d) || ['parquet', 'siege', 'greffier'].includes(u.role) || (u.role === 'avocat' && w && w.status === 'accepted'))) a.add('notify');
        if (u.role === 'parquet') {
            ['note', 'noteJustice', 'defense', 'mandat'].forEach((k) => a.add(k));
            if (st === 'parquet') ['take', 'prosecute', 'instruct', 'complement', 'dismiss'].forEach((k) => a.add(k));
            if (open) a.add('audienceNew');
            if (active) { a.add('gavLift'); if (d.gav.prolongPending) a.add('gavDecide'); }
            if (u.chief && (st === 'juge' || st === 'classe')) a.add('reopen');
        } else if (u.role === 'siege') {
            ['note', 'noteJustice', 'mandat'].forEach((k) => a.add(k));
            if (st === 'instruction') ['take', 'refer', 'nonlieu'].forEach((k) => a.add(k));
            if (open) a.add('audienceNew');
            if (st === 'audience') a.add('judge');
            if (u.chief && (st === 'juge' || st === 'classe')) a.add('reopen');
        } else if (u.role === 'greffier') {
            a.add('noteJustice');
            if (open) a.add('audienceNew');
        } else if (u.role === 'avocat' && w) {
            if (u.boss && d.lawyerRequest) a.add('assign');
            if (w.status === 'pending') a.add('respond');
            else if (w.status === 'accepted') {
                ['note', 'conclusions', 'interview'].forEach((k) => a.add(k));
                if (st !== 'classe' && st !== 'juge') a.add('liberty');
            }
        }
        return [...a];
    }

    const visible = (u, e) => {
        if (e.vis === 'private') return e.authorId === u.id;
        if (e.vis === 'justice') return isJustice(u);
        if (e.vis === 'police') return isOpj(u) || isMag(u);
        return true;
    };

    function light(d) {
        const g = d.gav;
        return {
            id: d.id, number: d.number, org: d.org, procedure: d.procedure, title: d.title, status: d.status, infractions: d.infractions,
            suspect: copy(d.suspect),
            gav: g ? { status: g.status, startedAt: g.startedAt, endsAt: g.endsAt, prolongations: g.prolongations || 0, prolongPending: !!g.prolongPending, outcome: g.outcome, endedAt: g.endedAt } : null,
            createdAt: d.createdAt, updatedAt: d.updatedAt, createdBy: d.createdBy, parquet: d.parquet, juge: d.juge,
            lawyerRequest: !!d.lawyerRequest,
            pvCount: d.links.length, lawyerCount: d.lawyers.filter((l) => l.status === 'accepted').length,
            nextAudience: (d.audiences.filter((a) => a.status === 'prevue' && a.startsAt >= now() - H).sort((x, y) => x.startsAt - y.startsAt)[0] || {}).startsAt,
        };
    }

    function full(u, d, access, w) {
        const o = light(d);
        o.actions = actionsOf(u, d, access, w);
        o.access = access;
        o.decision = copy(d.decision);
        o.myLawyer = w ? { status: w.status, kind: w.kind } : null;
        o.lawyers = []; o.pvs = []; o.audiences = []; o.mandats = []; o.events = [];
        if (access === 'limited') {
            o.procedure = ''; o.infractions = ''; o.limited = true;
            if (d.gav) o.gav.motif = d.gav.motif;
            return o;
        }
        if (d.gav) o.gav = copy(d.gav);
        o.lawyers = d.lawyers.filter((l) => l.status !== 'declined' || u.role !== 'avocat').map((l) => ({ name: l.name, kind: l.kind, status: l.status, by: l.by, at: l.at, mine: l.id === u.id }));
        for (const l of d.links) {
            const pv = Mock.pvById(l.pvId);
            if (!pv) continue;
            if (u.role === 'avocat' && !(l.defense && pv.status === 'closed')) continue;
            o.pvs.push({ id: pv.id, number: pv.number, type: pv.type, objet: pv.objet, status: pv.status, author: pv.author, org: pv.org, defense: !!l.defense });
        }
        o.audiences = copy(d.audiences).sort((a, b) => a.startsAt - b.startsAt);
        o.mandats = copy(d.mandats).map((m) => ({ ...m, status: m.status === 'actif' && m.expiresAt < now() ? 'expire' : m.status })).reverse();
        o.events = d.events.filter((e) => visible(u, e)).map((e) => ({ id: e.id, kind: e.kind, vis: e.vis, author: e.author, role: e.role, text: e.text, data: e.data, at: e.at, mine: e.authorId === u.id }));
        return o;
    }

    function load(id) {
        const d = dossiers.find((x) => x.id === Number(id));
        if (!d) return { err: 'Dossier introuvable.' };
        const [access, w] = accessOf(U(), d);
        if (!access) return { err: 'Accès refusé.' };
        return { d, access, w };
    }

    function guard(id, action) {
        const r = load(id);
        if (r.err) return r;
        if (!actionsOf(U(), r.d, r.access, r.w).includes(action)) return { err: "Cette action n'est pas possible pour votre rôle ou à ce stade de la procédure." };
        return r;
    }

    const touch = (d) => { d.updatedAt = now(); };
    const cleanPerson = (p) => ({
        civilite: p.civilite || 'M.', nom: String(p.nom || '').trim(), prenom: String(p.prenom || '').trim(), naissance: String(p.naissance || '').trim(),
        lieu_naissance: p.lieu_naissance || '', nationalite: p.nationalite || '', adresse: p.adresse || '', telephone: p.telephone || '', profession: p.profession || '',
    });

    function notifyToast(msg) {
        setTimeout(() => toast(`(aperçu) ${msg}`, 'info'), 400);
    }

    function newDossier(u, data, at = now()) {
        const d = {
            id: ++seq, number: `PROC-${YY}-${String(seq + 40).padStart(5, '0')}`, org: u.org, procedure: data.procedure || `${({ gendarmerie: 'G', municipale: 'M' })[u.org] || 'P'} ${YY} 001 ${5000 + seq}/${(5000 + seq) % 9 + 1}`, title: data.title,
            infractions: data.infractions || '', status: 'enquete', suspect: cleanPerson(data.suspect || {}), gav: null, lawyerRequest: false,
            decision: null, parquet: null, juge: null, createdBy: u.name, createdId: u.id, createdAt: at, updatedAt: at,
            lawyers: [], links: [], audiences: [], mandats: [], events: [],
        };
        dossiers.unshift(d);
        ev(d, 'create', u, `Ouverture du dossier « ${d.title} ».`, 'all', null, at);
        return d;
    }

    function linkPv(d, pv, at = now(), u = USERS.police) {
        if (d.links.some((l) => l.pvId === pv.id)) return false;
        d.links.push({ pvId: pv.id, defense: !!(conf.defenseTypes || {})[pv.type] });
        ev(d, 'pv_link', u, `PV n° ${pv.number} rattaché au dossier.`, 'all', null, at);
        return true;
    }

    function addHearing(d, u, h, status = 'prevue') {
        const a = { id: ++aseq, dossierId: d.id, kind: h.kind, startsAt: h.startsAt, room: h.room || '', status, note: h.note || '', createdBy: u.name };
        d.audiences.push(a);
        return a;
    }

    function seed() {
        if (seeded) return;
        seeded = true;
        conf = (window.PREVIEW_CONFIG || {}).justice || {};
        const pvs = Mock.allPvs();
        const byProc = (proc) => pvs.find((p) => p.procedure === proc && p.org === 'police');
        const U_ = USERS;
        const t = now();

        const d1 = newDossier(U_.police, {
            title: 'Vol avec violence — Avenue des Champs-Élysées', procedure: 'P 26 341 9205/4', infractions: 'Vol avec violence en réunion',
            suspect: { civilite: 'M.', nom: 'Benali', prenom: 'Karim', naissance: '14/02/1996', lieu_naissance: 'Paris 18e', nationalite: 'française', adresse: '9 rue Myrha, 75018 Paris', profession: 'sans profession' },
        }, t - 6 * H);
        d1.gav = {
            status: 'active', person: copy(d1.suspect), motif: 'Vol avec violence en réunion', startedAt: t - 5 * H, endsAt: t - 5 * H + D, prolongations: 0, prolongPending: false,
            rights: { notifiedAt: t - 5 * H, items: Object.fromEntries((conf.gav.rights || []).map((r) => [r.key, { notified: ['avocat', 'silence', 'medecin'].includes(r.key), requested: r.key === 'avocat' }])) },
            by: U_.police.name, byId: U_.police.id,
        };
        d1.lawyerRequest = true;
        ev(d1, 'gav_start', U_.police, 'Placement en garde à vue de Karim BENALI — Vol avec violence en réunion', 'all', null, t - 5 * H);
        ev(d1, 'rights', U_.police, 'Droits notifiés : avocat, médecin, droit de se taire.', 'all', null, t - 5 * H + 600);
        ev(d1, 'lawyer_request', U_.police, "Demande d'avocat commis d'office.", 'all', null, t - 5 * H + 900);
        ev(d1, 'note', U_.police, 'Le gardé à vue est calme et coopératif. Examen médical demandé pour 18h.', 'police', null, t - 3 * H);

        const d2 = newDossier(U_.police, {
            title: 'Vol avec violence — Rue de Rivoli', procedure: 'P 26 341 9188/2', infractions: 'Vol avec violence',
            suspect: { civilite: 'M.', nom: 'Perumal', prenom: 'Bala', naissance: '28/09/1990', lieu_naissance: 'Paris 13e', nationalite: 'française', adresse: '12 rue de Tolbiac, 75013 Paris', profession: 'livreur' },
        }, t - 3 * D);
        const pv2 = byProc('P 26 341 9188/2');
        if (pv2) linkPv(d2, pv2, t - 3 * D + 60);
        d2.status = 'parquet'; d2.updatedAt = t - 2 * D;
        ev(d2, 'transmit', U_.police, 'Dossier transmis au parquet. Procédure complète : auditions et constatations versées.', 'all', null, t - 2 * D);

        const d3 = newDossier(U_.police, {
            title: "Conduite sous l'empire d'un état alcoolique", procedure: 'P 26 341 9150/1', infractions: "Conduite sous l'empire d'un état alcoolique, récidive",
            suspect: { civilite: 'M.', nom: 'Moretti', prenom: 'Lucas', naissance: '15/11/1988', lieu_naissance: 'Paris 15e', nationalite: 'italienne', adresse: '21 rue Lecourbe, 75015 Paris', profession: 'sans profession' },
        }, t - 5 * D);
        const pv3 = byProc('P 26 341 9150/1');
        if (pv3) linkPv(d3, pv3, t - 5 * D + 60);
        d3.status = 'audience'; d3.parquet = U_.parquet.name; d3.updatedAt = t - D;
        d3.lawyers.push({ id: 'av1', name: 'Alice BERNARD', kind: 'choisi', status: 'accepted', by: U_.police.name, at: t - 4 * D });
        ev(d3, 'lawyer_accept', U_.avocat, 'Maître Alice BERNARD prend en charge la défense.', 'all', null, t - 4 * D + 3600);
        ev(d3, 'transmit', U_.police, 'Dossier transmis au parquet.', 'all', null, t - 3 * D);
        ev(d3, 'take', U_.parquet, 'Dossier pris en charge par le parquet.', 'all', null, t - 3 * D + 1200);
        ev(d3, 'requisitions', U_.parquet, "Taux d'alcoolémie de 0,86 mg/L, récidive légale. Citation devant le tribunal correctionnel.", 'all', null, t - 2 * D);
        ev(d3, 'observation', U_.avocat, "Mon client reconnaît les faits et justifie d'un emploi stable promis. Je sollicite une peine aménagée.", 'all', null, t - 2 * D + 5000);
        ev(d3, 'decision', U_.parquet, 'Poursuites engagées : Audience correctionnelle. Citation à comparaître remise.', 'all', null, t - D);
        addHearing(d3, U_.parquet, { kind: 'correctionnelle', startsAt: t + 20 * H, room: 'Salle 4 — Tribunal judiciaire de Paris' });

        const d4 = newDossier(U_.gendarmerie, {
            title: 'Trafic de stupéfiants — réseau du 19e', procedure: 'G 26 075 0412/1', infractions: 'Trafic de stupéfiants en bande organisée',
            suspect: { civilite: 'M.', nom: 'Lambert', prenom: 'Théo', naissance: '03/06/1992', lieu_naissance: 'Saint-Denis', nationalite: 'française', adresse: 'cité des Orgues de Flandre, 75019 Paris', profession: 'sans profession' },
        }, t - 9 * D);
        d4.status = 'instruction'; d4.parquet = U_.procureur.name; d4.juge = U_.siege.name; d4.updatedAt = t - 2 * D;
        ev(d4, 'transmit', U_.gendarmerie, 'Dossier transmis au parquet.', 'all', null, t - 8 * D);
        ev(d4, 'decision', U_.procureur, "Ouverture d'une information judiciaire.", 'all', null, t - 7 * D);
        ev(d4, 'take', U_.siege, "Dossier pris en charge par le juge d'instruction.", 'all', null, t - 6 * D);
        ev(d4, 'ordonnance', U_.siege, "Mise en examen du chef de trafic de stupéfiants. Perquisition autorisée au domicile.", 'all', null, t - 5 * D);
        d4.mandats.push({ id: ++mseq, dossierId: d4.id, kind: 'amener', person: copy(d4.suspect), note: 'Personne introuvable à son domicile.', status: 'actif', issuedBy: U_.siege.name, issuerRole: U_.siege.label, issuedAt: t - 2 * D, expiresAt: t + 28 * D });
        ev(d4, 'mandat', U_.siege, "Mandat d'amener décerné contre Théo LAMBERT (validité 30 jours). Personne introuvable à son domicile.", 'all', null, t - 2 * D);

        const d5 = newDossier(U_.police, {
            title: 'Vol de véhicule — Paris 11e', procedure: 'P 26 341 9077/3', infractions: 'Vol de véhicule',
            suspect: { civilite: 'M.', nom: 'Khelifi', prenom: 'Sofiane', naissance: '22/08/1994', lieu_naissance: 'Marseille', nationalite: 'française', adresse: '17 rue Oberkampf, 75011 Paris', profession: 'manœuvre' },
        }, t - 20 * D);
        const pv5 = byProc('P 26 341 9077/3');
        if (pv5) linkPv(d5, pv5, t - 20 * D + 60);
        d5.status = 'juge'; d5.parquet = U_.parquet.name; d5.juge = U_.siege.name; d5.updatedAt = t - 4 * D; d5.closedAt = t - 4 * D;
        const peines5 = [{ kind: 'prison', months: 8, sursis: true }, { kind: 'amende', amount: 1200, sursis: false }, { kind: 'permis', months: 6, sursis: false }];
        d5.decision = { verdict: 'culpabilite', peines: peines5, motifs: 'Faits établis par les images de vidéoprotection et les aveux. Absence de condamnation antérieure.', at: t - 4 * D, magistrat: U_.siege.name };
        ev(d5, 'decision', U_.parquet, 'Poursuites engagées : Comparution immédiate.', 'all', null, t - 6 * D);
        ev(d5, 'jugement', U_.siege, 'Déclaré(e) coupable.', 'all', d5.decision, t - 4 * D);
        casier.push({ dossierNo: d5.number, person: copy(d5.suspect), at: t - 4 * D, juridiction: conf.tribunal, infraction: d5.infractions, verdict: 'culpabilite', peines: peines5, magistrat: U_.siege.name });
        casier.push({ dossierNo: 'PROC-23-00318', person: copy(d3.suspect), at: t - 900 * D, juridiction: conf.tribunal, infraction: 'Conduite sans permis', verdict: 'culpabilite', peines: [{ kind: 'amende', amount: 450, sursis: false }], magistrat: 'Sophie ARNAUD' });

        const d6 = newDossier(U_.police, {
            title: 'Dégradations volontaires — Paris 20e', procedure: 'P 26 341 9102/7', infractions: 'Dégradations volontaires',
            suspect: { civilite: 'M.', nom: 'Dupuis', prenom: 'Maxime', naissance: '30/01/2001', lieu_naissance: 'Paris 20e', nationalite: 'française', adresse: '5 rue de Bagnolet, 75020 Paris', profession: 'étudiant' },
        }, t - 12 * D);
        d6.status = 'classe'; d6.parquet = U_.parquet.name; d6.updatedAt = t - 10 * D; d6.closedAt = t - 10 * D;
        ev(d6, 'transmit', U_.police, 'Dossier transmis au parquet.', 'all', null, t - 11 * D);
        ev(d6, 'decision', U_.parquet, 'Classement sans suite — Désistement du plaignant. Réparation amiable intervenue.', 'all', null, t - 10 * D);

        d1.updatedAt = t - 20 * 60; d2.updatedAt = t - 2 * D; d3.updatedAt = t - H; d4.updatedAt = t - 2 * D;
        dossiers.sort((a, b) => b.updatedAt - a.updatedAt);
    }

    function setUser(key) { if (USERS[key]) cur = key; }
    const current = () => ({ key: cur, user: U() });

    const dutyDb = {};
    const DUTY_POOL = [['Léa FONTAINE', 'Brigadier'], ['Hugo MARCHAL', 'Gardien de la paix'], ['Sarah BENSAID', 'Lieutenant'], ['Théo GARNIER', 'Gardien de la paix'],
        ['Nina PERRIN', 'Brigadier-Chef'], ['Yanis MOREAU', 'Gardien de la paix'], ['Clara DUPUIS', 'Capitaine'], ['Maxime LAMBERT', 'Brigadier']];
    const DUTY_JOBS = { municipale: 'Police Municipale', police: 'Police Nationale', gendarmerie: 'Gendarmerie Nationale', justice: 'Tribunal judiciaire de Paris', avocat: 'Barreau de Paris' };
    const dutyJob = (u) => u.org || (u.role === 'avocat' ? 'avocat' : 'justice');
    const dutyCanAll = (u) => !!(u.boss || u.chief);
    function dutyStarts() {
        const d = new Date();
        const t = now();
        const mid = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime() / 1000;
        const wd = (d.getDay() + 6) % 7;
        return { day: mid, week: mid - wd * D, month: new Date(d.getFullYear(), d.getMonth(), 1).getTime() / 1000, total: 0, t };
    }
    function dutyRows(u) {
        const job = dutyJob(u);
        if (dutyDb[job]) return dutyDb[job];
        let seed = job.length * 7919 + 13;
        const rnd = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
        const people = [[u.id, u.name, u.label], ...DUTY_POOL.map((p, i) => [`m${i}`, p[0], p[1]])];
        const rows = [];
        let id = 1;
        const t = now();
        people.forEach(([pid, name, grade], pi) => {
            for (let day = 1; day <= 24; day++) {
                if (rnd() < 0.42) continue;
                const startH = 8 + Math.floor(rnd() * 12);
                const dur = Math.round((1 + rnd() * 3.5) * 3600);
                const base = new Date(); base.setHours(startH, Math.floor(rnd() * 60), 0, 0);
                const start = Math.floor(base.getTime() / 1000) - day * D;
                rows.push({ id: id++, job, identifier: pid, name, grade, start, end: start + dur, auto: rnd() < 0.07, endedBy: '' });
            }
            if (pi > 0 && pi % 3 === 1) rows.push({ id: id++, job, identifier: pid, name, grade, start: t - Math.round((0.4 + rnd() * 2) * 3600), end: null, auto: false, endedBy: '' });
        });
        dutyDb[job] = rows;
        return rows;
    }
    const dutySum = (rows, from, t) => rows.reduce((a, r) => a + Math.max(0, (r.end || t) - Math.max(r.start, from)), 0);
    const dutySecs = (rows) => {
        const s = dutyStarts();
        return { day: dutySum(rows, s.day, s.t), week: dutySum(rows, s.week, s.t), month: dutySum(rows, s.month, s.t), total: dutySum(rows, 0, s.t) };
    };
    const dutySess = (rows, lim) => rows.slice().sort((a, b) => b.start - a.start).slice(0, lim).map((r) => ({ id: r.id, start: r.start, 'end': r.end, secs: (r.end || now()) - r.start, auto: r.auto, endedBy: r.endedBy || undefined }));

    function init() {
        seed();
        const u = U();
        const modules = [];
        if (isOpj(u) || isJustice(u) || u.role === 'avocat') modules.push('dossiers');
        modules.push('audiences');
        if ((isOpj(u) && (u.boss || u.grade >= 2)) || isJustice(u)) modules.push('casier');
        modules.push('pointeuse');
        const member = isOpj(u);
        if (member || isJustice(u)) modules.push('plaintes', 'permis', 'siv');
        if (u.role === 'avocat') modules.push('cabinet');
        if (member) modules.push('rapports');
        if (u.org) modules.push('cic', 'journal', 'annuaire', 'mega');
        if (u.org && (u.boss || u.chief || (u.grade || 0) >= 2)) modules.push('stats');
        if (member || isJustice(u)) modules.push('fiche', 'fpr');
        if (member) modules.push('training', 'cellule', 'transfert', 'cj', 'arme', 'lien', 'renseignement', 'requisition', 'objet', 'constat', 'scelle', 'note', 'mandat');
        if (u.org && (u.boss || u.chief)) modules.push('inspection', 'heat');
        if (isMag(u)) modules.push('requisition', 'cj', 'mandat');
        if (u.boss || u.chief) modules.push('rh', 'consult');
        const TB = typeof TabletteMock !== 'undefined' ? TabletteMock.init(u, member, isJustice(u)) : {};
        return {
            ...TB,
            duty: { jobLabel: DUTY_JOBS[dutyJob(u)], canAll: dutyCanAll(u) },
            role: u.role || 'opj', label: u.label, chief: !!(u.chief || u.boss), boss: !!u.boss, jobLabel: u.label, modules,
            canCreate: isOpj(u), canAudience: isJustice(u), canMandat: isMag(u),
            conf: {
                ...copy({
                    tribunal: conf.tribunal, parquet: conf.parquet, gav: conf.gav, hearings: conf.hearings,
                    classementMotifs: conf.classementMotifs, mandatKinds: conf.mandatKinds, peineKinds: conf.peineKinds,
                }),
                ...(TB.conf || {}),
            },
        };
    }

    function validHearing(h) {
        if (!(conf.hearings || []).some((x) => x.key === h.kind)) return [null, "Type d'audience invalide."];
        const ts = Number(h.startsAt);
        if (!ts || ts < now() - H) return [null, 'La date doit être dans le futur.'];
        return [{ kind: h.kind, startsAt: ts, room: String(h.room || '').slice(0, 80), note: String(h.note || '').slice(0, 300) }];
    }

    const H_ = {
        duty_state(u) {
            const all = dutyRows(u);
            const mine = all.filter((r) => r.identifier === u.id);
            const open = mine.find((r) => !r.end);
            const done = mine.filter((r) => r.end).sort((a, b) => b.end - a.end)[0];
            return {
                on: !!open, since: open ? open.start : null, lastEnd: done ? done.end : null, secs: dutySecs(mine), count: mine.length, at: now(),
                canAll: dutyCanAll(u), job: dutyJob(u), jobLabel: DUTY_JOBS[dutyJob(u)], sessions: dutySess(mine, 60),
            };
        },
        duty_toggle(u) {
            const all = dutyRows(u);
            const open = all.find((r) => r.identifier === u.id && !r.end);
            if (open) { open.end = now(); return { on: false, session: open.end - open.start }; }
            const t = now();
            all.push({ id: all.length + 1000, job: dutyJob(u), identifier: u.id, name: u.name, grade: u.label, start: t, end: null, auto: false, endedBy: '' });
            return { on: true, since: t };
        },
        duty_all(u) {
            if (!dutyCanAll(u)) return fail('Accès refusé.');
            const all = dutyRows(u);
            const ids = [...new Set(all.map((r) => r.identifier))];
            const list = ids.map((id) => {
                const rs = all.filter((r) => r.identifier === id);
                const last = rs.slice().sort((a, b) => b.id - a.id)[0];
                const open = rs.find((r) => !r.end);
                const done = rs.filter((r) => r.end).sort((a, b) => b.end - a.end)[0];
                return { id, name: last.name, grade: last.grade, on: !!open, since: open ? open.start : null, lastEnd: done ? done.end : null, ...dutySecs(rs), n: rs.length };
            });
            return { list, at: now(), jobLabel: DUTY_JOBS[dutyJob(u)] };
        },
        duty_member(u, p) {
            if (!dutyCanAll(u)) return fail('Accès refusé.');
            const rs = dutyRows(u).filter((r) => r.identifier === p.id);
            if (!rs.length) return fail('Aucun pointage pour cet agent.');
            const open = rs.find((r) => !r.end);
            return { id: p.id, secs: dutySecs(rs), count: rs.length, on: !!open, since: open ? open.start : null, sessions: dutySess(rs, 80) };
        },
        duty_force(u, p) {
            if (!dutyCanAll(u)) return fail('Accès refusé.');
            const open = dutyRows(u).find((r) => r.identifier === p.id && !r.end);
            if (!open) return fail("Cet agent n'est pas en service.");
            open.end = now(); open.endedBy = u.name;
            return { ok: true };
        },
        j_list(u, p) {
            let list = dossiers.filter((d) => accessOf(u, d)[0]);
            const view = p.view;
            if (u.role === 'avocat') {
                list = view === 'requests' ? dossiers.filter((d) => d.lawyerRequest && gavActive(d))
                    : dossiers.filter((d) => { const w = lawyerRow(d, u.id); return w && w.status !== 'declined'; });
            }
            if (view === 'gav') list = list.filter(gavActive);
            if (view === 'todo') {
                if (u.role === 'parquet') list = list.filter((d) => d.status === 'parquet' || gavActive(d));
                else if (u.role === 'siege') list = list.filter((d) => ['instruction', 'audience'].includes(d.status));
                else if (u.role === 'greffier') list = list.filter((d) => ['parquet', 'instruction', 'audience'].includes(d.status));
                else if (isOpj(u)) list = list.filter((d) => d.status === 'enquete');
            }
            if (p.status) list = list.filter((d) => d.status === p.status);
            if (p.mine) list = list.filter((d) => d.createdId === u.id || d.parquet === u.name || d.juge === u.name);
            const q = norm(p.q);
            if (q) list = list.filter((d) => norm([d.number, d.title, d.procedure, d.infractions, d.suspect.nom, d.suspect.prenom].join(' ')).includes(q));
            list = [...list].sort((a, b) => (gavActive(b) - gavActive(a)) || b.updatedAt - a.updatedAt);
            return { list: list.map((d) => {
                const o = light(d);
                if (view === 'requests' && u.role === 'avocat') { o.procedure = ''; o.infractions = ''; }
                return o;
            }) };
        },
        j_get(u, p) {
            const r = load(p.id);
            return r.err ? fail(r.err) : { dossier: full(u, r.d, r.access, r.w) };
        },
        j_create(u, p) {
            if (!isOpj(u) || !(u.boss || u.grade >= 2)) return fail("Votre grade ne permet pas d'ouvrir un dossier.");
            let pv = null;
            if (p.pvId) {
                pv = Mock.pvById(p.pvId);
                if (!pv || pv.org !== u.org) return fail('Procès-verbal introuvable.');
                const exist = dossiers.find((d) => d.links.some((l) => l.pvId === pv.id));
                if (exist && p.another !== true) return { dossierId: exist.id, existing: true };
            }
            const title = String(p.title || (pv && pv.objet) || '').trim();
            if (!title) return fail('Donnez un intitulé au dossier.');
            const d = newDossier(u, { title, procedure: p.procedure || (pv && pv.procedure), infractions: p.infractions || (pv && pv.infraction), suspect: p.suspect });
            if (pv) linkPv(d, pv, now(), u);
            const procedure = d.procedure;
            if (procedure) Mock.allPvs().filter((x) => x.org === u.org && x.status === 'closed' && x.procedure === procedure).forEach((x) => linkPv(d, x, now(), u));
            return { dossierId: d.id };
        },
        j_update(u, p) {
            const r = guard(p.id, 'edit');
            if (r.err) return fail(r.err);
            const title = String(p.title || '').trim();
            if (!title) return fail('Donnez un intitulé au dossier.');
            Object.assign(r.d, { title, procedure: p.procedure || '', infractions: p.infractions || '', suspect: cleanPerson(p.suspect || {}) });
            ev(r.d, 'edit', u, 'Informations du dossier modifiées.');
            touch(r.d);
            return { ok: true };
        },
        j_delete(u, p) {
            const r = guard(p.id, 'remove');
            if (r.err) return fail(r.err);
            dossiers = dossiers.filter((d) => d !== r.d);
            return { ok: true };
        },
        j_link(u, p) {
            const r = guard(p.id, 'link');
            if (r.err) return fail(r.err);
            const pv = Mock.pvById(p.pvId);
            if (!pv || pv.org !== u.org || pv.status !== 'closed') return fail('Procès-verbal introuvable.');
            if (!linkPv(r.d, pv, now(), u)) return fail('Ce PV est déjà rattaché à un dossier.');
            touch(r.d);
            return { ok: true };
        },
        j_unlink(u, p) {
            const r = guard(p.id, 'link');
            if (r.err) return fail(r.err);
            r.d.links = r.d.links.filter((l) => l.pvId !== p.pvId);
            return { ok: true };
        },
        j_defense(u, p) {
            const r = guard(p.id, 'defense');
            if (r.err) return fail(r.err);
            const l = r.d.links.find((x) => x.pvId === p.pvId);
            if (!l) return fail('PV introuvable.');
            l.defense = !!p.value;
            const pv = Mock.pvById(p.pvId);
            ev(r.d, 'defense', u, `PV n° ${pv ? pv.number : '?'} ${l.defense ? 'communiqué' : 'retiré de la communication'} à la défense.`, 'police');
            touch(r.d);
            return { ok: true };
        },
        j_forPv(u, p) {
            const list = dossiers.filter((x) => x.links.some((l) => l.pvId === Number(p.pvId)) && accessOf(u, x)[0]).map((x) => ({ id: x.id, number: x.number, title: x.title }));
            return { dossierId: list[0] ? list[0].id : null, dossiers: list };
        },
        j_pvlist(u) {
            if (!isOpj(u)) return fail('Accès refusé.');
            const here = dossiers.find((x) => x.id === Number(p.id));
            const linked = new Set(here ? here.links.map((l) => l.pvId) : []);
            return { list: Mock.allPvs().filter((x) => x.org === u.org && x.status === 'closed' && !linked.has(x.id)).map((x) => ({ id: x.id, number: x.number, type: x.type, objet: x.objet, procedure: x.procedure })) };
        },
        j_notify(u, p) {
            const r = guard(p.id, 'notify');
            if (r.err) return fail(r.err);
            const C = TabletteMock.notifyConf(u);
            const targets = (Array.isArray(p.targets) ? p.targets : []).filter((k) => C.targets.some((t) => t.key === k));
            if (!targets.length) return fail('Choisissez au moins un destinataire.');
            const reason = C.reasons.find((x) => x.key === p.reason);
            if (!reason) return fail('Motif invalide.');
            const urgent = p.urgent === true || reason.key === 'urgence';
            const names = targets.map((k) => C.targets.find((t) => t.key === k).label);
            const txt = String(p.text || '').trim().slice(0, 300);
            ev(r.d, 'notify', u, `Prévenu : ${names.join(', ')}${urgent ? ' (urgent)' : ''} — ${reason.label}.${txt ? ' ' + txt : ''}`);
            touch(r.d);
            return { ok: true, online: targets.length };
        },
        j_note(u, p) {
            const text = String(p.text || '').trim().slice(0, 4000);
            const kind = ['note', 'observation', 'conclusions', 'liberty', 'requisitions', 'ordonnance', 'interview'].includes(p.kind) ? p.kind : 'note';
            const action = ['conclusions', 'liberty', 'interview'].includes(kind) ? kind : (p.vis === 'justice' ? 'noteJustice' : 'note');
            let r = guard(p.id, action);
            if (r.err && p.vis === 'private') r = load(p.id);
            if (r.err) return fail(r.err);
            if (!text) return fail('Le texte est vide.');
            let vis = 'all';
            if (p.vis === 'private') vis = 'private';
            else if (p.vis === 'justice' && isJustice(u)) vis = 'justice';
            else if (p.vis === 'police' && (isOpj(u) || isMag(u))) vis = 'police';
            let k = kind;
            if (u.role === 'avocat' && vis !== 'private') k = kind === 'note' ? 'observation' : kind;
            else if (u.role !== 'avocat' && ['observation', 'conclusions', 'liberty', 'interview'].includes(k)) k = 'note';
            if (u.role === 'parquet' && kind === 'requisitions') k = 'requisitions';
            if (u.role === 'siege' && kind === 'ordonnance') k = 'ordonnance';
            ev(r.d, k, u, text, vis);
            touch(r.d);
            if (k === 'liberty') notifyToast(`Demande de mise en liberté déposée — ${r.d.number}.`);
            return { ok: true };
        },
        j_transmit(u, p) {
            const r = guard(p.id, 'transmit');
            if (r.err) return fail(r.err);
            const closed = r.d.links.some((l) => (Mock.pvById(l.pvId) || {}).status === 'closed');
            if (!closed) return fail('Rattachez au moins un procès-verbal clôturé avant de transmettre.');
            r.d.status = 'parquet';
            ev(r.d, 'transmit', u, `Dossier transmis au parquet. ${String(p.text || '').slice(0, 2000)}`.trim());
            touch(r.d);
            notifyToast(`Nouveau dossier au parquet : ${r.d.number}.`);
            return { ok: true };
        },
        j_gavPvs(u, p) {
            const r = guard(p.id, 'gavPlace');
            if (r.err) return fail(r.err);
            return { list: Mock.allPvs().filter((x) => x.org === u.org && x.status === 'closed')
                .map((x) => ({ id: x.id, number: x.number, type: x.type, objet: x.objet, infraction: x.infraction, person: x.person || {} })) };
        },
        j_gavPlace(u, p) {
            const r = guard(p.id, 'gavPlace');
            if (r.err) return fail(r.err);
            const motif = String(p.motif || '').trim();
            if (!motif) return fail('Indiquez le motif de la garde à vue.');
            const pv = p.pvId ? Mock.pvById(p.pvId) : null;
            if (p.pvId && (!pv || pv.org !== u.org)) return fail('Procès-verbal introuvable.');
            const person = cleanPerson(p.person && p.person.nom ? p.person : (pv && pv.person && pv.person.nom ? pv.person : r.d.suspect));
            if (!person.nom) return fail("Renseignez l'identité de la personne gardée à vue.");
            const t = now();
            const start = Number(p.startsAt) || t;
            if (start < t - D || start > t + 3600) return fail('Le début de la garde à vue doit être récent (24 h maximum dans le passé).');
            const end = Number(p.endsAt) || start + (conf.gav.duration || D);
            const maxDur = Math.max(conf.gav.duration || 0, ...(conf.gav.durations || []));
            if (end <= start) return fail('La fin de la garde à vue doit être postérieure au début.');
            if (end - start > maxDur) return fail('La durée dépasse le maximum autorisé.');
            r.d.suspect = person;
            const wanted = new Set(Array.isArray(p.rights) ? p.rights : []);
            r.d.gav = {
                status: 'active', person, motif, startedAt: start, endsAt: end, prolongations: 0, prolongPending: false,
                rights: { notifiedAt: t, items: Object.fromEntries((conf.gav.rights || []).map((x) => [x.key, { notified: wanted.has(x.key), requested: false }])) },
                by: u.name, byId: u.id, pvNumber: pv ? pv.number : undefined,
            };
            if (pv && !r.d.links.some((l) => l.pvId === pv.id)) linkPv(r.d, pv, now(), u);
            ev(r.d, 'gav_start', u, `Placement en garde à vue de ${nameOf(person)} — ${motif}${pv ? ` (PV n° ${pv.number})` : ''}`);
            touch(r.d);
            notifyToast(`Garde à vue débutée : ${nameOf(person)}.`);
            return { ok: true };
        },
        j_gavRights(u, p) {
            const r = guard(p.id, 'gavRights');
            if (r.err) return fail(r.err);
            const it = r.d.gav.rights.items[p.key];
            if (!it || !['notified', 'requested'].includes(p.field)) return fail('Droit inconnu.');
            it[p.field] = !!p.value;
            const lbl = label(conf.gav.rights, p.key);
            ev(r.d, 'rights', u, `${lbl} : ${p.field === 'notified' ? 'notifié' : 'demandé'} — ${p.value ? 'oui' : 'non'}.`);
            if (p.key === 'avocat' && p.field === 'requested' && p.value && !r.d.lawyers.some((l) => l.status === 'accepted') && !r.d.lawyerRequest) {
                r.d.lawyerRequest = true;
                ev(r.d, 'lawyer_request', u, "Demande d'avocat commis d'office (la personne a demandé un avocat).");
                notifyToast("Demande d'avocat commis d'office transmise au barreau.");
            }
            touch(r.d);
            return { ok: true };
        },
        j_gavProlong(u, p) {
            const r = guard(p.id, 'gavProlong');
            if (r.err) return fail(r.err);
            r.d.gav.prolongPending = true;
            ev(r.d, 'gav_prolong_req', u, `Demande de prolongation de la garde à vue. ${String(p.text || '').slice(0, 1000)}`.trim());
            touch(r.d);
            notifyToast('Prolongation demandée : parquet et siège du tribunal judiciaire notifiés.');
            return { ok: true };
        },
        j_gavDecide(u, p) {
            const r = guard(p.id, 'gavDecide');
            if (r.err) return fail(r.err);
            r.d.gav.prolongPending = false;
            if (p.accept) {
                r.d.gav.endsAt += conf.gav.prolongation || D;
                r.d.gav.prolongations = (r.d.gav.prolongations || 0) + 1;
                ev(r.d, 'gav_prolong', u, `Prolongation de la garde à vue autorisée. ${p.text || ''}`.trim());
            } else ev(r.d, 'gav_prolong', u, `Prolongation refusée. ${p.text || ''}`.trim());
            touch(r.d);
            return { ok: true };
        },
        j_gavLift(u, p) {
            const r = guard(p.id, 'gavLift');
            if (r.err) return fail(r.err);
            if (!(conf.gav.outcomes || []).some((o) => o.key === p.outcome)) return fail('Issue invalide.');
            const by = String(u.id || u.src || 42);
            if (!by) return fail("Indiquez l'ID de la personne qui libère.");
            Object.assign(r.d.gav, { status: 'ended', outcome: p.outcome, endedAt: now(), releasedBy: by });
            r.d.lawyerRequest = false;
            ev(r.d, 'gav_end', u, `Fin de la garde à vue : ${label(conf.gav.outcomes, p.outcome)}. Libéré(e) par ID ${by}. ${p.text || ''}`.trim());
            touch(r.d);
            return { ok: true };
        },
        j_lawyers(u) {
            if (!isOpj(u) && !(u.role === 'avocat' && u.boss)) return fail('Accès refusé.');
            return { list: LAWYERS.map((l) => ({ id: l.id, name: l.name })) };
        },
        j_designate(u, p) {
            const r = guard(p.id, 'designate');
            if (r.err) return fail(r.err);
            if (p.mode === 'choisi') {
                const l = LAWYERS.find((x) => x.id === Number(p.target));
                if (!l) return fail("Cet avocat n'est pas disponible.");
                if (lawyerRow(r.d, l.key)) return fail('Cet avocat est déjà rattaché au dossier.');
                r.d.lawyers.push({ id: l.key, name: l.name, kind: 'choisi', status: 'pending', by: u.name, at: now() });
                ev(r.d, 'lawyer_designate', u, `Avocat choisi : Maître ${l.name} (en attente de réponse).`);
            } else {
                if (r.d.lawyers.some((x) => x.status === 'accepted')) return fail('Un avocat est déjà désigné.');
                r.d.lawyerRequest = true;
                ev(r.d, 'lawyer_request', u, "Demande d'avocat commis d'office.");
            }
            touch(r.d);
            return { ok: true };
        },
        j_assign(u, p) {
            const r = guard(p.id, 'assign');
            if (r.err) return fail(r.err);
            const l = LAWYERS.find((x) => x.id === Number(p.target));
            if (!l) return fail("Cet avocat n'est pas disponible.");
            if (lawyerRow(r.d, l.key)) return fail('Cet avocat est déjà rattaché au dossier.');
            r.d.lawyers.push({ id: l.key, name: l.name, kind: 'commis', status: 'pending', by: u.name, at: now() });
            ev(r.d, 'lawyer_designate', u, `Commis d'office : Maître ${l.name} désigné(e) par le bâtonnier.`);
            touch(r.d);
            return { ok: true };
        },
        j_lawyerRespond(u, p) {
            if (u.role !== 'avocat') return fail('Accès refusé.');
            const r = load(p.id);
            if (r.err) return fail(r.err);
            const { d } = r;
            let w = r.w;
            if (w && w.status === 'pending') w.status = p.accept ? 'accepted' : 'declined';
            else if (!w && r.access === 'limited') {
                if (!p.accept) return { ok: true };
                if (d.lawyers.some((x) => x.status === 'accepted')) return fail('Un autre avocat a déjà pris cette demande.');
                d.lawyers.push({ id: u.id, name: u.name, kind: 'commis', status: 'accepted', by: "Commis d'office", at: now() });
            } else return fail('Aucune demande en attente.');
            if (p.accept) {
                d.lawyerRequest = false;
                ev(d, 'lawyer_accept', u, `Maître ${u.name} prend en charge la défense.`);
            } else ev(d, 'lawyer_decline', u, `Maître ${u.name} décline la défense.`);
            touch(d);
            return { ok: true };
        },
        j_take(u, p) {
            const r = guard(p.id, 'take');
            if (r.err) return fail(r.err);
            if (u.role === 'parquet') r.d.parquet = u.name; else r.d.juge = u.name;
            ev(r.d, 'take', u, `Dossier pris en charge par ${u.label.toLowerCase()} ${u.name}.`);
            touch(r.d);
            return { ok: true };
        },
        j_decide(u, p) {
            const map = { classement: 'dismiss', poursuite: 'prosecute', information: 'instruct', complement: 'complement', nonlieu: 'nonlieu', renvoi: 'refer' };
            const action = map[p.decision];
            if (!action) return fail('Décision inconnue.');
            const r = guard(p.id, action);
            if (r.err) return fail(r.err);
            const { d } = r;
            const text = String(p.text || '').slice(0, 2000);
            if (u.role === 'parquet') d.parquet = u.name; else d.juge = u.name;
            if (p.decision === 'classement' || p.decision === 'nonlieu') {
                if (!p.motif) return fail('Indiquez le motif.');
                d.status = 'classe'; d.closedAt = now();
                ev(d, 'decision', u, `${p.decision === 'classement' ? 'Classement sans suite' : 'Ordonnance de non-lieu'} — ${p.motif}. ${text}`.trim());
            } else if (p.decision === 'complement') {
                if (!text) return fail("Précisez les actes d'enquête demandés.");
                d.status = 'enquete';
                ev(d, 'decision', u, `Complément d'enquête demandé : ${text}`);
                notifyToast(`Complément d'enquête demandé — ${d.number}.`);
            } else if (p.decision === 'information') {
                d.status = 'instruction';
                ev(d, 'decision', u, `Ouverture d'une information judiciaire. ${text}`.trim());
            } else {
                const [h, err] = validHearing(p.hearing || {});
                if (!h) return fail(err);
                addHearing(d, u, h);
                d.status = 'audience';
                ev(d, 'decision', u, `${p.decision === 'poursuite' ? 'Poursuites engagées' : 'Renvoi devant le tribunal'} : ${label(conf.hearings, h.kind)} le ${new Date(h.startsAt * 1000).toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' })}. ${text}`.trim());
            }
            touch(d);
            return { ok: true };
        },
        j_reopen(u, p) {
            const r = guard(p.id, 'reopen');
            if (r.err) return fail(r.err);
            r.d.status = 'parquet'; r.d.closedAt = null; r.d.decision = null;
            ev(r.d, 'reopen', u, `Dossier rouvert. ${String(p.text || '').slice(0, 300)}`.trim());
            touch(r.d);
            return { ok: true };
        },
        j_audiences(u, p) {
            let list = [];
            for (const d of dossiers) {
                let ok = false;
                if (isJustice(u)) ok = true;
                else if (isOpj(u)) ok = d.org === u.org;
                else if (u.role === 'avocat') { const w = lawyerRow(d, u.id); ok = !!(w && w.status === 'accepted'); }
                if (!ok) continue;
                d.audiences.forEach((a) => list.push({ ...a, number: d.number, title: d.title, suspect: { nom: d.suspect.nom, prenom: d.suspect.prenom } }));
            }
            if (p.scope === 'past') list = list.filter((a) => a.startsAt < now() - H).sort((a, b) => b.startsAt - a.startsAt);
            else if (p.scope === 'all') list.sort((a, b) => a.startsAt - b.startsAt);
            else list = list.filter((a) => a.startsAt >= now() - H).sort((a, b) => a.startsAt - b.startsAt);
            return { list: copy(list) };
        },
        j_audienceSave(u, p) {
            const r = guard(p.dossierId || p.id, 'audienceNew');
            if (r.err) return fail(r.err);
            const [h, err] = validHearing(p);
            if (!h) return fail(err);
            addHearing(r.d, u, h);
            ev(r.d, 'audience', u, `${label(conf.hearings, h.kind)} programmée le ${new Date(h.startsAt * 1000).toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' })}${h.room ? ` — ${h.room}` : ''}.`);
            touch(r.d);
            return { ok: true };
        },
        j_audienceSet(u, p) {
            if (!isJustice(u)) return fail('Accès refusé.');
            let a = null; let d = null;
            for (const x of dossiers) { const f = x.audiences.find((y) => y.id === Number(p.id)); if (f) { a = f; d = x; } }
            if (!a) return fail('Audience introuvable.');
            if (a.status !== 'prevue') return fail('Cette audience est déjà clôturée.');
            if (!['tenue', 'renvoyee', 'annulee'].includes(p.status)) return fail('Statut invalide.');
            if (p.status === 'renvoyee') {
                const [h, err] = validHearing({ kind: a.kind, startsAt: p.startsAt, room: p.room || a.room, note: 'Renvoi' });
                if (!h) return fail(err);
                addHearing(d, u, h);
                ev(d, 'audience', u, `Audience renvoyée au ${new Date(h.startsAt * 1000).toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' })}. ${p.text || ''}`.trim());
            } else ev(d, 'audience', u, p.status === 'tenue' ? 'Audience tenue.' : 'Audience annulée.');
            a.status = p.status;
            touch(d);
            return { ok: true };
        },
        j_judge(u, p) {
            const r = guard(p.id, 'judge');
            if (r.err) return fail(r.err);
            if (!['culpabilite', 'relaxe', 'dispense'].includes(p.verdict)) return fail('Verdict invalide.');
            const peines = p.verdict === 'culpabilite' ? (p.peines || []).filter((x) => x && x.kind) : [];
            if (p.verdict === 'culpabilite' && !peines.length) return fail('Prononcez au moins une peine.');
            const { d } = r;
            const t = now();
            d.decision = { verdict: p.verdict, peines, motifs: String(p.motifs || '').slice(0, 3000), at: t, magistrat: u.name };
            d.status = 'juge'; d.closedAt = t; d.juge = d.juge || u.name;
            const open = d.audiences.find((a) => a.id === Number(p.audienceId)) || d.audiences.find((a) => a.status === 'prevue');
            if (open) open.status = 'tenue';
            d.mandats.forEach((m) => { if (m.status === 'actif' && ['recherche', 'amener'].includes(m.kind)) m.status = 'annule'; });
            const verdictLabel = { culpabilite: 'Déclaré(e) coupable', relaxe: 'Relaxe', dispense: 'Dispense de peine' }[p.verdict];
            ev(d, 'jugement', u, `${verdictLabel}.`, 'all', copy(d.decision));
            if (p.verdict === 'culpabilite') casier.push({ dossierNo: d.number, person: copy(d.suspect), at: t, juridiction: conf.tribunal, infraction: d.infractions, verdict: 'culpabilite', peines, magistrat: u.name });
            touch(d);
            return { ok: true };
        },
        j_mandatSave(u, p) {
            const r = guard(p.id, 'mandat');
            if (r.err) return fail(r.err);
            const k = (conf.mandatKinds || []).find((x) => x.key === p.kind);
            if (!k || !k.roles.includes(u.role)) return fail('Ce type de mandat ne relève pas de votre fonction.');
            const person = cleanPerson(p.person && p.person.nom ? p.person : r.d.suspect);
            if (!person.nom) return fail('Identité de la personne visée manquante.');
            const days = Math.max(1, Math.min(conf.mandatMaxDays || 60, Math.floor(Number(p.days) || 30)));
            const t = now();
            r.d.mandats.push({ id: ++mseq, dossierId: r.d.id, kind: k.key, person, note: String(p.note || '').slice(0, 400), status: 'actif', issuedBy: u.name, issuerRole: u.label, issuedAt: t, expiresAt: t + days * D });
            ev(r.d, 'mandat', u, `${k.label} décerné contre ${nameOf(person)} (validité ${days} jours). ${p.note || ''}`.trim());
            touch(r.d);
            notifyToast(`${k.label} : ${nameOf(person)}.`);
            return { ok: true };
        },
        j_mandatSet(u, p) {
            let m = null; let d = null;
            for (const x of dossiers) { const f = x.mandats.find((y) => y.id === Number(p.id)); if (f) { m = f; d = x; } }
            if (!m) return fail('Mandat introuvable.');
            const [access] = accessOf(u, d);
            if (!access) return fail('Accès refusé.');
            if (m.status !== 'actif') return fail('Ce mandat est déjà clôturé.');
            if (p.status === 'execute') {
                if (!isOpj(u)) return fail('Seuls les enquêteurs exécutent un mandat.');
                m.status = 'execute';
                ev(d, 'mandat', u, `${label(conf.mandatKinds, m.kind)} exécuté contre ${nameOf(m.person)}. ${p.text || ''}`.trim());
            } else if (p.status === 'annule') {
                if (!isMag(u)) return fail('Seul un magistrat peut annuler un mandat.');
                m.status = 'annule';
                ev(d, 'mandat', u, `${label(conf.mandatKinds, m.kind)} annulé. ${p.text || ''}`.trim());
            } else return fail('Statut invalide.');
            m.closedAt = now();
            touch(d);
            return { ok: true };
        },
        j_casier(u, p) {
            const allowed = (isOpj(u) && (u.boss || u.grade >= 2)) || isJustice(u);
            if (!allowed) return fail('Accès refusé.');
            const nom = norm(p.nom);
            const prenom = norm(p.prenom);
            if (nom.length < 2) return fail('Saisissez au moins 2 lettres du nom.');
            const naiss = digits(p.naissance);
            const match = (pe) => norm(pe.nom).startsWith(nom) && (!prenom || norm(pe.prenom).startsWith(prenom)) && (!naiss || digits(pe.naissance) === naiss);
            const people = new Map();
            const slot = (pe) => {
                const k = `${norm(pe.nom)}|${norm(pe.prenom)}|${digits(pe.naissance)}`;
                if (!people.has(k)) people.set(k, { person: copy(pe), sentences: [], mandats: [], dossiers: [] });
                return people.get(k);
            };
            casier.filter((c) => match(c.person)).sort((a, b) => b.at - a.at).forEach((c) => slot(c.person).sentences.push(copy(c)));
            for (const d of dossiers) {
                for (const m of d.mandats) {
                    if (m.status === 'actif' && m.expiresAt >= now() && match(m.person)) slot(m.person).mandats.push({ ...copy(m), dossierNo: d.number });
                }
                if (!['classe', 'juge'].includes(d.status) && match(d.suspect) && (isJustice(u) || d.org === u.org)) {
                    slot(d.suspect).dossiers.push({ id: d.id, number: d.number, title: d.title, status: d.status, infractions: d.infractions });
                }
            }
            return { list: [...people.values()] };
        },
    };

    const defenseVisible = (pvId) => dossiers.some((d) => { const w = lawyerRow(d, U().id); return w && w.status === 'accepted' && d.links.some((l) => l.pvId === pvId && l.defense); });

    return {
        init, setUser, current, seed, defenseVisible,
        handle(name, payload) {
            seed();
            const fn = H_[name];
            return fn ? fn(U(), payload || {}) : { ok: true };
        },
    };
})();

(() => {
    const NS = 'http://www.w3.org/2000/svg';
    const TIPS = [['user', 'Vérifier l’identité', 'Contrôlez le nom et la date de naissance avant d’enregistrer.'],
        ['clock', 'Noter l’heure et le lieu', 'Des repères précis évitent de reprendre la saisie.'],
        ['eye', 'Relire avant de valider', 'Vérifiez les faits et l’orthographe avant de clôturer.']];
    const el = (tag, cls, text) => { const n = document.createElement(tag); if (cls) n.className = cls; if (text) n.textContent = text; return n; };
    const build = () => {
        const box = el('div', 'jtips jtips-foot');
        for (const [i, t, d] of TIPS) {
            const svg = document.createElementNS(NS, 'svg'); svg.setAttribute('class', 'ic');
            const use = document.createElementNS(NS, 'use'); use.setAttribute('href', `#i-${i}`); svg.append(use);
            const tip = el('div', 'jtip'); tip.append(svg, el('b', '', t), el('small', '', d));
            box.append(tip);
        }
        return box;
    };
    let timer = null;
    const fill = () => {
        for (const sc of document.querySelectorAll('.desk .jscroll')) {
            if (!sc.clientHeight || sc.querySelector('.jtips') || !sc.lastElementChild) continue;
            const used = sc.lastElementChild.getBoundingClientRect().bottom - sc.getBoundingClientRect().top;
            const scale = sc.getBoundingClientRect().height / sc.clientHeight || 1;
            if (sc.clientHeight - used / scale > 190) sc.append(build());
        }
    };
    new MutationObserver(() => { clearTimeout(timer); timer = setTimeout(fill, 250); }).observe(document.body, { childList: true, subtree: true });
})();
