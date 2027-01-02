'use strict';

const IN_GAME = typeof GetParentResourceName === 'function';
const RES = IN_GAME ? GetParentResourceName() : 'shado_pv';
const SHEET_W = 794;

const $ = (sel, root = document) => root.querySelector(sel);

function icon(name, cls = '') {
    const NS = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(NS, 'svg');
    svg.setAttribute('class', `ic ${cls}`.trim());
    const use = document.createElementNS(NS, 'use');
    use.setAttribute('href', `#i-${name}`);
    svg.append(use);
    return svg;
}

function initials(name) {
    const parts = String(name || '').trim().split(/\s+/).filter(Boolean);
    if (!parts.length) return '?';
    return ((parts[0][0] || '') + (parts.length > 1 ? parts[parts.length - 1][0] : '')).toUpperCase();
}

(() => { const orig = Element.prototype.replaceChildren; Element.prototype.replaceChildren = function (...n) { return orig.apply(this, n.flat(Infinity).filter((x) => x != null && x !== false)); }; })();

function h(tag, attrs, ...children) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
        if (v == null || v === false) continue;
        if (k === 'class') el.className = v;
        else if (k === 'value') el.value = v;
        else if (k === 'style') el.style.cssText = v;
        else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
        else el.setAttribute(k, v === true ? '' : v);
    }
    for (const c of children.flat(Infinity)) {
        if (c == null || c === false) continue;
        el.append(c instanceof Node ? c : document.createTextNode(String(c)));
    }
    return el;
}

async function post(endpoint, body) {
    const pend = window.__draftPending;
    window.__draftPending = null;
    const r = await postRaw(endpoint, body);
    if (pend && !(r && r.error)) { try { localStorage.removeItem(pend); } catch (e) { } }
    return r;
}

async function postRaw(endpoint, body) {
    if (!IN_GAME) return Mock.handle(endpoint, body || {});
    try {
        const res = await fetch(`https://${RES}/${endpoint}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(body || {}),
        });
        return (await res.json()) || {};
    } catch (e) {
        return { error: 'Erreur de communication.' };
    }
}

async function api(name, payload) {
    const res = (await post('request', { name, payload })) || {};
    if (res.error) toast(res.error, 'error');
    return res;
}

const S = {
    mode: null,
    copy: false,
    config: null,
    me: null,
    perms: {},
    list: [],
    filters: { q: '', type: '', status: '', mine: false },
    current: null,
    editing: false,
    dirty: false,
};

let busy = false;

async function run(fn) {
    if (busy) return;
    busy = true;
    renderToolbar();
    try {
        await fn();
    } catch (e) {
        console.error(e);
        toast('Une erreur est survenue.', 'error');
    } finally {
        busy = false;
        renderToolbar();
    }
}

const typeOf = (key) => (S.config.types || []).find((t) => t.key === key);
function typeOptions(types, selected) {
    const groups = new Map();
    for (const t of types) {
        const cat = t.category || 'Autres';
        if (!groups.has(cat)) groups.set(cat, []);
        groups.get(cat).push(h('option', { value: t.key, selected: t.key === selected }, t.label));
    }
    return [...groups].map(([cat, opts]) => h('optgroup', { label: cat }, opts));
}

function markDirty() {
    if (S.dirty) return;
    S.dirty = true;
    renderToolbar();
}

const UNITS = ['zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf', 'dix', 'onze',
    'douze', 'treize', 'quatorze', 'quinze', 'seize', 'dix-sept', 'dix-huit', 'dix-neuf'];
const TENS = { 2: 'vingt', 3: 'trente', 4: 'quarante', 5: 'cinquante', 6: 'soixante' };
const MONTHS = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre',
    'octobre', 'novembre', 'décembre'];

function words(n) {
    if (n < 20) return UNITS[n];
    const t = Math.floor(n / 10);
    const u = n % 10;
    if (t === 7 || t === 9) {
        if (t === 7 && u === 1) return 'soixante et onze';
        return (t === 7 ? 'soixante-' : 'quatre-vingt-') + UNITS[10 + u];
    }
    if (t === 8) return u === 0 ? 'quatre-vingts' : 'quatre-vingt-' + UNITS[u];
    if (u === 0) return TENS[t];
    if (u === 1) return TENS[t] + ' et un';
    return TENS[t] + '-' + UNITS[u];
}

const feminine = (s) => s.replace(/(^|[\s-])un$/, '$1une');
const yearWords = (y) => (y >= 2000 && y < 2100 ? 'deux mil' + (y % 100 ? ' ' + words(y % 100) : '') : String(y));
const dayWords = (d) => (d === 1 ? 'premier' : words(d));

function hourWords(hh, mm) {
    let s;
    if (hh === 0) s = 'zéro heure';
    else if (hh === 1) s = 'une heure';
    else s = feminine(words(hh)) + ' heures';
    return mm ? `${s} ${feminine(words(mm))}` : s;
}

function dateParts(ts) {
    const d = ts ? new Date(ts * 1000) : new Date();
    const day = dayWords(d.getDate());
    const month = MONTHS[d.getMonth()];
    const year = yearWords(d.getFullYear());
    const hour = hourWords(d.getHours(), d.getMinutes());
    return {
        an: `L'An ${year}`,
        jour: `Le ${day} ${month}`,
        heure: `à ${hour}`,
        hourText: hour,
        dateText: `${day} ${month} ${year}`,
    };
}

function fmtDate(ts) {
    if (!ts) return '';
    const d = new Date(ts * 1000);
    const p = (n) => String(n).padStart(2, '0');
    return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}`;
}

const fill = (tpl, ctx) => String(tpl || '').replace(/\{(\w+)\}/g, (m, k) => (k in ctx ? ctx[k] : m));

const orgOf = (key) => S.config.orgs[key] || {};
const noEmoji = (s) => String(s || '').replace(/[\p{Extended_Pictographic}\u200D\uFE0F]/gu, '').trim();
const authorName = (pv) => String((pv.extra && pv.extra.authorName) || '').trim() || pv.author;
const authorGrade = (pv) => String((pv.extra && pv.extra.authorGrade) || '').trim() || noEmoji(pv.authorGrade);
const layoutOf = (key) => orgOf(key).layout || 'pn';
const STYLES = {
    pn: {
        head: '{qualite} {residence}.\nÉtant au service.',
        visas: (v) => `Vu ${v}.`,
        cadre: '{cadre}, sous le numéro de procédure {procedure}.',
        rapport: '',
        persiste: 'Lecture faite par {lui}-même, {civilite} {NOM} persiste et signe avec Nous le présent procès-verbal.',
        dont: 'Dont procès-verbal.',
        nous: 'Nous',
        locaux: 'dans nos locaux',
        service: 'notre service',
        patrouille: "Étant en patrouille, en tenue d'uniforme et à bord d'un véhicule sérigraphié,",
        pts: 'le service local de police technique',
        blesse: 'fonctionnaire de police',
        opjDe: 'au commissariat de',
    },
    pm: {
        head: '{qualite} {residence}.\nÉtant au service.',
        visas: (v) => `Vu ${v}.`,
        cadre: '{cadre}, sous le numéro de procédure {procedure}.',
        rapport: '',
        persiste: 'Lecture faite par {lui}-même, {civilite} {NOM} persiste et signe avec Nous le présent procès-verbal.',
        dont: 'Dont procès-verbal.',
        nous: 'Nous',
        locaux: 'dans nos locaux',
        service: 'notre service',
        patrouille: "Étant en patrouille, en tenue d'uniforme et à bord d'un véhicule sérigraphié,",
        pts: 'les services compétents',
        blesse: 'agent de police municipale',
        opjDe: 'au service de',
    },
    gn: {
        head: '',
        visas: (v) => `Vu ${v},`,
        cadre: '{cadre} sous le numéro de procédure {procedure},',
        rapport: 'Rapportons les opérations suivantes :',
        persiste: 'SUR LA CLÔTURE :\nAprès lecture faite par {lui}-même, {civilite} {NOM} y persiste et signe avec nous.',
        dont: '',
        nous: 'nous',
        locaux: 'au siège de notre unité',
        service: 'notre unité',
        patrouille: 'Étant en service de surveillance générale, revêtus de notre uniforme et à bord d’un véhicule sérigraphié,',
        pts: 'les techniciens en identification criminelle',
        blesse: 'militaire de la gendarmerie',
        opjDe: 'à la brigade de gendarmerie de',
    },
};

function templateFor(typeKey, orgKey) {
    const layout = layoutOf(orgKey);
    const custom = ((S.config.templates || {})[layout] || {})[typeKey];
    if (custom) return custom;
    const t = typeOf(typeKey);
    if (!t) return '';
    if (t.template) return t.template;
    const st = STYLES[layout] || STYLES.pn;
    const parts = [st.head];
    if (t.visas) parts.push(st.visas(t.visas));
    if (t.cadreLine !== false) parts.push(st.cadre);
    parts.push(st.rapport, t[layout] || t.body || '');
    if (t.closing === 'persiste') parts.push(st.persiste);
    else if (t.closing !== 'none') parts.push(st.dont);
    return parts.filter((s) => s && String(s).trim()).map((s) => String(s).trim()).join('\n');
}
const pvTypeLabel = (pv) => String((pv.extra && pv.extra.typeLabel) || '').trim() || (typeOf(pv.type) || {}).label || pv.type;
function sigLabel(pv, org) {
    const custom = String((pv && pv.extra && pv.extra.sigLabel) || '').trim();
    if (custom) return custom;
    const q = String((pv && pv.authorQualite) || '').trim();
    if (!q) return (org && org.signLabel) || "L'agent rédacteur";
    const low = q.charAt(0).toLowerCase() + q.slice(1);
    return /^[aeiouyhàâéèêîôû]/i.test(q) ? "L'" + low : 'Le ' + low;
}
const lowerFirst = (s) => (/^[A-ZÀ-Þ][a-zà-ÿ]/.test(s) ? s.charAt(0).toLowerCase() + s.slice(1) : s);
const fillAll = (tpl, ctx) => fill(fill(tpl, S.config.snippets || {}), ctx);
const cadreOf = (key) => (S.config.cadres || []).find((c) => c.key === key);

function buildContext(data, ts, orgKey) {
    const p = data.person || {};
    const x = data.extra || {};
    const fem = p.civilite === 'Mme';
    const org = orgOf(orgKey);
    const st = STYLES[org.layout] || STYLES.pn;
    const cadre = cadreOf(x.cadre) || cadreOf((typeOf(data.type) || {}).cadre) || (S.config.cadres || [])[0] || {};
    const blank = (v) => (v && String(v).trim() ? String(v).trim() : '..........');
    const d = dateParts(ts);
    return {
        cadre: String(x.cadreText || '').trim() || cadre.text || 'Agissant',
        cadre_art: cadre.art || '...',
        date_faits: blank(x.date_faits).replace(/^le\s+/i, ''),
        lieu_faits: blank(x.lieu_faits),
        vehicule: blank(x.vehicule),
        nous: st.nous,
        pts: st.pts,
        blesse: st.blesse,
        opj_de: st.opjDe,
        dans_locaux: st.locaux,
        service: st.service,
        patrouille: st.patrouille,
        lieu: org.place || '..........',
        agent: S.me.name,
        grade: S.me.gradeLabel || '',
        qualite: S.me.qualite || S.me.gradeLabel || '',
        residence: org.residence || '',
        procedure: blank(data.procedure),
        affaire: blank(data.affaire),
        infraction: lowerFirst(blank(data.infraction)),
        objet: data.objet || '',
        civilite: fem ? 'Madame' : 'Monsieur',
        nom: blank(p.nom),
        NOM: blank(p.nom).toUpperCase(),
        prenom: blank(p.prenom),
        naissance: blank(p.naissance),
        lieu_naissance: blank(p.lieu_naissance),
        nationalite: blank(p.nationalite),
        adresse: blank(p.adresse),
        profession: blank(p.profession),
        telephone: blank(p.telephone),
        e: fem ? 'e' : '',
        il: fem ? 'elle' : 'il',
        Il: fem ? 'Elle' : 'Il',
        lui: fem ? 'elle' : 'lui',
        heure: d.hourText,
        date: d.dateText,
    };
}

function objetFor(d) {
    const t = typeOf(d.type);
    const p = d.person || {};
    return fill(t ? t.objet || t.label : '', {
        civilite: p.civilite === 'Mme' ? 'Madame' : 'Monsieur',
        NOM: p.nom ? p.nom.toUpperCase() : 'X...',
        nom: p.nom || 'X...',
        prenom: p.prenom || '',
        infraction: d.infraction || '...',
    }).trim();
}

function personName(p) {
    if (!p || (!p.nom && !p.prenom)) return '';
    return `${p.civilite || ''} ${(p.nom || '').toUpperCase()} ${p.prenom || ''}`.replace(/\s+/g, ' ').trim();
}

const modalStack = [];

function openModal({ title, sub, body, foot, wide, onClose, icon: ic, tone }) {
    const layer = $('#modal-layer');
    const el = h('div', { class: 'modal' + (wide ? ' wide' : '') },
        h('div', { class: 'modal-head' },
            ic && h('div', { class: `modal-icon ${tone || ''}` }, icon(ic)),
            h('div', {},
                h('div', { class: 'modal-title' }, title),
                sub && h('div', { class: 'modal-sub' }, sub))),
        h('div', { class: 'modal-body' }, body),
        foot && h('div', { class: 'modal-foot' }, foot));
    const entry = { el, onClose, open: true };
    modalStack.forEach((m) => m.el.classList.add('hidden'));
    modalStack.push(entry);
    layer.append(el);
    layer.classList.remove('hidden');
    return entry;
}

function closeModal(entry) {
    entry = entry || modalStack[modalStack.length - 1];
    const i = modalStack.indexOf(entry);
    if (i < 0) return;
    modalStack.splice(i, 1);
    entry.open = false;
    entry.el.remove();
    if (modalStack.length) modalStack[modalStack.length - 1].el.classList.remove('hidden');
    else $('#modal-layer').classList.add('hidden');
    if (entry.onClose) entry.onClose();
}

function closeAllModals() {
    while (modalStack.length) closeModal();
}

function dialog(build) {
    return new Promise((resolve) => {
        let done = false;
        let entry = null;
        const finish = (value) => {
            if (done) return;
            done = true;
            if (entry && entry.open) closeModal(entry);
            resolve(value);
        };
        entry = openModal({
            ...build(finish),
            onClose: () => {
                if (!done) { done = true; resolve(null); }
            },
        });
    });
}

const button = (label, cls, onclick, attrs = {}) => h('button', { class: `btn ${cls || ''}`, onclick, ...attrs }, label);

function confirmDialog(title, text, okLabel = 'Confirmer', danger = false) {
    return dialog((finish) => ({
        title,
        icon: danger ? 'alert' : 'info',
        tone: danger ? 'danger' : '',
        body: h('div', { style: 'line-height:1.55;color:#394256' }, text),
        foot: [
            button('Annuler', 'ghost', () => finish(false)),
            button(okLabel, danger ? 'solid-danger' : 'primary', () => finish(true)),
        ],
    })).then((v) => v === true);
}

function pickNearby(title, sub, allowSelf = false) {
    return dialog((finish) => {
        const list = h('div', { class: 'players' }, h('div', { class: 'loading' }, 'Recherche des personnes à proximité…'));
        post('request', { name: 'nearby', payload: {} }).then((res) => {
            res = res || {};
            const players = res.players || [];
            if (res.error) list.replaceChildren(h('div', { class: 'muted-center' }, res.error));
            else {
                const rows = players.map((p) =>
                    h('div', { class: 'player', onclick: () => finish(p.id) },
                        h('div', { class: 'avatar' }, initials(p.name || 'Individu')),
                        h('div', { class: 'player-main' }, p.name || 'Individu', h('span', { class: 'player-id' }, `#${p.id}`)),
                        h('span', { class: 'player-dist' }, `${p.dist} m`)));
                if (allowSelf) {
                    rows.unshift(h('div', { class: 'player', onclick: () => finish('self') },
                        h('div', { class: 'avatar' }, icon('user')),
                        h('div', { class: 'player-main' }, 'Moi-même'),
                        h('span', { class: 'player-dist' }, 'mon inventaire')));
                }
                if (!rows.length) rows.push(h('div', { class: 'muted-center' }, 'Personne à proximité.'));
                list.replaceChildren(...rows);
            }
        });
        return {
            title,
            sub,
            icon: 'user-check',
            body: list,
            foot: [button('Annuler', 'ghost', () => finish(null))],
        };
    });
}

const needPersonSign = (t) => !!(S.perms && S.perms.personSignMandatory) || !t || t.personSign !== false;

function signaturePad(title, sub, legal) {
    return dialog((finish) => {
        const W = 500;
        const H = 190;
        const RATIO = 1.5;
        const canvas = h('canvas', { width: W * RATIO, height: H * RATIO, style: `width:${W}px;height:${H}px` });
        const ctx = canvas.getContext('2d');
        ctx.scale(RATIO, RATIO);
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';
        ctx.strokeStyle = ctx.fillStyle = '#1c3d91';
        ctx.lineWidth = 2.3;

        const ok = button([icon('check'), 'Valider la signature'], 'primary', () => finish(canvas.toDataURL('image/png')), { disabled: true });
        let drawing = false;
        let last = null;
        let lastMid = null;

        const pos = (e) => {
            const r = canvas.getBoundingClientRect();
            return { x: ((e.clientX - r.left) * W) / r.width, y: ((e.clientY - r.top) * H) / r.height };
        };
        canvas.addEventListener('pointerdown', (e) => {
            drawing = true;
            last = lastMid = pos(e);
            canvas.setPointerCapture(e.pointerId);
            ctx.beginPath();
            ctx.arc(last.x, last.y, 1.1, 0, Math.PI * 2);
            ctx.fill();
            ok.disabled = false;
        });
        canvas.addEventListener('pointermove', (e) => {
            if (!drawing) return;
            const p = pos(e);
            const mid = { x: (last.x + p.x) / 2, y: (last.y + p.y) / 2 };
            ctx.beginPath();
            ctx.moveTo(lastMid.x, lastMid.y);
            ctx.quadraticCurveTo(last.x, last.y, mid.x, mid.y);
            ctx.stroke();
            last = p;
            lastMid = mid;
        });
        const stop = () => { drawing = false; };
        canvas.addEventListener('pointerup', stop);
        canvas.addEventListener('pointercancel', stop);

        const clear = () => {
            ctx.clearRect(0, 0, W, H);
            ok.disabled = true;
        };

        return {
            title,
            sub,
            icon: 'pen',
            body: [h('div', { class: 'sigpad' }, canvas), legal && h('div', { class: 'sig-legal' }, legal)],
            foot: [
                button([icon('undo'), 'Effacer'], 'ghost', clear),
                h('div', { style: 'flex:1' }),
                button('Annuler', '', () => finish(null)),
                ok,
            ],
        };
    });
}

function detailsDialog(pv) {
    const creating = !pv;
    const org = S.config.orgs[S.me.org] || {};
    const allowed = S.config.types.filter((t) => !creating || (S.perms.types || []).includes(t.key));
    if (!allowed.length) {
        toast('Votre grade ne permet de rédiger aucun type de procès-verbal.', 'error');
        return Promise.resolve(null);
    }
    const d = creating
        ? {
            type: allowed[0].key,
            procedure: '',
            affaire: 'X...',
            infraction: '',
            objet: '',
            unit: org.unit || '',
            person: { civilite: 'M.', nationalite: 'française' },
            extra: { cadre: allowed[0].cadre || '' },
        }
        : {
            type: pv.type,
            procedure: pv.procedure || '',
            affaire: pv.affaire || '',
            infraction: pv.infraction || '',
            objet: pv.objet || '',
            unit: pv.unit || '',
            person: { civilite: 'M.', ...(pv.person || {}) },
            extra: { ...(pv.extra || {}) },
        };
    let objetTouched = !creating;
    let regenerate = false;

    return dialog((finish) => {
        const refs = {};
        const autoObjet = () => {
            if (objetTouched || !refs.objet) return;
            d.objet = objetFor(d);
            refs.objet.value = d.objet;
        };
        const field = (label, cls, el) => h('div', { class: `field ${cls}` }, h('label', {}, label), el);
        const txt = (obj, key, attrs = {}) => {
            const el = h('input', { type: 'text', value: obj[key] || '', ...attrs });
            el.addEventListener('input', () => {
                obj[key] = el.value;
                autoObjet();
            });
            refs[key] = el;
            return el;
        };

        const cadres = S.config.cadres || [];
        if (!d.extra.cadre && cadres[0]) d.extra.cadre = cadres[0].key;
        const labelOfType = (k) => (typeOf(k) || {}).label || '';
        const labelOfCadre = (k) => (cadreOf(k) || {}).label || '';
        const typeSel = h('input', { type: 'text', list: 'dl-types', maxlength: 80, autocomplete: 'off', value: d.extra.typeLabel || labelOfType(d.type), placeholder: 'Choisissez dans la liste ou écrivez votre intitulé' });
        const typeDl = h('datalist', { id: 'dl-types' }, allowed.map((t) => h('option', { value: t.label })));
        const cadreSel = h('input', { type: 'text', list: 'dl-cadres', maxlength: 160, autocomplete: 'off', value: d.extra.cadreText || labelOfCadre(d.extra.cadre), placeholder: 'Choisissez ou écrivez le cadre tel qu\'il apparaîtra' });
        const cadreDl = h('datalist', { id: 'dl-cadres' }, cadres.map((c) => h('option', { value: c.label })));
        cadreSel.addEventListener('input', () => {
            const v = cadreSel.value.trim();
            const hit = cadres.find((c) => c.label.toLowerCase() === v.toLowerCase());
            if (hit) { d.extra.cadre = hit.key; delete d.extra.cadreText; } else d.extra.cadreText = v;
        });
        typeSel.addEventListener('input', () => {
            const v = typeSel.value.trim();
            const hit = allowed.find((t) => t.label.toLowerCase() === v.toLowerCase());
            if (hit && (creating || hit.key === d.type)) {
                d.type = hit.key;
                delete d.extra.typeLabel;
                const t = typeOf(d.type);
                if (creating && t && t.cadre) { d.extra.cadre = t.cadre; delete d.extra.cadreText; cadreSel.value = labelOfCadre(t.cadre); }
            } else d.extra.typeLabel = v;
            autoObjet();
        });

        const civSel = h('select', {},
            h('option', { value: 'M.', selected: d.person.civilite !== 'Mme' }, 'Monsieur'),
            h('option', { value: 'Mme', selected: d.person.civilite === 'Mme' }, 'Madame'));
        civSel.addEventListener('change', () => {
            d.person.civilite = civSel.value;
            autoObjet();
        });
        refs.civilite = civSel;

        const objetEl = h('input', { type: 'text', value: d.objet, maxlength: 200 });
        objetEl.addEventListener('input', () => {
            objetTouched = true;
            d.objet = objetEl.value;
        });
        refs.objet = objetEl;

        const fetchBtn = button([icon('scan'), 'Relever une identité à proximité'], '', async () => {
            const target = await pickNearby("Relever l'identité", 'Choisissez la personne concernée.');
            if (target == null) return;
            const res = await api('identity', { target });
            if (!res.identity) return;
            for (const k of ['nom', 'prenom', 'naissance', 'telephone']) {
                d.person[k] = res.identity[k] || '';
                if (refs[k]) refs[k].value = d.person[k];
            }
            d.person.civilite = res.identity.civilite === 'Mme' ? 'Mme' : 'M.';
            civSel.value = d.person.civilite;
            autoObjet();
            toast('Identité relevée.', 'success');
        });

        const regen = h('input', { type: 'checkbox' });
        regen.addEventListener('change', () => { regenerate = regen.checked; });

        const body = h('div', { class: 'form-grid' },
            field('Type de procès-verbal', 'c4', [typeSel, typeDl]),
            field("Cadre d'enquête", 'c2', [cadreSel, cadreDl]),
            field('N° de procédure', 'c2', txt(d, 'procedure', { maxlength: 64, placeholder: 'Automatique si laissé vide' })),
            field('Affaire contre', 'c2', txt(d, 'affaire', { maxlength: 160, placeholder: 'X...' })),
            field('Infraction / qualification', 'c2', txt(d, 'infraction', { maxlength: 160, placeholder: 'Vol avec violence' })),
            field('Objet', 'c6', objetEl),
            h('div', { class: 'section-title' }, h('span', {}, 'Faits')),
            field('Date et heure des faits', 'c2', txt(d.extra, 'date_faits', { maxlength: 60, placeholder: '16/09/2026 vers 22h30' })),
            field('Lieu des faits', 'c4', txt(d.extra, 'lieu_faits', { maxlength: 160, placeholder: 'Avenue des Champs-Élysées, 75008 Paris' })),
            field('Véhicule (marque, modèle, immatriculation)', 'c6', txt(d.extra, 'vehicule', { maxlength: 120, placeholder: 'Karin Sultan grise immatriculée AB-123-CD' })),
            h('div', { class: 'section-title' }, h('span', {}, 'Personne concernée'), fetchBtn),
            field('Civilité', 'c2', civSel),
            field('Nom', 'c2', txt(d.person, 'nom', { maxlength: 60 })),
            field('Prénom', 'c2', txt(d.person, 'prenom', { maxlength: 60 })),
            field('Date de naissance', 'c2', txt(d.person, 'naissance', { maxlength: 20, placeholder: 'JJ/MM/AAAA' })),
            field('Lieu de naissance', 'c2', txt(d.person, 'lieu_naissance', { maxlength: 80 })),
            field('Nationalité', 'c2', txt(d.person, 'nationalite', { maxlength: 40 })),
            field('Adresse', 'c4', txt(d.person, 'adresse', { maxlength: 160 })),
            field('Téléphone', 'c2', txt(d.person, 'telephone', { maxlength: 30 })),
            field('Profession', 'c6', txt(d.person, 'profession', { maxlength: 80 })),
            !creating && h('label', { class: 'check', style: 'grid-column: span 6; margin-top: 6px' }, regen,
                'Régénérer le texte à partir du modèle (remplace le contenu actuel)'));

        autoObjet();

        return {
            title: creating ? 'Nouveau procès-verbal' : 'Informations du procès-verbal',
            sub: creating ? 'Le texte sera pré-rempli à partir du modèle choisi.' : `PV n° ${pv.number}`,
            icon: creating ? 'file' : 'info',
            wide: true,
            body,
            foot: [
                button('Annuler', 'ghost', () => finish(null)),
                button([icon(creating ? 'pen' : 'check'), creating ? 'Rédiger le procès-verbal' : 'Appliquer'], 'primary', () => {
                    if (!typeOf(d.type)) return toast('Choisissez un type de procès-verbal.', 'error');
                    finish({ ...d, regenerate });
                }),
            ],
        };
    });
}

function autoGrow(el) {
    el.style.height = 'auto';
    el.style.height = `${el.scrollHeight + 2}px`;
}

function renderBody(text) {
    const wrap = h('div', { class: 'body' });
    for (const raw of String(text || '').split('\n')) {
        const line = raw.trim();
        if (!line) continue;
        const span = h('span', {}, '---');
        let m;
        if ((m = line.match(/^(QUESTION|R[ÉE]PONSE)(\s*:)([\s\S]*)$/i))) {
            span.append(h('b', { class: 'u' }, m[1].toUpperCase()), m[2] + m[3]);
        } else if ((m = line.match(/^(SUR [^:]{1,60}:)([\s\S]*)$/))) {
            span.append(h('b', { class: 'u' }, m[1]), m[2]);
        } else if (/^[A-ZÀ-ÖØ-Þ0-9 '’°\-]{3,}:$/.test(line)) {
            span.append(h('b', { class: 'u' }, line));
        } else {
            span.append(line);
        }
        wrap.append(h('p', { class: 'ln' }, span));
    }
    return wrap;
}

function bodyEditor(pv) {
    const ta = h('textarea', {
        class: 'body-edit',
        id: 'body-edit',
        spellcheck: 'false',
        maxlength: S.config.maxContent || 30000,
        value: pv.content || '',
    });
    ta.addEventListener('input', () => {
        pv.content = ta.value;
        autoGrow(ta);
        markDirty();
    });
    return h('div', { class: 'body' }, ta,
        h('div', { class: 'edit-hint' },
            'Une ligne = un paragraphe. « QUESTION : », « RÉPONSE : » et « SUR ... : » sont mis en forme automatiquement. Ctrl+S pour enregistrer.'));
}

function stamp(org, pv) {
    const NS = 'http://www.w3.org/2000/svg';
    const s = (tag, attrs, ...kids) => {
        const el = document.createElementNS(NS, tag);
        for (const k in attrs) el.setAttribute(k, attrs[k]);
        el.append(...kids);
        return el;
    };
    const id = `stamp${pv.id}`;
    const color = '#1f3f98';
    const st = org.stamp || {};
    return h('div', { class: 'stamp' }, s('svg', { width: 150, height: 150, viewBox: '0 0 150 150' },
        s('defs', {},
            s('path', { id: `${id}t`, d: 'M 19 75 A 56 56 0 0 1 131 75' }),
            s('path', { id: `${id}b`, d: 'M 9 75 A 66 66 0 0 0 141 75' })),
        s('circle', { cx: 75, cy: 75, r: 72, fill: 'none', stroke: color, 'stroke-width': 3 }),
        s('circle', { cx: 75, cy: 75, r: 46, fill: 'none', stroke: color, 'stroke-width': 1.4 }),
        s('text', { fill: color, 'font-size': 11.5, 'font-weight': 700, 'font-family': 'Arial', 'letter-spacing': 0.8 },
            s('textPath', { href: `#${id}t`, startOffset: '50%', 'text-anchor': 'middle' }, st.top || '')),
        s('text', { fill: color, 'font-size': 10, 'font-weight': 700, 'font-family': 'Arial', 'letter-spacing': 0.8 },
            s('textPath', { href: `#${id}b`, startOffset: '50%', 'text-anchor': 'middle' }, st.bottom || '')),
        s('text', { x: 75, y: 78, 'text-anchor': 'middle', fill: color, 'font-size': 24, 'font-weight': 900, 'font-family': 'Arial' }, org.short || 'RF'),
        s('text', { x: 75, y: 96, 'text-anchor': 'middle', fill: color, 'font-size': 9, 'font-family': 'Arial' }, '★ ★ ★')));
}

function sigBox(sig, label, onEdit) {
    let content;
    if (!sig) content = h('div', { class: 'sig-empty' }, 'Non signé');
    else if (sig.refused) content = h('div', { class: 'sig-refused' }, 'A REFUSÉ DE SIGNER');
    else if (typeof sig.data === 'string' && sig.data.startsWith('data:image/png;base64,')) content = h('img', { src: sig.data, alt: '' });
    return h('div', { class: 'sig' },
        onEdit
            ? h('input', { class: 'sig-lbl sig-lbl-in', type: 'text', value: label, maxlength: 60, title: 'Modifiable : saisissez le libellé voulu (vide = automatique)', oninput: (e) => onEdit(e.target.value) })
            : h('div', { class: 'sig-lbl' }, label),
        h('div', { class: 'sig-box' }, content, sig && sig.name && h('div', { class: 'sig-name' }, sig.name)));
}

function buildSheet(pv, editable) {
    const org = S.config.orgs[pv.org] || {};
    const hd = org.header || {};
    const t = typeOf(pv.type);
    const dp = dateParts(pv.createdAt);
    const sigs = pv.signatures || {};

    const text = (key, placeholder, max) => {
        if (editable) {
            return h('input', {
                class: 'f', type: 'text', value: pv[key] || '', placeholder, maxlength: max,
                oninput: (e) => { pv[key] = e.target.value; markDirty(); },
            });
        }
        return pv[key] ? pv[key] : h('span', { class: 'placeholder' }, '—');
    };
    const lines = (arr, cls) => h('div', { class: `hd ${cls}` }, (arr || []).map((l) => h('div', {}, l)));

    const left = h('div', { class: 'col-left' },
        h('div', { class: 'rf' },
            h('div', { class: 'rf-flag' }, h('i'), h('i'), h('i')),
            h('div', { class: 'rf-name' }, 'RÉPUBLIQUE', h('br'), 'FRANÇAISE'),
            h('div', { class: 'rf-motto' }, 'Liberté', h('br'), 'Égalité', h('br'), 'Fraternité')),
        lines(hd.ministry, 'hd-ministry'),
        lines(hd.direction, 'hd-direction'),
        lines(hd.service, 'hd-service'),
        h('div', { class: 'ooo' }, '-oOo-'),
        h('div', { class: 'pvno' }, 'PV n° ', h('b', {}, pv.number)),
        h('div', { class: 'lbl' }, 'PROCÉDURE N° :'),
        h('div', { class: 'val' }, text('procedure', 'P 00 000 0000/0', 64)),
        h('div', { class: 'lbl' }, 'AFFAIRE CONTRE :'),
        h('div', { class: 'val' }, text('affaire', 'X...', 160)),
        h('div', { class: 'val small' }, text('infraction', 'Qualification', 160)),
        h('div', { class: 'lbl' }, 'OBJET :'),
        h('div', { class: 'val' }, text('objet', t ? t.label : 'Objet', 200)),
        pv.status === 'closed' && stamp(org, pv),
        S.copy && h('div', { class: 'copy-mark' }, 'COPIE'),
        pv.copyInfo && h('div', { class: 'copy-info' },
            `Copie n° ${pv.copyInfo.id} remise à `, h('b', {}, pv.copyInfo.holder),
            h('br'), `le ${fmtDate(pv.copyInfo.at)}`, h('br'), `par ${pv.copyInfo.issuedBy}`));

    let unitEl;
    if (editable) {
        unitEl = h('textarea', { class: 'f', rows: 3, maxlength: 400, value: pv.unit || '' });
        unitEl.addEventListener('input', () => {
            pv.unit = unitEl.value;
            autoGrow(unitEl);
            markDirty();
        });
    } else {
        unitEl = h('div', {}, String(pv.unit || '').split('\n').map((l) => h('div', { class: 'u-line' }, h('b', {}, l.charAt(0)), l.slice(1))));
    }

    const headInput = (key, value) => {
        const input = h('input', { class: 'f head-f', maxlength: 80, value });
        input.addEventListener('input', () => { pv.extra = { ...(pv.extra || {}), [key]: input.value }; markDirty(); });
        return input;
    };

    const lineCount = String(pv.content || '').split('\n').filter((l) => l.trim()).length;
    const pages = Math.max(1, Math.ceil((lineCount * 1.6 + 20) / 38));
    const personSign = needPersonSign(t);

    const right = h('div', { class: 'col-right' },
        h('div', { class: 'cote' }, `D${pv.seq}/1`, h('small', {}, `${pages} page${pages > 1 ? 's' : ''}`)),
        h('div', { class: 'title' }, 'PROCÈS - VERBAL'),
        h('div', { class: 'head-block' }, h('div', {}, dp.an), h('div', {}, dp.jour), h('div', {}, dp.heure)),
        editable
            ? h('div', { class: 'nous' }, 'Nous, ', headInput('authorName', authorName(pv)), h('br'), headInput('authorGrade', authorGrade(pv)))
            : h('div', { class: 'nous' }, 'Nous, ', h('b', {}, authorName(pv)), h('br'), h('span', { class: 'grade' }, authorGrade(pv))),
        h('div', { class: 'unit' }, h('div', {}, org.unitIntro || 'en fonction à la'), unitEl),
        editable ? bodyEditor(pv) : renderBody(pv.content),
        h('div', { class: 'sigs', style: personSign ? '' : 'grid-template-columns:1fr' },
            personSign && sigBox(sigs.person, "L'intéressé(e)"),
            sigBox(sigs.officer, sigLabel(pv, org), editable && ((v) => { pv.extra = { ...(pv.extra || {}), sigLabel: v.trim() }; markDirty(); }))),
        h('div', { class: `footer-line${pv.status === 'closed' ? '' : ' is-draft'}` },
            pv.status === 'closed'
                ? `Procès-verbal clos le ${fmtDate(pv.closedAt)}`
                : `Brouillon — dernière modification le ${fmtDate(pv.updatedAt)}`));

    return h('div', { class: `sheet${pv.status === 'draft' ? ' draft' : ''}` }, left, right);
}

function marginLabel(heading) {
    const s = heading.replace(/^SUR\s+/, '').replace(/\s*:$/, '')
        .replace(/^(SON|SA|SES|LES|LA|LE)\s+/, '').replace(/^L['’]\s*/, '').toLowerCase();
    return s.charAt(0).toUpperCase() + s.slice(1);
}

function renderBodyGN(text) {
    const wrap = h('div', { class: 'gn-body' });
    let label = '';
    for (const raw of String(text || '').split('\n')) {
        const line = raw.trim();
        if (!line) continue;
        if (/^SUR [^:]{1,60}:$/.test(line) || /^[A-ZÀ-ÖØ-Þ0-9 '’°\-]{3,}:$/.test(line)) {
            label = marginLabel(line);
            continue;
        }
        const txt = h('div', { class: 'gn-text' });
        let m;
        if ((m = line.match(/^(QUESTION|R[ÉE]PONSE)(\s*:)([\s\S]*)$/i))) {
            const q = m[1].toUpperCase() === 'QUESTION';
            txt.classList.add(q ? 'gn-q' : 'gn-r');
            txt.append(h('b', {}, q ? 'Question' : 'Réponse'), ' :' + m[3]);
        } else if (/^[-–•]\s/.test(line)) {
            txt.classList.add('gn-li');
            txt.append(line);
        } else {
            txt.append(line);
        }
        wrap.append(h('div', { class: 'gn-row' + (label ? ' gn-section' : '') }, h('div', { class: 'gn-margin' }, label), txt));
        label = '';
    }
    return wrap;
}

function buildSheetGN(pv, editable) {
    const org = orgOf(pv.org);
    const hd = org.header || {};
    const t = typeOf(pv.type);
    const dp = dateParts(pv.createdAt);
    const cp = pv.closedAt ? dateParts(pv.closedAt) : null;
    const sigs = pv.signatures || {};
    const personSign = needPersonSign(t);
    const year = new Date((pv.createdAt || 0) * 1000).getFullYear();

    const text = (key, placeholder, max) => {
        if (editable) {
            return h('input', {
                class: 'f gn-f', type: 'text', value: pv[key] || '', placeholder, maxlength: max,
                oninput: (e) => { pv[key] = e.target.value; markDirty(); },
            });
        }
        return pv[key] || '—';
    };

    let unitEl;
    if (editable) {
        unitEl = h('textarea', { class: 'f gn-f', rows: 1, maxlength: 400, value: pv.unit || '' });
        unitEl.addEventListener('input', () => { pv.unit = unitEl.value; autoGrow(unitEl); markDirty(); });
    } else {
        unitEl = String(pv.unit || '').split('\n').map((l) => h('div', {}, l));
    }

    const head = h('div', { class: 'gn-head' },
        h('div', { class: 'gn-id' },
            h('div', { class: 'rf rf-inline' },
                h('div', { class: 'rf-flag' }, h('i'), h('i'), h('i')),
                h('div', {},
                    h('div', { class: 'rf-name' }, 'RÉPUBLIQUE FRANÇAISE'),
                    h('div', { class: 'rf-motto' }, 'Liberté · Égalité · Fraternité'))),
            h('div', { class: 'gn-min' }, (hd.ministry || []).join(' ')),
            h('div', { class: 'gn-dir' }, (hd.direction || []).map((l) => h('div', {}, l))),
            h('div', { class: 'gn-svc' }, (hd.service || []).map((l) => h('div', {}, l))),
            h('div', { class: 'gn-unit' }, unitEl)),
        h('table', { class: 'gn-box' },
            h('tr', {}, h('th', {}, 'Unité'), h('th', {}, 'Code'), h('th', {}, 'PV n°'), h('th', {}, 'Pièce')),
            h('tr', {},
                h('td', {}, org.unitShort || org.short || ''),
                h('td', {}, org.unitCode || '—'),
                h('td', { class: 'gn-no' }, pv.number),
                h('td', {}, `D${pv.seq}`)),
            h('tr', {}, h('th', { colspan: 2 }, 'Année'), h('th', { colspan: 2 }, 'Feuillet')),
            h('tr', {}, h('td', { colspan: 2 }, year), h('td', { colspan: 2 }, '1 / 1'))));

    const title = h('div', { class: 'gn-title' },
        h('div', { class: 'gn-t1' }, 'PROCÈS-VERBAL'),
        h('div', { class: 'gn-t2' }, ((pv.extra && pv.extra.typeLabel) || (t && (t.title || t.label)) || '').toUpperCase()));

    const info = h('table', { class: 'gn-info' },
        h('tr', {}, h('th', {}, 'Procédure'), h('td', {}, text('procedure', 'N° de procédure', 64)),
            h('th', {}, 'Infraction'), h('td', {}, text('infraction', 'Qualification', 160))),
        h('tr', {}, h('th', {}, 'Mis en cause'), h('td', {}, text('affaire', 'X...', 160)),
            h('th', {}, 'Objet'), h('td', {}, text('objet', t ? t.label : 'Objet', 200))));

    const introLine = () => {
        const custom = String((pv.extra && pv.extra.intro) || '').trim();
        const def = `Nous soussigné, ${[authorName(pv), authorGrade(pv), pv.authorQualite, org.residence].filter(Boolean).join(', ')},`;
        if (editable) {
            const ta = h('textarea', { class: 'f gn-intro-f', rows: 2, maxlength: 500, placeholder: def });
            ta.value = custom || def;
            ta.addEventListener('input', () => {
                autoGrow(ta);
                pv.extra = { ...(pv.extra || {}), intro: ta.value.trim() === def ? '' : ta.value };
                markDirty();
            });
            setTimeout(() => autoGrow(ta), 0);
            return h('div', { class: 'gn-intro-edit' }, ta, h('small', { class: 'gn-hint' }, 'Texte modifiable : grade, qualité et résidence administrative.'));
        }
        if (custom) return h('p', {}, custom);
        return h('p', {}, 'Nous soussigné, ', h('b', {}, authorName(pv)),
            [authorGrade(pv), pv.authorQualite, org.residence].filter(Boolean).map((x) => `, ${x}`).join(''), ',');
    };

    const intro = h('div', { class: 'gn-intro' },
        h('p', {}, `Le ${dp.dateText}, à ${dp.hourText},`),
        introLine());

    const clos = h('p', { class: 'gn-clos' },
        `Fait et clos à ${org.place || '...'}, le ${cp ? cp.dateText : '..........'}, à ${cp ? cp.hourText : '..........'}.`);

    const sigArea = h('div', { class: 'gn-sigs' + (personSign ? '' : ' single') },
        personSign && sigBox(sigs.person, 'La personne entendue'),
        h('div', { class: 'gn-opj' },
            sigBox(sigs.officer, sigLabel(pv, org), editable && ((v) => { pv.extra = { ...(pv.extra || {}), sigLabel: v.trim() }; markDirty(); })),
            pv.status === 'closed' && stamp(org, pv)));

    const foot = h('div', { class: 'gn-foot' },
        h('span', {}, `${org.label || ''} — ${org.unitShort || ''}`),
        S.copy && h('span', { class: 'gn-copy' }, 'COPIE'),
        h('span', {}, `PV n° ${pv.number} — Feuillet 1/1`));

    return h('div', { class: `sheet gn${pv.status === 'draft' ? ' draft' : ''}` },
        head, title, info, intro,
        editable ? bodyEditor(pv) : renderBodyGN(pv.content),
        clos,
        sigArea,
        pv.copyInfo && h('div', { class: 'copy-info gn-copyinfo' },
            `Copie n° ${pv.copyInfo.id} remise à `, h('b', {}, pv.copyInfo.holder),
            ` le ${fmtDate(pv.copyInfo.at)} par ${pv.copyInfo.issuedBy}`),
        foot);
}

function fitSheet() {
    const holder = $('#sheet-holder');
    const sheet = holder.firstElementChild;
    if (!sheet) {
        holder.style.width = holder.style.height = '';
        return;
    }
    const avail = $('#sheet-scroll').clientWidth - 48;
    const scale = Math.min(1, avail / SHEET_W);
    sheet.style.transformOrigin = 'top left';
    sheet.style.transform = scale < 1 ? `scale(${scale})` : '';
    holder.style.width = `${SHEET_W * scale}px`;
    holder.style.height = `${sheet.offsetHeight * scale}px`;
}

const resizeObserver = new ResizeObserver(() => fitSheet());
resizeObserver.observe($('#sheet-scroll'));

function renderSheet() {
    const holder = $('#sheet-holder');
    const scroller = $('#sheet-scroll');
    const pv = S.current;
    const scrollTop = scroller.scrollTop;

    const shown = !!(pv || S.doc);
    $('#empty').classList.toggle('hidden', shown);
    $('#app').classList.toggle('show-ws', shown);
    if (!shown) {
        holder.replaceChildren();
        fitSheet();
        return;
    }
    if (S.doc) {
        holder.replaceChildren(buildDoc(S.doc));
        fitSheet();
        scroller.scrollTop = 0;
        return;
    }
    const editable = S.editing && pv.canEdit;
    const sheet = layoutOf(pv.org) === 'gn' ? buildSheetGN(pv, editable) : buildSheet(pv, editable);
    holder.replaceChildren(sheet);
    holder.querySelectorAll('textarea').forEach(autoGrow);
    resizeObserver.observe(sheet);
    fitSheet();
    scroller.scrollTop = scrollTop;
}

const INSERTS = {
    pn: [
        ['QUESTION : ', 'Question'],
        ['RÉPONSE : ', 'Réponse'],
        ['SUR SON IDENTITÉ :', 'Section « Sur son identité »'],
        ['SUR LES FAITS :', 'Section « Sur les faits »'],
        ['QUESTION : Avez-vous quelque chose à ajouter ?', 'Question finale'],
        ['Mentionnons que ', 'Mention'],
        ['Lecture faite par lui-même, l\'intéressé persiste et signe avec Nous le présent procès-verbal.', 'Clôture « persiste et signe »'],
        ['Dont procès-verbal.', 'Clôture « Dont procès-verbal »'],
    ],
    gn: [
        ['QUESTION : ', 'Question'],
        ['RÉPONSE : ', 'Réponse'],
        ['SUR SON IDENTITÉ :', 'Rubrique « Identité »'],
        ['SUR LES FAITS :', 'Rubrique « Faits »'],
        ['SUR LA CLÔTURE :', 'Rubrique « Clôture »'],
        ['QUESTION : Avez-vous autre chose à déclarer ?', 'Question finale'],
        ['Mentionnons que ', 'Mention'],
        ['Après lecture faite par lui-même de sa déclaration, l\'intéressé y persiste et signe avec nous.', 'Clôture « y persiste et signe »'],
    ],
};

function insertLine(text) {
    if (!S.editing) {
        S.editing = true;
        renderSheet();
        renderToolbar();
    }
    const ta = $('#body-edit');
    if (!ta) return;
    const start = ta.selectionStart ?? ta.value.length;
    const before = ta.value.slice(0, start);
    const after = ta.value.slice(ta.selectionEnd ?? start);
    const prefix = before && !before.endsWith('\n') ? '\n' : '';
    const suffix = after && !after.startsWith('\n') ? '\n' : '';
    ta.value = before + prefix + text + suffix + after;
    const caret = (before + prefix + text).length;
    ta.focus();
    ta.setSelectionRange(caret, caret);
    ta.dispatchEvent(new Event('input'));
}

function insertMenu() {
    const wrap = h('div', { class: 'dropdown' });
    const menu = h('div', { class: 'dropdown-menu hidden' },
        h('div', { class: 'menu-h' }, 'Insérer dans le texte'),
        (INSERTS[layoutOf(S.current && S.current.org)] || INSERTS.pn).map(([text, label]) => h('button', {
            onmousedown: (e) => e.preventDefault(),
            onclick: () => {
                menu.classList.add('hidden');
                insertLine(text);
            },
        }, label)));
    const toggle = button([icon('list-plus'), h('span', { class: 't' }, 'Insérer'), icon('chevron')], '', (e) => {
        e.stopPropagation();
        menu.classList.toggle('hidden');
    }, { disabled: busy, onmousedown: (e) => e.preventDefault(), title: 'Insérer une formule ou une rubrique' });
    wrap.append(toggle, menu);
    return wrap;
}

document.addEventListener('click', () => {
    document.querySelectorAll('.dropdown-menu').forEach((m) => m.classList.add('hidden'));
});

const statusBadge = (status) => h('span', { class: `badge ${status}` }, status === 'closed' ? 'Clôturé' : 'Brouillon');

function buildToolbar() {
    const tb = $('#toolbar');
    tb.replaceChildren();
    const pv = S.current;
    const B = (label, cls, fn, opts = {}) => button(
        [opts.icon && icon(opts.icon), label && h('span', { class: 't' }, label)], cls, () => run(fn),
        { disabled: busy || opts.disabled, title: opts.title || label });
    const spacer = () => h('div', { class: 'spacer' });
    const sep = () => h('div', { class: 'sep' });
    const grp = (...items) => h('div', { class: 'grp' }, items);
    const back = () => button(icon('back'), 'ghost icon tb-back', () => run(backToList), { title: 'Retour au classeur' });
    const title = (l1, l2) => h('div', { class: 'tb-title' },
        h('div', { class: 'tb-l1' }, l1), l2 && h('div', { class: 'tb-l2' }, l2));

    if (S.mode === 'sign') {
        tb.append(
            title('Procès-verbal à signer', 'Lisez attentivement le document avant de signer.'),
            spacer(),
            B('Signer', 'ok', signAsPerson, { icon: 'pen' }),
            !(S.perms && S.perms.personSignMandatory) && B('Refuser de signer', 'danger', refuseSign, { icon: 'ban' }),
            B('Fermer', 'ghost', requestClose, { icon: 'x' }));
        return;
    }
    if (S.mode === 'readonly') {
        tb.append(
            title([S.doc ? S.doc.title : (S.copy ? 'Copie de procès-verbal' : 'Procès-verbal présenté'), pv && statusBadge(pv.status)],
                S.doc ? (S.doc.number ? `N° ${S.doc.number}` : '') : pv && `${pv.number} · ${pvTypeLabel(pv)}`),
            spacer(),
            B('Fermer', 'ghost', requestClose, { icon: 'x' }));
        return;
    }
    if (!pv) {
        tb.append(title('Classeur des procès-verbaux', 'Aucun document sélectionné'), spacer(),
            B('Fermer', 'ghost', requestClose, { icon: 'x' }));
        return;
    }

    const t = typeOf(pv.type);
    tb.append(back(), title([h('span', { class: 'tb-no' }, pv.number), statusBadge(pv.status)],
        `${pvTypeLabel(pv)} · ${pv.author}`));

    if (pv.canEdit) {
        const signed = !!(pv.signatures && pv.signatures.officer);
        tb.append(
            grp(
                B(S.dirty ? 'Enregistrer' : 'À jour', S.dirty ? 'primary keep-label' : 'ghost', () => save(false),
                    { icon: S.dirty ? 'save' : 'check', disabled: !S.dirty, title: S.dirty ? 'Enregistrer (Ctrl+S)' : 'Aucune modification' }),
                sep(),
                B(S.editing ? 'Aperçu' : 'Rédiger', '', toggleEdit, { icon: S.editing ? 'eye' : 'pen' }),
                insertMenu(),
                B('Infos', '', editDetails, { icon: 'info', title: 'Type, personne, affaire, objet' }),
                B('Pièces', '', () => Attach.open('pv', S.current.id, `PV n° ${S.current.number || ''}`), { icon: 'camera', title: 'Photos et liens joints à ce procès-verbal' })),
            grp(
                B('Faire signer', '', requestPersonSign, { icon: 'send', title: 'Présenter le PV à la personne entendue pour signature' }),
                B(signed ? 'Signé (OPJ)' : 'Signer (OPJ)', '', signOfficer, { icon: signed ? 'check' : 'pen', title: "Apposer la signature de l'officier" }),
                B('Clôturer', 'ok', finalize, { icon: 'lock', title: 'Verrouiller définitivement le procès-verbal' })));
    }

    tb.append(spacer());
    const right = [];
    if (Justice.available() && pv.status === 'closed') right.push(B('Dossier', '', () => Justice.openFromPv(pv), { icon: 'folder', title: 'Ouvrir ou créer le dossier de procédure' }));
    right.push(B('Imprimer', '', printPv, {
        icon: 'printer',
        disabled: pv.status !== 'closed',
        title: pv.status !== 'closed' ? 'Clôturez le procès-verbal avant de l\'imprimer (il ne sera plus modifiable)' : 'Imprimer ce procès-verbal : le document est ajouté à votre inventaire',
    }));
    if (!S.perms.readOnly) right.push(B('Présenter', '', showToPlayer, { icon: 'present', title: 'Montrer le PV à une personne proche' }));
    const cp = S.config.copies || {};
    if (cp.enabled && S.perms.canCopy) {
        const locked = cp.requireClosed && pv.status !== 'closed';
        right.push(B('Copie', '', giveCopy, {
            icon: 'copy',
            disabled: locked,
            title: locked ? 'Clôturez le procès-verbal pour pouvoir en remettre une copie' : 'Remettre une copie papier (item)',
        }));
    }
    if (pv.canDelete) right.push(B('Supprimer', 'danger', deletePv, { icon: 'trash' }));
    if (right.length) tb.append(h('div', { class: 'grp right' }, right));
    tb.append(B('', 'ghost icon', requestClose, { icon: 'x', title: 'Fermer (Échap)' }));
}

function fitToolbar() {
    const tb = $('#toolbar');
    if (!tb || !tb.offsetParent) return;
    const wrapped = () => {
        const mids = [...tb.children].filter((c) => !c.classList.contains('spacer')).map((c) => c.offsetTop + c.offsetHeight / 2);
        return Math.max(...mids) - Math.min(...mids) > 16;
    };
    tb.classList.remove('c1', 'c2');
    if (!wrapped()) return;
    tb.classList.add('c1');
    if (!wrapped()) return;
    tb.classList.add('c2');
}

function renderToolbar() {
    buildToolbar();
    fitToolbar();
}

let tbWidth = 0;
new ResizeObserver(() => {
    const w = $('#toolbar').clientWidth;
    if (w === tbWidth) return;
    tbWidth = w;
    fitToolbar();
}).observe($('#toolbar'));

async function backToList() {
    if (!(await discardOk())) return;
    S.dirty = false;
    setCurrent(null);
}

const fmtStamp = (ts) => new Date(ts * 1000).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' });

async function openSettings() {
    const canConfig = !!(S.perms && S.perms.canConfig);
    const st = { tab: 'look', rows: [], values: {}, orig: {}, grades: [], you: 0, hasMembers: false, jobLabel: '', members: null, member: null, audit: null, filter: '' };

    if (canConfig) {
        const res = await api('s_get');
        if (res.error) return;
        st.rows = res.rows;
        st.grades = res.grades || [];
        st.you = res.you || 0;
        st.hasMembers = !!res.members;
        st.jobLabel = res.jobLabel;
        res.rows.forEach((r) => { st.values[r.key] = r.value; st.orig[r.key] = r.value; });
    }

    const gl = (g) => {
        const f = st.grades.find((x) => x.grade === g);
        return f ? `${f.label} (${g})` : `Grade ${g}`;
    };
    const dirty = () => st.rows.filter((r) => st.values[r.key] !== st.orig[r.key]).length;
    const sw = (checked, onchange) => h('label', { class: 'sw' }, h('input', { type: 'checkbox', checked, onchange: (e) => onchange(e.target.checked) }), h('i'));
    const srow = (label, hint, control, changed) => h('div', { class: `set-row${changed ? ' changed' : ''}` }, h('span', { class: 'set-lbl' }, label, hint ? h('small', {}, hint) : null), control);

    function lookPanel() {
        const mk = (id, label, sub) => h('button', { type: 'button', class: `theme-card ${id}${Theme.current() === id ? ' on' : ''}`, onclick: () => { Theme.set(id); render(); } },
            h('div', { class: 'tc-prev' }, h('i', { class: 'a' }), h('i', { class: 'b' }), h('i', { class: 'c' }), h('i', { class: 'd' })),
            h('div', { class: 'tc-lbl' }, h('b', {}, label), h('span', {}, sub)),
            h('span', { class: 'tc-ok' }, icon('check')));
        return h('div', {},
            h('p', { class: 'set-help' }, 'Le thème est propre à votre poste : il ne change rien pour vos collègues.'),
            h('div', { class: 'theme-grid' }, mk('light', 'Clair', 'Fond blanc, idéal en plein jour'), mk('dark', 'Sombre', 'Fond noir, reposant la nuit')),
            h('p', { class: 'set-help', style: 'margin-top:18px' }, 'Interface de la tablette'),
            h('div', { class: 'theme-grid' }, [['classic', 'Moins moderne', 'Accueil avec bannière'], ['secours', 'Moderne', 'Menus à icônes, applications toujours visibles']].map(([id, label, sub]) =>
                h('button', { type: 'button', class: `theme-card skin-card${Skin.current() === id ? ' on' : ''}`, onclick: () => { Skin.set(id); render(); } },
                    h('div', { class: `skin-prev ${id}` }, h('i'), h('i'), h('i')),
                    h('div', { class: 'tc-lbl' }, h('b', {}, label), h('span', {}, sub)),
                    h('span', { class: 'tc-ok' }, icon('check'))))));
    }

    function notifPanel() {
        const p = Notif.prefs();
        const vol = h('input', { type: 'range', min: 0, max: 100, value: Math.round(p.volume * 100), class: 'range', oninput: (e) => Notif.setPref('volume', Number(e.target.value) / 100) });
        return h('div', { class: 'set-list' },
            h('p', { class: 'set-help' }, 'Toutes les notifications restent consultables dans la boîte de réception (cloche), même si vous masquez leur affichage.'),
            h('div', { class: 'set-group static' },
                srow('Son des notifications', null, sw(p.sound, (v) => Notif.setPref('sound', v))),
                srow('Volume', null, h('div', { class: 'vol' }, vol, button('Tester', 'btn sm', () => Notif.preview()))),),
            h('div', { class: 'set-group static' },
                h('div', { class: 'set-sub' }, 'Afficher à l\u2019écran'),
                NOTIF_CATS.map(([k, l]) => srow(l, null, sw(p.cats[k] !== false, (v) => Notif.setCat(k, v))))));
    }

    function accessPanel() {
        const groups = new Map();
        st.rows.forEach((r) => { if (!groups.has(r.group)) groups.set(r.group, []); groups.get(r.group).push(r); });
        const q = st.filter.trim().toLowerCase();
        const ctl = (r) => {
            if (r.kind === 'toggle') return sw(st.values[r.key] === 1, (v) => { st.values[r.key] = v ? 1 : 0; syncFoot(); render(true); });
            const opts = st.grades.map((g) => h('option', { value: g.grade, selected: g.grade === st.values[r.key] }, gl(g.grade)));
            if (!st.grades.some((g) => g.grade === st.values[r.key])) opts.push(h('option', { value: st.values[r.key], selected: true }, gl(st.values[r.key])));
            return h('div', { class: 'select-wrap' }, h('select', { onchange: (e) => { st.values[r.key] = Number(e.target.value); syncFoot(); render(true); } }, opts));
        };
        const nodes = [...groups].map(([name, rows], i) => {
            const shown = rows.filter((r) => !q || r.label.toLowerCase().includes(q) || name.toLowerCase().includes(q));
            if (!shown.length) return null;
            const changed = shown.some((r) => st.values[r.key] !== st.orig[r.key]);
            return h('details', { class: 'set-group', open: q ? true : (i === 0 || changed) },
                h('summary', {}, name, h('span', { class: 'set-n' }, String(shown.length))),
                shown.map((r) => srow(r.label, r.value !== r.default || st.values[r.key] !== r.default ? `Par défaut : ${r.kind === 'toggle' ? (r.default ? 'activé' : 'désactivé') : gl(r.default)}` : null, ctl(r), st.values[r.key] !== st.orig[r.key])));
        });
        const search = h('input', { type: 'text', class: 'set-search', placeholder: 'Rechercher une fonctionnalité…', value: st.filter, oninput: (e) => { st.filter = e.target.value; render(true); const el = $('.set-search'); if (el) { el.focus(); el.setSelectionRange(el.value.length, el.value.length); } } });
        return h('div', { class: 'set-list' },
            h('p', { class: 'set-help' }, `Réglez, pour ${st.jobLabel}, le grade minimum requis pour chaque fonction et activez ou coupez des fonctionnalités. Vous ne pouvez pas fixer un seuil supérieur à votre propre grade.`),
            search, nodes);
    }

    async function loadMembers() {
        const r = await api('s_members');
        st.members = r.error ? [] : (r.list || []);
        render();
    }
    function membersPanel() {
        if (!st.hasMembers) return h('div', { class: 'ib-empty' }, icon('badge'), h('b', {}, 'Non applicable'), h('span', {}, 'Les habilitations individuelles concernent les services de police.'));
        if (st.members === null) { loadMembers(); return h('div', { class: 'ib-empty' }, h('span', {}, 'Chargement des agents…')); }
        const eligible = st.rows.filter((r) => r.individual);
        if (st.member) {
            const m = st.members.find((x) => x.id === st.member);
            if (!m) { st.member = null; return membersPanel(); }
            const q = st.filter.trim().toLowerCase();
            const groups = new Map();
            eligible.filter((r) => !q || r.label.toLowerCase().includes(q)).forEach((r) => { if (!groups.has(r.group)) groups.set(r.group, []); groups.get(r.group).push(r); });
            const stateOf = (r) => (m.grants[r.key] === true ? 'allow' : m.grants[r.key] === false ? 'deny' : 'inherit');
            const setState = async (r, s) => {
                const res = await api('s_grant', { identifier: m.id, cap: r.key, state: s });
                if (res.error) return;
                if (s === 'inherit') delete m.grants[r.key]; else m.grants[r.key] = s === 'allow';
                st.audit = null;
                render(true);
            };
            const tri = (r) => h('div', { class: 'seg tri' }, [['inherit', 'Grade'], ['allow', 'Autorisé'], ['deny', 'Refusé']].map(([k, l]) =>
                h('button', { type: 'button', class: `${stateOf(r) === k ? 'on' : ''} s-${k}`, onclick: () => run(() => setState(r, k)) }, l)));
            return h('div', { class: 'set-list' },
                h('div', { class: 'mem-head' }, button([icon('back'), 'Agents'], 'btn sm', () => { st.member = null; st.filter = ''; render(); }),
                    h('div', {}, h('b', {}, m.name), h('span', {}, `${m.gradeLabel} · ${m.online ? 'en ligne' : 'hors ligne'}`))),
                h('p', { class: 'set-help' }, 'Une habilitation accordée ouvre la fonction quel que soit le grade ; un refus la retire. « Grade » applique la règle normale du service.'),
                h('input', { type: 'text', class: 'set-search', placeholder: 'Rechercher une fonctionnalité…', value: st.filter, oninput: (e) => { st.filter = e.target.value; render(true); const el = $('.set-search'); if (el) { el.focus(); el.setSelectionRange(el.value.length, el.value.length); } } }),
                [...groups].map(([name, rows]) => h('details', { class: 'set-group', open: !!q || rows.some((r) => stateOf(r) !== 'inherit') },
                    h('summary', {}, name, h('span', { class: 'set-n' }, String(rows.length))),
                    rows.map((r) => srow(r.label, null, tri(r), stateOf(r) !== 'inherit')))));
        }
        const q = st.filter.trim().toLowerCase();
        const list = st.members.filter((m) => !q || m.name.toLowerCase().includes(q));
        return h('div', { class: 'set-list' },
            h('p', { class: 'set-help' }, 'Accordez ou retirez une fonction à un agent en particulier (habilitation OPJ, accès au casier…). Vous ne gérez que les agents de grade inférieur au vôtre.'),
            h('input', { type: 'text', class: 'set-search', placeholder: 'Rechercher un agent…', value: st.filter, oninput: (e) => { st.filter = e.target.value; render(true); const el = $('.set-search'); if (el) { el.focus(); el.setSelectionRange(el.value.length, el.value.length); } } }),
            list.length ? h('div', { class: 'mem-list' }, list.map((m) => {
                const n = Object.keys(m.grants || {}).length;
                const locked = m.self || m.grade >= st.you && !(S.me && S.me.boss);
                return h('div', { class: `mem-row${locked ? ' locked' : ''}` },
                    h('div', { class: 'pavatar sm' }, initials(m.name)),
                    h('div', { class: 'mem-main' }, h('b', {}, m.name, m.self ? h('em', {}, ' (vous)') : null), h('span', {}, `${m.gradeLabel}${m.online ? ' · en ligne' : ''}`)),
                    n ? h('span', { class: 'chip warn' }, `${n} habilitation${n > 1 ? 's' : ''}`) : null,
                    locked ? h('span', { class: 'mem-lock' }, icon('lock')) : button('Gérer', 'btn sm', () => { st.member = m.id; st.filter = ''; render(); }));
            })) : h('div', { class: 'ib-empty' }, h('span', {}, 'Aucun agent trouvé.')));
    }

    function matrixPanel() {
        const groups = new Map();
        st.rows.filter((r) => r.kind === 'grade' && !r.key.startsWith('type.') && !r.key.startsWith('role.')).forEach((r) => { if (!groups.has(r.group)) groups.set(r.group, []); groups.get(r.group).push(r); });
        const types = st.rows.filter((r) => r.key.startsWith('type.'));
        const roles = st.rows.filter((r) => r.key.startsWith('role.'));
        const toggles = st.rows.filter((r) => r.kind === 'toggle');
        const cols = st.grades;
        const cell = (ok, me) => h('td', { class: `mx ${ok ? 'yes' : 'no'}${me ? ' me' : ''}` }, ok ? icon('check') : h('span', {}, '·'));
        const head = h('tr', {}, h('th', { class: 'mx-l' }, 'Fonction'), cols.map((g) => h('th', { class: g.grade === st.you ? 'me' : '' }, h('div', {}, g.label), h('small', {}, String(g.grade)))));
        const body = [];
        [...groups].forEach(([name, rows]) => {
            body.push(h('tr', { class: 'mx-g' }, h('td', { colspan: cols.length + 1 }, name)));
            rows.forEach((r) => body.push(h('tr', {}, h('td', { class: 'mx-l' }, r.label), cols.map((g) => cell(g.grade >= st.values[r.key], g.grade === st.you)))));
        });
        if (roles.length) {
            body.push(h('tr', { class: 'mx-g' }, h('td', { colspan: cols.length + 1 }, 'Fonctions')));
            roles.forEach((r) => body.push(h('tr', {}, h('td', { class: 'mx-l' }, r.label.replace('Fonction : ', '')), cols.map((g) => cell(g.grade >= st.values[r.key], g.grade === st.you)))));
        }
        if (types.length) {
            body.push(h('tr', { class: 'mx-g' }, h('td', { colspan: cols.length + 1 }, 'Types de PV')));
            body.push(h('tr', {}, h('td', { class: 'mx-l' }, `Types de PV utilisables (sur ${types.length})`),
                cols.map((g) => h('td', { class: `mx cnt${g.grade === st.you ? ' me' : ''}` }, String(types.filter((r) => g.grade >= st.values[r.key]).length)))));
        }
        return h('div', { class: 'set-list' },
            h('p', { class: 'set-help' }, 'Vue d\u2019ensemble de ce que chaque grade peut faire avec les réglages actuels (y compris vos modifications non enregistrées). Les habilitations individuelles ne figurent pas ici.'),
            toggles.length ? h('div', { class: 'mx-feat' }, toggles.map((r) => h('span', { class: `chip${st.values[r.key] ? ' ok' : ''}` }, icon(st.values[r.key] ? 'check' : 'ban'), r.label))) : null,
            h('div', { class: 'mx-wrap' }, h('table', { class: 'mx-t' }, h('thead', {}, head), h('tbody', {}, body))));
    }

    async function loadAudit() {
        const r = await api('s_audit');
        st.audit = r.error ? [] : (r.list || []);
        render();
    }
    function auditPanel() {
        if (st.audit === null) { loadAudit(); return h('div', { class: 'ib-empty' }, h('span', {}, 'Chargement…')); }
        if (!st.audit.length) return h('div', { class: 'ib-empty' }, icon('clock'), h('b', {}, 'Aucune modification'), h('span', {}, 'Les changements de règles et d\u2019habilitations apparaîtront ici.'));
        return h('div', { class: 'aud-list' }, st.audit.map((a) => h('div', { class: `aud-row a-${a.action}` },
            h('div', { class: 'aud-ic' }, icon(a.action === 'habilitation' ? 'badge' : 'sliders')),
            h('div', { class: 'aud-main' }, h('div', { class: 'aud-t' }, a.text), h('div', { class: 'aud-s' }, `${a.actor} · ${fmtStamp(a.at)}`)))));
    }

    function codePanel() {
        const cfg = S.config || {};
        const list = h('div', { class: 'law-list' });
        const draw = (q) => {
            const has = (...v) => !q || v.join(' ').toLowerCase().includes(q.toLowerCase());
            const price = (p) => (typeof p === 'number' ? `${p} €` : p);
            list.replaceChildren(
                h('h4', {}, 'Infractions (NATINF)'),
                ...(cfg.natinf || []).filter((n) => has(n.code, n.label, n.type)).map((n) => h('div', { class: 'law-row' },
                    h('b', {}, n.code), h('span', {}, n.label), h('em', {}, n.type), h('strong', {}, price(n.prix)))),
                h('h4', {}, 'Articles de loi'),
                ...(cfg.legalArticles || []).filter((a) => has(a.code, a.title, a.category, a.content)).map((a) => h('div', { class: 'law-art' },
                    h('b', {}, `${a.code} · ${a.title}`), h('small', {}, a.category), h('p', {}, a.content))));
        };
        draw('');
        return h('div', {}, h('input', { type: 'text', class: 'law-search', placeholder: 'Rechercher un code, une infraction, un article…', oninput: (e) => draw(e.target.value) }), list);
    }

    const TABS = [['look', 'Apparence', 'sun'], ['notif', 'Notifications', 'bell'], ['code', 'Code et NATINF', 'folder']];
    if (canConfig) TABS.push(['access', 'Accès et fonctions', 'key'], ['members', 'Habilitations', 'badge'], ['matrix', 'Matrice', 'list'], ['audit', 'Historique', 'clock']);
    const panels = { look: lookPanel, notif: notifPanel, code: codePanel, access: accessPanel, members: membersPanel, matrix: matrixPanel, audit: auditPanel };

    const tabs = h('div', { class: 'stabs' });
    const panel = h('div', { class: 'spanel' });
    let btnSave, btnReset, btnClose;

    function syncFoot() {
        if (!btnSave) return;
        const n = dirty();
        btnSave.classList.toggle('hidden', st.tab !== 'access');
        btnReset.classList.toggle('hidden', st.tab !== 'access');
        btnSave.disabled = n === 0;
        btnSave.querySelector('.t').textContent = n ? `Enregistrer (${n})` : 'Enregistrer';
    }
    function render(keepScroll) {
        const sc = panel.scrollTop;
        tabs.replaceChildren(...TABS.map(([k, l, ic]) => h('button', { type: 'button', class: st.tab === k ? 'on' : '', onclick: () => { st.tab = k; st.filter = ''; st.member = null; render(); } }, icon(ic), l, k === 'access' && dirty() ? h('i', { class: 'dot' }) : null)));
        panel.replaceChildren(panels[st.tab]());
        panel.scrollTop = keepScroll ? sc : 0;
        syncFoot();
    }

    async function reinit() {
        const fresh = await api('init');
        if (!fresh || fresh.error) return;
        S.me = fresh.me || S.me;
        S.perms = fresh.perms || S.perms;
        S.list = fresh.list || S.list;
        renderArchiveHeader();
        renderList();
        Justice.onOpen(fresh);
    }

    await dialog((finish) => {
        btnSave = button([icon('check'), h('span', { class: 't' }, 'Enregistrer')], 'primary hidden keep-label', () => run(async () => {
            const values = {};
            st.rows.forEach((r) => { values[r.key] = st.values[r.key]; });
            const res = await api('s_save', { values });
            if (res.error) return;
            toast(res.changes ? `${res.changes} règle${res.changes > 1 ? 's' : ''} enregistrée${res.changes > 1 ? 's' : ''}.` : 'Aucune modification.', 'success');
            const fresh = await api('s_get');
            if (!fresh.error) {
                st.rows = fresh.rows;
                fresh.rows.forEach((r) => { st.values[r.key] = r.value; st.orig[r.key] = r.value; });
            }
            st.audit = null;
            render(true);
            await reinit();
        }));
        btnReset = button('Valeurs par défaut', 'ghost hidden', () => run(async () => {
            if (!(await confirmDialog('Rétablir les règles par défaut', 'Tous les seuils et fonctionnalités de votre service reviendront aux valeurs d\u2019origine. Les habilitations individuelles sont conservées.', 'Rétablir', true))) return;
            const res = await api('s_reset');
            if (res.error) return;
            const fresh = await api('s_get');
            if (!fresh.error) {
                st.rows = fresh.rows;
                fresh.rows.forEach((r) => { st.values[r.key] = r.value; st.orig[r.key] = r.value; });
            }
            st.audit = null;
            toast('Règles par défaut rétablies.', 'success');
            render(true);
            await reinit();
        }));
        btnClose = button('Fermer', '', () => finish(true));
        render();
        return {
            title: 'Paramètres', sub: canConfig ? `${st.jobLabel} · accès, fonctions et habilitations` : 'Apparence et notifications', icon: 'sliders', wide: true,
            body: h('div', { class: 'settings' }, tabs, panel),
            foot: [btnReset, h('div', { class: 'spacer' }), btnClose, btnSave],
        };
    });
}

function renderArchiveHeader() {
    const org = S.me.org && S.config.orgs[S.me.org];
    $('#archive-org').textContent = org ? (org.short || org.label) : '';
    $('#archive-org').title = org ? org.label : '';
    $('#archive-me').textContent = S.me.name || (org ? org.label : 'Consultation');
    $('#archive-role').textContent = [S.me.gradeLabel].filter(Boolean).join(' · ') || (org ? org.label : 'Consultation des procès-verbaux');
    $('#me-avatar').textContent = initials(S.me.name);
    const canNew = !!S.perms.canCreate && !S.perms.readOnly;
    $('#btn-new').classList.toggle('hidden', !canNew);
    $('#btn-new-2').classList.toggle('hidden', !canNew);

    const sel = $('#f-type');
    sel.replaceChildren(h('option', { value: '' }, 'Tous les types'),
        ...typeOptions(S.config.types));
    sel.value = S.filters.type;
    syncStatusSeg();
    $('#f-mine').checked = !!S.filters.mine;
    Justice.decorateHeader();
}

function syncStatusSeg() {
    document.querySelectorAll('#f-status button').forEach((b) => b.classList.toggle('on', b.dataset.v === S.filters.status));
}

function renderList() {
    const box = $('#list');
    $('#list-count').textContent = S.list.length;
    if (!S.list.length) {
        box.replaceChildren(h('div', { class: 'list-empty' }, 'Aucun procès-verbal ne correspond.', h('br'), 'Modifiez les filtres ou rédigez-en un nouveau.'));
        return;
    }
    box.replaceChildren(...S.list.map((pv, i) => {
        const t = typeOf(pv.type);
        return h('div', {
            class: `item ${pv.status}${S.current && S.current.id === pv.id ? ' active' : ''}`,
            style: `animation-delay:${Math.min(i, 12) * 18}ms`,
            onclick: () => run(() => selectPv(pv.id)),
        },
            h('div', { class: 'item-top' }, h('span', { class: 'item-no' }, pv.number), statusBadge(pv.status)),
            h('div', { class: 'item-type' }, pvTypeLabel(pv)),
            h('div', { class: 'item-sub' }, personName(pv.person) || pv.objet || '—'),
            h('div', { class: 'item-meta' }, `${pv.author} · ${fmtDate(pv.createdAt)}`));
    }));
}

function upsertList(pv) {
    const i = S.list.findIndex((x) => x.id === pv.id);
    if (i >= 0) S.list[i] = { ...S.list[i], ...pv };
    else S.list.unshift(pv);
}

let searchTimer = null;
async function reloadList() {
    const res = await api('list', S.filters);
    if (res.list) {
        S.list = res.list;
        renderList();
    }
}
function scheduleReload() {
    clearTimeout(searchTimer);
    searchTimer = setTimeout(reloadList, 300);
}

$('#f-q').addEventListener('input', (e) => { S.filters.q = e.target.value; scheduleReload(); });
$('#f-type').addEventListener('change', (e) => { S.filters.type = e.target.value; reloadList(); });
$('#f-status').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-v]');
    if (!b) return;
    S.filters.status = b.dataset.v;
    syncStatusSeg();
    reloadList();
});
$('#f-mine').addEventListener('change', (e) => { S.filters.mine = e.target.checked; reloadList(); });
$('#btn-new').addEventListener('click', () => run(newPv));
$('#btn-new-2').addEventListener('click', () => run(newPv));

const discardOk = async () => !S.dirty || confirmDialog('Modifications non enregistrées',
    'Des modifications n\'ont pas été enregistrées. Voulez-vous les abandonner ?', 'Abandonner', true);

function setCurrent(pv) {
    S.current = pv;
    if (!pv || !pv.canEdit) S.editing = false;
    if (pv) upsertList(pv);
    renderList();
    renderSheet();
    renderToolbar();
}

async function selectPv(id) {
    if (S.current && S.current.id === id) return;
    if (!(await discardOk())) return;
    const res = await api('get', { id });
    if (!res.pv) return;
    S.dirty = false;
    S.editing = !!res.pv.canEdit;
    setCurrent(res.pv);
}

async function newPv() {
    if (!(await discardOk())) return;
    const r = await detailsDialog(null);
    if (!r) return;
    const t = typeOf(r.type);
    if (!r.procedure) r.procedure = '__PROC__';
    const content = fillAll(templateFor(t.key, S.me.org), buildContext(r, Math.floor(Date.now() / 1000), S.me.org)).trim();
    const res = await api('create', { ...r, content });
    if (!res.pv) return;
    S.dirty = false;
    S.editing = true;
    setCurrent(res.pv);
    $('#sheet-scroll').scrollTop = 0;
    toast(`PV n° ${res.pv.number} créé.`, 'success');
}

const editablePayload = (pv) => ({
    id: pv.id,
    procedure: pv.procedure,
    affaire: pv.affaire,
    infraction: pv.infraction,
    objet: pv.objet,
    unit: pv.unit,
    person: pv.person,
    extra: pv.extra,
    content: pv.content,
});

async function save(silent) {
    const pv = S.current;
    if (!pv || !pv.canEdit) return true;
    if (!S.dirty) return true;
    const res = await api('save', editablePayload(pv));
    if (!res.pv) return false;
    S.dirty = false;
    setCurrent(res.pv);
    if (!silent) toast('Procès-verbal enregistré.', 'success');
    return true;
}

function toggleEdit() {
    S.editing = !S.editing;
    renderSheet();
}

async function editDetails() {
    const pv = S.current;
    const r = await detailsDialog(pv);
    if (!r) return;
    Object.assign(pv, {
        procedure: r.procedure,
        affaire: r.affaire,
        infraction: r.infraction,
        objet: r.objet,
        person: r.person,
        extra: r.extra,
    });
    if (r.regenerate) {
        const t = typeOf(pv.type);
        if (t) pv.content = fillAll(templateFor(t.key, pv.org), buildContext(pv, pv.createdAt, pv.org)).trim();
    }
    S.dirty = true;
    renderSheet();
}

async function requestPersonSign() {
    if (!(await save(true))) return;
    const target = await pickNearby('Faire signer le procès-verbal', 'Choisissez la personne entendue. Le document lui sera présenté pour lecture et signature.');
    if (target == null) return;
    const res = await api('requestSign', { id: S.current.id, target });
    if (res.ok) toast('Procès-verbal présenté pour signature…', 'success');
}

async function signOfficer() {
    if (!(await save(true))) return;
    const pv = S.current;
    const sig = await signaturePad("Signature de l'officier", `${S.me.name}${S.me.gradeLabel ? ' — ' + S.me.gradeLabel : ''}`,
        pv.signatures && pv.signatures.officer ? 'Cette signature remplacera la précédente.' : null);
    if (!sig) return;
    const res = await api('signOfficer', { id: pv.id, signature: sig });
    if (res.pv) {
        setCurrent(res.pv);
        toast('Procès-verbal signé.', 'success');
    }
}

async function finalize() {
    const pv = S.current;
    const t = typeOf(pv.type);
    const sigs = pv.signatures || {};
    if (!sigs.officer) return toast("Signez d'abord le procès-verbal en tant qu'officier.", 'error');
    const missingPerson = needPersonSign(t) && !(S.perms.personSignMandatory ? (sigs.person && sigs.person.data) : sigs.person);
    const ok = await confirmDialog('Clôturer le procès-verbal',
        (missingPerson ? "Attention : la personne entendue n'a pas signé. " : '')
        + 'Une fois clôturé, le procès-verbal ne pourra plus être modifié. Continuer ?', 'Clôturer');
    if (!ok) return;
    if (!(await save(true))) return;
    const res = await api('finalize', { id: pv.id });
    if (res.pv) {
        S.editing = false;
        setCurrent(res.pv);
        toast(`PV n° ${res.pv.number} clôturé.`, 'success');
    }
}

async function showToPlayer() {
    if (!(await save(true))) return;
    const target = await pickNearby('Présenter le procès-verbal', 'La personne pourra lire le document sans le modifier.');
    if (target == null) return;
    const res = await api('show', { id: S.current.id, target });
    if (res.ok) toast('Procès-verbal présenté.', 'success');
}

function docSection(s) {
    return h('section', { class: 'dc-sec' }, h('h3', {}, s.title),
        s.kv ? h('dl', { class: 'dc-kv' }, s.kv.flatMap(([k, v]) => [h('dt', {}, k), h('dd', {}, v)])) : null,
        s.table ? h('table', { class: 'dc-t' },
            h('thead', {}, h('tr', {}, s.table.cols.map((c) => h('th', {}, c)))),
            h('tbody', {}, s.table.rows.map((r) => h('tr', {}, r.map((c) => h('td', {}, c)))))) : null,
        (s.lines || []).map((l) => h('p', {}, l)));
}

function buildDoc(doc) {
    const rf = (doc.head || [])[0] === 'RÉPUBLIQUE FRANÇAISE';
    return h('article', { class: rf ? 'docsheet rf-doc' : 'docsheet' },
        rf ? h('div', { class: 'dc-flag', role: 'img', 'aria-label': 'Drapeau français' }, h('i', {}), h('i', {}), h('i', {})) : null,
        h('header', { class: 'dc-head' }, (doc.head || []).map((l, i) => h('div', { class: i === 0 ? 'dc-rf' : 'dc-org' }, l)),
            rf ? h('div', { class: 'dc-devise' }, 'Liberté • Égalité • Fraternité') : null),
        h('h2', { class: 'dc-title' }, doc.title),
        doc.number ? h('div', { class: 'dc-no' }, `N° ${doc.number}`) : null,
        (doc.meta || []).length ? h('dl', { class: 'dc-meta' }, doc.meta.flatMap(([k, v]) => [h('dt', {}, k), h('dd', {}, v)])) : null,
        (doc.sections || []).map(docSection),
        (doc.signatures || []).length ? h('div', { class: 'dc-sign' }, doc.signatures.map((sg) =>
            h('div', { class: 'dc-sg' }, h('span', {}, sg.label), h('i', {}), sg.name ? h('b', {}, sg.name) : null))) : null,
        rf ? h('div', { class: 'dc-stamp' }, h('b', {}, 'RF'), h('span', {}, (doc.head[1] || '').split(' — ')[0])) : null,
        rf ? h('div', { class: 'dc-micro' }, `RÉPUBLIQUE FRANÇAISE • ${doc.number || ''} • `.repeat(6)) : null,
        h('footer', { class: 'dc-foot' },
            h('span', {}, `Document édité le ${fmtStamp(doc.issuedAt)} par ${doc.issuedBy || '—'}`),
            h('span', { class: 'dc-seal' }, 'COPIE CONFORME')));
}

async function showDocument(doc) {
    await dialog((finish) => ({
        title: doc.title, sub: doc.number ? `N° ${doc.number}` : '', icon: 'file', wide: true,
        body: h('div', { class: 'doc-preview' }, buildDoc(doc)),
        foot: [button('Fermer', 'primary', () => finish(true))],
    }));
}

async function printPv() {
    const pv = S.current;
    if (pv.status !== 'closed' && !(await save(true))) return;
    const res = await api('giveCopy', { id: pv.id, target: 'print' });
    if (!res.ok) return;
    toast('Document imprimé : il est dans votre inventaire.', 'success');
}

function askCopyNames() {
    return dialog((finish) => {
        const holder = h('input', { class: 'f', maxlength: 80, placeholder: 'Nom de la personne choisie' });
        const by = h('input', { class: 'f', maxlength: 80, placeholder: (S.me && S.me.name) || 'Votre nom' });
        return {
            title: 'Mention sur la copie',
            sub: 'Laissez vide pour mettre les noms automatiquement.',
            icon: 'copy',
            body: h('div', { class: 'copy-names' }, h('label', {}, 'Remise à'), holder, h('label', {}, 'Par'), by),
            foot: [
                button('Annuler', 'ghost', () => finish(null)),
                button('Remettre', 'primary', () => finish({ holderName: holder.value.trim(), issuedBy: by.value.trim() })),
            ],
        };
    });
}

async function giveCopy() {
    if (!(await save(true))) return;
    const target = await pickNearby('Remettre une copie', 'Une copie papier sera ajoutée à l\'inventaire de la personne choisie (une copie par personne).', true);
    if (target == null) return;
    const names = await askCopyNames();
    if (!names) return;
    const res = await api('giveCopy', { id: S.current.id, target, ...names });
    if (res.ok) toast(res.self ? 'Copie ajoutée à votre inventaire.' : `Copie remise à ${res.holder}.`, 'success');
}

async function deletePv() {
    const pv = S.current;
    const ok = await confirmDialog('Supprimer le procès-verbal', `Le PV n° ${pv.number} sera définitivement supprimé.`, 'Supprimer', true);
    if (!ok) return;
    const res = await api('delete', { id: pv.id });
    if (!res.ok) return;
    S.list = S.list.filter((x) => x.id !== pv.id);
    S.dirty = false;
    setCurrent(null);
    toast('Procès-verbal supprimé.', 'success');
}

async function signAsPerson() {
    const pv = S.current;
    const sig = await signaturePad('Votre signature', `PV n° ${pv.number}`,
        'En signant, vous certifiez avoir lu le présent procès-verbal et que vos déclarations y sont fidèlement retranscrites.');
    if (!sig) return;
    const res = await api('signSubmit', { id: pv.id, signature: sig });
    if (res.ok) {
        toast('Procès-verbal signé.', 'success');
        closeUI();
    }
}

async function refuseSign() {
    const ok = await confirmDialog('Refuser de signer', 'La mention « A refusé de signer » sera portée sur le procès-verbal.', 'Refuser', true);
    if (!ok) return;
    const res = await api('signSubmit', { id: S.current.id, refused: true });
    if (res.ok) closeUI();
}

async function requestClose() {
    if (!(await discardOk())) return;
    if (S.mode === 'sign' && S.current) post('request', { name: 'signSubmit', payload: { id: S.current.id, cancel: true } });
    closeUI();
}

document.addEventListener('wheel', (e) => {
    if (e.defaultPrevented || e.ctrlKey) return;
    const dy = e.deltaMode === 1 ? e.deltaY * 32 : e.deltaY;
    for (let el = e.target; el && el !== document.body; el = el.parentElement) {
        if (!(el instanceof Element) || el.scrollHeight <= el.clientHeight + 1 || !/(auto|scroll)/.test(getComputedStyle(el).overflowY)) continue;
        if (dy > 0 ? el.scrollTop + el.clientHeight >= el.scrollHeight - 1 : el.scrollTop <= 0) continue;
        el.scrollTop += dy;
        e.preventDefault();
        return;
    }
}, { passive: false });

const tellHost = (on) => { if (window.parent !== window) window.parent.postMessage({ policeUi: on }, '*'); };

const Paper = (() => {
    let root = null, sheet = null;
    const fit = () => {
        if (!sheet) return;
        sheet.style.zoom = 1;
        sheet.style.minHeight = '0';
        const grow = () => sheet.querySelectorAll('textarea').forEach((t) => { t.style.height = '0'; t.style.height = `${t.scrollHeight}px`; });
        let w = 900;
        for (let i = 0; i < 20; i += 1) {
            sheet.style.width = `${w}px`;
            grow();
            if (sheet.offsetHeight <= w) break;
            w += 80;
        }
        sheet.style.minHeight = `${Math.max(w, sheet.offsetHeight)}px`;
        const scale = Math.min(1, (window.innerHeight * 0.9) / sheet.offsetHeight, (window.innerWidth * 0.94) / sheet.offsetWidth);
        sheet.style.zoom = scale;
    };
    window.addEventListener('resize', fit);
    const hide = () => {
        if (!root) return false;
        root.remove();
        root = sheet = null;
        return true;
    };
    return {
        hide,
        visible: () => !!root,
        show() {
            hide();
            const pv = S.current;
            sheet = S.doc ? buildDoc(S.doc) : (layoutOf(pv.org) === 'gn' ? buildSheetGN(pv, false) : buildSheet(pv, false));
            root = h('div', { id: 'paper', onclick: (e) => { if (e.target === root || e.target === root.firstChild) closeUI(); } },
                h('div', { class: 'paper-scroll' }, sheet),
                h('button', { type: 'button', class: 'paper-close', onclick: () => closeUI() }, 'Fermer (Échap)'));
            document.body.append(root);
            fit();
        },
    };
})();

function closeUI() {
    tellHost(false);
    closeAllModals();
    Paper.hide();
    $('#app').classList.add('hidden');
    S.current = null;
    S.dirty = false;
    S.editing = false;
    $('#sheet-holder').replaceChildren();
    post('exit');
}

function open(data) {
    fitTablet();
    closeAllModals();
    Paper.hide();
    S.config = data.config;
    S.mode = data.mode || 'archive';
    S.copy = !!data.copy;
    S.doc = data.doc || null;
    S.dirty = false;
    S.editing = false;

    if (S.mode === 'archive') {
        S.me = data.me || {};
        S.perms = data.perms || {};
        S.list = data.list || [];
        S.current = null;
        renderArchiveHeader();
        renderList();
        Notif.refresh();
    } else {
        S.perms = { readOnly: true };
        S.current = data.pv || null;
    }

    if (S.copy && (S.doc || S.current)) {
        $('#app').classList.add('hidden');
        tellHost(true);
        Paper.show();
        return;
    }

    $('#archive').classList.toggle('hidden', S.mode !== 'archive');
    $('#app').classList.remove('hidden');
    tellHost(true);
    $('#sheet-scroll').scrollTop = 0;
    renderSheet();
    renderToolbar();
    if (S.mode === 'archive') Justice.onOpen(data, true);
}

async function onRefresh(data) {
    if (S.mode !== 'archive' || !S.current || !data || S.current.id !== data.id) return;
    const res = (await post('request', { name: 'get', payload: { id: data.id } })) || {};
    if (!res.pv || !S.current || S.current.id !== data.id) return;
    S.current.signatures = res.pv.signatures;
    S.current.updatedAt = res.pv.updatedAt;
    renderSheet();
    renderToolbar();
}

window.addEventListener('message', (e) => {
    const { action, data } = e.data || {};
    if (action === 'open') open(data);
    else if (action === 'refresh') onRefresh(data);
    else if (action === 'jrefresh') Justice.onRefresh(data);
    else if (action === 'notify') Notif.show(data || {});
    else if (action === 'close') closeUI();
});

let panelOpen = false;
const openPanel = (fn) => async () => {
    if (panelOpen || busy) return;
    panelOpen = true;
    try { await fn(); } finally { panelOpen = false; }
};
$('#btn-settings').addEventListener('click', openPanel(() => openSettings()));
$('#btn-bell').addEventListener('click', openPanel(() => Notif.openInbox()));

document.addEventListener('keydown', (e) => {
    if (Paper.visible()) {
        if (e.key === 'Escape') { e.preventDefault(); closeUI(); }
        return;
    }
    if ($('#app').classList.contains('hidden')) return;
    if (e.key === 'Escape') {
        e.preventDefault();
        if (modalStack.length) closeModal();
        else run(requestClose);
    } else if (e.key === 's' && e.ctrlKey) {
        e.preventDefault();
        if (S.dirty) run(() => save(false));
    }
});

setInterval(() => {
    if (!S.dirty || !S.current || !S.current.canEdit || modalStack.length) return;
    const a = document.activeElement;
    if (a && (/^(INPUT|TEXTAREA|SELECT)$/.test(a.tagName) || a.isContentEditable)) return;
    run(() => save(true));
}, 20000);

function toast(message, type = 'info') {
    const box = $('#toasts');
    if (!box) return;
    const twin = Array.from(box.children).find((n) => n.dataset.msg === message && !n.classList.contains('out'));
    if (twin) { clearTimeout(twin._out); clearTimeout(twin._rm); twin._out = setTimeout(() => twin.classList.add('out'), 3200); twin._rm = setTimeout(() => twin.remove(), 3600); return; }
    const ic = type === 'success' ? 'check' : type === 'error' ? 'alert' : 'info';
    const el = h('div', { class: `toast ${type}` }, h('span', { class: 't-ic' }, icon(ic)), h('span', {}, message));
    el.dataset.msg = message;
    box.append(el);
    while (box.children.length > 4) box.firstElementChild.remove();
    el._out = setTimeout(() => el.classList.add('out'), 3200);
    el._rm = setTimeout(() => el.remove(), 3600);
}

const Mock = (() => {
    const now = () => Math.floor(Date.now() / 1000);
    const copy = (o) => JSON.parse(JSON.stringify(o));
    const YEAR = new Date().getFullYear();

    const FALLBACK_CONFIG = {
        copies: { enabled: true, requireClosed: true },
        maxContent: 30000,
        cadres: [{ key: 'flagrance', label: 'Enquête de flagrance', text: 'Agissant en enquête de flagrance', art: '53 et suivants' }],
        snippets: {},
        templates: {},
        orgs: {
            police: {
                label: 'Police Nationale', short: 'PN', layout: 'pn', place: 'Paris',
                header: { ministry: ["MINISTÈRE DE L'INTÉRIEUR", 'ET DES OUTRE-MER'], direction: ['PRÉFECTURE DE POLICE'], service: ['DIRECTION DE LA SÉCURITÉ', 'DE PROXIMITÉ'] },
                unitIntro: 'en fonction à la', unit: "Préfecture de Police\nCommissariat Central de Paris",
                residence: 'en résidence au Commissariat Central de Paris',
                stamp: { top: 'POLICE NATIONALE', bottom: 'COMMISSARIAT CENTRAL' }, opjLabel: "L'Officier de Police Judiciaire",
            },
        },
        types: [
            { key: 'constatations', label: 'Constatations', objet: 'Constatations - {infraction}', personSign: false,
                template: '{qualite} {residence}.\nÉtant au service.\nNous transportons sur les lieux, sis : {lieu_faits}.\nOù étant, constatons : \nDont procès-verbal.' },
        ],
    };

    const USERS = {
        police: { name: 'Arnaud RYCKEWAERT', org: 'police', gradeLabel: 'Brigadier-Chef', qualite: 'Officier de Police Judiciaire' },
        gendarmerie: { name: 'Julie MARCHAND', org: 'gendarmerie', gradeLabel: 'Adjudant', qualite: 'Officier de Police Judiciaire' },
        municipale: { name: 'Karim BENSAÏD', org: 'municipale', gradeLabel: 'Agent de police municipale', qualite: 'Agent de Police Judiciaire Adjoint' },
        municipale_apj: { name: 'Sophie LEGRAND', org: 'municipale', gradeLabel: 'Brigadier-chef principal', qualite: 'Agent de Police Judiciaire' },
    };

    const ROLES = [
        ['police', 'Police — Brigadier-Chef (OPJ)', 'police'],
        ['police_chef', 'Police — Commissaire (chef)', 'police'],
        ['gendarmerie', 'Gendarmerie — Adjudant (OPJ)', 'gendarmerie'],
        ['gendarmerie_chef', 'Gendarmerie — Colonel (chef)', 'gendarmerie'],
        ['municipale', 'Police municipale — Agent (APJA)', 'municipale'],
        ['municipale_apj', 'Police municipale — Brigadier-chef principal (APJ)', 'municipale'],
        ['parquet', 'Parquet — Substitut', null],
        ['procureur', 'Parquet — Procureur (chef)', null],
        ['siege', 'Siège — Juge', null],
        ['president', 'Siège — Président (chef)', null],
        ['greffier', 'Greffe — Greffier', null],
        ['avocat', 'Barreau — Avocat', null],
        ['batonnier', 'Barreau — Bâtonnier (chef)', null],
    ];
    let roleKey = 'police';
    const roleUser = () => {
        const j = JusticeMock.current().user;
        return { name: j.name, org: j.org || null, gradeLabel: j.label, qualite: '', jrole: j.role || null, boss: !!j.boss };
    };

    const PEOPLE = [
        { civilite: 'M.', nom: 'Perumal', prenom: 'Bala', naissance: '28/09/1990', lieu_naissance: 'Paris 13e', nationalite: 'française', adresse: '12 rue de Tolbiac, 75013 Paris', profession: 'livreur', telephone: '06 12 45 78 03' },
        { civilite: 'Mme', nom: 'Delacroix', prenom: 'Inès', naissance: '04/03/1995', lieu_naissance: 'Lyon', nationalite: 'française', adresse: '88 boulevard Voltaire, 75011 Paris', profession: 'infirmière', telephone: '06 23 51 86 14' },
        { civilite: 'M.', nom: 'Bourdon', prenom: 'William', naissance: '28/09/1960', lieu_naissance: 'Rouen', nationalite: 'française', adresse: '3 rue des Pyrénées, 75020 Paris', profession: 'mécanicien', telephone: '06 34 62 19 47' },
        { civilite: 'M.', nom: 'Moretti', prenom: 'Lucas', naissance: '15/11/1988', lieu_naissance: 'Turin', nationalite: 'italienne', adresse: '21 rue Lecourbe, 75015 Paris', profession: 'sans profession', telephone: '06 45 73 22 91' },
        { civilite: 'Mme', nom: 'Okafor', prenom: 'Grace', naissance: '09/07/1999', lieu_naissance: 'Paris 11e', nationalite: 'française', adresse: '45 rue Oberkampf, 75011 Paris', profession: 'étudiante', telephone: '06 56 84 30 25' },
    ];

    const SEED = [
        { type: 'interpellation_audition', person: 0, procedure: 'P 26 341 9205/4', infraction: 'Vol avec violence', status: 'draft', ago: 0.04, facts: ['le 16/09/2026 vers 22h30', 'Avenue des Champs-Élysées, 75008 Paris', 'Peugeot 308 grise AB-123-CD'] },
        { type: 'audition_temoin', person: 1, procedure: 'P 26 341 9188/2', infraction: 'Vol avec violence', status: 'closed', ago: 1.2, signed: 'both', facts: ['le 15/09/2026 vers 21h50', 'Rue de Rivoli, 75001 Paris', ''] },
        { type: 'alcool_route', person: 3, procedure: 'P 26 341 9150/1', infraction: 'Conduite sous l’empire d’un état alcoolique', status: 'closed', ago: 2.4, signed: 'both', facts: ['le 14/09/2026 vers 01h15', 'Boulevard périphérique, porte de Bagnolet', 'Renault Mégane noire ZX-482-QP'] },
        { type: 'constatations', person: 2, procedure: 'P 26 341 9102/7', infraction: 'Dégradations volontaires', status: 'draft', ago: 3.1, facts: ['le 13/09/2026 vers 18h00', '3 rue des Pyrénées, 75020 Paris', ''] },
        { type: 'plainte', person: 4, procedure: 'P 26 341 9077/3', infraction: 'Vol de véhicule', status: 'closed', ago: 5.5, signed: 'officer', facts: ['le 11/09/2026 dans la nuit', 'Rue Oberkampf, 75011 Paris', 'Citroën C3 rouge'] },
        { type: 'perquisition', person: 3, procedure: 'P 26 341 9031/0', infraction: 'Détention de stupéfiants', status: 'draft', ago: 8.2, facts: ['le 09/09/2026 vers 06h00', 'Rue Lecourbe, 75015 Paris', ''] },
    ];

    let config = FALLBACK_CONFIG;
    let orgKey = 'police';
    const dbs = {};
    const seqs = {};
    let seeded = false;

    const me = () => (ROLES.find((r) => r[0] === roleKey)[2] ? { ...(USERS[roleKey] || USERS[orgKey]), boss: roleKey === 'police_chef' || roleKey === 'gendarmerie_chef' } : roleUser());
    const typeKey = (k) => (config.types.some((t) => t.key === k) ? k : config.types[0].key);

    function fakeSig(seed) {
        const c = document.createElement('canvas');
        c.width = 360; c.height = 130;
        const g = c.getContext('2d');
        g.strokeStyle = '#1c3d91';
        g.lineWidth = 2.6;
        g.lineCap = g.lineJoin = 'round';
        let r = seed * 9301 + 49297;
        const rnd = () => ((r = (r * 9301 + 49297) % 233280) / 233280);
        g.beginPath();
        let x = 24, y = 78;
        g.moveTo(x, y);
        for (let i = 0; i < 9; i++) {
            const nx = x + 28 + rnd() * 18;
            const ny = 40 + rnd() * 62;
            g.quadraticCurveTo(x + 14, ny - 30 - rnd() * 20, nx, ny);
            x = nx; y = ny;
        }
        g.stroke();
        g.beginPath();
        g.moveTo(30, 108); g.bezierCurveTo(120, 96, 220, 118, 330, 90);
        g.stroke();
        return c.toDataURL('image/png');
    }

    function numberFor(org, seq) {
        const pad = String(seq).padStart(5, '0');
        return (config.orgs[org] || {}).layout === 'gn' ? `${pad}/${YEAR}` : `PN-${String(YEAR).slice(2)}-${pad}`;
    }

    function make(data, extra = {}) {
        const u = me();
        seqs[orgKey] = (seqs[orgKey] || 0) + 1;
        const seq = seqs[orgKey];
        const ts = extra.createdAt || now();
        const pv = {
            id: Date.now() * 10 + Math.floor(Math.random() * 10) + seq, seq, org: orgKey, number: numberFor(orgKey, seq), status: 'draft',
            type: data.type, procedure: (data.procedure !== '__PROC__' && data.procedure) || `${({ gendarmerie: 'G', municipale: 'M' })[orgKey] || 'P'} 26 ${String(Math.ceil((Date.now() - new Date(new Date().getFullYear(), 0, 1)) / 864e5)).padStart(3, '0')} ${String(seq).padStart(4, '0')}/${(seq % 9) + 1}`, affaire: data.affaire, infraction: data.infraction, extra: data.extra || {},
            objet: data.objet, unit: data.unit, person: data.person, content: data.content, signatures: {},
            author: u.name, authorGrade: u.gradeLabel, authorQualite: u.qualite, createdAt: ts, updatedAt: ts,
            canEdit: true, canDelete: true, mine: true,
        };
        pv.content = String(pv.content || '').split('__PROC__').join(pv.procedure);
        dbs[orgKey].unshift(pv);
        return pv;
    }

    function seedOrg(key) {
        orgKey = key;
        dbs[key] = [];
        seqs[key] = 24 - SEED.length;
        S.config = config;
        S.me = me();
        const org = config.orgs[key];
        for (const spec of [...SEED].reverse()) {
            const person = PEOPLE[spec.person];
            const t = typeKey(spec.type);
            const ts = now() - Math.round(spec.ago * 86400);
            const d = {
                type: t, procedure: spec.procedure, affaire: `${person.nom.toUpperCase()} ${person.prenom}`, infraction: spec.infraction,
                objet: '', unit: org.unit, person: { ...person },
                extra: { cadre: (typeOf(t) || {}).cadre || 'flagrance', date_faits: spec.facts[0], lieu_faits: spec.facts[1], vehicule: spec.facts[2] },
            };
            d.objet = objetFor(d);
            d.content = fillAll(templateFor(t, key), buildContext(d, ts, key)).trim();
            const pv = make(d, { createdAt: ts });
            if (spec.status === 'closed') {
                const tp = typeOf(t) || {};
                pv.signatures.officer = { data: fakeSig(pv.seq), name: S.me.name, at: ts + 900 };
                if (spec.signed === 'both' && tp.personSign !== false) pv.signatures.person = { data: fakeSig(pv.seq + 40), name: `${person.prenom} ${person.nom.toUpperCase()}`, at: ts + 600 };
                Object.assign(pv, { status: 'closed', closedAt: ts + 1200, updatedAt: ts + 1200, canEdit: false, canDelete: false });
            }
        }
        dbs[key].sort((a, b) => b.createdAt - a.createdAt);
    }

    const orgRole = () => !!ROLES.find((r) => r[0] === roleKey)[2];
    const everyPv = () => Object.values(dbs).flat();
    const readable = () => {
        if (orgRole()) return dbs[orgKey];
        const closed = everyPv().filter((p) => p.status === 'closed').map((p) => ({ ...p, canEdit: false, canDelete: false, mine: false }));
        return me().jrole === 'avocat' ? closed.filter((p) => JusticeMock.defenseVisible(p.id)) : closed;
    };
    const find = (id) => (orgRole() ? dbs[orgKey] : readable()).find((p) => p.id === id);
    const nameOf = (p) => `${(p.person || {}).nom || ''} ${(p.person || {}).prenom || ''}`;

    function request(name, p) {
        if (name.startsWith('t_')) return TabletteMock.handle(name, p);
        if (name.startsWith('j_') || name.startsWith('duty_')) return JusticeMock.handle(name, p);
        const pv = p.id != null ? find(p.id) : null;
        switch (name) {
            case 'init': return { ...uiData('archive'), me: me() };
            case 'list': {
                const q = String(p.q || '').trim().toLowerCase();
                return {
                    list: copy(readable().filter((x) =>
                        (!p.status || x.status === p.status) && (!p.type || x.type === p.type) &&
                        (!q || [x.number, x.procedure, x.objet, x.affaire, nameOf(x), x.author].join(' ').toLowerCase().includes(q)))),
                };
            }
            case 'get': return pv ? { pv: copy(pv) } : { error: 'Procès-verbal introuvable.' };
            case 'create': return { pv: copy(make(p)) };
            case 'save':
                if (!pv) return { error: 'Procès-verbal introuvable.' };
                Object.assign(pv, editablePayload(p), { updatedAt: now() });
                return { pv: copy(pv) };
            case 'signOfficer':
                pv.signatures.officer = { data: p.signature, name: me().name, at: now() };
                pv.updatedAt = now();
                return { pv: copy(pv) };
            case 'finalize':
                Object.assign(pv, { status: 'closed', closedAt: now(), updatedAt: now(), canEdit: false, canDelete: false });
                return { pv: copy(pv) };
            case 'delete':
                dbs[orgKey].splice(dbs[orgKey].indexOf(pv), 1);
                return { ok: true };
            case 'nearby':
                return { players: [{ id: 12, name: 'William BOURDON', dist: 1.4 }, { id: 31, name: 'Inès DELACROIX', dist: 2.6 }, { id: 47, name: 'Lucas MORETTI', dist: 3.2 }] };
            case 'identity':
                return { identity: { nom: 'Bourdon', prenom: 'William', naissance: '28/09/1960', civilite: 'M.' } };
            case 'giveCopy':
                if (pv.status !== 'closed') return { error: 'Le procès-verbal doit être clôturé.' };
                return p.target === 'self' ? { ok: true, self: true } : { ok: true, holder: 'William BOURDON' };
            case 'requestSign':
                setTimeout(() => {
                    const target = find(p.id);
                    if (!target) return;
                    target.signatures.person = { data: fakeSig(target.seq + 7), name: 'William BOURDON', at: now() };
                    onRefresh({ id: p.id });
                    toast('(aperçu) William BOURDON a signé le procès-verbal.', 'success');
                }, 1600);
                return { ok: true };
            case 'n_list': {
                const t = now();
                return { unread: 3, list: [
                    { id: 1, cat: 'systeme', kind: 'warn', title: 'Plainte sans suite', text: 'PL-26-0002 — Vol à l\'étalage : aucune évolution depuis 4 jours (non prise en charge).', ts: t - 600, read: false },
                    { id: 2, cat: 'mandat', kind: 'warn', title: 'Mandat bientôt expiré', text: 'Le mandat (Mandat de recherche) visant BOURDON William expire dans 36 h — dossier PROC-26-0001.', dossierId: 1, at: t + 36 * 3600, ts: t - 3200, read: false },
                    { id: 3, cat: 'audience', kind: 'audience', title: 'Audience demain', text: 'Audience correctionnelle demain à 09:30 — dossier PROC-26-0001 · Salle 2.', dossierId: 1, at: t + 15 * 3600, ts: t - 5400, read: false },
                    { id: 4, cat: 'gav', kind: 'info', title: 'Garde à vue', text: 'Il reste moins de 15 min de garde à vue — PROC-26-0001.', ts: t - 86400, read: true },
                ] };
            }
            default:
                return { ok: true };
        }
    }

    function uiData(mode) {
        const org = config.orgs[orgKey];
        return {
            mode, config, me: me(),
            perms: orgRole() ? { personSignMandatory: true, canCreate: true, canCopy: true, types: config.types.map((t) => t.key) } : { readOnly: true, canCreate: false, canCopy: false, types: [] },
            list: copy(readable()),
            justice: JusticeMock.init(),
            org,
        };
    }

    function openArchive(selectFirst = true) {
        S.filters = { q: '', type: '', status: '', mine: false };
        $('#f-q').value = '';
        S.config = config;
        S.me = me();
        open(uiData('archive'));
        if (selectFirst && orgRole()) {
            const first = dbs[orgKey].find((p) => p.status === 'draft') || dbs[orgKey][0];
            if (first) run(() => selectPv(first.id));
        }
    }

    function openSign() {
        const pv = copy(dbs[orgKey].find((p) => p.status === 'draft') || dbs[orgKey][0]);
        pv.signatures = { officer: pv.signatures.officer || { data: fakeSig(3), name: me().name, at: now() } };
        open({ mode: 'sign', config, pv });
    }

    function openCopy() {
        const pv = copy(dbs[orgKey].find((p) => p.status === 'closed') || dbs[orgKey][0]);
        pv.copyInfo = { id: 7, holder: 'William BOURDON', issuedBy: me().name, at: now() };
        open({ mode: 'readonly', copy: true, config, pv });
    }

    function setRole(key) {
        const r = ROLES.find((x) => x[0] === key);
        if (!r) return;
        roleKey = key;
        JusticeMock.setUser(key);
        if (r[2]) {
            if (!dbs[r[2]]) seedOrg(r[2]);
            orgKey = r[2];
        }
        S.config = config;
        const sel = document.querySelector('.devbar select');
        if (sel) sel.value = key;
        openArchive();
    }

    function devbar() {
        const bar = h('div', { class: 'devbar' },
            h('div', { class: 'dev-tag' }, h('img', { src: 'logo.png', alt: '' }), 'Parislife', h('i', {}, 'Aperçu interactif')),
            h('label', { class: 'dev-role' }, 'Rôle',
                h('select', { onchange: (e) => setRole(e.target.value) },
                    ROLES.map(([k, l]) => h('option', { value: k, selected: k === roleKey }, l)))),
            h('div', { class: 'dev-spacer' }),
            button([icon('terminal'), '/tablette'], '', () => openArchive(), { title: "Rouvrir la tablette (commande /tablette ou F9)" }),
            button([icon('send'), 'Vue « à signer »'], '', openSign, { title: 'Ce que voit la personne à qui on présente un PV' }),
            button([icon('copy'), 'Vue « copie papier »'], '', openCopy, { title: "Ce que voit le joueur qui utilise l'item de copie" }));
        document.body.append(bar);
    }

    return {
        allPvs: everyPv,
        pvById: (id) => everyPv().find((p) => p.id === Number(id)),
        handle(endpoint, body) {
            const result = endpoint === 'request' ? request(body.name, body.payload || {})
                : endpoint === 'scanPlate' ? { plate: ['AB123CD', 'ZZ999ZZ', 'FK412PM', 'XX404XX'][Math.floor(Math.random() * 4)] } : {};
            return new Promise((resolve) => setTimeout(() => resolve(result), 120));
        },
        boot() {
            document.body.classList.add('dev');
            if (window.PREVIEW_CONFIG) config = window.PREVIEW_CONFIG;
            const params = new URLSearchParams(location.search);
            const wanted = params.get('role') || (params.get('org') === 'gn' ? 'gendarmerie' : 'police');
            seedOrg('gendarmerie');
            seedOrg('municipale');
            seedOrg('police');
            devbar();
            setRole(ROLES.some((r) => r[0] === wanted) ? wanted : 'police');
            const mode = params.get('mode');
            if (mode === 'sign') openSign();
            else if (mode === 'readonly') openCopy();
        },
    };
})();

if (!IN_GAME) {
    window.addEventListener('DOMContentLoaded', () => {
        if (window.PREVIEW_CONFIG) return Mock.boot();
        const s = document.createElement('script');
        s.src = 'preview-data.js';
        s.onload = s.onerror = () => Mock.boot();
        document.head.append(s);
    });
}

const DESIGN_H = 857;
const TABLET_VH = 0.78;

function fitTablet() {
    const dev = document.body.classList.contains('dev') ? 52 : 0;
    const vw = window.innerWidth;
    const vh = window.innerHeight;
    let th = Math.min(vh * TABLET_VH, (vw * 0.88) * 3 / 4.25);
    th = Math.min(th, (vh - dev) * 0.96);
    const tw = th * 4.25 / 3;
    const border = 0.4 * 16;
    const sh = (th - border * 2) * 0.98;
    const sw = (tw - border * 2) * 0.985;
    const scale = sh / DESIGN_H;
    const root = document.documentElement.style;
    root.setProperty('--th', `${th.toFixed(2)}px`);
    root.setProperty('--tw', `${tw.toFixed(2)}px`);
    root.setProperty('--s', scale.toFixed(5));
    root.setProperty('--dw', `${(sw / scale).toFixed(2)}px`);
}

window.addEventListener('resize', fitTablet);
window.addEventListener('DOMContentLoaded', fitTablet);

const Skin = (() => {
    const KEY = 'shado_pv.skin.v2';
    let value = 'secours';
    try { if (localStorage.getItem(KEY) === 'classic') value = 'classic'; } catch (e) { }
    document.documentElement.dataset.skin = value;
    return {
        current: () => value,
        set(v) {
            value = v === 'secours' ? 'secours' : 'classic';
            document.documentElement.dataset.skin = value;
            try { localStorage.setItem(KEY, value); } catch (e) { }
            if (typeof Tablette !== 'undefined') Tablette.restyle();
        },
    };
})();

const Theme = (() => {
    const KEY = 'shado_pv.theme';
    const stored = () => { try { return localStorage.getItem(KEY); } catch (e) { return null; } };
    const apply = (t) => { document.documentElement.dataset.theme = t === 'dark' ? 'dark' : 'light'; };
    apply(stored() || 'light');
    return {
        current: () => document.documentElement.dataset.theme,
        hasChoice: () => !!stored(),
        fallback(t) { if (!stored()) apply(t); },
        set(t) { try { localStorage.setItem(KEY, t); } catch (e) {  } apply(t); },
    };
})();

/* Le thème et l'interface choisis sur la tablette secours s'appliquent aussi ici. */
window.addEventListener('storage', (e) => {
    if (!e.newValue || document.querySelector('.tb-login')) return;
    if (e.key === 'shado_pv.skin.v2') Skin.set(e.newValue);
    if (e.key === 'shado_pv.theme') { Theme.set(e.newValue); if (typeof Tablette !== 'undefined') Tablette.restyle(); }
});

const NOTIF_CATS = [
    ['pv', 'Procès-verbaux'], ['dossier', 'Dossiers'], ['gav', 'Gardes à vue'], ['audience', 'Audiences'],
    ['mandat', 'Mandats'], ['defense', 'Défense'], ['acces', 'Accès et droits'], ['systeme', 'Système'],
];
const NOTIF_ICON = { info: 'info', warn: 'alert', danger: 'alert', ok: 'check', audience: 'calendar' };

const Notif = (() => {
    const KEY = 'shado_pv.notif';
    const MAX_VISIBLE = 4;
    let prefs = { sound: true, volume: 0.45, cats: {} };
    try { prefs = { ...prefs, ...JSON.parse(localStorage.getItem(KEY) || '{}') }; } catch (e) {  }
    let unread = 0;

    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(prefs)); } catch (e) {  } };
    const catLabel = (c) => (c === 'alerte' ? 'Alerte' : c === 'secours' ? 'Secours' : (NOTIF_CATS.find((x) => x[0] === c) || [c, 'Justice'])[1]);
    const dayFmt = new Intl.DateTimeFormat('fr-FR', { weekday: 'short', day: 'numeric', month: 'short' });
    const hourFmt = new Intl.DateTimeFormat('fr-FR', { hour: '2-digit', minute: '2-digit' });
    const whenText = (ts) => `${dayFmt.format(new Date(ts * 1000))} · ${hourFmt.format(new Date(ts * 1000))}`;

    function relTime(ts) {
        const d = Math.max(0, Math.floor(Date.now() / 1000) - ts);
        if (d < 60) return 'à l\u2019instant';
        if (d < 3600) return `il y a ${Math.floor(d / 60)} min`;
        if (d < 86400) return `il y a ${Math.floor(d / 3600)} h`;
        return `il y a ${Math.floor(d / 86400)} j`;
    }

    function play() {
        if (!prefs.sound) return;
        const a = $('#notif-snd');
        if (!a) return;
        a.volume = Math.max(0, Math.min(1, prefs.volume));
        a.currentTime = 0;
        const p = a.play();
        if (p && p.catch) p.catch(() => {  });
    }

    function setUnread(n) {
        unread = Math.max(0, n | 0);
        const b = $('#bell-n');
        if (!b) return;
        b.textContent = unread > 9 ? '9+' : String(unread);
        b.classList.toggle('hidden', unread === 0);
    }

    async function refresh() {
        const res = await post('request', { name: 'n_list', payload: {} });
        if (res && !res.error) setUnread(res.unread || 0);
        return res;
    }

    const tabletOpen = () => !$('#app').classList.contains('hidden');

    function actions(n, dismiss) {
        const list = [];
        if (!tabletOpen()) return list;
        const go = (fn) => () => { dismiss(); post('request', { name: 'n_read', payload: { id: n.id } }); setUnread(unread - 1); run(fn); };
        if (n.dossierId && Justice.available()) list.push(button([icon('folder'), 'Ouvrir le dossier'], 'nt-btn', go(() => Justice.gotoDossier(n.dossierId))));
        if (n.pvId) list.push(button([icon('file'), 'Ouvrir le PV'], 'nt-btn ghost', go(() => Justice.gotoPv(n.pvId))));
        return list;
    }

    function show(n) {
        if (n.key) Array.from($('#notifs').children).filter((c) => c.dataset.key === n.key).forEach((c) => c.remove());
        if (n.remove) return;
        if (n.id) setUnread(unread + 1);
        if (prefs.cats[n.cat] === false) return;
        const kind = NOTIF_ICON[n.kind] ? n.kind : 'info';
        const host = $('#notifs');
        const ms = Math.max(3000, n.duration || 9000);
        let timer = null;
        const el = h('div', { class: `nt k-${kind}`, role: 'status' });
        if (n.key) el.dataset.key = n.key;
        const dismiss = () => {
            clearTimeout(timer);
            if (!el.isConnected || el.classList.contains('out')) return;
            el.classList.add('out');
            setTimeout(() => el.remove(), 280);
        };
        const acts = actions(n, dismiss);
        // ParislifeRP : alerte au format « dispatch » (badges, heure, touches), inspirée de lb-tablet
        const d = n.dispatch;
        if (d && typeof d === 'object') {
            el.classList.add('dsp');
            const prio = ['urgente', 'moyenne', 'basse'].includes(d.priority) ? d.priority : 'moyenne';
            const at = Number(d.at) || Math.floor(Date.now() / 1000);
            const timeEl = h('time', { class: 'dsp-time' }, relTime(at).replace(/^./, (c) => c.toUpperCase()));
            const keyLabel = (k) => ({ UP: '\u2191', DOWN: '\u2193', LEFT: '\u2190', RIGHT: '\u2192' }[String(k).toUpperCase()] || String(k));
            el.append(
                h('div', { class: 'dsp-top' },
                    h('span', { class: `dsp-b p-${prio}` }, prio.charAt(0).toUpperCase() + prio.slice(1)),
                    ...(Array.isArray(d.badges) ? d.badges : []).filter(Boolean).map((b) => h('span', { class: 'dsp-b' }, String(b))),
                    timeEl),
                h('div', { class: 'dsp-title' }, n.title || 'Alerte'),
                h('div', { class: 'dsp-text' }, n.text || ''),
                Array.isArray(d.keys) && d.keys.length ? h('div', { class: 'dsp-keys' },
                    ...d.keys.filter((k) => k && k.key).map((k) => h('span', { class: 'dsp-k' },
                        ...String(k.key).split('/').map((x) => h('kbd', { class: 'dsp-kc' }, keyLabel(x))), String(k.label || '')))) : null,
                h('i', { class: 'nt-bar', style: `animation-duration:${ms}ms` }));
            const tick = setInterval(() => {
                if (!el.isConnected) return clearInterval(tick);
                timeEl.textContent = relTime(at).replace(/^./, (c) => c.toUpperCase());
            }, 15000);
        } else el.append(
            h('div', { class: 'nt-ic' }, icon(NOTIF_ICON[kind])),
            h('div', { class: 'nt-body' },
                h('div', { class: 'nt-app' }, h('span', {}, catLabel(n.cat)), h('time', {}, '\u00c0 l\u2019instant')),
                h('div', { class: 'nt-title' }, n.title || 'Notification'),
                h('div', { class: 'nt-text' }, n.text || ''),
                n.at ? h('div', { class: 'nt-when' }, icon('calendar'), whenText(n.at)) : null,
                acts.length ? h('div', { class: 'nt-act' }, acts)
                    : ((n.dossierId || n.pvId) && !tabletOpen() ? h('div', { class: 'nt-hint' }, `Ouvrez la tablette (/${n.command || 'pv'}) pour y répondre.`) : null)),
            button(icon('x'), 'nt-x', dismiss, { title: 'Fermer' }),
            h('i', { class: 'nt-bar', style: `animation-duration:${ms}ms` }));
        host.append(el);
        while (host.children.length > MAX_VISIBLE) host.firstElementChild.remove();
        const arm = () => { timer = setTimeout(dismiss, ms); };
        el.addEventListener('mouseenter', () => { clearTimeout(timer); el.classList.add('hold'); });
        el.addEventListener('mouseleave', () => { el.classList.remove('hold'); arm(); });
        arm();
        if (!n.silent) play();
    }

    const iconFor = (n) => icon(NOTIF_ICON[NOTIF_ICON[n.kind] ? n.kind : 'info']);

    async function openInbox() {
        const res = await api('n_list');
        if (res.error) return;
        let items = res.list || [];
        let filter = 'all';
        const listEl = h('div', { class: 'ib-list' });
        const seg = h('div', { class: 'seg' });

        const draw = () => {
            const shown = items.filter((n) => filter === 'all' || !n.read);
            seg.replaceChildren(
                ...[['all', 'Toutes'], ['unread', `Non lues${items.some((n) => !n.read) ? ` (${items.filter((n) => !n.read).length})` : ''}`]].map(([k, l]) =>
                    h('button', { type: 'button', class: filter === k ? 'on' : '', onclick: () => { filter = k; draw(); } }, l)));
            if (!shown.length) {
                listEl.replaceChildren(h('div', { class: 'ib-empty' }, icon('bell'), h('b', {}, filter === 'all' ? 'Aucune notification' : 'Tout est lu'), h('span', {}, 'Les nouveaux événements apparaîtront ici.')));
                return;
            }
            listEl.replaceChildren(...shown.map((n) => h('div', { class: `ib-row k-${NOTIF_ICON[n.kind] ? n.kind : 'info'}${n.read ? '' : ' unread'}` },
                h('div', { class: 'nt-ic' }, iconFor(n)),
                h('div', { class: 'ib-main' },
                    h('div', { class: 'ib-top' }, h('b', {}, n.title), h('span', {}, `${catLabel(n.cat)} · ${relTime(n.ts)}`)),
                    h('div', { class: 'ib-text' }, n.text),
                    n.at ? h('div', { class: 'nt-when' }, icon('calendar'), whenText(n.at)) : null,
                    (n.dossierId && Justice.available()) || n.pvId ? h('div', { class: 'ib-act' },
                        n.dossierId && Justice.available() ? button([icon('folder'), 'Ouvrir le dossier'], 'btn sm', () => leave(n, () => Justice.gotoDossier(n.dossierId))) : null,
                        n.pvId ? button([icon('file'), 'Ouvrir le PV'], 'btn sm', () => leave(n, () => Justice.gotoPv(n.pvId))) : null) : null))));
        };

        let finishRef = null;
        const leave = async (n, fn) => {
            await markRead(n);
            finishRef(true);
            await run(fn);
        };
        const markRead = async (n) => {
            if (n.read) return;
            n.read = true;
            const r = await post('request', { name: 'n_read', payload: { id: n.id } });
            if (r && r.unread != null) setUnread(r.unread);
        };

        await dialog((finish) => {
            finishRef = finish;
            draw();
            return {
                title: 'Notifications', sub: 'Boîte de réception', icon: 'bell', wide: true,
                body: h('div', { class: 'inbox' }, seg, listEl),
                foot: [
                    button('Tout marquer comme lu', 'ghost', async () => {
                        const r = await post('request', { name: 'n_read', payload: { all: true } });
                        items.forEach((n) => { n.read = true; });
                        setUnread(r && r.unread != null ? r.unread : 0);
                        draw();
                    }),
                    button('Fermer', 'primary', () => finish(true)),
                ],
            };
        });
    }

    return {
        show, refresh, setUnread, openInbox, relTime, whenText,
        prefs: () => prefs,
        setPref(key, value) { prefs[key] = value; save(); },
        setCat(cat, on) { prefs.cats[cat] = on; save(); },
        preview: play,
    };
})();
