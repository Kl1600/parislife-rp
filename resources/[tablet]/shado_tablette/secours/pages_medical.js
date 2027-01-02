'use strict';

const LESIONS = [
    { id: 'douleur', label: 'Douleur', color: '#f0a500' },
    { id: 'plaie', label: 'Plaie', color: '#d42a2a' },
    { id: 'brulure', label: 'Brûlure', color: '#e0552a' },
    { id: 'fracture', label: 'Fracture', color: '#26231f' },
    { id: 'hemorragie', label: 'Hémorragie', color: '#7a0a17' },
    { id: 'deformation', label: 'Déformation', color: '#8e44ad' },
    { id: 'hematome', label: 'Hématome', color: '#6b5b4b' },
];
const lesionOf = id => LESIONS.find(l => l.id === id) || LESIONS[0];

const VITALS = [
    { k: 'fc', l: 'Pouls (FC)', u: 'bpm', icon: 'fa-heart-pulse', c: '#d42a2a', min: 60, max: 100 },
    { k: 'fr', l: 'Fréquence resp.', u: 'cycles/min', icon: 'fa-lungs', c: '#5b8a3a', min: 12, max: 20 },
    { k: 'spo2', l: 'SpO2', u: '%', icon: 'fa-wave-square', c: '#3d3a35', min: 94, max: 100 },
    { k: 'temp', l: 'Température', u: '°C', icon: 'fa-temperature-half', c: '#e08a00', min: 36, max: 38 },
    { k: 'glycemie', l: 'Glycémie', u: 'g/L', icon: 'fa-droplet', c: '#8e44ad', min: 0.7, max: 1.4 },
    { k: 'eva', l: 'Douleur (EVA)', u: '0 à 10', icon: 'fa-face-frown', c: '#e0552a', min: 0, max: 3 },
];
const TA = { tas: { min: 90, max: 140 }, tad: { min: 60, max: 90 } };
const outOfRange = (v, r) => v !== '' && v !== null && v !== undefined && !isNaN(Number(v)) && (Number(v) < r.min || Number(v) > r.max);

const BILAN_TYPES = ['MALAISE', 'AVP', 'TRAUMA', 'PSY', 'ACR', 'CHUTE', 'DÉTRESSE RESP.', 'INTOXICATION', 'BRÛLURE', 'INCENDIE', 'AUTRE'];
const VOIES = ['IV (intraveineuse)', 'IO (intra-osseuse)', 'IM (intramusculaire)', 'SC (sous-cutanée)', 'PO (orale)', 'Inhalée / aérosol', 'Sublinguale', 'Intranasale'];
const GESTES = ['Oxygénothérapie', 'DSA / défibrillation', 'RCP', 'PLS', 'Collier cervical', 'Attelle', 'Matelas immobilisateur', 'Pansement compressif', 'Garrot', 'Couverture de survie', 'Refroidissement brûlure', 'Glycémie capillaire', 'Désincarcération', 'Aspiration', 'Hémostase', 'Surveillance'];
const DEVENIRS = ['Laissé sur place', 'Transport hôpital', 'Transport SMUR', 'Refus de transport (décharge)', 'Remis aux forces de l\'ordre', 'Décédé', 'Pris en charge par un médecin'];

const FRONT = [
    { id: 'tete', l: 'Tête', e: [100, 38, 24, 28] },
    { id: 'cou', l: 'Cou', r: [90, 64, 20, 14, 4] },
    { id: 'thorax', l: 'Thorax', r: [62, 79, 76, 70, 16] },
    { id: 'abdomen', l: 'Abdomen', r: [66, 151, 68, 47, 10] },
    { id: 'bassin', l: 'Bassin', r: [64, 200, 72, 36, 12] },
    { id: 'bras', l: 'Bras', r: [38, 83, 20, 66, 10], side: true },
    { id: 'avbras', l: 'Avant-bras', r: [30, 152, 18, 62, 9], side: true },
    { id: 'main', l: 'Main', e: [38, 228, 10, 13], side: true },
    { id: 'cuisse', l: 'Cuisse', r: [66, 239, 32, 82, 14], side: true },
    { id: 'jambe', l: 'Jambe', r: [70, 324, 24, 78, 11], side: true },
    { id: 'pied', l: 'Pied', e: [81, 411, 15, 8], side: true },
];
const BACK_LBL = { tete: 'Crâne / nuque', cou: 'Nuque', thorax: 'Dos (haut)', abdomen: 'Lombaires', bassin: 'Fessiers / sacrum' };

function bodyZones(view) {
    const out = [];
    FRONT.forEach(z => {
        const mk = (mirror) => {
            let shape;
            if (z.e) shape = { e: [mirror ? 200 - z.e[0] : z.e[0], z.e[1], z.e[2], z.e[3]] };
            else shape = { r: [mirror ? 200 - z.r[0] - z.r[2] : z.r[0], z.r[1], z.r[2], z.r[3], z.r[4]] };
            const patientRight = view === 'front' ? !mirror : mirror;
            const side = z.side ? (patientRight ? 'droit' : 'gauche') : '';
            const sideF = z.side ? (patientRight ? 'droite' : 'gauche') : '';
            let label = view === 'back' && BACK_LBL[z.id] ? BACK_LBL[z.id] : z.l;
            if (z.side) label += ' ' + (['main', 'jambe', 'cuisse'].includes(z.id) ? sideF : side);
            if (view === 'back' && z.side) label += ' (post.)';
            const id = `${view === 'back' ? 'p_' : ''}${z.id}${z.side ? (patientRight ? '_d' : '_g') : ''}`;
            return { id, label, ...shape };
        };
        out.push(mk(false));
        if (z.side) out.push(mk(true));
    });
    return out;
}

function bodySvg(view, lesions, ro, mini) {
    const zones = bodyZones(view);
    const byZone = {};
    A(lesions).forEach(l => { byZone[l.zone] = l.type; });
    return `<svg class="body-svg ${ro ? 'ro' : ''} ${mini ? 'mini' : ''}" viewBox="0 0 200 425">${zones.map(z => {
        const t = byZone[z.id];
        const style = t ? `style="fill:${lesionOf(t).color}"` : '';
        const attrs = `class="z ${t ? 'hit' : ''}" data-zone="${z.id}" data-label="${esc(z.label)}" ${style}`;
        return z.e ? `<ellipse ${attrs} cx="${z.e[0]}" cy="${z.e[1]}" rx="${z.e[2]}" ry="${z.e[3]}"><title>${esc(z.label)}</title></ellipse>`
            : `<rect ${attrs} x="${z.r[0]}" y="${z.r[1]}" width="${z.r[2]}" height="${z.r[3]}" rx="${z.r[4]}"><title>${esc(z.label)}</title></rect>`;
    }).join('')}
    <text x="6" y="16">${view === 'front' ? 'D' : 'G'}</text><text x="186" y="16">${view === 'front' ? 'G' : 'D'}</text></svg>`;
}

const getP = (o, p) => p.split('.').reduce((a, k) => (a == null ? a : a[k]), o);
const setP = (o, p, v) => { const ks = p.split('.'); const last = ks.pop(); ks.reduce((a, k) => (a[k] = a[k] || {}), o)[last] = v; };
function bind(root, obj, onChange) {
    $$('[data-b]', root).forEach(el => {
        const v = getP(obj, el.dataset.b);
        if (v !== undefined && v !== null) el.value = v;
        el.addEventListener(el.tagName === 'SELECT' ? 'change' : 'input', () => { setP(obj, el.dataset.b, el.value); onChange && onChange(el); });
    });
}

function newBilan(interId) {
    const i = interId ? interById(interId) : null;
    const d = new Date();
    return {
        interventionId: i ? i.id : null,
        situation: { motif: i?.motif || '', lieu: i?.adresse || '', type: '', circonstances: '' },
        victime: { nom: '', prenom: '', age: '', sexe: '', telephone: '', prevenir: '' },
        constantes: { heure: `${pad(d.getHours())}:${pad(d.getMinutes())}`, fc: '', fr: '', spo2: '', temp: '', glycemie: '', eva: '', tas: '', tad: '', gcs_y: '4', gcs_v: '5', gcs_m: '6', conscience: 'Conscient', pupilles: 'Normales, réactives', peau: 'Normale' },
        lesions: [],
        mhtta: { m: '', h: '', t: '', t2: '', a: '' },
        kardex: [], calculs: [], dossierId: null,
        gestes: [],
        observations: '',
        devenir: '',
        destination: '',
    };
}

Pages.bilan = {
    mount(el, params) {
        this.el = el;
        this.backTo = params.backTo || null;
        if (params.create) {
            const b = newBilan(params.interventionId);
            if (params.dossier) { const p = params.dossier; b.dossierId = p.id; b.victime.nom = p.nom || ''; b.victime.prenom = p.prenom || ''; b.victime.sexe = p.sexe || ''; b.victime.telephone = p.telephone || ''; b.mhtta.a = p.allergies || ''; b.mhtta.m = p.antecedents || ''; }
            return this.wizard(b);
        }
        this.landing();
    },
    landing() {
        this.el.innerHTML = `<div class="bilan-land">
            <div class="big-ico"><i class="fa-solid fa-file-waveform"></i></div>
            <h2>GESTION DES BILANS SECOURISTES</h2><p class="muted">Bilan dématérialisé, transmis au CTA et consultable par la régulation médicale.</p>
            <div class="choices">
                <button class="bilan-choice" id="bl-new"><i class="fa-solid fa-plus" style="color:var(--ok)"></i><b>Créer un bilan</b><small>Nouvelle fiche victime</small></button>
                <button class="bilan-choice" id="bl-load"><i class="fa-solid fa-magnifying-glass" style="color:var(--main)"></i><b>Charger une fiche</b><small>Consulter les bilans</small></button>
            </div>
            <button class="link" data-go="home">Retour accueil</button></div>`;
        $('[data-go]', this.el).onclick = () => go('home');
        $('#bl-new', this.el).onclick = () => { const v = myVehicle(); this.wizard(newBilan(v?.intervention)); };
        $('#bl-load', this.el).onclick = () => this.list();
    },
    async list() {
        this.el.innerHTML = `
            <div class="page-head"><h2>Bilans transmis</h2><div class="actions"><input class="inp" id="bl-s" placeholder="Victime, N° intervention, auteur..." style="width:calc(280 * var(--px));height:calc(30 * var(--px))"><button class="btn" id="bl-back"><i class="fa-solid fa-arrow-left"></i>Retour</button></div></div>
            <div class="card scroll" style="flex:1"><table class="table"><thead><tr><th>Date</th><th>Victime</th><th>Intervention</th><th>Auteur</th></tr></thead><tbody id="bl-b"></tbody></table></div>`;
        $('#bl-back', this.el).onclick = () => this.landing();
        const load = async () => {
            const r = await api('bilans', { search: $('#bl-s', this.el).value });
            $('#bl-b', this.el).innerHTML = A(r?.rows).map(b => `<tr class="click" data-bl="${b.id}"><td>${fmtDT(b.created_at)}</td><td><b>${esc(b.victime)}</b></td><td>${esc(b.numero || '—')}</td><td>${esc(b.author)}</td></tr>`).join('') || `<tr><td colspan="4">${emptyState('fa-file-circle-xmark', 'Aucun bilan')}</td></tr>`;
            $$('[data-bl]', this.el).forEach(tr => tr.onclick = () => openBilanView(Number(tr.dataset.bl)));
        };
        let t; $('#bl-s', this.el).oninput = () => { clearTimeout(t); t = setTimeout(load, 300); };
        load();
    },
    wizard(data) {
        this.data = data;
        this.tab = 0;
        this.el.innerHTML = `
            <div class="wiz-bar"><i class="fa-solid fa-file-waveform"></i><h3>FICHE BILAN NUMÉRIQUE</h3>
                <button class="btn sm wz-w" id="wz-reg"><i class="fa-solid fa-phone"></i>Appeler le régulateur</button>
                <button class="btn sm wz-w" id="wz-cancel">Annuler</button>
                <button class="btn sm wz-w" id="wz-send"><i class="fa-solid fa-paper-plane"></i>Transmettre</button></div>
            <div class="wiz-tabs six">${['1. Identité', '2. Constantes', '3. Lésions', '4. Antécédents', '5. Calculateurs', '6. Kardex & soins'].map((t, k) => `<button class="wiz-tab" data-tab="${k}">${t}</button>`).join('')}</div>
            <div class="wiz-body" id="wz-body"></div>`;
        $$('[data-tab]', this.el).forEach(b => b.onclick = () => { this.tab = Number(b.dataset.tab); this.renderTab(); });
        $('#wz-cancel', this.el).onclick = async () => { if (await confirmBox('<b>Annuler le bilan</b><br>Les informations saisies seront perdues.', 'Abandonner')) { if (this.backTo) { const b = this.backTo; this.backTo = null; go(b.page, b.params); } else this.landing(); } };
        $('#wz-reg', this.el).onclick = () => this.callRegulator();
        $('#wz-send', this.el).onclick = () => this.send();
        this.renderTab();
    },
    renderTab() {
        $$('[data-tab]', this.el).forEach(b => b.classList.toggle('on', Number(b.dataset.tab) === this.tab));
        const body = $('#wz-body', this.el), d = this.data;
        body.scrollTop = 0;
        if (this.tab === 0) {
            const inters = S.live.interventions;
            body.innerHTML = `
                <div class="fieldset"><div class="sec-title">Contexte d'intervention</div>
                    <div class="grid3" style="margin-bottom:calc(10 * var(--px))">
                        <div class="field"><label>Intervention liée</label><select class="inp" id="bz-inter"><option value="">— Aucune —</option>${inters.map(i => `<option value="${i.id}" ${Number(d.interventionId) === i.id ? 'selected' : ''}>${esc(i.numero)} — ${esc(i.motif)}</option>`).join('')}</select></div>
                        <div class="field"><label>Motif principal</label><input class="inp" data-b="situation.motif"></div>
                        <div class="field"><label>Lieu</label><input class="inp" data-b="situation.lieu"></div>
                    </div>
                    <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Type d'intervention</label><div class="chips" id="bz-type">${BILAN_TYPES.map(t => `<button class="chip ${d.situation.type === t ? 'on' : ''}" data-t="${t}">${t}</button>`).join('')}</div></div>
                    <div class="field"><label>Circonstances</label><textarea class="inp" rows="3" data-b="situation.circonstances" placeholder="Que s'est-il passé ? Cinétique, témoins..."></textarea></div>
                </div>
                <div class="fieldset"><div class="sec-title">Identité victime (recherche BDD) <span class="muted" style="font-weight:600;text-transform:none;letter-spacing:0;margin-left:calc(6 * var(--px))">(X si inconnue)</span>
                    <button class="btn sm soft-red" id="bz-near" style="margin-left:auto"><i class="fa-solid fa-person-rays"></i>Victime à proximité</button></div>
                    <div class="field" style="margin-bottom:calc(10 * var(--px));position:relative"><label>Rechercher un citoyen (nom, prénom)</label><input class="inp" id="bz-cs" placeholder="Taper pour chercher dans la base..."><div class="cs-res" id="bz-csr"></div></div>
                    ${d.dossierId ? `<div class="info-box" style="margin-bottom:calc(10 * var(--px))"><i class="fa-solid fa-folder-open"></i> Dossier patient N° ${String(d.dossierId).padStart(5, '0')} lié à ce bilan</div>` : ''}
                    <div class="grid3" style="margin-bottom:calc(10 * var(--px))">
                        <div class="field"><label>Nom</label><input class="inp" data-b="victime.nom" placeholder="NOM"></div>
                        <div class="field"><label>Prénom</label><input class="inp" data-b="victime.prenom"></div>
                        <div class="field"><label>Âge (ans)</label><input class="inp" type="number" min="0" max="120" data-b="victime.age"></div>
                    </div>
                    <div class="grid3">
                        <div class="field"><label>Sexe</label><select class="inp" data-b="victime.sexe"><option value="">—</option><option>Homme</option><option>Femme</option></select></div>
                        <div class="field"><label>Téléphone</label><input class="inp" data-b="victime.telephone"></div>
                        <div class="field"><label>Personne à prévenir</label><input class="inp" data-b="victime.prevenir"></div>
                    </div>
                </div>`;
            bind(body, d);
            $('#bz-inter', body).onchange = e => {
                d.interventionId = e.target.value ? Number(e.target.value) : null;
                const i = interById(d.interventionId);
                if (i) { d.situation.motif = d.situation.motif || i.motif; d.situation.lieu = d.situation.lieu || i.adresse || ''; this.renderTab(); }
            };
            $$('[data-t]', body).forEach(b => b.onclick = () => { d.situation.type = d.situation.type === b.dataset.t ? '' : b.dataset.t; $$('[data-t]', body).forEach(x => x.classList.toggle('on', x.dataset.t === d.situation.type)); });
            const fill = p => { d.victime.nom = (p.lastname || '').toUpperCase(); d.victime.prenom = p.firstname || ''; if (p.dob || p.dateofbirth) { const y = String(p.dob || p.dateofbirth).match(/(\d{4})/); if (y) d.victime.age = String(new Date().getFullYear() - Number(y[1])); } if (p.sex) d.victime.sexe = /^f/i.test(p.sex) ? 'Femme' : 'Homme'; if (p.phone_number) d.victime.telephone = p.phone_number; this.renderTab(); toast('Identité renseignée', 'info'); };
            $('#bz-near', body).onclick = async () => {
                const r = await api('nearbyPlayers');
                const list = A(r?.list);
                if (!list.length) return toast('Aucune victime à proximité.', 'warning');
                if (list.length === 1) return fill({ ...list[0], lastname: list[0].lastname || (list[0].name || '').split(' ').slice(1).join(' '), firstname: list[0].firstname || (list[0].name || '').split(' ')[0] });
                const m = modal({ title: 'Victimes à proximité', size: 'sm', body: list.map((p, k) => `<div class="person" style="cursor:pointer" data-np="${k}"><i class="fa-solid fa-user-injured"></i><div class="nm"><b>${esc(p.name)}</b><small>À ${p.dist} m</small></div></div>`).join('') });
                $$('[data-np]', m.el).forEach(b => b.onclick = () => { const p = list[Number(b.dataset.np)]; m.close(); fill({ ...p, lastname: p.lastname || (p.name || '').split(' ').slice(1).join(' '), firstname: p.firstname || (p.name || '').split(' ')[0] }); });
            };
            let ct; $('#bz-cs', body).oninput = e => {
                clearTimeout(ct);
                ct = setTimeout(async () => {
                    const r = await api('citizenSearch', { search: e.target.value });
                    const rows = A(r?.rows);
                    $('#bz-csr', body).innerHTML = rows.map((p, k) => `<button data-cs="${k}"><b>${esc((p.lastname || '').toUpperCase())} ${esc(p.firstname || '')}</b><small>${esc(p.dateofbirth || '')}</small></button>`).join('');
                    $$('[data-cs]', body).forEach(b => b.onclick = () => fill(rows[Number(b.dataset.cs)]));
                }, 300);
            };
        } else if (this.tab === 1) {
            const c = d.constantes;
            const opt = (arr, v) => arr.map(x => `<option ${x === v ? 'selected' : ''}>${x}</option>`).join('');
            body.innerHTML = `
                <div class="fieldset"><div class="sec-title">Paramètres physiologiques <span class="muted" style="margin-left:auto;font-weight:600;text-transform:none;letter-spacing:0">Heure de prise <input class="inp" data-b="constantes.heure" style="width:calc(80 * var(--px));height:calc(26 * var(--px));display:inline-block;margin-left:calc(6 * var(--px))"></span></div>
                    <div class="vital-grid">${VITALS.map(v => `<div class="vital" style="--vc:${v.c}" data-vt="${v.k}"><div class="vh"><i class="fa-solid ${v.icon}"></i>${v.l}</div>
                        <input type="number" step="any" data-b="constantes.${v.k}" placeholder="—"><span class="rg">${v.u} · norme ${v.min} – ${v.max}</span></div>`).join('')}</div></div>
                <div class="fieldset"><div class="sec-title">Tension artérielle</div>
                    <div class="ta-box"><div class="vital" style="--vc:#d42a2a" data-vt="tas"><div class="vh">Systolique (SYS)</div><input type="number" data-b="constantes.tas" placeholder="—"><span class="rg">mmHg · 90 – 140</span></div>
                        <span class="ta-sep">/</span>
                        <div class="vital" style="--vc:#d42a2a" data-vt="tad"><div class="vh">Diastolique (DIA)</div><input type="number" data-b="constantes.tad" placeholder="—"><span class="rg">mmHg · 60 – 90</span></div></div></div>
                <div class="fieldset"><div class="sec-title">Score de Glasgow (GCS) & état neurologique</div>
                    <div class="gcs" style="margin-bottom:calc(10 * var(--px))">
                        <div class="field"><label>Ouverture des yeux (Y)</label><select class="inp" data-b="constantes.gcs_y">${[[4, 'Spontanée'], [3, 'À la demande'], [2, 'À la douleur'], [1, 'Aucune']].map(([n, l]) => `<option value="${n}">${n} — ${l}</option>`).join('')}</select></div>
                        <div class="field"><label>Réponse verbale (V)</label><select class="inp" data-b="constantes.gcs_v">${[[5, 'Orientée'], [4, 'Confuse'], [3, 'Inappropriée'], [2, 'Incompréhensible'], [1, 'Aucune']].map(([n, l]) => `<option value="${n}">${n} — ${l}</option>`).join('')}</select></div>
                        <div class="field"><label>Réponse motrice (M)</label><select class="inp" data-b="constantes.gcs_m">${[[6, 'Obéit'], [5, 'Orientée'], [4, 'Évitement'], [3, 'Flexion stéréotypée'], [2, 'Extension'], [1, 'Aucune']].map(([n, l]) => `<option value="${n}">${n} — ${l}</option>`).join('')}</select></div>
                        <div class="gcs-total" id="bz-gcs"><b>15</b><small>GCS / 15</small></div>
                    </div>
                    <div class="grid3">
                        <div class="field"><label>Conscience</label><select class="inp" data-b="constantes.conscience">${opt(['Conscient', 'Obnubilé', 'Perte de connaissance initiale', 'Inconscient'], c.conscience)}</select></div>
                        <div class="field"><label>Pupilles</label><select class="inp" data-b="constantes.pupilles">${opt(['Normales, réactives', 'Myosis', 'Mydriase', 'Asymétriques', 'Aréactives'], c.pupilles)}</select></div>
                        <div class="field"><label>Peau</label><select class="inp" data-b="constantes.peau">${opt(['Normale', 'Pâle', 'Marbrures', 'Cyanose', 'Sueurs', 'Chaude / rouge'], c.peau)}</select></div>
                    </div></div>`;
            const refresh = () => {
                VITALS.forEach(v => $(`[data-vt="${v.k}"]`, body).classList.toggle('alert', outOfRange(c[v.k], v)));
                $('[data-vt="tas"]', body).classList.toggle('alert', outOfRange(c.tas, TA.tas));
                $('[data-vt="tad"]', body).classList.toggle('alert', outOfRange(c.tad, TA.tad));
                const g = Number(c.gcs_y) + Number(c.gcs_v) + Number(c.gcs_m);
                const box = $('#bz-gcs', body);
                box.querySelector('b').textContent = g;
                box.style.background = g >= 15 ? 'var(--ok)' : g >= 9 ? 'var(--warn)' : 'var(--bad)';
            };
            bind(body, d, refresh);
            refresh();
        } else if (this.tab === 2) {
            body.innerHTML = `<div class="les-grid">
                <div class="fieldset" style="margin:0"><div class="sec-title">Localisation <span class="muted" style="margin-left:auto;font-weight:600;text-transform:none;letter-spacing:0">Cliquez sur une zone du corps</span></div>
                    <div class="body-wrap" id="bz-body"><div class="body-view"><span class="cap">FACE</span>${bodySvg('front', d.lesions)}</div><div class="body-view"><span class="cap">DOS</span>${bodySvg('back', d.lesions)}</div></div>
                    <div class="chips" style="margin-top:calc(10 * var(--px));justify-content:center">${LESIONS.map(l => `<span class="chip" style="cursor:default"><i style="width:calc(9 * var(--px));height:calc(9 * var(--px));border-radius:2px;background:${l.color}"></i>${l.label}</span>`).join('')}</div></div>
                <div class="fieldset" style="margin:0;display:flex;flex-direction:column"><div class="sec-title">Liste des lésions <span class="count">${d.lesions.length}</span></div>
                    <div class="scroll" style="flex:1">${d.lesions.map((l, k) => `<div class="les-item"><span class="sw" style="background:${lesionOf(l.type).color}"></span><span class="zn">${esc(l.label)}</span><span class="ty" style="background:${lesionOf(l.type).color}">${esc(lesionOf(l.type).label)}</span><button class="x-btn" data-rl="${k}"><i class="fa-solid fa-xmark"></i></button></div>`).join('') || emptyState('fa-person', 'Aucune lésion signalée')}</div>
                    ${d.lesions.length ? `<button class="btn sm" id="bz-clear" style="margin-top:calc(8 * var(--px))"><i class="fa-solid fa-eraser"></i>Effacer tout</button>` : ''}</div></div>`;
            $$('[data-rl]', body).forEach(b => b.onclick = () => { d.lesions.splice(Number(b.dataset.rl), 1); this.renderTab(); });
            const clr = $('#bz-clear', body); if (clr) clr.onclick = () => { d.lesions = []; this.renderTab(); };
            $$('.z', body).forEach(z => z.addEventListener('click', e => {
                $$('.les-pop', body).forEach(p => p.remove());
                const wrap = $('#bz-body', body), rect = wrap.getBoundingClientRect(), sc = 1;
                const pop = document.createElement('div');
                pop.className = 'les-pop';
                pop.style.left = `${Math.min((e.clientX - rect.left) / sc + 8, rect.width / sc - 190)}px`;
                pop.style.top = `${Math.min((e.clientY - rect.top) / sc - 10, rect.height / sc - 250)}px`;
                pop.innerHTML = `<div class="t">${esc(z.dataset.label)}</div>${LESIONS.map(l => `<button data-lt="${l.id}"><i style="background:${l.color}"></i>${l.label}</button>`).join('')}`;
                wrap.appendChild(pop);
                $$('[data-lt]', pop).forEach(b => b.onclick = ev => { ev.stopPropagation(); d.lesions.push({ zone: z.dataset.zone, label: z.dataset.label, type: b.dataset.lt }); this.renderTab(); });
                e.stopPropagation();
            }));
            body.onclick = e => { if (!e.target.closest('.les-pop')) $$('.les-pop', body).forEach(p => p.remove()); };
        } else if (this.tab === 3) {
            const rows = [['M', 'Maladies connues', 'm'], ['H', 'Hospitalisations / opérations', 'h'], ['T', 'Traitements en cours', 't'], ['T', 'Traumatismes récents / toxiques', 't2'], ['A', 'Allergies', 'a']];
            body.innerHTML = `
                <div class="fieldset"><div class="sec-title">Antécédents — historique médical (M.H.T.T.A)</div>
                    ${rows.map(([L_, l, k]) => `<div class="mhtta-row ${k === 'a' ? 'allergy' : ''}"><span class="letter" ${k === 'a' ? 'style="background:var(--bad)"' : ''}>${L_}</span><div class="field"><label>${l}</label><input class="inp" data-b="mhtta.${k}" placeholder="RAS"></div></div>`).join('')}</div>`;
            bind(body, d);
        } else if (this.tab === 4) {
            body.innerHTML = `
                <div class="fieldset"><div class="sec-title"><i class="fa-solid fa-calculator"></i>Toolbox médicale — scores & calculs</div>
                    <p class="muted" style="font-size:calc(11 * var(--px));margin-bottom:calc(10 * var(--px))">Sélectionnez un outil, le résultat sera ajouté au bilan.</p>
                    <div class="calc-grid">${CALCS.map(c => `<button class="calc-card" data-calc="${c.id}"><span class="ic"><i class="fa-solid ${c.icon}"></i></span><b>${esc(c.label)}</b><small>${esc(c.sub)}</small></button>`).join('')}</div></div>
                <div class="fieldset"><div class="sec-title">Résultats de calcul enregistrés <span class="count">${d.calculs.length}</span></div>
                    ${d.calculs.map((c, k) => `<div class="les-item"><span class="sw" style="background:var(--main)"></span><span class="zn">${esc(c.label)}</span><span style="flex:1;font-size:calc(11 * var(--px))">${esc(c.detail || '')}</span><span class="ty" style="background:var(--main)">${esc(c.result)}</span><button class="x-btn" data-rc="${k}"><i class="fa-solid fa-xmark"></i></button></div>`).join('') || emptyState('fa-circle-info', 'Aucun calcul enregistré')}</div>`;
            $$('[data-calc]', body).forEach(b => b.onclick = () => openCalc(b.dataset.calc, d, () => this.renderTab()));
            $$('[data-rc]', body).forEach(b => b.onclick = () => { d.calculs.splice(Number(b.dataset.rc), 1); this.renderTab(); });
        } else {
            const nowHM = () => { const x = new Date(); return `${pad(x.getHours())}:${pad(x.getMinutes())}`; };
            body.innerHTML = `
                <div class="fieldset"><div class="sec-title"><i class="fa-solid fa-pen"></i>Kardex — administration médicamenteuse</div>
                    <p class="muted" style="font-size:calc(11 * var(--px));margin-bottom:calc(8 * var(--px))">Tracez chaque administration : molécule, dose, voie, heure et agent.</p>
                    <div class="kx-form"><div class="field"><label>Molécule</label><input class="inp" id="kx-m" placeholder="Tapez ou choisissez..." list="kx-list"><datalist id="kx-list">${MOLECULES.map(x => `<option value="${esc(x)}">`).join('')}</datalist></div>
                        <div class="field"><label>Dose</label><input class="inp" id="kx-d" placeholder="Ex : 1 g"></div>
                        <div class="field"><label>Voie</label><select class="inp" id="kx-v">${VOIES.map(v => `<option>${esc(v)}</option>`).join('')}</select></div>
                        <button class="btn primary" id="kx-add"><i class="fa-solid fa-plus"></i>Ajouter</button></div>
                    <table class="table mini" style="margin-top:calc(8 * var(--px))"><thead><tr><th>Heure</th><th>Molécule</th><th>Dose</th><th>Voie</th><th>Agent</th><th></th></tr></thead>
                        <tbody>${d.kardex.map((k, i) => `<tr><td><b>${esc(k.h)}</b></td><td>${esc(k.m)}</td><td>${esc(k.d)}</td><td>${esc(k.v)}</td><td>${esc(k.a)}</td><td style="text-align:right"><button class="x-btn" data-kx="${i}"><i class="fa-solid fa-xmark"></i></button></td></tr>`).join('') || `<tr><td colspan="6" class="muted" style="text-align:center">Aucune administration tracée.</td></tr>`}</tbody></table></div>
                <div class="fieldset"><div class="sec-title">Gestes & soins réalisés</div>
                    <div class="gestes">${GESTES.map(g => `<label class="check ${d.gestes.includes(g) ? 'on' : ''}"><input type="checkbox" data-g="${esc(g)}" ${d.gestes.includes(g) ? 'checked' : ''}>${esc(g)}</label>`).join('')}</div></div>
                <div class="fieldset"><div class="sec-title">Observations, soins & gestes techniques</div>
                    <div class="field" style="margin-bottom:calc(10 * var(--px))"><textarea class="inp" rows="3" data-b="observations" placeholder="Pose VVP, immobilisation, oxygénothérapie, défibrillation, gestes de réanimation..."></textarea></div>
                    <div class="grid2"><div class="field"><label>Devenir de la victime</label><select class="inp" data-b="devenir"><option value="">—</option>${DEVENIRS.map(x => `<option>${esc(x)}</option>`).join('')}</select></div>
                        <div class="field"><label>Destination / service</label><input class="inp" data-b="destination" placeholder="Ex : ${esc(S.cfg.medical?.HospitalName || 'Hôpital')} — Urgences"></div></div></div>`;
            bind(body, d);
            $('#kx-add', body).onclick = () => {
                const m_ = $('#kx-m', body).value.trim();
                if (!m_) return toast('Indiquez la molécule.', 'warning');
                d.kardex.push({ h: nowHM(), m: m_, d: $('#kx-d', body).value.trim(), v: $('#kx-v', body).value, a: S.me.name });
                this.renderTab();
            };
            $$('[data-kx]', body).forEach(b => b.onclick = () => { d.kardex.splice(Number(b.dataset.kx), 1); this.renderTab(); });
            $$('[data-g]', body).forEach(c => c.onchange = () => {
                const g = c.dataset.g;
                if (c.checked) { if (!d.gestes.includes(g)) d.gestes.push(g); } else d.gestes = d.gestes.filter(x => x !== g);
                c.closest('.check').classList.toggle('on', c.checked);
            });
        }
    },
    async callRegulator() {
        const d = this.data, c = d.constantes;
        const g = Number(c.gcs_y) + Number(c.gcs_v) + Number(c.gcs_m);
        const vict = `${d.victime.nom || 'X'} ${d.victime.prenom || ''}`.trim();
        const msg = `${d.situation.motif || d.situation.type || 'Bilan'} — ${vict}${d.victime.age ? ', ' + d.victime.age + ' ans' : ''}. FC ${c.fc || '?'} FR ${c.fr || '?'} SpO2 ${c.spo2 || '?'} TA ${c.tas || '?'}/${c.tad || '?'} GCS ${g}.`;
        const txt = await promptBox('Appeler le régulateur (15)', 'Message transmis au CRRA 15', msg, true);
        if (txt === null) return;
        result(await api('callRegulator', { message: txt || msg, street: d.situation.lieu }), 'Demande transmise au régulateur (15)');
    },
    async send() {
        const d = this.data;
        if (!d.victime.nom.trim() && !d.victime.prenom.trim()) {
            if (!await confirmBox('Aucune identité victime renseignée. Transmettre en victime « X (inconnue) » ?', 'Transmettre')) return;
        }
        const r = await api('saveBilan', { data: d });
        if (result(r, 'Bilan transmis')) { if (this.backTo) { const b = this.backTo; this.backTo = null; go(b.page, b.params); } else this.landing(); }
    },
};

function bilanViewHtml(b) {
    const d = b.data || {};
    const c = d.constantes || {}, v = d.victime || {}, s = d.situation || {}, m = d.mhtta || {};
    const g = Number(c.gcs_y || 0) + Number(c.gcs_v || 0) + Number(c.gcs_m || 0);
    const vit = [...VITALS.map(x => [x.l, c[x.k], x.u, outOfRange(c[x.k], x)]), ['TA', c.tas || c.tad ? `${c.tas || '—'}/${c.tad || '—'}` : '', 'mmHg', outOfRange(c.tas, TA.tas) || outOfRange(c.tad, TA.tad)], ['Glasgow', g || '', '/15', g && g < 15]];
    return `
        <div class="bv-head"><div><h2>${esc(b.victime)}</h2><div class="muted" style="font-size:calc(11 * var(--px));font-weight:600;margin-top:calc(3 * var(--px))">${esc(v.age ? v.age + ' ans' : '')} ${esc(v.sexe || '')} ${v.telephone ? '· ' + esc(v.telephone) : ''} ${v.prevenir ? '· À prévenir : ' + esc(v.prevenir) : ''}</div></div>
            <div style="text-align:right;font-size:calc(11 * var(--px))"><b>${esc(b.numero ? 'Intervention ' + b.numero : 'Hors intervention')}</b><br><span class="muted">${fmtDT(b.created_at)} — ${esc(b.author)}</span></div></div>
        <div style="display:grid;grid-template-columns:1fr calc(260 * var(--px));gap:calc(16 * var(--px))">
            <div>
                <div class="bv-sec"><h4>Situation</h4><div class="info-box"><b>${esc(s.motif || '—')}</b>${s.type ? ` · ${esc(s.type)}` : ''}${s.lieu ? `\n${esc(s.lieu)}` : ''}${s.circonstances ? `\n\n${esc(s.circonstances)}` : ''}</div></div>
                <div class="bv-sec"><h4>Constantes ${c.heure ? `(${esc(c.heure)})` : ''}</h4><div class="bv-vitals">${vit.map(([l, val, u, al]) => `<div class="${al ? 'al' : ''}"><small>${esc(l)}</small><b>${val !== '' && val !== undefined ? esc(val) : '—'}</b> <span class="muted" style="font-size:calc(9 * var(--px))">${esc(u)}</span></div>`).join('')}</div>
                    <div class="muted" style="font-size:calc(11 * var(--px));margin-top:calc(6 * var(--px))">Conscience : <b>${esc(c.conscience || '—')}</b> · Pupilles : <b>${esc(c.pupilles || '—')}</b> · Peau : <b>${esc(c.peau || '—')}</b></div></div>
                <div class="bv-sec"><h4>M.H.T.T.A</h4><div class="info-box">M : ${esc(m.m || 'RAS')}\nH : ${esc(m.h || 'RAS')}\nT : ${esc(m.t || 'RAS')}\nT : ${esc(m.t2 || 'RAS')}\n<b style="color:var(--bad)">A : ${esc(m.a || 'RAS')}</b></div></div>
                ${A(d.calculs).length ? `<div class="bv-sec"><h4>Scores & calculs</h4>${A(d.calculs).map(x => `<div class="les-item"><span class="zn">${esc(x.label)}</span><span style="flex:1;font-size:calc(11 * var(--px))">${esc(x.detail || '')}</span><span class="ty" style="background:var(--main)">${esc(x.result)}</span></div>`).join('')}</div>` : ''}
                ${A(d.kardex).length ? `<div class="bv-sec"><h4>Kardex</h4><table class="table mini"><thead><tr><th>Heure</th><th>Molécule</th><th>Dose</th><th>Voie</th><th>Agent</th></tr></thead><tbody>${A(d.kardex).map(k => `<tr><td>${esc(k.h)}</td><td>${esc(k.m)}</td><td>${esc(k.d)}</td><td>${esc(k.v)}</td><td>${esc(k.a)}</td></tr>`).join('')}</tbody></table></div>` : ''}
                <div class="bv-sec"><h4>Gestes réalisés</h4><div class="chips">${A(d.gestes).map(x => `<span class="chip on">${esc(x)}</span>`).join('') || '<span class="muted">Aucun</span>'}</div></div>
                <div class="bv-sec"><h4>Observations & devenir</h4><div class="info-box">${esc(d.observations || '—')}\n\n<b>Devenir :</b> ${esc(d.devenir || '—')}${d.destination ? ` — ${esc(d.destination)}` : ''}</div></div>
            </div>
            <div><div class="bv-sec"><h4>Lésions</h4><div class="body-wrap" style="gap:calc(10 * var(--px));margin-bottom:calc(8 * var(--px))">${bodySvg('front', d.lesions, true, true)}${bodySvg('back', d.lesions, true, true)}</div>
                ${A(d.lesions).map(l => `<div class="les-item"><span class="sw" style="background:${lesionOf(l.type).color}"></span><span class="zn">${esc(l.label)}</span><span class="ty" style="background:${lesionOf(l.type).color}">${esc(lesionOf(l.type).label)}</span></div>`).join('') || '<div class="muted" style="font-size:calc(11 * var(--px))">Aucune lésion.</div>'}</div></div>
        </div>`;
}

async function openBilanView(id) {
    const r = await api('bilan', { id });
    if (!r?.ok) return toast('Bilan introuvable.', 'error');
    const m = modal({ title: '<i class="fa-solid fa-file-waveform"></i> Fiche bilan secouriste', size: 'xl', body: bilanViewHtml(r.bilan), foot: '<button class="btn primary" data-x2>Fermer</button>' });
    $('[data-x2]', m.el).onclick = () => m.close();
}

const MOLECULES = ['Paracétamol', 'Morphine', 'Adrénaline', 'Amiodarone', 'Salbutamol', 'Furosémide', 'Dérivés nitrés (spray)', 'Glucose G30', 'Glucose G10', 'Naloxone', 'Midazolam', 'Kétamine', 'Acide tranexamique', 'Oxygène', 'NaCl 0,9 %', 'Ringer lactate', 'Aspirine', 'Héparine', 'Méthoxyflurane', 'Hydroxocobalamine (Cyanokit)'];
const CALCS = [
    { id: 'gcs', icon: 'fa-brain', label: 'Glasgow (GCS)', sub: 'Y + V + M (3 à 15)' },
    { id: 'wallace', icon: 'fa-fire', label: 'Règle de Wallace', sub: 'Surface brûlée (%)' },
    { id: 'apgar', icon: 'fa-baby', label: 'Score d\'Apgar', sub: 'Nouveau-né (0 à 10)' },
    { id: 'fast', icon: 'fa-face-frown-open', label: 'Échelle FAST', sub: 'Suspicion d\'AVC' },
    { id: 'timi', icon: 'fa-heart-crack', label: 'Score TIMI', sub: 'Douleur thoracique (0 à 7)' },
    { id: 'pedia', icon: 'fa-weight-scale', label: 'Doses pédia/kg', sub: 'Valeurs indicatives (RP)' },
];
function openCalc(id, bilan, done) {
    const def = CALCS.find(c => c.id === id);
    let body = '', compute = () => null;
    const sel = (k, opts) => `<select class="inp" data-k="${k}">${opts.map(([v, l]) => `<option value="${v}">${v} — ${esc(l)}</option>`).join('')}</select>`;
    if (id === 'gcs') {
        body = `<div class="grid3"><div class="field"><label>Yeux (Y)</label>${sel('y', [[4, 'Spontanée'], [3, 'À la demande'], [2, 'À la douleur'], [1, 'Aucune']])}</div>
            <div class="field"><label>Verbale (V)</label>${sel('v', [[5, 'Orientée'], [4, 'Confuse'], [3, 'Inappropriée'], [2, 'Incompréhensible'], [1, 'Aucune']])}</div>
            <div class="field"><label>Motrice (M)</label>${sel('m', [[6, 'Obéit'], [5, 'Orientée'], [4, 'Évitement'], [3, 'Flexion'], [2, 'Extension'], [1, 'Aucune']])}</div></div>`;
        compute = v => { const t = +v.y + +v.v + +v.m; return { result: `${t}/15`, detail: `Y${v.y} V${v.v} M${v.m} — ${t <= 8 ? 'coma (≤ 8)' : t < 13 ? 'altération modérée' : 'légère / normale'}` }; };
    } else if (id === 'wallace') {
        const z = [['tete', 'Tête et cou', 9], ['msd', 'Membre sup. droit', 9], ['msg', 'Membre sup. gauche', 9], ['ta', 'Tronc antérieur', 18], ['tp', 'Tronc postérieur', 18], ['mid', 'Membre inf. droit', 18], ['mig', 'Membre inf. gauche', 18], ['per', 'Périnée', 1]];
        body = `<div class="gestes" style="grid-template-columns:1fr 1fr">${z.map(([k, l, p]) => `<label class="check"><input type="checkbox" data-w="${p}" data-l="${esc(l)}">${esc(l)} <b style="margin-left:auto">${p} %</b></label>`).join('')}</div>
            <div class="field" style="margin-top:calc(8 * var(--px))"><label>Ajustement manuel (%)</label><input class="inp" type="number" data-k="adj" value="0"></div>`;
        compute = (v, root) => { const on = $$('[data-w]', root).filter(c => c.checked); const t = on.reduce((s, c) => s + Number(c.dataset.w), 0) + Number(v.adj || 0); return { result: `${t} %`, detail: on.map(c => c.dataset.l).join(', ') + (t >= 20 ? ' — brûlé grave' : '') }; };
    } else if (id === 'apgar') {
        const c = [['f', 'Fréquence cardiaque', [[0, 'Absente'], [1, '< 100'], [2, '≥ 100']]], ['r', 'Respiration', [[0, 'Absente'], [1, 'Faible / irrégulière'], [2, 'Bonne, cri']]], ['t', 'Tonus', [[0, 'Flasque'], [1, 'Flexion légère'], [2, 'Mouvements actifs']]], ['re', 'Réactivité', [[0, 'Nulle'], [1, 'Grimace'], [2, 'Cri vigoureux']]], ['co', 'Coloration', [[0, 'Bleue / pâle'], [1, 'Extrémités bleues'], [2, 'Rose']]]];
        body = `<div class="grid2">${c.map(([k, l, o]) => `<div class="field"><label>${l}</label>${sel(k, o.slice().reverse())}</div>`).join('')}</div>`;
        compute = v => { const t = ['f', 'r', 't', 're', 'co'].reduce((s, k) => s + Number(v[k]), 0); return { result: `${t}/10`, detail: t >= 7 ? 'Normal' : t >= 4 ? 'Détresse modérée' : 'Détresse sévère — réanimation' }; };
    } else if (id === 'fast') {
        body = `<div class="gestes" style="grid-template-columns:1fr">${[['F', 'Face — asymétrie du visage'], ['A', 'Arm — faiblesse d\'un bras'], ['S', 'Speech — trouble de la parole']].map(([k, l]) => `<label class="check"><input type="checkbox" data-f="${k}">${esc(l)}</label>`).join('')}</div>
            <div class="field" style="margin-top:calc(8 * var(--px))"><label>Time — heure de début des signes</label><input class="inp" data-k="time" placeholder="HH:MM"></div>`;
        compute = (v, root) => { const on = $$('[data-f]', root).filter(c => c.checked).map(c => c.dataset.f); return { result: on.length ? 'POSITIF' : 'Négatif', detail: `${on.join(' + ') || 'aucun signe'}${v.time ? ' — début ' + v.time : ''}${on.length ? ' — alerte filière AVC' : ''}` }; };
    } else if (id === 'timi') {
        const it = ['Âge ≥ 65 ans', '≥ 3 facteurs de risque coronarien', 'Sténose coronaire connue ≥ 50 %', 'Prise d\'aspirine < 7 jours', '≥ 2 épisodes angineux < 24 h', 'Modification du segment ST', 'Élévation des marqueurs cardiaques'];
        body = `<div class="gestes" style="grid-template-columns:1fr">${it.map(l => `<label class="check"><input type="checkbox" data-ti>${esc(l)}</label>`).join('')}</div>`;
        compute = (v, root) => { const t = $$('[data-ti]', root).filter(c => c.checked).length; return { result: `${t}/7`, detail: t <= 2 ? 'Risque faible' : t <= 4 ? 'Risque intermédiaire' : 'Risque élevé' }; };
    } else {
        body = `<div class="field"><label>Poids de l'enfant (kg)</label><input class="inp" type="number" min="1" max="60" data-k="kg" value="10"></div><div id="pd-out" class="info-box" style="margin-top:calc(10 * var(--px))"></div>
            <p class="muted" style="font-size:calc(10 * var(--px));margin-top:calc(6 * var(--px))">Valeurs indicatives pour le jeu de rôle — à valider par la régulation médicale.</p>`;
        const lines = kg => [['Paracétamol', `${Math.round(kg * 15)} mg`], ['Adrénaline (ACR)', `${Math.round(kg * 10)} µg`], ['Remplissage NaCl 0,9 %', `${Math.round(kg * 20)} mL`], ['Glucose G10', `${Math.round(kg * 2)} mL`], ['Énergie défibrillation', `${Math.round(kg * 4)} J`]];
        compute = v => { const kg = Math.max(1, Number(v.kg) || 0); return { result: `${kg} kg`, detail: lines(kg).map(l => `${l[0]} ${l[1]}`).join(' · ') }; };
        setTimeout(() => { const r = $('#pd-out'); const inp = $('[data-k="kg"]'); const upd = () => { const kg = Math.max(1, Number(inp.value) || 0); r.innerHTML = lines(kg).map(l => `<div style="display:flex;justify-content:space-between"><span>${l[0]}</span><b>${l[1]}</b></div>`).join(''); }; inp.oninput = upd; upd(); }, 0);
    }
    const m = modal({ title: `<i class="fa-solid ${def.icon}"></i> ${esc(def.label)}`, size: 'sm', body: `${body}<div class="calc-res" id="calc-r"></div>`, foot: '<button class="btn" data-c>Fermer</button><button class="btn primary" data-ok><i class="fa-solid fa-floppy-disk"></i>Enregistrer au bilan</button>' });
    const vals = () => { const v = {}; $$('[data-k]', m.el).forEach(e => v[e.dataset.k] = e.value); return v; };
    const upd = () => { const r = compute(vals(), m.el); $('#calc-r', m.el).innerHTML = r ? `<b>${esc(r.result)}</b><span>${esc(r.detail || '')}</span>` : ''; };
    m.el.addEventListener('input', upd); m.el.addEventListener('change', upd); upd();
    $('[data-c]', m.el).onclick = () => m.close();
    $('[data-ok]', m.el).onclick = () => { const r = compute(vals(), m.el); bilan.calculs.push({ id, label: def.label, ...r }); m.close(); done(); toast('Résultat ajouté au bilan', 'success'); };
}

const DOC_TYPES = {
    priseencharge: { label: 'Attestation de prise en charge', icon: 'fa-file-signature' },
    decharge: { label: 'Refus de transport / décharge', icon: 'fa-file-circle-xmark' },
    note: { label: 'Note de service', icon: 'fa-note-sticky' },
    ordonnance: { label: 'Ordonnance', icon: 'fa-prescription', medical: true },
    certificat: { label: 'Certificat médical', icon: 'fa-stethoscope', medical: true },
    hospitalisation: { label: 'Hospitalisation', icon: 'fa-bed-pulse', medical: true },
};
const docTypesFor = () => Object.entries(DOC_TYPES).filter(([, t]) => !t.medical || S.me.canMedical);

Pages.patients = {
    mount(el) {
        this.el = el;
        if (!(S.me.canPatients || S.me.canMedical)) { el.innerHTML = emptyState('fa-lock', 'Accès réservé.'); return; }
        this.sel = null;
        el.innerHTML = `
            <div class="page-head"><h2>Patients & bilans <small>Dossiers et bilans transmis</small></h2></div>
            <div class="pt-grid">
                <div class="pt-left"><div class="input-group"><input class="inp" id="md-s" placeholder="Nom, prénom, téléphone..."><button class="btn primary" id="md-new" title="Nouveau dossier"><i class="fa-solid fa-plus"></i></button></div>
                    <div class="scroll" id="md-list" style="flex:1;margin-top:calc(8 * var(--px))"></div></div>
                <div class="card pt-main" id="md-main"></div>
            </div>`;
        let t; $('#md-s', el).oninput = () => { clearTimeout(t); t = setTimeout(() => this.loadList(), 300); };
        $('#md-new', el).onclick = () => this.dossierForm(null);
        this.loadList();
        this.renderMain(null);
    },
    async loadList() {
        const r = await api('dossiers', { search: $('#md-s', this.el).value });
        const rows = A(r?.rows);
        $('#md-list', this.el).innerHTML = rows.map(p => `<div class="pt-item ${p.id === this.sel ? 'on' : ''}" data-pt="${p.id}"><b>${esc(p.nom)} ${esc(p.prenom)}</b><small>${esc(p.dob || '—')} · Dossier #${p.id}</small></div>`).join('')
            || `<div class="empty" style="padding:calc(18 * var(--px))">Aucun dossier patient enregistré</div>`;
        $$('[data-pt]', this.el).forEach(b => b.onclick = () => this.open(Number(b.dataset.pt)));
    },
    async open(id) {
        this.sel = id;
        $$('[data-pt]', this.el).forEach(b => b.classList.toggle('on', Number(b.dataset.pt) === id));
        const r = await api('dossier', { id });
        if (!r?.ok) return toast('Dossier introuvable.', 'error');
        this.cur = { dossier: r.dossier, documents: A(r.documents), bilans: A(r.bilans) };
        this.renderMain(this.cur);
    },
    renderMain(c) {
        const main = $('#md-main', this.el);
        if (!c) { main.innerHTML = `<div class="iv-empty"><span><i class="fa-solid fa-folder-open"></i></span><b>Aucun dossier sélectionné</b><p>Choisissez un patient dans la liste ou créez un nouveau dossier. Accès limité : identité et consultation des bilans.</p></div>`; return; }
        const d = c.dossier;
        main.innerHTML = `
            <div class="pt-head"><div><h2>${esc(d.nom)} ${esc(d.prenom)}</h2>
                <div class="muted" style="font-size:calc(10.5 * var(--px));margin-top:2px">Dossier #${d.id} · mis à jour le ${fmtDT(d.created_at)} <span class="tag ok" style="margin-left:calc(6 * var(--px))"><i></i>Dossier du citoyen</span></div>
                <div class="pt-meta"><div><small>Date de naissance</small><b>${esc(d.dob || '—')}</b></div><div><small>Sexe</small><b>${esc(d.sexe || '—')}</b></div><div><small>Téléphone</small><b>${esc(d.telephone || '—')}</b></div><div><small>Groupe sanguin</small><b>${esc(d.groupe || '—')}</b></div></div></div>
                <div class="actions"><button class="btn sm" id="md-edit"><i class="fa-solid fa-pen"></i>Modifier</button></div></div>
            ${d.allergies || d.antecedents ? `<div class="grid2" style="margin-bottom:calc(12 * var(--px))"><div class="field"><label>Allergies</label><div class="info-box allergy">${esc(d.allergies || 'Aucune connue')}</div></div><div class="field"><label>Antécédents</label><div class="info-box">${esc(d.antecedents || '—')}</div></div></div>` : ''}
            <div class="card pt-sec"><div class="dhead"><b><i class="fa-solid fa-folder"></i> Documents (${c.documents.length})</b><button class="btn sm primary" id="md-doc"><i class="fa-solid fa-plus"></i>Rédiger un document</button></div>
                ${c.documents.map(doc => `<div class="doc-item" data-dv="${doc.id}"><i class="ic fa-solid ${DOC_TYPES[doc.type]?.icon || 'fa-file'}"></i><div style="flex:1"><b>${esc(DOC_TYPES[doc.type]?.label || doc.type)}</b><small>Par ${esc(doc.doctor)} — ${fmtDT(doc.created_at)}</small></div><i class="fa-solid fa-chevron-right muted"></i></div>`).join('') || '<div class="empty" style="padding:calc(12 * var(--px))">Aucun document.</div>'}</div>
            <div class="card pt-sec"><div class="dhead"><b><i class="fa-solid fa-file-waveform"></i> Bilans (${c.bilans.length})</b><button class="btn sm primary" id="md-bilan"><i class="fa-solid fa-plus"></i>Nouveau bilan</button></div>
                ${c.bilans.map(b => `<div class="doc-item" data-bl="${b.id}" style="border-left-color:var(--main)"><i class="ic fa-solid fa-file-waveform" style="background:var(--soft);color:var(--main)"></i><div style="flex:1"><b>Bilan ${esc(b.numero || '')}</b><small>${esc(b.author)} — ${fmtDT(b.created_at)}</small></div></div>`).join('') || '<div class="empty" style="padding:calc(12 * var(--px))">Aucun bilan.</div>'}</div>`;
        $('#md-edit', main).onclick = () => this.dossierForm(d);
        $('#md-doc', main).onclick = () => this.pickDocType();
        $('#md-bilan', main).onclick = () => go('bilan', { create: true, interventionId: myVehicle()?.intervention || null, dossier: d, backTo: { page: 'patients', params: {} } });
        $$('[data-dv]', main).forEach(b => b.onclick = () => { const doc = c.documents.find(x => x.id === Number(b.dataset.dv)); this.docView(doc, d); });
        $$('[data-bl]', main).forEach(b => b.onclick = () => openBilanView(Number(b.dataset.bl)));
    },
    pickDocType() {
        const m = modal({ title: 'Rédiger un document', size: 'sm', body: `<div class="pick-list">${docTypesFor().map(([k, t]) => `<button class="pick-row" data-dt="${k}"><span class="ico"><i class="fa-solid ${t.icon}"></i></span><span class="bd"><b>${esc(t.label)}</b></span></button>`).join('')}</div>` });
        $$('[data-dt]', m.el).forEach(b => b.onclick = () => { m.close(); this.docForm(b.dataset.dt); });
    },
    dossierForm(d) {
        const med = S.cfg.medical || {};
        const f = d ? clone(d) : { nom: '', prenom: '', dob: '', sexe: '', groupe: '', telephone: '', allergies: '', antecedents: '' };
        const m = modal({
            title: d ? 'Modifier le dossier' : 'Nouveau dossier patient',
            body: `${d ? '' : `<div class="field" style="margin-bottom:calc(12 * var(--px));position:relative"><div class="input-group"><span class="btn ghost" style="pointer-events:none"><i class="fa-solid fa-id-card"></i></span><input class="inp" id="df-cs" placeholder="Rechercher un citoyen (carte d'identité)..."></div><div class="cs-res" id="df-csr"></div></div>`}
                <div class="sec-title">Identité</div>
                <div class="grid2" style="margin-bottom:calc(10 * var(--px))">
                    <div class="field"><label>Nom</label><input class="inp" data-b="nom" ${d ? 'readonly' : ''}></div>
                    <div class="field"><label>Prénom</label><input class="inp" data-b="prenom" ${d ? 'readonly' : ''}></div></div>
                <div class="grid4" style="margin-bottom:calc(10 * var(--px))">
                    <div class="field"><label>Date de naissance</label><input class="inp" data-b="dob" placeholder="JJ/MM/AAAA"></div>
                    <div class="field"><label>Sexe</label><select class="inp" data-b="sexe"><option value="">—</option><option>Homme</option><option>Femme</option></select></div>
                    <div class="field"><label>Groupe sanguin</label><select class="inp" data-b="groupe"><option value="">—</option>${A(med.BloodGroups).map(g => `<option>${esc(g)}</option>`).join('')}</select></div>
                    <div class="field"><label>Téléphone</label><input class="inp" data-b="telephone"></div></div>
                <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Allergies</label><textarea class="inp" rows="2" data-b="allergies"></textarea></div>
                <div class="field"><label>Antécédents</label><textarea class="inp" rows="3" data-b="antecedents"></textarea></div>`,
            foot: `<button class="btn" data-c>Annuler</button><button class="btn primary" data-ok>Enregistrer</button>`,
        });
        bind(m.el, f);
        const cs = $('#df-cs', m.el);
        if (cs) {
            let t; cs.oninput = () => {
                clearTimeout(t);
                t = setTimeout(async () => {
                    const r = await api('citizenSearch', { search: cs.value });
                    const rows = A(r?.rows);
                    $('#df-csr', m.el).innerHTML = rows.map((p, k) => `<button data-cs="${k}"><b>${esc((p.lastname || '').toUpperCase())} ${esc(p.firstname || '')}</b><small>${esc(p.dateofbirth || '')}</small></button>`).join('');
                    $$('[data-cs]', m.el).forEach(b => b.onclick = () => {
                        const p = rows[Number(b.dataset.cs)];
                        Object.assign(f, { nom: (p.lastname || '').toUpperCase(), prenom: p.firstname || '', dob: p.dateofbirth || '', sexe: p.sex ? (/^f/i.test(p.sex) ? 'Femme' : 'Homme') : '', telephone: p.phone_number || f.telephone });
                        ['nom', 'prenom', 'dob', 'sexe', 'telephone'].forEach(k => { const e = $(`[data-b="${k}"]`, m.el); if (e) e.value = f[k]; });
                        $('#df-csr', m.el).innerHTML = '';
                    });
                }, 300);
            };
        }
        $('[data-c]', m.el).onclick = () => m.close();
        $('[data-ok]', m.el).onclick = async () => {
            const r = await api(d ? 'updateDossier' : 'createDossier', f);
            if (result(r, d ? 'Dossier mis à jour' : 'Dossier créé')) { m.close(); await this.loadList(); this.open(d ? d.id : r.id); }
        };
    },
    docForm(type) {
        const med = S.cfg.medical || {};
        const t = DOC_TYPES[type];
        const nowStr = (() => { const x = new Date(); return `${pad(x.getDate())}/${pad(x.getMonth() + 1)}/${x.getFullYear()} ${pad(x.getHours())}:${pad(x.getMinutes())}`; })();
        const f = { lieu: med.DefaultLocation || '', service: A(med.Services)[0] || '', renouvellement: 'Non', date: nowStr, devenir: 'Transporté à l\'hôpital', remise: 'Remis en main propre à la victime' };
        const fields = {
            priseencharge: `<div class="grid2" style="margin-bottom:calc(10 * var(--px))"><div class="field"><label>Date de la prise en charge</label><input class="inp" data-b="date"></div><div class="field"><label>Lieu</label><input class="inp" data-b="lieu"></div></div>
                <div class="grid2" style="margin-bottom:calc(10 * var(--px))"><div class="field"><label>Nature de l'intervention</label><input class="inp" data-b="nature" placeholder="Malaise, AVP, incendie..."></div>
                <div class="field"><label>Devenir de la victime</label><select class="inp" data-b="devenir"><option>Transporté à l'hôpital</option><option>Laissé sur place</option><option>Pris en charge par le SMUR</option><option>Remis aux forces de l'ordre</option><option>Refus de transport</option></select></div></div>
                <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Remise du document</label><select class="inp" data-b="remise"><option>Remis en main propre à la victime</option><option>Remis à un proche</option><option>Ne pas remettre d'exemplaire (dossier seulement)</option></select></div>
                <div class="field"><label>Observations</label><textarea class="inp" rows="3" data-b="observations"></textarea></div>`,
            decharge: `<div class="grid2" style="margin-bottom:calc(10 * var(--px))"><div class="field"><label>Date</label><input class="inp" data-b="date"></div><div class="field"><label>Lieu</label><input class="inp" data-b="lieu"></div></div>
                <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Soins / transport refusés</label><input class="inp" data-b="refus" placeholder="Transport vers les urgences..."></div>
                <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Risques expliqués à la victime</label><textarea class="inp" rows="3" data-b="risques"></textarea></div>
                <div class="field"><label>Témoin</label><input class="inp" data-b="temoin"></div>`,
            ordonnance: `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Prescriptions relatives à une affection de longue durée (ALD)</label><textarea class="inp" rows="2" data-b="ald" placeholder="Laisser vide si néant"></textarea></div>
                <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Liste des médicaments / soins (une ligne par prescription)</label><textarea class="inp" rows="6" data-b="medicaments" placeholder="Paracétamol 1 g — 1 cp x3/jour pendant 5 jours"></textarea></div>
                <div class="field"><label>Renouvellement</label><select class="inp" data-b="renouvellement"><option>Non</option><option>1 fois</option><option>2 fois</option><option>3 fois</option></select></div>`,
            certificat: `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Constatations</label><textarea class="inp" rows="6" data-b="constatations"></textarea></div>
                <div class="grid2"><div class="field"><label>ITT (jours)</label><input class="inp" type="number" min="0" data-b="itt" placeholder="0"></div><div class="field"><label>Lieu</label><input class="inp" data-b="lieu"></div></div>`,
            hospitalisation: `<div class="grid2" style="margin-bottom:calc(10 * var(--px))"><div class="field"><label>Service</label><select class="inp" data-b="service">${A(med.Services).map(s => `<option>${esc(s)}</option>`).join('')}</select></div>
                <div class="field"><label>Durée prévisionnelle</label><input class="inp" data-b="duree" placeholder="Ex : 48 h"></div></div>
                <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Motif d'hospitalisation</label><input class="inp" data-b="motif"></div>
                <div class="field"><label>Observations</label><textarea class="inp" rows="5" data-b="observations"></textarea></div>`,
            note: `<div class="grid2" style="margin-bottom:calc(10 * var(--px))"><div class="field"><label>Objet</label><input class="inp" data-b="titre"></div><div class="field"><label>Destinataire</label><input class="inp" data-b="destinataire" placeholder="Service, médecin..."></div></div>
                <div class="field"><label>Contenu</label><textarea class="inp" rows="8" data-b="contenu"></textarea></div>`,
        };
        f.doctor = t.medical ? `${med.DoctorPrefix || 'Dr.'} ${S.me.name}` : `${S.me.gradeLabel || ''} ${S.me.name}`.trim();
        const m = modal({
            title: `Nouveau — ${t.label}`,
            body: `${fields[type]}<div class="field" style="margin-top:calc(10 * var(--px))"><label>Signataire</label><input class="inp" data-b="doctor"></div>`,
            foot: `<button class="btn" data-c>Annuler</button><button class="btn primary" data-ok><i class="fa-solid fa-signature"></i>Signer et enregistrer</button>`,
        });
        bind(m.el, f);
        $('[data-c]', m.el).onclick = () => m.close();
        $('[data-ok]', m.el).onclick = async () => {
            const doctor = f.doctor; delete f.doctor;
            const r = await api('addDocument', { dossierId: this.cur.dossier.id, type, data: f, doctor });
            if (result(r, 'Document validé et archivé')) { m.close(); this.open(this.cur.dossier.id); }
            else f.doctor = doctor;
        };
    },
    docView(doc, d) {
        const med = S.cfg.medical || {};
        const x = doc.data || {};
        const zone = (title, content) => `<div class="zone"><div class="zt">${title}</div>${content ? esc(content) : '<div class="neant">NÉANT</div>'}</div>`;
        let title = DOC_TYPES[doc.type]?.label.toUpperCase(), sub = '', bodyHtml = '';
        if (doc.type === 'ordonnance') {
            sub = 'Ordonnance bizone';
            bodyHtml = zone('Prescriptions relatives au traitement de l\'affection de longue durée reconnue (liste ou hors liste)', x.ald)
                + zone('Prescriptions SANS RAPPORT avec l\'affection de longue durée', A((x.medicaments || '').split('\n').filter(Boolean)).map(l => '• ' + l).join('\n'))
                + `<div style="font-size:calc(10.5 * var(--px));margin-bottom:calc(10 * var(--px))">Renouvellement : <b>${esc(x.renouvellement || 'Non')}</b></div>`;
        } else if (doc.type === 'certificat') {
            sub = 'Certificat médical initial';
            bodyHtml = `<p style="font-size:calc(11.5 * var(--px));line-height:1.6;margin-bottom:calc(10 * var(--px))">Je soussigné(e), ${esc(doc.doctor)}, certifie avoir examiné ce jour ${esc(d.prenom)} ${esc(d.nom)}, né(e) le ${esc(d.dob || '—')}, et avoir constaté :</p>`
                + zone('Constatations', x.constatations)
                + `<p style="font-size:calc(11.5 * var(--px))">Incapacité totale de travail (ITT) : <b>${esc(x.itt || '0')} jour(s)</b> sauf complications.</p><p style="font-size:calc(10 * var(--px));color:#555;margin-top:calc(6 * var(--px))">Certificat établi à la demande de l'intéressé(e) et remis en main propre.</p>`;
        } else if (doc.type === 'priseencharge') {
            sub = 'Attestation de prise en charge';
            bodyHtml = `<p style="font-size:calc(11.5 * var(--px));line-height:1.6;margin-bottom:calc(10 * var(--px))">Je soussigné(e), ${esc(doc.doctor)}, atteste que ${esc(d.prenom)} ${esc(d.nom)} a été pris(e) en charge le ${esc(x.date || fmtDT(doc.created_at))} à ${esc(x.lieu || '')} pour : <b>${esc(x.nature || '—')}</b>.</p>`
                + `<p style="font-size:calc(11.5 * var(--px));margin-bottom:calc(8 * var(--px))">Devenir : <b>${esc(x.devenir || '—')}</b></p>` + zone('Observations', x.observations)
                + `<p style="font-size:calc(10 * var(--px));color:#555">${esc(x.remise || '')}</p>`;
        } else if (doc.type === 'decharge') {
            sub = 'Refus de soins / de transport';
            bodyHtml = `<p style="font-size:calc(11.5 * var(--px));line-height:1.6;margin-bottom:calc(10 * var(--px))">Je soussigné(e) ${esc(d.prenom)} ${esc(d.nom)}, né(e) le ${esc(d.dob || '—')}, refuse : <b>${esc(x.refus || 'le transport')}</b>, malgré les explications qui m'ont été données sur les risques encourus.</p>`
                + zone('Risques expliqués', x.risques) + `<p style="font-size:calc(11 * var(--px))">Témoin : <b>${esc(x.temoin || '—')}</b></p>`;
        } else if (doc.type === 'hospitalisation') {
            sub = `Bulletin d'hospitalisation — Service ${esc(x.service || '')}`;
            bodyHtml = `<p style="font-size:calc(11.5 * var(--px));margin-bottom:calc(8 * var(--px))">Motif : <b>${esc(x.motif || '—')}</b> · Durée prévisionnelle : <b>${esc(x.duree || '—')}</b></p>` + zone('Observations', x.observations);
        } else {
            sub = x.destinataire ? `À l'attention de : ${esc(x.destinataire)}` : 'Note interne';
            bodyHtml = `<p style="font-size:calc(12 * var(--px));font-weight:700;margin-bottom:calc(8 * var(--px))">Objet : ${esc(x.titre || '—')}</p>` + zone('', x.contenu);
        }
        const m = modal({
            title: `<i class="fa-solid ${DOC_TYPES[doc.type]?.icon}"></i> ${esc(DOC_TYPES[doc.type]?.label)} — ${esc(d.nom)} ${esc(d.prenom)}`, size: 'wide', light: true,
            body: `<div style="background:#5a554c;padding:calc(20 * var(--px));border-radius:calc(8 * var(--px))"><div class="paper">
                <div class="ph">${DOC_TYPES[doc.type]?.medical ? `<div><b>${esc(med.HospitalName || '')}</b><br>${esc(med.HospitalAddress || '')}<br>Service : ${esc(x.service || 'Urgences / SMUR')}</div>
                    <div style="text-align:right"><b>${esc(doc.doctor)}</b><br>Médecin<br>N° RPPS ${String(1000000 + doc.id * 7919).slice(0, 7)}</div>` : `<div><b>${esc(jobCfg(S.me.jobKey).label || '')}</b><br>${esc(jobCfg(S.me.jobKey).staLabel || '')}</div><div style="text-align:right"><b>${esc(doc.doctor)}</b></div>`}</div>
                <div class="ptitle">${title}</div><div class="psub">${sub}</div>
                <div class="ppat">Patient : <b>${esc(d.nom)} ${esc(d.prenom)}</b> — né(e) le ${esc(d.dob || '—')} — Dossier N° ${String(d.id).padStart(5, '0')}</div>
                ${bodyHtml}
                <div class="pfoot"><div class="sign">Fait à ${esc(x.lieu || med.DefaultLocation || '')}, le ${fmtDate(doc.created_at)} à ${fmtTime(doc.created_at)}<div class="sg">${esc(doc.doctor)}</div></div></div>
                <div class="stamp">${esc((DOC_TYPES[doc.type]?.medical ? med.HospitalName : jobCfg(S.me.jobKey).label || '').toUpperCase())}</div>
            </div></div>`,
            foot: `${S.me.isManager ? '<button class="btn" data-del style="color:var(--bad)"><i class="fa-solid fa-trash"></i>Supprimer</button>' : ''}<span style="flex:1"></span><button class="btn primary" data-x2>Fermer</button>`,
        });
        $('[data-x2]', m.el).onclick = () => m.close();
        const del = $('[data-del]', m.el);
        if (del) del.onclick = async () => { if (await confirmBox('Supprimer ce document ?', 'Supprimer')) { if (result(await api('deleteDocument', { id: doc.id }), 'Document supprimé')) { m.close(); this.open(d.id); } } };
    },
};
