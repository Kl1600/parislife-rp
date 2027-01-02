'use strict';

const interTitle = i => `#${i.id} · ${i.motif || '—'}`;
const prioClass = p => /absolue/i.test(p || '') ? 'ua' : /relative/i.test(p || '') ? 'ur' : 'nu';
function prioBadge(p) { return p ? `<span class="tag ${prioClass(p)}"><i></i>${esc(p)}</span>` : ''; }
function interStatusTag(i) {
    if (i.status === 'cloturee') return '<span class="tag nu"><i></i>Clôturée</span>';
    if (i.status === 'attente') return '<span class="tag ua"><i></i>En attente</span>';
    return '<span class="tag ok"><i></i>Engagée</span>';
}
function interVehSummary(i) {
    const own = i.vehicles.map(vehById).filter(Boolean);
    const oth = i.vehicles.map(id => A(S.live.others).find(o => o.id === id)).filter(Boolean);
    const out = [];
    if (own.length) { const last = own.find(v => Number(v.intervention) === Number(i.id)) || own[0]; out.push(`<span class="svc own"><b>${esc(jobCfg(S.me.jobKey).shortLabel || '')}</b> ${own.length} engin${own.length > 1 ? 's' : ''} · ${esc(statusOf(last.status).label)}</span>`); }
    const byJob = {};
    oth.forEach(o => { byJob[o.job] = (byJob[o.job] || 0) + 1; });
    Object.entries(byJob).forEach(([j, n]) => out.push(`<span class="svc"><b>${esc(jobCfg(j).shortLabel || j)}</b> ${n} engin${n > 1 ? 's' : ''}</span>`));
    Object.entries(i.renforts || {}).forEach(([j, st]) => { if (!byJob[j] && j !== S.me.jobKey) out.push(`<span class="svc wait"><b>${esc(jobCfg(j).shortLabel || j)}</b> ${st === 'attente' ? 'en attente' : 'engagé'}</span>`); });
    if (i.renforts && i.renforts[S.me.jobKey] === 'attente') out.push(`<span class="svc wait"><b>${esc(jobCfg(S.me.jobKey).shortLabel || '')}</b> renfort demandé</span>`);
    return out.join('');
}

Pages.home = {
    mount(el) {
        this.el = el;
        this.update();
    },
    update() {
        const L_ = S.live;
        const inters = L_.interventions;
        const waiting = inters.filter(i => i.status === 'attente').length;
        const avail = L_.vehicles.filter(isAvailable).length;
        const onInter = new Set();
        L_.vehicles.filter(v => v.intervention).forEach(v => crewMembers(v).forEach(m => onInter.add(m.identifier)));
        const fires = activeFires();
        const stnTxt = !L_.settings.stationnaireEnabled ? 'Poste désactivé — mode automatique' : L_.stationnaires.length ? `Stationnaire : ${L_.stationnaires.map(s => s.name).join(', ')}` : 'Aucun stationnaire — mode automatique';
        this.el.innerHTML = `
            <div class="page-head"><h2>Tableau de bord <small>Vue d'ensemble de l'activité</small></h2>
                <div class="actions"><span class="mode-pill ${stationnaireMode() ? 'on' : ''}"><i></i>${esc(stnTxt)}</span></div></div>
            <div class="kpi-row ${canFire() ? 'k5' : ''}">
                <button class="kpi2" data-go="interventions"><span class="ic" style="--k:#d42a2a"><i class="fa-solid fa-tower-broadcast"></i></span><div><b>${inters.length}</b><small>Interventions<br>en cours</small></div></button>
                <button class="kpi2" data-go="stationnaire"><span class="ic" style="--k:#e0a100"><i class="fa-solid fa-hourglass-half"></i></span><div><b>${waiting}</b><small>En attente<br>d'engin</small></div></button>
                <button class="kpi2" data-go="engins"><span class="ic" style="--k:#2e9e5b"><i class="fa-solid fa-truck-field"></i></span><div><b>${avail}/${L_.vehicles.length}</b><small>Engins<br>disponibles</small></div></button>
                <button class="kpi2" data-go="garde"><span class="ic" style="--k:#3d3a35"><i class="fa-solid fa-users"></i></span><div><b>${onInter.size}</b><small>Personnels<br>sur intervention</small></div></button>
                ${canFire() ? `<button class="kpi2" data-go="incendie"><span class="ic" style="--k:#e06a00"><i class="fa-solid fa-fire"></i></span><div><b>${fires.length}</b><small>Feux<br>actifs</small></div></button>` : ''}
            </div>
            <div class="dash-grid">
                <div class="dash-col">
                    <div class="card dcard"><div class="dhead"><b>Interventions en cours</b><button class="link" data-go="interventions">Tout voir <i class="fa-solid fa-chevron-right"></i></button></div>
                        <table class="table mini"><thead><tr><th style="width:calc(60 * var(--px))">Heure</th><th>Type</th><th>Lieu</th><th style="width:calc(110 * var(--px))">Statut</th></tr></thead>
                        <tbody>${inters.slice(0, 8).map(i => `<tr class="click" data-inter="${i.id}"><td><b>${fmtTime(i.createdAt)}</b></td>
                            <td><div class="tcell"><span class="dot" style="background:${interColor(i)}"></span><b>${esc(i.motif)}</b></div><small class="muted">${esc(i.numero)}${i.priorite ? ' · ' + esc(i.priorite) : ''}</small></td>
                            <td class="muted">${esc(i.adresse || '—')}</td><td>${interStatusTag(i)}</td></tr>`).join('') || `<tr><td colspan="4">${emptyState('fa-circle-check', 'Aucune intervention en cours')}</td></tr>`}</tbody></table></div>
                    <div class="dash-2 ${canFire() ? '' : 'one'}">
                        ${canFire() ? `<div class="card dcard"><div class="dhead"><b><i class="fa-solid fa-fire" style="color:#e06a00"></i> Incendies</b><button class="link" data-go="incendie">Ouvrir <i class="fa-solid fa-chevron-right"></i></button></div>
                            ${fires.slice(0, 4).map(f => `<div class="mini-row" data-fire="${f.id}"><span class="ic" style="background:${fireCat(f.categorie)?.color || '#d42a2a'}"><i class="fa-solid ${fireCat(f.categorie)?.icon || 'fa-fire'}"></i></span><div><b>${esc(fireCat(f.categorie)?.label || 'Feu')}</b><small>${esc(f.street || '—')} · ${ago(f.createdAt)}</small></div></div>`).join('') || emptyState('fa-fire-extinguisher', 'Aucun feu détecté')}</div>` : ''}
                        <div class="card dcard"><div class="dhead"><b><i class="fa-solid fa-phone-volume" style="color:var(--main)"></i> Appels en attente</b><button class="link" data-go="sta">Golf <i class="fa-solid fa-chevron-right"></i></button></div>
                            ${L_.calls.slice(0, 4).map(c => `<div class="mini-row" data-go="sta"><span class="ic" style="background:${c.type === '15' ? '#1c9ad6' : 'var(--bad)'}">${esc(c.type)}</span><div><b>${esc(c.name)}</b><small>${esc(c.message)}</small></div></div>`).join('') || emptyState('fa-phone-slash', 'Aucun appel')}</div>
                    </div>
                </div>
                <div class="dash-col">
                    <div class="card dcard"><div class="dhead"><b>Raccourcis rapides</b></div>
                        <button class="btn primary block" id="d-new"><i class="fa-solid fa-plus"></i>Nouvelle intervention</button>
                        ${canFire() ? `<button class="btn block soft-red" id="d-fire" style="margin-top:calc(7 * var(--px))"><i class="fa-solid fa-fire"></i>Fiche alerte incendie</button>` : ''}
                        <button class="btn block soft-red" id="d-veh" style="margin-top:calc(7 * var(--px))"><i class="fa-solid fa-truck"></i>${myVehicle() ? `Mon engin : ${esc(myVehicle().label)}` : 'Choisir un engin'}</button>
                        <button class="btn block ghost" data-go="engins" style="margin-top:calc(4 * var(--px))"><i class="fa-solid fa-table-cells"></i>Voir les engins</button></div>
                    <div class="card dcard" style="flex:1;min-height:0;display:flex;flex-direction:column"><div class="dhead"><b>Annonces</b>${S.me.isManager ? '<button class="link" id="d-ann"><i class="fa-solid fa-plus"></i> Publier</button>' : ''}</div>
                        <div class="scroll" style="flex:1">${A(L_.annonces).map(a => `<div class="ann"><div class="t"><b>${esc(a.title)}</b>${S.me.isManager ? `<button class="x-btn" data-dann="${a.id}"><i class="fa-solid fa-xmark"></i></button>` : ''}</div>${a.content ? `<p>${esc(a.content)}</p>` : ''}<small>${esc(a.author || '')} · ${fmtDT(a.created_at)}</small></div>`).join('') || `<div class="empty" style="padding:calc(18 * var(--px))">Aucune annonce.</div>`}</div></div>
                </div>
            </div>`;
        const el = this.el;
        $$('[data-go]', el).forEach(b => b.onclick = () => go(b.dataset.go));
        $$('[data-inter]', el).forEach(b => b.onclick = () => go('interventions', { id: Number(b.dataset.inter) }));
        $$('[data-fire]', el).forEach(b => b.onclick = () => { const f = A(S.live.fires).find(x => x.id == b.dataset.fire); if (f?.interId) go('interventions', { id: f.interId }); else go('incendie'); });
        $('#d-new', el).onclick = () => openAlertModal({});
        const df = $('#d-fire', el); if (df) df.onclick = () => openFireAlert({});
        $('#d-veh', el).onclick = () => myVehicle() ? go('operationnel') : openPickVehicle();
        const da = $('#d-ann', el); if (da) da.onclick = () => openAnnonceModal();
        $$('[data-dann]', el).forEach(b => b.onclick = async () => { if (await confirmBox('Supprimer cette annonce ?', 'Supprimer')) result(await api('deleteAnnonce', { id: Number(b.dataset.dann) }), 'Annonce supprimée'); });
    },
};

function openAnnonceModal() {
    const m = modal({
        title: '<i class="fa-solid fa-bullhorn"></i> Publier une annonce', size: 'sm',
        body: `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Titre</label><input class="inp" id="an-t" maxlength="120"></div>
            <div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Contenu</label><textarea class="inp" id="an-c" rows="5"></textarea></div>
            <label class="check"><input type="checkbox" id="an-b" checked>Envoyer aussi un bip à tout le service</label>`,
        foot: '<button class="btn" data-c>Annuler</button><button class="btn primary" data-ok><i class="fa-solid fa-paper-plane"></i>Publier</button>',
    });
    $('[data-c]', m.el).onclick = () => m.close();
    $('[data-ok]', m.el).onclick = async () => {
        if (result(await api('addAnnonce', { title: $('#an-t', m.el).value, content: $('#an-c', m.el).value, bip: $('#an-b', m.el).checked }), 'Annonce publiée')) m.close();
    };
}

Pages.interventions = {
    mount(el, params) {
        this.el = el;
        this.tab = 'cours';
        this.sel = params.id || null;
        this.hist = [];
        el.innerHTML = `
            <div class="page-head"><h2>Interventions <small>Appels en cours et historique</small></h2></div>
            <div class="iv-grid">
                <div class="iv-left">
                    <div class="iv-tabs"><button data-t="cours"></button><button data-t="hist">Historique 24h</button><button class="iv-add" id="iv-new" title="Nouvelle intervention"><i class="fa-solid fa-plus"></i></button></div>
                    <div class="scroll" id="iv-list" style="flex:1"></div>
                </div>
                <div class="card iv-detail" id="iv-detail"></div>
            </div>`;
        $$('[data-t]', el).forEach(b => b.onclick = async () => { this.tab = b.dataset.t; if (this.tab === 'hist') await this.loadHist(); this.update(); });
        $('#iv-new', el).onclick = () => openAlertModal({});
        if (this.sel && !interById(this.sel)) { this.tab = 'hist'; this.loadHist().then(() => this.update()); }
        this.update();
        loadHydrants();
    },
    async loadHist() {
        const r = await api('history', { hours: 24 });
        this.hist = A(r?.rows).map(i => ({ ...i, vehicles: A(i.vehicles), agents: A(i.agents), timeline: A(i.timeline), renforts: i.renforts || {} }));
    },
    list() { return this.tab === 'hist' ? this.hist : S.live.interventions; },
    update() {
        const el = this.el;
        $('[data-t="cours"]', el).textContent = `En cours (${S.live.interventions.length})`;
        $$('[data-t]', el).forEach(b => b.classList.toggle('on', b.dataset.t === this.tab));
        const list = this.list();
        $('#iv-list', el).innerHTML = list.map(i => `
            <div class="iv-card ${Number(i.id) === Number(this.sel) ? 'on' : ''}" data-iv="${i.id}" style="--c:${interColor(i)}">
                <div class="t"><b>${esc(interTitle(i))}</b><time>${fmtTime(i.createdAt)}</time></div>
                <p><i class="fa-solid fa-location-dot"></i> ${esc(i.adresse || 'Adresse non renseignée')}</p>
                <div class="tags">${interStatusTag(i)}${prioBadge(i.priorite)}${catBadge(i.categorie)}</div>
                <div class="svcs">${interVehSummary(i)}</div>
            </div>`).join('') || emptyState(this.tab === 'hist' ? 'fa-clock-rotate-left' : 'fa-circle-check', this.tab === 'hist' ? 'Aucune intervention clôturée sur 24 h' : 'Aucune intervention en cours');
        $$('[data-iv]', el).forEach(b => b.onclick = () => { this.sel = Number(b.dataset.iv); this.update(); });
        this.drawDetail();
    },
    current() { return this.list().find(i => Number(i.id) === Number(this.sel)) || (this.tab === 'cours' ? null : null); },
    drawDetail() {
        const box = $('#iv-detail', this.el);
        const i = this.current();
        if (!i) {
            box.innerHTML = `<div class="iv-empty"><span><i class="fa-solid fa-tower-broadcast"></i></span><b>Aucune intervention sélectionnée</b><p>Choisissez une intervention dans la liste pour afficher son détail.</p></div>`;
            return;
        }
        const closed = i.status === 'cloturee';
        const keepNote = $('#iv-note', box)?.value || '';
        const hadFocus = document.activeElement && document.activeElement.id === 'iv-note';
        const scrollTop = $('.iv-body', box)?.scrollTop || 0;
        const jobs = this.servicesHtml(i);
        box.innerHTML = `
            <div class="iv-head">
                <div><h3>${esc(interTitle(i))}</h3><div class="tags">${interStatusTag(i)}${A(Object.keys(i.renforts || {})).map(j => `<span class="tag nu">${esc(jobCfg(j).shortLabel || j)}</span>`).join('')}${conduiteBadge(i.conduite)}${catBadge(i.categorie)}</div></div>
                ${prioBadge(i.priorite)}
            </div>
            <div class="iv-actions">
                <button class="btn" id="iv-gps" ${i.coords?.x !== undefined ? '' : 'disabled'}><i class="fa-solid fa-location-crosshairs"></i>GPS</button>
                ${closed ? '' : `<button class="btn" id="iv-eng"><i class="fa-solid fa-truck"></i>Engager un engin</button>`}
                <button class="btn" id="iv-bilan"><i class="fa-solid fa-file-medical"></i>Bilan victime</button>
                ${canFire() ? `<button class="btn" id="iv-fire"><i class="fa-solid fa-fire"></i>${i.categorie ? 'Bilan incendie' : 'Fiche incendie'}</button>` : ''}
                ${closed ? '' : `<button class="btn" id="iv-edit"><i class="fa-solid fa-pen"></i>Modifier</button><button class="btn danger" id="iv-close"><i class="fa-solid fa-flag-checkered"></i>Clôturer</button>`}
            </div>
            <div class="iv-body scroll">
                <div class="iv-info">
                    <div><small>Adresse</small><span>${esc(i.adresse || '—')}</span></div>
                    <div><small>Requérant</small><span>${esc(i.requerant || i.demandeur || '—')}</span></div>
                    <div><small>Téléphone</small><span>${esc(i.telephone || '—')}</span></div>
                    <div><small>Créé par</small><span>${esc(i.createdBy || '—')}</span></div>
                    <div><small>Créé le</small><span>${fmtDT(i.createdAt)}</span></div>
                    <div><small>Service</small><span>${esc(jobCfg(i.job).shortLabel || i.job || '—')}</span></div>
                    <div class="full"><small>Renseignements</small><span class="pre">${esc(i.details || '—')}</span></div>
                    ${i.observations ? `<div class="full"><small>Observations stationnaire</small><span class="pre">${esc(i.observations)}</span></div>` : ''}
                    ${closed && i.crss ? `<div class="full"><small>CRSS</small><span class="pre mono">${esc(i.crss)}</span></div>` : ''}
                </div>
                <div class="iv-sec"><div class="sec-title dark">Services engagés <span class="muted" style="margin-left:auto;font-weight:600;text-transform:none;letter-spacing:0">${i.vehicles.length} engin(s)</span></div>${jobs}</div>
                ${closed ? '' : `<div class="iv-sec"><div class="sec-title dark"><i class="fa-solid fa-lightbulb"></i>Aide à la décision</div>${this.aideHtml(i)}</div>`}
                <div class="iv-sec"><div class="sec-title dark">Main courante</div>
                    ${closed ? '' : `<div class="input-group" style="margin-bottom:calc(8 * var(--px))"><input class="inp" id="iv-note" placeholder="Ajouter un message à la main courante..." value="${esc(keepNote)}"><button class="btn" id="iv-addnote"><i class="fa-solid fa-paper-plane"></i></button></div>`}
                    <div class="timeline" style="padding:0 0 0 calc(6 * var(--px))">${i.timeline.slice().reverse().map(t => `<div class="tl-item"><time>${fmtTime(t.t)}</time><span>${esc(t.txt)}</span></div>`).join('')}</div></div>
            </div>`;
        $('.iv-body', box).scrollTop = scrollTop;
        if (hadFocus && $('#iv-note', box)) { const n = $('#iv-note', box); n.focus(); n.setSelectionRange(n.value.length, n.value.length); }
        $('#iv-gps', box).onclick = () => cli('gps', i.coords);
        $('#iv-bilan', box).onclick = () => go('bilan', { create: true, interventionId: i.id });
        const fb = $('#iv-fire', box);
        if (fb) fb.onclick = () => i.categorie ? openFireBilan({ inter: i }) : openFireAlert({ inter: i });
        if (closed) return;
        $('#iv-eng', box).onclick = () => openEngageModal(i);
        $('#iv-edit', box).onclick = () => openInterEdit(i);
        $('#iv-close', box).onclick = () => openCrssModal(i, null);
        const sendNote = async () => { const v = $('#iv-note', box).value.trim(); if (!v) return; $('#iv-note', box).value = ''; result(await api('addNote', { id: i.id, text: v })); };
        $('#iv-addnote', box).onclick = sendNote;
        $('#iv-note', box).onkeydown = e => { if (e.key === 'Enter') sendNote(); };
        $$('[data-dis]', box).forEach(b => b.onclick = async () => { if (await confirmBox(`Désengager <b>${esc(vehById(b.dataset.dis)?.label)}</b> de l'intervention ?`, 'Désengager')) result(await api('disengage', { id: i.id, vehicleId: b.dataset.dis }), 'Engin désengagé'); });
        $$('[data-eng1]', box).forEach(b => b.onclick = async () => result(await api('engage', { id: i.id, vehicles: [b.dataset.eng1] }), `${vehById(b.dataset.eng1)?.label} engagé`));
        $$('[data-hgps]', box).forEach(b => b.onclick = () => { const h = A(S.hydrants).find(x => x.id == b.dataset.hgps); if (h) cli('gps', { x: h.x, y: h.y }); });
        $$('[data-renf]', box).forEach(b => b.onclick = async () => result(await api('requestRenfort', { id: i.id, job: b.dataset.renf }), 'Renfort demandé'));
    },
    servicesHtml(i) {
        const own = i.vehicles.map(vehById).filter(Boolean);
        const others = i.vehicles.map(id => A(S.live.others).find(o => o.id === id)).filter(Boolean);
        const cols = [];
        const vRow = (v, mine) => {
            const s = statusOf(v.status), on = Number(v.intervention) === Number(i.id);
            return `<div class="sv-row ${on ? '' : 'off'}"><span class="dot" style="background:${s.color}"></span><b>${esc(v.label)}</b><small>${esc(v.type)} · ${mine ? crewMembers(v).length : (v.crewCount ?? 0)} pers.</small>
                <span class="st-chip" style="color:${s.color}">${esc(on ? s.short : 'DÉSENGAGÉ')}</span>${mine && on && i.status !== 'cloturee' ? `<button class="x-btn" data-dis="${v.id}" title="Désengager"><i class="fa-solid fa-xmark"></i></button>` : ''}</div>`;
        };
        const ownJob = i.job || S.me.jobKey;
        const jobsSeen = new Set();
        const col = (job, rows, roleTxt) => {
            jobsSeen.add(job);
            return `<div class="sv-col ${job === S.me.jobKey ? 'me' : ''}"><div class="sv-h"><b>${esc(jobCfg(job).shortLabel || job)}</b><span>${roleTxt}</span></div>${rows || '<div class="muted sv-none">Aucun engin engagé pour le moment</div>'}</div>`;
        };
        const ownRows = own.map(v => vRow(v, true)).join('');
        if (S.me.jobKey === ownJob) cols.push(col(ownJob, ownRows, i.status === 'attente' ? 'En attente' : 'Propriétaire'));
        else {
            const oRows = others.filter(o => o.job === ownJob).map(v => vRow(v, false)).join('');
            cols.push(col(ownJob, oRows, 'Propriétaire'));
            const st = (i.renforts || {})[S.me.jobKey];
            cols.push(col(S.me.jobKey, ownRows, st === 'attente' ? '<em class="wait">● En attente</em>' : st ? 'Renfort' : 'Alerte partagée'));
        }
        const byJob = {};
        others.filter(o => o.job !== ownJob).forEach(o => { (byJob[o.job] = byJob[o.job] || []).push(o); });
        Object.entries(i.renforts || {}).forEach(([j]) => { if (!byJob[j]) byJob[j] = []; });
        Object.entries(byJob).forEach(([j, l]) => { if (!jobsSeen.has(j)) cols.push(col(j, l.map(v => vRow(v, false)).join(''), (i.renforts || {})[j] === 'attente' ? '<em class="wait">● En attente</em>' : 'Renfort')); });
        const renfBtns = i.status === 'cloturee' ? '' : Object.entries(S.cfg.jobs).filter(([j]) => !jobsSeen.has(j)).map(([j, c]) => `<button class="btn sm" data-renf="${esc(j)}"><i class="fa-solid fa-plus"></i>Renfort ${esc(c.shortLabel || j)}</button>`).join('');
        return `<div class="sv-grid">${cols.join('')}</div>${renfBtns ? `<div style="display:flex;gap:calc(6 * var(--px));margin-top:calc(8 * var(--px))">${renfBtns}</div>` : ''}`;
    },
    aideHtml(i) {
        if (!i.coords || i.coords.x === undefined) return '<div class="muted" style="font-size:calc(11 * var(--px))">Pas de position GPS sur cette intervention : impossible de calculer les distances.</div>';
        const vehs = S.live.vehicles.filter(isAvailable).map(v => ({ v, d: dist(vehPos(v), i.coords), base: vehPos(v)?.atBase })).filter(x => x.d !== null).sort((a, b) => a.d - b.d).slice(0, 4);
        const hyd = A(S.hydrants).map(h => ({ h, d: dist(h, i.coords) })).sort((a, b) => a.d - b.d).slice(0, 4);
        return `<div class="aide">
            <div><div class="aide-h"><i class="fa-solid fa-truck"></i>Engins les plus proches</div>
                ${vehs.map(x => `<div class="aide-row"><span class="dot" style="background:${statusOf(x.v.status).color}"></span><div><b>${esc(x.v.label)}</b><small>${esc(x.v.type)} · ${esc(statusOf(x.v.status).label)}${x.base ? ' · en caserne' : ''}</small></div><span class="d">${fmtDist(x.d)}</span><button class="btn sm primary" data-eng1="${x.v.id}">Engager</button></div>`).join('') || '<div class="muted sv-none">Aucun engin disponible.</div>'}</div>
            <div><div class="aide-h"><i class="fa-solid fa-droplet"></i>Points d'eau</div>
                ${hyd.map(x => `<div class="aide-row"><span class="hyd"><i class="fa-solid fa-fire-extinguisher"></i></span><div><b>${esc(x.h.label || 'Poteau incendie')}</b><small>N° ${x.h.id}</small></div><span class="d">${fmtDist(x.d)}</span><button class="btn sm" data-hgps="${x.h.id}"><i class="fa-solid fa-route"></i></button></div>`).join('') || '<div class="muted sv-none">Aucun point d\'eau enregistré. Utilisez « Repérer les bornes » sur la carte.</div>'}</div>
        </div>`;
    },
};

async function loadHydrants(force) {
    if (S.hydrants && !force && S.hydrantsN === S.live.hydrants) return S.hydrants;
    const r = await api('hydrants');
    S.hydrants = A(r?.list);
    S.hydrantsN = S.live.hydrants;
    if (currentPage && currentPage.update && (S.page === 'interventions' || S.page === 'carte')) currentPage.update();
    return S.hydrants;
}

function openInterEdit(i) {
    const f = { adresse: i.adresse || '', details: i.details || '', requerant: i.requerant || '', telephone: i.telephone || '', priorite: i.priorite || '', coords: null, categorie: i.categorie || '' };
    const m = modal({
        title: `<i class="fa-solid fa-pen"></i> Modifier ${esc(i.numero)}`,
        body: `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Adresse</label><div class="input-group"><input class="inp" data-b="adresse"><button class="btn" id="ie-me" title="Ma position"><i class="fa-solid fa-person"></i></button><button class="btn" id="ie-wp" title="Mon point GPS"><i class="fa-solid fa-map-pin"></i></button></div></div>
            <div class="grid3" style="margin-bottom:calc(10 * var(--px))"><div class="field"><label>Requérant</label><input class="inp" data-b="requerant"></div><div class="field"><label>Téléphone</label><input class="inp" data-b="telephone"></div>
                <div class="field"><label>Priorité</label><select class="inp" data-b="priorite"><option value="">—</option>${A(S.cfg.priorites).map(p => `<option>${esc(p)}</option>`).join('')}</select></div></div>
            ${canFire() ? `<div class="field" style="margin-bottom:calc(10 * var(--px))"><label>Catégorie incendie</label><select class="inp" data-b="categorie"><option value="">— Aucune —</option>${fireCats().map(c => `<option value="${c.id}">${esc(c.label)}</option>`).join('')}</select></div>` : ''}
            <div class="field"><label>Renseignements</label><textarea class="inp" rows="6" data-b="details"></textarea></div>`,
        foot: '<button class="btn" data-c>Annuler</button><button class="btn primary" data-ok>Enregistrer</button>',
    });
    bind(m.el, f);
    const setLoc = r => { if (!r?.ok) return toast(r?.msg || 'Position indisponible.', 'error'); f.coords = r.coords; if (r.street) { f.adresse = r.street; $('[data-b="adresse"]', m.el).value = r.street; } toast('Position enregistrée', 'info'); };
    $('#ie-me', m.el).onclick = async () => setLoc(await cli('myLocation'));
    $('#ie-wp', m.el).onclick = async () => setLoc(await cli('waypoint'));
    $('[data-c]', m.el).onclick = () => m.close();
    $('[data-ok]', m.el).onclick = async () => { if (result(await api('updateIntervention', { id: i.id, ...f }), 'Intervention mise à jour')) m.close(); };
}

function openEngageModal(i) {
    const sel = new Set();
    const m = modal({
        title: `Engager un engin · #${esc(i.id)}`, size: '', light: true,
        body: `<div class="eng-list" id="en-v"></div>
               <div class="row" style="margin-top:calc(10 * var(--px));align-items:flex-end"><div class="field"><label>Sonnerie (ronfleur)</label><select class="inp" id="en-sound">${A(S.cfg.sounds).map(s => `<option value="${esc(s.file)}">${esc(s.label)}</option>`).join('')}</select></div>
               <button class="btn" id="en-auto" style="flex:none"><i class="fa-solid fa-wand-magic-sparkles"></i>Proposition auto</button></div>`,
        foot: `<button class="btn ghost" data-c>Annuler</button><button class="btn primary" data-ok>Engager</button>`,
        onSync: () => draw(),
    });
    const root = m.el;
    const draw = () => {
        const list = S.live.vehicles.map(v => ({ v, d: dist(vehPos(v), i.coords) })).sort((a, b) => (isAvailable(b.v) - isAvailable(a.v)) || ((a.d ?? 1e9) - (b.d ?? 1e9)));
        $('#en-v', root).innerHTML = list.map(({ v, d }) => {
            const s = statusOf(v.status), crew = crewMembers(v), on = sel.has(v.id), here = Number(v.intervention) === Number(i.id);
            const other = v.intervention && !here ? ` · sur intervention #${v.intervention}` : here ? ' · déjà engagé ici' : '';
            return `<button class="eng-row ${on ? 'on' : ''} ${here ? 'here' : ''}" data-pv="${v.id}" ${here ? 'disabled' : ''}><span class="radio"></span>
                <span class="bd"><b>${esc(v.label)} ${d !== null ? `<em>${fmtDist(d)}</em>` : ''}</b><small>${esc(v.type)} · ${crew.length ? esc(crew.map(c => c.name).join(', ')) : 'aucun équipage'}${esc(other)}</small></span>
                <span class="tag" style="--tc:${s.color}"><i></i>${esc(s.short)}</span></button>`;
        }).join('') || emptyState('fa-truck', 'Aucun engin');
        $$('[data-pv]', root).forEach(b => b.onclick = () => { const id = b.dataset.pv; sel.has(id) ? sel.delete(id) : sel.add(id); draw(); });
    };
    draw();
    $('#en-auto', root).onclick = () => { proposeFor(i.motif, i.vehicles).forEach(x => sel.add(x)); draw(); };
    $('[data-c]', root).onclick = () => m.close();
    $('[data-ok]', root).onclick = async () => {
        if (!sel.size) return toast('Sélectionnez au moins un engin.', 'warning');
        if (result(await api('engage', { id: i.id, vehicles: [...sel], sound: $('#en-sound', root).value }), 'Moyens engagés')) m.close();
    };
}

const MAP_LAYERS = [
    { id: 'inter', label: 'Interventions', icon: 'fa-triangle-exclamation' },
    { id: 'veh', label: 'Engins', icon: 'fa-truck' },
    { id: 'fire', label: 'Incendies', icon: 'fa-fire' },
    { id: 'hosp', label: 'Hôpitaux', icon: 'fa-hospital' },
    { id: 'cas', label: 'Casernes', icon: 'fa-house-flag' },
    { id: 'pol', label: 'Forces de l\'ordre', icon: 'fa-shield-halved' },
    { id: 'hyd', label: 'Points d\'eau', icon: 'fa-droplet' },
];

Pages.carte = {
    mount(el) {
        this.el = el;
        this.on = S.mapLayers || { inter: true, veh: true, fire: true, hosp: true, cas: true, pol: true, hyd: true };
        el.innerHTML = `
            <div class="page-head"><h2>Carte <small>Interventions et engins en temps réel</small></h2>
                <div class="actions"><button class="btn primary" id="mp-new"><i class="fa-solid fa-plus"></i>Nouvelle intervention</button></div></div>
            <div class="map-grid">
                <div class="card map-card"><div class="map" id="mp-map"></div></div>
                <div class="card map-side">
                    <div class="map-filters" id="mp-f"></div>
                    <div class="map-tools"><button class="btn sm" id="mp-hyd"><i class="fa-solid fa-plus"></i>Point d'eau ici</button><button class="btn sm" id="mp-scan"><i class="fa-solid fa-magnifying-glass"></i>Repérer les bornes</button><button class="btn sm" id="mp-me"><i class="fa-solid fa-location-crosshairs"></i>Ma position</button></div>
                    <div class="scroll" id="mp-lists" style="flex:1"></div>
                </div>
            </div>`;
        $('#mp-new', el).onclick = () => openAlertModal({});
        $('#mp-hyd', el).onclick = async () => { const label = await promptBox('Nouveau point d\'eau', 'Nom (facultatif)', 'Poteau incendie'); if (label === null) return; if (result(await api('addHydrant', { label }), 'Point d\'eau ajouté à votre position')) loadHydrants(true); };
        $('#mp-scan', el).onclick = async () => {
            const r = await cli('scanHydrants');
            const list = A(r?.list);
            if (!list.length) return toast('Aucune borne incendie repérée autour de vous.', 'warning');
            const r2 = await api('addHydrants', { list });
            toast(`${list.length} borne(s) repérée(s) — ${r2?.added ?? 0} nouvelle(s) enregistrée(s)`, 'success');
            loadHydrants(true);
        };
        $('#mp-me', el).onclick = () => { if (S.myPos) this.map.flyTo(toLL(S.myPos.x, S.myPos.y), 5); else toast('Position en cours de récupération...', 'info'); };
        this.map = createMap($('#mp-map', el));
        this.layers = {};
        MAP_LAYERS.forEach(l => { this.layers[l.id] = L.layerGroup(); if (this.on[l.id]) this.layers[l.id].addTo(this.map); });
        this.meLayer = L.layerGroup().addTo(this.map);
        this.vehMarkers = {};
        this.map.eachLayer(ly => { if (ly instanceof L.Marker) { this.map.removeLayer(ly); } });
        Object.entries(S.cfg.casernes || {}).forEach(([, c]) => L.marker(toLL(c.x, c.y), { icon: L.divIcon({ className: '', html: `<div class="mk-poi cas"><i class="fa-solid fa-house-flag"></i><span>${esc(c.label)}</span></div>`, iconSize: [24, 24], iconAnchor: [12, 12] }) }).addTo(this.layers.cas));
        A(S.cfg.mapPOI?.hopitaux).forEach(h => L.marker(toLL(h.x, h.y), { icon: L.divIcon({ className: '', html: `<div class="mk-poi hosp"><i class="fa-solid fa-h"></i><span>${esc(h.label)}</span></div>`, iconSize: [24, 24], iconAnchor: [12, 12] }) }).addTo(this.layers.hosp));
        A(S.cfg.mapPOI?.police).forEach(h => L.marker(toLL(h.x, h.y), { icon: L.divIcon({ className: '', html: `<div class="mk-poi pol"><i class="fa-solid fa-shield-halved"></i><span>${esc(h.label)}</span></div>`, iconSize: [24, 24], iconAnchor: [12, 12] }) }).addTo(this.layers.pol));
        this.map.on('click', e => { if (S.pickCb) { const cb = S.pickCb; S.pickCb = null; $('#sta-pick')?.remove(); cb({ x: e.latlng.lng, y: e.latlng.lat }); } });
        setTimeout(() => { if (!this.map) return; this.map.invalidateSize(); this.map.fitBounds(L.latLngBounds(toLL(-3500, -3700), toLL(4200, 7900)), { padding: [6, 6] }); }, 60);
        loadHydrants().then(() => this.drawHyd());
        this.update();
    },
    unmount() { if (this.map) { this.map.remove(); this.map = null; } S.pickCb = null; },
    drawFilters() {
        $('#mp-f', this.el).innerHTML = MAP_LAYERS.filter(l => l.id !== 'fire' || canFire()).map(l => `<button class="mf ${this.on[l.id] ? 'on' : ''}" data-ly="${l.id}"><i class="fa-solid ${l.icon}"></i>${esc(l.label)}${l.id === 'hyd' ? ` (${A(S.hydrants).length})` : ''}</button>`).join('');
        $$('[data-ly]', this.el).forEach(b => b.onclick = () => {
            const id = b.dataset.ly;
            this.on[id] = !this.on[id];
            S.mapLayers = this.on;
            if (this.on[id]) this.layers[id].addTo(this.map); else this.map.removeLayer(this.layers[id]);
            this.drawFilters();
        });
    },
    drawHyd() {
        if (!this.map) return;
        this.layers.hyd.clearLayers();
        A(S.hydrants).forEach(h => {
            const mk = L.marker(toLL(h.x, h.y), { icon: L.divIcon({ className: '', html: `<div class="mk-hyd"></div>`, iconSize: [10, 10], iconAnchor: [5, 5] }) }).bindTooltip(`${esc(h.label || 'Point d\'eau')} — N° ${h.id}`, { direction: 'top' });
            mk.on('contextmenu', async () => { if (!canManage()) return; if (await confirmBox(`Supprimer le point d'eau N° ${h.id} ?`, 'Supprimer')) { if (result(await api('deleteHydrant', { id: h.id }), 'Point d\'eau supprimé')) loadHydrants(true); } });
            mk.addTo(this.layers.hyd);
        });
        this.drawFilters();
    },
    update() {
        if (!this.map) return;
        if (S.hydrantsN !== S.live.hydrants) loadHydrants(true).then(() => this.drawHyd());
        this.drawFilters();
        const Ly = this.layers;
        Ly.inter.clearLayers();
        S.live.interventions.forEach(i => {
            if (!i.coords || i.coords.x === undefined) return;
            const c = fireCat(i.categorie);
            L.marker(toLL(i.coords.x, i.coords.y), {
                icon: L.divIcon({ className: '', html: `<div class="mk-inter" style="--c:${c ? c.color : interColor(i)}"><div class="pin"><i class="fa-solid ${c ? c.icon : 'fa-triangle-exclamation'}"></i></div><div class="mk-label">#${i.id} · ${esc(i.motif)}</div></div>`, iconSize: [140, 52], iconAnchor: [70, 30] }),
                zIndexOffset: 500,
            }).on('click', () => go('interventions', { id: i.id })).addTo(Ly.inter);
        });
        Ly.fire.clearLayers();
        A(S.live.fires).filter(f => f.status === 'actif' && f.coords).forEach(f => {
            L.circle(toLL(f.coords.x, f.coords.y), { radius: 45 + Math.min(80, (f.count || 1) * 6), color: fireCat(f.categorie)?.color || '#e06a00', weight: 1.5, fillOpacity: .18 }).addTo(Ly.fire);
            L.marker(toLL(f.coords.x, f.coords.y), { icon: L.divIcon({ className: '', html: `<div class="mk-fire"><i class="fa-solid fa-fire"></i></div>`, iconSize: [26, 26], iconAnchor: [13, 13] }), zIndexOffset: 400 })
                .bindTooltip(`${esc(fireCat(f.categorie)?.label || 'Feu')} — ${esc(f.street || '')}`, { direction: 'top' })
                .on('click', () => { if (f.interId) go('interventions', { id: f.interId }); }).addTo(Ly.fire);
        });
        const movers = S.live.vehicles.filter(v => S.pos[v.id]);
        const fires = activeFires();
        $('#mp-lists', this.el).innerHTML = `
            <div class="ml-h">Interventions (${S.live.interventions.length})</div>
            ${S.live.interventions.map(i => `<div class="ml-row" data-fly-i="${i.id}"><span class="dot" style="background:${interColor(i)}"></span><div><b>${esc(interTitle(i))}</b><small>${esc(i.adresse || '—')}</small></div></div>`).join('') || '<div class="ml-none">Aucune</div>'}
            ${canFire() ? `<div class="ml-h">Feux actifs (${fires.length})</div>${fires.map(f => `<div class="ml-row" data-fly-f="${f.id}"><span class="dot" style="background:${fireCat(f.categorie)?.color || '#e06a00'}"></span><div><b>${esc(fireCat(f.categorie)?.label || 'Feu')}</b><small>${esc(f.street || '—')} · ${ago(f.createdAt)}</small></div></div>`).join('') || '<div class="ml-none">Aucun</div>'}` : ''}
            <div class="ml-h">Engins en mouvement (${movers.length})</div>
            ${movers.map(v => `<div class="ml-row" data-fly-v="${v.id}"><span class="dot" style="background:${statusOf(v.status).color}"></span><div><b>${esc(v.label)}</b><small>${esc(jobCfg(v.job).shortLabel || '')} · ${esc(statusOf(v.status).label)}</small></div></div>`).join('') || '<div class="ml-none">Aucun équipage en ligne</div>'}`;
        $$('[data-fly-i]', this.el).forEach(b => b.onclick = () => { const i = interById(b.dataset.flyI); if (i?.coords?.x !== undefined) this.map.flyTo(toLL(i.coords.x, i.coords.y), 5); else go('interventions', { id: i.id }); });
        $$('[data-fly-f]', this.el).forEach(b => b.onclick = () => { const f = A(S.live.fires).find(x => x.id == b.dataset.flyF); if (f) this.map.flyTo(toLL(f.coords.x, f.coords.y), 5); });
        $$('[data-fly-v]', this.el).forEach(b => b.onclick = () => { const p = S.pos[b.dataset.flyV]; if (p) this.map.flyTo(toLL(p.x, p.y), 5); });
        this.positions();
    },
    positions() {
        if (!this.map) return;
        const seen = {};
        Object.entries(S.pos || {}).forEach(([id, p]) => {
            const v = vehById(id);
            if (!v) return;
            seen[id] = true;
            const c = statusOf(v.status).color;
            const icon = L.divIcon({ className: '', html: `<div class="mk-veh2" style="--c:${c}"><span><i class="fa-solid ${vtype(v.type).icon}"></i></span><em>${esc(v.label)}</em></div>`, iconSize: [26, 26], iconAnchor: [13, 13] });
            if (this.vehMarkers[id]) { this.vehMarkers[id].setLatLng(toLL(p.x, p.y)); this.vehMarkers[id].setIcon(icon); }
            else this.vehMarkers[id] = L.marker(toLL(p.x, p.y), { icon, zIndexOffset: 1000 }).addTo(this.layers.veh);
        });
        Object.keys(this.vehMarkers).forEach(id => { if (!seen[id]) { this.vehMarkers[id].remove(); delete this.vehMarkers[id]; } });
        this.meLayer.clearLayers();
        if (S.myPos) L.marker(toLL(S.myPos.x, S.myPos.y), { icon: L.divIcon({ className: '', html: '<div class="mk-me"></div>', iconSize: [14, 14], iconAnchor: [7, 7] }), zIndexOffset: 1200 }).addTo(this.meLayer);
    },
};
