'use strict';

const Tablette = (() => {
    const K = () => Justice.kit;
    const NS = 'http://www.w3.org/2000/svg';

    const PICTS = {
        dossier: '<path style="fill:var(--pf)" d="M6 14a2 2 0 0 1 2-2h10l4 4h18a2 2 0 0 1 2 2v21a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2z"/><path d="M6 22h36"/><path stroke="#e1000f" d="M14 30h12M14 35h8"/>',
        plainte: '<path style="fill:var(--pf)" d="M8 8h32a2 2 0 0 1 2 2v20a2 2 0 0 1-2 2H22l-8 7v-7H8a2 2 0 0 1-2-2V10a2 2 0 0 1 2-2z"/><path stroke="#e1000f" d="M24 14v9"/><circle cx="24" cy="27.2" r=".6" stroke="#e1000f"/>',
        rapport: '<rect style="fill:var(--pf)" x="9" y="8" width="30" height="35" rx="2"/><path style="fill:#fff" d="M18 5h12v6H18z"/><path stroke="#e1000f" d="m14 21 2.5 2.5L21 19M14 31l2.5 2.5L21 29"/><path d="M26 21h8M26 31h8M14 39h20"/>',
        fichier: '<rect style="fill:var(--pf)" x="5" y="10" width="38" height="28" rx="3"/><circle cx="16" cy="21" r="4.2"/><path d="M8.5 33a7.5 7.5 0 0 1 15 0"/><path d="M28 19h10M28 25h10"/><circle cx="35" cy="33" r="4.5" stroke="#e1000f" style="fill:#fff"/><path stroke="#e1000f" d="m38.4 36.4 3.1 3.1"/>',
        pointeuse: '<circle style="fill:var(--pf)" cx="24" cy="24" r="18"/><path d="M24 9v3M24 36v3M9 24h3M36 24h3"/><path d="M24 15v9"/><path stroke="#e1000f" d="m24 24 6.5 4"/>',
        admin: '<path style="fill:var(--pf)" d="M24 5 8 11v11c0 10 7 17 16 20 9-3 16-10 16-20V11z"/><path d="M17 20h14M17 27h14"/><circle cx="21" cy="20" r="2.4" stroke="#e1000f" style="fill:#fff"/><circle cx="28" cy="27" r="2.4" stroke="#e1000f" style="fill:#fff"/>',
        vehicule: '<path style="fill:var(--pf)" d="M6 28v-7l5-9h26l5 9v7z"/><path d="M6 28h36v7a2 2 0 0 1-2 2h-4v-4H12v4H8a2 2 0 0 1-2-2z"/><path d="M12 21h24"/><circle cx="14" cy="28" r="1.4" stroke="#e1000f"/><circle cx="34" cy="28" r="1.4" stroke="#e1000f"/>',
        cabinet: '<path style="fill:var(--pf)" d="M6 18v18a2 2 0 0 0 2 2h32a2 2 0 0 0 2-2V18a2 2 0 0 0-2-2H8a2 2 0 0 0-2 2z"/><path d="M17 16v-3a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v3"/><path d="M6 25h36"/><rect x="21" y="22" width="6" height="6" rx="1" stroke="#e1000f" style="fill:#fff"/>',
        cic: '<rect x="6" y="8" width="36" height="26" rx="3"/><path d="M6 30l9-8 7 5 9-10 11 9" style="fill:none"/><circle cx="31" cy="17" r="3" style="fill:var(--pf)"/><path stroke="#e1000f" d="M18 40h12M24 34v6"/>',
        habil: '<rect style="fill:var(--pf)" x="9" y="11" width="30" height="31" rx="4"/><path d="M19 7h10v8H19z"/><circle cx="24" cy="23" r="4.5"/><path stroke="#e1000f" d="M17 34l5 4 10-9"/>',
        mega: '<path style="fill:var(--pf)" d="M9 19h9l17-9v28l-17-9H9z"/><path d="M15 29l3 11h6l-3-11"/><path stroke="#e1000f" d="M40 18c3 3 3 9 0 12"/>',
        rh: '<circle style="fill:var(--pf)" cx="17" cy="16" r="6"/><path d="M6 38a11 11 0 0 1 22 0z" style="fill:var(--pf)"/><circle cx="33" cy="18" r="4.5"/><path d="M30 30a9 9 0 0 1 13 8h-9"/><path stroke="#e1000f" d="M36 8v6M33 11h6"/>',
        detention: '<rect style="fill:var(--pf)" x="8" y="6" width="32" height="36" rx="2"/><path d="M16 6v36M24 6v36M32 6v36"/><path stroke="#e1000f" d="M8 24h32"/>',
        registre: '<rect style="fill:var(--pf)" x="9" y="6" width="30" height="36" rx="2"/><path d="M15 15h18M15 22h18M15 29h10"/><path stroke="#e1000f" d="M15 36h6"/>',
        enquete: '<circle style="fill:var(--pf)" cx="21" cy="21" r="13"/><path d="m31 31 11 11"/><path stroke="#e1000f" d="M15 21h12M21 15v12"/>',
        tribunal: '<path style="fill:var(--pf)" d="M5 18 24 7l19 11z"/><path d="M11 22v14M19.5 22v14M28.5 22v14M37 22v14"/><path d="M7 36h34"/><path stroke="#e1000f" d="M5 41h38"/>',
        annuaire: '<rect style="fill:var(--pf)" x="7" y="6" width="34" height="36" rx="3"/><circle cx="19" cy="18" r="5"/><path d="M11 33a8 8 0 0 1 16 0"/><path stroke="#e1000f" d="M30 14h6M30 20h6M30 26h6"/>',
    };
    function ensureSprite() {
        if (document.getElementById('pict-sprite')) return;
        const svg = document.createElementNS(NS, 'svg');
        svg.id = 'pict-sprite';
        svg.setAttribute('style', 'position:absolute;width:0;height:0');
        svg.innerHTML = Object.entries(PICTS).map(([k, d]) =>
            `<symbol id="p-${k}" viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${d}</symbol>`).join('');
        document.body.append(svg);
    }
    const pict = (k) => { const s = document.createElementNS(NS, 'svg'); s.setAttribute('class', 'pic'); const u = document.createElementNS(NS, 'use'); u.setAttribute('href', `#p-${k}`); s.append(u); return s; };

    const info = () => (S.justice || {});
    const card = () => info().card || {};
    const mods = () => info().modules || [];
    const has = (k) => (k === 'pv' ? Justice.hasPv() : mods().includes(k));
    const root = () => document.getElementById('tb');
    const UI = () => ((K().conf().tablette || {}).ui) || {};
    const uiT = (k, d) => (UI()[k] !== undefined && UI()[k] !== null && UI()[k] !== '' ? UI()[k] : d);

    const CATS = [
        { k: 'procedures', l: 'Procédures', d: 'Procès-verbaux, dossiers de procédure et audiences.', p: 'dossier', m: ['pv', 'dossiers', 'audiences'], first: null },
        { k: 'public', l: 'Accueil du public', d: 'Bureau des plaintes, mains courantes et signalements.', p: 'plainte', m: ['plaintes'] },
        { k: 'terrain', l: 'Interventions', d: "Rapports d'intervention de terrain.", p: 'rapport', m: ['rapports'] },
        { k: 'personnes', l: 'Personnes', d: 'Casier & fichier des personnes — identité, permis, PV et antécédents · consultation tracée.', p: 'fichier', m: ['fiche', 'fpr'] },
        { k: 'detention', l: 'Détention', d: 'Cellules, droits des personnes gardées, transfèrements et contrôles judiciaires.', p: 'detention', m: ['cellule', 'transfert', 'cj'] },
        { k: 'enquete', l: 'Enquête', d: 'Liens entre personnes et dossiers, renseignement, réquisitions, mandats et inspection interne.', p: 'enquete', m: ['lien', 'renseignement', 'requisition', 'mandat', 'inspection'] },
        { k: 'registres', l: 'Registres', d: "Scellés, armes, objets trouvés, constats d'accident et carte de chaleur.", p: 'registre', m: ['scelle', 'arme', 'objet', 'constat', 'heat'] },
        { k: 'amendes', l: 'Amendes', d: 'Amendes impayées : rappels de paiement, prélèvements et échéanciers.', p: 'registre', m: ['amendes'] },
        { k: 'vehicules', l: 'Véhicules', d: "Système d'immatriculation, véhicules recherchés, fourrière et amendes.", p: 'vehicule', m: ['siv'] },
        { k: 'cabinet', l: 'Cabinet', d: 'Fiches clients, entretiens, notes confidentielles et honoraires.', p: 'cabinet', m: ['cabinet'] },
        { k: 'service', l: 'Service', d: 'Pointeuse, notes de service, effectifs en service, formations et habilitations.', p: 'pointeuse', m: ['pointeuse', 'note', 'training'] },
        { k: 'cic', l: 'Centre opérationnel', d: 'Carte des unités, statuts, appels en cours et affectations.', p: 'cic', m: ['cic', 'journal', 'stats'] },
        { k: 'annuaire', l: 'Annuaire', d: 'Effectifs connectés et en service, coordonnées et statut de disponibilité.', p: 'annuaire', m: ['annuaire'] },
        { k: 'rh', l: 'Ressources humaines', d: 'Effectifs, grades, recrutement et comptes portail des agents.', p: 'rh', m: ['rh', 'consult'] },
        { k: 'habil', l: 'Habilitations', d: 'Recrutement, habilitations des agents et demandes de formation.', p: 'habil', m: ['habil'] },
        { k: 'mega', l: 'Mégaphone', d: 'Enregistrer des messages vocaux et les diffuser autour de vous.', p: 'mega', m: ['mega'] },
        { k: 'admin', l: 'Paramètres', d: "Apparence, notifications, droits d'accès, grades et règles du service.", p: 'admin', admin: true },
    ];

    const CAT_ICON = { amendes: 'scale', procedures: 'file', public: 'message', terrain: 'flag', personnes: 'user-search', detention: 'handcuffs', enquete: 'link', registres: 'archive', vehicules: 'car', cabinet: 'briefcase', service: 'clock', cic: 'radio', annuaire: 'users', rh: 'badge', habil: 'user-check', mega: 'send', admin: 'sliders' };
    const dayFmt = () => new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' });
    const clockFmt = () => { const d = new Date(); return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`; };
    let timer = null;
    const tickClock = () => { const c = document.getElementById('tb-clock'); if (c) c.firstChild.textContent = clockFmt(); const d = document.getElementById('tb-day'); if (d) d.textContent = dayFmt(); };

    const head = (extra) => h('header', { class: 'tb-head' },
        h('img', { class: 'tb-logo', src: 'logo.png', alt: 'Parislife' }),
        h('div', { class: 'tb-rf' }, 'République', h('br'), 'Française', h('i', {}, 'Liberté · Égalité · Fraternité')),
        h('div', { class: 'tb-brand' }, uiT('title', 'Parislife'), h('small', {}, uiT('subtitle', 'Tablette de service'))),
        h('div', { class: 'spacer' }),
        extra || h('div', { class: 'tb-clock', id: 'tb-clock' }, clockFmt(), h('small', { id: 'tb-day' }, dayFmt())));

    function proCard(c, photo, onclick) {
        return h('button', { type: 'button', class: `procard ${c.tone || ''}`, onclick, title: 'Appuyez sur la carte pour vous authentifier' },
            h('div', { class: 'pc-band' }),
            h('div', { class: 'pc-title' }, h('b', {}, c.title || 'Service'), h('span', {}, c.sub || 'Carte professionnelle')),
            h('div', { class: 'pc-seal' }, icon('shield')),
            h('div', { class: 'pc-info' },
                h('div', { class: 'pc-name' }, c.name || ''),
                h('div', { class: 'pc-lbl' }, 'Grade'), h('div', { class: 'pc-val' }, c.grade || '—'),
                h('div', { class: 'pc-lbl' }, c.idLabel || 'Matricule'), h('div', { class: 'pc-val' }, c.matricule || '—')),
            h('div', { class: 'pc-photo' }, photo ? h('img', { src: photo, alt: '' }) : icon('user')),
            h('div', { class: 'pc-num' }, (c.matricule || '').replace(/\D/g, '').replace(/(\d{4})(\d{2}).*/, '$1 $2') + ' 7720'),
            h('div', { class: 'pc-rf' }, 'RF'),
            h('div', { class: 'pc-fine' }, "Le titulaire de la présente carte est autorisé à requérir l'assistance de la force publique pour les besoins du service."));
    }

    function start(data) {
        ensureSprite();
        S.photo = (data && data.photo) || S.photo || null;
        const c = card();
        if (!c.name) return home();
        login();
    }

    const acct = () => info().account || {};
    async function pwDialog({ reason, old, first } = {}) {
        for (;;) {
            const v = await K().formDialog({ title: first ? 'Créer votre mot de passe' : 'Changer le mot de passe', sub: reason || 'Compte portail', icon: 'key', okLabel: 'Enregistrer',
                intro: `Minimum ${(K().conf().tablette || {}).minPassword || 6} caractères. Ne le communiquez à personne : la hiérarchie peut le réinitialiser, jamais le lire.`,
                fields: [...(old === undefined && !first ? [{ key: 'old', label: 'Mot de passe actuel', type: 'password', span: 6, required: true, max: 64 }] : []),
                    { key: 'nw', label: 'Nouveau mot de passe', type: 'password', span: 6, required: true, max: 64 }, { key: 'nw2', label: 'Confirmation', type: 'password', span: 6, required: true, max: 64 }] });
            if (!v) return false;
            if (v.nw !== v.nw2) { toast('Les deux saisies ne correspondent pas.', 'error'); continue; }
            const r = await api('t_accSetPassword', { old: old !== undefined ? old : v.old, new: v.nw });
            if (r.error) { if (/trop|caract/i.test(r.error)) continue; return false; }
            toast('Mot de passe enregistré.', 'success');
            if (info().account) { info().account.hasPassword = true; info().account.temp = false; }
            return true;
        }
    }
    async function setupDialog() {
        let login = acct().login || '';
        const min = (K().conf().tablette || {}).minPassword || 6;
        for (;;) {
            const v = await K().formDialog({ title: 'Créer votre compte', sub: 'Première utilisation', icon: 'key', okLabel: 'Créer mon compte',
                intro: `Choisissez votre identifiant (3 à 24 caractères) et votre mot de passe (${min} minimum).`,
                fields: [{ key: 'login', label: 'Identifiant', value: login, span: 6, required: true, max: 24 },
                    { key: 'nw', label: 'Mot de passe', type: 'password', span: 6, required: true, max: 64 }, { key: 'nw2', label: 'Confirmation', type: 'password', span: 6, required: true, max: 64 }] });
            if (!v) return false;
            login = v.login;
            if (v.nw !== v.nw2) { toast('Les deux saisies ne correspondent pas.', 'error'); continue; }
            const r = await api('t_accSetup', { login: v.login, new: v.nw });
            if (r.error) continue;
            Object.assign(info().account, { login: r.login, hasPassword: true, temp: false });
            toast('Compte créé.', 'success');
            return true;
        }
    }
    async function loginDialog() {
        if (!acct().hasPassword) { toast("Créez d'abord un mot de passe.", 'error'); return; }
        const v = await K().formDialog({ title: "Changer d'identifiant", sub: 'Compte portail', icon: 'user', okLabel: 'Enregistrer',
            fields: [{ key: 'login', label: 'Nouvel identifiant', value: acct().login || '', span: 6, required: true, max: 24 },
                { key: 'pw', label: 'Mot de passe actuel', type: 'password', span: 6, required: true, max: 64 }] });
        if (!v) return;
        const r = await api('t_accSetLogin', { login: v.login, password: v.pw });
        if (r.error) return;
        info().account.login = r.login;
        toast('Identifiant modifié.', 'success');
    }
    const profile = () => info().profile || {};
    const myName = () => card().name || (S.me || {}).name || '';
    const face = () => (profile().photo ? h('img', { class: 'ub-img', src: profile().photo, alt: '' }) : K().avatar(myName() || '?'));

    const shrink = (src) => new Promise((done, fail) => {
        const img = new Image();
        img.onload = () => {
            const cw = Math.min(img.width, img.height * 0.8), ch = cw / 0.8;
            const cv = h('canvas', { width: 320, height: 400 });
            cv.getContext('2d').drawImage(img, (img.width - cw) / 2, (img.height - ch) / 2, cw, ch, 0, 0, 320, 400);
            done(cv.toDataURL('image/jpeg', 0.75));
        };
        img.onerror = fail;
        img.src = src;
    });
    async function profileDialog() {
        let v = { ...profile() };
        for (;;) {
            const shot = /^data:/.test(v.photo || '');
            const r = await K().formDialog({ title: 'Mon profil', sub: myName(), icon: 'user', okLabel: 'Enregistrer', wide: true,
                intro: 'Photo : collez un lien https, ou cochez « Prendre une photo en jeu » puis Enregistrer.',
                fields: [{ key: 'photo', label: shot ? 'Lien photo (une photo en jeu est déjà enregistrée)' : 'Lien de la photo (https://…)', value: shot ? '' : v.photo || '', span: 6, max: 400 },
                    { key: 'take', label: 'Prendre une photo en jeu', type: 'check', span: 3 }, { key: 'drop', label: 'Retirer ma photo', type: 'check', span: 3 },
                    { key: 'email', label: 'Adresse mail', value: v.email || '', span: 6, max: 80 },
                    { key: 'address', label: 'Adresse', value: v.address || '', span: 6, max: 120 }, { key: 'bio', label: 'Présentation', type: 'textarea', rows: 3, value: v.bio || '', span: 6, max: 300 }] });
            if (!r) return;
            const photo = r.drop ? '' : r.photo.trim() || (shot ? v.photo : '');
            v = { photo, email: r.email, address: r.address, bio: r.bio };
            if (r.take && !r.drop) {
                if (typeof GetParentResourceName !== 'function') { toast('La photo en jeu fonctionne uniquement dans FiveM.', 'error'); continue; }
                const shotRes = await post('takePhoto', {});
                if (shotRes.error) { toast(shotRes.error, 'error'); continue; }
                if (shotRes.image) v.photo = await shrink(shotRes.image);
                else continue;
            }
            const res = await api('t_profileSave', v);
            if (res.error) continue;
            info().profile = res.profile;
            toast('Profil enregistré.', 'success');
            restyle();
            return;
        }
    }

    async function refresh() {
        const fresh = await api('init');
        if (!fresh || fresh.error) return;
        S.me = fresh.me || S.me;
        S.perms = fresh.perms || S.perms;
        S.list = fresh.list || S.list;
        renderArchiveHeader();
        renderList();
        duty = null;
        Justice.onOpen(fresh);
        home();
        toast('Données actualisées', 'success');
    }

    const isDark = () => Theme.current() === 'dark';
    function userBar(side) {
        const c = card();
        const tool = (ic, title, fn) => button(icon(ic), 'icon', fn, { title });
        return h('div', { class: `ubar ${side ? 'side' : 'home'}`, id: side ? 'ubar-side' : 'ubar' },
            h('button', { type: 'button', class: 'ub-who', title: 'Mon profil', onclick: () => run(profileDialog) },
                face(), h('span', {}, h('b', {}, myName()), h('small', {}, c.grade || ''))),
            h('div', { class: 'ub-tools' },
                side ? tool('undo', 'Actualiser', () => run(refresh)) : null,
                tool('badge', 'Mon profil', () => run(profileDialog)),
                tool('user', 'Mon identifiant', () => run(loginDialog)),
                tool('key', 'Mon mot de passe', () => run(() => pwDialog({ first: !acct().hasPassword }))),
                tool(isDark() ? 'sun' : 'moon', isDark() ? 'Mode clair' : 'Mode sombre', () => { Theme.set(isDark() ? 'light' : 'dark'); syncBars(); })));
    }
    function removeBars() {
        const r = document.getElementById('rail'); if (r) r.remove();
        ['ubar', 'ubar-side', 'ubar-menu'].forEach((id) => { const e = document.getElementById(id); if (e) e.remove(); });
        root().classList.remove('has-bar');
    }
    function syncBars() {
        removeBars();
        if (!card().name) return;
        if (Skin.current() === 'secours') syncRail();
        else $('#archive').after(userBar(true));
        const slot = root().querySelector('.sk-user');
        if (slot) { slot.replaceChildren(userBar(true)); slot.firstChild.id = 'ubar'; }
        else if (!root().classList.contains('hidden')) { root().classList.add('has-bar'); root().after(userBar(false)); }
        const pc = root().querySelector('.tb-me .avatar, .tb-me .ub-img');
        if (pc) { const n = face(); n.classList.add('tb-face'); pc.replaceWith(n); }
    }

    async function forgot() {
        const v = await K().formDialog({ title: 'Mot de passe oublié', sub: 'Demande à la hiérarchie', icon: 'key', okLabel: 'Envoyer la demande',
            intro: 'Votre hiérarchie recevra la demande et vous communiquera un code provisoire.',
            fields: [{ key: 'message', label: 'Message (facultatif)', type: 'textarea', rows: 3, span: 6, max: 200 }] });
        if (!v) return;
        const r = await api('t_accRequestReset', { message: v.message || '' });
        if (!r.error) toast('Demande transmise à votre hiérarchie.', 'success');
    }

    function login() {
        const el = root();
        el.classList.remove('sk');
        removeBars();
        const c = card();
        const acc = acct();
        const go = () => { el.classList.add('leaving'); setTimeout(() => { el.classList.remove('leaving'); home(); }, 220); };
        const after = async (r, typed) => {
            if (r.error) return;
            if (r.mustChange && !(await pwDialog({ reason: r.reason, old: typed, first: typed === undefined }))) { api('t_accLogout', {}); return; }
            go();
        };
        const withBusy = async (fn, label, card) => {
            if (el.classList.contains('is-busy')) return null;
            el.classList.add('is-busy');
            const pc = el.querySelector('.procard');
            if (card && pc) pc.classList.add('scanning');
            el.appendChild(h('div', { class: 'tb-busy', role: 'status' }, h('div', { class: 'tb-spin' }), h('b', {}, label), h('small', {}, card ? 'Lecture de la carte professionnelle…' : 'Vérification de vos accès…')));
            const t0 = Date.now();
            try { return await fn(); } finally {
                const w = 1200 - (Date.now() - t0);
                if (w > 0) await new Promise((r) => setTimeout(r, w));
                el.classList.remove('is-busy');
                if (pc) pc.classList.remove('scanning');
                const o = el.querySelector('.tb-busy'); if (o) o.remove();
            }
        };
        const idIn = h('input', { type: 'text', id: 'tb-id', value: acc.login || c.matricule || '', autocomplete: 'off', spellcheck: false, placeholder: 'prenom.nom ou matricule' });
        const pwIn = h('input', { type: 'password', id: 'tb-pw', autocomplete: 'off', placeholder: acc.hasPassword || acc.passwordRequired ? 'Mot de passe' : 'Aucun mot de passe défini' });
        const needSetup = () => !!info().account && !info().account.hasPassword;
        const setup = () => run(async () => { if (await setupDialog()) go(); });
        const submit = () => needSetup() ? setup() : run(async () => {
            if (!idIn.value.trim() || !pwIn.value) { toast('Saisissez votre identifiant et votre mot de passe.', 'error'); return; }
            const r = await withBusy(() => api('t_accLogin', { method: 'password', login: idIn.value, password: pwIn.value }), 'Connexion en cours…');
            if (r) await after(r, pwIn.value);
        });
        pwIn.addEventListener('keydown', (e) => { if (e.key === 'Enter') submit(); });
        idIn.addEventListener('keydown', (e) => { if (e.key === 'Enter') pwIn.focus(); });
        el.replaceChildren(h('div', { class: 'tb-top' }), h('div', { class: 'tb-wrap' },
            head(h('div', { class: 'tb-tools' }, button(icon('x'), 'icon', () => run(requestClose), { title: 'Fermer' }))),
            h('div', { class: 'tb-alert' }, icon('alert'), uiT('loginAlert', 'Veuillez vous authentifier')),
            h('div', { class: 'tb-login' },
                h('div', { class: 'tb-col' }, h('h3', {}, 'Par carte professionnelle'),
                    proCard(c, profile().photo || S.photo, () => needSetup() ? setup() : run(async () => { const r = await withBusy(() => api('t_accLogin', { method: 'card' }), 'Connexion en cours…', true); if (r) await after(r); })), h('div', { class: 'tb-hint' }, 'Appuyez sur la carte pour vous authentifier.')),
                h('div', { class: 'tb-col' }, h('h3', {}, 'Par identifiant / matricule'),
                    h('div', { class: 'tb-field' }, h('label', { for: 'tb-id' }, 'Identifiant ou matricule'), idIn),
                    h('div', { class: 'tb-field' }, h('label', { for: 'tb-pw' }, 'Mot de passe'), pwIn),
                    h('div', { class: 'tb-actions' }, h('button', { type: 'button', class: 'tb-link', onclick: () => run(forgot) }, 'Mot de passe oublié ?'),
                        h('button', { type: 'button', class: 'tb-btn', onclick: submit }, icon('check'), 'Se connecter')),
                    h('p', { class: 'tb-legal', style: 'margin-top:16px' }, 'Votre carte professionnelle vous identifie automatiquement. Chaque connexion est journalisée.'))),
            UI().showLegal === false ? null : h('p', { class: 'tb-legal' }, uiT('legal', "Des données nominatives vous concernant sont enregistrées pendant votre connexion. En vertu de la loi n°78-17 du 6 janvier 1978 « Informatique et Libertés », vous disposez d'un droit d'accès et de rectification, à exercer auprès de votre hiérarchie.")),
            h('div', { class: 'tb-foot' }, icon('lock'), uiT('footer', 'Poste sécurisé — accès réservé aux agents habilités'))));
        el.classList.remove('hidden');
        if (!timer) timer = setInterval(tickClock, 1000);
        if (needSetup()) setup();
    }

    let duty = null;
    async function loadDuty() {
        if (!has('pointeuse')) return;
        const r = await post('request', { name: 'duty_state', payload: {} });
        if (r && !r.error) { duty = r; const d = document.getElementById('tb-duty'); if (d) renderDuty(d); const st = document.getElementById('tb-st'); if (st) { st.className = `tb-state ${r.on ? 'on' : ''}`; st.lastChild.textContent = r.on ? 'En service' : 'Hors service'; } }
    }
    function renderDuty(box) {
        const s = duty;
        if (!s) return;
        box.replaceChildren(h('h4', {}, icon('clock'), 'Pointeuse'),
            h('div', { class: 'big' }, s.on ? `En service depuis ${K().timeFR(s.since)}` : 'Hors service'),
            h('div', { class: 'sub' }, s.on ? 'Votre temps de service est décompté.' : (s.lastEnd ? `Dernier service ${K().ago(s.lastEnd)}` : 'Aucun pointage enregistré')),
            h('div', {}, h('button', { type: 'button', class: 'tb-btn', onclick: () => run(async () => {
                const r = await api('duty_toggle', {});
                if (r.error) return;
                toast(r.on ? 'Service pris.' : `Service terminé — ${K().fmtHM(r.session || 0)}.`, 'success');
                await loadDuty();
            }) }, icon(s.on ? 'ban' : 'check'), s.on ? 'Terminer le service' : 'Prendre le service')));
    }

    function filterTiles(v) {
        const q = String(v || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim();
        let n = 0;
        document.querySelectorAll('.tb-cat').forEach((t) => { const hit = !q || t.dataset.q.includes(q); t.classList.toggle('off', !hit); if (hit) n++; });
        const none = document.getElementById('tb-none'); if (none) none.classList.toggle('hidden', n > 0);
    }
    document.addEventListener('keydown', (e) => {
        if (e.key !== '/' || e.ctrlKey || e.metaKey || e.altKey) return;
        const q = document.getElementById('tb-q'); const r = root();
        if (!q || !r || r.classList.contains('hidden')) return;
        const a = document.activeElement; if (a && /^(INPUT|TEXTAREA|SELECT)$/.test(a.tagName)) return;
        e.preventDefault(); q.focus();
    });

    const catClick = (x) => (x.admin ? () => $('#btn-settings').click() : () => run(() => openCat(x)));
    const fold = (t) => t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
    function profileCard(c) {
        const p = profile();
        const line = (label, value) => h('div', { class: 'sk-pline' }, h('small', {}, label), h('span', { class: value ? '' : 'sk-none' }, value || 'Non renseigné'));
        return h('div', { class: 'sk-card sk-profile' },
            h('h4', {}, icon('user'), 'Mon profil'),
            h('div', { class: 'sk-id' }, face(), h('div', {}, h('b', {}, myName()), h('small', {}, [c.grade, c.matricule].filter(Boolean).join(' · ')))),
            line('Téléphone', p.phone), line('Adresse mail', p.email), line('Adresse', p.address), line('Présentation', p.bio),
            h('button', { type: 'button', class: 'btn primary block', onclick: () => run(profileDialog) }, 'Modifier mon profil'));
    }
    function recentCard(cats) {
        const pv = cats.find((x) => !x.admin && x.m.includes('pv'));
        const openDoc = (d) => run(async () => { await openCat(pv); await selectPv(d.id); });
        const box = h('div', { class: 'sk-docs' }, h('p', { class: 'sk-empty' }, 'Chargement…'));
        const fill = (list) => box.replaceChildren(...(list.length ? list.slice(0, 5).map((d) => h('button', { type: 'button', class: 'sk-doc', onclick: () => openDoc(d) },
            h('b', {}, d.number), h('span', {}, pvTypeLabel(d)), h('small', {}, `${d.author} · ${fmtDate(d.createdAt)}`)))
            : [h('p', { class: 'sk-empty' }, 'Aucun document récent.')]));
        if (pv) api('list', S.filters).then((r) => fill((r && r.list) || []));
        else fill([]);
        return h('div', { class: 'sk-card' }, h('h4', {}, icon('clock'), 'Derniers procès-verbaux'), box);
    }

    function myStatusBar(current, after) {
        const list = (info().statuses && info().statuses.length) ? info().statuses : [{ key: 'dispo', label: 'Disponible' }, { key: 'occupe', label: 'Occupé(e)' }, { key: 'pause', label: 'En pause' }, { key: 'indispo', label: 'Indisponible' }];
        if (!list.length) return null;
        const cur = current || info().status || 'dispo';
        return h('div', { class: 'my-status' }, h('small', {}, 'Mon statut (annuaire)'),
            h('div', {}, list.map((s) => h('button', { type: 'button', class: `st-${s.key}${s.key === cur ? ' on' : ''}`,
                onclick: () => run(async () => {
                    const r = await api('t_statusSet', { status: s.key });
                    if (r.error) return;
                    info().status = r.status;
                    toast(`Statut : ${s.label}.`, 'success');
                    after(r.status);
                }) }, s.label))));
    }
    window.myStatusBar = myStatusBar;
    function onDutyCard(cats) {
        const dir = cats.find((x) => x.k === 'annuaire');
        const count = h('span', { class: 'sk-count' });
        const box = h('div', { class: 'sk-team' }, h('p', { class: 'sk-empty' }, 'Chargement…'));
        api('t_annuaire', { service: '' }).then((r) => {
            const list = (r && r.list) || [];
            const label = (k) => { const s = ((r && r.statuses) || []).find((x) => x.key === k); return s ? s.label : ''; };
            count.textContent = list.length ? String(list.length) : '';
            box.replaceChildren(...(list.length ? list.slice(0, 6).map((m) => h('div', { class: 'sk-mate' },
                h('i', { class: m.status === 'dispo' ? 'ok' : '' }),
                h('b', {}, m.self ? `${m.name} (vous)` : m.name),
                h('small', {}, [m.gradeLabel, label(m.status)].filter(Boolean).join(' · '))))
                : [h('p', { class: 'sk-empty' }, (r && r.error) || 'Aucun collègue en service.')]));
        });
        const mine = h('div', {});
        const drawMine = (v) => { const bar = myStatusBar(v, (n) => { drawMine(n); home(); }); mine.replaceChildren(...(bar ? [bar] : [])); };
        drawMine();
        return h('div', { class: 'sk-card sk-duty' },
            h('h4', {}, icon('users'), 'Effectifs en service', count, dir && h('button', { type: 'button', class: 'sk-all', onclick: catClick(dir) }, 'Voir l’annuaire')),
            mine, box);
    }

    function homeSecours(el, c, cats) {
        const pill = (ic, title, fn) => button(icon(ic), 'icon', fn, { title });
        el.replaceChildren(h('div', { class: 'sk-app' },
            h('aside', { class: 'sk-side' },
                h('div', { class: 'sk-city' }, h('img', { src: 'logo.png', alt: '' }), h('b', {}, 'PARISLIFE')),
                h('div', { class: 'sk-brand' }, icon('shield'), h('div', {}, h('b', {}, c.service || c.title || 'Police'), h('small', {}, uiT('subtitle', 'Tablette de service')))),
                h('nav', { class: 'sk-nav' },
                    h('div', { class: 'sk-group' }, 'Applications'),
                    h('button', { type: 'button', class: 'sk-item on' }, icon('home'), h('span', {}, 'Tableau de bord')),
                    cats.map((x) => h('button', { type: 'button', class: 'sk-item', onclick: catClick(x) }, icon(CAT_ICON[x.k] || 'folder'), h('span', {}, x.l)))),
                h('div', { class: 'sk-user' })),
            h('section', { class: 'sk-main' },
                h('header', { class: 'sk-head' },
                    h('div', { class: 'tb-rf' }, 'République', h('br'), 'Française', h('i', {}, 'Liberté · Égalité · Fraternité')),
                    h('div', { class: 'tb-brand' }, uiT('title', 'Parislife'), h('small', {}, uiT('subtitle', 'Tablette de service'))),
                    h('div', { class: 'spacer' }),
                    has('pointeuse') ? h('span', { class: `tb-state ${duty && duty.on ? 'on' : ''}`, id: 'tb-st' }, h('i'), duty && duty.on ? 'En service' : 'Hors service') : null,
                    h('span', { class: 'sk-clock', id: 'tb-clock' }, clockFmt()),
                    pill('undo', 'Actualiser', () => run(refresh)),
                    pill('x', 'Fermer', () => run(requestClose))),
                h('div', { class: 'sk-body' },
                    h('div', { class: 'tb-widgets' },
                        has('pointeuse') ? h('div', { class: 'tb-w', id: 'tb-duty' }) : null,
                        h('button', { type: 'button', class: 'tb-w', onclick: () => $('#btn-bell').click() },
                            h('h4', {}, icon('bell'), 'Notifications'), h('div', { class: 'big', id: 'tb-notif' }, '0'), h('div', { class: 'sub' }, 'non lues · appuyez pour ouvrir'))),
                    h('div', { class: 'sk-cols' }, profileCard(c), recentCard(cats)),
                    onDutyCard(cats)))));
    }

    let curCat = null;
    function rail() {
        const open = (x) => (x.admin ? $('#btn-settings').click() : run(async () => {
            if (Justice.module() === 'pv' && !(await discardOk())) return;
            await openCat(x);
        }));
        return h('aside', { class: 'sk-side persist', id: 'rail' },
            h('div', { class: 'sk-city' }, h('img', { src: 'logo.png', alt: '' }), h('b', {}, 'PARISLIFE')),
            h('nav', { class: 'sk-nav', 'aria-label': 'Applications' },
                h('div', { class: 'sk-group' }, 'Applications'),
                h('button', { type: 'button', class: 'sk-item', onclick: () => $('#btn-home').click() }, icon('home'), h('span', {}, 'Tableau de bord')),
                visibleCats().map((x) => h('button', { type: 'button', class: `sk-item${curCat === x.k ? ' on' : ''}`, onclick: () => open(x) }, icon(CAT_ICON[x.k] || 'folder'), h('span', {}, x.l)))),
            h('div', { class: 'sk-user' }, userBar(true)));
    }
    function syncRail() {
        const old = document.getElementById('rail');
        const top = old ? old.querySelector('.sk-nav').scrollTop : 0;
        if (old) old.remove();
        if (Skin.current() !== 'secours' || !card().name) return;
        const n = rail();
        n.querySelector('.ubar').id = 'ubar-menu';
        $('#archive').parentElement.prepend(n);
        n.querySelector('.sk-nav').scrollTop = top;
    }

    function restyle() {
        if (!card().name) return;
        const el = root();
        if (!el.classList.contains('hidden')) home(); else syncBars();
    }

    function visibleCats() {
        const cc = (K().conf().tablette || {}).categories || {};
        const cats = CATS.map((x, i) => { const o = cc[x.k] || {}; return { ...x, ...(o.label ? { l: o.label } : {}), ...(o.desc ? { d: o.desc } : {}), _off: o.enabled === false, _ord: o.order !== undefined ? o.order : i }; })
            .filter((x) => !x._off && (x.admin ? true : x.m.some(has))).sort((a, b) => a._ord - b._ord);
        return cats;
    }

    function home() {
        ensureSprite();
        const el = root();
        const c = card();
        const me = S.me || {};
        const first = (c.name || me.name || '').split(' ')[0];
        const cats = visibleCats();
        const sec = Skin.current() === 'secours';
        el.classList.toggle('sk', sec);
        if (sec) homeSecours(el, c, cats);
        else el.replaceChildren(h('div', { class: 'tb-top' }), h('div', { class: 'tb-wrap' },
            head(),
            h('div', { class: 'tb-me' }, K().avatar(c.name || me.name || '?'),
                h('div', {}, h('h2', {}, first ? `Bonjour, ${first}` : 'Bonjour'), h('p', {}, [c.grade, c.service, c.matricule].filter(Boolean).join(' · '))),
                h('div', { class: 'spacer' }),
                has('pointeuse') ? h('span', { class: `tb-state ${duty && duty.on ? 'on' : ''}`, id: 'tb-st' }, h('i'), duty && duty.on ? 'En service' : 'Hors service') : null,
                h('div', { class: 'tb-tools' }, button(icon('undo'), 'icon', () => run(refresh), { title: 'Actualiser' }), button(icon('x'), 'icon', () => run(requestClose), { title: 'Fermer' }))),
            h('div', {}, h('div', { class: 'tb-sect-row' }, h('h3', { class: 'tb-sect' }, 'Mes applications'),
                h('label', { class: 'tb-search' }, icon('search'), h('input', { type: 'text', id: 'tb-q', autocomplete: 'off', placeholder: 'Rechercher une application', oninput: (e) => filterTiles(e.target.value), onkeydown: (e) => { if (e.key === 'Enter') { const t = document.querySelector('.tb-cat:not(.off)'); if (t) t.click(); } else if (e.key === 'Escape' && e.target.value) { e.stopPropagation(); e.target.value = ''; filterTiles(''); } } }), h('kbd', {}, '/'))),
                h('div', { class: 'tb-grid', id: 'tb-grid' }, cats.map((x, i) => h('button', { type: 'button', class: 'tb-cat', style: `--i:${i}`, 'data-q': `${x.l} ${x.d}`.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, ''), onclick: x.admin ? () => $('#btn-settings').click() : () => run(() => openCat(x)) },
                    pict(x.p), h('div', { class: 'tb-tx' }, h('b', {}, x.l), h('span', {}, x.d), x.admin ? null : h('em', {}, `${x.m.filter(has).length} module${x.m.filter(has).length > 1 ? 's' : ''}`)), h('i', { class: 'tb-go' }, icon('arrow-right')))),
                    h('div', { class: 'tb-none hidden', id: 'tb-none' }, 'Aucune application ne correspond.'))),
            h('div', { class: 'tb-widgets' },
                has('pointeuse') ? h('div', { class: 'tb-w', id: 'tb-duty' }) : null,
                h('button', { type: 'button', class: 'tb-w', onclick: () => $('#btn-bell').click() },
                    h('h4', {}, icon('bell'), 'Notifications'), h('div', { class: 'big', id: 'tb-notif' }, '0'), h('div', { class: 'sub' }, 'non lues · appuyez pour ouvrir')))));
        el.classList.remove('hidden');
        syncBars();
        const bell = $('#bell-n');
        const n = document.getElementById('tb-notif');
        if (n && bell) n.textContent = bell.classList.contains('hidden') ? '0' : bell.textContent;
        if (!timer) timer = setInterval(tickClock, 1000);
        if (duty) { const d = document.getElementById('tb-duty'); if (d) renderDuty(d); }
        loadDuty();
        $('#brand-sub').textContent = uiT('subtitle', 'Tablette de service');
    }

    async function openCat(x) {
        if (x.admin) { $('#btn-settings').click(); return; }
        if (has('pointeuse') && !x.m.includes('pointeuse')) {
            await loadDuty();
            if (!duty || !duty.on) { toast('Prenez d’abord votre service.', 'error'); return; }
        }
        $('#brand-sub').textContent = x.l;
        await Justice.openCategory(x.m, x.first);
        hideHome();
        curCat = x.k;
        syncRail();
    }
    function hideHome() { const el = root(); if (el) el.classList.add('hidden'); const b = document.getElementById('ubar'); if (b) b.remove(); }

    return { start, home, restyle, hideHome, login, pict, ensureSprite, pwDialog, proCard };
})();

const TabletteApps = (() => {
    const K = () => Justice.kit;
    const tconf = () => (K().conf().tablette || {});
    const tab = () => (K().info().tab || {});
    const fold = (s) => String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '');
    const nameOf = (p) => [p.prenom, (p.nom || '').toUpperCase()].filter(Boolean).join(' ');
    const sideBox = () => $('#side-j');
    const searchBox = (value, ph, on) => h('label', { class: 'search' }, icon('search'), h('input', { type: 'text', placeholder: ph, maxlength: 60, value, oninput: (e) => on(e.target.value) }));
    const segBar = (opts, cur, on) => h('div', { class: 'seg', style: `grid-template-columns:repeat(${opts.length},1fr)` },
        opts.map(([v, l]) => h('button', { type: 'button', class: cur === v ? 'on' : '', onclick: () => on(v) }, l)));
    const kv = (rows) => h('div', { class: 'kv' }, rows.filter(Boolean).map(([k, v]) => h('div', { class: 'kv-i' }, h('small', {}, k), h('b', {}, v == null || v === '' ? '—' : v))));
    const debounce = (fn, ms = 250) => { let t; return (...a) => { clearTimeout(t); t = setTimeout(() => fn(...a), ms); }; };
    const toolbar = (title, sub, badges, buttons) => {
        const tb = $('#jtoolbar');
        tb.replaceChildren(
            button(icon('back'), 'ghost icon tb-back', () => K().setShowWs(false), { title: 'Retour' }),
            h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, h('span', { class: 'tb-no' }, title), ...(badges || [])), h('div', { class: 'tb-l2' }, sub || '')),
            h('div', { class: 'spacer' }), ...(buttons || []),
            button(icon('x'), 'ghost icon', () => run(requestClose), { title: 'Fermer (Échap)' }));
        K().fitBar(tb);
    };
    const emptyMain = (ic, t, p) => { $('#jtoolbar').replaceChildren(h('div', { class: 'tb-title' }, h('div', { class: 'tb-l1' }, t)), h('div', { class: 'spacer' }), button(icon('x'), 'ghost icon', () => run(requestClose))); $('#jscroll').replaceChildren(K().emptyState(ic, t, p)); K().setShowWs(false); };
    const sigBox = (label, sig, who) => h('div', { class: `sigbox${sig ? '' : ' todo'}` }, h('small', {}, label),
        sig ? h('img', { src: sig.data, alt: 'Signature' }) : h('div', { class: 'none' }, 'En attente de signature'),
        sig ? h('small', {}, `${sig.name || who} · ${K().dtFR(sig.at)}`) : h('small', {}, ' '));
    const histRow = (e) => h('div', {}, h('time', {}, K().dateFR(e.at).slice(0, 5) + ' ' + K().timeFR(e.at)), h('div', {}, e.text, e.author && h('small', {}, e.author)));
    const toTs = (v) => (v ? K().toTs(v) : null);

    const PL = { f: { q: '', status: '' }, list: [], sel: null, d: null, canWrite: false };
    const PL_ST = { enregistree: ['Enregistrée', 'info'], traitement: ['En traitement', 'warn'], transmise: ['Transmise au parquet', 'violet'], classee: ['Classée', 'grey'] };
    const kindLabel = (k) => ((tconf().plainteKinds || []).find((x) => x.key === k) || {}).label || k;

    function plSide() {
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Bureau des plaintes'), h('div', { class: 'side-sub' }, 'Accueil et enregistrement du public')),
            h('div', { class: 'archive-filters' },
                searchBox(PL.f.q, 'N°, nom du plaignant, infraction', debounce((v) => { PL.f.q = v; plLoad(); })),
                h('div', { class: 'pl-chips', id: 'pl-chips' })),
            tab().plainteWrite ? button([icon('plus'), 'Nouvelle plainte'], 'primary block', () => run(plNew)) : '',
            h('div', { class: 'list-head' }, h('span', {}, 'Registre'), h('span', { class: 'count', id: 'pl-n' }, '0')),
            h('div', { class: 'archive-list', id: 'pl-list' }));
    }
    const plSla = () => ({ enregistree: 48, traitement: 168, ...(tconf().plainteSla || {}) });
    const plLate = (x) => { const h2 = plSla()[x.status]; return !!h2 && Math.floor(Date.now() / 1000) - (x.createdAt || 0) > h2 * 3600; };
    function plList() {
        const box = $('#pl-list'); if (!box) return;
        const all = PL.list, cnt = (k) => all.filter((x) => !k || x.status === k).length;
        const late = all.filter(plLate).length;
        const chips = $('#pl-chips');
        if (chips) chips.replaceChildren(...[['', 'Toutes'], ...Object.entries(PL_ST).map(([k, v]) => [k, v[0]]), ['late', 'En retard']].filter(([k]) => k !== 'late' || late).map(([k, l]) =>
            h('button', { type: 'button', class: `pl-chip${PL.f.status === k ? ' on' : ''}${k === 'late' ? ' late' : ''}`, onclick: () => { PL.f.status = k; plList(); } }, l, h('i', {}, k === 'late' ? late : cnt(k)))));
        const rows = all.filter((x) => !PL.f.status || (PL.f.status === 'late' ? plLate(x) : x.status === PL.f.status));
        $('#pl-n').textContent = rows.length;
        box.replaceChildren(...(rows.length ? rows.map((x) => h('div', { class: `item${PL.sel === x.id ? ' active' : ''}${plLate(x) ? ' pl-late' : ''}`, onclick: () => run(() => plSelect(x.id)) },
            h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, x.number), h('span', {}, ...[plLate(x) ? h('span', { class: 'badge t-danger pl-blink' }, 'En retard') : '', h('span', { class: `badge t-${PL_ST[x.status][1]}` }, PL_ST[x.status][0])]),),
            h('div', { class: 'item-title' }, `${kindLabel(x.kind)}${x.infraction ? ' — ' + x.infraction : ''}`),
            h('div', { class: 'item-sub' }, `${nameOf(x.plaignant)} · ${K().dateFR(x.createdAt)}`),
            h('div', { class: `pl-assign ${x.assignee ? 'on' : 'off'}` }, icon('user'), x.assignee ? `Enquêteur : ${x.assignee}` : 'Non affectée'))) : [h('div', { class: 'list-empty' }, 'Aucune plainte.')]));
    }
    async function plLoad() {
        const r = await api('t_plaintes', { q: PL.f.q });
        if (r.error) return;
        PL.list = r.list || [];
        plList();
    }
    async function plSelect(id) {
        const r = await api('t_plainte', { id });
        if (r.error) return;
        PL.sel = id; PL.d = r.plainte; PL.canWrite = r.canWrite;
        plList(); plMain(); K().setShowWs(true);
    }
    function plMain() {
        const d = PL.d; if (!d) return;
        const [stL, stT] = PL_ST[d.status];
        const act = (label, ic, fn, cls) => button([icon(ic), h('span', { class: 't' }, label)], cls || '', () => run(fn), { title: label });
        const btns = [];
        const sg = d.sigs || {};
        if (PL.canWrite) {
            if (!sg.plaignant) btns.push(act('Faire signer le plaignant', 'pen', () => plSign('plaignant'), 'primary keep-label'));
            if (sg.plaignant && !sg.officer) btns.push(act('Signer (officier)', 'pen', () => plSign('officer'), 'primary keep-label'));
            if (sg.plaignant && d.status === 'enregistree') btns.push(act('Prendre en charge', 'user-check', () => plStatus('traitement')));
            if (['enregistree', 'traitement'].includes(d.status) && sg.plaignant) {
                btns.push(act('Transmettre au parquet', 'send', () => plStatus('transmise')));
                btns.push(act('Classer', 'archive', () => plClose(), 'danger'));
            }
            if (!d.dossierId) btns.push(act('Lier à un dossier', 'link', plLink));
        }
        toolbar(d.number, `${kindLabel(d.kind)} · enregistrée le ${K().dtFR(d.createdAt)}`, [h('span', { class: `badge t-${stT}` }, stL)], btns);
        const order = ['enregistree', 'traitement', 'transmise', 'classee'], at = order.indexOf(d.status);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' },
            h('div', { class: 'pl-steps' }, order.map((k, i) => h('div', { class: `pl-step${i < at ? ' done' : ''}${i === at ? ' now' : ''}` }, h('span', {}), PL_ST[k][0]))),
            ...(plLate(d) ? [h('div', { class: 'rh-alert' }, icon('alert'), h('div', {}, h('b', {}, 'Délai de traitement dépassé'), h('small', {}, d.status === 'enregistree' ? `Aucune prise en charge depuis plus de ${plSla().enregistree} h.` : `En traitement depuis plus de ${plSla().traitement / 24} jours.`)))] : []),
            K().card('Plaignant', 'user', kv([['Identité', `${d.plaignant.civilite || ''} ${nameOf(d.plaignant)}`], ['Né(e) le', `${d.plaignant.naissance || '—'}${d.plaignant.lieu_naissance ? ' à ' + d.plaignant.lieu_naissance : ''}`],
                ['Nationalité', d.plaignant.nationalite], ['Adresse', d.plaignant.adresse], ['Téléphone', d.plaignant.telephone]])),
            K().card('Faits dénoncés', 'alert', h('div', {}, kv([['Qualification', d.infraction], ['Lieu', d.lieu], ['Date des faits', d.faitsAt ? K().dtFR(d.faitsAt) : ''], ['Mis en cause', d.mec || 'Non identifié'], ['Service', K().orgName(d.org)], ['Enquêteur', d.assignee || 'Non affecté']]),
                h('div', { class: 'prose', style: 'margin-top:12px' }, d.faits))),
            K().card('Signatures', 'pen', h('div', { class: 'sigline' }, sigBox('Le plaignant', sg.plaignant, nameOf(d.plaignant)), sigBox("L'officier", sg.officer, ''))),
            d.dossierId ? K().card('Procédure', 'folder', h('div', {}, h('a', { href: '#', onclick: (e) => { e.preventDefault(); run(() => Justice.gotoDossier(d.dossierId)); } }, 'Ouvrir le dossier rattaché'))) : null,
            Attach.card('plainte', d.id),
            K().card('Historique', 'clock', h('div', { class: 'hist' }, (d.events || []).map(histRow)))));
    }
    async function plNew() {
        const T = tconf();
        const v = await K().formDialog({
            title: 'Nouvelle plainte', sub: 'Enregistrement au bureau des plaintes', icon: 'message', wide: true, okLabel: 'Enregistrer', okIcon: 'check',
            fields: [
                { key: 'kind', label: 'Nature de la démarche', type: 'select', options: (T.plainteKinds || []).map((k) => [k.key, k.label]), span: 3 },
                { key: 'infraction', label: 'Qualification', type: 'select', options: ['', ...(T.infractions || [])].map((x) => [x, x || '— À qualifier —']), span: 3 },
                { section: 'Plaignant' }, ...K().personFields({}, 'p_'),
                { section: 'Faits' },
                { key: 'lieu', label: 'Lieu des faits', span: 3, max: 160 },
                { key: 'faitsAt', label: 'Date et heure des faits', type: 'datetime', span: 3, value: K().defaultDT(0, 12) },
                { key: 'mec', label: 'Personne mise en cause (si connue)', span: 6, max: 300 },
                { key: 'faits', label: 'Déclaration du plaignant', type: 'textarea', rows: 6, span: 6, required: true, max: 6000 },
            ],
        });
        if (!v) return;
        const r = await api('t_plainteCreate', { kind: v.kind, infraction: v.infraction, lieu: v.lieu, faitsAt: v.faitsAt, mec: v.mec, faits: v.faits, plaignant: K().pickPerson(v, 'p_') });
        if (r.error) return;
        toast(`Plainte ${r.number} enregistrée. Faites signer le plaignant.`, 'success');
        await plLoad(); await plSelect(r.id);
    }
    async function plSign(who) {
        const d = PL.d;
        const sig = await signaturePad(who === 'officer' ? "Signature de l'officier" : 'Signature du plaignant', d.number,
            who === 'officer' ? 'Je certifie avoir recueilli cette déclaration.' : "Je certifie l'exactitude de ma déclaration et je la signe.");
        if (!sig) return;
        const r = await api('t_plainteSign', { id: d.id, who, signature: sig });
        if (!r.error) { toast('Signature enregistrée.', 'success'); await plSelect(d.id); await plLoad(); }
    }
    async function plStatus(status, text) {
        const r = await api('t_plainteStatus', { id: PL.d.id, status, text });
        if (!r.error) { toast('Statut mis à jour.', 'success'); await plSelect(PL.d.id); await plLoad(); }
    }
    async function plClose() {
        const v = await K().formDialog({ title: 'Classer la plainte', sub: PL.d.number, icon: 'archive', tone: 'danger', okLabel: 'Classer', fields: [{ key: 'text', label: 'Motif du classement', type: 'textarea', rows: 3, span: 6, required: true, max: 300 }] });
        if (v) await plStatus('classee', v.text);
    }
    async function plLink() {
        const res = await api('j_list', {});
        if (res.error) return;
        const list = res.list || [];
        if (!list.length) return toast('Aucun dossier disponible.', 'error');
        const v = await K().formDialog({ title: 'Lier à un dossier', sub: PL.d.number, icon: 'link', okLabel: 'Lier', fields: [{ key: 'dossierId', label: 'Dossier de procédure', type: 'select', options: list.map((x) => [String(x.id), `${x.number} — ${x.title}`]), span: 6 }] });
        if (!v) return;
        const r = await api('t_plainteLink', { id: PL.d.id, dossierId: Number(v.dossierId) });
        if (!r.error) { toast('Plainte rattachée au dossier.', 'success'); await plSelect(PL.d.id); }
    }

    const RP = { f: { q: '', mine: false, status: '' }, list: [], sel: null, d: null, canEdit: false, canDelete: false };
    const RP_ROLES = [['victime', 'Victime'], ['mis_en_cause', 'Mis en cause'], ['temoin', 'Témoin'], ['requerant', 'Requérant'], ['autre', 'Autre']];
    const roleL = (k) => (RP_ROLES.find((r) => r[0] === k) || [0, k])[1];

    function rpSide() {
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, "Rapports d'intervention"), h('div', { class: 'side-sub' }, 'Comptes rendus de terrain')),
            h('div', { class: 'archive-filters' },
                searchBox(RP.f.q, 'N°, nature, lieu, agent', debounce((v) => { RP.f.q = v; rpLoad(); })),
                segBar([['', 'Tous'], ['mine', 'Les miens'], ['brouillon', 'Brouillons']], RP.f.mine ? 'mine' : RP.f.status, (v) => { RP.f.mine = v === 'mine'; RP.f.status = v === 'brouillon' ? v : ''; rpSide(); rpLoad(); })),
            tab().rapportWrite ? button([icon('plus'), 'Nouveau rapport'], 'primary block', () => run(() => rpEdit(null))) : null,
            h('div', { class: 'list-head' }, h('span', {}, 'Rapports'), h('span', { class: 'count', id: 'rp-n' }, '0')),
            h('div', { class: 'archive-list', id: 'rp-list' }));
    }
    function rpList() {
        const box = $('#rp-list'); if (!box) return;
        $('#rp-n').textContent = RP.list.length;
        box.replaceChildren(...(RP.list.length ? RP.list.map((x) => h('div', { class: `item${RP.sel === x.id ? ' active' : ''}`, onclick: () => run(() => rpSelect(x.id)) },
            h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, x.number), h('span', { class: `badge t-${x.status === 'clos' ? 'ok' : 'warn'}` }, x.status === 'clos' ? 'Clos' : 'Brouillon')),
            h('div', { class: 'item-title' }, x.nature),
            h('div', { class: 'item-sub' }, `${x.lieu} · ${K().dateFR(x.startedAt)} · ${x.author}`))) : [h('div', { class: 'list-empty' }, 'Aucun rapport.')]));
    }
    async function rpLoad() { const r = await api('t_rapports', RP.f); if (!r.error) { RP.list = r.list || []; rpList(); } }
    async function rpSelect(id) {
        const r = await api('t_rapport', { id });
        if (r.error) return;
        RP.sel = id; RP.d = r.rapport; RP.canEdit = r.canEdit; RP.canDelete = r.canDelete;
        rpList(); rpMain(); K().setShowWs(true);
    }
    function rpMain() {
        const d = RP.d; if (!d) return;
        const act = (label, ic, fn, cls) => button([icon(ic), h('span', { class: 't' }, label)], cls || '', () => run(fn), { title: label });
        const btns = [];
        if (RP.canEdit) { btns.push(act('Modifier', 'pen', () => rpEdit(d))); btns.push(act('Signer et clore', 'check', rpSign, 'primary keep-label')); }
        if (RP.canDelete) btns.push(act('Supprimer', 'trash', rpDelete, 'danger'));
        toolbar(d.number, `${d.nature} · ${d.author}`, [h('span', { class: `badge t-${d.status === 'clos' ? 'ok' : 'warn'}` }, d.status === 'clos' ? 'Clos' : 'Brouillon')], btns);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' },
            K().card('Intervention', 'file', kv([['Nature', d.nature], ['Lieu', d.lieu], ['Début', K().dtFR(d.startedAt)], ['Fin', d.endedAt ? K().dtFR(d.endedAt) : 'Non renseignée'], ['Moyens engagés', d.moyens], ['Suites données', d.suites], ['PV associé', d.pvNumber], ['Service', K().orgName(d.org)]])),
            K().card('Agents intervenants', 'users', h('div', { class: 'people-list' }, (d.agents || []).map((a) => h('div', {}, h('b', {}, a.name), h('span', { style: 'color:var(--muted)' }, [a.grade, a.unit].filter(Boolean).join(' · ')))))),
            (d.personnes || []).length ? K().card('Personnes concernées', 'user', h('div', { class: 'people-list' }, d.personnes.map((p) => h('div', {}, h('span', { class: 'role' }, roleL(p.role)), h('b', {}, p.name), h('span', { style: 'color:var(--muted)' }, p.note))))) : null,
            K().card('Déroulement', 'message', h('div', { class: 'prose' }, d.deroulement || 'Non renseigné.')),
            K().card('Signature', 'pen', h('div', { class: 'sigline' }, sigBox('Agent rédacteur', d.signature, d.author))),
            K().card('Historique', 'clock', h('div', { class: 'hist' }, (d.events || []).map(histRow)))));
    }
    async function rpEdit(d) {
        const T = tconf();
        const me = (S.me || {}).name || '';
        const agents = (d && d.agents && d.agents.length ? d.agents : [{ name: me, grade: (K().info().card || {}).grade || '', unit: '' }]).map((a) => ({ ...a }));
        const pers = ((d && d.personnes) || []).map((a) => ({ ...a }));
        const v = await dialog((finish) => {
            const f = {};
            const inp = (key, label, span, type, value, extra) => {
                const ex = extra || {};
                if (type === 'select') {
                    f[key] = h('select', {}, (ex.options || []).map((o) => h('option', { value: o, selected: o === value }, o || '— Choisir —')));
                } else if (type === 'textarea') {
                    f[key] = h('textarea', { rows: 7, maxlength: ex.max }, value ?? '');
                } else {
                    f[key] = h('input', { type: type || 'text', maxlength: ex.max, value: value ?? '' });
                }
                return h('div', { class: `field c${span}` }, h('label', {}, label), f[key]);
            };
            const agBox = h('div', { class: 'rows' }), peBox = h('div', { class: 'rows' });
            const drawAg = () => agBox.replaceChildren(...agents.map((a, i) => h('div', { class: 'rowed ag' },
                h('input', { value: a.name, placeholder: 'Nom et prénom', maxlength: 80, oninput: (e) => { a.name = e.target.value; } }),
                h('input', { value: a.grade, placeholder: 'Grade', maxlength: 60, oninput: (e) => { a.grade = e.target.value; } }),
                h('input', { value: a.unit, placeholder: 'Unité / indicatif', maxlength: 60, oninput: (e) => { a.unit = e.target.value; } }),
                button(icon('x'), 'ghost icon', () => { agents.splice(i, 1); drawAg(); }, { title: 'Retirer' }))));
            const drawPe = () => peBox.replaceChildren(...pers.map((a, i) => h('div', { class: 'rowed pe' },
                h('select', { onchange: (e) => { a.role = e.target.value; } }, RP_ROLES.map(([k, l]) => h('option', { value: k, selected: k === a.role }, l))),
                h('input', { value: a.name, placeholder: 'Nom et prénom', maxlength: 80, oninput: (e) => { a.name = e.target.value; } }),
                h('input', { value: a.note || '', placeholder: 'Précision (blessé, alcoolisé, ...)', maxlength: 200, oninput: (e) => { a.note = e.target.value; } }),
                button(icon('x'), 'ghost icon', () => { pers.splice(i, 1); drawPe(); }, { title: 'Retirer' }))));
            drawAg(); drawPe();
            const grid = h('div', { class: 'form-grid' },
                inp('nature', 'Nature de l\'intervention', 3, 'select', d ? d.nature : '', { options: ['', ...(T.natures || [])] }),
                inp('lieu', 'Lieu', 3, null, d ? d.lieu : '', { max: 160 }),
                inp('startedAt', 'Début', 3, 'datetime-local', K().dtLocal(d ? d.startedAt : K().nowTs() - 1800)),
                inp('endedAt', 'Fin', 3, 'datetime-local', d && d.endedAt ? K().dtLocal(d.endedAt) : ''),
                inp('moyens', 'Moyens engagés (véhicules, indicatifs)', 6, null, d ? d.moyens : '', { max: 300 }),
                h('div', { class: 'section-title' }, h('span', {}, 'Agents intervenants')), agBox,
                h('div', { class: 'field c6' }, button([icon('plus'), 'Ajouter un agent'], 'sm', () => { agents.push({ name: '', grade: '', unit: '' }); drawAg(); })),
                h('div', { class: 'section-title' }, h('span', {}, 'Personnes concernées')), peBox,
                h('div', { class: 'field c6' }, button([icon('plus'), 'Ajouter une personne'], 'sm', () => { pers.push({ role: 'victime', name: '', note: '' }); drawPe(); })),
                h('div', { class: 'section-title' }, h('span', {}, 'Compte rendu')),
                inp('deroulement', 'Déroulement de l\'intervention', 6, 'textarea', d ? d.deroulement : '', { max: 8000 }),
                inp('suites', 'Suites données', 3, 'select', d ? d.suites : '', { options: ['', ...(T.suites || [])] }),
                inp('pvNumber', 'N° de PV associé (facultatif)', 3, null, d ? d.pvNumber : '', { max: 40 }));
            const submit = () => finish({
                id: d && d.id, nature: f.nature.value, lieu: f.lieu.value, startedAt: toTs(f.startedAt.value), endedAt: toTs(f.endedAt.value), moyens: f.moyens.value,
                agents: agents.filter((a) => a.name.trim()), personnes: pers.filter((a) => a.name.trim()), deroulement: f.deroulement.value, suites: f.suites.value, pvNumber: f.pvNumber.value,
            });
            return { title: d ? `Modifier ${d.number}` : "Nouveau rapport d'intervention", sub: 'Brouillon enregistrable — signature à la clôture', icon: 'file', wide: true, body: [grid],
                foot: [button('Annuler', 'ghost', () => finish(null)), button([icon('check'), 'Enregistrer le brouillon'], 'primary', submit)] };
        });
        if (!v) return;
        const r = await api('t_rapportSave', v);
        if (r.error) return;
        toast('Brouillon enregistré.', 'success');
        await rpLoad(); await rpSelect(r.id);
    }
    async function rpSign() {
        const d = RP.d;
        const sig = await signaturePad('Signer et clore le rapport', d.number, 'Je certifie la sincérité de ce compte rendu. Une fois clos, le rapport ne peut plus être modifié.');
        if (!sig) return;
        const r = await api('t_rapportSign', { id: d.id, signature: sig });
        if (!r.error) { toast('Rapport signé et clos.', 'success'); await rpLoad(); await rpSelect(d.id); }
    }
    async function rpDelete() {
        if (!(await confirmDialog('Supprimer le brouillon', `Le brouillon ${RP.d.number} sera supprimé définitivement.`, 'Supprimer', true))) return;
        const r = await api('t_rapportDelete', { id: RP.d.id });
        if (!r.error) { RP.sel = null; RP.d = null; await rpLoad(); emptyMain('file', "Rapports d'intervention", 'Sélectionnez un rapport ou rédigez-en un nouveau.'); }
    }

    const PM = { nom: '', prenom: '', list: null, sel: null };
    const KIND_L = { points: 'Retrait de points', points_rendus: 'Points rendus', retention: 'Rétention du permis', suspension: 'Suspension du permis', annulation: 'Annulation du permis', invalidation: 'Permis invalidé (0 point)', restitution: 'Permis restitué' };

    function pmSide() {
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Permis de conduire'), h('div', { class: 'side-sub' }, 'Points, rétention, suspension')),
            h('div', { class: 'archive-filters' },
                h('label', { class: 'search' }, icon('search'), h('input', { type: 'text', id: 'pm-nom', placeholder: 'Nom', maxlength: 60, value: PM.nom, oninput: (e) => { PM.nom = e.target.value; }, onkeydown: (e) => { if (e.key === 'Enter') run(pmSearch); } })),
                h('label', { class: 'search' }, icon('user'), h('input', { type: 'text', id: 'pm-prenom', placeholder: 'Prénom (facultatif)', maxlength: 60, value: PM.prenom, oninput: (e) => { PM.prenom = e.target.value; }, onkeydown: (e) => { if (e.key === 'Enter') run(pmSearch); } }))),
            button([icon('search'), 'Rechercher'], 'primary block', () => run(pmSearch)),
            h('div', { class: 'list-head' }, h('span', {}, 'Résultats'), h('span', { class: 'count', id: 'pm-n' }, '0')),
            h('div', { class: 'archive-list', id: 'pm-list' }));
    }
    function pmList() {
        const box = $('#pm-list'); if (!box) return;
        const l = PM.list || [];
        $('#pm-n').textContent = l.length;
        box.replaceChildren(...(PM.list == null ? [h('div', { class: 'list-empty' }, 'Saisissez un nom pour rechercher une personne.')] : l.length ? l.map((x) => h('div', { class: `item${PM.sel === x.ref ? ' active' : ''}`, onclick: () => { PM.sel = x.ref; pmList(); pmMain(); K().setShowWs(true); } },
            h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, nameOf(x.person)), h('span', { class: `badge t-${x.points <= 3 ? 'danger' : x.points < 12 ? 'warn' : 'ok'}` }, `${x.points}/${tconf().startPoints || 12}`)),
            h('div', { class: 'item-sub' }, `Né(e) le ${x.person.naissance || '—'}`))) : [h('div', { class: 'list-empty' }, 'Aucune personne trouvée.')]));
    }
    async function pmSearch() {
        if (PM.nom.trim().length < 2) return toast('Saisissez au moins 2 lettres du nom.', 'error');
        const r = await api('t_permisSearch', { nom: PM.nom, prenom: PM.prenom });
        if (r.error) return;
        PM.list = r.list || []; PM.sel = null; pmList(); pmEmpty();
    }
    const pmEmpty = () => emptyMain('badge', 'Permis de conduire', 'Recherchez une personne pour consulter son solde de points et ses permis.');
    function pmCur() { return (PM.list || []).find((x) => x.ref === PM.sel); }
    function pmUpdate(view) { const i = PM.list.findIndex((x) => x.ref === view.ref); if (i >= 0) PM.list[i] = { ...PM.list[i], ...view, person: PM.list[i].person }; if (PM.embedded && Justice.module() === 'fiche') { if (FI.d) { FI.d.permis = { points: view.points, max: tconf().startPoints || 12 }; fiMain(); } return; } pmList(); pmMain(); }
    function pmMain() {
        const x = pmCur(); if (!x) return;
        const max = tconf().startPoints || 12;
        const T = tab();
        const act = (label, ic, fn, cls) => button([icon(ic), h('span', { class: 't' }, label)], cls || '', () => run(fn), { title: label });
        const btns = [];
        if (T.points) btns.push(act('Retirer des points', 'minus', () => pmPoints(false), 'danger'));
        if (T.restore) btns.push(act('Rendre des points', 'plus', () => pmPoints(true)));
        toolbar(nameOf(x.person), `Né(e) le ${x.person.naissance || '—'}`, [], btns);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, pmCards(x)));
    }
    function pmCards(x, withActs) {
        const max = tconf().startPoints || 12;
        const T = tab();
        const act = (label, ic, fn, cls) => button([icon(ic), h('span', { class: 't' }, label)], cls || '', () => run(fn), { title: label });
        const btns = [];
        if (T.points) btns.push(act('Retirer des points', 'minus', () => pmPoints(false), 'danger'));
        if (T.restore) btns.push(act('Rendre des points', 'plus', () => pmPoints(true)));
        const cls = (i) => (i < x.points ? (x.points <= 3 ? 'pip on crit' : x.points <= 6 ? 'pip on low' : 'pip on') : 'pip');
        return [
            withActs ? h('div', { class: 'fi-acts' }, btns) : null,
            K().card('Capital de points', 'badge', h('div', { style: 'display:flex;flex-direction:column;gap:12px' },
                h('div', { class: 'ptsbig' }, x.points, h('small', {}, ` / ${max} points`)),
                h('div', { class: 'pips' }, Array.from({ length: max }, (_, i) => h('div', { class: cls(i) }, i + 1))))),
            K().card('Permis détenus', 'briefcase', h('div', {}, x.licenses.map((l) => h('div', { class: 'lic' }, icon('badge'), h('b', {}, l.label),
                h('span', { class: `badge t-${l.valid ? 'ok' : 'danger'}` }, l.valid ? 'Valide' : 'Non valide'),
                h('div', { class: 'acts' }, ...(l.valid ? [
                    T.retention ? act('Retenir', 'lock', () => pmWithdraw(l, 'retention'), 'sm') : null,
                    T.suspend ? act('Suspendre', 'ban', () => pmWithdraw(l, 'suspension'), 'sm') : null,
                    T.restore ? act('Annuler', 'x', () => pmWithdraw(l, 'annulation'), 'sm danger') : null,
                ] : [T.restore ? act('Restituer', 'undo', () => pmRestore(l), 'sm') : null])))))),
            K().card('Historique', 'clock', x.history.length ? h('div', { class: 'hist' }, x.history.map((e) => h('div', {},
                h('time', {}, K().dateFR(e.at).slice(0, 5) + ' ' + K().timeFR(e.at)),
                h('div', {}, h('b', {}, `${KIND_L[e.kind] || e.kind}${e.delta ? ` (${e.delta > 0 ? '+' : ''}${e.delta})` : ''}${e.licenseLabel ? ` — ${e.licenseLabel}` : ''}`),
                    e.untilAt ? h('small', {}, `${e.closed ? 'Terminée' : 'Jusqu\'au'} ${K().dtFR(e.untilAt)}`) : null,
                    h('small', {}, `${e.motif || ''}${e.pvNumber ? ' · PV ' + e.pvNumber : ''}`),
                    h('small', {}, `${e.author}${e.org ? ' · ' + K().orgName(e.org) : ''}`))))) : h('div', { class: 'muted-note' }, 'Aucune mesure enregistrée.')),
        ];
    }
    const motifFields = () => [
        { key: 'motifSel', label: 'Motif', type: 'select', options: tconf().motifs || [], span: 6 },
        { key: 'motifTxt', label: 'Précision (obligatoire si « Autre »)', span: 4, max: 200 },
        { key: 'pvNumber', label: 'N° de PV', span: 2, max: 40 },
    ];
    const motifOf = (v) => [v.motifSel, v.motifTxt].filter(Boolean).join(' — ');
    async function pmPoints(give) {
        const x = pmCur();
        const v = await K().formDialog({ title: give ? 'Rendre des points' : 'Retirer des points', sub: nameOf(x.person), icon: 'badge', tone: give ? null : 'danger', okLabel: give ? 'Rendre' : 'Retirer',
            fields: [{ key: 'points', label: 'Nombre de points', type: 'number', value: 1, min: 1, max: give ? (tconf().startPoints || 12) : (tconf().maxPoints || 6), span: 6, required: true }, ...motifFields()] });
        if (!v) return;
        const r = await api(give ? 't_permisRestorePoints' : 't_permisPoints', { ref: x.ref, points: v.points, motif: motifOf(v), pvNumber: v.pvNumber });
        if (r.error) return;
        toast(r.invalid ? 'Solde nul : permis invalidé.' : (give ? 'Points rendus.' : 'Points retirés.'), r.invalid ? 'warn' : 'success');
        pmUpdate(r.view);
    }
    async function pmWithdraw(l, kind) {
        const x = pmCur();
        const T = tconf();
        const title = { retention: 'Rétention immédiate', suspension: 'Suspension du permis', annulation: 'Annulation du permis' }[kind];
        const fields = [...(kind === 'suspension' ? [{ key: 'months', label: `Durée (mois, 1 à ${T.maxMonths || 36})`, type: 'number', value: 3, min: 1, max: T.maxMonths || 36, span: 6, required: true }] : []), ...motifFields()];
        const v = await K().formDialog({ title, sub: `${nameOf(x.person)} — ${l.label}`, icon: 'badge', tone: 'danger', okLabel: 'Confirmer', intro: kind === 'retention' ? `Le permis est retenu ${T.retentionHours || 72} h puis restitué automatiquement, sauf décision contraire.` : null, fields });
        if (!v) return;
        const r = await api('t_permisWithdraw', { ref: x.ref, license: l.key, kind, months: v.months, motif: motifOf(v), pvNumber: v.pvNumber });
        if (!r.error) { toast('Mesure enregistrée.', 'success'); pmUpdate(r.view); }
    }
    async function pmRestore(l) {
        const x = pmCur();
        const v = await K().formDialog({ title: 'Restituer le permis', sub: `${nameOf(x.person)} — ${l.label}`, icon: 'undo', okLabel: 'Restituer', fields: [{ key: 'motifTxt', label: 'Motif de la restitution', span: 6, required: true, max: 200 }, { key: 'pvNumber', label: 'N° de PV / décision', span: 6, max: 40 }] });
        if (!v) return;
        const r = await api('t_permisRestore', { ref: x.ref, license: l.key, motif: v.motifTxt, pvNumber: v.pvNumber });
        if (!r.error) { toast('Permis restitué.', 'success'); pmUpdate(r.view); }
    }

    const SV = { q: '', view: null, recent: [], fvv: 0, pound: 0, panel: null, list: [] };
    const SV_SOURCES = ['Fichier des immatriculations', 'Fichier des véhicules recherchés', 'Assurances', 'Déclarations de vol', 'Fourrière', 'Amendes (Néo PVE)'];
    const plateFmt = (s) => {
        const k = String(s || '').toUpperCase().replace(/[^A-Z0-9]/g, '');
        const m = k.match(/^([A-Z]{2})(\d{3})([A-Z]{2})$/);
        return m ? `${m[1]}-${m[2]}-${m[3]}` : String(s || '').toUpperCase().trim();
    };
    const plateNode = (p, big) => h('span', { class: `plate${big ? ' big' : ''}` }, h('i', {}, 'F'), h('b', {}, p), h('i', { class: 'r' }, '75'));
    const dShort = (ts) => `${K().dateFR(ts)} ${K().timeFR(ts)}`;
    const withMotif = (sel, txt) => [sel, txt].filter(Boolean).join(' — ');

    function svSide() {
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'S.I.V.'), h('div', { class: 'side-sub' }, "Système d'immatriculation des véhicules")),
            h('div', { class: 'siv-search' },
                h('label', { for: 'sv-q' }, "Numéro d'immatriculation"),
                h('div', { class: 'siv-row' },
                    h('input', { type: 'text', id: 'sv-q', class: 'siv-input', placeholder: 'AA-123-BB', maxlength: 12, autocomplete: 'off', value: SV.q,
                        oninput: (e) => { SV.q = e.target.value.toUpperCase(); e.target.value = SV.q; },
                        onkeydown: (e) => { if (e.key === 'Enter') run(() => svSearch(SV.q)); } }),
                    h('button', { type: 'button', class: 'siv-go', title: 'Rechercher', onclick: () => run(() => svSearch(SV.q)) }, icon('search')))),
            button([icon('camera'), 'Lire la plaque du véhicule proche'], 'block', () => run(svScan)),
            h('div', { class: 'siv-h' }, icon('clock'), 'Dernières consultations'),
            h('div', { class: 'siv-recent', id: 'sv-recent' }),
            h('div', { class: 'siv-h' }, icon('info'), 'Sources consultées'),
            h('div', { class: 'siv-src' }, SV_SOURCES.map((s) => h('div', {}, icon('check'), s))));
        svRecent();
    }
    function svRecent() {
        const box = $('#sv-recent'); if (!box) return;
        box.replaceChildren(...(SV.recent.length ? SV.recent.map((x) => h('button', { type: 'button', class: 'siv-rec', onclick: () => run(() => svSearch(x.plate)) },
            h('span', {}, x.plate), h('time', {}, dShort(x.at)))) : [h('div', { class: 'muted-note' }, 'Aucune consultation récente.')]));
    }
    function svApply(r) {
        if (r.view) { SV.view = r.view; SV.q = r.view.plate; const i = $('#sv-q'); if (i) i.value = SV.q; }
        if (r.recent) SV.recent = r.recent;
        if (r.fvv != null) SV.fvv = r.fvv;
        if (r.pound != null) SV.pound = r.pound;
        svRecent();
    }
    async function svSearch(q) {
        if (!String(q || '').trim()) return toast('Saisissez une immatriculation.', 'error');
        const r = await api('t_sivSearch', { plate: q });
        if (r.error) return;
        SV.panel = null; svApply(r); svMain(); K().setShowWs(true);
    }
    async function svScan() {
        const r = await post('scanPlate', {});
        if (!r || r.error) return toast((r && r.error) || 'Aucun véhicule à portée.', 'error');
        await svSearch(plateFmt(r.plate));
    }
    async function svPanel(kind) {
        const r = await api(kind === 'fvv' ? 't_sivFvv' : 't_sivPound', {});
        if (r.error) return;
        SV.panel = kind; SV.list = r.list || []; svMain(); K().setShowWs(true);
    }
    function svToolbar() {
        const hb = (label, n, ic, fn, on) => button([icon(ic), h('span', { class: 't' }, label), h('span', { class: `siv-n${n ? ' on' : ''}` }, n)], `siv-hb${on ? ' active' : ''}`, () => run(fn), { title: label });
        toolbar("Système d'immatriculation des véhicules (S.I.V.)", 'Consultation journalisée', [],
            [hb('F.V.V.', SV.fvv, 'alert', () => svPanel('fvv'), SV.panel === 'fvv'), hb('Fourrière', SV.pound, 'lock', () => svPanel('pound'), SV.panel === 'pound')]);
    }
    const alertRow = (tone, ic, t, s) => h('div', { class: `siv-al ${tone}` }, icon(ic), h('div', {}, h('b', {}, t), s && h('small', {}, s)));

    function svMain() {
        svToolbar();
        const box = $('#jscroll');
        if (SV.panel) return svPanelView(box);
        const v = SV.view;
        if (!v) { box.replaceChildren(K().emptyState('car', 'Aucune recherche en cours', "Saisissez une immatriculation ou lisez la plaque d'un véhicule proche.")); return; }
        const T = tab();
        const act = (label, ic, fn, cls) => button([icon(ic), label], `sm ${cls || ''}`, () => run(fn));
        const al = [];
        (v.fpr || []).forEach((e) => al.push(alertRow('danger', 'alert', `TITULAIRE RECHERCHÉ (FPR) — ${e.kindLabel}`, `${e.motif}${e.danger > 0 ? ` · ${e.dangerLabel}` : ''}${e.instructions ? ` · ${e.instructions}` : ''}`)));
        v.flags.forEach((f) => al.push(alertRow('danger', 'alert', `${f.kindLabel.toUpperCase()} — ${f.motif}`, `Inscrit par ${f.by} · ${dShort(f.at)}${f.pvNumber ? ` · PV ${f.pvNumber}` : ''}`)));
        if (!v.registered) al.push(alertRow('warn', 'alert', 'Immatriculation inconnue du fichier des immatriculations', 'Aucun véhicule enregistré sous ce numéro : vérifier une éventuelle falsification de plaque.'));
        if (v.pound) al.push(alertRow('warn', 'lock', `En fourrière depuis le ${dShort(v.pound.at)}`, `${v.pound.lieu || 'Fourrière'} — ${v.pound.motif}`));
        if (v.registered) {
            if (!v.insurance.known) al.push(alertRow('info', 'info', 'Assurance non renseignée', 'Aucun contrat connu pour ce véhicule.'));
            else if (v.insurance.status !== 'valide') al.push(alertRow('warn', 'alert', v.insurance.status === 'resiliee' ? 'Contrat d\'assurance résilié' : 'Assurance expirée', `${v.insurance.insurer}${v.insurance.validUntil ? ` · échue le ${K().dateFR(v.insurance.validUntil)}` : ''}`));
        }
        if (v.finesDue > 0) al.push(alertRow('warn', 'alert', `Amendes impayées : ${v.finesDue} €`, 'Voir la section « Amendes » ci-dessous.'));
        if (!al.length) al.push(alertRow('ok', 'check', 'Aucune alerte', 'Véhicule en règle au regard des fichiers consultés.'));

        const owner = v.owner ? `${v.owner.prenom} ${(v.owner.nom || '').toUpperCase()}` : null;
        const hero = h('section', { class: 'card siv-hero' },
            h('div', { class: 'siv-hero-top' }, plateNode(v.plate, true),
                h('div', { class: 'siv-hero-t' }, h('b', {}, (v.vehicle && v.vehicle.modelName) || (v.registered ? 'Modèle non renseigné' : 'Véhicule non identifié')),
                    h('span', {}, v.registered ? 'Immatriculation enregistrée au SIV' : 'Plaque inconnue du SIV'))),
            h('div', { class: 'siv-als' }, al),
            kv([['Titulaire', owner || (v.registered ? 'Société / propriétaire non référencé' : null)], ['Date de naissance', v.owner && v.owner.naissance], ['Consulté le', dShort(Math.floor(Date.now() / 1000))]]),
            v.owner && (K().info().modules || []).includes('fiche') ? h('div', { class: 'siv-owner-act' }, button([icon('user-search'), h('span', { class: 't' }, 'Ouvrir la fiche du titulaire')], 'keep-label', () => run(() => fiOpen({ ref: v.owner.ref, nom: v.owner.nom, prenom: v.owner.prenom })))) : null);

        const ins = v.insurance;
        const insCard = K().card('Assurance', 'shield', ins.known
            ? kv([['Assureur', ins.insurer], ['N° de contrat', ins.policy], ['Statut', h('span', { class: `badge t-${ins.status === 'valide' ? 'ok' : 'danger'}` }, { valide: 'Valide', expiree: 'Expirée', resiliee: 'Résiliée' }[ins.status])], ['Échéance', ins.validUntil ? K().dateFR(ins.validUntil) : '—'], ['Renseigné par', ins.setBy]])
            : h('div', { class: 'muted-note' }, 'Aucune information d\'assurance pour ce véhicule.'),
            T.sivInsurance ? [act('Renseigner', 'pen', svInsurance)] : null);

        const fvvCard = K().card('Véhicules recherchés (F.V.V.)', 'alert', v.flags.length ? h('div', { class: 'siv-list' }, v.flags.map((f) => h('div', { class: 'siv-it' },
            h('div', {}, h('b', {}, f.kindLabel), h('small', {}, f.motif), h('small', {}, `${f.by} · ${dShort(f.at)}${f.pvNumber ? ` · PV ${f.pvNumber}` : ''}`)),
            T.sivLift ? act('Radier', 'x', () => svLift(f), 'danger') : null))) : h('div', { class: 'muted-note' }, 'Aucune inscription active.'),
            T.sivFlag ? [act('Inscrire', 'plus', svFlag)] : null);

        const poundCard = K().card('Fourrière', 'lock', v.pound
            ? h('div', { class: 'siv-it' }, h('div', {}, h('b', {}, v.pound.lieu || 'Fourrière'), h('small', {}, v.pound.motif), h('small', {}, `Depuis le ${dShort(v.pound.at)} · ${v.pound.by}`)),
                T.sivRelease ? act('Lever', 'undo', () => svRelease(v.pound)) : null)
            : h('div', { class: 'muted-note' }, 'Le véhicule n\'est pas en fourrière.'),
            !v.pound && T.sivImpound ? [act('Mettre en fourrière', 'lock', svImpound, 'danger')] : null);

        const fineCard = K().card('Amendes', 'badge', v.fines.length ? h('div', { class: 'siv-list' }, v.fines.map((f) => h('div', { class: 'siv-it' },
            h('div', {}, h('b', {}, `${f.amount} €`, ' ', h('span', { class: `badge t-${f.paid ? 'ok' : 'warn'}` }, f.paid ? 'Réglée' : 'À payer')), h('small', {}, f.motif), h('small', {}, `${f.by} · ${dShort(f.at)}${f.pvNumber ? ` · PV ${f.pvNumber}` : ''}`)),
            !f.paid && T.sivFine ? act('Marquer réglée', 'check', () => svPay(f)) : null))) : h('div', { class: 'muted-note' }, 'Aucune amende enregistrée.'),
            T.sivFine ? [act('Verbaliser', 'plus', svFine)] : null);

        const past = [...v.flagHistory.map((f) => ({ at: f.liftedAt || f.at, t: `Radiation F.V.V. — ${f.kindLabel}`, s: `${f.liftMotif || ''} · ${f.liftedBy || ''}` })),
            ...v.poundHistory.map((p) => ({ at: p.releasedAt || p.at, t: 'Fourrière levée', s: `${p.lieu || ''} · ${p.motif} · ${p.releasedBy || ''}` }))].sort((a, b) => b.at - a.at);
        const histCard = K().card('Historique des mesures', 'clock', past.length ? h('div', { class: 'hist' }, past.map((e) => h('div', {}, h('time', {}, dShort(e.at)), h('div', {}, h('b', {}, e.t), h('small', {}, e.s))))) : h('div', { class: 'muted-note' }, 'Aucune mesure passée.'));

        box.replaceChildren(h('div', { class: 'djs' }, hero, h('div', { class: 'dgrid' }, h('div', { class: 'dcol' }, [fvvCard, fineCard, histCard]), h('div', { class: 'dcol side' }, [poundCard, insCard]))));
    }
    function svPanelView(box) {
        const fvv = SV.panel === 'fvv';
        const l = SV.list;
        box.replaceChildren(h('div', { class: 'djs' }, K().card(fvv ? 'Fichier des véhicules recherchés' : 'Véhicules en fourrière', fvv ? 'alert' : 'lock',
            l.length ? h('div', { class: 'siv-table' }, l.map((x) => h('button', { type: 'button', class: 'siv-tr', onclick: () => run(() => svSearch(x.plate)) },
                plateNode(x.plate), h('div', {}, h('b', {}, fvv ? x.kindLabel : (x.lieu || 'Fourrière')), h('small', {}, x.motif)), h('time', {}, `${x.by} · ${dShort(x.at)}`))))
                : h('div', { class: 'muted-note' }, fvv ? 'Aucun véhicule recherché.' : 'Aucun véhicule en fourrière.'),
            [button([icon('back'), 'Retour à la recherche'], 'sm', () => { SV.panel = null; svMain(); })])));
    }
    async function svMut(name, payload, msg) {
        const r = await api(name, payload);
        if (r.error) return false;
        svApply(r); toast(msg, 'success'); svMain(); return true;
    }
    async function svFlag() {
        const v = await K().formDialog({ title: 'Inscrire au fichier des véhicules recherchés', sub: SV.view.plate, icon: 'alert', tone: 'danger', okLabel: 'Inscrire',
            fields: [{ key: 'kind', label: "Motif d'inscription", type: 'select', options: (tconf().sivKinds || []).map((k) => [k.key, k.label]), span: 6 },
                { key: 'motif', label: 'Circonstances', type: 'textarea', rows: 3, span: 6, required: true, max: 300 }, { key: 'pvNumber', label: 'N° de PV / plainte', span: 6, max: 40 }] });
        if (v) await svMut('t_sivFlag', { plate: SV.view.plate, kind: v.kind, motif: v.motif, pvNumber: v.pvNumber }, 'Véhicule inscrit au F.V.V.');
    }
    async function svLift(f) {
        const v = await K().formDialog({ title: 'Radier une inscription', sub: `${SV.view.plate} — ${f.kindLabel}`, icon: 'x', okLabel: 'Radier',
            fields: [{ key: 'motif', label: 'Motif de la radiation', type: 'textarea', rows: 3, span: 6, required: true, max: 300, placeholder: 'Véhicule retrouvé, inscription erronée…' }] });
        if (v) await svMut('t_sivLift', { id: f.id, motif: v.motif }, 'Inscription radiée.');
    }
    async function svImpound() {
        const v = await K().formDialog({ title: 'Mise en fourrière', sub: SV.view.plate, icon: 'lock', tone: 'danger', okLabel: 'Mettre en fourrière',
            fields: [{ key: 'sel', label: 'Motif', type: 'select', options: tconf().sivImpoundMotifs || [], span: 6 }, { key: 'txt', label: 'Précision (obligatoire si « Autre »)', span: 6, max: 200 },
                { key: 'lieu', label: 'Lieu de fourrière', span: 6, max: 120, placeholder: 'Fourrière municipale de Paris' }] });
        if (!v) return;
        if (v.sel === 'Autre' && !v.txt) return toast('Précisez le motif.', 'error');
        await svMut('t_sivImpound', { plate: SV.view.plate, motif: withMotif(v.sel, v.txt), lieu: v.lieu }, 'Véhicule mis en fourrière.');
    }
    async function svRelease(p) {
        const v = await K().formDialog({ title: 'Lever la mise en fourrière', sub: SV.view.plate, icon: 'undo', okLabel: 'Lever', intro: 'Le véhicule pourra être restitué à son titulaire.', fields: [] });
        if (v) await svMut('t_sivRelease', { id: p.id }, 'Fourrière levée.');
    }
    async function svInsurance() {
        const cur = SV.view.insurance;
        const v = await K().formDialog({ title: "Renseigner l'assurance", sub: SV.view.plate, icon: 'shield', okLabel: 'Enregistrer',
            fields: [{ key: 'insurer', label: 'Assureur', type: 'select', options: tconf().sivInsurers || [], value: cur.insurer, span: 3 }, { key: 'policy', label: 'N° de contrat', value: cur.policy || '', span: 3, max: 40 },
                { key: 'status', label: 'Statut', type: 'select', options: [['valide', 'Valide'], ['expiree', 'Expirée'], ['resiliee', 'Résiliée']], value: cur.status || 'valide', span: 3 },
                { key: 'validUntil', label: "Valable jusqu'au", type: 'datetime', value: K().defaultDT(30, 12), span: 3 }] });
        if (v) await svMut('t_sivInsurance', { plate: SV.view.plate, insurer: v.insurer, policy: v.policy, status: v.status, validUntil: v.validUntil }, 'Assurance enregistrée.');
    }
    async function svFine() {
        const v = await K().formDialog({ title: 'Verbaliser le véhicule', sub: SV.view.plate, icon: 'badge', tone: 'danger', okLabel: 'Enregistrer l\'amende',
            fields: [{ key: 'amount', label: 'Montant (€)', type: 'number', value: 135, min: 1, max: 2000, span: 2, required: true }, { key: 'sel', label: 'Motif', type: 'select', options: tconf().sivFineMotifs || [], span: 4 },
                { key: 'txt', label: 'Précision (obligatoire si « Autre »)', span: 4, max: 200 }, { key: 'pvNumber', label: 'N° de PV', span: 2, max: 40 }] });
        if (!v) return;
        if (v.sel === 'Autre' && !v.txt) return toast('Précisez le motif.', 'error');
        await svMut('t_sivFine', { plate: SV.view.plate, amount: v.amount, motif: withMotif(v.sel, v.txt), pvNumber: v.pvNumber }, 'Amende enregistrée.');
    }
    async function svPay(f) { await svMut('t_sivFinePay', { id: f.id }, 'Amende marquée comme réglée.'); }

    const CB = { f: { q: '', status: 'ouvert' }, list: [], sel: null, d: null };
    const cbName = (c) => `${c.prenom || ''} ${(c.nom || '').toUpperCase()}`.trim();
    function cbSide() {
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Cabinet'), h('div', { class: 'side-sub' }, 'Fiches clients — secret professionnel')),
            h('div', { class: 'archive-filters' }, searchBox(CB.f.q, 'Client, n° de fiche, objet', debounce((v) => { CB.f.q = v; cbLoad(); })),
                segBar([['ouvert', 'Ouvertes'], ['clos', 'Closes'], ['', 'Toutes']], CB.f.status, (v) => { CB.f.status = v; cbSide(); cbLoad(); })),
            button([icon('plus'), 'Nouvelle fiche client'], 'primary block', () => run(cbNew)),
            h('div', { class: 'list-head' }, h('span', {}, 'Mes clients'), h('span', { class: 'count', id: 'cb-n' }, '0')),
            h('div', { class: 'archive-list', id: 'cb-list' }));
    }
    function cbListView() {
        const box = $('#cb-list'); if (!box) return;
        $('#cb-n').textContent = CB.list.length;
        box.replaceChildren(...(CB.list.length ? CB.list.map((x) => h('div', { class: `item${CB.sel === x.id ? ' active' : ''}`, onclick: () => run(() => cbSelect(x.id)) },
            h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, cbName(x.client)), h('span', { class: `badge t-${x.status === 'ouvert' ? 'ok' : 'grey'}` }, x.status === 'ouvert' ? 'Ouverte' : 'Close')),
            h('div', { class: 'item-sub' }, `${x.number} · ${x.objet}`))) : [h('div', { class: 'list-empty' }, 'Aucune fiche client.')]));
    }
    async function cbLoad() { const r = await api('t_cabList', { q: CB.f.q, status: CB.f.status }); if (!r.error) { CB.list = r.list || []; cbListView(); } }
    async function cbSelect(id) { const r = await api('t_cabGet', { id }); if (r.error) return; CB.sel = id; CB.d = r.file; cbListView(); cbMain(); K().setShowWs(true); }
    async function cbNew() {
        const v = await K().formDialog({ title: 'Nouvelle fiche client', sub: 'Ouverture du dossier au cabinet', icon: 'briefcase', wide: true, okLabel: 'Ouvrir la fiche',
            fields: [{ key: 'objet', label: 'Objet du dossier', span: 4, required: true, max: 200, placeholder: 'Défense — vol avec violence' }, { key: 'dossierNo', label: 'N° de procédure (facultatif)', span: 2, max: 40 },
                { section: 'Client' }, ...K().personFields({}, 'p_')] });
        if (!v) return;
        const r = await api('t_cabCreate', { objet: v.objet, dossierNo: v.dossierNo, client: K().pickPerson(v, 'p_') });
        if (r.error) return;
        toast(`Fiche ${r.number} ouverte.`, 'success'); await cbLoad(); await cbSelect(r.id);
    }
    const cbApply = (r, msg) => { if (r.error) return false; CB.d = r.file; if (msg) toast(msg, 'success'); cbMain(); cbLoad(); return true; };
    async function cbNote(kind) {
        const e = kind === 'entretien';
        const v = await K().formDialog({ title: e ? 'Compte rendu d\'entretien' : 'Note confidentielle', sub: CB.d.number, icon: e ? 'users' : 'message', okLabel: 'Enregistrer',
            fields: [...(e ? [{ key: 'at', label: 'Date et heure', type: 'datetime', span: 3 }, { key: 'lieu', label: 'Lieu', span: 2, max: 120, placeholder: 'Cabinet, commissariat…' }, { key: 'duration', label: 'Durée (min)', type: 'number', value: 30, min: 0, max: 1440, span: 1 }] : []),
                { key: 'text', label: e ? 'Résumé de l\'entretien' : 'Note', type: 'textarea', rows: 6, span: 6, required: true, max: 4000 }] });
        if (v) cbApply(await api('t_cabNote', { id: CB.d.id, kind, text: v.text, at: v.at, lieu: v.lieu, duration: v.duration }), 'Enregistré.');
    }
    async function cbFee() {
        const f = CB.d.fee || {};
        const v = await K().formDialog({ title: "Convention d'honoraires", sub: CB.d.number, icon: 'badge', okLabel: 'Enregistrer',
            intro: 'Une fois signée par les deux parties, la convention ne peut plus être modifiée.',
            fields: [{ key: 'mode', label: 'Mode de rémunération', type: 'select', options: tconf().cabinetModes || [], value: f.mode, span: 3 }, { key: 'amount', label: 'Montant (€)', type: 'number', value: f.amount || 0, min: 0, max: 1000000, span: 3 },
                { key: 'description', label: 'Prestations couvertes', type: 'textarea', rows: 4, value: f.description || '', span: 6, max: 600, placeholder: 'Assistance en garde à vue, plaidoirie devant le tribunal correctionnel…' }] });
        if (v) cbApply(await api('t_cabFee', { id: CB.d.id, mode: v.mode, amount: v.amount, description: v.description }), 'Convention enregistrée.');
    }
    async function cbSign(who) {
        const d = CB.d;
        const sig = await signaturePad(who === 'lawyer' ? "Signature de l'avocat" : 'Signature du client', d.number,
            who === 'lawyer' ? "Je certifie avoir conclu cette convention d'honoraires." : "Je reconnais avoir pris connaissance de la convention d'honoraires et l'accepte.");
        if (sig) cbApply(await api('t_cabSign', { id: d.id, who, signature: sig }), 'Signature enregistrée.');
    }
    function cbMain() {
        const d = CB.d; if (!d) return;
        const act = (label, ic, fn, cls) => button([icon(ic), h('span', { class: 't' }, label)], cls || '', () => run(fn), { title: label });
        const open = d.status === 'ouvert';
        toolbar(d.number, cbName(d.client), [h('span', { class: `badge t-${open ? 'ok' : 'grey'}` }, open ? 'Ouverte' : 'Close')],
            [...(open ? [act('Note', 'message', () => cbNote('note')), act('Entretien', 'users', () => cbNote('entretien')), act("Honoraires", 'badge', cbFee, d.sigs.client || d.sigs.lawyer ? 'hidden' : '')] : []),
                act(open ? 'Clore' : 'Rouvrir', open ? 'check' : 'undo', async () => cbApply(await api('t_cabStatus', { id: d.id, status: open ? 'clos' : 'ouvert' }), open ? 'Fiche close.' : 'Fiche rouverte.'))]);
        const c = d.client;
        const clientCard = K().card('Client', 'user', h('div', {},
            h('div', { class: 'cb-id' }, K().avatar(cbName(c), 'lg'), h('div', {}, h('b', {}, cbName(c)), h('span', {}, [c.naissance && `Né(e) le ${c.naissance}`, c.telephone].filter(Boolean).join(' · ') || '—'))),
            kv([['Objet', d.objet], ['Procédure liée', d.dossierNo], ['Ouverte le', K().dateFR(d.createdAt)]]),
            h('div', { class: 'siv-al info' }, icon('lock'), h('div', {}, h('b', {}, 'Secret professionnel'), h('small', {}, 'Cette fiche n\'est visible que de vous : ni la police, ni la justice, ni le bâtonnier n\'y ont accès.')))));
        const f = d.fee || {};
        const signed = d.sigs.client && d.sigs.lawyer;
        const feeCard = K().card("Convention d'honoraires", 'badge', f.mode ? h('div', {},
            kv([['Mode', f.mode], ['Montant', f.amount ? `${Number(f.amount).toLocaleString('fr-FR')} €` : '—'], ['Prestations', f.description], ['Règlement', f.paid ? 'Réglé' : (signed ? 'En attente' : '—')]]),
            h('div', { class: 'sigs', style: 'grid-template-columns:1fr 1fr;margin-top:10px' }, sigBox('Client', d.sigs.client, cbName(c)), sigBox('Avocat', d.sigs.lawyer, d.sigs.lawyer && d.sigs.lawyer.name)),
            h('div', { class: 'cb-acts' },
                !d.sigs.client ? act('Signature du client', 'pen', () => cbSign('client'), 'sm primary') : null,
                d.sigs.client && !d.sigs.lawyer ? act("Signer (avocat)", 'pen', () => cbSign('lawyer'), 'sm primary') : null,
                signed && !f.paid && !f.billed && f.amount > 0 ? act('Envoyer la facture', 'check', async () => { if (await K().formDialog({ title: 'Envoyer la facture ?', sub: `${f.amount} € au client`, icon: 'briefcase', okLabel: 'Envoyer', fields: [] })) cbApply(await api('t_cabBill', { id: d.id }), 'Facture envoyée.'); }, 'sm primary') : null,
                signed ? act(f.paid ? 'Marquer non réglé' : 'Marquer réglé', 'check', async () => cbApply(await api('t_cabPaid', { id: d.id, paid: !f.paid })), 'sm') : null))
            : h('div', { class: 'muted-note' }, 'Aucune convention rédigée.'), open && !f.mode ? [button([icon('plus'), 'Rédiger'], 'sm', () => run(cbFee))] : null);
        const feed = K().card('Notes et entretiens', 'clock', d.notes.length ? h('div', { class: 'cb-feed' }, d.notes.map((n) => h('div', { class: `cbn ${n.kind}` },
            h('div', { class: 'cbn-h' }, icon(n.kind === 'entretien' ? 'users' : 'message'), h('b', {}, n.kind === 'entretien' ? 'Entretien' : 'Note'), h('time', {}, dShort(n.at)),
                n.lieu ? h('span', {}, n.lieu) : null, n.duration ? h('span', {}, `${n.duration} min`) : null,
                open ? h('button', { type: 'button', class: 'cbn-x', title: 'Supprimer', onclick: () => run(async () => { if (await K().formDialog({ title: 'Supprimer cette entrée ?', icon: 'trash', tone: 'danger', okLabel: 'Supprimer', fields: [] })) cbApply(await api('t_cabNoteDelete', { noteId: n.id }), 'Supprimé.'); }) }, icon('trash')) : null),
            h('div', { class: 'cbn-t' }, n.text)))) : h('div', { class: 'muted-note' }, 'Aucune note ni entretien pour l\'instant.'));
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, h('div', { class: 'dgrid' }, h('div', { class: 'dcol' }, [clientCard, feed]), h('div', { class: 'dcol side' }, [feeCard]))));
    }

    const CI = { d: null, sel: null, timer: null };
    let CI_ST = { dispo: ['Disponible', '#18753c'], route: ['En route', '#d67200'], place: ['Sur place', '#7b4bd0'], pause: ['Indisponible', '#6b7280'], urgence: ['URGENCE', '#e1000f'] };
    let CI_PRIO = { 1: ['Urgent', '#e1000f'], 2: ['Normal', '#d67200'], 3: ['Différé', '#0a76f6'] };
    const NS = 'http://www.w3.org/2000/svg';
    const sv = (tag, attrs = {}, ...kids) => { const el = document.createElementNS(NS, tag); for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v); kids.flat().forEach((c) => el.append(c instanceof Node ? c : document.createTextNode(String(c)))); return el; };
    const since = (t) => { const m = Math.max(0, Math.floor((Date.now() / 1000 - t) / 60)); return m < 1 ? "à l'instant" : m < 60 ? `${m} min` : `${Math.floor(m / 60)} h ${String(m % 60).padStart(2, '0')}`; };

    function ciSide() {
        const d = CI.d || { units: [], calls: [], radio: {} };
        const free = d.units.filter((u) => u.status === 'dispo').length;
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Centre opérationnel'), h('div', { class: 'side-sub' }, 'Unités, appels et carte tactique')),
            window.myStatusBar && window.myStatusBar(d.dispo, (v) => { if (CI.d) CI.d.dispo = v; ciSide(); ciLoad(); }),
            h('div', { class: 'ci-radio' }, icon('radio'), h('div', {}, h('b', {}, (d.radio && d.radio.label) || 'Réseau tactique'), h('span', {}, `Fréquence ${(d.radio && d.radio.freq) || '—'}`))),
            d.seat && d.seat.enabled ? h('div', { class: 'ci-radio ci-seat-side' }, icon('shield'), h('div', {}, h('b', {}, d.seat.short), h('span', {}, d.seat.holder ? d.seat.holder.name : 'Poste vacant'))) : null,
            h('div', { class: 'rh-stats' }, [['Unités', d.units.length], ['Disponibles', free], ['Appels', d.calls.length], ['Urgents', d.calls.filter((c) => c.prio === 1).length]].map(([l, n]) => h('div', {}, h('b', {}, n), h('span', {}, l)))),
            h('div', { class: 'ci-legend' }, h('div', { class: 'list-head' }, h('span', {}, 'Statuts')), Object.values(CI_ST).map(([l, c]) => h('div', {}, h('i', { style: `background:${c}` }), l))));
    }
    async function ciLoad(first) {
        const r = await api('t_cicState', {});
        if (r.error) { if (first) emptyMain('users', 'Centre opérationnel', r.error); return; }
        if (Array.isArray(r.statuses) && r.statuses.length) CI_ST = Object.fromEntries(r.statuses.map((x) => [x.key, [x.label, x.color]]));
        if (Array.isArray(r.priorities) && r.priorities.length) CI_PRIO = Object.fromEntries(r.priorities.map((x) => [x.key, [x.label, x.color]]));
        const sig = JSON.stringify(r, (k, v) => (k === 'now' || k === 'ttl' ? undefined : (k === 'x' || k === 'y') && typeof v === 'number' ? Math.round(v / 40) : v));
        if (!first && $('#ci-root') && sig === CI.sig) return;
        CI.sig = sig;
        CI.d = r; ciSide();
        if (first || !$('#ci-root')) { ciMain(); K().setShowWs(true); } else {
            const sc = $('#jscroll'); const top = sc ? sc.scrollTop : 0;
            ciDraw();
            if (sc) sc.scrollTop = top;
        }
    }
    function ciPoll() {
        clearInterval(CI.timer);
        CI.timer = setInterval(() => { if (!$('#ci-root')) { clearInterval(CI.timer); return; } const ae = document.activeElement; if (!document.querySelector('.modal:not(.hidden)') && !(ae && $('#ci-root') && $('#ci-root').contains(ae) && (ae.tagName === 'INPUT' || ae.tagName === 'TEXTAREA'))) ciLoad(false); }, Math.max(2, (CI.d && CI.d.refresh) || 5) * 1000);
    }
    function ciMain() {
        const d = CI.d;
        toolbar('Centre opérationnel', `${d.units.length} unité${d.units.length > 1 ? 's' : ''} en service · ${d.calls.length} appel${d.calls.length > 1 ? 's' : ''}`, [],
            d.canCreate === false ? [] : [button([icon('plus'), h('span', { class: 't' }, 'Nouvel appel')], 'primary keep-label', () => run(ciNewCall), { title: 'Enregistrer un appel' })]);
        $('#jscroll').replaceChildren(h('div', { class: 'djs ci', id: 'ci-root' }));
        ciDraw(); ciPoll();
    }
    const ciUnitById = (id) => CI.d.units.find((u) => u.id === id);
    function ciDraw() {
        const d = CI.d, me = d.me, root = $('#ci-root'); if (!root) return;
        const parts = [];
        parts.push(ciTestBar());
        if (d.panics && d.panics.length) parts.push(ciPanics(d));
        if (d.seat && d.seat.enabled) parts.push(ciSeat(d.seat));
        if (me) {
            const call = d.calls.find((c) => c.id === me.callId);
            const mission = h('input', { type: 'text', value: me.mission || '', maxlength: 140, placeholder: 'Mission en cours (ex. patrouille secteur nord)' });
            const saveMission = () => run(async () => { if (mission.value !== (me.mission || '')) { const r = await api('t_cicStatus', { status: me.status, mission: mission.value }); if (!r.error) ciLoad(false); } });
            mission.addEventListener('change', saveMission);
            parts.push(h('div', { class: 'ci-crew', style: `--sc:${CI_ST[me.status][1]}` },
                h('div', { class: 'ci-crew-h' }, h('div', {}, h('small', {}, me.leader ? 'Ma patrouille (chef)' : 'Ma patrouille'), h('h3', {}, me.callsign), me.vehicle ? h('small', {}, [me.kind, me.vehicle, me.plate, me.sector].filter(Boolean).join(' · ')) : null), h('span', { class: 'ci-badge', style: `background:${CI_ST[me.status][1]}` }, CI_ST[me.status][0]),
                    me.status === 'urgence' ? null : h('button', { type: 'button', class: 'ci-sos', title: 'Alerter tous les agents du service (raccourci : touche U)', onclick: () => ciSos() }, icon('alert'), 'URGENCE'),
                    h('button', { type: 'button', class: 'ci-leave', onclick: () => run(async () => { if (await confirmDialog("Quitter l'unité", 'Vous ne serez plus visible sur la carte ni affecté aux appels.', 'Quitter')) { const r = await api('t_cicLeave', {}); if (!r.error) ciLoad(true); } }) }, me.leader ? 'Quitter / dissoudre' : 'Quitter la patrouille')),
                h('div', { class: 'ci-status' }, Object.entries(CI_ST).map(([k, [l, c]]) => h('button', { type: 'button', class: `ci-st${me.status === k ? ' on' : ''}`, style: `--c:${c}`, onclick: () => run(async () => { const r = await api('t_cicStatus', { status: k, mission: mission.value }); if (!r.error) ciLoad(false); }) }, h('i', {}), l))),
                h('div', { class: 'ci-crewlist' }, h('span', { class: 'ci-cm' }, icon('user'), h('b', {}, me.leader ? `${me.name} (chef)` : me.name), h('small', {}, me.gradeLabel || '')),
                    (me.crew || []).map((m) => h('span', { class: 'ci-cm' }, icon('user'), h('b', {}, m.self ? `${m.name} (vous)` : m.name), h('small', {}, m.gradeLabel || ''),
                        me.leader ? h('button', { type: 'button', class: 'ci-mini end', title: 'Retirer de la patrouille', onclick: () => run(async () => { await api('t_cicCrewKick', { id: m.id }); ciLoad(false); }) }, 'Retirer') : null))),
                h('div', { class: 'ci-mission' }, icon('pen'), mission),
                call ? h('div', { class: 'ci-assigned' }, icon('alert'), h('div', {}, h('b', {}, `Affecté : ${call.title}`), h('small', {}, call.address || 'Adresse non précisée'))) : null));
        } else {
            const P = d.patrol || { kinds: ['Patrouille'] };
            const mk = (label, el) => h('label', { class: 'ci-f' }, h('span', {}, label), el);
            const cs = h('input', { type: 'text', maxlength: 12, placeholder: 'ex. ALPHA-12', style: 'text-transform:uppercase' });
            const dl = h('datalist', { id: 'ci-kinds' }, (P.kinds || []).map((k) => h('option', { value: k })));
            const kind = h('input', { type: 'text', maxlength: 40, placeholder: 'ex. Patrouille VTT, BAC, contrôle alcool…', list: 'ci-kinds' });
            const veh = h('input', { type: 'text', maxlength: 40, placeholder: 'ex. Peugeot 5008 banalisé' });
            const sector = h('input', { type: 'text', maxlength: 60, placeholder: 'ex. Centre-ville / Vespucci' });
            const note = h('input', { type: 'text', maxlength: 200, placeholder: 'Équipement, observations… (facultatif)' });
            const join = () => run(async () => { const r = await api('t_cicJoin', { callsign: cs.value, kind: kind.value, vehicle: veh.value, sector: sector.value, note: note.value }); if (!r.error) { toast('Patrouille créée, vous êtes en service.', 'success'); ciLoad(true); } });
            CI.form = CI.form || {};
            Object.entries({ cs, kind, veh, sector, note }).forEach(([k, el]) => { el.value = CI.form[k] || ''; el.addEventListener('input', () => { CI.form[k] = el.value; }); });
            parts.push(h('div', { class: 'ci-join ci-create' }, h('div', { class: 'ci-create-h' }, icon('users'), h('div', {}, h('b', {}, "Vous n'êtes dans aucune patrouille"), h('small', {}, "Créez votre patrouille, ou rejoignez celle d'un collègue ci-dessous."))),
                h('div', { class: 'ci-create-g' }, mk('Indicatif *', cs), mk('Type de patrouille *', kind), dl, mk('Véhicule *', veh), mk('Secteur *', sector), mk('Détails', note)),
                h('button', { type: 'button', class: 'tb-btn', onclick: join }, 'Créer ma patrouille')));
            const open = d.units.filter((u) => (u.crew || []).length + 1 < 4);
            if (open.length) parts.push(h('div', { class: 'ci-panel ci-joinlist' }, h('h3', {}, icon('users'), 'Rejoindre une patrouille'), open.map((u) => h('div', { class: 'ci-unit' }, h('div', { class: 'ci-unit-m' }, h('b', {}, u.callsign), h('span', {}, [u.name].concat((u.crew || []).map((m) => m.name)).join(', ')), u.vehicle ? h('small', {}, [u.kind, u.vehicle, u.plate, u.sector].filter(Boolean).join(' · ')) : null), h('button', { type: 'button', class: 'ci-mini go', onclick: () => run(async () => { const r = await api('t_cicCrewJoin', { unit: u.id }); if (!r.error) { toast('Vous avez rejoint ' + u.callsign + '.', 'success'); ciLoad(true); } }) }, 'Rejoindre')))));
        }
        parts.push(h('div', { class: 'ci-mapbox' }, ciMap(), h('div', { class: 'ci-info', id: 'ci-info' })));
        parts.push(h('div', { class: 'ci-cols' },
            h('div', { class: 'ci-panel calls' }, h('h3', {}, icon('alert'), `Appels en cours (${d.calls.length})`),
                d.calls.length ? d.calls.map(ciCallRow) : h('div', { class: 'list-empty' }, 'Aucun appel en cours.')),
            h('div', { class: 'ci-panel units' }, h('h3', {}, icon('users'), `Unités en service (${d.units.length})`),
                d.units.length ? d.units.map(ciUnitRow) : h('div', { class: 'list-empty' }, 'Aucune unité en service.'))));
        if (d.command) parts.push(h('div', { class: 'ci-cmd' }, h('h3', {}, icon('lock'), 'Poste de commandement'),
            h('p', {}, `${d.seat && d.seat.enabled ? 'Régulation ' + d.seat.short + ' : ' : ''}vous pouvez affecter n'importe quelle unité à un appel, clôturer tout appel et retirer une unité du service.`),
            h('h4', { class: 'rh-h' }, 'Derniers appels clôturés'),
            d.history && d.history.length ? h('table', { class: 'rh-tbl' }, h('thead', {}, h('tr', {}, ['Heure', 'Appel', 'Résultat', 'Clôturé par'].map((x) => h('th', {}, x)))),
                h('tbody', {}, d.history.map((x) => h('tr', {}, h('td', {}, K().timeFR(x.at)), h('td', {}, x.title), h('td', {}, x.result || '—'), h('td', {}, x.by))))) : h('div', { class: 'list-empty' }, 'Aucune clôture récente.')));
        root.replaceChildren(...parts.filter(Boolean));
        ciInfo();
    }
    const MAP_GEO = { x: -5874, y: 8849, size: 13298 };
    const MAP_Z = 5;
    function mapTiles(G, cx, cy, w, hgt) {
        const g = sv('g', {});
        const layer = (z) => {
            const n = 2 ** z, t = G.size / n;
            const at = (v) => Math.min(n - 1, Math.max(0, Math.floor(v / t)));
            for (let x = at(cx - w / 2 - G.x); x <= at(cx + w / 2 - G.x); x++)
                for (let y = at(cy - hgt / 2 + G.y); y <= at(cy + hgt / 2 + G.y); y++)
                    g.append(sv('image', { href: `tiles/${z}/${x}/${y}.jpg`, x: G.x + x * t, y: -G.y + y * t, width: t + w / 1500, height: t + w / 1500, preserveAspectRatio: 'none' }));
        };
        const z = Math.min(MAP_Z, Math.max(0, Math.ceil(Math.log2((G.size / w) * 1100 / 256))));
        if (z > 2) layer(2);
        layer(z);
        return g;
    }
    const ciGeo = () => ({ ...MAP_GEO, ...((CI.d && CI.d.map) || {}) });
    const ciFit = () => {
        const d = CI.d, pts = [...d.units, ...d.calls.filter((c) => c.x != null)].filter((p) => p.x || p.y);
        if (!pts.length) return { cx: 150, cy: 1000, w: 3200 };
        const xs = pts.map((p) => p.x), ys = pts.map((p) => p.y);
        const w = Math.max(1400, (Math.max(...xs) - Math.min(...xs)) * 1.5, (Math.max(...ys) - Math.min(...ys)) * 1.5 / 0.42);
        return { cx: (Math.max(...xs) + Math.min(...xs)) / 2, cy: -(Math.max(...ys) + Math.min(...ys)) / 2, w };
    };
    function ciMap() {
        const d = CI.d, G = ciGeo();
        if (!CI.view) CI.view = ciFit();
        const V = CI.view, ar = 0.46, vh = V.w * ar, k = V.w / 1000;
        const svg = sv('svg', { viewBox: `${V.cx - V.w / 2} ${V.cy - vh / 2} ${V.w} ${vh}`, class: 'ci-map', preserveAspectRatio: 'xMidYMid slice' });
        svg.append(sv('rect', { x: V.cx - V.w * 3, y: V.cy - V.w * 3, width: V.w * 6, height: V.w * 6, fill: '#fff' }));
        svg.append(mapTiles(G, V.cx, V.cy, V.w, vh));
        const pt = (x, y) => sv('g', { class: 'ci-pt', transform: `translate(${x} ${-y}) scale(${k})`, style: 'cursor:pointer' });
        d.calls.filter((c) => c.x != null && c.y != null).forEach((c) => {
            const col = CI_PRIO[c.prio][1], g = pt(c.x, c.y);
            g.append(sv('circle', { r: 26, fill: col, 'fill-opacity': .2, class: c.prio === 1 ? 'ci-pulse' : '' }), sv('path', { d: 'M0 -15 L14 11 L-14 11 Z', fill: col, stroke: '#fff', 'stroke-width': 3 }),
                sv('text', { y: 30, 'text-anchor': 'middle', fill: '#fff', 'font-size': 13, 'font-weight': 700, stroke: '#0b1a2b', 'stroke-width': 3.5, 'paint-order': 'stroke' }, c.title.length > 22 ? c.title.slice(0, 21) + '…' : c.title));
            g.addEventListener('click', (e) => { e.stopPropagation(); CI.sel = { t: 'call', id: c.id }; ciInfo(); }); svg.append(g);
        });
        d.units.filter((u) => u.x || u.y).forEach((u) => {
            const col = CI_ST[u.status][1], g = pt(u.x, u.y);
            if (u.status === 'urgence') g.append(sv('circle', { r: 28, fill: col, 'fill-opacity': .3, class: 'ci-pulse' }));
            g.append(sv('circle', { r: u.self ? 12 : 10, fill: col, stroke: '#fff', 'stroke-width': u.self ? 4.5 : 3.5 }), sv('text', { y: -17, 'text-anchor': 'middle', fill: '#fff', 'font-size': 14, 'font-weight': 700, stroke: '#0b1a2b', 'stroke-width': 3.5, 'paint-order': 'stroke' }, u.callsign));
            g.addEventListener('click', (e) => { e.stopPropagation(); CI.sel = { t: 'unit', id: u.id }; ciInfo(); }); svg.append(g);
        });
        const zoom = (f) => { CI.view.w = Math.min(14000, Math.max(300, CI.view.w * f)); ciRedrawMap(); };
        svg.addEventListener('wheel', (e) => { e.preventDefault(); zoom(e.deltaY > 0 ? 1.25 : 0.8); }, { passive: false });
        let drag = null;
        svg.addEventListener('pointerdown', (e) => { drag = { x: e.clientX, y: e.clientY, cx: V.cx, cy: V.cy }; svg.setPointerCapture(e.pointerId); });
        svg.addEventListener('pointermove', (e) => { if (!drag) return; const r = svg.getBoundingClientRect(), f = V.w / r.width; V.cx = drag.cx - (e.clientX - drag.x) * f; V.cy = drag.cy - (e.clientY - drag.y) * f; svg.setAttribute('viewBox', `${V.cx - V.w / 2} ${V.cy - vh / 2} ${V.w} ${vh}`); });
        svg.addEventListener('pointerup', () => { if (drag) { drag = null; ciRedrawMap(); } });
        const ctl = h('div', { class: 'ci-ctl' }, h('button', { type: 'button', title: 'Zoom avant', onclick: () => zoom(0.6) }, '+'), h('button', { type: 'button', title: 'Zoom arrière', onclick: () => zoom(1.6) }, '−'),
            h('button', { type: 'button', title: 'Tout afficher', onclick: () => { CI.view = ciFit(); ciRedrawMap(); } }, icon('radio')),
            h('button', { type: 'button', title: 'Ma position', onclick: () => { const m = CI.d.me; if (m) { CI.view = { cx: m.x, cy: -m.y, w: 1200 }; ciRedrawMap(); } } }, icon('user')));
        return h('div', { class: 'ci-mapwrap' }, svg, ctl);
    }
    function ciRedrawMap() { const w = $('.ci-mapwrap'); if (w) w.replaceWith(ciMap()); }
    function ciInfo() {
        const box = $('#ci-info'); if (!box) return;
        const s = CI.sel; let el = null;
        if (s && s.t === 'unit') { const u = ciUnitById(s.id); if (u) el = h('div', {}, h('b', {}, u.callsign, u.operator && CI.d.seat ? h('span', { class: 'ci-op' }, CI.d.seat.short) : null), ` — ${u.name} · ${CI_ST[u.status][0]}${u.mission ? ' · ' + u.mission : ''}`); }
        if (s && s.t === 'call') { const c = CI.d.calls.find((x) => x.id === s.id); if (c) el = h('div', {}, h('b', {}, c.title), ` — ${c.address || 'sans adresse'} · ${CI_PRIO[c.prio][0]}${c.units.length ? ' · ' + c.units.join(', ') : ''}`); }
        box.replaceChildren(el || h('div', { class: 'muted-note' }, 'Touchez une unité ou un appel sur la carte pour voir le détail.'));
    }
    function ciCallRow(c) {
        const d = CI.d, me = d.me, mine = me && c.units.includes(me.callsign);
        return h('div', { class: `ci-call p${c.prio}` }, h('div', { class: 'ci-call-h' }, h('span', { class: 'ci-prio', style: `background:${CI_PRIO[c.prio][1]}` }, CI_PRIO[c.prio][0]), h('b', {}, c.title), h('small', {}, `il y a ${since(c.at)}`)),
            h('div', { class: 'ci-call-b' }, c.address || 'Adresse non précisée', c.note ? h('em', {}, ` — ${c.note}`) : null),
            h('div', { class: 'ci-call-u' }, c.units.length ? c.units.map((u) => h('span', { class: 'badge t-info' }, u)) : h('span', { class: 'muted-note' }, 'Aucune unité affectée')),
            h('div', { class: 'ci-call-a' },
                me && (d.command || d.selfAssign !== false) ? (mine ? h('button', { type: 'button', class: 'ci-mini', onclick: () => run(async () => { await api('t_cicAssign', { call: c.id, unit: me.id, remove: true }); ciLoad(false); }) }, 'Me retirer')
                    : h('button', { type: 'button', class: 'ci-mini go', onclick: () => run(async () => { await api('t_cicAssign', { call: c.id, unit: me.id }); ciLoad(false); }) }, 'Me rattacher')) : null,
                d.command ? h('button', { type: 'button', class: 'ci-mini', onclick: () => run(() => ciAssign(c)) }, 'Affecter une unité') : null,
                h('button', { type: 'button', class: 'ci-mini end', onclick: () => run(() => ciClose(c)) }, 'Clôturer')));
    }
    function ciSeatCall(name, args, okMsg) {
        return run(async () => { const r = await api(name, args || {}); if (!r.error) { if (okMsg) toast(typeof okMsg === 'function' ? okMsg(r) : okMsg, 'success'); ciLoad(false); } });
    }
    CI.seen = new Set();
    let ciAudio = null;
    function ciBeep(seconds) {
        try {
            const A = window.AudioContext || window.webkitAudioContext; if (!A) return;
            if (ciAudio) { try { ciAudio.close(); } catch (e) { } }
            const c = new A(); ciAudio = c; const T = Math.max(1, Math.min(seconds || 5, 30)); let t = c.currentTime, i = 0;
            while (t - c.currentTime < T - 0.2) { const o = c.createOscillator(), g = c.createGain(); o.type = 'square'; o.frequency.value = i % 2 ? 660 : 880; g.gain.value = 0.08; o.connect(g); g.connect(c.destination); o.start(t); o.stop(t + 0.18); t += 0.22; i += 1; }
            setTimeout(() => { try { c.close(); } catch (e) { } if (ciAudio === c) ciAudio = null; }, T * 1000 + 300);
        } catch (e) { }
    }
    function ciTestBar() {
        if (IN_GAME) return null;
        return h('div', { class: 'ci-test' }, icon('info'), h('div', {}, h('b', {}, 'Aperçu — tester l\'alerte URGENCE'), h('small', {}, 'Sonnerie de 5 secondes, bandeau rouge et point sur la carte.')),
            h('button', { type: 'button', class: 'ci-sos', onclick: () => run(async () => { const r = await api('t_cicPanic', {}); if (!r.error) { ciBeep(5); toast('Alerte envoyée à tous les services (PN · GN · PM).', 'success'); ciLoad(false); } }) }, icon('alert'), '/pannic'),
            h('button', { type: 'button', class: 'ci-mini', onclick: () => run(async () => { await api('t_cicSimPanic', {}); ciBeep(5); ciLoad(false); }) }, 'Simuler un collègue'));
    }
    function ciSos() {
        return run(async () => {
            if (!(await confirmDialog("Alerte URGENCE", "Tous les agents du service seront alertés (son, position sur la carte). N'utilisez cette alerte qu'en cas de danger.", 'Envoyer l\'alerte'))) return;
            const r = await api('t_cicPanic', {}); if (!r.error) { toast('Alerte urgence envoyée.', 'success'); ciLoad(false); }
        });
    }
    function ciPanics(d) {
        const fresh = d.panics.filter((a) => !CI.seen.has(a.id + ':' + a.at));
        d.panics.forEach((a) => CI.seen.add(a.id + ':' + a.at));
        if (fresh.length && !d.panics.every((a) => a.id === (d.me && d.me.id))) ciBeep(5);
        return h('div', { class: 'ci-panics' }, d.panics.map((a) => {
            const u = ciUnitById(a.id); const own = d.me && d.me.id === a.id;
            return h('div', { class: 'ci-panic' }, icon('alert'),
                h('div', {}, h('b', {}, `URGENCE${a.orgLabel ? ' ' + a.orgLabel : ''} — ${a.callsign}`), h('small', {}, `${a.name} · ${K().ago(a.at)}`)),
                u ? h('button', { type: 'button', class: 'ci-mini', onclick: () => { CI.sel = a.id; ciDraw(); } }, 'Voir sur la carte') : null,
                (own || (d.command && (!a.org || (d.me && true)))) ? h('button', { type: 'button', class: 'ci-mini end', onclick: () => run(async () => { const r = await api('t_cicPanicEnd', { id: a.id }); if (!r.error) { toast('Alerte levée.', 'success'); ciLoad(false); } }) }, 'Lever l\'alerte') : null);
        }));
    }
    function ciHandover() {
        return run(async () => {
            const v = await K().formDialog({ title: 'Consignes de relève', sub: 'Visibles par le prochain titulaire du poste', icon: 'pen', okLabel: 'Enregistrer',
                fields: [{ key: 'text', label: 'Consignes', type: 'textarea', rows: 4, span: 6, value: (CI.d.seat.handover && CI.d.seat.handover.text) || '', maxlength: 400 }] });
            if (!v) return;
            const r = await api('t_cicHandover', { text: v.text }); if (!r.error) { toast('Consignes enregistrées.', 'success'); ciLoad(false); }
        });
    }
    function ciSeat(s) {
        const hold = s.holder, btn = (txt, cls, fn) => h('button', { type: 'button', class: `ci-mini ${cls || ''}`, onclick: fn }, txt);
        const acts = [];
        if (s.canTake) acts.push(btn(`Prendre le poste ${s.short}`, 'go', () => ciSeatCall('t_cicSeatTake', {}, `Vous tenez le poste ${s.short}.`)));
        if (s.canOverride) acts.push(btn(`Reprendre le poste ${s.short}`, 'go', () => run(async () => { if (await confirmDialog(`Reprendre le poste ${s.short}`, `${hold.name} sera remplacé(e) à la régulation du centre.`, 'Reprendre')) { const r = await api('t_cicSeatTake', {}); if (!r.error) { toast(`Vous tenez le poste ${s.short}.`, 'success'); ciLoad(false); } } })));
        if (s.canRequest) acts.push(btn(`Demander le poste ${s.short}`, '', () => ciSeatCall('t_cicSeatRequest', {}, 'Demande envoyée au titulaire.')));
        if (hold && (hold.self || s.canRelease)) acts.push(btn('Consignes de relève', '', () => ciHandover()));
        if (s.canRelease) acts.push(btn(hold && hold.self ? 'Libérer le poste' : 'Libérer (forcer)', 'end', () => run(async () => { if (await confirmDialog(`Libérer le poste ${s.short}`, hold && hold.self ? 'Le centre n\'aura plus de régulateur tant que le poste est vacant.' : `${hold.name} ne tiendra plus le poste.`, 'Libérer')) { const r = await api('t_cicSeatRelease', {}); if (!r.error) { toast('Poste libéré.', 'success'); ciLoad(false); } } })));
        const q = s.request, extra = [];
        if (s.outcome) extra.push(h('div', { class: `ci-seat-note ${s.outcome.accepted ? 'ok' : 'ko'}` }, s.outcome.accepted ? `Demande acceptée${s.outcome.by ? ' par ' + s.outcome.by : ''} : vous tenez le poste ${s.short}.` : s.outcome.expired ? 'Demande expirée sans réponse.' : `Demande refusée${s.outcome.by ? ' par ' + s.outcome.by : ''}.`));
        if (q) {
            if (q.mine) extra.push(h('div', { class: 'ci-seat-req' }, icon('clock'), h('div', {}, h('b', {}, 'Demande envoyée'), h('small', {}, `En attente de réponse (${Math.ceil(q.ttl)} s)`)), btn('Annuler', '', () => ciSeatCall('t_cicSeatCancel', {}))));
            else extra.push(h('div', { class: 'ci-seat-req' }, icon('alert'), h('div', {}, h('b', {}, `${q.name} demande le poste ${s.short}`), h('small', {}, `${q.gradeLabel || ''} · ${Math.ceil(q.ttl)} s restantes`)),
                s.canAnswer ? h('span', { class: 'ci-seat-btns' }, btn('Accepter', 'go', () => ciSeatCall('t_cicSeatAnswer', { accept: true }, 'Poste transmis.')), btn('Refuser', 'end', () => ciSeatCall('t_cicSeatAnswer', { accept: false }))) : null));
        }
        return h('div', { class: `ci-seat${hold ? '' : ' vacant'}` },
            h('div', { class: 'ci-seat-h' }, h('span', { class: 'ci-seat-tag' }, s.short), h('div', {}, h('small', {}, s.title || 'Régulation du centre'),
                h('b', {}, hold ? `${hold.name}${hold.self ? ' (vous)' : ''}` : 'Poste vacant'), hold ? h('em', {}, `${hold.gradeLabel || ''} · depuis ${since(hold.since)}`) : h('em', {}, `Grade ${s.minGrade}+ pour l'occuper`))),
            acts.length ? h('div', { class: 'ci-seat-acts' }, acts) : null,
            s.handover ? h('div', { class: 'ci-handover' }, icon('pen'), h('div', {}, h('small', {}, `Consignes de relève — ${s.handover.by} · ${K().ago(s.handover.at)}`), h('span', {}, s.handover.text))) : null,
            ...extra);
    }
    function ciUnitRow(u) {
        const d = CI.d;
        return h('div', { class: `ci-unit${u.self ? ' self' : ''}`, onclick: () => { CI.sel = { t: 'unit', id: u.id }; ciInfo(); } }, h('i', { class: u.status === 'urgence' ? 'pulse' : '', style: `background:${CI_ST[u.status][1]}` }),
            h('div', { class: 'ci-unit-m' }, h('b', {}, u.callsign, u.self ? h('em', {}, ' (vous)') : null, u.operator && d.seat ? h('span', { class: 'ci-op' }, d.seat.short) : null), h('span', {}, [`${u.name} · ${u.gradeLabel}`].concat((u.crew || []).map((m) => m.name)).join(' + ')), u.vehicle ? h('small', {}, [u.kind, u.vehicle, u.plate, u.sector].filter(Boolean).join(' · ')) : null, u.mission ? h('small', {}, u.mission) : null),
            h('div', { class: 'ci-unit-s' }, h('span', { style: `color:${CI_ST[u.status][1]}` }, CI_ST[u.status][0]), h('small', {}, since(u.since))),
            d.command && !u.self ? h('button', { type: 'button', class: 'ci-mini end', title: 'Retirer du service', onclick: (e) => { e.stopPropagation(); run(async () => { if (await confirmDialog('Retirer cette unité', `${u.callsign} (${u.name}) sera retirée du service.`, 'Retirer', true)) { await api('t_cicKick', { id: u.id }); ciLoad(false); } }); } }, 'Retirer') : null);
    }
    async function ciNewCall() {
        const v = await K().formDialog({ title: 'Nouvel appel', sub: 'Enregistrer un événement à traiter', icon: 'alert', okLabel: "Enregistrer l'appel",
            fields: [{ key: 'title', label: "Nature de l'appel", required: true, span: 4, max: 80, placeholder: 'ex. Rixe sur la voie publique' }, { key: 'prio', label: 'Priorité', type: 'select', span: 2, value: '2', options: [['1', 'Urgent'], ['2', 'Normal'], ['3', 'Différé']] },
                { key: 'address', label: 'Adresse / lieu', span: 6, max: 100 }, { key: 'note', label: 'Précisions', type: 'textarea', rows: 3, span: 6, max: 300 },
                { key: 'here', label: 'Placer sur la carte à ma position', type: 'check', value: true, span: 6 }] });
        if (!v) return;
        const r = await api('t_cicCall', { title: v.title, prio: Number(v.prio), address: v.address, note: v.note, here: v.here });
        if (!r.error) { toast('Appel enregistré.', 'success'); ciLoad(false); }
    }
    async function ciAssign(c) {
        const free = CI.d.units;
        if (!free.length) return toast('Aucune unité en service.', 'error');
        const v = await K().formDialog({ title: 'Affecter une unité', sub: c.title, icon: 'users', okLabel: 'Affecter',
            fields: [{ key: 'unit', label: 'Unité', type: 'select', span: 6, options: free.map((u) => [u.id, `${u.callsign} — ${u.name} (${CI_ST[u.status][0]})`]) }] });
        if (!v) return;
        const r = await api('t_cicAssign', { call: c.id, unit: v.unit });
        if (!r.error) { toast('Unité affectée.', 'success'); ciLoad(false); }
    }
    async function ciClose(c) {
        const v = await K().formDialog({ title: "Clôturer l'appel", sub: c.title, icon: 'check', okLabel: 'Clôturer',
            fields: [{ key: 'result', label: 'Résultat / suite donnée', span: 6, max: 120, placeholder: 'ex. Interpellation, main courante, rien à signaler' }] });
        if (!v) return;
        const r = await api('t_cicClose', { id: c.id, result: v.result });
        if (!r.error) { toast('Appel clôturé.', 'success'); ciLoad(false); }
    }

    const JN = { day: null, kind: '', list: [] };
    const JN_KINDS = [['', 'Tout'], ['appel', 'Appels'], ['affectation', 'Affectations'], ['panique', 'Urgences'], ['poste', 'Poste'], ['service', 'Service'], ['releve', 'Relèves'], ['note', 'Notes'], ['externe', 'Public']];
    const dayStart = (d) => { const x = new Date(d); x.setHours(0, 0, 0, 0); return Math.floor(x.getTime() / 1000); };
    const jnLabel = (ts) => new Date(ts * 1000).toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
    function jnSide() {
        const from = JN.day || dayStart(new Date());
        const shift = (n) => { JN.day = from + n * 86400; jnLoad(); };
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Main courante'), h('div', { class: 'side-sub' }, 'Journal horodaté du centre opérationnel')),
            h('div', { class: 'archive-filters' }, h('div', { class: 'jn-day' }, h('button', { type: 'button', class: 'ci-mini', onclick: () => shift(-1) }, '‹'), h('b', {}, jnLabel(from)), h('button', { type: 'button', class: 'ci-mini', onclick: () => shift(1) }, '›'),
                h('button', { type: 'button', class: 'ci-mini', onclick: () => { JN.day = null; jnLoad(); } }, "Aujourd'hui")),
            h('div', { class: 'jn-kinds' }, JN_KINDS.map(([k, l]) => h('button', { type: 'button', class: `pl-chip${JN.kind === k ? ' on' : ''}`, onclick: () => { JN.kind = k; jnLoad(); } }, l)))));
    }
    async function jnLoad() {
        const from = JN.day || dayStart(new Date());
        const r = await api('t_cicJournal', { from, to: from + 86400, kind: JN.kind });
        if (r.error) return emptyMain('file', 'Main courante', r.error);
        JN.list = r.list; JN.from = from; jnSide(); jnMain(); K().setShowWs(true);
    }
    function jnMain() {
        toolbar('Main courante', `${JN.list.length} entrée${JN.list.length > 1 ? 's' : ''} · ${jnLabel(JN.from)}`, [],
            [button([icon('plus'), h('span', { class: 't' }, 'Ajouter une note')], 'primary keep-label', () => run(jnNote)),
             button([icon('copy'), h('span', { class: 't' }, 'Exporter')], 'keep-label', () => run(jnExport), { title: 'Copier / télécharger la main courante du jour' })]);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, JN.list.length ? h('div', { class: 'jn-list' }, JN.list.map((e) =>
            h('div', { class: `jn-row k-${e.kind}` }, h('time', {}, K().timeFR(e.at)), h('span', { class: 'jn-k' }, (JN_KINDS.find((x) => x[0] === e.kind) || [0, e.kind])[1]), h('span', { class: 'jn-t' }, e.text), e.author ? h('small', {}, e.author) : null)))
            : h('div', { class: 'muted-center' }, 'Aucune entrée pour cette journée.')));
    }
    async function jnNote() {
        const v = await K().formDialog({ title: 'Ajouter une note', sub: 'Inscrite à la main courante, horodatée à votre nom', icon: 'pen', okLabel: 'Ajouter', fields: [{ key: 'text', label: 'Note', type: 'textarea', rows: 3, span: 6, required: true, maxlength: 300 }] });
        if (!v) return;
        const r = await api('t_cicJournalNote', { text: v.text }); if (!r.error) { toast('Note ajoutée.', 'success'); jnLoad(); }
    }
    async function jnExport() {
        const r = await api('t_cicJournalExport', { from: JN.from, to: JN.from + 86400, kind: JN.kind });
        if (r.error) return;
        let ok = false;
        try { await navigator.clipboard.writeText(r.text); ok = true; } catch (e) { }
        try {
            const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([r.text], { type: 'text/plain;charset=utf-8' })); a.download = r.filename || 'main-courante.txt'; document.body.append(a); a.click(); a.remove();
        } catch (e) { }
        toast(ok ? 'Main courante copiée dans le presse-papiers.' : 'Export prêt.', 'success');
    }
    Justice.registerModule('journal', { async enter() { JN.kind = ''; jnSide(); emptyMain('file', 'Main courante', 'Chargement…'); await jnLoad(); } });

    const FI = { nom: '', prenom: '', ref: '', d: null, tab: 'synthese' };
    const VERDICT = { culpabilite: 'Culpabilité', relaxe: 'Relaxe', non_lieu: 'Non-lieu' };
    function fiSide() {
        const nom = h('input', { type: 'text', placeholder: 'Nom', value: FI.nom, maxlength: 60, autocomplete: 'off' });
        const pre = h('input', { type: 'text', placeholder: 'Prénom (facultatif)', value: FI.prenom, maxlength: 60, autocomplete: 'off' });
        const go = () => run(async () => { FI.nom = nom.value.trim(); FI.prenom = pre.value.trim(); FI.ref = ''; FI.tab = 'synthese'; await fiSearch(); });
        [nom, pre].forEach((i) => i.addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); }));
        const ppl = FI.d && FI.d.people.length > 1 ? FI.d.people : [];
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Fichier des personnes'), h('div', { class: 'side-sub' }, 'Identité, permis, casier, procédures et véhicules')),
            h('div', { class: 'archive-filters' }, h('label', { class: 'search' }, icon('user'), nom), h('label', { class: 'search' }, icon('user'), pre), button([icon('search'), h('span', { class: 't' }, 'Consulter')], 'primary keep-label', go)),
            ppl.length ? h('div', { class: 'list-head' }, h('span', {}, 'Identités'), h('span', { class: 'count' }, String(ppl.length))) : null,
            ppl.length ? h('div', { class: 'archive-list' }, ppl.map((x) => h('div', { class: 'item', onclick: () => run(() => fiOpen({ ref: x.id, nom: x.nom, prenom: x.prenom })) },
                h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, `${x.nom} ${x.prenom}`)), h('div', { class: 'item-sub' }, x.naissance ? `Né(e) le ${x.naissance}` : '—')))) : null);
    }
    async function fiSearch() {
        const r = await api('t_fiche', { nom: FI.nom, prenom: FI.prenom, ref: FI.ref });
        if (r.error) return;
        FI.d = r;
        if (r.people.length === 1) { FI.ref = r.people[0].id; PM.embedded = true; PM.list = r.permisView ? [r.permisView] : []; PM.sel = r.permisView ? r.permisView.ref : null; }
        fiSide(); fiMain(); K().setShowWs(true);
    }
    async function fiOpen(x) {
        FI.nom = x.nom || ''; FI.prenom = x.prenom || ''; FI.ref = x.ref || ''; FI.tab = 'synthese';
        if (Justice.module() !== 'fiche') await Justice.openCategory(['personnes'], 'fiche');
        fiSide(); await fiSearch();
    }
    async function fiPlate(plate) {
        await Justice.openCategory(['vehicules'], 'siv');
        await svSearch(plate);
    }
    function fiRow(title, sub, extra) { return h('div', { class: 'fi-row' }, h('div', { class: 'fi-t' }, h('b', {}, title), sub ? h('small', {}, sub) : null), extra || null); }
    function fiList(list, row, empty) { return list && list.length ? h('div', { class: 'fi-list' }, list.map(row)) : h('div', { class: 'muted-center' }, empty); }
    function fiVehBadge(v) {
        if (v.insured === true) return h('span', { class: 'badge t-ok' }, v.days != null ? `Assuré · ${v.days} j` : 'Assuré');
        if (v.insured === false) return h('span', { class: 'badge t-danger' }, 'Non assuré');
        return h('span', { class: 'badge' }, 'Assurance ?');
    }
    const fiShrink = (src) => new Promise((done, fail) => {
        const img = new Image();
        img.onload = () => {
            const cw = Math.min(img.width, img.height * 0.8), ch = cw / 0.8;
            const cv = h('canvas', { width: 400, height: 500 });
            cv.getContext('2d').drawImage(img, (img.width - cw) / 2, (img.height - ch) / 2, cw, ch, 0, 0, 400, 500);
            done(cv.toDataURL('image/jpeg', 0.75));
        };
        img.onerror = fail;
        img.src = src;
    });
    async function fiPhoto() {
        let image;
        if (typeof GetParentResourceName === 'function') {
            const r = await post('takePhoto', { target: 'near' });
            if (r.error) return toast(r.error, 'error');
            if (!r.image) return;
            image = await fiShrink(r.image);
        } else {
            const cv = h('canvas', { width: 400, height: 500 }), g = cv.getContext('2d');
            g.fillStyle = '#c9d2e6'; g.fillRect(0, 0, 400, 500); g.fillStyle = '#4a5578';
            g.beginPath(); g.arc(200, 190, 90, 0, 7); g.fill(); g.beginPath(); g.arc(200, 500, 180, Math.PI, 0); g.fill();
            image = cv.toDataURL('image/jpeg', 0.75);
        }
        const x = await api('t_photoSave', { ref: FI.d.ref, data: image });
        if (!x.error) { FI.d.photo = { data: image, by: 'vous', at: Math.floor(Date.now() / 1000) }; toast('Photo ajoutée à la fiche.', 'success'); fiMain(); }
    }
    function fiPhotoCard() {
        const ph = FI.d.photo;
        return K().card('Photo', 'camera', h('div', { style: 'display:flex;gap:16px;align-items:center;flex-wrap:wrap' },
            ph ? h('img', { src: ph.data, alt: '', style: 'width:160px;height:200px;object-fit:cover;border-radius:12px' }) : h('div', { class: 'muted-center' }, 'Aucune photo.'),
            h('div', {}, ph ? h('div', { class: 'muted-note' }, `Prise par ${ph.by} le ${K().dateFR(ph.at)}`) : null,
                button([icon('camera'), ph ? 'Reprendre la photo' : 'Prendre une photo'], 'sm primary', () => run(fiPhoto)),
                ph ? button('Supprimer', 'sm', () => run(async () => { const r = await api('t_photoDelete', { ref: FI.d.ref }); if (!r.error) { FI.d.photo = null; fiMain(); } })) : null)));
    }
    function fiMain() {
        const d = FI.d, one = d.people.length === 1, p = d.people[0];
        const unins = (d.vehicles || []).filter((v) => v.insured === false).length;
        const nTabs = { synthese: null, permis: null, casier: d.casier.length, procedures: d.dossiers.length + d.plaintes.length, vehicules: d.vehicles.length };
        if (!one) {
            toolbar('Fichier des personnes', d.people.length ? `${d.people.length} identités correspondantes` : 'Aucune identité exacte trouvée', [], []);
            const blocks = [fprBanner(d.fpr)].filter(Boolean);
            if (d.people.length > 1) blocks.push(K().card('Identités correspondantes', 'user', fiList(d.people, (x) => fiRow(`${x.nom} ${x.prenom}`, x.naissance ? `Né(e) le ${x.naissance}` : '', button('Ouvrir', 'sm', () => run(() => fiOpen({ ref: x.id, nom: x.nom, prenom: x.prenom })))))));
            else blocks.push(K().card('Aucune identité', 'user', h('div', { class: 'muted-center' }, 'Aucune personne ne correspond à cette recherche.')));
            if (d.casier.length) blocks.push(K().card(`Inscriptions au casier (${d.casier.length})`, 'scale', fiList(d.casier, fiCasierRow)));
            $('#jscroll').replaceChildren(h('div', { class: 'djs fi' }, blocks));
            return;
        }
        const btns = [];
        if (d.canCasierAdd) btns.push(button([icon('plus'), h('span', { class: 't' }, 'Inscrire au casier')], 'keep-label', () => run(fiCasierAdd)));
        if (d.canFine) btns.push(button([icon('badge'), h('span', { class: 't' }, 'Amende')], 'primary keep-label', () => run(fiFine)));
        toolbar(`${p.nom} ${p.prenom}`, p.naissance ? `Né(e) le ${p.naissance}` : 'Fiche personne', [], btns);
        const tabs = [['synthese', 'Synthèse'], ['permis', 'Permis'], ['casier', 'Casier'], ['procedures', 'Procédures'], ['vehicules', 'Véhicules']];
        const bar = h('div', { class: 'fi-tabs' }, tabs.map(([k, l]) => h('button', { type: 'button', class: FI.tab === k ? 'on' : '', onclick: () => { FI.tab = k; fiMain(); } }, l, nTabs[k] ? h('i', {}, String(nTabs[k])) : null)));
        let body;
        if (FI.tab === 'permis') {
            const x = PM.list && PM.list[0];
            body = x ? pmCards(x, true) : [K().card('Permis de conduire', 'badge', h('div', { class: 'muted-center' }, 'Aucune information de permis disponible pour votre habilitation.'))];
        } else if (FI.tab === 'casier') {
            body = [K().card(`Casier judiciaire (${d.casier.length})`, 'scale', fiList(d.casier, fiCasierRow, 'Néant — aucune inscription au casier.'))];
        } else if (FI.tab === 'procedures') {
            body = [K().card(`Procédures (${d.dossiers.length})`, 'folder', fiList(d.dossiers, (x) => fiRow(`${x.number} — ${x.title || x.infractions}`, `${x.status} · ${K().dateFR(x.at)}`), 'Aucune procédure.')),
                K().card(`Plaintes (${d.plaintes.length})`, 'message', fiList(d.plaintes, (x) => fiRow(`${x.number} — ${x.infraction}`, `${x.kind} · ${x.status} · ${K().dateFR(x.at)}`), 'Aucune plainte.'))];
        } else if (FI.tab === 'vehicules') {
            body = [K().card(`Véhicules (${d.vehicles.length})`, 'car', fiList(d.vehicles, (v) => fiRow(v.model || 'Véhicule', null, h('div', { class: 'fi-veh' }, fiVehBadge(v), h('button', { type: 'button', class: 'fi-plate-btn', title: 'Ouvrir au SIV', onclick: () => run(() => fiPlate(plateFmt(v.plate))) }, plateNode(plateFmt(v.plate))))), 'Aucun véhicule enregistré à ce nom.'))];
        } else {
            const al = [];
            if (d.permis && d.permis.points <= 0) al.push(alertRow('warn', 'alert', 'Permis invalidé', 'Solde de points nul.'));
            if (unins) al.push(alertRow('warn', 'alert', `${unins} véhicule${unins > 1 ? 's' : ''} non assuré${unins > 1 ? 's' : ''}`, 'Voir l’onglet Véhicules.'));
            if (d.casier.length) al.push(alertRow('info', 'scale', `${d.casier.length} inscription${d.casier.length > 1 ? 's' : ''} au casier`, 'Voir l’onglet Casier.'));
            if (!al.length) al.push(alertRow('ok', 'check', 'Aucune alerte', 'Rien à signaler dans les fichiers consultés.'));
            body = [fprBanner(d.fpr),
                d.ref ? fiPhotoCard() : null,
                K().card('Identité', 'user', kv([['Nom', p.nom], ['Prénom', p.prenom], ['Naissance', p.naissance || '—'], ['Téléphone', d.phone || '—'], ['Permis', d.permis ? `${d.permis.points} / ${d.permis.max} points` : '—'], ['Véhicules', String(d.vehicles.length)], ['Procédures', String(d.dossiers.length)], ['Plaintes', String(d.plaintes.length)]])),
                K().card('Points d’attention', 'alert', h('div', { class: 'siv-als' }, al)),
                d.ref ? K().card('Amendes', 'badge', fiList([].concat(d.amendes || []), (a) => fiRow(`${a.amount} € — ${a.motif}`, `${Number(a.paid) ? 'Réglée' : 'Impayée'} · ${a.by_name} · ${K().dateFR(a.at)}`), 'Aucune amende.')) : null,
                d.prefecture ? K().card('Préfecture', 'folder', fiList([
                    ...[].concat(d.prefecture.controles || []).map((c) => [`Contrôle n°${c.id} (${c.state}) : ${c.motif}`, c.agent]),
                    ...[].concat(d.prefecture.notes || []).map((n) => [n.text, n.agent]),
                ], ([t, a]) => fiRow(t, a), 'Rien à la préfecture.')) : null].filter(Boolean);
        }
        $('#jscroll').replaceChildren(h('div', { class: 'djs fi' }, [fprBanner(FI.tab === 'synthese' ? null : d.fpr), bar, ...body].filter(Boolean)));
    }
    const fiCasierRow = (c) => fiRow(c.infraction, `${c.number} · ${VERDICT[c.verdict] || c.verdict} · ${c.juridiction || ''} · ${K().dateFR(c.at)}`);
    async function fiFine() {
        const p = FI.d.people[0];
        const v = await K().formDialog({ title: 'Mettre une amende', sub: `${p.prenom} ${p.nom}`, icon: 'badge', tone: 'danger', okLabel: 'Envoyer la facture',
            fields: [{ key: 'code', label: 'Infraction', type: 'select', span: 6, options: [['', '— Motif libre —'], ...[].concat(FI.d.natinf || []).map((n) => [n.code, Number(n.prix) ? `${n.label} — ${n.prix} €` : `${n.label} — montant à saisir`])] },
                { key: 'nom', label: 'Nom de l\'amende (vide = celui de l\'infraction)', span: 6, max: 90 },
                { key: 'amount', label: 'Montant (€, 0 = tarif de l\'infraction)', type: 'number', value: 0, min: 0, span: 3 },
                { key: 'txt', label: 'Précision (facultatif)', span: 6, max: 200 }] });
        if (!v) return;
        const r = await api('t_civilFine', { ref: FI.d.ref, code: v.code, nom: v.nom, amount: Number(v.amount), txt: v.txt });
        if (!r.error) { toast('Amende envoyée en facture.', 'success'); await fiSearch(); }
    }
    async function fiCasierAdd() {
        const p = FI.d.people[0];
        const ok = await Justice.casierAdd({ nom: p.nom, prenom: p.prenom, naissance: p.naissance });
        if (ok) await fiSearch();
    }
    Justice.registerModule('fiche', { async enter() { FI.d = null; PM.embedded = true; fiSide(); emptyMain('user-search', 'Fichier des personnes', 'Saisissez un nom pour ouvrir la fiche : identité, permis, casier, procédures et véhicules. Chaque consultation est journalisée.'); } });

    const AM = { list: [], canAct: false, max: 20 };
    async function amLoad() {
        const r = await api('j_amendes', {});
        if (r.error) return;
        AM.list = [].concat(r.list || []); AM.canAct = r.canAct; AM.max = r.maxParts || 20;
        const due = AM.list.filter((a) => a.due);
        toolbar('Suivi des amendes', `${due.length} impayée(s) · ${due.reduce((s, a) => s + Number(a.due), 0)} €`, [], []);
        const row = (a) => fiRow(`${a.name || 'Inconnu'} — ${a.due || a.amount} €`, `${a.motif} · ${a.due ? (a.plan ? `Échéancier : total ${a.planTotal} €, prélevé ${Number(a.planTotal) - Number(a.due)} €, reste ${a.due} € (${a.planLeft} prélèvement(s))` : 'Impayée') : 'Réglée'} · ${a.by_name} · ${K().dateFR(a.at)}`,
            a.due ? h('div', { class: 'fi-acts' },
                button('Relancer', 'sm', () => run(() => amAct(a, 'remind'))),
                AM.canAct ? button('Prélever', 'sm', () => run(() => amLevy(a))) : null,
                AM.canAct ? button(a.plan ? 'Arrêter l\'échéancier' : 'Échéancier', 'sm', () => run(() => (a.plan ? amAct(a, 'cancelPlan') : amPlan(a)))) : null) : null);
        $('#jscroll').replaceChildren(h('div', { class: 'djs fi' }, [K().card('Amendes', 'scale', fiList(AM.list, row, 'Aucune amende envoyée.'))]));
        K().setShowWs(true);
    }
    async function amAct(a, act, extra) {
        const r = await api('j_amendeAct', { id: a.id, act, ...extra });
        if (!r.error) { toast(r.msg || 'Fait.', 'success'); await amLoad(); }
    }
    async function amLevy(a) {
        const v = await K().formDialog({ title: 'Prélèvement', sub: a.name, icon: 'scale', tone: 'danger', okLabel: 'Prélever', intro: `Prélever ${a.due} € sur son compte bancaire ?`, fields: [] });
        if (v) await amAct(a, 'levy');
    }
    async function amPlan(a) {
        const v = await K().formDialog({ title: 'Échéancier', sub: `${a.name} — total ${a.due} €`, icon: 'calendar', okLabel: 'Créer',
            fields: [{ key: 'parts', label: `Nombre d'échéances (2 à ${AM.max})`, type: 'number', value: 3, min: 2, max: AM.max, span: 3 }, { key: 'hours', label: 'Toutes les (heures)', type: 'number', value: 24, min: 1, max: 720, span: 3 }] });
        if (v) await amAct(a, 'plan', { parts: Number(v.parts), hours: Number(v.hours) });
    }
    Justice.registerModule('amendes', { async enter() { sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Amendes'), h('div', { class: 'side-sub' }, 'Recouvrement'))); emptyMain('scale', 'Amendes', 'Chargement…'); await amLoad(); } });

    const CS = { q: '', kind: '', list: [] };

    const FP = { status: 'actif', q: '', d: null };
    const fprBanner = (list) => (list && list.length ? h('div', { class: 'fpr-banner' }, icon('alert'), h('div', {}, h('b', {}, 'PERSONNE RECHERCHÉE — FPR'),
        list.map((e) => h('div', { class: `fpr-line d${e.danger}` }, h('span', {}, `${e.kindLabel} · ${e.motif}`), e.dangerLabel && e.danger > 0 ? h('em', {}, e.dangerLabel) : null,
            e.instructions ? h('small', {}, `Conduite à tenir : ${e.instructions}`) : null, h('small', {}, `Inscrit par ${e.by} (${e.orgLabel}) le ${K().dateFR(e.at)}${e.expires ? ` · jusqu'au ${K().dateFR(e.expires)}` : ''}`))))) : null);
    function fpSide() {
        const d = FP.d;
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'FPR'), h('div', { class: 'side-sub' }, 'Fichier des personnes recherchées')),
            h('div', { class: 'archive-filters' }, searchBox(FP.q, 'Nom ou prénom', debounce((v) => { FP.q = v; fpLoad(); })),
                segBar([['actif', 'Actives'], ['leve', 'Levées / expirées']], FP.status, (v) => { FP.status = v; fpSide(); fpLoad(); }),
                d && d.canWrite ? button([icon('plus'), h('span', { class: 't' }, 'Inscrire une personne')], 'primary keep-label', () => fpAdd()) : null));
    }
    async function fpAdd() {
        const d = FP.d; if (!d) return;
        const v = await K().formDialog({ title: 'Inscription au FPR', sub: 'Personne recherchée', icon: 'flag', wide: true, okLabel: 'Inscrire', okIcon: 'check',
            intro: 'Les agents de tous les services verront cette inscription sur la fiche de la personne et sur les véhicules dont elle est titulaire.',
            fields: [
                { key: 'nom', label: 'Nom', span: 3, required: true, max: 60 }, { key: 'prenom', label: 'Prénom', span: 3, required: true, max: 60 },
                { key: 'naissance', label: 'Date de naissance (facultatif)', span: 3, max: 20, placeholder: 'jj/mm/aaaa' },
                { key: 'kind', label: 'Motif de recherche', type: 'select', span: 3, options: d.kinds.map((k) => [k.key, k.label]) },
                { key: 'danger', label: 'Niveau de danger', type: 'select', span: 3, options: d.dangerLabels.map((l, i) => [String(i), l]) },
                { key: 'days', label: 'Durée (jours, 0 = illimitée)', type: 'number', span: 3, min: 0, max: d.maxDays || 3650, value: d.defaultDays },
                { key: 'motif', label: 'Précisions', type: 'textarea', rows: 2, span: 6, required: true, max: 300, placeholder: 'Faits, mandat, circonstances de la disparition…' },
                { key: 'instructions', label: 'Conduite à tenir (facultatif)', type: 'textarea', rows: 2, span: 6, max: 400, placeholder: 'Ex. ne pas intervenir seul, prévenir le parquet, contacter la brigade…' },
                { key: 'dossier', label: 'Dossier lié (facultatif)', span: 3, max: 40, placeholder: 'D-26-0012' }] });
        if (!v) return;
        const r = await api('t_fprAdd', { ...v, danger: Number(v.danger), days: Number(v.days) });
        if (!r.error) { toast('Personne inscrite au FPR.', 'success'); fpLoad(); }
    }
    async function fpLift(e) {
        const v = await K().formDialog({ title: 'Lever l\'inscription', sub: `${e.prenom} ${e.nom}`, icon: 'check', okLabel: 'Lever', okIcon: 'check',
            fields: [{ key: 'reason', label: 'Raison de la levée', type: 'textarea', rows: 2, span: 6, required: true, max: 200, placeholder: 'Ex. interpellé, retrouvé, mandat exécuté…' }] });
        if (!v) return;
        const r = await api('t_fprLift', { id: e.id, reason: v.reason });
        if (!r.error) { toast('Inscription levée.', 'success'); fpLoad(); }
    }
    function fpCard(e) {
        const live = e.status === 'actif';
        return h('div', { class: `fpr-card d${e.danger}${live ? '' : ' off'}` },
            h('div', { class: 'fpr-top' }, h('div', { class: 'fpr-n' }, h('b', {}, `${e.prenom} ${(e.nom || '').toUpperCase()}`), h('small', {}, e.naissance ? `né(e) le ${e.naissance}` : 'Date de naissance non renseignée')),
                h('div', { class: 'fpr-chips' }, h('span', { class: 'fpr-chip k' }, e.kindLabel), e.danger > 0 ? h('span', { class: `fpr-chip d${e.danger}` }, e.danger > 1 ? 'Dangereux' : 'Prudence') : null,
                    !live ? h('span', { class: 'fpr-chip' }, e.status === 'expire' ? 'Expirée' : 'Levée') : null)),
            h('div', { class: 'fpr-motif' }, e.motif),
            e.instructions ? h('div', { class: 'fpr-inst' }, icon('alert'), h('span', {}, e.instructions)) : null,
            h('div', { class: 'fpr-meta' }, `Inscrit par ${e.by} (${e.orgLabel}) le ${K().dateFR(e.at)}`, e.expires ? ` · jusqu'au ${K().dateFR(e.expires)}` : ' · sans limite de durée', e.dossier ? ` · dossier ${e.dossier}` : ''),
            !live ? h('div', { class: 'fpr-meta' }, `${e.status === 'expire' ? 'Durée écoulée' : `Levée par ${e.liftedBy || '—'}`}${e.liftedAt ? ` le ${K().dateFR(e.liftedAt)}` : ''}${e.liftReason && e.status !== 'expire' ? ` — ${e.liftReason}` : ''}`) : null,
            e.canLift ? h('div', { class: 'fpr-act' }, button([icon('check'), 'Lever l\'inscription'], 'sm', () => fpLift(e))) : null);
    }
    async function fpLoad() {
        const r = await api('t_fprList', { status: FP.status, q: FP.q });
        if (r.error) return emptyMain('flag', 'FPR', r.error);
        FP.d = r; fpSide();
        toolbar('Fichier des personnes recherchées', `${r.list.length} inscription${r.list.length > 1 ? 's' : ''} ${FP.status === 'actif' ? 'active' + (r.list.length > 1 ? 's' : '') : 'levée' + (r.list.length > 1 ? 's' : '') + ' ou expirée' + (r.list.length > 1 ? 's' : '')}`, [], []);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, r.list.length ? r.list.map(fpCard) : K().emptyState('flag', FP.status === 'actif' ? 'Aucune personne recherchée' : 'Aucune inscription levée', FP.q ? 'Aucun résultat pour cette recherche.' : 'Le fichier est vide.')));
        K().setShowWs(true);
    }
    Justice.registerModule('fpr', { async enter() { FP.d = null; fpSide(); emptyMain('flag', 'FPR', 'Chargement…'); await fpLoad(); } });

    const TN = { tab: 'mine', d: null, m: null };
    const TN_ST = { valide: ['Validée', 'ok'], demande: ['En attente', 'warn'], refuse: ['Refusée', 'danger'], expire: ['Expirée', 'danger'], revoque: ['Retirée', 'danger'], annule: ['Annulée', ''], aucune: ['Non suivie', ''] };
    const tnChip = (s) => { const [l, c] = TN_ST[s] || [s, '']; return h('span', { class: `tn-chip ${c}` }, l); };
    function tnSide() {
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Formations'), h('div', { class: 'side-sub' }, 'Habilitations et droits débloqués')),
            h('div', { class: 'archive-filters' }, TN.d && TN.d.manage ? segBar([['mine', 'Mes formations'], ['manage', `Gestion${TN.m && TN.m.pending.length ? ` (${TN.m.pending.length})` : ''}`]], TN.tab, (v) => { TN.tab = v; tnSide(); tnLoad(); }) : null,
                h('div', { class: 'side-sub', style: 'margin-top:8px' }, 'Une formation validée par un chef peut débloquer des droits : qualité OPJ/APJ, procédures, FPR, statistiques…')));
    }
    async function tnRequest(f) {
        const v = await K().formDialog({ title: `Demander : ${f.label}`, sub: 'Votre hiérarchie examinera la demande', icon: 'badge', okLabel: 'Envoyer la demande', okIcon: 'send',
            intro: f.unlocks && f.unlocks.length ? `Débloque : ${f.unlocks.join(' · ')}.` : f.desc,
            fields: [{ key: 'note', label: 'Message (facultatif)', type: 'textarea', rows: 3, span: 6, max: TN.d.noteMax || 200, placeholder: 'Expérience, motivation, disponibilités…' }] });
        if (!v) return;
        const r = await api('t_trRequest', { key: f.key, note: v.note || '' });
        if (!r.error) { toast('Demande envoyée à votre hiérarchie.', 'success'); tnLoad(); }
    }
    function tnCard(f) {
        return h('div', { class: `tn-card ${f.status}` },
            h('div', { class: 'tn-top' }, h('div', {}, h('b', {}, f.label), h('small', {}, f.desc)), tnChip(f.status)),
            f.unlocks && f.unlocks.length ? h('div', { class: 'tn-unl' }, icon('key'), f.unlocks.map((u) => h('span', {}, u))) : null,
            f.status === 'valide' ? h('div', { class: 'tn-meta' }, `Validée par ${f.decidedBy || '—'}${f.at ? ` le ${K().dateFR(f.at)}` : ''}${f.expires ? ` · valable jusqu'au ${K().dateFR(f.expires)}` : ' · sans limite de durée'}`) : null,
            ['refuse', 'expire', 'revoque'].includes(f.status) && (f.note || f.decidedBy) ? h('div', { class: 'tn-meta' }, `${f.decidedBy ? `Par ${f.decidedBy}` : ''}${f.note ? ` — ${f.note}` : ''}`) : null,
            h('div', { class: 'tn-act' },
                f.canRequest ? button([icon('send'), 'Demander la formation'], 'sm primary', () => tnRequest(f)) : null,
                f.status === 'demande' ? button([icon('x'), 'Annuler ma demande'], 'sm', async () => { const r = await api('t_trCancel', { id: f.requestId }); if (!r.error) { toast('Demande annulée.', 'success'); tnLoad(); } }) : null,
                !f.canRequest && f.reason ? h('small', { class: 'tn-why' }, icon('lock'), f.reason) : null));
    }
    async function tnDecide(e, ok) {
        let note = '';
        const v = await K().formDialog({ title: ok ? 'Valider la formation' : 'Refuser la demande', sub: `${e.name} — ${e.label}`, icon: ok ? 'check' : 'x', okLabel: ok ? 'Valider' : 'Refuser', okIcon: ok ? 'check' : 'x',
            fields: [{ key: 'note', label: ok ? 'Commentaire (facultatif)' : 'Motif du refus', type: 'textarea', rows: 2, span: 6, required: !ok, max: 200 }] });
        if (!v) return; note = v.note || '';
        const r = await api('t_trDecide', { id: e.id, ok, note });
        if (!r.error) { toast(ok ? 'Formation validée.' : 'Demande refusée.', 'success'); tnLoad(); }
    }
    async function tnGrant() {
        const m = TN.m; if (!m) return;
        const v = await K().formDialog({ title: 'Accorder une habilitation', sub: 'Sans demande préalable', icon: 'badge', okLabel: 'Accorder', okIcon: 'check',
            fields: [{ key: 'agent', label: "Nom de l'agent", span: 6, required: true, max: 60, placeholder: 'Nom, prénom ou les deux' }, { key: 'key', label: 'Formation', type: 'select', span: 6, options: m.catalog.map((c) => [c.key, c.label]) },
                { key: 'note', label: 'Commentaire (facultatif)', span: 6, max: 200 }] });
        if (!v) return;
        const r = await api('t_trGrant', v);
        if (!r.error) { toast('Habilitation accordée.', 'success'); tnLoad(); }
    }
    async function tnPerson(id) {
        const q = id ? { id } : await K().formDialog({ title: 'Gérer un agent', sub: 'Accorder ou retirer plusieurs habilitations', icon: 'users', okLabel: 'Rechercher', okIcon: 'search',
            fields: [{ key: 'agent', label: "Nom de l'agent", span: 6, required: true, max: 60, placeholder: 'Nom, prénom ou les deux' }] });
        if (!q) return;
        let r = await api('t_trPerson', q.id ? { id: q.id } : { agent: q.agent });
        if (r.error) return;
        if (r.candidates) {
            const pick = await dialog((finish) => ({ title: 'Plusieurs agents correspondent', sub: 'Choisissez la personne', icon: 'users',
                body: h('div', { class: 'players' }, r.candidates.map((c) => h('div', { class: 'player', onclick: () => finish(c) }, h('div', { class: 'avatar' }, c.name.split(' ').map((x) => x[0]).join('').slice(0, 2)), h('div', { class: 'player-main' }, c.name)))),
                foot: [button('Annuler', 'ghost', () => finish(null))] }));
            if (!pick) return;
            r = await api('t_trPerson', { id: pick.id });
            if (r.error) return;
        }
        const a = r.agent, want = {};
        r.list.forEach((x) => { want[x.key] = x.held; });
        const res = await dialog((finish) => {
            const note = h('input', { type: 'text', maxlength: r.noteMax || 200, placeholder: 'Commentaire ou motif (obligatoire pour un retrait)', class: 'tn-note-in' });
            const boxes = {};
            const count = h('small', { class: 'tn-count' });
            const upd = () => { const ad = r.list.filter((x) => want[x.key] && !x.held).length, rm = r.list.filter((x) => !want[x.key] && x.held).length; count.textContent = ad || rm ? `${ad} à accorder · ${rm} à retirer` : 'Aucune modification'; };
            const rows = r.list.map((x) => {
                const cb = h('input', { type: 'checkbox', checked: x.held, disabled: !x.can });
                cb.addEventListener('change', () => { want[x.key] = cb.checked; upd(); });
                boxes[x.key] = cb;
                return h('label', { class: `tn-pick${x.held ? ' held' : ''}${x.can ? '' : ' off'}`, title: x.can ? '' : 'Votre grade ne permet pas de modifier cette habilitation' },
                    cb, h('div', {}, h('b', {}, x.label, x.delegate ? h('span', { class: 'tn-chip warn', style: 'margin-left:6px' }, 'Délégation') : null),
                        h('small', {}, x.unlocks && x.unlocks.length ? x.unlocks.join(' · ') : x.desc),
                        x.held && x.by ? h('small', { class: 'tn-by' }, `Accordée par ${x.by}${x.expires ? ` · jusqu'au ${K().dateFR(x.expires)}` : ''}`) : null),
                    !x.can ? icon('lock') : null);
            });
            const bulk = (on) => { r.list.forEach((x) => { if (x.can) { want[x.key] = on; boxes[x.key].checked = on; } }); upd(); };
            upd();
            return { title: 'Habilitations', sub: `${a.name}`, icon: 'badge', wide: true,
                body: h('div', {}, h('div', { class: 'tn-bulk' }, button([icon('check'), 'Tout accorder'], 'sm', () => bulk(true)), button([icon('x'), 'Tout retirer'], 'sm', () => bulk(false)), count),
                    h('div', { class: 'tn-picks' }, rows), note),
                foot: [button('Annuler', 'ghost', () => finish(null)), button([icon('check'), 'Enregistrer'], 'primary', () => {
                    const add = r.list.filter((x) => want[x.key] && !x.held).map((x) => x.key), remove = r.list.filter((x) => !want[x.key] && x.held).map((x) => x.key);
                    if (!add.length && !remove.length) return finish(null);
                    if (remove.length && note.value.trim().length < 3) { toast('Indiquez le motif du retrait.', 'error'); note.focus(); return; }
                    finish({ add, remove, note: note.value.trim() });
                })] };
        });
        if (!res) return;
        const x = await api('t_trApply', { id: a.id, add: res.add, remove: res.remove, note: res.note });
        if (!x.error) { toast(`${a.name} : ${x.added} accordée${x.added > 1 ? 's' : ''}, ${x.removed} retirée${x.removed > 1 ? 's' : ''}.`, 'success'); tnLoad(); }
    }
    async function tnRevoke(a, x) {
        const v = await K().formDialog({ title: 'Retirer l\'habilitation', sub: `${a.name} — ${x.label}`, icon: 'ban', okLabel: 'Retirer', okIcon: 'check',
            fields: [{ key: 'note', label: 'Motif', type: 'textarea', rows: 2, span: 6, required: true, max: 200 }] });
        if (!v) return;
        const r = await api('t_trRevoke', { id: x.id, note: v.note });
        if (!r.error) { toast('Habilitation retirée.', 'success'); tnLoad(); }
    }
    function tnMembers(all) {
        const list = h('div', { class: 'tn-list' });
        const draw = () => {
            const q = fold(TN.q || '').trim();
            const shown = all.filter((a) => !q || fold(`${a.name} ${a.gradeLabel}`).includes(q));
            list.replaceChildren(...(shown.length ? shown.map((a) => h('div', { class: 'tn-row' },
                h('div', { class: 'tn-rm' }, h('b', {}, a.name), h('small', {}, `${a.gradeLabel}${a.online ? ' · En ligne' : ''}${a.self ? ' · Vous' : ''}`)),
                h('div', { class: 'tn-chips' }, a.list.length ? a.list.map((x) => h('span', { class: 'tn-chip ok' }, x.label)) : h('span', { class: 'tn-chip' }, 'Aucune habilitation')),
                a.under && !a.self ? button([icon('badge'), 'Gérer'], 'sm primary', () => run(() => tnPerson(a.id)))
                    : h('small', { class: 'tn-why' }, icon('lock'), a.self ? 'Vous' : 'Réservé au patron'))) : [h('div', { class: 'muted-center' }, 'Aucun agent trouvé.')]));
        };
        draw();
        return K().card(`Agents du service (${all.length})`, 'users', h('div', {}, h('div', { class: 'tn-bar' }, searchBox(TN.q || '', 'Nom ou grade', (v) => { TN.q = v; draw(); })), list));
    }
    const TN_RIGHTS = [['recruter', 'Espace RH (recruter, virer, promouvoir…)'], ['enquete', "Actes et dossiers d'enquête"], ['fpr_write', 'Inscrire au FPR'], ['stats', 'Voir les statistiques'], ['registre_arme', 'Registre des armes'], ['registre_scelle', 'Scellés'], ['inspection', 'Inspection interne']];
    async function tnCatEdit(c) {
        const res = await dialog((finish) => {
            const name = h('input', { type: 'text', maxlength: 60, value: c ? c.label : '', placeholder: "Nom de l'habilitation", class: 'tn-note-in' });
            const desc = h('input', { type: 'text', maxlength: 160, value: c ? c.desc || '' : '', placeholder: 'Description (facultatif)', class: 'tn-note-in' });
            const boxes = TN_RIGHTS.map(([k, l]) => { const cb = h('input', { type: 'checkbox', checked: !!(c && (c.grants || []).includes(k)) }); return { k, cb, el: h('label', { class: 'tn-pick' }, cb, h('div', {}, h('b', {}, l))) }; });
            return { title: c ? "Modifier l'habilitation" : 'Nouvelle habilitation', sub: 'Cochez les droits qu\'elle débloque (facultatif)', icon: 'badge', wide: true,
                body: h('div', {}, name, desc, h('div', { class: 'tn-picks' }, boxes.map((b) => b.el))),
                foot: [button('Annuler', 'ghost', () => finish(null)), button([icon('check'), 'Enregistrer'], 'primary', () => {
                    if (name.value.trim().length < 3) { toast('Donnez un nom (3 lettres minimum).', 'error'); name.focus(); return; }
                    finish({ label: name.value.trim(), desc: desc.value.trim(), grants: boxes.filter((b) => b.cb.checked).map((b) => b.k) });
                })] };
        });
        if (!res) return;
        const r = await api('t_trCatSave', c ? { key: c.key, ...res } : res);
        if (!r.error) { toast('Habilitation enregistrée.', 'success'); tnLoad(); }
    }
    async function tnCatDelete(c) {
        const ok = await dialog((finish) => ({ title: "Supprimer l'habilitation", sub: c.label, icon: 'ban', body: h('div', {}, 'Elle sera retirée à tous les agents qui la détiennent.'),
            foot: [button('Annuler', 'ghost', () => finish(false)), button('Supprimer', 'primary', () => finish(true))] }));
        if (!ok) return;
        const r = await api('t_trCatDelete', { key: c.key });
        if (!r.error) { toast('Habilitation supprimée.', 'success'); tnLoad(); }
    }
    function tnCatalogCard(cat) {
        return K().card(`Habilitations du service (${cat.length})`, 'key', h('div', {},
            h('div', { class: 'tn-bar' }, button([icon('plus'), 'Créer une habilitation'], 'sm primary', () => run(() => tnCatEdit()))),
            h('div', { class: 'tn-list' }, cat.map((c) => h('div', { class: 'tn-row' },
                h('div', { class: 'tn-rm' }, h('b', {}, c.label), h('small', {}, c.desc || '')),
                h('div', { class: 'tn-ra' }, button('Modifier', 'sm', () => run(() => tnCatEdit(c))), button('Supprimer', 'sm', () => run(() => tnCatDelete(c)))))))));
    }
    function tnManage() {
        const m = TN.m;
        return [
            K().card(`Demandes en attente (${m.pending.length})`, 'inbox', m.pending.length ? h('div', { class: 'tn-list' }, m.pending.map((e) => h('div', { class: 'tn-row' },
                h('div', { class: 'tn-rm' }, h('b', {}, `${e.name} — ${e.label}`), h('small', {}, `Demandée le ${K().dateFR(e.at)}${e.note ? ` · « ${e.note} »` : ''}`)),
                e.canDecide ? h('div', { class: 'tn-ra' }, button([icon('check'), 'Valider'], 'sm primary', () => tnDecide(e, true)), button([icon('x'), 'Refuser'], 'sm', () => tnDecide(e, false)))
                    : h('small', { class: 'tn-why' }, icon('lock'), e.mine ? 'Votre propre demande' : 'Grade insuffisant pour valider')))) : h('div', { class: 'muted-center' }, 'Aucune demande en attente.')),
            K().info().boss ? tnCatalogCard(m.catalog || []) : null,
            tnMembers(m.members || []),
        ];
    }
    function hbSide() {
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Habilitations'), h('div', { class: 'side-sub' }, 'Recrutement et droits des agents')),
            h('div', { class: 'archive-filters' }, h('div', { class: 'side-sub' }, 'Seuls les patrons du service accordent et retirent les habilitations.')));
    }
    async function hbLoad() {
        const mine = await api('t_trMine', {});
        let m = null;
        if (!mine.error && mine.manage) { const x = await api('t_trManage', {}); if (!x.error) m = x; }
        if (!TN.hab) return;
        TN.m = m;
        const hire = button([icon('plus'), h('span', {}, 'Ajouter un agent')], 'sm primary keep-label', () => run(rhHire), { title: 'Ajouter au service une personne à proximité' });
        toolbar('Habilitations', 'Recrutement et habilitations du service', [], [hire]);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, m ? tnManage() : h('div', { class: 'muted-center' }, 'Vous pouvez ajouter un agent avec le bouton en haut. Les habilitations sont réservées aux patrons.')));
        K().setShowWs(true);
    }
    async function tnLoad() {
        if (TN.hab) return hbLoad();
        const r = await api('t_trMine', {});
        if (r.error) return emptyMain('badge', 'Formations', r.error);
        TN.d = r;
        if (r.manage) { const m = await api('t_trManage', {}); TN.m = m.error ? null : m; } else { TN.m = null; TN.tab = 'mine'; }
        tnSide();
        const valid = r.list.filter((x) => x.status === 'valide').length;
        toolbar(TN.tab === 'manage' ? 'Gestion des formations' : 'Formations et habilitations', TN.tab === 'manage' ? 'Validation des demandes et habilitations du service' : `${valid} habilitation${valid > 1 ? 's' : ''} valide${valid > 1 ? 's' : ''}`, [], []);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, TN.tab === 'manage' && TN.m ? tnManage()
            : [h('div', { class: 'tn-grid' }, r.list.map(tnCard)), r.history.length ? K().card('Historique', 'clock', h('div', { class: 'hist' }, r.history.map((x) => h('div', { class: 'hist-row' }, h('time', {}, K().dateFR(x.decidedAt || x.at)), h('span', {}, `${x.label} — `), tnChip(x.status), x.decidedBy ? h('small', {}, ` par ${x.decidedBy}`) : null)))) : null]));
        K().setShowWs(true);
    }
    window.addEventListener('tn-refresh', () => { if (TN.d && document.querySelector('.tn-grid')) tnLoad(); });
    const MG = { max: 10, rec: null, slot: 0, audio: null };
    const mgLoad = () => { try { return JSON.parse(localStorage.getItem('shado_mega') || '{}') || {}; } catch (e) { return {}; } };
    const mgSave = (all) => { try { localStorage.setItem('shado_mega', JSON.stringify(all)); return true; } catch (e) { toast('Impossible de sauvegarder le message.', 'error'); return false; } };
    const mgPrefs = () => { let p = {}; try { p = JSON.parse(localStorage.getItem('shado_mega_prefs') || '{}') || {}; } catch (e) { } return { volume: p.volume || 130, range: p.range || 60 }; };
    const mgSetPref = (k, v) => { try { localStorage.setItem('shado_mega_prefs', JSON.stringify({ ...mgPrefs(), [k]: v })); } catch (e) { } };
    function mgChain(ctx, source, out) {
        const filter = (type, freq, q, gain) => { const n = ctx.createBiquadFilter(); n.type = type; n.frequency.value = freq; n.Q.value = q; if (gain) n.gain.value = gain; return n; };
        const drive = ctx.createWaveShaper(), curve = new Float32Array(1024);
        for (let i = 0; i < curve.length; i++) curve[i] = Math.tanh((i / 511.5 - 1) * 6);
        drive.curve = curve; drive.oversample = '2x';
        const comp = ctx.createDynamicsCompressor();
        comp.threshold.value = -28; comp.ratio.value = 12; comp.attack.value = 0.003; comp.release.value = 0.15;
        const nodes = [filter('highpass', 550, 0.8), filter('highpass', 550, 0.8), comp, drive,
            filter('peaking', 1200, 3, 7), filter('peaking', 2400, 4, 9), filter('lowpass', 3600, 0.8), filter('lowpass', 3600, 0.8)];
        let last = source;
        for (const n of nodes) { last.connect(n); last = n; }
        const mix = ctx.createGain(); mix.gain.value = 0.45;
        const delay = ctx.createDelay(0.1), feedback = ctx.createGain();
        delay.delayTime.value = 0.0045; feedback.gain.value = 0.45;
        last.connect(mix); last.connect(delay); delay.connect(feedback); feedback.connect(delay); delay.connect(mix);
        mix.connect(out);
    }
    async function mgPlay(src, volume) {
        try {
            const ctx = MG.ctx || (MG.ctx = new AudioContext());
            if (ctx.state === 'suspended') await ctx.resume();
            const bytes = Uint8Array.from(atob(src.slice(src.indexOf(',') + 1)), (c) => c.charCodeAt(0));
            const buffer = await ctx.decodeAudioData(bytes.buffer);
            if (MG.source) try { MG.source.stop(); } catch (e) { }
            const source = ctx.createBufferSource(); source.buffer = buffer;
            const out = ctx.createGain(); out.gain.value = Math.max(0, Math.min(2.5, volume));
            out.connect(ctx.destination);
            mgChain(ctx, source, out);
            MG.source = source; MG.out = out;
            source.start();
        } catch (e) { console.warn('megaphone', e); toast('Impossible de lire le message.', 'error'); }
    }
    async function mgBroadcast(slot) {
        const m = mgLoad()[slot];
        if (m) await mgSend(m.audio);
    }
    async function mgSend(audio) {
        const p = mgPrefs();
        if (typeof GetParentResourceName !== 'function') { mgPlay(audio, p.volume / 100); return toast(`Aperçu : joué localement (portée ${p.range} m en jeu).`, 'success'); }
        await post('megaSend', { audio, volume: p.volume / 100, range: p.range });
    }
    function mgSlider(label, key, min, max, step, unit) {
        const value = h('b', {}, `${mgPrefs()[key]} ${unit}`);
        const input = h('input', { type: 'range', min, max, step, value: mgPrefs()[key], style: 'width:100%' });
        input.addEventListener('input', () => { value.textContent = `${input.value} ${unit}`; mgSetPref(key, Number(input.value)); });
        return h('div', { style: 'margin-bottom:14px' }, h('div', { style: 'display:flex;justify-content:space-between' }, h('span', {}, label), value), input);
    }
    async function mgRecord(slot) {
        if (MG.rec) { if (MG.slot === slot) MG.rec.stop(); return; }
        let stream;
        try {
            try { stream = await window.parent.navigator.mediaDevices.getUserMedia({ audio: true }); }
            catch (e) { stream = await navigator.mediaDevices.getUserMedia({ audio: true }); }
        }
        catch (e) { return toast('Micro inaccessible (bloqué par FiveM sur certains postes) : utilisez « Importer un fichier » à la place.', 'error'); }
        if (MG.rec) return stream.getTracks().forEach((t) => t.stop());
        const chunks = [];
        const rec = new MediaRecorder(stream, { mimeType: 'audio/webm;codecs=opus', audioBitsPerSecond: 24000 });
        MG.rec = rec; MG.slot = slot;
        rec.ondataavailable = (e) => { if (e.data.size) chunks.push(e.data); };
        rec.onstop = () => {
            clearTimeout(timer);
            stream.getTracks().forEach((t) => t.stop());
            MG.rec = null;
            const reader = new FileReader();
            reader.onload = () => { const all = mgLoad(); all[slot] = { audio: reader.result, name: (all[slot] || {}).name || '' }; if (mgSave(all)) toast('Message enregistré.', 'success'); mgDraw(); };
            reader.readAsDataURL(new Blob(chunks, { type: 'audio/webm;codecs=opus' }));
        };
        const timer = setTimeout(() => { if (rec.state === 'recording') rec.stop(); }, MG.max * 1000);
        rec.start();
        mgDraw();
    }
    function mgImport(slot) {
        const input = h('input', { type: 'file', accept: 'audio/*', style: 'display:none' });
        input.addEventListener('change', () => {
            const file = input.files && input.files[0];
            if (!file) return;
            if (file.size > 290 * 1024) { toast('Fichier audio trop lourd (290 Ko maximum).', 'error'); return; }
            const reader = new FileReader();
            reader.onload = () => { const all = mgLoad(); all[slot] = { audio: reader.result, name: (all[slot] || {}).name || '' }; if (mgSave(all)) toast('Message importé.', 'success'); mgDraw(); };
            reader.onerror = () => toast('Impossible de lire ce fichier.', 'error');
            reader.readAsDataURL(file);
        });
        document.body.appendChild(input);
        input.click();
        setTimeout(() => input.remove(), 60000);
    }
    async function mgOrg() {
        const host = $('#mg-org');
        if (!host) return;
        const r = await api('t_megaOrg', {});
        if (r.error) return;
        MG.canEdit = r.canEdit;
        const list = r.list || [];
        host.replaceChildren(...(list.length ? list.map((m) => h('div', { class: 'tn-row' }, h('div', { class: 'tn-rm' }, h('b', {}, m.name)),
            h('div', { class: 'tn-ra' }, button('Écouter', 'sm', () => mgPlay(m.audio, mgPrefs().volume / 100)),
                button('Diffuser', 'sm primary', () => mgSend(m.audio)),
                ...(r.canEdit ? [button('Supprimer', 'sm', async () => { const x = await api('t_megaOrgDelete', { slot: m.slot }); if (!x.error) mgOrg(); })] : []))))
            : [h('div', { class: 'muted-center' }, r.canEdit ? 'Enregistrez un message ci-dessous puis partagez-le au service.' : 'Aucun message de service.')]));
        mgDraw();
    }
    async function mgShare(m, n) {
        const r = await api('t_megaOrgSave', { name: m.name || `Message ${n}`, audio: m.audio });
        if (!r.error) { toast('Message partagé à tout le service.', 'success'); mgOrg(); }
    }
    function mgDraw() {
        const host = $('#mg-list');
        if (!host) return;
        const all = mgLoad();
        host.replaceChildren(...[1, 2, 3, 4, 5].map((n) => {
            const m = all[n], on = MG.rec && MG.slot === n;
            const name = h('input', { type: 'text', class: 'tn-note-in', maxlength: 40, value: (m && m.name) || '', placeholder: `Message ${n}` });
            name.addEventListener('change', () => { const x = mgLoad(); if (x[n]) { x[n].name = name.value.trim(); mgSave(x); } });
            return h('div', { class: 'tn-row' },
                h('div', { class: 'tn-rm' }, name, h('small', {}, on ? `Enregistrement… (${MG.max} s maximum)` : m ? `/megaphone ${n}` : 'Vide')),
                h('div', { class: 'tn-ra' },
                    button(on ? 'Arrêter' : m ? 'Réenregistrer' : 'Enregistrer', on || !m ? 'sm primary' : 'sm', () => mgRecord(n)),
                    ...(!on ? [button('Importer un fichier', 'sm', () => mgImport(n))] : []),
                    ...(m && !on ? [button('Écouter', 'sm', () => mgPlay(m.audio, mgPrefs().volume / 100)), button('Diffuser', 'sm primary', () => mgBroadcast(n)),
                        ...(MG.canEdit ? [button('Partager au service', 'sm', () => mgShare(m, n))] : []),
                        button('Supprimer', 'sm', () => { const x = mgLoad(); delete x[n]; mgSave(x); mgDraw(); })] : [])));
        }));
    }
    window.addEventListener('message', (e) => {
        const { action, data } = e.data || {};
        if (action === 'megaPlay') mgPlay(data.audio, data.volume);
        else if (action === 'megaVolume' && MG.out) MG.out.gain.value = Math.max(0, Math.min(2.5, data.volume));
        else if (action === 'megaSlot') mgBroadcast(data.slot);
        else if (action === 'photoHide') document.body.style.visibility = data.on ? 'hidden' : '';
    });
    Justice.registerModule('mega', { async enter() {
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Mégaphone'), h('div', { class: 'side-sub' }, 'Messages vocaux')),
            h('div', { class: 'archive-filters' }, h('div', { class: 'side-sub' }, 'Enregistrez jusqu\'à 5 messages, puis diffusez-les aux joueurs autour de vous.')));
        toolbar('Mégaphone', 'Enregistrer et diffuser', [], []);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, K().card('Diffusion', 'bell', h('div', {}, mgSlider('Volume', 'volume', 50, 200, 10, '%'), mgSlider('Entendu jusqu\'à', 'range', 10, 150, 5, 'm'))), K().card('Messages du service', 'users', h('div', { class: 'tn-list', id: 'mg-org' })), K().card('Mes messages', 'bell', h('div', { class: 'tn-list', id: 'mg-list' }))));
        K().setShowWs(true);
        mgDraw();
        MG.canEdit = false;
        await mgOrg();
    } });
    Justice.registerModule('habil', { async enter() { TN.hab = true; TN.m = null; hbSide(); emptyMain('badge', 'Habilitations', 'Chargement…'); await hbLoad(); } });
    Justice.registerModule('training', { async enter() { TN.hab = false; TN.d = null; TN.m = null; TN.tab = 'mine'; tnSide(); emptyMain('badge', 'Formations', 'Chargement…'); await tnLoad(); } });
    const CS_KINDS = [['', 'Tout'], ['plaque', 'Plaques'], ['fiche', 'Fiches'], ['journal', 'Exports'], ['rh', 'RH']];
    function csSide() {
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Consultations'), h('div', { class: 'side-sub' }, 'Qui a consulté quoi')),
            h('div', { class: 'archive-filters' }, searchBox(CS.q, 'Agent ou élément consulté', debounce((v) => { CS.q = v; csLoad(); })), segBar(CS_KINDS, CS.kind, (v) => { CS.kind = v; csSide(); csLoad(); })));
    }
    async function csLoad() {
        const r = await api('t_secConsults', { q: CS.q, kind: CS.kind });
        if (r.error) return emptyMain('shield', 'Consultations', r.error);
        CS.list = r.list;
        toolbar('Journal de consultation', `${r.list.length} entrée${r.list.length > 1 ? 's' : ''} · conservé ${r.keepDays} jours`, [], []);
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, r.list.length ? h('div', { class: 'jn-list' }, r.list.map((e) =>
            h('div', { class: 'jn-row' }, h('time', {}, `${K().dateFR(e.at).slice(0, 5)} ${K().timeFR(e.at)}`), h('span', { class: 'jn-k' }, (CS_KINDS.find((x) => x[0] === e.kind) || [0, e.kind])[1]), h('span', { class: 'jn-t' }, e.target), h('small', {}, e.name)))) : h('div', { class: 'muted-center' }, 'Aucune consultation enregistrée.')));
        K().setShowWs(true);
    }
    const SA = { days: 7, d: null };
    const fmtSec = (s) => { if (s == null) return '—'; s = Math.round(s); if (s < 60) return `${s} s`; if (s < 3600) return `${Math.floor(s / 60)} min ${String(s % 60).padStart(2, '0')}`; return `${Math.floor(s / 3600)} h ${String(Math.floor((s % 3600) / 60)).padStart(2, '0')}`; };
    const SA_PER = { 1: '24 h', 7: '7 jours', 30: '30 jours', 90: '90 jours' };
    function saSide() {
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Statistiques'), h('div', { class: 'side-sub' }, 'Activité du service (chefs)')),
            h('div', { class: 'archive-filters' }, h('div', { class: 'side-sub', style: 'margin:6px 0' }, 'Période'),
                segBar((SA.d ? SA.d.periods : [1, 7, 30, 90]).map((d) => [d, SA_PER[d] || `${d} j`]), SA.days, (v) => { SA.days = v; saLoad(); })));
    }
    function saKpi(label, value, sub, tone) { return h('div', { class: `sa-kpi${tone ? ' ' + tone : ''}` }, h('small', {}, label), h('b', {}, value), sub ? h('span', {}, sub) : null); }
    async function saLoad() {
        const r = await api('t_cicStats', { days: SA.days });
        if (r.error) return emptyMain('chart', 'Statistiques', r.error);
        SA.d = r; saSide();
        toolbar('Statistiques de service', `${r.total} appel${r.total > 1 ? 's' : ''} clôturé${r.total > 1 ? 's' : ''} · ${SA_PER[r.days] || r.days + ' j'}`, [], []);
        const days = [];
        for (let i = r.days === 1 ? 0 : Math.min(r.days, 30) - 1; i >= 0; i -= 1) { const d = new Date(Date.now() - i * 86400000); const k = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; days.push([k, (r.byDay || {})[k] || 0, d]); }
        const max = Math.max(1, ...days.map((x) => x[1]));
        const prioTotal = Object.values(r.byPrio || {}).reduce((a, b) => a + b, 0) || 1;
        const maxCalls = Math.max(1, ...(r.agents || []).map((a) => a.calls));
        $('#jscroll').replaceChildren(h('div', { class: 'djs' },
            h('div', { class: 'sa-kpis' },
                saKpi('Appels traités', String(r.total), r.public ? `dont ${r.public} du public` : ''),
                saKpi('Prise en charge (moy.)', fmtSec(r.avgResponse), r.slow ? `${r.slow} au-delà de ${fmtSec(r.slowLimit)}` : 'Délai entre l\'appel et la 1re affectation', r.slow ? 'warn' : ''),
                saKpi('Arrivée sur place (moy.)', fmtSec(r.avgOnsite), ''),
                saKpi('Durée d\'un appel (moy.)', fmtSec(r.avgDuration), ''),
                saKpi('Urgences déclenchées', String(r.panics || 0), '', r.panics ? 'danger' : ''),
                saKpi('Heures de service', `${Math.round((r.dutySecs || 0) / 360) / 10} h`, 'cumul des agents')),
            K().card('Activité', 'clock', h('div', {}, h('div', { class: 'sa-bars' }, days.map(([k, n, d]) => h('div', { class: 'sa-bar', title: `${d.toLocaleDateString('fr-FR')} : ${n} appel${n > 1 ? 's' : ''}` }, h('i', { style: `height:${Math.max(n ? 6 : 2, Math.round(n / max * 100))}%` }), h('small', {}, days.length <= 8 ? d.toLocaleDateString('fr-FR', { weekday: 'short' }) : (d.getDate() % 5 === 0 ? String(d.getDate()) : ''))))),
                h('div', { class: 'sa-prio' }, Object.entries(CI_PRIO).map(([p, [l, c]]) => { const n = (r.byPrio || {})[p] || 0; return h('span', {}, h('i', { style: `background:${c}` }), `${l} · ${n} (${Math.round(n / prioTotal * 100)} %)`); })))),
            K().card('Activité par agent', 'users', (r.agents || []).length ? h('div', { class: 'sa-table' },
                h('div', { class: 'sa-row head' }, h('span', {}, 'Agent'), h('span', {}, 'Appels'), h('span', {}, 'Prise en charge'), h('span', {}, 'En service')),
                r.agents.map((a) => h('div', { class: 'sa-row' }, h('span', { class: 'n' }, a.name), h('span', { class: 'c' }, h('i', { style: `width:${Math.round(a.calls / maxCalls * 100)}%` }), h('b', {}, String(a.calls))), h('span', {}, fmtSec(a.avgResponse)), h('span', {}, a.duty ? fmtSec(a.duty) : '—'))))
                : h('div', { class: 'muted-note' }, 'Aucune activité sur la période.')),
            K().card('Derniers appels clôturés', 'list', (r.recent || []).length ? h('div', { class: 'jn-list' }, r.recent.map((c) => h('div', { class: 'jn-row' }, h('time', {}, `${K().dateFR(c.at).slice(0, 5)} ${K().timeFR(c.at)}`), h('span', { class: 'jn-k' }, (CI_PRIO[c.prio] || ['—'])[0]), h('span', { class: 'jn-t' }, `${c.title}${c.result ? ' — ' + c.result : ''}`), h('small', {}, c.resp != null ? `pris en charge en ${fmtSec(c.resp)}` : 'sans affectation'))))
                : h('div', { class: 'muted-note' }, 'Aucun appel clôturé.'))));
        K().setShowWs(true);
    }
    Justice.registerModule('stats', { async enter() { saSide(); emptyMain('chart', 'Statistiques', 'Chargement…'); await saLoad(); } });
    Justice.registerModule('consult', { async enter() { CS.q = ''; CS.kind = ''; csSide(); emptyMain('shield', 'Consultations', 'Chargement…'); await csLoad(); } });

    document.addEventListener('keydown', (e) => {
        if (e.ctrlKey || e.metaKey || e.altKey) return;
        const t = e.target, typing = t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.tagName === 'SELECT' || t.isContentEditable);
        if (typing || document.querySelector('.modal:not(.hidden)')) return;
        if (e.key === '/') { const i = document.querySelector('#side input[type=text], .side input[type=text], .search input'); if (i) { e.preventDefault(); i.focus(); } return; }
        const root = document.getElementById('ci-root');
        if (!root || !CI.d || !CI.d.me) return;
        if (e.key === 'u' || e.key === 'U') { e.preventDefault(); ciSos(); return; }
        const keys = Object.keys(CI_ST), n = parseInt(e.key, 10);
        if (n >= 1 && n <= keys.length) { e.preventDefault(); run(async () => { const r = await api('t_cicStatus', { status: keys[n - 1] }); if (!r.error) ciLoad(false); }); }
    });
    Justice.registerModule('cic', { async enter() { CI.d = null; CI.sel = null; CI.view = null; ciSide(); emptyMain('users', 'Centre opérationnel', 'Chargement…'); await ciLoad(true); } });

    const RH = { d: null, f: { q: '', st: '' } };
    const eur = (n) => `${Number(n || 0).toLocaleString('fr-FR')} €`;
    function rhSide() {
        const d = RH.d || { list: [], requests: [] };
        const on = d.list.filter((x) => x.online).length, sus = d.list.filter((x) => x.status === 'suspended').length;
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Ressources humaines'), h('div', { class: 'side-sub' }, d.jobLabel || 'Effectifs du service')),
            h('div', { class: 'archive-filters' }, searchBox(RH.f.q, 'Nom, matricule, grade', debounce((v) => { RH.f.q = v; rhRows(); })),
                segBar([['', 'Tous'], ['online', 'En ligne'], ['suspended', 'Suspendus']], RH.f.st, (v) => { RH.f.st = v; rhSide(); rhRows(); })),
            h('div', { class: 'rh-stats' }, [['Agents', d.list.length], ['En ligne', on], ['Suspendus', sus], ['Demandes', d.requests.length]].map(([l, n]) => h('div', {}, h('b', {}, n), h('span', {}, l)))));
    }
    async function rhLoad() {
        const r = await api('t_rhList', {});
        if (r.error) return emptyMain('users', 'Ressources humaines', r.error);
        const pend = await api('t_rhPending', {});
        r.pending = pend.error ? [] : pend.list; r.canDecide = !pend.error && pend.canDecide;
        RH.d = r; rhSide(); rhMain(); K().setShowWs(true);
    }
    async function rhPatron() {
        let r = await api('t_fullList', {});
        if (r.error) return;
        await dialog((finish) => {
            const list = h('div', { class: 'tn-list' });
            const draw = () => list.replaceChildren(...r.list.map((a) => h('div', { class: 'tn-row' },
                h('div', { class: 'tn-rm' }, h('b', {}, a.name), h('small', {}, a.gradeLabel)),
                a.boss ? h('small', { class: 'tn-why' }, icon('lock'), 'Patron : non modifiable')
                    : !a.can ? h('small', { class: 'tn-why' }, icon('lock'), a.full ? 'Accès complet' : 'Non modifiable')
                        : button(a.full ? 'Retirer l\'accès' : 'Donner l\'accès', a.full ? 'sm' : 'sm primary', async () => {
                            const x = await api('t_fullSet', { id: a.id, on: !a.full });
                            if (x.error) return;
                            a.full = !a.full; draw(); toast(a.full ? `Accès complet donné à ${a.name}.` : `Accès retiré à ${a.name}.`, 'success');
                        }))));
            draw();
            return { title: 'Menu patron', sub: 'Accès à toute la tablette, joueur par joueur', icon: 'key', wide: true, body: list, foot: [button('Fermer', 'ghost', () => finish(null))] };
        });
    }
    function rhMain() {
        const d = RH.d;
        toolbar('Ressources humaines', d.jobLabel || '', [h('span', { class: 'badge t-grey' }, `${d.list.length} agent${d.list.length > 1 ? 's' : ''}`)],
            [...(d.fullAdmin ? [button([icon('key'), h('span', {}, 'Menu patron')], 'sm keep-label', () => run(rhPatron))] : []), button([icon('plus'), h('span', {}, 'Recruter')], 'sm primary keep-label', () => run(rhHire), { title: 'Recruter une personne à proximité' })]);
        $('#jscroll').replaceChildren(h('div', { class: 'djs rh' }, h('div', { id: 'rh-banner' }), h('div', { id: 'rh-rows', class: 'rh-rows' })));
        rhBanner(); rhRows();
    }
    function rhBanner() {
        const box = $('#rh-banner'); if (!box) return;
        const rq = RH.d.requests, pe = RH.d.pending || [];
        const pendBox = pe.map((e) => h('div', { class: 'rh-alert rh-pend' }, icon('shield'),
            h('div', {}, h('b', {}, `${e.action === 'fire' ? 'Licenciement' : 'Rétrogradation'} à valider — ${e.targetName}`),
                h('small', {}, `${e.fromLabel} → ${e.toLabel}${e.motif ? ` · « ${e.motif} »` : ''} · demandé par ${e.by}, ${K().ago(e.at)}`)),
            e.mine || !RH.d.canDecide ? h('small', { class: 'rh-wait' }, e.mine ? 'En attente d\'un second responsable' : 'Réservé aux grades habilités') : h('span', { class: 'ci-seat-btns' },
                h('button', { type: 'button', class: 'ci-mini go', onclick: () => run(async () => { const r = await api('t_rhDecide', { id: e.id, accept: true }); if (!r.error) { toast('Action validée.', 'success'); await rhLoad(); } }) }, 'Valider'),
                h('button', { type: 'button', class: 'ci-mini end', onclick: () => run(async () => { const r = await api('t_rhDecide', { id: e.id, accept: false }); if (!r.error) { toast('Demande refusée.', 'success'); await rhLoad(); } }) }, 'Refuser'))));
        box.replaceChildren(...pendBox, ...(rq.length ? [h('div', { class: 'rh-alert' }, icon('alert'),
            h('div', {}, h('b', {}, `${rq.length} demande${rq.length > 1 ? 's' : ''} de réinitialisation de mot de passe (portail)`),
                h('small', {}, rq.map((x) => `${x.name} · ${K().ago(x.at)}${x.msg ? ` — « ${x.msg} »` : ''}`).join('  |  '))),
            h('button', { type: 'button', class: 'rh-treat', onclick: () => rhAccount(rq[0].id) }, 'Traiter'))] : []));
    }
    const canAct = (m) => !m.self && (RH.d.me.boss || m.grade < RH.d.me.grade);
    function rhRows() {
        const box = $('#rh-rows'); if (!box) return;
        const q = RH.f.q.toLowerCase().trim();
        const list = RH.d.list.filter((m) => (!q || `${m.name} ${m.matricule} ${m.gradeLabel}`.toLowerCase().includes(q)) && (!RH.f.st || (RH.f.st === 'online' ? m.online : m.status === 'suspended')));
        const sq = (cls, ic, title, fn, dis, raw) => h('button', { type: 'button', class: `rh-sq ${cls}`, title, disabled: !!dis, onclick: () => (raw ? fn() : run(fn)) }, icon(ic));
        box.replaceChildren(...(list.length ? list.map((m) => {
            const ok = canAct(m);
            return h('div', { class: `rh-row${m.status === 'suspended' ? ' sus' : ''}` },
                K().avatar(m.name), h('div', { class: 'rh-id' }, h('b', {}, m.name),
                    h('span', {}, `${m.gradeLabel} · ${m.matricule}`)),
                h('div', { class: 'rh-chips' }, m.self && h('span', { class: 'badge t-info' }, 'Vous'), m.online && h('span', { class: 'badge t-ok' }, 'En ligne'),
                    m.status === 'suspended' && h('span', { class: 'badge t-danger' }, 'Suspendu'), m.temp && h('span', { class: 'badge t-warn' }, 'Mdp provisoire'), m.resetAt && h('span', { class: 'badge t-warn' }, 'Demande mdp')),
                h('div', { class: 'rh-acts' },
                    sq('c-blue', 'clock', 'Statistiques de service', () => rhStats(m)),
                    sq('c-violet', 'badge', 'Compte portail et carte', () => rhAccount(m.id), false, true),
                    sq('c-teal', 'briefcase', 'Salaire', () => rhSalary(m)),
                    sq('c-green', 'arrow-right', 'Promouvoir', () => rhMove(m), !ok),
                    sq('c-orange', 'back', 'Rétrograder', () => rhMove(m), !ok),
                    sq('c-red', 'x', 'Licencier', () => rhFire(m), !ok)));
        }) : [h('div', { class: 'list-empty' }, 'Aucun agent ne correspond.')]));
    }
    async function rhMove(m) {
        const r = await api('t_rhGrades', { id: m.id });
        if (r.error) return;
        const pick = await dialog((finish) => ({ title: 'Changer le grade', sub: `${m.name} — actuellement ${m.gradeLabel}`, icon: 'users',
            body: h('div', {}, h('div', { class: 'hint' }, 'Tous les grades du service sont visibles. Vous ne pouvez pas attribuer un grade égal ou supérieur au vôtre.'),
                h('div', { class: 'rh-grades' }, [...r.grades].reverse().map((g) => {
                    const cur = g.grade === r.current;
                    return h('button', { type: 'button', class: `rh-grade${cur ? ' cur' : ''}${g.grade === r.me ? ' mine' : ''}`, disabled: cur || !g.allowed, onclick: () => finish(g) },
                        h('span', { class: 'n' }, g.grade), h('b', {}, g.label),
                        cur ? h('em', {}, 'Grade actuel') : g.grade === r.me ? h('em', {}, 'Votre grade') : !g.allowed ? h('em', {}, 'Réservé') : g.grade > r.current ? h('em', { class: 'up' }, '↑ Promotion') : h('em', { class: 'down' }, '↓ Rétrogradation'));
                }))),
            foot: [button('Annuler', 'ghost', () => finish(null))] }));
        if (!pick) return;
        const x = await api('t_rhPromote', { id: m.id, grade: pick.grade });
        if (x.error) return;
        if (x.pending) { toast(x.message, 'success'); await rhLoad(); return; }
        toast(`${m.name} : ${x.gradeLabel}.`, 'success'); await rhLoad();
    }
    async function rhFire(m) {
        const v = await K().formDialog({ title: 'Licencier', sub: `${m.name} — ${m.gradeLabel}`, icon: 'alert', tone: 'danger', okLabel: 'Licencier',
            intro: "L'agent quittera immédiatement le service et perdra l'accès à la tablette.", fields: [{ key: 'motif', label: 'Motif', type: 'textarea', rows: 3, span: 6, required: true, max: 200 }] });
        if (!v) return;
        const r = await api('t_rhFire', { id: m.id, motif: v.motif });
        if (!r.error && r.pending) { toast(r.message, 'success'); await rhLoad(); }
        else if (!r.error) { toast(`${m.name} a été licencié.`, 'success'); await rhLoad(); }
    }
    async function rhHire() {
        const r = await api('t_rhNearby', {});
        if (r.error) return;
        const pick = await dialog((finish) => ({ title: 'Recruter à proximité', sub: 'Personnes proches, hors du service', icon: 'users',
            body: h('div', { class: 'players' }, ...(r.list.length ? r.list.map((p) => h('div', { class: 'player', onclick: () => finish(p) }, h('div', { class: 'avatar' }, p.name.split(' ').map((x) => x[0]).join('').slice(0, 2)),
                h('div', { class: 'player-main' }, p.name, h('span', { class: 'player-id' }, p.job)), h('span', { class: 'player-dist' }, `${p.distance} m`))) : [h('div', { class: 'muted-center' }, 'Personne à proximité.')])),
            foot: [button('Annuler', 'ghost', () => finish(null))] }));
        if (!pick) return;
        if (!r.grades || !r.grades.length) return toast('Aucun grade disponible.', 'error');
        const v = await K().formDialog({ title: `Recruter ${pick.name}`, sub: r.jobLabel || '', icon: 'plus', okLabel: 'Recruter',
            fields: [{ key: 'grade', label: 'Grade', type: 'select', span: 6, options: r.grades.map((g) => [String(g.grade), g.label]) }] });
        if (!v) return;
        const h2 = await api('t_rhHire', { target: pick.src, grade: Number(v.grade) || 0 });
        if (!h2.error) { toast(`${pick.name} recruté(e).`, 'success'); await (TN.hab ? hbLoad() : rhLoad()); }
    }
    async function rhStats(m) {
        const r = await api('t_rhStats', { id: m.id });
        if (r.error) return;
        const f = K().fmtHM;
        await dialog((finish) => ({ title: 'Statistiques de service', sub: `${r.name} — ${r.gradeLabel}`, icon: 'clock', wide: true,
            body: h('div', {}, h('div', { class: 'rh-kpis' }, [['Aujourd\'hui', r.day], ['Semaine', r.week], ['Mois', r.month], ['Total', r.total]].map(([l, v]) => h('div', {}, h('b', {}, f(v)), h('span', {}, l)))),
                h('h4', { class: 'rh-h' }, `Dernières prises de service (${r.count} au total)`),
                r.sessions.length ? h('table', { class: 'rh-tbl' }, h('thead', {}, h('tr', {}, ['Début', 'Fin', 'Durée'].map((x) => h('th', {}, x)))),
                    h('tbody', {}, r.sessions.map((x) => h('tr', {}, h('td', {}, K().dtFR(x.start)), h('td', {}, x.end ? K().dtFR(x.end) : 'En cours'), h('td', {}, f((x.end || Math.floor(Date.now() / 1000)) - x.start)))))) : h('div', { class: 'list-empty' }, 'Aucun pointage.')),
            foot: [button('Fermer', 'primary', () => finish(true))] }));
    }
    async function rhSalary(m) {
        const r = await api('t_rhStats', { id: m.id });
        if (r.error) return;
        const hrs = (r.month || 0) / 3600;
        const act = await dialog((finish) => ({ title: 'Salaire', sub: `${r.name} — ${r.gradeLabel}`, icon: 'badge',
            body: kv([['Grade', r.gradeLabel], ['Salaire du grade', eur(r.salary)], ['Heures ce mois-ci', K().fmtHM(r.month)], ['Heures cette semaine', K().fmtHM(r.week)], ['Estimation mensuelle', `${eur(Math.round((r.salary || 0) * hrs))} (indicatif)`]]),
            foot: [button([icon('briefcase'), 'Modifier les salaires'], 'ghost', () => finish('pay')), button('Fermer', 'primary', () => finish(true))] }));
        if (act === 'pay') await rhPay(m);
    }
    async function rhPay(m) {
        const r = await api('t_rhSalaries', { id: m.id });
        if (r.error) return;
        const inputs = {};
        await dialog((finish) => {
            const save = async (g, inp, btn) => {
                const v = parseInt(inp.value, 10);
                if (!Number.isFinite(v) || v < 0) return toast('Montant invalide.', 'error');
                const x = await api('t_rhSetSalary', { id: m.id, grade: g.grade, salary: v });
                if (!x.error) { g.salary = x.salary; btn.disabled = true; toast(`Salaire « ${g.label} » : ${eur(x.salary)}.`, 'success'); }
            };
            return { title: 'Salaires par grade', sub: `${RH.d.jobLabel || ''} — plafond ${eur(r.max)} par grade`, icon: 'briefcase', wide: true,
                body: h('div', {}, h('div', { class: 'hint' }, r.can ? (RH.d.me.boss ? 'Vous pouvez modifier tous les grades.' : 'Vous ne pouvez modifier que les grades inférieurs au vôtre.') : 'Votre grade ne permet pas de modifier les salaires.'),
                    h('div', { class: 'rh-grades' }, [...r.grades].reverse().map((g) => {
                        const inp = h('input', { type: 'number', min: 0, max: r.max, step: 10, value: g.salary, disabled: !g.editable, class: 'rh-pay-in' });
                        const btn = h('button', { type: 'button', class: 'ci-mini go', disabled: true, onclick: () => save(g, inp, btn) }, 'Enregistrer');
                        inp.addEventListener('input', () => { btn.disabled = !g.editable || String(inp.value) === String(g.salary); });
                        inp.addEventListener('keydown', (e) => { if (e.key === 'Enter' && !btn.disabled) btn.click(); });
                        inputs[g.grade] = inp;
                        return h('div', { class: `rh-grade${g.grade === r.current ? ' cur' : ''}${g.grade === r.me ? ' mine' : ''}`, style: 'cursor:default' },
                            h('span', { class: 'n' }, g.grade), h('b', {}, g.label), g.grade === r.current ? h('em', {}, 'Grade de l\'agent') : g.grade === r.me ? h('em', {}, 'Votre grade') : !g.editable ? h('em', {}, 'Réservé') : null,
                            inp, h('span', { class: 'eur' }, '€'), btn);
                    }))),
                foot: [button('Fermer', 'primary', () => finish(true))] };
        });
    }
    async function rhAccount(id) {
        const first = await api('t_rhAccount', { id });
        if (first.error) return;
        const box = h('div', { class: 'rh-acc' });
        let entry = null, cur = first;
        const refresh = async () => { const r = await api('t_rhAccount', { id }); if (!r.error) { cur = r; draw(); } rhLoad(); };
        const act = (label, ic, cls, fn) => button([icon(ic), label], cls, () => run(fn));
        const draw = () => {
            const a = cur.account, m = cur.member, self = m.self;
            const dis = !canAct(m);
            const pw = a.temp ? 'Provisoire' : a.hasPassword ? 'Défini' : 'Non défini';
            box.replaceChildren(...[
                a.resetAt ? h('div', { class: 'rh-alert' }, icon('alert'), h('div', {}, h('b', {}, 'Demande de réinitialisation'), h('small', {}, `${K().ago(a.resetAt)}${a.resetMsg ? ` — « ${a.resetMsg} »` : ''}`)),
                    h('button', { type: 'button', class: 'rh-treat', onclick: async () => { await api('t_rhDismissReset', { id }); refresh(); } }, 'Classer')) : null,
                h('div', { class: 'rh-top' }, cur.card ? Tablette.proCard({ ...cur.card, name: m.name }, null, () => {}) : null,
                    h('div', { class: 'rh-kv' }, kv([['Identifiant', a.login], ['Matricule', m.matricule], ['Carte n°', (a.cardNo || '').replace(/(\d{4})(\d+)/, '$1 $2')], ['Statut', a.status === 'suspended' ? h('span', { class: 'badge t-danger' }, 'SUSPENDU') : h('span', { class: 'badge t-ok' }, 'ACTIF')],
                        a.status === 'suspended' && a.suspendedReason ? ['Motif', a.suspendedReason] : null, ['Mot de passe', pw], ['Dernière connexion', a.lastLogin ? K().dtFR(a.lastLogin) : 'Jamais'], ['Session', a.sessionOpen ? h('span', { class: 'badge t-ok' }, 'OUVERTE') : h('span', { class: 'badge t-grey' }, 'FERMÉE')]]))),
                h('div', { class: 'rh-btns' },
                    act('Réinitialiser le mot de passe', 'key', 'ghost', async () => {
                        if (!(await confirmDialog('Réinitialiser le mot de passe', `Un code provisoire sera généré pour ${m.name}. L'ancien mot de passe cessera de fonctionner.`, 'Générer le code'))) return;
                        const r = await api('t_rhReset', { id }); if (r.error) return;
                        await dialog((fin) => ({ title: 'Code provisoire', sub: m.name, icon: 'key', body: h('div', { class: 'rh-code' }, h('b', {}, r.code), h('small', {}, "Communiquez ce code à l'agent : il devra le changer à sa prochaine connexion. Il ne sera plus affiché.")), foot: [button('Terminé', 'primary', () => fin(true))] }));
                        refresh();
                    }), 
                    a.status === 'suspended' ? act('Réactiver le compte', 'check', 'ghost', async () => { const r = await api('t_rhSuspend', { id, suspend: false }); if (!r.error) { toast('Compte réactivé.', 'success'); refresh(); } })
                        : act('Suspendre', 'ban', 'ghost', async () => {
                            const v = await K().formDialog({ title: 'Suspendre le compte', sub: m.name, icon: 'ban', okLabel: 'Suspendre', fields: [{ key: 'motif', label: 'Motif', type: 'textarea', rows: 3, span: 6, required: true, max: 200 }] });
                            if (!v) return; const r = await api('t_rhSuspend', { id, suspend: true, motif: v.motif }); if (!r.error) { toast('Compte suspendu.', 'success'); refresh(); }
                        }),
                    act('Nouvelle carte', 'badge', 'ghost', async () => {
                        if (!(await confirmDialog('Nouvelle carte professionnelle', "L'ancien numéro de carte sera invalidé.", 'Émettre'))) return;
                        const r = await api('t_rhNewCard', { id }); if (!r.error) { toast('Nouvelle carte émise.', 'success'); refresh(); }
                    }),
                    act('Fermer sa session', 'x', 'ghost', async () => { const r = await api('t_rhCloseSession', { id }); if (!r.error) { toast('Session fermée.', 'success'); refresh(); } })),
                dis && !self ? h('div', { class: 'hint' }, 'Agent de grade supérieur ou égal au vôtre : consultation seule.') : null,
                h('h4', { class: 'rh-h' }, 'Historique de connexion'),
                cur.history.length ? h('table', { class: 'rh-tbl' }, h('thead', {}, h('tr', {}, ['Date', 'Méthode', 'Résultat', 'Détail'].map((x) => h('th', {}, x)))),
                    h('tbody', {}, cur.history.map((x) => h('tr', {}, h('td', {}, K().dtFR(x.at)), h('td', {}, x.method), h('td', {}, h('span', { class: `badge t-${x.result === 'OK' ? 'ok' : 'danger'}` }, x.result)), h('td', {}, x.detail))))) : h('div', { class: 'list-empty' }, 'Aucune connexion enregistrée.')].filter(Boolean));
            box.querySelectorAll('.rh-btns button').forEach((b, i) => { if (dis) b.disabled = true; });
        };
        draw();
        await dialog((finish) => ({ title: `Compte portail — ${first.member.name}`, sub: first.member.gradeLabel, icon: 'badge', wide: true, body: box, foot: [button('Fermer', 'primary', () => finish(true))] }));
    }
    const AN = { d: null, f: { q: '', service: '' } };
    const AN_STATUS_CLASS = { dispo: 't-ok', occupe: 't-warn', pause: 't-grey', indispo: 't-danger' };
    const anStatusLabel = (key) => (((AN.d && AN.d.statuses) || []).find((s) => s.key === key) || {}).label || 'Disponible';
    function anSide() {
        const d = AN.d || { list: [], services: [] };
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Annuaire'), h('div', { class: 'side-sub' }, 'Effectifs en service, par service')),
            h('div', { class: 'archive-filters' }, searchBox(AN.f.q, 'Nom, grade…', debounce((v) => { AN.f.q = v; anRows(); })),
                segBar([['', 'Tous'], ...d.services.map((s) => [s.key, s.tab || s.label])], AN.f.service, (v) => { AN.f.service = v; run(anLoad); })),
            h('div', { class: 'rh-stats' }, [['En service', d.list.length]].map(([l, n]) => h('div', {}, h('b', {}, n), h('span', {}, l)))));
    }
    function anMain() {
        const d = AN.d;
        toolbar('Annuaire', 'Effectifs en service', [h('span', { class: 'badge t-grey' }, `${d.list.length} agent${d.list.length > 1 ? 's' : ''}`)],
            [button([icon('user'), h('span', {}, `Mon statut : ${anStatusLabel(d.status)}`)], 'sm keep-label', () => run(anSetStatus))]);
        $('#jscroll').replaceChildren(h('div', { class: 'djs rh' }, h('div', { id: 'an-rows', class: 'rh-rows' })));
        anRows();
    }
    function anRows() {
        const box = $('#an-rows'); if (!box) return;
        const d = AN.d; const q = AN.f.q.toLowerCase().trim();
        const list = d.list.filter((m) => !q || `${m.name} ${m.gradeLabel}`.toLowerCase().includes(q));
        box.replaceChildren(...(list.length ? list.map((m) => h('div', { class: 'rh-row' },
            K().avatar(m.name), h('div', { class: 'rh-id' }, h('b', {}, m.name), h('span', {}, [m.gradeLabel, d.services.length > 1 ? m.orgLabel : null].filter(Boolean).join(' · '))),
            h('div', { class: 'rh-chips' }, m.self && h('span', { class: 'badge t-info' }, 'Vous'),
                h('span', { class: `badge ${AN_STATUS_CLASS[m.status] || 't-grey'}` }, anStatusLabel(m.status)),
                h('span', { class: 'badge t-grey' }, m.phone || 'Téléphone non renseigné')))
        ) : [h('div', { class: 'list-empty' }, 'Aucun agent en service.')]));
    }
    async function anSetStatus() {
        const d = AN.d;
        const pick = await dialog((finish) => ({ title: 'Mon statut', sub: 'Visible par vos collègues dans l\'annuaire', icon: 'user',
            body: h('div', { class: 'rh-grades' }, (d.statuses || []).map((s) => h('button', { type: 'button', class: `rh-grade${s.key === d.status ? ' cur' : ''}`, disabled: s.key === d.status, onclick: () => finish(s) },
                h('b', {}, s.label)))),
            foot: [button('Fermer', 'ghost', () => finish(null))] }));
        if (!pick) return;
        const r = await api('t_statusSet', { status: pick.key });
        if (r.error) return;
        d.status = r.status;
        anMain();
        toast(`Statut : ${anStatusLabel(r.status)}.`, 'success');
    }
    async function anLoad() {
        const r = await api('t_annuaire', { service: AN.f.service });
        if (r.error) return emptyMain('users', 'Annuaire', r.error);
        AN.d = r; anSide(); anMain(); K().setShowWs(true);
    }
    Justice.registerModule('annuaire', { async enter() { AN.f = { q: '', service: '' }; anSide(); emptyMain('users', 'Annuaire', 'Chargement…'); await anLoad(); } });
    Justice.registerModule('rh', { async enter() { TN.hab = false; RH.d = null; RH.f = { q: '', st: '' }; rhSide(); emptyMain('users', 'Ressources humaines', 'Chargement…'); await rhLoad(); } });
    Justice.registerModule('plaintes', { async enter() { PL.sel = null; PL.d = null; plSide(); emptyMain('message', 'Bureau des plaintes', 'Sélectionnez une plainte ou enregistrez-en une nouvelle.'); await plLoad(); } });
    Justice.registerModule('rapports', { async enter() { RP.sel = null; RP.d = null; rpSide(); emptyMain('file', "Rapports d'intervention", 'Sélectionnez un rapport ou rédigez-en un nouveau.'); await rpLoad(); } });
    Justice.registerModule('siv', { async enter() {
        SV.panel = null; SV.view = null; svSide(); svMain();
        const r = await api('t_sivState', {});
        if (!r.error) { SV.recent = r.recent || []; SV.fvv = r.fvv || 0; SV.pound = r.pound || 0; svRecent(); svMain(); }
    } });
    Justice.registerModule('cabinet', { async enter() { CB.sel = null; CB.d = null; cbSide(); emptyMain('briefcase', 'Cabinet', 'Sélectionnez une fiche client ou ouvrez-en une nouvelle.'); await cbLoad(); } });
    Justice.registerModule('permis', { async enter() { PM.embedded = false; PM.list = null; PM.sel = null; pmSide(); pmList(); pmEmpty(); } });
    const RG = { meta: null, s: {} };
    const rgMeta = async (force) => { if (force || !RG.meta) { const r = await api('t_regMeta', {}); if (!r.error) RG.meta = r; } return RG.meta; };
    const rgDef = (k) => RG.meta && RG.meta.types[k];
    const rgSt = (k) => (RG.s[k] = RG.s[k] || { q: '', f: 'open', list: [], sel: null, d: null });
    const RG_SUB = { cellule: 'Occupation et droits de la personne gardée', transfert: 'Escortes entre deux sites', cj: 'Obligations et pointages', arme: 'Armes de service et armes civiles déclarées', lien: "Graphe d'enquête", renseignement: 'Sources et fiabilité', requisition: 'Demandes aux services et délais', objet: 'Registre et restitutions', constat: 'Constats amiables à deux parties', inspection: 'Dossiers confidentiels de l’inspection' };
    const rgOpt = (f, v) => { const o = (f.options || []).find((x) => x[0] === v); return o ? o[1] : v; };
    const rgVal = (f, v) => (v == null || v === '' ? '—' : f.type === 'select' ? rgOpt(f, v) : f.type === 'datetime' ? K().dtFR(v) : String(v));
    const rgBadge = (def, status) => { const s = def.statuses.find((x) => x[0] === status) || [status, status, 'grey']; return h('span', { class: `badge t-${s[2]}` }, s[1]); };
    const rgSub = (def, d) => (def.sub || []).map((k) => { const f = def.fields.find((x) => x.key === k); return f ? rgVal(f, d[k]) : null; }).filter((x) => x && x !== '—').join(' · ');
    const rgAgo = (ts) => { const m = Math.round((ts - Math.floor(Date.now() / 1000)) / 60), a = Math.abs(m); const t = a >= 1440 ? `${Math.floor(a / 1440)} j` : a >= 60 ? `${Math.floor(a / 60)} h ${String(a % 60).padStart(2, '0')}` : `${a} min`; return m < 0 ? `en retard de ${t}` : `reste ${t}`; };

    function rgSide(k) {
        const def = rgDef(k), st = rgSt(k);
        sideBox().replaceChildren(
            h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, def.plural), h('div', { class: 'side-sub' }, RG_SUB[k] || '')),
            h('div', { class: 'archive-filters' }, searchBox(st.q, 'Nom, numéro, mot-clé', debounce((v) => { st.q = v; rgLoad(k); })),
                segBar([['open', 'Ouverts'], ['closed', 'Clos'], ['', 'Tous']], st.f, (v) => { st.f = v; rgSide(k); rgLoad(k); })),
            def.canWrite ? button([icon('plus'), `Nouveau`], 'primary block', () => run(() => rgForm(k))) : '',
            h('div', { class: 'list-head' }, h('span', {}, 'Registre'), h('span', { class: 'count', id: 'rg-n' }, String(st.list.length))),
            h('div', { class: 'archive-list', id: 'rg-list' }));
        rgList(k);
    }
    const rgIsClosed = (def, s) => !!((def.statuses.find((x) => x[0] === s) || [])[3]);
    function rgList(k) {
        const def = rgDef(k), st = rgSt(k), box = $('#rg-list'); if (!box) return;
        const n = $('#rg-n'); if (n) n.textContent = String(st.list.length);
        box.replaceChildren(...(st.list.length ? st.list.map((x) => h('div', { class: `item${st.sel === x.id ? ' active' : ''}${x.overdue ? ' pl-late' : ''}`, onclick: () => run(() => rgOpen(k, x.id)) },
            h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, x.number), h('span', { class: 'item-flags' }, x.ack && !x.ack.mine && !rgIsClosed(def, x.status) ? h('span', { class: 'badge t-warn' }, 'À lire') : null, rgBadge(def, x.status))),
            h('div', { class: 'item-title' }, x.title), h('div', { class: 'item-sub' }, [rgSub(def, x.d || {}), x.overdue ? 'Échéance dépassée' : ''].filter(Boolean).join(' · ') || K().dateFR(x.at))))
            : [h('div', { class: 'muted-center' }, 'Aucun élément.')]));
    }
    async function rgLoad(k) {
        const st = rgSt(k), r = await api('t_regList', { type: k, q: st.q, status: st.f });
        if (r.error) return;
        st.list = r.list; rgList(k);
    }
    async function rgOpen(k, id) {
        const st = rgSt(k), r = await api('t_regGet', { id });
        if (r.error) return;
        st.sel = id; st.d = r.item; rgList(k); rgMain(k); K().setShowWs(true);
    }
    async function rgRefresh(k) { await rgLoad(k); const st = rgSt(k); if (st.sel) await rgOpen(k, st.sel); else rgHome(k); }

    function rgFields(def, d, forCreate) {
        return def.fields.map((f) => {
            if (f.section) return { section: f.section };
            let v = d ? d[f.key] : undefined;
            if (v === undefined && f.value !== undefined) v = f.value;
            return { key: f.key, label: f.label, type: f.type || 'text', span: f.span || 6, required: f.required, max: f.type === 'number' ? f.max : f.max, min: f.min, rows: f.rows, placeholder: f.placeholder, options: f.options, value: v };
        });
    }
    async function rgForm(k, item, preset) {
        const def = rgDef(k);
        const fields = rgFields(def, item ? item.d : preset || null);
        const v = await K().formDialog({ title: item ? `Modifier — ${item.number}` : `Nouveau — ${def.label}`, sub: def.plural, icon: def.icon === 'eye-off' ? 'eye' : def.icon, wide: true, fields, okLabel: item ? 'Enregistrer' : 'Créer', okIcon: 'check' });
        if (!v) return;
        const r = await api('t_regSave', { type: k, id: item ? item.id : undefined, values: v });
        if (r.error) return;
        toast(item ? 'Fiche mise à jour.' : `${def.label} enregistré(e) (${r.number}).`, 'success');
        const st = rgSt(k); st.sel = r.id;
        await rgLoad(k); await rgOpen(k, r.id);
    }
    async function rgStatus(k, item, opts) {
        const def = rgDef(k), need = !!(def.noteOnClose || item.dest);
        const v = await K().formDialog({ title: 'Changer le statut', sub: item.number, icon: 'check', okLabel: 'Confirmer', okIcon: 'check', fields: [
            { key: 'status', label: 'Nouveau statut', type: 'select', span: 6, options: opts.map((x) => [x[0], x[1]]), value: opts[0][0] },
            { key: 'note', label: need ? 'Suite donnée' : 'Note (facultatif)', type: 'textarea', rows: 3, max: 380, span: 6, required: need }] });
        if (!v) return;
        const r = await api('t_regStatus', { id: item.id, status: v.status, note: v.note });
        if (r.error) return;
        await rgLoad(k); await rgOpen(k, item.id);
    }
    async function rgNote(k, item) {
        const v = await K().formDialog({ title: 'Ajouter une note', sub: item.number, icon: 'pen', okLabel: 'Ajouter', fields: [{ key: 'text', label: 'Note', type: 'textarea', rows: 3, max: 380, span: 6, required: true }] });
        if (!v) return;
        const r = await api('t_regNote', { id: item.id, text: v.text }); if (!r.error) await rgOpen(k, item.id);
    }
    function rgRights(k, item) {
        const def = rgDef(k), t = Math.floor(Date.now() / 1000), rights = (item.d.rights || {});
        const rows = RG.meta.cellRights.map((c) => {
            const r = rights[c.key] || { state: 'attente', limit: item.at + c.limitMin * 60 };
            const late = r.state === 'attente' && r.limit < t;
            const state = r.state === 'fait' ? h('span', { class: 'badge t-ok' }, `Fait · ${K().timeFR(r.at)}`) : r.state === 'refuse' ? h('span', { class: 'badge t-grey' }, 'Refusé') : h('span', { class: `badge t-${late ? 'danger' : 'warn'}` }, rgAgo(r.limit));
            const acts = item.closed || !def.canWrite ? [] : r.state === 'attente'
                ? [button('Fait', 'sm', () => run(() => rgRight(k, item, c.key, 'fait'))), button('Refusé', 'sm ghost', () => run(() => rgRight(k, item, c.key, 'refuse')))]
                : [button('Annuler', 'sm ghost', () => run(() => rgRight(k, item, c.key, 'attente')))];
            return h('div', { class: `fi-row${late ? ' rg-late' : ''}` }, h('div', { class: 'fi-t' }, h('b', {}, c.label), h('small', {}, `Avant ${K().timeFR(r.limit)}${r.by ? ` · ${r.by}` : ''}`)), h('div', { class: 'fi-veh' }, state, ...acts));
        });
        return K().card('Droits de la personne gardée', 'shield', h('div', { class: 'fi-list' }, rows));
    }
    async function rgRight(k, item, key, state) { const r = await api('t_regRight', { id: item.id, key, state }); if (!r.error) await rgOpen(k, item.id); }
    function rgNoteCard(item) {
        const p = { info: ['Information', 't-info'], important: ['Important', 't-warn'], urgent: ['Urgent', 't-danger'] }[item.d.prio] || ['Information', 't-info'];
        return K().card('Note de service', 'message', h('div', {}, h('div', { class: 'rg-notehead' }, h('span', { class: `badge ${p[1]}` }, p[0]), item.d.ref ? h('span', { class: 'chip' }, item.d.ref) : null), h('div', { class: 'prose rg-note' }, item.d.contenu || '')));
    }
    function rgAck(k, item) {
        const a = item.ack || { n: 0, mine: false };
        const rows = (a.list || []).map((x) => h('div', { class: 'fi-row' }, h('div', { class: 'fi-t' }, h('b', {}, x.n), h('small', {}, K().dtFR(x.at)))));
        const mine = a.mine ? h('div', { class: 'rg-ackme' }, icon('check'), 'Vous avez pris connaissance de cette note.')
            : item.closed ? null : h('div', { class: 'fi-acts' }, button([icon('check'), "J'ai lu et pris en compte"], 'primary', () => run(async () => { const r = await api('t_regAck', { id: item.id }); if (!r.error) { toast('Lecture enregistrée.', 'success'); await rgLoad(k); await rgOpen(k, item.id); } })));
        return K().card('Accusé de lecture', 'user-check', h('div', {}, h('div', { class: 'muted-note' }, a.n ? `${a.n} agent${a.n > 1 ? 's ont' : ' a'} pris connaissance de cette note.` : 'Aucun agent n\'a encore pris connaissance de cette note.'), mine, rows.length ? h('div', { class: 'fi-list' }, rows) : null));
    }
    function rgCustody(k, item) {
        const def = rgDef(k), d = item.d;
        const where = ((def.fields.find((f) => f.key === 'stockage') || {}).options || []).find((o) => o[0] === d.stockage);
        const act = item.canCustody ? button([icon('send'), 'Transférer la garde'], 'primary', () => run(() => rgCustodyForm(k, item))) : null;
        return K().card('Chaîne de garde', 'archive', h('div', { class: 'fi-list' }, h('div', { class: 'fi-row' }, h('div', { class: 'fi-t' }, h('b', {}, `Détenteur actuel : ${d._holder || item.author}`), h('small', {}, `${where ? where[1] + ' · ' : ''}depuis ${K().dtFR(d._holderAt || item.at)}`)), act)));
    }
    async function rgCustodyForm(k, item) {
        const def = rgDef(k), opt = (def.fields.find((f) => f.key === 'stockage') || {}).options || [];
        const v = await K().formDialog({ title: 'Transférer la garde', sub: item.number, icon: 'send', okLabel: 'Enregistrer le transfert', fields: [
            { key: 'to', label: 'Nouveau détenteur', span: 6, required: true, max: 80, placeholder: 'Agent, service, laboratoire, greffe…' },
            { key: 'where', label: 'Lieu de conservation', type: 'select', span: 6, options: opt, value: item.d.stockage },
            { key: 'note', label: 'Motif (facultatif)', type: 'textarea', rows: 2, max: 150, span: 6 }] });
        if (!v) return;
        const r = await api('t_regCustody', { id: item.id, to: v.to, where: v.where, note: v.note });
        if (!r.error) { toast('Transfert de garde enregistré.', 'success'); await rgOpen(k, item.id); }
    }
    function rgInfo(k, item) {
        const def = rgDef(k), groups = [{ t: 'Informations', rows: [] }];
        def.fields.forEach((f) => {
            if (f.section) { groups.push({ t: f.section, rows: [] }); return; }
            if (def.ack && f.key === 'contenu') return;
            let v = rgVal(f, item.d[f.key]);
            if (def.insurance && item.extra.insurance && item.extra.insurance[f.key] !== undefined && f.key.endsWith('plaque')) {
                const i = item.extra.insurance[f.key];
                v = h('span', {}, v, ' ', i ? (i.insured ? h('span', { class: 'badge t-ok' }, i.days != null ? `Assuré · ${i.days} j` : 'Assuré') : h('span', { class: 'badge t-danger' }, 'Non assuré')) : null);
            }
            groups[groups.length - 1].rows.push([f.label, v]);
        });
        const last = groups[groups.length - 1].rows;
        if (item.due) last.push(['Échéance', h('span', { class: item.overdue ? 'rg-over' : '' }, `${K().dtFR(item.due)} · ${rgAgo(item.due)}`)]);
        last.push(['Enregistré par', `${item.author} · ${K().dtFR(item.at)}`]);
        return groups.filter((g) => g.rows.length).map((g) => K().card(g.t, 'info', kv(g.rows)));
    }
    function rgMain(k) {
        const def = rgDef(k), item = rgSt(k).d; if (!item) return;
        const btns = [];
        if (item.canEdit) btns.push(button([icon('pen'), h('span', { class: 't' }, 'Modifier')], 'keep-label', () => run(() => rgForm(k, item))));
        if (def.canWrite || def.canManage) btns.push(button([icon('message'), h('span', { class: 't' }, 'Note')], 'keep-label', () => run(() => rgNote(k, item))));
        if (!item.closed && item.canStatus) {
            const dest = item.dest && !def.canManage && !item.mine;
            const opts = def.statuses.filter((s) => s[0] !== item.status && (!dest || s[0] === 'repondue' || s[0] === 'refusee') && (!item.execOnly || s[0] === 'execution' || s[0] === 'execute'));
            if (opts.length) btns.push(button([icon('check'), h('span', { class: 't' }, dest ? 'Répondre' : 'Statut')], 'keep-label', () => run(() => rgStatus(k, item, opts))));
        }
        toolbar(`${def.label} ${item.number}`, item.title, [rgBadge(def, item.status)], btns);
        const d = item.d, nm = d.nom ? { nom: d.nom, prenom: d.prenom } : d.titulaire_nom ? { nom: d.titulaire_nom, prenom: d.titulaire_prenom } : null;
        const cards = [...rgInfo(k, item)];
        if (nm && (K().info().modules || []).includes('fiche')) cards.push(h('div', { class: 'fi-acts' }, button([icon('user-search'), h('span', { class: 't' }, 'Ouvrir la fiche de la personne')], 'keep-label', () => run(() => fiOpen(nm)))));
        if (def.rights) cards.push(rgRights(k, item));
        if (def.pointage) {
            const missed = d._missed || 0;
            cards.push(K().card('Pointage', 'calendar', h('div', { class: 'fi-list' }, h('div', { class: 'fi-row' }, h('div', { class: 'fi-t' }, h('b', {}, d._lastPoint ? `Dernier pointage : ${K().dtFR(d._lastPoint)}` : 'Aucun pointage enregistré'), h('small', {}, `${missed} pointage${missed > 1 ? 's' : ''} manqué${missed > 1 ? 's' : ''} · prochain avant ${item.due ? K().dtFR(item.due) : '—'}`)),
                !item.closed ? button([icon('check'), 'Enregistrer un pointage'], 'primary', () => run(async () => { const r = await api('t_regPoint', { id: item.id }); if (!r.error) await rgOpen(k, item.id); })) : null))));
        }
        if (def.ack) { cards.unshift(rgNoteCard(item)); cards.push(rgAck(k, item)); }
        if (def.custody) cards.push(rgCustody(k, item));
        if (def.attach) cards.push(Attach.card('reg', item.id));
        cards.push(K().card('Historique', 'clock', h('div', { class: 'hist' }, (item.events || []).map(histRow))));
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, cards));
    }

    async function rgCells() {
        const r = await api('t_regList', { type: 'cellule', q: '', status: 'actif' });
        if (r.error) return;
        const def = rgDef('cellule'), t = Math.floor(Date.now() / 1000), occ = {};
        r.list.forEach((x) => { occ[x.d.cell] = x; });
        const sites = RG.meta.sites;
        toolbar('Gestion des cellules', `${r.list.length} personne${r.list.length > 1 ? 's' : ''} actuellement gardée${r.list.length > 1 ? 's' : ''}`, [], def.canWrite ? [button([icon('plus'), h('span', { class: 't' }, 'Nouveau placement')], 'keep-label', () => run(() => rgForm('cellule')))] : []);
        const blocks = sites.map((s) => K().card(s.label, 'lock', h('div', { class: 'rg-cells' }, s.cells.map((c) => {
            const key = `${s.key}:${c}`, x = occ[key];
            if (!x) return h('button', { type: 'button', class: 'rg-cell free', onclick: () => def.canWrite && run(() => rgForm('cellule', null, { cell: key })) }, h('b', {}, c), h('span', {}, 'Libre'));
            const rg = x.d.rights || {}, late = Object.values(rg).some((v) => v.state === 'attente' && v.limit < t), pend = Object.values(rg).filter((v) => v.state === 'attente').length;
            return h('button', { type: 'button', class: `rg-cell busy${late ? ' late' : ''}`, onclick: () => run(() => { rgSt('cellule').sel = x.id; return rgOpen('cellule', x.id); }) }, h('b', {}, c), h('span', {}, `${(x.d.nom || '').toUpperCase()} ${x.d.prenom || ''}`), h('small', {}, late ? 'Droit en retard' : pend ? `${pend} droit${pend > 1 ? 's' : ''} à notifier` : 'Droits notifiés'), h('small', {}, `Depuis ${K().timeFR(x.at)}`));
        }))));
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, blocks.length ? blocks : [K().card('Cellules', 'lock', h('div', { class: 'muted-center' }, 'Aucun site de détention configuré pour votre service.'))]));
        K().setShowWs(true);
    }

    const RG_COL = { personne: '#2b59c3', vehicule: '#d97706', affaire: '#7c3aed', lieu: '#0f9d58' };
    async function rgGraph() {
        const st = rgSt('lien'), r = await api('t_regList', { type: 'lien', q: st.q, status: 'actif' });
        if (r.error) return;
        const def = rgDef('lien'), nodes = new Map(), edges = [];
        const norm = (s) => String(s || '').toLowerCase().replace(/[^a-z0-9]/g, '');
        const node = (name, type) => { const id = norm(name) || name; if (!nodes.has(id)) nodes.set(id, { id, name, type, deg: 0, x: 0, y: 0, vx: 0, vy: 0 }); return nodes.get(id); };
        r.list.forEach((x) => { const a = node(x.d.a, x.d.a_type), b = node(x.d.b, x.d.b_type); a.deg++; b.deg++; edges.push({ a, b, rel: rgOpt(def.fields.find((f) => f.key === 'rel'), x.d.rel), id: x.id }); });
        toolbar("Liens d'enquête", `${nodes.size} entités · ${edges.length} lien${edges.length > 1 ? 's' : ''}`, [], def.canWrite ? [button([icon('plus'), h('span', { class: 't' }, 'Nouveau lien')], 'keep-label', () => run(() => rgForm('lien')))] : []);
        if (!edges.length) { $('#jscroll').replaceChildren(h('div', { class: 'djs' }, K().card('Graphe', 'link', h('div', { class: 'muted-center' }, 'Aucun lien enregistré. Ajoutez des liens entre personnes, véhicules, affaires et lieux pour construire le graphe.')))); K().setShowWs(true); return; }
        const W = 1000, H = 600, arr = [...nodes.values()];
        arr.forEach((n, i) => { const a = (i / arr.length) * Math.PI * 2; n.x = W / 2 + Math.cos(a) * 220; n.y = H / 2 + Math.sin(a) * 200; });
        for (let it = 0; it < 220; it++) {
            for (const a of arr) for (const b of arr) { if (a === b) continue; let dx = a.x - b.x, dy = a.y - b.y, d2 = dx * dx + dy * dy + 0.01, f = 5200 / d2; const d = Math.sqrt(d2); a.vx += (dx / d) * f; a.vy += (dy / d) * f; }
            for (const e of edges) { const dx = e.b.x - e.a.x, dy = e.b.y - e.a.y, d = Math.sqrt(dx * dx + dy * dy) + 0.01, f = (d - 130) * 0.02; e.a.vx += (dx / d) * f; e.a.vy += (dy / d) * f; e.b.vx -= (dx / d) * f; e.b.vy -= (dy / d) * f; }
            for (const n of arr) { n.vx += (W / 2 - n.x) * 0.004; n.vy += (H / 2 - n.y) * 0.004; n.x = Math.max(60, Math.min(W - 60, n.x + n.vx * 0.5)); n.y = Math.max(40, Math.min(H - 40, n.y + n.vy * 0.5)); n.vx *= 0.6; n.vy *= 0.6; }
        }
        {
            const xs = arr.map((n) => n.x), ys = arr.map((n) => n.y), x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys);
            const px = 110, py = 80, sx = (W - 2 * px) / Math.max(1, x1 - x0), sy = (H - 2 * py) / Math.max(1, y1 - y0);
            arr.forEach((n) => { n.x = px + (n.x - x0) * sx; n.y = py + (n.y - y0) * sy; });
        }
        const svg = sv('svg', { viewBox: `0 0 ${W} ${H}`, class: 'rg-graph' });
        const gE = sv('g'), gN = sv('g'); svg.append(gE, gN);
        const ICN = { personne: 'i-user', vehicule: 'i-car', affaire: 'i-folder', lieu: 'i-home' };
        const rad = (n) => 20 + Math.min(14, n.deg * 3);
        arr.forEach((n) => { n.nb = new Set(); });
        edges.forEach((e) => { e.a.nb.add(e.b); e.b.nb.add(e.a); });
        edges.forEach((e) => {
            const mx = (e.a.x + e.b.x) / 2, my = (e.a.y + e.b.y) / 2, w = Math.max(44, String(e.rel).length * 6.6 + 20);
            const g = sv('g', { class: 'rg-edge', style: 'cursor:pointer' }); e.g = g;
            g.append(sv('line', { x1: e.a.x, y1: e.a.y, x2: e.b.x, y2: e.b.y }), sv('rect', { x: mx - w / 2, y: my - 10, width: w, height: 20, rx: 10 }), sv('text', { x: mx, y: my + 4, 'text-anchor': 'middle' }, e.rel));
            g.addEventListener('click', () => run(() => { rgSt('lien').sel = e.id; return rgOpen('lien', e.id); })); gE.append(g);
        });
        const hl = (n) => { svg.classList.add('hl'); [n, ...n.nb].forEach((x) => x.g.classList.add('on')); edges.forEach((e) => { if (e.a === n || e.b === n) e.g.classList.add('on'); }); };
        const unhl = () => { svg.classList.remove('hl'); svg.querySelectorAll('.on').forEach((x) => x.classList.remove('on')); };
        const focus = (n) => run(async () => { st.q = n.name; rgSide('lien'); await rgLoad('lien'); await rgGraph(); });
        arr.forEach((n) => {
            const r = rad(n), col = RG_COL[n.type] || '#64748b', g = sv('g', { class: 'rg-node', style: 'cursor:pointer', transform: `translate(${n.x} ${n.y})` }); n.g = g;
            g.append(sv('circle', { r: r + 9, class: 'halo', fill: col }), sv('circle', { r, class: 'dot', fill: col }), sv('use', { href: `#${ICN[n.type] || 'i-user'}`, x: -r * 0.52, y: -r * 0.52, width: r * 1.04, height: r * 1.04 }),
                sv('text', { y: r + 20, 'text-anchor': 'middle' }, n.name.length > 24 ? n.name.slice(0, 23) + '…' : n.name));
            g.addEventListener('mouseenter', () => hl(n)); g.addEventListener('mouseleave', unhl); g.addEventListener('click', () => focus(n)); gN.append(g);
        });
        const cnt = (t) => arr.filter((n) => n.type === t).length;
        const legend = h('div', { class: 'rg-legend' }, Object.entries({ personne: 'Personnes', vehicule: 'Véhicules', affaire: 'Affaires', lieu: 'Lieux' }).map(([k, l]) => h('div', { class: 'rg-lg' }, h('i', { style: `background:${RG_COL[k]}` }), h('span', {}, l), h('b', {}, String(cnt(k))))));
        const top = [...arr].sort((x, y) => y.deg - x.deg).slice(0, 6);
        const aside = h('aside', { class: 'rg-aside' }, h('div', { class: 'rg-col' }, h('h5', {}, 'Répartition'), legend), h('div', { class: 'rg-col' }, h('h5', {}, 'Entités les plus liées'),
            h('div', { class: 'rg-top' }, top.map((n) => h('button', { type: 'button', class: 'rg-toprow', onclick: () => focus(n), onmouseenter: () => hl(n), onmouseleave: unhl }, h('i', { style: `background:${RG_COL[n.type] || '#64748b'}` }), h('span', {}, n.name), h('b', {}, `${n.deg}`)))),
            st.q ? button('Voir tout le réseau', 'sm ghost', () => run(async () => { st.q = ''; rgSide('lien'); await rgLoad('lien'); await rgGraph(); })) : null));
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, K().card('Graphe des liens', 'link', h('div', { class: 'rg-wrap' }, h('div', { class: 'rg-canvas' }, svg), aside)), K().card('Astuce', 'info', h('div', { class: 'muted-note' }, 'Survolez une entité pour mettre en évidence son réseau, cliquez dessus pour l\'isoler, ou sur un lien pour ouvrir sa fiche.'))));
        K().setShowWs(true);
    }

    function rgHome(k) {
        if (k === 'cellule') return rgCells();
        if (k === 'lien') return rgGraph();
        const def = rgDef(k), st = rgSt(k), list = st.list || [];
        const late = list.filter((x) => x.overdue).length;
        const newBtn = def.canWrite ? button([icon('plus'), h('span', { class: 't' }, `Nouveau`)], 'primary keep-label', () => run(() => rgForm(k))) : null;
        toolbar(def.plural, `${list.length} élément${list.length > 1 ? 's' : ''}`, [], newBtn ? [newBtn] : []);
        const counts = def.statuses.map((x) => [x, list.filter((y) => y.status === x[0]).length]).filter((x) => x[1] > 0).slice(0, 4);
        const tile = (n, l, tone) => h('div', { class: `rg-stat ${tone || ''}` }, h('b', {}, String(n)), h('span', {}, l));
        const recent = list.slice(0, 6).map((x) => h('button', { type: 'button', class: 'rg-recent', onclick: () => run(() => rgOpen(k, x.id)) },
            h('span', { class: 'item-no' }, x.number), h('span', { class: 'rg-rt' }, x.title), x.ack && !x.ack.mine ? h('span', { class: 'badge t-warn' }, 'À lire') : null, rgBadge(def, x.status), icon('arrow-right')));
        $('#jscroll').replaceChildren(h('div', { class: 'djs' },
            h('section', { class: 'rg-hero' }, h('div', { class: 'rg-hero-ic' }, icon(def.icon === 'eye-off' ? 'eye' : def.icon)),
                h('div', { class: 'rg-hero-tx' }, h('h2', {}, def.plural), h('p', {}, def.canWrite ? 'Sélectionnez un élément dans la liste à gauche pour le consulter, ou créez-en un nouveau.' : 'Sélectionnez un élément dans la liste à gauche pour le consulter.')), newBtn ? button([icon('plus'), `Nouveau`], 'primary', () => run(() => rgForm(k))) : null),
            h('div', { class: 'rg-stats' }, tile(list.length, 'Affichés'), late ? tile(late, 'En retard', 'bad') : null, ...counts.map(([x, n]) => tile(n, x[1], x[2]))),
            recent.length ? K().card('Derniers éléments', 'clock', h('div', { class: 'rg-recents' }, recent)) : null));
        K().setShowWs(true);
    }
    function rgRegister(k) {
        Justice.registerModule(k, { async enter() {
            const meta = await rgMeta(true); if (!meta || !rgDef(k)) { emptyMain('lock', 'Module indisponible', 'Votre habilitation ne donne pas accès à ce registre.'); return; }
            const st = rgSt(k); st.sel = null; st.d = null;
            rgSide(k); await rgLoad(k); rgHome(k);
        } });
    }
    ['cellule', 'transfert', 'cj', 'arme', 'lien', 'renseignement', 'requisition', 'objet', 'constat', 'scelle', 'mandat', 'note', 'inspection'].forEach(rgRegister);

    const HT = { days: 7 };
    async function htLoad() {
        const r = await api('t_heat', { days: HT.days });
        if (r.error) return;
        const meta = RG.meta, G = { ...MAP_GEO, ...(r.map || {}) }, pts = r.points;
        toolbar('Carte de chaleur', `${pts.length} appel${pts.length > 1 ? 's' : ''} géolocalisé${pts.length > 1 ? 's' : ''} sur ${HT.days} jour${HT.days > 1 ? 's' : ''}`, [], []);
        const seg = segBar((meta.heatPeriods || [1, 7, 30, 90]).map((d) => [d, d === 1 ? '24 h' : `${d} j`]), HT.days, (v) => { HT.days = Number(v); run(htLoad); });
        let body;
        if (!pts.length) body = h('div', { class: 'muted-center' }, 'Aucun appel géolocalisé sur la période. Les appels créés avec « ma position » alimentent la carte.');
        else {
            const xs = pts.map((p) => p[0]), ys = pts.map((p) => p[1]);
            const w = Math.max(1800, (Math.max(...xs) - Math.min(...xs)) * 1.4, (Math.max(...ys) - Math.min(...ys)) * 1.4 / 0.46), cx = (Math.max(...xs) + Math.min(...xs)) / 2, cy = -(Math.max(...ys) + Math.min(...ys)) / 2, vh = w * 0.46;
            const svg = sv('svg', { viewBox: `${cx - w / 2} ${cy - vh / 2} ${w} ${vh}`, class: 'ci-map rg-heat', preserveAspectRatio: 'xMidYMid slice' });
            svg.append(sv('rect', { x: cx - w * 3, y: cy - w * 3, width: w * 6, height: w * 6, fill: '#fff' }), mapTiles(G, cx, cy, w, vh));
            const g = sv('g', { class: 'rg-blobs' });
            pts.forEach((p) => g.append(sv('circle', { cx: p[0], cy: -p[1], r: w / 34, fill: p[2] === 1 ? '#e11d48' : '#f97316', 'fill-opacity': 0.22 })));
            svg.append(g);
            body = svg;
        }
        $('#jscroll').replaceChildren(h('div', { class: 'djs' }, K().card('Interventions par zone', 'chart', h('div', {}, h('div', { class: 'fi-acts' }, seg), body))));
        K().setShowWs(true);
    }
    Justice.registerModule('heat', { async enter() {
        await rgMeta(true);
        sideBox().replaceChildren(h('div', { class: 'side-title' }, h('div', { class: 'side-h' }, 'Carte de chaleur'), h('div', { class: 'side-sub' }, 'Où votre service intervient le plus')));
        await htLoad();
    } });

    return {};
})();

const Attach = (() => {
    const K = () => Justice.kit;
    const openLink = (url) => {
        try { if (typeof window.invokeNative === 'function') { window.invokeNative('openUrl', url); return; } } catch (e) { }
        window.open(url, '_blank', 'noopener,noreferrer');
    };
    const viewer = (a) => dialog((finish) => ({
        title: a.label, sub: `${a.author} · ${K().dtFR(a.at)}`, icon: a.type === 'image' ? 'camera' : 'link', wide: true,
        body: a.type === 'image'
            ? h('div', { class: 'att-view' }, h('img', { src: a.url, alt: a.label, referrerpolicy: 'no-referrer', onerror: (e) => { e.target.replaceWith(h('div', { class: 'muted-note' }, "L'image n'a pas pu être chargée. Ouvrez le lien d'origine.")); } }))
            : h('div', { class: 'muted-note' }, a.url),
        foot: [button('Ouvrir le lien', 'ghost', () => openLink(a.url)), button('Fermer', 'primary', () => finish(true))],
    }));
    function tile(a, reload) {
        const thumb = a.type === 'image'
            ? h('img', { src: a.url, alt: '', loading: 'lazy', referrerpolicy: 'no-referrer', onerror: (e) => { e.target.replaceWith(h('span', { class: 'att-ic' }, icon('camera'))); } })
            : h('span', { class: 'att-ic' }, icon('link'));
        return h('div', { class: 'att-tile' },
            h('button', { type: 'button', class: 'att-th', title: a.type === 'image' ? 'Agrandir' : 'Ouvrir le lien', onclick: () => (a.type === 'image' ? viewer(a) : openLink(a.url)) }, thumb),
            h('div', { class: 'att-m' }, h('b', { title: a.label }, a.label), h('small', {}, `${a.author} · ${K().dateFR(a.at).slice(0, 5)}`)),
            a.canDelete ? h('button', { type: 'button', class: 'att-x', title: 'Retirer cette pièce', onclick: async () => {
                if (!(await confirmDialog('Retirer la pièce jointe', `« ${a.label} » sera retirée de cet élément.`, 'Retirer', true))) return;
                const r = await api('t_attDel', { id: a.id }); if (!r.error) { toast('Pièce retirée.', 'success'); reload(); }
            } }, icon('x')) : null);
    }
    function view(kind, id, onCount) {
        const box = h('div', { class: 'att' }, h('div', { class: 'muted-note' }, 'Chargement…'));
        let busy = false;
        const reload = async () => {
            const r = await api('t_attList', { kind, id });
            if (r.error) { box.replaceChildren(h('div', { class: 'muted-note' }, r.error)); return; }
            if (r.disabled) { box.replaceChildren(h('div', { class: 'muted-note' }, 'Les pièces jointes sont désactivées sur ce serveur.')); return; }
            if (onCount) onCount(r.list.length);
            const add = r.canWrite ? h('button', { type: 'button', class: 'att-add', onclick: async () => {
                if (busy) return;
                if (r.list.length >= r.max) { toast(`Maximum ${r.max} pièces jointes atteint.`, 'error'); return; }
                busy = true;
                try {
                    const v = await K().formDialog({ title: 'Ajouter une pièce jointe', sub: (r.hosts && r.hosts.length) ? `Domaines acceptés : ${r.hosts.join(', ')}` : 'Photo (lien d\'image) ou lien https://', icon: 'camera', okLabel: 'Joindre', okIcon: 'check',
                        fields: [{ key: 'url', label: 'Lien', placeholder: 'https://…', max: 500, span: 6 }, { key: 'label', label: 'Intitulé', placeholder: 'ex. Photo du véhicule, capture caméra, constat…', max: 120, span: 6 }] });
                    if (v) { const x = await api('t_attAdd', { kind, id, url: v.url, label: v.label }); if (!x.error) { toast('Pièce jointe ajoutée.', 'success'); await reload(); } }
                } finally { busy = false; }
            } }, icon('plus'), 'Ajouter une pièce') : null;
            box.replaceChildren(r.list.length ? h('div', { class: 'att-grid' }, r.list.map((a) => tile(a, reload))) : h('div', { class: 'muted-note' }, r.canWrite ? 'Aucune pièce jointe. Ajoutez une photo ou un lien.' : 'Aucune pièce jointe.'), add);
        };
        reload();
        return box;
    }
    function card(kind, id) {
        const title = h('span', {}, 'Pièces jointes');
        return K().card(title, 'camera', view(kind, id, (n) => { title.textContent = n ? `Pièces jointes (${n})` : 'Pièces jointes'; }));
    }
    function open(kind, id, label) {
        return dialog((finish) => ({ title: 'Pièces jointes', sub: label, icon: 'camera', wide: true, body: view(kind, id), foot: [button('Fermer', 'primary', () => finish(true))] }));
    }
    return { view, card, open };
})();

const TabletteMock = (() => {
    const now = () => Math.floor(Date.now() / 1000);
    const H = 3600, D = 86400;
    const fail = (e) => ({ error: e });
    const FAKE = 'data:image/svg+xml;utf8,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="200" height="70"><path d="M8 48c14-34 22-38 26-26s-8 30 6 24 14-24 26-22-4 22 10 18 22-14 34-12-8 16 6 14 24-10 40-4" fill="none" stroke="#1c3d91" stroke-width="2.2" stroke-linecap="round"/></svg>');
    let me = { name: 'Agent', id: 'u', org: null, boss: false, role: 'opj', grade: 0, label: '' };
    const cardTone = { police: 'pn', gn: 'gn', gendarmerie: 'gn', municipale: 'pm' };

    const pl = [
        { id: 1, number: 'PL-26-0001', kind: 'plainte', status: 'traitement', org: 'police', plaignant: { civilite: 'Mme', nom: 'Delacroix', prenom: 'Inès', naissance: '04/03/1995', lieu_naissance: 'Lyon', nationalite: 'française', adresse: '88 boulevard Voltaire, 75011 Paris', telephone: '06 23 51 86 14' }, mec: 'Individu non identifié', infraction: 'Vol avec violence', lieu: 'Avenue des Champs-Élysées', faitsAt: now() - 30 * H, faits: "Le plaignant déclare avoir été abordé par deux individus qui lui ont arraché son sac à main après l'avoir poussé au sol.", assignee: 'Arnaud RYCKEWAERT', dossierId: null, author: 'Arnaud RYCKEWAERT', createdAt: now() - 28 * H, updatedAt: now() - 20 * H, sigs: { plaignant: { data: FAKE, at: now() - 28 * H, name: 'Inès DELACROIX' }, officer: { data: FAKE, at: now() - 27 * H, name: 'Arnaud RYCKEWAERT' } }, events: [{ text: 'En traitement', author: 'Arnaud RYCKEWAERT', at: now() - 20 * H }, { text: 'Enregistrée par Arnaud RYCKEWAERT (PN).', author: 'Arnaud RYCKEWAERT', at: now() - 28 * H }] },
        { id: 2, number: 'PL-26-0002', kind: 'main_courante', status: 'enregistree', org: 'gn', plaignant: { civilite: 'M.', nom: 'Perumal', prenom: 'Bala', naissance: '12/09/1988', nationalite: 'française', adresse: '14 rue de Rivoli, 75004 Paris', telephone: '06 11 22 33 44' }, mec: '', infraction: 'Trouble du voisinage', lieu: 'Rue de Rivoli', faitsAt: now() - 65 * H, faits: 'Nuisances sonores répétées signalées chaque soir après 23 h.', assignee: '', dossierId: null, author: 'Lucas MARTIN', createdAt: now() - 60 * H, updatedAt: now() - 4 * H, sigs: {}, events: [{ text: 'Enregistrée par Lucas MARTIN (GN).', author: 'Lucas MARTIN', at: now() - 4 * H }] },
    ];
    const rp = [
        { id: 1, number: 'RI-26-0001', status: 'clos', org: 'police', nature: 'Accident de la circulation', lieu: 'Boulevard Haussmann', startedAt: now() - 50 * H, endedAt: now() - 48 * H, moyens: 'PN-12 (Peugeot 5008), PN-14', suites: 'Procès-verbal dressé', pvNumber: 'PN-26-00023', author: 'Arnaud RYCKEWAERT', authorGrade: 'Brigadier-Chef', createdAt: now() - 48 * H, updatedAt: now() - 48 * H, agents: [{ name: 'Arnaud RYCKEWAERT', grade: 'Brigadier-Chef', unit: 'PN-12' }], personnes: [{ role: 'victime', name: 'Karim BENALI', note: 'Blessé léger' }, { role: 'mis_en_cause', name: 'Sofiane KHELIFI', note: 'Alcoolémie positive' }], deroulement: "Appelés pour un accident à l'intersection. Deux véhicules impliqués, un blessé léger pris en charge par les secours. Test d'alcoolémie positif sur le conducteur du second véhicule.", signature: { data: FAKE, name: 'Arnaud RYCKEWAERT', at: now() - 48 * H }, authorId: 'me', events: [{ text: 'Rapport signé et clos.', author: 'Arnaud RYCKEWAERT', at: now() - 48 * H }] },
        { id: 2, number: 'RI-26-0002', status: 'brouillon', org: 'police', nature: 'Rixe / bagarre', lieu: 'Place de la République', startedAt: now() - 3 * H, endedAt: null, moyens: 'PN-12', suites: '', pvNumber: '', author: 'Arnaud RYCKEWAERT', authorGrade: 'Brigadier-Chef', createdAt: now() - 2 * H, updatedAt: now() - 2 * H, agents: [{ name: 'Arnaud RYCKEWAERT', grade: 'Brigadier-Chef', unit: 'PN-12' }], personnes: [], deroulement: '', signature: null, authorId: 'me', events: [{ text: 'Brouillon créé.', author: 'Arnaud RYCKEWAERT', at: now() - 2 * H }] },
    ];
    const LIC = [['drive', 'Permis B (voiture)'], ['drive_bike', 'Permis A (moto)'], ['drive_truck', 'Permis C (poids lourd)']];
    const people = [
        { ref: 'p1', person: { nom: 'Moretti', prenom: 'Lucas', naissance: '21/06/1992' }, points: 9, lic: { drive: true, drive_bike: true, drive_truck: false }, history: [{ id: 1, kind: 'points', license: '', delta: -3, motif: 'Excès de vitesse', pvNumber: 'PN-26-00020', author: 'Arnaud RYCKEWAERT', org: 'police', at: now() - 6 * D }] },
        { ref: 'p2', person: { nom: 'Khelifi', prenom: 'Sofiane', naissance: '02/11/1990' }, points: 2, lic: { drive: false, drive_bike: false, drive_truck: false }, history: [{ id: 2, kind: 'suspension', license: 'drive', delta: 0, untilAt: now() + 60 * D, closed: false, motif: "Conduite sous l'emprise de l'alcool", pvNumber: 'PN-26-00022', author: 'Julie ROUX', org: 'municipale', at: now() - 2 * D }, { id: 3, kind: 'points', license: '', delta: -6, motif: "Conduite sous l'emprise de l'alcool", pvNumber: 'PN-26-00022', author: 'Julie ROUX', org: 'municipale', at: now() - 2 * D }] },
        { ref: 'p3', person: { nom: 'Benali', prenom: 'Karim', naissance: '14/02/1996' }, points: 12, lic: { drive: true, drive_bike: false, drive_truck: false }, history: [] },
    ];
    let seq = { pl: 3, rp: 3, pm: 10 };
    const view = (x) => ({ ref: x.ref, person: x.person, points: x.points, licenses: LIC.map(([key, label]) => ({ key, label, valid: !!x.lic[key] })), history: [...x.history].sort((a, b) => b.at - a.at).map((e) => ({ ...e, licenseLabel: (LIC.find((l) => l[0] === e.license) || [])[1] || '' })) });
    const num = (p, n) => `${p}-${String(new Date().getFullYear()).slice(2)}-${String(n).padStart(4, '0')}`;
    const sigOf = (data) => ({ data, at: now(), name: me.name });
    const light = (x) => { const { sigs, events, faits, ...o } = x; return o; };

    const NT = { opj: ['parquet', 'siege', 'avocat', 'greffe'], parquet: ['opj', 'siege', 'avocat', 'greffe'], siege: ['parquet', 'opj', 'avocat', 'greffe'], greffier: ['parquet', 'siege', 'opj'], avocat: ['parquet', 'siege', 'opj', 'greffe'] };
    const NL = { parquet: 'Parquet', siege: 'Siège', opj: 'Service enquêteur', avocat: 'Défense', greffe: 'Greffe' };
    const NR = [['info', 'Information'], ['elements', 'Éléments nouveaux'], ['gav_fin', 'Fin de garde à vue imminente'], ['prolong', 'Demande de prolongation'], ['presenter', 'Personne à présenter'], ['audience', 'Audience / convocation'], ['communication', 'Demande de communication du dossier'], ['urgence', 'Urgence']];
    const notifyConf = (u) => ({ targets: (NT[u.role || 'opj'] || []).map((k) => ({ key: k, label: NL[k] })), reasons: NR.map(([key, label]) => ({ key, label })) });
    function init(u, member, justice) {
        me = u;
        rgSeed();
        const grade = u.grade || 0;
        const org = u.org || '';
        const card = { service: u.role === 'avocat' ? 'Barreau de Paris' : ({ police: 'Police nationale', gn: 'Gendarmerie nationale', gendarmerie: 'Gendarmerie nationale', municipale: 'Police municipale' }[org] || 'Ministère de la Justice'), title: { police: 'Police nationale', gn: 'Gendarmerie nationale', gendarmerie: 'Gendarmerie nationale', municipale: 'Police municipale' }[org] || (u.role === 'avocat' ? 'Barreau de Paris' : 'Ministère de la Justice'), sub: 'Carte professionnelle', tone: cardTone[org] || (u.role === 'avocat' ? 'barreau' : 'mj'), idLabel: u.role === 'avocat' ? 'N° de toque' : null, matricule: `${u.role === 'avocat' ? 'T' : (org || 'MJ').slice(0, 2).toUpperCase()}-${String(204117 + (u.name || '').length * 37).padStart(6, '0')}`, grade: u.label, name: u.name, canAdmin: !!(u.boss || u.chief), cardNo: '48215590', login: 'agent.demo' };
        const mag = ['parquet', 'siege'].includes(u.role);
        return {
            card, account: { ...acc }, profile: acc.profile,
            tab: { sivFlag: member, sivLift: (member && (u.boss || grade >= 1)) || mag, sivImpound: member, sivRelease: (member && (u.boss || grade >= 2)) || mag, sivInsurance: member, sivFine: member, plainteWrite: member, rapportWrite: member, points: member || justice, retention: member || justice, suspend: (member && (u.boss || grade >= 2)) || mag, restore: (member && (u.boss || grade >= 4)) || mag },
            conf: { tablette: {
                plainteKinds: [{ key: 'plainte', label: 'Plainte' }, { key: 'main_courante', label: 'Main courante' }, { key: 'signalement', label: 'Signalement' }],
                infractions: ['Vol simple', 'Vol avec violence', 'Cambriolage', 'Dégradations', 'Violences volontaires', 'Menaces', 'Escroquerie', 'Trouble du voisinage', 'Autre'],
                natures: ['Accident de la circulation', 'Violences', 'Cambriolage / vol', 'Contrôle routier', 'Rixe / bagarre', 'Assistance à personne', 'Autre'],
                suites: ['Aucune suite', 'Procès-verbal dressé', 'Plainte enregistrée', 'Personne interpellée', 'Transmis au parquet'],
                licenses: LIC.map(([key, label]) => ({ key, label })), motifs: ['Excès de vitesse', "Conduite sous l'emprise de l'alcool", 'Refus d\'obtempérer', 'Feu rouge non respecté', 'Autre'],
                startPoints: 12, maxPoints: 6, retentionHours: 72, maxMonths: 36,
                sivKinds: KINDS, sivImpoundMotifs: ['Stationnement gênant', "Défaut d'assurance", 'Véhicule volé retrouvé', 'Saisie judiciaire', 'Délit de fuite', 'Véhicule abandonné', 'Autre'],
                sivFineMotifs: ['Excès de vitesse', 'Stationnement interdit', "Défaut d'assurance", 'Feu rouge / stop non respecté', 'Défaut de contrôle technique', 'Autre'],
                sivInsurers: ['AXA', 'MAIF', 'Groupama', 'Allianz', 'MMA', 'Autre'], cabinetModes: ['Forfait', 'Taux horaire', 'Aide juridictionnelle', 'Pro bono'],
                notify: notifyConf(u), minPassword: 6,
            } },
        };
    }

    const ciS = { me: null, tick: 0, units: [
        { id: 'u1', callsign: 'ALPHA-11', name: 'Jean DUPONT', gradeLabel: 'Maréchal des logis-chef', status: 'route', mission: 'Patrouille secteur nord', vehicle: 'Renault Trafic', sector: 'Secteur nord', kind: 'Patrouille', crew: [{ id: 'c1', name: 'Paul ROY', gradeLabel: 'Gendarme' }], callId: 1, x: -50, y: -1000, since: now() - 12 * 60 },
        { id: 'u2', callsign: 'BRAVO-07', name: 'Marie MARTIN', gradeLabel: 'Gendarme adjoint', status: 'dispo', mission: '', callId: null, x: 420, y: -1300, since: now() - 40 * 60 },
        { id: 'u3', callsign: 'CHARLIE-02', name: 'Lucas PETIT', gradeLabel: 'Gendarme', status: 'place', mission: 'Contrôle routier', callId: null, x: -1100, y: -1750, since: now() - 7 * 60 },
        { id: 'u4', callsign: 'DELTA-05', name: 'Nora BENALI', gradeLabel: 'Maréchal des logis', status: 'pause', mission: 'Pause repas', callId: null, x: 900, y: -600, since: now() - 20 * 60 },
    ], calls: [
        { id: 1, prio: 1, title: 'Violences conjugales en cours', address: '14 rue de Rivoli', note: 'Voisin à l\'origine de l\'appel', x: -30, y: -1010, status: 'open', units: ['ALPHA-11'], by: 'Standard', at: now() - 14 * 60 },
        { id: 2, prio: 3, title: 'Nuisances sonores', address: 'Place de la République', note: '', x: 1100, y: -300, status: 'open', units: [], by: 'Standard', at: now() - 50 * 60 },
    ], hist: [{ id: 0, title: 'Vol à l\'étalage', prio: 2, result: 'Interpellation', by: 'Jean DUPONT', at: now() - 3 * H }], seq: 2 };
    const ciMe = () => (ciS.me ? { id: ciS.me.joined || 'me', callsign: ciS.me.callsign, name: ciS.me.joined ? ciS.me.leaderName : me.name, gradeLabel: ciS.me.joined ? ciS.me.leaderGrade : (me.label || 'Agent'), status: ciS.me.status, mission: ciS.me.mission, callId: ciS.me.callId, x: 200, y: -800, since: ciS.me.since, self: true, leader: !ciS.me.joined, vehicle: ciS.me.vehicle || '', plate: ciS.me.plate || '', sector: ciS.me.sector || '', kind: ciS.me.kind || '', crew: ciS.me.joined ? [{ id: 'me', name: me.name, gradeLabel: me.label || 'Agent', self: true }] : (ciS.me.crew || []) } : null);
    const ciUnits = () => [...ciS.units.map((u) => ({ ...u, x: u.x + Math.sin(ciS.tick + u.x) * 60, y: u.y + Math.cos(ciS.tick + u.y) * 60 })), ...(ciS.me ? [ciMe()] : [])].filter((u, i, a) => !(ciS.me && ciS.me.joined && u.id === ciS.me.joined && a.some((x, j) => j !== i && x.id === u.id && x.self) && !u.self));
    const ciCallsOut = () => ciS.calls.map((c) => ({ ...c, units: [...c.units] }));
    const ciOpShort = () => (me.org === 'police' ? 'TN' : me.org === 'gendarmerie' ? 'CORG' : me.org === 'municipale' ? 'CSU' : 'CO');
    const ciSeatS = { holder: { name: 'Jean DUPONT', grade: 3, gradeLabel: 'Maréchal des logis-chef', since: now() - 55 * 60, self: false }, req: null, out: null };
    const ciSeatView = () => {
        const g = me.grade || 0, boss = !!me.boss, hd = ciSeatS.holder, q = ciSeatS.req, holder = !!(hd && hd.self), rank = boss || g >= 4;
        if (q && !q.mine && Date.now() / 1000 - q.at > 5 && !ciSeatS.sim) { ciSeatS.sim = 1; }
        const o = { enabled: true, short: ciOpShort(), title: 'Régulation du centre', minGrade: 0, overrideGrade: 4, eligible: true };
        if (hd) o.holder = { ...hd };
        o.canTake = !hd && o.eligible; o.canOverride = !!hd && !holder && rank && (boss || g > hd.grade);
        o.canRequest = !!hd && !holder && o.eligible && !o.canOverride && (!q || q.mine); o.canRelease = !!hd && (holder || rank);
        if (q) { o.request = { name: q.name, gradeLabel: q.gradeLabel, at: q.at, ttl: Math.max(0, 120 - (Date.now() / 1000 - q.at)), mine: !!q.mine }; o.canAnswer = !q.mine && (holder || rank); }
        if (ciSeatS.out) { o.outcome = ciSeatS.out; ciSeatS.out = null; }
        o.handover = ciSeatS.handover || null;
        return o;
    };
    const ciHandlers = {
        t_cicSeatTake() { const g = me.grade || 0; ciSeatS.holder = { name: me.name, grade: g, gradeLabel: me.label || 'Agent', since: now(), self: true }; ciSeatS.req = null; return { ok: true }; },
        t_cicSeatRequest() { ciSeatS.req = { name: me.name, gradeLabel: me.label || 'Agent', at: now(), mine: true }; setTimeout(() => { if (ciSeatS.req && ciSeatS.req.mine) { ciSeatS.out = { accepted: true, by: ciSeatS.holder.name, at: now() }; ciSeatS.holder = { name: me.name, grade: me.grade || 0, gradeLabel: me.label || 'Agent', since: now(), self: true }; ciSeatS.req = null; } }, 6000); return { ok: true }; },
        t_cicSeatCancel() { ciSeatS.req = null; return { ok: true }; },
        t_cicSeatAnswer(p) { const q = ciSeatS.req; if (!q) return fail("Cette demande n'existe plus."); if (p.accept) ciSeatS.holder = { name: q.name, grade: 3, gradeLabel: q.gradeLabel, since: now(), self: false }; ciSeatS.req = null; return { ok: true }; },
        t_cicSeatRelease() { ciSeatS.holder = null; ciSeatS.req = null; return { ok: true }; },
        t_cicState() { ciS.tick += 0.4; if (!ciS.simPanic && ciS.tick > 0.5) { ciS.simPanic = 1; ciS.panics = (ciS.panics || []).concat([{ id: 'sim', callsign: 'CSU-2', name: 'Karim BENSAÏD', org: 'municipale', orgLabel: 'PM', at: now() }]); } return { dispo: anStatus, panics: ciS.panics || [], seat: ciSeatView(), canCreate: true, selfAssign: true, refresh: 5, patrol: { kinds: ['Patrouille', 'Contrôle routier', 'Intervention', 'Îlotage', 'Surveillance', 'Police-secours', 'Autre'], maxCrew: 4 }, units: ciUnits(), calls: ciCallsOut(), me: ciMe(), command: !!(me.boss || (me.grade || 0) >= 2), history: ciS.hist, radio: { label: 'Réseau tactique', freq: '101.5' }, map: { x: -5875, y: 8853, size: 13333 }, now: now() }; },
        t_cicJoin(p) { const cs = String(p.callsign || '').trim().toUpperCase(); if (cs.length < 2) return fail('Indiquez un indicatif (2 caractères minimum).'); if (String(p.kind || '').trim().length < 2) return fail('Indiquez le type de patrouille.'); if (String(p.vehicle || '').trim().length < 2) return fail('Indiquez le véhicule de la patrouille.'); if (String(p.sector || '').trim().length < 2) return fail('Indiquez le secteur de patrouille.'); if (ciS.units.some((u) => u.callsign === cs)) return fail('Cet indicatif est déjà utilisé par une autre unité.'); ciS.me = { callsign: cs, status: 'dispo', mission: '', callId: null, since: now(), vehicle: String(p.vehicle || ''), plate: String(p.plate || '').toUpperCase(), sector: p.sector || '', kind: p.kind || '', crew: [] }; return { ok: true }; },
        t_cicCrewJoin(p) { const u = ciS.units.find((x) => x.id === p.unit); if (!u) return fail('Patrouille introuvable.'); ciS.me = { callsign: u.callsign, status: u.status, mission: u.mission, callId: u.callId, since: u.since, joined: u.id, leaderName: u.name, leaderGrade: u.gradeLabel, vehicle: u.vehicle || '', plate: u.plate || '', sector: u.sector || '', kind: u.kind || '' }; return { ok: true }; },
        t_cicCrewKick(p) { if (ciS.me) ciS.me.crew = (ciS.me.crew || []).filter((m) => m.id !== p.id); return { ok: true }; },
        t_cicLeave() { ciS.calls.forEach((c) => { c.units = c.units.filter((u) => !ciS.me || u !== ciS.me.callsign); }); ciS.me = null; return { ok: true }; },
        t_cicStatus(p) { if (!ciS.me) return fail("Vous n'êtes pas en service dans une unité."); if (p.status !== ciS.me.status) { ciS.me.status = p.status; ciS.me.since = now(); } if (p.mission !== undefined) ciS.me.mission = p.mission; if (p.status === 'dispo' && ciS.me.callId) { const c = ciS.calls.find((x) => x.id === ciS.me.callId); if (c) c.units = c.units.filter((u) => u !== ciS.me.callsign); ciS.me.callId = null; } return { ok: true }; },
        t_cicCall(p) { if (!p.title || p.title.length < 3) return fail("Indiquez la nature de l'appel."); ciS.calls.push({ id: ++ciS.seq, prio: p.prio || 2, title: p.title, address: p.address || '', note: p.note || '', x: p.here ? 200 : null, y: p.here ? -800 : null, status: 'open', units: [], by: me.name, at: now() }); return { ok: true }; },
        t_cicAssign(p) {
            const c = ciS.calls.find((x) => x.id === p.call); if (!c) return fail('Appel introuvable ou déjà clôturé.');
            const isMe = p.unit === 'me', u = isMe ? ciS.me : ciS.units.find((x) => x.id === p.unit); if (!u) return fail('Unité introuvable.');
            if (p.remove) { c.units = c.units.filter((n) => n !== u.callsign); if (u.callId === c.id) { u.callId = null; u.status = 'dispo'; } return { ok: true }; }
            if (!c.units.includes(u.callsign)) c.units.push(u.callsign); u.callId = c.id; u.status = 'route'; u.since = now(); return { ok: true };
        },
        t_cicClose(p) { const i = ciS.calls.findIndex((x) => x.id === p.id); if (i < 0) return fail('Appel introuvable.'); const c = ciS.calls.splice(i, 1)[0]; [...ciS.units, ciS.me].filter(Boolean).forEach((u) => { if (u.callId === c.id) { u.callId = null; u.status = 'dispo'; } }); ciS.hist.unshift({ id: c.id, title: c.title, prio: c.prio, result: p.result || '', by: me.name, at: now() }); return { ok: true }; },
        t_cicKick(p) { ciS.units = ciS.units.filter((u) => u.id !== p.id); return { ok: true }; },
    };

    const GR = ['Gendarme', 'Gendarme adjoint', 'Maréchal des logis', 'Maréchal des logis-chef', 'Adjudant', 'Major', 'Lieutenant', 'Capitaine'];
    const mk = (id, name, grade, extra = {}) => ({ id, name, grade, online: false, status: 'active', hasPassword: true, temp: false, resetAt: null, resetMsg: '', sessionOpen: false, lastLogin: now() - 2 * D, cardNo: String(10000000 + Math.floor(Math.random() * 89999999)), hist: [{ at: now() - 2 * D, method: 'Carte professionnelle', result: 'OK', detail: 'Carte' }], ...extra });
    const mb = [
        mk('m1', 'Jean DUPONT', 3, { online: true, sessionOpen: true, lastLogin: now() - 1 * H }),
        mk('m2', 'Marie MARTIN', 1, { resetAt: now() - 25 * 60, resetMsg: "J'ai oublié mon mot de passe", hist: [{ at: now() - 30 * 60, method: 'Identifiant / mot de passe', result: 'ÉCHEC', detail: 'Mot de passe erroné (2/5)' }, { at: now() - 3 * D, method: 'Carte professionnelle', result: 'OK', detail: 'Carte' }] }),
        mk('m3', 'Lucas PETIT', 0, { online: true }), mk('m4', 'Nora BENALI', 2, { status: 'suspended', suspendedReason: 'Enquête interne en cours' }), mk('m5', 'Thomas ROUX', 4, { temp: true }),
    ];
    const nb = [{ src: 12, name: 'Camille LAMBERT', job: 'Chômeur', distance: 2.4 }, { src: 31, name: 'Yanis MOREAU', job: 'Chômeur', distance: 5.1 }];
    const acc = { login: 'agent.demo', hasPassword: true, temp: false, passwordRequired: false, lastLogin: now() - 3 * H, pass: 'parislife' };
    const matOf = (id) => `${(me.org || 'MJ').slice(0, 2).toUpperCase()}-${String(200100 + id.charCodeAt(1) * 211 % 9000).padStart(6, '0')}`;
    const mview = (m) => ({ id: m.id, name: m.name, grade: m.grade, gradeLabel: GR[m.grade] || `Grade ${m.grade}`, salary: 600 + m.grade * 220, online: m.online, matricule: matOf(m.id), status: m.status, hasPassword: m.hasPassword, temp: m.temp, resetAt: m.resetAt, resetMsg: m.resetMsg, sessionOpen: m.sessionOpen, self: false });
    const aview = (m) => ({ login: m.name.toLowerCase().replace(/[^a-z ]/g, '').replace(' ', '.'), cardNo: m.cardNo, status: m.status, suspendedReason: m.suspendedReason || '', hasPassword: m.hasPassword, temp: m.temp, sessionOpen: m.sessionOpen, lastLogin: m.lastLogin, resetAt: m.resetAt, resetMsg: m.resetMsg });
    const mfind = (id) => mb.find((x) => x.id === id);
    const rhGuard = (m) => (!me.boss && m.grade >= (me.grade || 0) ? 'Vous ne pouvez pas agir sur un agent de grade supérieur ou égal au vôtre.' : null);
    const AN_STATUSES = [
        { key: 'dispo', label: 'Disponible', color: '#1b8a3a' },
        { key: 'occupe', label: 'Occupé(e)', color: '#b3590d' },
        { key: 'pause', label: 'En pause', color: '#6e6e6e' },
        { key: 'indispo', label: 'Indisponible', color: '#c62828' },
    ];
    let anStatus = 'dispo';
    const orgLabelOf = () => ({ police: 'Police nationale', gendarmerie: 'Gendarmerie', municipale: 'Police municipale' })[me.org] || 'Service';
    const rhHandlers = {
        t_accState: () => ({ ...acc }),
        t_accLogin(p) {
            if (p.method === 'password') {
                if (String(p.password) !== acc.pass) return fail('Identifiant ou mot de passe incorrect (1/5).');
                return { ok: true, mustChange: acc.temp, reason: acc.temp ? 'Votre mot de passe est provisoire : choisissez-en un nouveau.' : null };
            }
            return { ok: true, mustChange: false };
        },
        t_accSetPassword(p) { if (String(p.new || '').length < 6) return fail('Le mot de passe doit comporter au moins 6 caractères.'); if (acc.hasPassword && p.old !== acc.pass) return fail('Mot de passe actuel incorrect.'); acc.pass = p.new; acc.hasPassword = true; acc.temp = false; return { ok: true }; },
        t_accRequestReset() { return { ok: true }; },
        t_profileSave(p) { acc.profile = { ...p }; return { ok: true, profile: acc.profile }; },
        t_accSetup(p) { Object.assign(acc, { login: p.login, pass: p.new, hasPassword: true }); return { ok: true, login: p.login }; },
        t_accSetLogin(p) { if (p.password !== acc.pass) return fail('Mot de passe incorrect.'); acc.login = p.login; return { ok: true, login: p.login }; },
        t_accLogout() { return { ok: true }; },
        t_rhList: () => ({ list: [{ ...mview({ id: 'me', name: me.name, grade: me.grade || 6, online: true, status: 'active', hasPassword: true, temp: false, sessionOpen: true }), gradeLabel: me.label || 'Chef de service', self: true }, ...mb.map(mview)], requests: mb.filter((m) => m.resetAt).map((m) => ({ id: m.id, name: m.name, matricule: matOf(m.id), at: m.resetAt, msg: m.resetMsg })), jobLabel: me.label ? `Service ${me.org || ''}`.trim() : 'Service', me: { grade: me.grade || 6, boss: !!me.boss } }),
        t_annuaire: (p) => {
            const online = mb.filter((m) => m.online);
            const list = [
                { identifier: 'me', name: me.name, org: me.org, orgLabel: orgLabelOf(), grade: me.grade || 6, gradeLabel: me.label || 'Chef de service', phone: (acc.profile && acc.profile.phone) || '', self: true, status: anStatus },
                ...online.map((m) => ({ identifier: m.id, name: m.name, org: me.org, orgLabel: orgLabelOf(), grade: m.grade, gradeLabel: GR[m.grade] || `Grade ${m.grade}`, phone: m.id === 'm1' ? '06 11 22 33 44' : '', self: false, status: 'dispo' })),
            ];
            list.push({ identifier: 'gd', name: 'Julie MOREL', org: 'gendarmerie', orgLabel: 'Gendarmerie Nationale', grade: 2, gradeLabel: 'Adjudant', phone: '', self: false, status: 'dispo' },
                { identifier: 'pm', name: 'Karim SAIDI', org: 'municipale', orgLabel: 'Police Municipale', grade: 2, gradeLabel: 'Brigadier', phone: '', self: false, status: 'dispo' },
                { identifier: 'sp', name: 'Hugo LAMBERT', org: 'pompiers', orgLabel: 'Sapeurs-pompiers', grade: 2, gradeLabel: 'Sergent', phone: '', self: false, status: 'dispo' },
                { identifier: 'samu', name: 'Sarah COHEN', org: 'ambulance', orgLabel: 'SAMU / Ambulance', grade: 2, gradeLabel: 'Médecin', phone: '', self: false, status: 'dispo' },
                { identifier: 'ju', name: 'Paul VERNIER', org: 'justice', orgLabel: 'Justice', grade: 2, gradeLabel: 'Procureur', phone: '', self: false, status: 'dispo' },
                { identifier: 'av', name: 'Nadia BENALI', org: 'avocat', orgLabel: 'Avocats', grade: 2, gradeLabel: 'Avocate', phone: '', self: false, status: 'dispo' });
            const services = [['police', 'Police Nationale', 'Police'], ['gendarmerie', 'Gendarmerie Nationale', 'Gendarmerie'], ['municipale', 'Police Municipale', 'Municipale'], ['pompiers', 'Sapeurs-pompiers', 'Pompiers'], ['ambulance', 'SAMU / Ambulance', 'SAMU'], ['justice', 'Justice'], ['avocat', 'Avocats']].map(([key, label, tab]) => ({ key, label, tab }));
            return { list: p.service ? list.filter((x) => x.org === p.service) : list, services, status: anStatus, statuses: AN_STATUSES };
        },
        t_statusSet(p) { if (!AN_STATUSES.some((s) => s.key === p.status)) return fail('Statut invalide.'); anStatus = p.status; return { ok: true, status: anStatus }; },
        t_rhGrades(p) { const m = mfind(p.id); if (!m) return fail('Agent introuvable.'); const mg = me.grade || 6; return { grades: GR.map((l, i) => ({ grade: i, label: l, allowed: !!me.boss || i < mg })), current: m.grade, me: mg }; },
        t_rhPromote(p) { const m = mfind(p.id); if (!m) return fail('Agent introuvable.'); const g = rhGuard(m); if (g) return fail(g); const n = p.grade !== undefined ? Number(p.grade) : m.grade + (p.dir < 0 ? -1 : 1); if (n === m.grade) return fail("L'agent a déjà ce grade."); if (n < 0 || n >= GR.length) return fail("Ce grade n'existe pas."); if (!me.boss && n >= (me.grade || 6)) return fail('Vous ne pouvez pas attribuer un grade égal ou supérieur au vôtre.'); const up = n > m.grade; m.grade = n; m.hist.unshift({ at: now(), method: 'Ressources humaines', result: 'OK', detail: `${up ? 'Promotion' : 'Rétrogradation'} : ${GR[n]}` }); return { ok: true, grade: n, gradeLabel: GR[n] }; },
        t_rhFire(p) { const i = mb.findIndex((x) => x.id === p.id); if (i < 0) return fail('Agent introuvable.'); const g = rhGuard(mb[i]); if (g) return fail(g); if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif du licenciement.'); mb.splice(i, 1); return { ok: true }; },
        t_rhNearby: () => ({ list: nb.map((x) => ({ ...x })) }),
        t_rhHire(p) { const i = nb.findIndex((x) => x.src === p.target); if (i < 0) return fail('Ce joueur n\'est plus à proximité.'); if (!me.boss && p.grade >= (me.grade || 0)) return fail('Vous ne pouvez pas recruter à votre grade ou au-dessus.'); const x = nb.splice(i, 1)[0]; mb.push(mk('m' + (mb.length + 9), x.name.toUpperCase(), p.grade || 0, { online: true })); return { ok: true }; },
        t_rhSalaries(p) { const m = mfind(p.id); if (!m) return fail('Agent introuvable.'); const mg = me.grade || 6; return { grades: GR.map((l, i) => ({ grade: i, label: l, salary: 1200 + i * 450, editable: !!me.boss || i < mg })), current: m.grade, me: mg, can: true, max: 50000 }; },
        t_rhSetSalary(p) { return { ok: true, salary: Number(p.salary) }; },
        t_rhStats(p) { const m = mfind(p.id); if (!m) return fail('Agent introuvable.'); const v = mview(m); return { name: m.name, gradeLabel: v.gradeLabel, salary: v.salary, day: 2 * H + 1500, week: 9 * H, month: 31 * H + 900, total: 120 * H, count: 24, sessions: [0, 1, 2, 3].map((k) => ({ start: now() - (k * D + 5 * H), end: k ? now() - (k * D + 2 * H) : null, auto: false })) }; },
        t_rhAccount(p) { const m = mfind(p.id); if (!m) return fail('Agent introuvable.'); const v = mview(m); return { member: v, account: aview(m), history: m.hist.slice(0, 15), card: { service: 'Gendarmerie nationale', title: 'Gendarmerie nationale', sub: 'Carte professionnelle', tone: 'gn', matricule: v.matricule, grade: v.gradeLabel, name: m.name, cardNo: m.cardNo } }; },
        t_rhReset(p) { const m = mfind(p.id); const g = rhGuard(m); if (g) return fail(g); m.temp = true; m.hasPassword = true; m.resetAt = null; m.resetMsg = ''; m.hist.unshift({ at: now(), method: 'Ressources humaines', result: 'OK', detail: `Mot de passe réinitialisé par ${me.name}` }); return { code: 'K7M2XQ9P', account: aview(m) }; },
        t_rhSuspend(p) { const m = mfind(p.id); const g = rhGuard(m); if (g) return fail(g); if (p.suspend === false) { m.status = 'active'; m.suspendedReason = ''; } else { if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif de la suspension.'); m.status = 'suspended'; m.suspendedReason = p.motif; m.sessionOpen = false; } return { account: aview(m) }; },
        t_rhNewCard(p) { const m = mfind(p.id); const g = rhGuard(m); if (g) return fail(g); m.cardNo = String(10000000 + Math.floor(Math.random() * 89999999)); return { account: aview(m), cardNo: m.cardNo }; },
        t_rhCloseSession(p) { const m = mfind(p.id); const g = rhGuard(m); if (g) return fail(g); m.sessionOpen = false; m.online = false; return { account: aview(m) }; },
        t_rhDismissReset(p) { const m = mfind(p.id); m.resetAt = null; m.resetMsg = ''; return { ok: true }; },
    };

    const KINDS = [{ key: 'vol', label: 'Véhicule volé' }, { key: 'recherche', label: 'Véhicule recherché' }, { key: 'saisie', label: 'Saisie judiciaire' }, { key: 'fraude', label: 'Plaques falsifiées / fraude' }];
    const kindLbl = (k) => (KINDS.find((x) => x.key === k) || {}).label || k;
    const pk = (s) => String(s || '').toUpperCase().replace(/[^A-Z0-9]/g, '');
    const prettyPlate = (s) => { const k = pk(s); const m = k.match(/^([A-Z]{2})(\d{3})([A-Z]{2})$/); return m ? `${m[1]}-${m[2]}-${m[3]}` : String(s || '').toUpperCase().trim(); };
    const VEH = {
        AB123CD: { plate: 'AB-123-CD', modelName: 'Peugeot 308', owner: { nom: 'Moretti', prenom: 'Lucas', naissance: '21/06/1992' } },
        ZZ999ZZ: { plate: 'ZZ-999-ZZ', modelName: 'Renault Clio V', owner: { nom: 'Khelifi', prenom: 'Sofiane', naissance: '02/11/1990' } },
        FK412PM: { plate: 'FK-412-PM', modelName: 'BMW Série 3', owner: { nom: 'Benali', prenom: 'Karim', naissance: '14/02/1996' } },
        GH208LM: { plate: 'GH-208-LM', modelName: 'Citroën C3', owner: { nom: 'Delacroix', prenom: 'Inès', naissance: '04/03/1995' } },
    };
    const sflags = [{ id: 1, plateK: 'ZZ999ZZ', plate: 'ZZ-999-ZZ', kind: 'vol', motif: 'Vol du véhicule déclaré par le titulaire', pvNumber: 'PL-26-0001', status: 'active', by: 'Arnaud RYCKEWAERT', org: 'police', at: now() - 26 * H }];
    const spound = [{ id: 1, plateK: 'FK412PM', plate: 'FK-412-PM', motif: 'Stationnement gênant', lieu: 'Fourrière municipale de Paris', by: 'Agent PM', org: 'municipale', at: now() - 5 * H, releasedAt: null }];
    const sinsur = { AB123CD: { known: true, insurer: 'MAIF', policy: 'MAIF-884512', validUntil: now() + 120 * D, status: 'valide', setBy: 'Système', at: now() - 40 * D }, GH208LM: { known: true, insurer: 'AXA', policy: 'AXA-229011', validUntil: now() - 12 * D, status: 'valide', setBy: 'Système', at: now() - 380 * D } };
    const sfines = [{ id: 1, plateK: 'AB123CD', amount: 135, motif: 'Excès de vitesse', pvNumber: '', paid: false, by: 'Agent GN', org: 'gn', at: now() - 3 * D }];
    const slog = [{ plate: 'AB-123-CD', at: now() - 11 * H }, { plate: 'ZZ-999-ZZ', at: now() - 34 * H }];
    let sseq = { f: 2, p: 2, fi: 2 };
    function sivView(k, shown) {
        const v = VEH[k];
        const ins = sinsur[k] ? { ...sinsur[k] } : { known: false };
        if (ins.known && ins.status === 'valide' && ins.validUntil < now()) ins.status = 'expiree';
        const fines = sfines.filter((x) => x.plateK === k).sort((a, b) => b.id - a.id);
        return {
            fpr: v ? fprFor(v.owner) : [], plate: v ? v.plate : shown, plateK: k, registered: !!v, vehicle: v ? { model: 0, modelName: v.modelName } : null, owner: v ? { ...v.owner, ref: (people.find((pp) => pp.person.nom === v.owner.nom) || {}).ref } : null,
            flags: sflags.filter((x) => x.plateK === k && x.status === 'active').map((x) => ({ ...x, kindLabel: kindLbl(x.kind) })),
            flagHistory: sflags.filter((x) => x.plateK === k && x.status === 'lifted').map((x) => ({ ...x, kindLabel: kindLbl(x.kind) })),
            pound: spound.find((x) => x.plateK === k && !x.releasedAt) || null, poundHistory: spound.filter((x) => x.plateK === k && x.releasedAt),
            insurance: ins, fines, finesDue: fines.filter((x) => !x.paid).reduce((s, x) => s + x.amount, 0),
        };
    }
    const sivCounts = () => ({ fvv: sflags.filter((x) => x.status === 'active').length, pound: spound.filter((x) => !x.releasedAt).length });
    const sivAfter = (k, shown) => ({ view: sivView(k, shown), ...sivCounts() });
    const sivRecent = () => { const seen = new Set(); return slog.slice().sort((a, b) => b.at - a.at).filter((x) => (seen.has(x.plate) ? false : seen.add(x.plate))).slice(0, 8); };

    const cab = [{
        id: 1, number: 'CAB-26-0001', client: { nom: 'Perumal', prenom: 'Bala', naissance: '12/09/1988', telephone: '06 11 22 33 44' }, objet: 'Défense — vol avec violence', dossierNo: 'PROC-26-00112', status: 'ouvert',
        fee: { mode: 'Forfait', amount: 1500, description: 'Assistance en garde à vue et plaidoirie devant le tribunal correctionnel.', paid: false }, sigs: {},
        notes: [{ id: 2, kind: 'entretien', text: 'Premier entretien : le client conteste les violences, reconnaît sa présence sur les lieux. Demande de la vidéosurveillance à formuler.', lieu: 'Commissariat central', duration: 40, at: now() - 2 * D }, { id: 1, kind: 'note', text: 'Piste : témoin à décharge (voisin du 3e).', lieu: '', duration: 0, at: now() - 1 * D }],
        createdAt: now() - 3 * D, updatedAt: now() - 1 * D,
    }];
    let cseq = { f: 2, n: 3 };
    const cabLight = ({ fee, sigs, notes, ...o }) => o;
    const cabFull = (x) => JSON.parse(JSON.stringify({ ...x, notes: x.notes.slice().sort((a, b) => b.at - a.at) }));
    const cabMine = (p) => (me.role === 'avocat' ? cab.find((x) => x.id === p.id) : null);

    const t0 = (() => { const d = new Date(); d.setHours(0, 0, 0, 0); return Math.floor(d.getTime() / 1000); })();
    const FPR_KINDS = [{ key: 'mandat', label: 'Mandat de recherche', danger: 1 }, { key: 'evade', label: 'Évadé / en fuite', danger: 2 }, { key: 'disparu', label: 'Personne disparue', danger: 0 }, { key: 'fugue', label: 'Mineur fugueur', danger: 0 }, { key: 'interdit', label: 'Interdiction (territoire, contact…)', danger: 0 }, { key: 'surveil', label: 'À contrôler / surveillance', danger: 0 }];
    const FPR_DL = ['Aucune précaution particulière', 'Prudence : peut être armé ou violent', 'Dangereux : intervention renforcée'];
    const fprKind = (k) => (FPR_KINDS.find((x) => x.key === k) || {}).label || k;
    let fprSeq = 3;
    const fprS = [
        { id: 1, nom: 'KHELIFI', prenom: 'Sofiane', naissance: '02/11/1990', kind: 'mandat', kindLabel: fprKind('mandat'), motif: 'Mandat de recherche du parquet de Paris — vol aggravé, non-présentation à la convocation.', danger: 1, dangerLabel: FPR_DL[1], instructions: 'Interpeller avec équipage de deux agents minimum, prévenir le parquet.', dossier: 'D-26-0012', org: 'police', orgLabel: 'PN', by: 'Jean DUPONT', at: now() - 6 * D, expires: now() + 24 * D, status: 'actif' },
        { id: 2, nom: 'BENALI', prenom: 'Karim', naissance: '14/02/1996', kind: 'evade', kindLabel: fprKind('evade'), motif: "Évadé lors d'un transfert judiciaire. Susceptible d'être armé.", danger: 2, dangerLabel: FPR_DL[2], instructions: 'Ne pas intervenir seul. Demander des renforts et le GIGN/RAID.', dossier: '', org: 'gn', orgLabel: 'GN', by: 'Adj. Moreau', at: now() - 2 * D, expires: now() + 28 * D, status: 'actif' },
        { id: 3, nom: 'ROUX', prenom: 'Camille', naissance: '09/05/2009', kind: 'disparu', kindLabel: fprKind('disparu'), motif: 'Disparition inquiétante signalée par la famille, vue pour la dernière fois porte de Clichy.', danger: 0, dangerLabel: FPR_DL[0], instructions: 'Contacter la brigade des mineurs en cas de découverte.', dossier: '', org: 'municipale', orgLabel: 'PM', by: 'Agent Perrin', at: now() - 1 * D, expires: now() + 29 * D, status: 'actif' },
    ];
    const fprFor = (o) => (o ? fprS.filter((e) => e.status === 'actif' && e.nom.toLowerCase() === String(o.nom || '').toLowerCase() && e.prenom.toLowerCase() === String(o.prenom || '').toLowerCase()) : []);
    const TR_OPJ = ['Qualité : Officier de Police Judiciaire', 'Procédures : créer des dossiers, placer en garde à vue, consulter le casier, inscrire au casier, alerter le parquet', 'Rédiger des procès-verbaux', 'Inscrire au FPR', 'Voir les statistiques de service'];
    const TR_BASE = [{ key: 'conduite', label: "Conduite d'urgence", desc: 'Conduite en intervention et poursuite.', minGrade: 0, unlocks: [] }, { key: 'tir', label: 'Tir et armement', desc: 'Maniement des armes de service.', minGrade: 0, unlocks: [], days: 365 }];
    const TR_FPR = { key: 'fpr', label: 'Habilitation FPR', desc: 'Inscrire et lever des personnes recherchées.', minGrade: 1, unlocks: ['Inscrire au FPR'], validate: 3 };
    const TR_OPJF = { key: 'opj', label: 'Officier de Police Judiciaire', desc: 'Qualité OPJ : procédures, garde à vue, casier.', minGrade: 1, unlocks: TR_OPJ, validate: 4 };
    const trCatalogBase = () => (me.org === 'municipale' ? [
        { key: 'conduite', label: "Conduite d'urgence", desc: 'Conduite en intervention.', minGrade: 0, unlocks: [] }, { key: 'regulation', label: 'Régulation radio (CSU)', desc: 'Tenue du poste CSU.', minGrade: 0, unlocks: [] }, TR_FPR,
        { key: 'apj', label: 'Agent de Police Judiciaire', desc: 'Qualité APJ : rédaction de procédures.', minGrade: 1, unlocks: ['Qualité : Agent de Police Judiciaire', 'Procédures : créer des dossiers', 'Rédiger des procès-verbaux'], validate: 3 }]
        : me.org === 'gendarmerie' ? [...TR_BASE, { key: 'regulation', label: 'Régulation radio (CORG)', desc: 'Tenue du poste CORG et gestion des appels.', minGrade: 0, unlocks: [] }, TR_FPR, TR_OPJF,
            { key: 'inspection', label: 'Inspection générale (IGGN)', desc: "Accès aux enquêtes de l'inspection interne.", minGrade: 2, unlocks: ['Inspection interne'], validate: 5 }]
            : [...TR_BASE, { key: 'regulation', label: 'Régulation radio (TN)', desc: 'Tenue du poste TN et gestion des appels.', minGrade: 0, unlocks: [] }, TR_FPR, TR_OPJF,
                { key: 'inspection', label: 'Inspection générale (IGPN)', desc: "Accès aux enquêtes de l'inspection interne.", minGrade: 2, unlocks: ['Inspection interne'], validate: 5 }]);
    const trCatalog = () => [...trCatalogBase(), { key: 'habiliter', label: "Autorisation d'habiliter", desc: 'Accorder et retirer des habilitations aux agents du service.', minGrade: 2, unlocks: ['Accorder et retirer des habilitations'], validate: 5 },
        { key: 'enquete', label: 'Habilitation enquête', desc: "Actes d'enquête, auditions et ouverture de dossiers.", minGrade: 1, unlocks: ["Actes et dossiers d'enquête"], validate: 3 },
        { key: 'armes', label: 'Registre des armes', desc: 'Enregistrer, remettre et retirer les armes du registre.', minGrade: 0, unlocks: ['Registre des armes'], validate: 2 },
        { key: 'scelles', label: 'Garde des scellés', desc: 'Saisir, transférer et clôturer les scellés.', minGrade: 0, unlocks: ['Scellés'], validate: 2 }];
    const RGM_OPT = { pp: [['personne', 'Personne'], ['vehicule', 'Véhicule'], ['affaire', 'Affaire'], ['lieu', 'Lieu']], fi: [['A', 'A — Certaine'], ['B', 'B — Probable'], ['C', 'C — Possible'], ['D', 'D — À vérifier']] };
    const RGM_SITES = () => [{ key: 'cc', label: me.org === 'gendarmerie' ? 'Brigade territoriale' : me.org === 'municipale' ? 'Poste de police municipale' : 'Commissariat central', org: me.org, cells: ['C1', 'C2', 'C3', 'C4', 'C5', 'C6'] }];
    const RGM_ORGS = [['police', 'Police nationale'], ['gendarmerie', 'Gendarmerie nationale'], ['municipale', 'Police municipale']];
    const rgF = (key, label, span, o) => ({ key, label, type: 'text', span, ...o });
    const rgSel = (key, label, span, options, o) => ({ key, label, type: 'select', span, options, ...o });
    const RGM = { cellRights: [{ key: 'avocat', label: 'Avocat', limitMin: 30 }, { key: 'medecin', label: 'Médecin', limitMin: 180 }, { key: 'proche', label: 'Proche prévenu', limitMin: 60 }, { key: 'repas', label: 'Repas', limitMin: 360 }, { key: 'visite', label: 'Visite médicale', limitMin: 720 }], types: {} };
    const rgSt = (a, b, c, d) => [a, b, c, d];
    const rgDefs = () => {
        const cells = RGM_SITES().flatMap((s) => s.cells.map((c) => [`${s.key}:${c}`, `${s.label} — ${c}`])), sites = RGM_SITES().map((s) => [s.key, s.label]);
        const def = (label, plural, prefix, icon, sub, fields, statuses, o) => ({ label, plural, prefix, icon, sub, fields, statuses, start: statuses[0][0], canWrite: true, canManage: true, attach: true, title: o && o.title, ...o });
        return {
            cellule: def('Cellule', 'Cellules', 'CEL', 'lock', ['cell', 'motif'], [rgSel('cell', 'Cellule', 3, cells, { required: true }), rgF('nom', 'Nom', 3, { required: true }), rgF('prenom', 'Prénom', 3, { required: true }), rgF('motif', 'Motif du placement', 3, { required: true }), rgF('dossier', 'N° de procédure / GAV', 3), { key: 'obs', label: 'Observations', type: 'textarea', span: 6, rows: 3 }], [rgSt('actif', 'Placée', 'warn'), rgSt('libere', 'Libérée', 'ok', true), rgSt('transfere', 'Transférée', 'grey', true)], { rights: true, attach: false, title: '{nom} {prenom} — {cell}' }),
            transfert: def('Transfèrement', 'Transfèrements', 'TRF', 'send', ['from', 'to'], [rgF('nom', 'Nom du détenu', 3, { required: true }), rgF('prenom', 'Prénom', 3, { required: true }), rgSel('from', 'Site de départ', 3, sites, { required: true }), rgSel('to', "Site d'arrivée", 3, [...sites, ['tj', 'Tribunal judiciaire']], { required: true }), { key: 'depart', label: 'Départ prévu', type: 'datetime', span: 3, required: true }, rgF('equipage', 'Équipage / escorte', 3), rgF('motif', 'Motif', 6, { required: true }), { key: 'consignes', label: 'Consignes de sécurité', type: 'textarea', span: 6, rows: 3 }], [rgSt('demande', 'Demandé', 'info'), rgSt('valide', 'Validé', 'ok'), rgSt('en_cours', 'En cours', 'warn'), rgSt('termine', 'Terminé', 'grey', true), rgSt('refuse', 'Refusé', 'danger', true), rgSt('annule', 'Annulé', 'grey', true)], { title: '{nom} {prenom} — {from} → {to}' }),
            cj: def('Contrôle judiciaire', 'Contrôles judiciaires', 'CJ', 'calendar', ['obligations'], [rgF('nom', 'Nom', 3, { required: true }), rgF('prenom', 'Prénom', 3, { required: true }), rgF('dossier', 'N° de procédure', 3), rgF('juridiction', 'Juridiction', 3), { key: 'obligations', label: 'Obligations', type: 'textarea', span: 6, rows: 4, required: true }, rgF('lieu', 'Lieu de pointage', 3, { required: true }), { key: 'periode', label: 'Pointage tous les (jours)', type: 'number', span: 3, value: 7, min: 1, max: 90, required: true }], [rgSt('actif', 'En cours', 'ok'), rgSt('leve', 'Levé', 'grey', true), rgSt('revoque', 'Révoqué', 'danger', true)], { pointage: true, attach: false, title: '{nom} {prenom} — pointage {lieu}' }),
            arme: def('Arme', 'Registre des armes', 'ARM', 'shield', ['nature', 'titulaire_nom'], [rgSel('nature', 'Catégorie', 3, [['service', 'Arme de service'], ['civile', 'Arme civile déclarée']], { required: true }), rgSel('detention', 'Régime', 3, [['attribuee', 'Attribuée (service)'], ['detention', 'Détention déclarée'], ['port', 'Port autorisé']], { required: true }), rgF('type', "Type d'arme", 3, { required: true }), rgF('modele', 'Marque / modèle', 3, { required: true }), rgF('serie', 'Numéro de série', 3, { required: true }), rgSel('classe', 'Classement', 3, [['', '—'], ['A', 'Catégorie A'], ['B', 'Catégorie B'], ['C', 'Catégorie C'], ['D', 'Catégorie D']]), rgF('titulaire_nom', 'Titulaire — nom', 3, { required: true }), rgF('titulaire_prenom', 'Titulaire — prénom', 3, { required: true })], [rgSt('actif', 'Active', 'ok'), rgSt('perdue', 'Perdue', 'warn'), rgSt('volee', 'Volée', 'danger'), rgSt('saisie', 'Saisie', 'violet'), rgSt('restituee', 'Restituée', 'grey', true), rgSt('reformee', 'Réformée', 'grey', true)], { attach: false, title: '{type} {modele} n° {serie}' }),
            lien: def('Lien', "Liens d'enquête", 'LIE', 'link', ['note'], [rgF('a', 'Entité A', 4, { required: true }), rgSel('a_type', 'Type', 2, RGM_OPT.pp), rgSel('rel', 'Nature du lien', 6, [['complice', 'Complice'], ['famille', 'Famille'], ['associe', 'Associé'], ['proprietaire', 'Propriétaire'], ['suspect', 'Suspect dans'], ['temoin', 'Témoin dans'], ['frequente', 'Fréquente']], { required: true }), rgF('b', 'Entité B', 4, { required: true }), rgSel('b_type', 'Type', 2, RGM_OPT.pp), rgSel('fiab', 'Fiabilité', 6, RGM_OPT.fi), { key: 'note', label: 'Précisions', type: 'textarea', span: 6, rows: 3 }], [rgSt('actif', 'Actif', 'ok'), rgSt('infirme', 'Infirmé', 'grey', true)], { graph: true, attach: false, title: '{a} — {rel} — {b}' }),
            renseignement: def('Note de renseignement', 'Notes de renseignement', 'RNS', 'eye', ['source', 'fiab'], [rgF('sujet', 'Sujet', 6, { required: true }), rgSel('source', 'Source', 3, [['terrain', 'Observation terrain'], ['humaine', 'Source humaine'], ['fichier', 'Exploitation de fichier'], ['anonyme', 'Signalement anonyme']]), rgSel('fiab', 'Fiabilité', 3, RGM_OPT.fi), { key: 'contenu', label: 'Contenu', type: 'textarea', span: 6, rows: 6, required: true }, rgF('lie', 'Personnes / dossiers liés', 6)], [rgSt('actif', 'Exploitable', 'ok'), rgSt('archive', 'Archivée', 'grey', true)], { title: '{sujet}' }),
            requisition: def('Réquisition', 'Réquisitions', 'REQ', 'scale', ['dest', 'base'], [rgSel('dest', 'Service destinataire', 3, RGM_ORGS, { required: true }), { key: 'delai', label: 'Délai de réponse (heures)', type: 'number', span: 3, value: 48, min: 1, max: 720, required: true }, rgF('objet', 'Objet', 6, { required: true }), rgSel('base', 'Base légale', 3, [['Réquisition à personne qualifiée', 'Réquisition à personne qualifiée'], ['Réquisition à opérateur', 'Réquisition à opérateur'], ['Réquisition bancaire', 'Réquisition bancaire']]), rgF('dossier', 'N° de procédure', 3), { key: 'detail', label: 'Informations demandées', type: 'textarea', span: 6, rows: 5, required: true }], [rgSt('emise', 'Émise', 'info'), rgSt('repondue', 'Réponse reçue', 'ok', true), rgSt('refusee', 'Refusée', 'danger', true), rgSt('annulee', 'Annulée', 'grey', true)], { title: '{objet}' }),
            objet: def('Objet', 'Objets trouvés / perdus', 'OBJ', 'archive', ['sens', 'lieu'], [rgSel('sens', 'Nature', 3, [['trouve', 'Objet trouvé'], ['perdu', 'Objet perdu (déclaration)']], { required: true }), rgF('objet', 'Objet', 3, { required: true }), { key: 'desc', label: 'Description', type: 'textarea', span: 6, rows: 3 }, rgF('lieu', 'Lieu', 3), { key: 'date', label: 'Date et heure', type: 'datetime', span: 3 }, rgF('decl_nom', 'Déclarant — nom', 3), rgF('decl_prenom', 'Déclarant — prénom', 3), rgF('contact', 'Contact', 3), rgF('rangement', 'Rangement', 3)], [rgSt('enregistre', 'Enregistré', 'info'), rgSt('restitue', 'Restitué', 'ok', true), rgSt('transmis', 'Transmis', 'violet', true), rgSt('detruit', 'Détruit', 'grey', true)], { noteOnClose: true, title: '{objet}' }),
            constat: def("Constat d'accident", "Constats d'accident", 'CST', 'car', ['lieu', 'resp'], [{ section: 'Véhicule A' }, rgF('a_nom', 'Conducteur — nom', 3, { required: true }), rgF('a_prenom', 'Prénom', 3, { required: true }), rgF('a_plaque', 'Plaque', 2, { required: true }), rgF('a_assureur', 'Assureur', 2), rgF('a_contrat', 'N° de contrat', 2), { section: 'Véhicule B' }, rgF('b_nom', 'Conducteur — nom', 3, { required: true }), rgF('b_prenom', 'Prénom', 3, { required: true }), rgF('b_plaque', 'Plaque', 2, { required: true }), rgF('b_assureur', 'Assureur', 2), rgF('b_contrat', 'N° de contrat', 2), { section: 'Circonstances' }, rgF('lieu', "Lieu de l'accident", 3, { required: true }), { key: 'date', label: 'Date et heure', type: 'datetime', span: 3 }, rgSel('resp', 'Responsabilité', 3, [['indetermine', 'Indéterminée'], ['a', 'Véhicule A'], ['b', 'Véhicule B'], ['partage', 'Partagée']]), rgSel('blesses', 'Blessés', 3, [['non', 'Aucun'], ['legers', 'Blessés légers'], ['graves', 'Blessés graves']]), { key: 'circ', label: 'Description', type: 'textarea', span: 6, rows: 5, required: true }], [rgSt('brouillon', 'Brouillon', 'warn'), rgSt('valide', 'Validé', 'ok', true), rgSt('transmis', 'Transmis aux assurances', 'violet', true)], { insurance: true, title: '{a_plaque} / {b_plaque} — {lieu}' }),
            inspection: def('Enquête interne', 'Inspection interne', 'IG', 'eye-off', ['agent_service', 'origine'], [rgF('agent_nom', 'Agent concerné — nom', 3, { required: true }), rgF('agent_prenom', 'Prénom', 3, { required: true }), rgSel('agent_service', 'Service', 3, RGM_ORGS), rgSel('gravite', 'Gravité', 3, [['mineure', 'Mineure'], ['serieuse', 'Sérieuse'], ['grave', 'Grave']]), rgSel('origine', 'Origine', 3, [['plainte', 'Plainte citoyenne'], ['signalement', 'Signalement interne'], ['hierarchie', 'Saisine hiérarchique'], ['parquet', 'Saisine du parquet']]), rgF('plainte', 'N° de plainte liée', 3), { key: 'faits', label: 'Faits reprochés', type: 'textarea', span: 6, rows: 6, required: true }], [rgSt('ouverte', 'Ouverte', 'info'), rgSt('enquete', "En cours d'enquête", 'warn'), rgSt('transmise', 'Transmise au parquet', 'violet'), rgSt('classee', 'Classée sans suite', 'grey', true), rgSt('sanction', 'Sanction prononcée', 'danger', true)], { title: '{agent_nom} {agent_prenom} — {gravite}' }),
            scelle: def('Scellé', 'Scellés', 'SCE', 'archive', ['stockage', 'dossier'], [rgF('objet', 'Objet saisi', 3, { required: true }), rgF('qte', 'Quantité', 3), { key: 'desc', label: 'Description', type: 'textarea', span: 6, rows: 3 }, rgF('dossier', 'N° de procédure', 3, { required: true }), rgSel('nature', 'Nature', 3, [['preuve', 'Pièce à conviction'], ['stup', 'Stupéfiants'], ['arme', 'Arme'], ['numeraire', 'Numéraire'], ['document', 'Document'], ['autre', 'Autre']]), rgF('nom', 'Propriétaire ou mis en cause — nom', 3), rgF('prenom', 'Prénom', 3), rgF('lieu', 'Lieu de saisie', 3), { key: 'date', label: 'Date et heure de saisie', type: 'datetime', span: 3 }, rgSel('cadre', 'Cadre juridique', 3, [['flagrance', 'Flagrance'], ['preliminaire', 'Enquête préliminaire'], ['rogatoire', 'Commission rogatoire'], ['douane', 'Douane']]), rgSel('stockage', 'Lieu de conservation', 3, [['scelles', 'Salle des scellés'], ['coffre', 'Coffre-fort'], ['froid', 'Chambre froide'], ['labo', 'Laboratoire'], ['greffe', 'Greffe']], { required: true })], [rgSt('saisi', 'Saisi', 'info'), rgSt('depot', 'En dépôt', 'ok'), rgSt('expertise', 'En expertise', 'violet'), rgSt('greffe', 'Remis au greffe', 'grey', true), rgSt('restitue', 'Restitué', 'grey', true), rgSt('detruit', 'Détruit', 'grey', true)], { title: '{objet} — {dossier}', custody: true, noteOnClose: true }),
            mandat: def('Mandat', 'Mandats', 'MDT', 'gavel', ['nature', 'dossier'], [rgSel('nature', 'Nature du mandat', 6, [['perquisition', 'Mandat de perquisition'], ['amener', "Mandat d'amener"], ['arret', "Mandat d'arrêt"], ['recherche', 'Mandat de recherche'], ['depot', 'Mandat de dépôt'], ['comparution', 'Mandat de comparution']], { required: true }), rgF('nom', 'Personne visée — nom', 3, { required: true }), rgF('prenom', 'Prénom', 3, { required: true }), rgF('adresse', 'Lieu visé', 3), rgF('dossier', 'N° de procédure', 3), rgF('juridiction', 'Juridiction', 3), { key: 'echeance', label: "Valable jusqu'au", type: 'datetime', span: 3, required: true }, { key: 'motif', label: 'Motif et qualification', type: 'textarea', span: 6, rows: 4, required: true }, { key: 'instructions', label: "Instructions d'exécution", type: 'textarea', span: 6, rows: 3 }], [rgSt('delivre', 'Délivré', 'info'), rgSt('execution', "En cours d'exécution", 'warn'), rgSt('execute', 'Exécuté', 'ok', true), rgSt('expire', 'Expiré', 'grey', true), rgSt('annule', 'Annulé', 'grey', true)], { title: '{nature} — {nom} {prenom}', noteOnClose: true, canWrite: !me.org, canManage: !me.org }),
            note: def('Note de service', 'Notes de service', 'NDS', 'message', ['prio', 'ref'], [rgF('titre', 'Objet', 4, { required: true }), rgSel('prio', 'Priorité', 2, [['info', 'Information'], ['important', 'Important'], ['urgent', 'Urgent']], { required: true }), rgF('ref', 'Référence', 6), { key: 'contenu', label: 'Contenu', type: 'textarea', span: 6, rows: 8, required: true }], [rgSt('active', 'En vigueur', 'ok'), rgSt('archive', 'Archivée', 'grey', true)], { title: '{titre}', ack: true, canWrite: !!(me.org && (me.boss || me.chief || (me.grade || 0) >= 3)), canManage: !!(me.org && (me.boss || me.chief || (me.grade || 0) >= 3)) }),
        };
    };
    const rgClosed = (def, s) => !!(def.statuses.find((x) => x[0] === s) || [])[3];
    const rgTitle = (def, v) => def.title.replace(/\{(\w+)\}/g, (m, k) => { const f = def.fields.find((x) => x.key === k); const val = v[k]; if (val == null || val === '') return ''; return k === 'cell' ? String(val).split(':')[1] : f && f.type === 'select' ? ((f.options.find((o) => o[0] === val) || [])[1] || val) : val; }).replace(/\s+/g, ' ').trim();
    const rgMetaMock = () => { RGM.types = rgDefs(); return { types: JSON.parse(JSON.stringify(RGM.types)), sites: RGM_SITES(), cellRights: RGM.cellRights, orgs: RGM_ORGS, heatPeriods: [1, 7, 30, 90], org: me.org }; };
    let rgSeq = 100;
    const rgS = [];
    const rgSeed = () => {
        if (rgS.length) return; RGM.types = rgDefs(); const t = now(), mk = (type, d, st, ago, due) => { const def = RGM.types[type], id = ++rgSeq; rgS.push({ id, type, number: `${def.prefix}-26-${String(id).padStart(4, '0')}`, status: st || def.start, title: rgTitle(def, d), d, at: t - (ago || 3600), author: 'Lt Martin', due: due || null, ev: [{ id: ++rgSeq, kind: 'create', text: `${def.label} enregistré(e).`, author: 'Lt Martin', at: t - (ago || 3600) }] }); return rgS[rgS.length - 1]; };
        const R = (ago) => Object.fromEntries(RGM.cellRights.map((c) => [c.key, { state: 'attente', limit: t - ago + c.limitMin * 60 }]));
        const c1 = mk('cellule', { cell: 'cc:C1', nom: 'Khelifi', prenom: 'Sofiane', motif: 'Vol aggravé', dossier: 'D-26-0012', rights: R(2400) }, 'actif', 2400); c1.d.rights.proche = { state: 'fait', at: t - 1500, by: 'Lt Martin', limit: t + 1200 }; c1.due = t - 600;
        mk('cellule', { cell: 'cc:C3', nom: 'Moreau', prenom: 'Julien', motif: 'Violences conjugales', rights: R(300) }, 'actif', 300, t + 1500);
        mk('transfert', { nom: 'Khelifi', prenom: 'Sofiane', from: 'cc', to: 'tj', depart: t + 5400, equipage: 'Alpha 12 + Alpha 14', motif: 'Présentation au juge des libertés' }, 'valide', 900, t + 5400);
        mk('cj', { nom: 'Moreau', prenom: 'Julien', dossier: 'D-26-0009', juridiction: 'TJ Paris', obligations: 'Interdiction de contact avec la victime. Remise du passeport.', lieu: 'Commissariat central', periode: 7, _missed: 1, _lastPoint: t - 6 * 86400 }, 'actif', 20 * 86400, t + 86400);
        mk('arme', { nature: 'service', detention: 'attribuee', type: 'Pistolet', modele: 'SIG Sauer SP2022', serie: 'SP-448812', classe: 'B', titulaire_nom: 'Dupont', titulaire_prenom: 'Jean' }, 'actif', 90 * 86400);
        mk('arme', { nature: 'civile', detention: 'detention', type: 'Carabine', modele: 'Browning X-Bolt', serie: 'BR-90311', classe: 'C', titulaire_nom: 'Girard', titulaire_prenom: 'Paul' }, 'actif', 40 * 86400);
        [['Sofiane Khelifi', 'personne', 'Complice', 'Karim Benali', 'personne'], ['Karim Benali', 'personne', 'Propriétaire', 'AB-123-CD', 'vehicule'], ['AB-123-CD', 'vehicule', 'Suspect dans', 'D-26-0012', 'affaire'], ['Sofiane Khelifi', 'personne', 'Suspect dans', 'D-26-0012', 'affaire'], ['Karim Benali', 'personne', 'Fréquente', 'Bar Le Select', 'lieu'], ['Julien Moreau', 'personne', 'Associé', 'Karim Benali', 'personne']].forEach(([a, at, rel, b, bt]) => mk('lien', { a, a_type: at, rel: { Complice: 'complice', Propriétaire: 'proprietaire', 'Suspect dans': 'suspect', Fréquente: 'frequente', Associé: 'associe' }[rel], b, b_type: bt, fiab: 'B' }, 'actif', 86400));
        mk('renseignement', { sujet: 'Trafic de véhicules volés — secteur port', source: 'humaine', fiab: 'B', contenu: 'Source habituelle signalant des livraisons nocturnes au quai 4.', lie: 'K. Benali' }, 'actif', 2 * 86400);
        mk('requisition', { dest: 'municipale', delai: 24, objet: 'Images de vidéoprotection — rue Lecourbe', base: 'Réquisition à opérateur', dossier: 'D-26-0012', detail: 'Extraction des flux du 12/12 entre 21 h et 23 h.' }, 'emise', 3600, t + 20000);
        const sc = mk('scelle', { objet: 'Couteau à cran d\'arrêt', qte: '1 unité', dossier: 'D-26-0012', nature: 'preuve', nom: 'Khelifi', prenom: 'Sofiane', lieu: 'Rue Lecourbe', cadre: 'flagrance', stockage: 'scelles', _holder: 'Lt Martin', _holderAt: t - 5400 }, 'depot', 5400);
        sc.ev.push({ id: ++rgSeq, kind: 'custody', text: 'Garde transférée : Lt Martin → Salle des scellés (Salle des scellés)', author: 'Lt Martin', at: t - 5000 });
        mk('scelle', { objet: 'Sachet de résine de cannabis', qte: '12 g', dossier: 'D-26-0009', nature: 'stup', nom: 'Moreau', prenom: 'Julien', stockage: 'labo', _holder: 'Laboratoire de police scientifique', _holderAt: t - 3600 }, 'expertise', 86400);
        mk('mandat', { nature: 'perquisition', nom: 'Benali', prenom: 'Karim', adresse: '12 rue des Lilas', dossier: 'D-26-0012', juridiction: 'TJ Paris', echeance: t + 5 * 86400, motif: 'Recherche du véhicule et du produit du vol avec violence.' }, 'delivre', 7200, t + 5 * 86400);
        mk('mandat', { nature: 'arret', nom: 'Girard', prenom: 'Paul', dossier: 'D-26-0004', juridiction: 'TJ Paris', echeance: t + 20 * 86400, motif: 'Violences aggravées en récidive.' }, 'execution', 86400, t + 20 * 86400);
        const n1 = mk('note', { titre: 'Consignes de sécurité — manifestation du week-end', prio: 'urgent', ref: 'NDS 12/2026', contenu: 'Port du gilet pare-balles obligatoire.\nRegroupement à 14 h au poste central.\nToute interpellation fait l\'objet d\'un compte rendu à la régulation.' }, 'active', 3600); n1.acks = [];
        const n2 = mk('note', { titre: 'Rappel : lecture des droits en garde à vue', prio: 'info', ref: 'NDS 11/2026', contenu: 'Rappel des droits à notifier dès le placement : avocat, médecin, proche, employeur, interprète.' }, 'active', 3 * 86400); n2.acks = [{ n: 'Lt Martin', at: t - 2 * 86400 }, { n: 'Bob Dupont', at: t - 86400 }]; n2.mine = true;
        mk('objet', { sens: 'trouve', objet: 'Portefeuille en cuir noir', desc: 'Contient une carte d’identité et deux cartes bancaires.', lieu: 'Place de la République', date: t - 7200, rangement: 'Armoire 2 — étagère B' }, 'enregistre', 7200);
        mk('constat', { a_nom: 'Delacroix', a_prenom: 'Inès', a_plaque: 'AB-123-CD', a_assureur: 'AXA', a_contrat: 'AX-445210', b_nom: 'Rossi', b_prenom: 'Marco', b_plaque: 'ZZ-999-ZZ', lieu: 'Carrefour Strawberry', resp: 'b', blesses: 'non', circ: 'Le véhicule B n’a pas respecté le feu rouge et a percuté le côté droit du véhicule A.' }, 'brouillon', 5400);
        mk('inspection', { agent_nom: 'Garnier', agent_prenom: 'Luc', agent_service: 'police', gravite: 'serieuse', origine: 'plainte', plainte: 'PL-26-0003', faits: 'Usage disproportionné de la force lors d’une interpellation.' }, 'enquete', 4 * 86400);
    };
    let trSeq = 4;
    const trS = [
        { id: 1, who: 'me', name: '', key: 'conduite', status: 'valide', at: now() - 90 * D, decidedAt: now() - 89 * D, decidedBy: 'Cdt Lefèvre', expires: null },
        { id: 2, who: 'me', name: '', key: 'tir', status: 'valide', at: now() - 60 * D, decidedAt: now() - 59 * D, decidedBy: 'Cdt Lefèvre', expires: now() + 305 * D },
        { id: 3, who: 'a', name: 'Julie MARCHAND', key: 'fpr', status: 'demande', note: 'Je rédige souvent des avis de recherche.', at: now() - 5 * H },
        { id: 4, who: 'b', name: 'Karim BENSAÏD', key: 'opj', status: 'demande', note: 'Examen OPJ réussi la semaine dernière.', at: now() - 26 * H },
        { id: 5, who: 'c', name: 'Léa ROUSSEAU', key: 'conduite', status: 'valide', at: now() - 40 * D, decidedAt: now() - 38 * D, decidedBy: 'Cdt Lefèvre', expires: null },
    ];
    const trManage = () => !!me.org && (me.boss || (me.grade || 0) >= 3 || trHas('habiliter'));
    const trHas = (key) => trS.some((r) => r.who === 'me' && r.key === key && r.status === 'valide' && (!r.expires || r.expires > now()));
    const attS = {}; let attSeq = 0;
    const attCanWrite = () => !['avocat', 'greffier'].includes(me.role);
    const mockJournal = [
        { at: t0 + 7 * 3600, kind: 'service', text: 'Patrouille ALPHA-11 (Jean DUPONT) prend le service — Patrouille, Secteur nord', author: 'Jean DUPONT' },
        { at: t0 + 7 * 3600 + 300, kind: 'poste', text: 'Jean DUPONT prend le poste', author: 'Jean DUPONT' },
        { at: t0 + 8 * 3600, kind: 'appel', text: 'Appel #1 enregistré — Cambriolage en cours (priorité 1)', author: 'Jean DUPONT' },
        { at: t0 + 8 * 3600 + 120, kind: 'affectation', text: "ALPHA-11 affectée à l'appel #1 — Cambriolage en cours", author: 'Jean DUPONT' },
        { at: t0 + 9 * 3600, kind: 'externe', text: 'Appel #2 (téléphone) — Message au service — 555-0142', author: 'Appelant inconnu' },
    ];
    const mockPend = [{ id: 1, action: 'demote', targetName: 'Marc LEROY', fromLabel: 'Capitaine', toLabel: 'Lieutenant', motif: '', by: 'Claire MARTIN', at: now() - 600, mine: false }];
    const mockConsults = [
        { id: 1, name: 'Jean DUPONT', org: 'police', kind: 'plaque', target: 'AB-123-CD', at: now() - 900 },
        { id: 2, name: 'Claire MARTIN', org: 'police', kind: 'fiche', target: 'KHELIFI Sofiane', at: now() - 3600 },
        { id: 3, name: 'Julie MARCHAND', org: 'gendarmerie', kind: 'plaque', target: 'ZZ-999-ZZ', at: now() - 7200 },
    ];
    const extraHandlers = {
        t_cicPanic() { const cs = ciS.me ? ciS.me.callsign : me.name; if (ciS.me) ciS.me.status = 'urgence'; ciS.panics = (ciS.panics || []).filter((x) => x.id !== 'me').concat([{ id: ciS.me ? (ciS.me.joined || 'me') : 'me', callsign: cs, name: me.name, org: me.org, orgLabel: ({ police: 'PN', gendarmerie: 'GN', municipale: 'PM' })[me.org] || '', at: now() }]); mockJournal.push({ at: now(), kind: 'panique', text: `ALERTE URGENCE — ${cs} (${me.name})`, author: me.name }); return { ok: true }; },
        t_cicSimPanic() { ciS.panics = (ciS.panics || []).filter((x) => x.id !== 'sim2').concat([{ id: 'sim2', callsign: 'GN-7', name: 'Julien MOREAU', org: 'gendarmerie', orgLabel: 'GN', at: now() }]); return { ok: true }; },
        t_cicPanicEnd() { ciS.panics = []; if (ciS.me && ciS.me.status === 'urgence') ciS.me.status = 'dispo'; return { ok: true }; },
        t_fprList(p) {
            const q = String(p.q || '').toLowerCase(), t = now(); const live = p.status !== 'leve';
            const list = fprS.filter((e) => (live ? e.status === 'actif' && (!e.expires || e.expires > t) : (e.status !== 'actif' || (e.expires && e.expires <= t))) && (!q || `${e.nom} ${e.prenom} ${e.prenom} ${e.nom}`.toLowerCase().includes(q)))
                .sort((a, b) => b.danger - a.danger || b.id - a.id).map((e) => ({ ...e, status: live ? e.status : (e.status === 'actif' ? 'expire' : e.status), canLift: live && (e.by === me.name || me.boss || (me.grade || 0) >= 2) }));
            return { list, canWrite: !!me.org && ((me.grade || 0) >= 2 || me.boss || trHas('fpr')), kinds: FPR_KINDS, dangerLabels: FPR_DL, defaultDays: 30, maxDays: 365 };
        },
        t_fprAdd(p) {
            if (!me.org) return fail("Vous n'êtes pas habilité(e) à inscrire au FPR.");
            const nom = String(p.nom || '').trim(), prenom = String(p.prenom || '').trim();
            if (nom.length < 2 || prenom.length < 2) return fail('Nom et prénom obligatoires.');
            const k = FPR_KINDS.find((x) => x.key === p.kind); if (!k) return fail("Choisissez le motif d'inscription.");
            if (String(p.motif || '').trim().length < 5) return fail('Précisez le motif (5 caractères minimum).');
            if (fprS.some((e) => e.status === 'actif' && e.nom.toLowerCase() === nom.toLowerCase() && e.prenom.toLowerCase() === prenom.toLowerCase() && e.kind === k.key)) return fail('Cette personne est déjà inscrite pour ce motif.');
            const days = Math.max(0, Math.min(365, Number(p.days) || 0)) || 365, d = Math.max(0, Math.min(2, Number(p.danger) || 0));
            fprS.push({ id: ++fprSeq, nom: nom.toUpperCase(), prenom, naissance: p.naissance || '', kind: k.key, kindLabel: k.label, motif: p.motif.trim(), danger: d, dangerLabel: FPR_DL[d], instructions: p.instructions || '', dossier: p.dossier || '', org: me.org, orgLabel: ({ police: 'PN', gn: 'GN', gendarmerie: 'GN', municipale: 'PM' })[me.org] || '', by: me.name, at: now(), expires: now() + days * D, status: 'actif' });
            return { ok: true };
        },
        t_fprLift(p) { const e = fprS.find((x) => x.id === p.id && x.status === 'actif'); if (!e) return fail('Inscription introuvable ou déjà levée.'); if (String(p.reason || '').trim().length < 3) return fail('Indiquez la raison de la levée.'); Object.assign(e, { status: 'leve', liftedBy: me.name, liftedAt: now(), liftReason: p.reason }); return { ok: true }; },
        t_trMine() {
            const t = now(), cat = trCatalog(), mine = trS.filter((r) => r.who === 'me');
            const latest = (key) => { const l = mine.filter((r) => r.key === key).sort((a, b) => b.id - a.id); return l.find((r) => r.status === 'valide' && (!r.expires || r.expires > t)) || l[0]; };
            const st = (r) => (r ? (r.status === 'valide' && r.expires && r.expires <= t ? 'expire' : r.status) : 'aucune');
            const pending = mine.filter((r) => r.status === 'demande').length;
            const list = cat.map((f) => {
                const r = latest(f.key), s = st(r); let why = null;
                if (s !== 'valide' && s !== 'demande') {
                    if ((me.grade || 0) < (f.minGrade || 0)) why = `Grade minimum requis : ${f.minGrade}`;
                    else { const miss = (f.require || []).find((q) => st(latest(q)) !== 'valide'); if (miss) why = `Formation préalable : ${(cat.find((c) => c.key === miss) || {}).label || miss}`; else if (s === 'refuse' && r.decidedAt && t - r.decidedAt < 3 * D) why = 'Nouvelle demande possible dans quelques jours'; else if (pending >= 3) why = 'Trop de demandes en attente'; }
                }
                return { key: f.key, label: f.label, desc: f.desc, unlocks: f.unlocks, status: s, expires: r && r.expires, note: (r && r.decisionNote) || '', decidedBy: r && r.decidedBy, at: r && (r.decidedAt || r.at), requestId: s === 'demande' ? r.id : null, canRequest: s !== 'valide' && s !== 'demande' && !why, reason: why };
            });
            const history = mine.slice().sort((a, b) => b.id - a.id).slice(0, 15).map((r) => ({ id: r.id, key: r.key, label: (cat.find((c) => c.key === r.key) || {}).label || r.key, status: st(r), at: r.at, decidedAt: r.decidedAt, decidedBy: r.decidedBy }));
            return { list, history, manage: trManage(), noteMax: 200 };
        },
        t_trRequest(p) {
            const cat = trCatalog(), f = cat.find((x) => x.key === p.key); if (!f) return fail('Formation inconnue.');
            if ((me.grade || 0) < (f.minGrade || 0)) return fail(`Grade minimum requis : ${f.minGrade}.`);
            if (trHas(f.key)) return fail('Vous détenez déjà cette habilitation.');
            if (trS.some((r) => r.who === 'me' && r.key === f.key && r.status === 'demande')) return fail('Une demande est déjà en cours.');
            const rec = { id: ++trSeq, who: 'me', name: me.name, key: f.key, status: 'demande', note: p.note || '', at: now() }; trS.push(rec);
            if (!trManage()) setTimeout(() => { if (rec.status !== 'demande') return; Object.assign(rec, { status: 'valide', decidedAt: now(), decidedBy: 'Cdt Lefèvre', expires: f.days ? now() + f.days * D : null }); if (typeof toast === 'function') toast(`(aperçu) « ${f.label} » validée par Cdt Lefèvre.${f.unlocks.length ? ' Droits débloqués.' : ''}`, 'success'); window.dispatchEvent(new CustomEvent('tn-refresh')); }, 6500);
            return { ok: true, id: rec.id };
        },
        t_trCancel(p) { const i = trS.findIndex((r) => r.id === p.id && r.who === 'me' && r.status === 'demande'); if (i < 0) return fail('Demande introuvable.'); trS.splice(i, 1); return { ok: true }; },
        t_trManage() {
            if (!trManage()) return fail('Accès refusé.'); const cat = trCatalog(), t = now();
            const lbl = (k) => (cat.find((c) => c.key === k) || {}).label || k, vg = (k) => (cat.find((c) => c.key === k) || {}).validate || 3;
            const can = (k) => me.boss || (me.grade || 0) >= vg(k);
            const pending = trS.filter((r) => r.status === 'demande').map((r) => ({ id: r.id, key: r.key, label: lbl(r.key), name: r.name, status: r.status, note: r.note, at: r.at, mine: r.who === 'me', canDecide: can(r.key) && r.who !== 'me' }));
            const by = {}; trS.filter((r) => r.status === 'valide' && (!r.expires || r.expires > t)).forEach((r) => { (by[r.who === 'me' ? me.name : r.name] = by[r.who === 'me' ? me.name : r.name] || []).push({ id: r.id, key: r.key, label: lbl(r.key), expires: r.expires, by: r.decidedBy, canRevoke: can(r.key) }); });
            return { pending, roster: Object.entries(by).map(([name, list]) => ({ name, list })), catalog: cat.map((c) => ({ key: c.key, label: c.label })) };
        },
        t_trDecide(p) {
            const r = trS.find((x) => x.id === p.id && x.status === 'demande'); if (!r) return fail('Demande introuvable ou déjà traitée.');
            const f = trCatalog().find((c) => c.key === r.key); if (!(me.boss || (me.grade || 0) >= (f.validate || 3))) return fail('Votre grade ne permet pas de valider cette formation.');
            if (r.who === 'me') return fail('Vous ne pouvez pas valider votre propre demande.');
            if (!p.ok && String(p.note || '').trim().length < 3) return fail('Indiquez le motif du refus.');
            Object.assign(r, p.ok ? { status: 'valide', decidedAt: now(), decidedBy: me.name, expires: f.days ? now() + f.days * D : null } : { status: 'refuse', decidedAt: now(), decidedBy: me.name, decisionNote: p.note }); return { ok: true };
        },
        t_trPerson(p) {
            if (!trManage()) return fail('Accès refusé.'); const cat = trCatalog();
            let name = p.id ? String(p.id).replace('mock:', '') : String(p.agent || '').trim();
            if (name.length < 3) return fail("Saisissez le nom de l'agent (3 lettres minimum).");
            if (!p.id && /dupont/i.test(name)) return { candidates: [{ id: 'mock:Jean DUPONT', name: 'Jean DUPONT' }, { id: 'mock:Marc DUPONT', name: 'Marc DUPONT' }] };
            if (!p.id && !/marchand|bensa|rousseau|perrin|dupont/i.test(name)) return fail('Aucun agent du service ne correspond.');
            name = name.replace(/\b\w/g, (c) => c.toUpperCase());
            const held = new Set(trS.filter((r) => r.name === name && r.status === 'valide').map((r) => r.key));
            return { agent: { id: 'mock:' + name, name, self: false }, noteMax: 200, list: cat.map((c) => ({ key: c.key, label: c.label, desc: c.desc || '', unlocks: c.unlocks || [], held: held.has(c.key), by: held.has(c.key) ? me.name : null, can: c.key === 'habiliter' ? !!me.boss : true, delegate: c.key === 'habiliter' })) };
        },
        t_trApply(p) {
            const name = String(p.id).replace('mock:', ''); let a = 0, d = 0;
            (p.add || []).forEach((k) => { if (!trS.some((r) => r.name === name && r.key === k && r.status === 'valide')) { trS.push({ id: ++trSeq, who: 'x', name, key: k, status: 'valide', at: now(), decidedAt: now(), decidedBy: me.name }); a++; } });
            (p.remove || []).forEach((k) => { const r = trS.find((x) => x.name === name && x.key === k && x.status === 'valide'); if (r) { r.status = 'revoque'; d++; } });
            return { ok: true, added: a, removed: d };
        },
        t_trGrant(p) {
            const f = trCatalog().find((c) => c.key === p.key); if (!f) return fail('Formation inconnue.');
            if (String(p.agent || '').trim().length < 3) return fail("Saisissez le nom de l'agent (3 lettres minimum).");
            if (!/marchand|bensa|dupont|rousseau|perrin/i.test(p.agent)) return fail('Aucun agent du service ne correspond.');
            trS.push({ id: ++trSeq, who: 'x', name: p.agent.trim().replace(/\b\w/g, (c) => c.toUpperCase()), key: f.key, status: 'valide', at: now(), decidedAt: now(), decidedBy: me.name, expires: f.days ? now() + f.days * D : null }); return { ok: true };
        },
        t_trRevoke(p) { const r = trS.find((x) => x.id === p.id && x.status === 'valide'); if (!r) return fail('Habilitation introuvable.'); if (String(p.note || '').trim().length < 3) return fail('Indiquez le motif de la révocation.'); Object.assign(r, { status: 'revoque', decidedAt: now(), decidedBy: me.name, decisionNote: p.note }); return { ok: true }; },
        t_attList(p) { const k = `${p.kind}:${p.id}`; if (!attS[k]) attS[k] = (p.kind === 'plainte' && Number(p.id) === 1) ? [{ id: ++attSeq, url: FAKE, label: 'Capture caméra magasin', type: 'image', author: 'Marc DUPONT', at: now() - 3 * H }, { id: ++attSeq, url: 'https://exemple.fr/video-surveillance', label: 'Vidéo de surveillance', type: 'link', author: 'Marc DUPONT', at: now() - 2 * H }] : []; return { list: attS[k].map((a) => ({ ...a, canDelete: attCanWrite() })), canWrite: attCanWrite(), max: 20, hosts: [] }; },
        t_attAdd(p) {
            const k = `${p.kind}:${p.id}`; const url = String(p.url || '').trim(); const label = String(p.label || '').trim();
            if (!/^https:\/\/[^\s/]+\.[^\s/]+/i.test(url)) return fail('Le lien doit commencer par https://');
            if (label.length < 2) return fail('Donnez un intitulé à la pièce.');
            attS[k] = attS[k] || []; if (attS[k].some((a) => a.url === url)) return fail('Ce lien est déjà joint.');
            if (attS[k].length >= 20) return fail('Maximum 20 pièces jointes atteint.');
            attS[k].push({ id: ++attSeq, url, label, type: /\.(png|jpe?g|gif|webp)(\?|#|$)/i.test(url) ? 'image' : 'link', author: me.name, at: now() }); return { ok: true };
        },
        t_attDel(p) { Object.values(attS).forEach((l) => { const i = l.findIndex((a) => a.id === p.id); if (i >= 0) l.splice(i, 1); }); return { ok: true }; },
        t_cicStats(p) {
            const days = [1, 7, 30, 90].includes(p.days) ? p.days : 7, k = days / 7;
            const byDay = {}; for (let i = 0; i < Math.min(days, 30); i += 1) { const d = new Date(Date.now() - i * 86400000); byDay[`${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`] = days === 1 ? 9 : 3 + ((i * 7) % 9); }
            const total = Object.values(byDay).reduce((a, b) => a + b, 0), t = now();
            return { days, total, public: Math.round(total * 0.35), slow: Math.max(1, Math.round(total * 0.08)), slowLimit: 600, byPrio: { 1: Math.round(total * 0.2), 2: Math.round(total * 0.55), 3: Math.round(total * 0.25) }, byDay, avgResponse: 214, avgOnsite: 486, avgDuration: 1260, unattended: 1, panics: days > 1 ? 2 : 0, dutySecs: Math.round(k * 126000), periods: [1, 7, 30, 90], topAgents: 10,
                agents: [{ id: 'a', name: 'Julie MARCHAND', calls: Math.round(total * 0.28), avgResponse: 168, duty: Math.round(k * 30600) }, { id: 'b', name: 'Karim BENSAÏD', calls: Math.round(total * 0.22), avgResponse: 233, duty: Math.round(k * 27000) }, { id: 'c', name: 'Marc DUPONT', calls: Math.round(total * 0.17), avgResponse: 190, duty: Math.round(k * 25200) }, { id: 'd', name: 'Léa ROUSSEAU', calls: Math.round(total * 0.1), avgResponse: 301, duty: Math.round(k * 18000) }, { id: 'e', name: 'Hugo PERRIN', calls: 0, duty: Math.round(k * 9000) }],
                recent: [{ title: 'Cambriolage en cours', prio: 1, at: t - 1800, resp: 95, by: 'Marc DUPONT', result: 'Interpellation' }, { title: 'Accident de la circulation', prio: 2, at: t - 7200, resp: 240, by: 'Julie MARCHAND', result: 'Constat amiable' }, { title: 'Tapage nocturne', prio: 3, at: t - 14400, resp: 610, by: 'Karim BENSAÏD', result: 'Rappel à la loi' }, { title: 'Contrôle routier', prio: 3, at: t - 20000, resp: null, by: 'Hugo PERRIN', result: '' }] };
        },
        t_cicJournal(p) { const l = mockJournal.filter((e) => (!p.kind || e.kind === p.kind) && e.at >= p.from && e.at < p.to); return { list: l.map((e) => ({ ...e })), from: p.from, to: p.to, canNote: true }; },
        t_cicJournalNote(p) { if (!p.text || p.text.length < 3) return fail('Saisissez la note (3 caractères minimum).'); mockJournal.push({ at: now(), kind: 'note', text: p.text, author: me.name }); return { ok: true }; },
        t_cicJournalExport(p) { const l = mockJournal.filter((e) => e.at >= p.from && e.at < p.to); return { text: `MAIN COURANTE\n\n${l.map((e) => `${new Date(e.at * 1000).toTimeString().slice(0, 8)} | ${e.kind.toUpperCase()} | ${e.text} (${e.author})`).join('\n')}`, filename: 'main-courante.txt' }; },
        t_cicHandover(p) { ciSeatS.handover = p.text ? { text: p.text, by: me.name, at: now() } : null; return { ok: true }; },
        t_fiche(p) {
            const n = String(p.nom || '').toLowerCase().trim(), pr = String(p.prenom || '').toLowerCase().trim();
            if (!p.ref && n.length < 2) return fail('Saisissez au moins 2 lettres du nom.');
            const hit = people.filter((x) => (p.ref ? x.ref === p.ref : x.person.nom.toLowerCase().startsWith(n) && x.person.prenom.toLowerCase().startsWith(pr)));
            const empty = { people: [], casier: [], dossiers: [], plaintes: [], vehicles: [], permis: null, fpr: [] };
            if (!hit.length) return empty;
            const list = hit.map((x) => ({ id: x.ref, nom: x.person.nom.toUpperCase(), prenom: x.person.prenom, naissance: x.person.naissance }));
            if (hit.length > 1) return { ...empty, people: list };
            const x = hit[0], pv = view(x), k = x.person.nom.toLowerCase();
            const veh = Object.values(VEH).filter((v) => v.owner.nom.toLowerCase() === k && v.owner.prenom.toLowerCase() === x.person.prenom.toLowerCase())
                .map((v) => ({ plate: v.plate, model: v.modelName, insured: v.plate === 'ZZ-999-ZZ' ? false : v.plate === 'GH-208-LM' ? undefined : true, days: v.plate === 'AB-123-CD' ? 41 : v.plate === 'FK-412-PM' ? 12 : null }));
            return { ref: x.ref, people: list, canCasierAdd: true, permisView: pv, permis: { points: x.points, max: 12 }, vehicles: veh, fpr: fprFor({ nom: x.person.nom, prenom: x.person.prenom }),
                casier: k === 'khelifi' ? [{ number: 'D-26-0007', infraction: 'Vol aggravé', verdict: 'culpabilite', juridiction: 'Tribunal judiciaire de Paris', at: now() - 40 * 86400 }] : [],
                dossiers: k === 'khelifi' ? [{ number: 'D-26-0012', title: 'Cambriolage rue Lecourbe', status: 'enquete', infractions: 'Vol', at: now() - 5 * 86400 }] : [],
                plaintes: k === 'khelifi' ? [{ number: 'PL-26-0003', kind: 'plainte', status: 'traitement', infraction: 'Violences volontaires', at: now() - 9 * 86400 }] : [] };
        },
        t_regMeta() { return rgMetaMock(); },
        t_regList(p) {
            const def = RGM.types[p.type]; if (!def) return fail('Accès refusé.');
            const q = String(p.q || '').toLowerCase().replace(/[^a-z0-9 ]/g, ''), t = now();
            const list = rgS.filter((x) => x.type === p.type && (!q || JSON.stringify(x.d).toLowerCase().includes(q) || x.number.toLowerCase().includes(q)) && (!p.status || (p.status === 'open' ? !rgClosed(def, x.status) : p.status === 'closed' ? rgClosed(def, x.status) : x.status === p.status)))
                .sort((a, b) => b.id - a.id)
                .map((x) => ({ id: x.id, number: x.number, title: x.title, status: x.status, at: x.at, due: x.due, overdue: !!x.due && x.due < t && !rgClosed(def, x.status), author: x.author, d: x.d, ack: def.ack ? { n: (x.acks || []).length, mine: !!x.mine } : undefined }));
            return { list };
        },
        t_regGet(p) {
            const x = rgS.find((y) => y.id === p.id); if (!x) return fail('Élément introuvable.');
            const def = RGM.types[x.type], cl = rgClosed(def, x.status), t = now(), extra = {};
            if (x.type === 'constat') extra.insurance = { a_plaque: { insured: true, days: 41 }, b_plaque: { insured: false } };
            return { item: { id: x.id, number: x.number, title: x.title, status: x.status, at: x.at, due: x.due, overdue: !!x.due && x.due < t && !cl, author: x.author, d: x.d, events: [...x.ev].reverse(), extra, closed: cl, mine: true, canEdit: !cl && def.canWrite, canStatus: !cl, dest: false, ack: def.ack ? { n: (x.acks || []).length, mine: !!x.mine, list: def.canManage ? x.acks || [] : null } : undefined, canCustody: !!def.custody && !cl, execOnly: x.type === 'mandat' && !!me.org } };
        },
        t_regSave(p) {
            const def = RGM.types[p.type]; if (!def || !def.canWrite) return fail('Votre habilitation ne permet pas cette saisie.');
            const v = p.values || {};
            for (const f of def.fields) if (f.key && f.required && (v[f.key] === undefined || v[f.key] === '' || v[f.key] === null)) return fail(`Champ obligatoire : ${f.label}.`);
            if (p.type === 'arme' && rgS.some((x) => x.type === 'arme' && x.id !== p.id && String(x.d.serie).toLowerCase() === String(v.serie).toLowerCase())) return fail('Ce numéro existe déjà.');
            if (p.type === 'cellule' && rgS.some((x) => x.type === 'cellule' && x.status === 'actif' && x.id !== p.id && x.d.cell === v.cell)) return fail('Cette cellule est déjà occupée.');
            const title = rgTitle(def, v);
            if (p.id) { const x = rgS.find((y) => y.id === p.id); Object.assign(x.d, v); x.title = title; x.ev.push({ id: ++rgSeq, kind: 'edit', text: 'Fiche modifiée.', author: me.name, at: now() }); return { ok: true, id: x.id }; }
            const id = ++rgSeq, t = now(), d = { ...v };
            if (def.rights) d.rights = Object.fromEntries(RGM.cellRights.map((c) => [c.key, { state: 'attente', limit: t + c.limitMin * 60 }]));
            const x = { id, type: p.type, number: `${def.prefix}-26-${String(id).padStart(4, '0')}`, status: def.start, title, d, at: t, author: me.name, due: def.rights ? t + 1800 : p.type === 'cj' ? t + (v.periode || 7) * 86400 : p.type === 'requisition' ? t + (v.delai || 48) * 3600 : null, ev: [{ id: ++rgSeq, kind: 'create', text: `${def.label} enregistré(e).`, author: me.name, at: t }] };
            rgS.push(x); return { ok: true, id, number: x.number };
        },
        t_regStatus(p) { const x = rgS.find((y) => y.id === p.id); if (!x) return fail('Introuvable.'); const def = RGM.types[x.type], s = def.statuses.find((z) => z[0] === p.status); x.status = p.status; if (s[3]) x.due = null; x.ev.push({ id: ++rgSeq, kind: 'status', text: `${s[1]}${p.note ? ' — ' + p.note : ''}`, author: me.name, at: now() }); return { ok: true }; },
        t_regAck(p) { const x = rgS.find((y) => y.id === p.id); if (!x) return fail('Introuvable.'); x.acks = x.acks || []; if (!x.mine) { x.mine = true; x.acks.push({ n: me.name, at: now() }); x.ev.push({ id: ++rgSeq, kind: 'ack', text: 'Lu et pris en compte.', author: me.name, at: now() }); } return { ok: true }; },
        t_regCustody(p) { const x = rgS.find((y) => y.id === p.id); if (!x) return fail('Introuvable.'); if (!p.to) return fail('Indiquez le nouveau détenteur.'); const from = x.d._holder || x.author; x.d._holder = p.to; x.d._holderAt = now(); if (p.where) x.d.stockage = p.where; x.ev.push({ id: ++rgSeq, kind: 'custody', text: `Garde transférée : ${from} → ${p.to}${p.note ? ' — ' + p.note : ''}`, author: me.name, at: now() }); return { ok: true }; },
        t_regNote(p) { const x = rgS.find((y) => y.id === p.id); x.ev.push({ id: ++rgSeq, kind: 'note', text: p.text, author: me.name, at: now() }); return { ok: true }; },
        t_regRight(p) { const x = rgS.find((y) => y.id === p.id), r = x.d.rights[p.key]; r.state = p.state; r.at = p.state === 'attente' ? null : now(); r.by = p.state === 'attente' ? null : me.name; x.ev.push({ id: ++rgSeq, kind: 'right', text: `Droit « ${p.key} » : ${p.state}`, author: me.name, at: now() }); return { ok: true }; },
        t_regPoint(p) { const x = rgS.find((y) => y.id === p.id); x.d._lastPoint = now(); x.due = now() + (x.d.periode || 7) * 86400; x.ev.push({ id: ++rgSeq, kind: 'pointage', text: 'Pointage enregistré.', author: me.name, at: now() }); return { ok: true }; },
        t_regDelete(p) { const i = rgS.findIndex((y) => y.id === p.id); if (i >= 0) rgS.splice(i, 1); return { ok: true }; },
        t_heat(p) { const c = [[-1040, -2760], [-540, -1000], [220, -990], [420, -980], [-1630, -1020], [-120, -1150], [140, -1050]]; const pts = []; for (let i = 0; i < 140; i++) { const b = c[i % c.length]; pts.push([b[0] + (Math.random() - 0.5) * 360, b[1] + (Math.random() - 0.5) * 300, 1 + (i % 3)]); } return { points: pts.slice(0, Math.round(40 * Math.sqrt(p.days || 7))), days: p.days || 7 }; },
        t_secConsults(p) { const q = String(p.q || '').toLowerCase(); return { list: mockConsults.filter((e) => (!p.kind || e.kind === p.kind) && (!q || (e.name + e.target).toLowerCase().includes(q))), keepDays: 90 }; },
        t_rhPending() { return { list: mockPend.map((e) => ({ ...e })), canDecide: !!(me.boss || (me.grade || 0) >= 4) }; },
        t_rhDecide(p) { const i = mockPend.findIndex((e) => e.id === p.id); if (i >= 0) mockPend.splice(i, 1); return { ok: true }; },
    };
    const handlers = {
        ...rhHandlers,
        ...ciHandlers,
        ...extraHandlers,
        t_sivState() { return { recent: sivRecent(), ...sivCounts() }; },
        t_sivSearch(p) {
            const k = pk(p.plate); if (k.length < 2 || k.length > 8) return fail('Immatriculation invalide (2 à 8 caractères).');
            const view = sivView(k, prettyPlate(p.plate)); slog.push({ plate: view.plate, at: now() });
            return { view, recent: sivRecent(), ...sivCounts() };
        },
        t_sivFvv() { return { list: sflags.filter((x) => x.status === 'active').sort((a, b) => b.id - a.id).map((x) => ({ ...x, kindLabel: kindLbl(x.kind) })) }; },
        t_sivPound() { return { list: spound.filter((x) => !x.releasedAt).sort((a, b) => b.id - a.id) }; },
        t_sivFlag(p) {
            const k = pk(p.plate); if (!KINDS.some((x) => x.key === p.kind)) return fail("Choisissez le motif d'inscription."); if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif.');
            if (sflags.some((x) => x.plateK === k && x.kind === p.kind && x.status === 'active')) return fail('Ce véhicule est déjà inscrit pour ce motif.');
            sflags.push({ id: sseq.f++, plateK: k, plate: prettyPlate(p.plate), kind: p.kind, motif: p.motif, pvNumber: p.pvNumber || '', status: 'active', by: me.name, org: me.org || '', at: now() });
            return sivAfter(k, prettyPlate(p.plate));
        },
        t_sivLift(p) { const f = sflags.find((x) => x.id === p.id); if (!f || f.status !== 'active') return fail('Inscription introuvable ou déjà radiée.'); if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif.'); Object.assign(f, { status: 'lifted', liftedBy: me.name, liftedAt: now(), liftMotif: p.motif }); return sivAfter(f.plateK, f.plate); },
        t_sivImpound(p) {
            const k = pk(p.plate); if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif.');
            if (spound.some((x) => x.plateK === k && !x.releasedAt)) return fail('Ce véhicule est déjà en fourrière.');
            spound.push({ id: sseq.p++, plateK: k, plate: prettyPlate(p.plate), motif: p.motif, lieu: p.lieu || '', by: me.name, org: me.org || '', at: now(), releasedAt: null });
            return sivAfter(k, prettyPlate(p.plate));
        },
        t_sivRelease(p) { const f = spound.find((x) => x.id === p.id); if (!f || f.releasedAt) return fail('Mise en fourrière introuvable ou déjà levée.'); f.releasedAt = now(); f.releasedBy = me.name; return sivAfter(f.plateK, f.plate); },
        t_sivInsurance(p) {
            const k = pk(p.plate); if (!p.insurer) return fail("Indiquez l'assureur."); if (p.status === 'valide' && p.validUntil && p.validUntil < now()) return fail('La date de validité est déjà dépassée.');
            sinsur[k] = { known: true, insurer: p.insurer, policy: p.policy || '', validUntil: p.validUntil || null, status: p.status || 'valide', setBy: me.name, at: now() };
            return sivAfter(k, prettyPlate(p.plate));
        },
        t_sivFine(p) {
            const k = pk(p.plate); if (!p.amount || p.amount < 1 || p.amount > 2000) return fail('Montant de 1 à 2000 €.'); if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif.');
            sfines.push({ id: sseq.fi++, plateK: k, amount: p.amount, motif: p.motif, pvNumber: p.pvNumber || '', paid: false, by: me.name, org: me.org || '', at: now() });
            return sivAfter(k, prettyPlate(p.plate));
        },
        t_sivFinePay(p) { const f = sfines.find((x) => x.id === p.id); if (!f || f.paid) return fail('Amende introuvable ou déjà réglée.'); f.paid = true; return sivAfter(f.plateK, prettyPlate(f.plateK)); },
        t_cabList(p) {
            if (me.role !== 'avocat') return fail('Accès refusé.');
            const q = String(p.q || '').toLowerCase();
            return { list: cab.filter((x) => (!p.status || x.status === p.status) && (!q || `${x.number} ${x.objet} ${x.client.nom} ${x.client.prenom}`.toLowerCase().includes(q))).sort((a, b) => b.updatedAt - a.updatedAt).map(cabLight) };
        },
        t_cabGet(p) { const x = cabMine(p); return x ? { file: cabFull(x) } : fail('Fiche introuvable.'); },
        t_cabCreate(p) {
            if (me.role !== 'avocat') return fail('Accès refusé.');
            if (!p.client || !p.client.nom || !p.client.prenom) return fail('Identité du client incomplète (nom et prénom).'); if (!p.objet || p.objet.length < 3) return fail("Indiquez l'objet du dossier.");
            const x = { id: cseq.f, number: num('CAB', cseq.f++), client: p.client, objet: p.objet, dossierNo: p.dossierNo || '', status: 'ouvert', fee: {}, sigs: {}, notes: [], createdAt: now(), updatedAt: now() };
            cab.unshift(x); return { id: x.id, number: x.number };
        },
        t_cabNote(p) {
            const x = cabMine(p); if (!x) return fail('Fiche introuvable.'); if (x.status === 'clos') return fail('Cette fiche est close : rouvrez-la pour ajouter une note.');
            if (!p.text || p.text.length < 3) return fail(p.kind === 'entretien' ? "Résumez l'entretien." : 'Saisissez une note.');
            x.notes.push({ id: cseq.n++, kind: p.kind === 'entretien' ? 'entretien' : 'note', text: p.text, lieu: p.lieu || '', duration: p.kind === 'entretien' ? (p.duration || 0) : 0, at: p.kind === 'entretien' && p.at ? p.at : now() }); x.updatedAt = now();
            return { file: cabFull(x) };
        },
        t_cabNoteDelete(p) { const x = cab.find((y) => y.notes.some((n) => n.id === p.noteId)); if (!x) return fail('Note introuvable.'); x.notes = x.notes.filter((n) => n.id !== p.noteId); return { file: cabFull(x) }; },
        t_cabFee(p) {
            const x = cabMine(p); if (!x) return fail('Fiche introuvable.'); if (x.sigs.client || x.sigs.lawyer) return fail('La convention est signée : elle ne peut plus être modifiée.');
            const free = ['Pro bono', 'Aide juridictionnelle'].includes(p.mode); if (!p.mode) return fail("Choisissez le mode d'honoraires."); if (!free && (!p.amount || p.amount < 1)) return fail('Indiquez un montant valide.');
            x.fee = { mode: p.mode, amount: free ? 0 : p.amount, description: p.description || '', paid: false }; return { file: cabFull(x) };
        },
        t_cabSign(p) {
            const x = cabMine(p); if (!x) return fail('Fiche introuvable.'); if (!x.fee.mode) return fail("Renseignez d'abord la convention d'honoraires.");
            const who = p.who === 'lawyer' ? 'lawyer' : 'client'; if (who === 'lawyer' && !x.sigs.client) return fail('Le client doit signer en premier.'); if (x.sigs[who]) return fail('Cette signature est déjà recueillie.');
            x.sigs[who] = { data: p.signature, at: now(), name: who === 'lawyer' ? me.name : `${x.client.prenom} ${x.client.nom.toUpperCase()}` }; return { file: cabFull(x) };
        },
        t_cabPaid(p) { const x = cabMine(p); if (!x) return fail('Fiche introuvable.'); if (!(x.sigs.client && x.sigs.lawyer)) return fail('La convention doit être signée par les deux parties.'); x.fee.paid = !!p.paid; return { file: cabFull(x) }; },
        t_cabStatus(p) { const x = cabMine(p); if (!x) return fail('Fiche introuvable.'); x.status = p.status === 'clos' ? 'clos' : 'ouvert'; x.updatedAt = now(); return { file: cabFull(x) }; },
        t_plaintes(p) {
            let l = pl.slice();
            if (me.role !== 'opj' && !me.org) l = l.filter((x) => x.status === 'transmise');
            if (p.status) l = l.filter((x) => x.status === p.status);
            const q = String(p.q || '').toLowerCase();
            if (q) l = l.filter((x) => `${x.number} ${x.plaignant.nom} ${x.plaignant.prenom} ${x.infraction}`.toLowerCase().includes(q));
            return { list: l.sort((a, b) => b.id - a.id).map(light) };
        },
        t_plainte(p) { const x = pl.find((y) => y.id === p.id); return x ? { plainte: JSON.parse(JSON.stringify(x)), canWrite: !!me.org } : fail('Plainte introuvable.'); },
        t_plainteCreate(p) {
            if (!me.org) return fail('Accès refusé.');
            if (!p.plaignant.nom || !p.plaignant.prenom) return fail('Identité du plaignant incomplète (nom et prénom).');
            if ((p.faits || '').trim().length < 10) return fail('Décrivez les faits (10 caractères minimum).');
            const x = { id: seq.pl, number: num('PL', seq.pl++), kind: p.kind, status: 'enregistree', org: me.org, plaignant: p.plaignant, mec: p.mec, infraction: p.infraction, lieu: p.lieu, faitsAt: p.faitsAt, faits: p.faits, assignee: '', dossierId: null, author: me.name, createdAt: now(), updatedAt: now(), sigs: {}, events: [{ text: `Enregistrée par ${me.name}.`, author: me.name, at: now() }] };
            pl.unshift(x); return { id: x.id, number: x.number };
        },
        t_plainteSign(p) { const x = pl.find((y) => y.id === p.id); if (!x) return fail('Plainte introuvable.'); x.sigs[p.who === 'officer' ? 'officer' : 'plaignant'] = { ...sigOf(p.signature), name: p.who === 'officer' ? me.name : `${x.plaignant.prenom} ${x.plaignant.nom.toUpperCase()}` }; x.events.unshift({ text: p.who === 'officer' ? "Signature de l'officier recueillie." : 'Signature du plaignant recueillie.', author: me.name, at: now() }); return { ok: true }; },
        t_plainteStatus(p) {
            const x = pl.find((y) => y.id === p.id); if (!x) return fail('Plainte introuvable.');
            if (!x.sigs.plaignant) return fail('Le plaignant doit signer sa déclaration avant tout traitement.');
            if (!x.sigs.officer && ['transmise', 'classee'].includes(p.status)) return fail("Signez la plainte en tant qu'officier avant de la transmettre ou de la classer.");
            if (p.status === 'classee' && !p.text) return fail('Indiquez le motif du classement.');
            x.status = p.status; if (!x.assignee) x.assignee = me.name; x.events.unshift({ text: p.text || p.status, author: me.name, at: now() }); return { ok: true };
        },
        t_plainteLink(p) { const x = pl.find((y) => y.id === p.id); x.dossierId = p.dossierId; x.events.unshift({ text: 'Rattachée à un dossier.', author: me.name, at: now() }); return { ok: true }; },
        t_rapports(p) {
            let l = rp.filter((x) => x.status === 'clos' || x.authorId === 'me');
            if (p.mine) l = l.filter((x) => x.authorId === 'me');
            if (p.status) l = l.filter((x) => x.status === p.status);
            const q = String(p.q || '').toLowerCase(); if (q) l = l.filter((x) => `${x.number} ${x.nature} ${x.lieu} ${x.author}`.toLowerCase().includes(q));
            return { list: l.sort((a, b) => b.id - a.id).map(({ agents, personnes, deroulement, signature, events, ...o }) => o) };
        },
        t_rapport(p) { const x = rp.find((y) => y.id === p.id); if (!x) return fail('Rapport introuvable.'); const mine = x.authorId === 'me'; return { rapport: JSON.parse(JSON.stringify(x)), canEdit: mine && x.status !== 'clos', canDelete: mine && x.status !== 'clos' }; },
        t_rapportSave(p) {
            if (!p.nature) return fail("Indiquez la nature de l'intervention."); if (!p.lieu) return fail("Indiquez le lieu de l'intervention.");
            if (!p.startedAt) return fail('Heure de début invalide.'); if (p.endedAt && p.endedAt < p.startedAt) return fail("L'heure de fin précède le début.");
            const f = { nature: p.nature, lieu: p.lieu, startedAt: p.startedAt, endedAt: p.endedAt, moyens: p.moyens, agents: p.agents, personnes: p.personnes, deroulement: p.deroulement, suites: p.suites, pvNumber: p.pvNumber, updatedAt: now() };
            if (p.id) { const x = rp.find((y) => y.id === p.id); if (x.status === 'clos') return fail('Ce rapport est clos : il ne peut plus être modifié.'); Object.assign(x, f); return { id: x.id }; }
            const x = { id: seq.rp, number: num('RI', seq.rp++), status: 'brouillon', org: me.org, author: me.name, authorGrade: me.label, createdAt: now(), signature: null, authorId: 'me', events: [{ text: 'Brouillon créé.', author: me.name, at: now() }], ...f };
            rp.unshift(x); return { id: x.id, number: x.number };
        },
        t_rapportSign(p) {
            const x = rp.find((y) => y.id === p.id);
            if (!x.deroulement) return fail("Renseignez le déroulement de l'intervention avant de clore.");
            if (!x.endedAt) return fail('Renseignez l\'heure de fin avant de clore le rapport.');
            if (!x.suites) return fail('Indiquez les suites données avant de clore le rapport.');
            x.status = 'clos'; x.signature = sigOf(p.signature); x.events.unshift({ text: 'Rapport signé et clos.', author: me.name, at: now() }); return { ok: true };
        },
        t_rapportDelete(p) { const i = rp.findIndex((y) => y.id === p.id); if (rp[i].status === 'clos') return fail('Un rapport clos ne peut pas être supprimé.'); rp.splice(i, 1); return { ok: true }; },
        t_permisSearch(p) { const n = String(p.nom || '').toLowerCase(), pr = String(p.prenom || '').toLowerCase(); return { list: people.filter((x) => x.person.nom.toLowerCase().startsWith(n) && x.person.prenom.toLowerCase().startsWith(pr)).map(view) }; },
        t_permisPoints(p) {
            const x = people.find((y) => y.ref === p.ref); if (!x) return fail('Personne introuvable.');
            if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif.');
            if (p.points < 1 || p.points > 6) return fail('Retrait de 1 à 6 points.');
            if (x.points <= 0) return fail("Cette personne n'a plus de points.");
            const n = Math.min(p.points, x.points); x.points -= n;
            x.history.push({ id: seq.pm++, kind: 'points', license: '', delta: -n, motif: p.motif, pvNumber: p.pvNumber, author: me.name, org: me.org || '', at: now() });
            let invalid = false;
            if (x.points <= 0) { invalid = true; LIC.forEach(([k]) => { if (x.lic[k]) { x.lic[k] = false; x.history.push({ id: seq.pm++, kind: 'invalidation', license: k, delta: 0, motif: 'Solde de points nul : permis invalidé.', author: me.name, org: me.org || '', at: now() }); } }); }
            return { view: view(x), invalid };
        },
        t_permisRestorePoints(p) { const x = people.find((y) => y.ref === p.ref); if (x.points >= 12) return fail('Le solde est déjà au maximum.'); const n = Math.min(p.points, 12 - x.points); x.points += n; x.history.push({ id: seq.pm++, kind: 'points_rendus', license: '', delta: n, motif: p.motif, pvNumber: p.pvNumber, author: me.name, org: me.org || '', at: now() }); return { view: view(x) }; },
        t_permisWithdraw(p) {
            const x = people.find((y) => y.ref === p.ref); if (!p.motif || p.motif.length < 3) return fail('Indiquez le motif.');
            if (!x.lic[p.license]) return fail('Cette personne ne détient pas (ou plus) ce permis.');
            const untilAt = p.kind === 'retention' ? now() + 72 * H : p.kind === 'suspension' ? now() + (p.months || 1) * 30 * D : null;
            if (p.kind === 'suspension' && (!p.months || p.months < 1 || p.months > 36)) return fail('Durée de 1 à 36 mois.');
            x.lic[p.license] = false; x.history.push({ id: seq.pm++, kind: p.kind, license: p.license, delta: 0, untilAt, closed: false, motif: p.motif, pvNumber: p.pvNumber, author: me.name, org: me.org || '', at: now() });
            return { view: view(x) };
        },
        t_permisRestore(p) { const x = people.find((y) => y.ref === p.ref); if (!p.motif) return fail('Indiquez le motif.'); x.lic[p.license] = true; x.history.forEach((e) => { if (e.license === p.license) e.closed = true; }); x.history.push({ id: seq.pm++, kind: 'restitution', license: p.license, delta: 0, motif: p.motif, pvNumber: p.pvNumber, author: me.name, org: me.org || '', at: now() }); return { view: view(x) }; },
    };
    return { init, notifyConf, handle: (name, p) => (handlers[name] ? handlers[name](p || {}) : fail('Inconnu')) };
})();
