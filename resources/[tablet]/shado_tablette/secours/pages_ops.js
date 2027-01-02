'use strict';

Pages.operationnel = {
    mount(el) {
        this.el = el;
        el.innerHTML = `
            <div class="page-head"><h2>Opérationnel <small>Mon engin & mon intervention</small></h2>
                <div class="actions"><button class="btn" data-go="engins"><i class="fa-solid fa-truck-field"></i>Engins</button><button class="btn" data-go="home"><i class="fa-solid fa-house"></i>Accueil</button></div></div>
            <div class="op-grid"><section class="card" id="op-veh"></section><section class="card" id="op-inter"></section></div>`;
        $$('[data-go]', el).forEach(b => b.onclick = () => go(b.dataset.go));
        this.update();
    },
    update() {
        const v = myVehicle();
        const vEl = $('#op-veh', this.el), iEl = $('#op-inter', this.el);
        if (!v) {
            vEl.innerHTML = `<div class="empty" style="margin:auto"><i class="fa-solid fa-user-clock"></i>Vous n'êtes affecté à aucun engin.<br><br><button class="btn primary" id="op-choose">Choisir un engin</button></div>`;
            $('#op-choose', vEl).onclick = () => go('engins');
        } else {
            const t = vtype(v.type), cur = Number(v.status);
            const slots = [['Chef d\'agrès', v.crew.chef], ['Conducteur', v.crew.conducteur], ...v.crew.equipiers.map((e, i) => [`Équipier ${i + 1}`, e])];
            vEl.innerHTML = `
                <div class="veh-head"><div class="veh-ico"><i class="fa-solid ${t.icon}"></i></div>
                    <div style="flex:1"><h3>${esc(v.label)}</h3><p>${esc(t.label)} — ${esc(S.cfg.casernes[v.caserne]?.label || '')}</p></div>
                    ${statusChip(v.status)}</div>
                <div class="sec-title" style="padding:calc(12 * var(--px)) calc(14 * var(--px)) 0">Statut de l'engin</div>
                <div class="status-grid">${A(S.cfg.statusList).map(s => `
                    <button class="status-btn ${cur === s.code ? 'cur' : ''}" style="--c:${s.color}" data-st="${s.code}"><b>${s.code}</b><span>${esc(s.label)}</span></button>`).join('')}</div>
                <div class="sec-title" style="padding:calc(4 * var(--px)) calc(14 * var(--px)) 0">Équipage <span class="muted" style="margin-left:auto;font-weight:600;text-transform:none;letter-spacing:0">Vous : ${esc(myRole(v))}</span></div>
                <div class="crew-list scroll">${slots.map(([r, m]) => `
                    <div class="crew-row ${m ? '' : 'free'}"><span class="role">${r}</span>${m ? `<span class="online-dot ${m.online ? 'on' : ''}"></span>` : ''}<span class="nm">${m ? esc(m.name) : '— libre —'}</span></div>`).join('')}</div>
                <div style="margin-top:auto;padding:calc(12 * var(--px)) calc(14 * var(--px));border-top:1px solid var(--line)"><button class="btn block" id="op-leave"><i class="fa-solid fa-right-from-bracket"></i>Quitter l'engin</button></div>`;
            $$('[data-st]', vEl).forEach(b => b.onclick = async () => result(await api('setStatus', { vehicleId: v.id, code: Number(b.dataset.st) }), `Statut ${b.dataset.st} transmis`));
            $('#op-leave', vEl).onclick = async () => result(await api('crewRemove', { vehicleId: v.id }), 'Vous avez quitté l\'engin');
        }

        const inter = v && v.intervention ? interById(v.intervention) : null;
        if (!inter) {
            const others = S.live.interventions;
            iEl.innerHTML = `<div class="empty" style="padding:calc(40 * var(--px)) calc(10 * var(--px))"><i class="fa-solid fa-satellite-dish"></i>Aucune intervention en cours pour votre engin.<br>En attente de départ.</div>
                <div style="padding:0 calc(16 * var(--px)) calc(16 * var(--px))" class="scroll"><div class="sec-title dark">Opérations en cours <span class="count">${others.length}</span></div>
                ${others.map(interItem).join('') || '<div class="muted" style="font-size:calc(11 * var(--px))">Aucune opération en cours.</div>'}</div>`;
            bindInterItems(iEl);
            return;
        }
        const engaged = inter.vehicles.map(vehById).filter(Boolean);
        iEl.innerHTML = `
            <div class="inter-hero">
                <div class="top"><span class="badge red">N° ${esc(inter.numero)}</span>${conduiteBadge(inter.conduite)}<span class="muted" style="margin-left:auto;font-size:calc(11 * var(--px));font-weight:600">${ago(inter.createdAt)}</span></div>
                <h3>${esc(inter.motif)}</h3>
                <div class="addr"><i class="fa-solid fa-location-dot" style="color:var(--main)"></i>${esc(inter.adresse || 'Adresse non renseignée')}</div>
                <div class="row" style="flex:none;margin-top:calc(4 * var(--px))">
                    <button class="btn primary" id="op-gps" ${inter.coords?.x ? '' : 'disabled'}><i class="fa-solid fa-route"></i>GPS</button>
                    <button class="btn" id="op-bilan"><i class="fa-solid fa-file-waveform"></i>Fiche bilan</button>
                    <button class="btn" id="op-detail"><i class="fa-solid fa-up-right-from-square"></i>Détails</button>
                </div>
            </div>
            <div class="scroll" style="flex:1">
                <div class="kv"><div><small>Demandeur</small><span>${esc(inter.demandeur || '—')}</span></div>
                    <div><small>Créée à</small><span>${fmtTime(inter.createdAt)}</span></div>
                    <div><small>Engins</small><span>${engaged.map(e => esc(e.label)).join(', ') || '—'}</span></div></div>
                ${inter.details ? `<div class="sec-title" style="padding:0 calc(16 * var(--px))">Détails de l'alerte</div><div class="textbox">${esc(inter.details)}</div>` : ''}
                ${inter.observations ? `<div class="sec-title" style="padding:0 calc(16 * var(--px))">Observations stationnaire</div><div class="textbox">${esc(inter.observations)}</div>` : ''}
                <div class="sec-title" style="padding:0 calc(16 * var(--px))">Main courante</div>
                <div class="timeline">${inter.timeline.slice().reverse().slice(0, 12).map(t => `<div class="tl-item"><time>${fmtTime(t.t)}</time><span>${esc(t.txt)}</span></div>`).join('')}</div>
            </div>`;
        $('#op-gps', iEl).onclick = () => cli('gps', inter.coords);
        $('#op-bilan', iEl).onclick = () => go('bilan', { create: true, interventionId: inter.id });
        $('#op-detail', iEl).onclick = () => openInterModal(inter.id);
    },
};

function interItem(i) {
    const waiting = i.status === 'attente';
    return `<div class="inter-item" data-inter="${i.id}" style="--c:${interColor(i)}">
        <div class="bd"><b>${esc(i.motif)}</b><p><i class="fa-solid fa-location-dot"></i> ${esc(i.adresse || '—')}</p>
            <div class="meta">${catBadge(i.categorie)}<span class="badge ${waiting ? 'red' : 'soft'}">${waiting ? 'ATTENTE DÉPART' : 'ENGAGÉE'}</span>${!i.own && jobCfg(i.job).shortLabel ? `<span class="badge outline" style="color:var(--info)">${esc(jobCfg(i.job).shortLabel)}</span>` : ''}<span>N° ${esc(i.numero)}</span><span>${fmtTime(i.createdAt)}</span>
            <span>${i.vehicles.map(id => vehById(id)?.label).filter(Boolean).join(', ')}</span></div></div></div>`;
}
function bindInterItems(root) { $$('[data-inter]', root).forEach(b => b.onclick = () => openInterModal(Number(b.dataset.inter))); }

const GTA_CRS = L.extend({}, L.CRS.Simple, {
    projection: L.Projection.LonLat,
    transformation: new L.Transformation(0.02072, 117.3, -0.0205, 172.8),
    scale: z => Math.pow(2, z),
    zoom: s => Math.log(s) / Math.LN2,
    infinite: true,
});
const toLL = (x, y) => L.latLng(Number(y), Number(x));

function createMap(el) {
    const map = L.map(el, { crs: GTA_CRS, minZoom: 1.5, maxZoom: 6, zoomSnap: 0.25, zoomDelta: 0.5, wheelPxPerZoomLevel: 90, zoomControl: true, attributionControl: false, preferCanvas: false, maxBounds: L.latLngBounds(toLL(-6000, -5000), toLL(7000, 9500)) });
    L.tileLayer('../web/tiles/{z}/{x}/{y}.jpg', { minZoom: 0, maxZoom: 6, maxNativeZoom: 4, zoomOffset: 1, tileSize: 128, noWrap: true, errorTileUrl: '../web/tiles/empty.jpg' }).addTo(map);
    map.fitBounds(L.latLngBounds(toLL(-3500, -3700), toLL(4200, 7900)), { padding: [6, 6] });
    Object.entries(S.cfg.casernes || {}).forEach(([id, c]) => {
        L.marker(toLL(c.x, c.y), { icon: L.divIcon({ className: '', html: `<div class="mk-cas"><i class="fa-solid fa-house-flag"></i></div>`, iconSize: [22, 22], iconAnchor: [11, 11] }) })
            .bindTooltip(esc(c.label), { direction: 'top' }).addTo(map);
    });
    return map;
}

Pages.sta = {
    mount(el) {
        this.el = el;
        const jc = jobCfg(S.me.jobKey);
        el.innerHTML = `
            <div class="page-head"><h2>Supervision & alerte <small>${esc(jc.staLabel || 'STA')}</small></h2>
                <div class="actions"><button class="btn primary" id="sta-new"><i class="fa-solid fa-plus"></i>Nouvelle alerte</button><button class="btn" data-go="home"><i class="fa-solid fa-house"></i>Accueil</button></div></div>
            <div class="sta-grid">
                <div class="card map-card"><div class="map" id="sta-map"></div>
                    <div class="map-legend"><span><i class="fa-solid fa-location-pin" style="color:#d42a2a"></i>Intervention</span><span><i class="fa-solid fa-circle" style="color:#2e9e5b"></i>Engin</span><span><i class="fa-solid fa-circle" style="color:#ff8c1a"></i>Appel</span><span><i class="fa-solid fa-square" style="color:#2b2925"></i>Caserne</span></div>
                </div>
                <div class="side-col">
                    <div class="card"><div class="sec-title"><i class="fa-solid fa-phone-volume"></i>Appels entrants <span class="count" id="sta-ncalls">0</span></div><div id="sta-calls"></div></div>
                    <div class="card"><div class="sec-title"><i class="fa-solid fa-fire"></i>Opérations en cours <span class="count" id="sta-ninters">0</span></div><div id="sta-inters"></div></div>
                    <div class="card"><div class="sec-title dark"><i class="fa-solid fa-truck-field"></i>État des engins</div><div class="veh-mini-grid" id="sta-vehs"></div></div>
                </div>
            </div>`;
        $('[data-go]', el).onclick = () => go('home');
        $('#sta-new', el).onclick = () => openAlertModal({});
        this.map = createMap($('#sta-map', el));
        this.layers = { inter: L.layerGroup().addTo(this.map), call: L.layerGroup().addTo(this.map), veh: L.layerGroup().addTo(this.map) };
        this.vehMarkers = {};
        this.map.on('click', e => {
            if (S.pickCb) { const cb = S.pickCb; S.pickCb = null; $('#sta-pick')?.remove(); cb({ x: e.latlng.lng, y: e.latlng.lat }); }
        });
        setTimeout(() => { if (!this.map) return; this.map.invalidateSize(); this.map.fitBounds(L.latLngBounds(toLL(-3500, -3700), toLL(4200, 7900)), { padding: [6, 6] }); }, 60);
        this.update();
        this.positions();
    },
    unmount() { if (this.map) { this.map.remove(); this.map = null; } S.pickCb = null; },
    update() {
        const L_ = S.live, el = this.el;
        $('#sta-ncalls', el).textContent = L_.calls.length;
        $('#sta-ninters', el).textContent = L_.interventions.length;
        $('#sta-calls', el).innerHTML = L_.calls.map(c => `
            <div class="call-item" data-call="${c.id}"><div class="ty ${c.type === '15' ? 't15' : ''}">${esc(c.type)}</div>
                <div class="bd"><b>${esc(c.name)}</b><p>${esc(c.message)}</p><p class="muted"><i class="fa-solid fa-location-dot"></i> ${esc(c.street || '—')} · ${fmtTime(c.time)}</p></div>
                <div class="acts"><button class="btn sm primary" data-take="${c.id}">Prendre</button><button class="btn sm" data-dis="${c.id}">Ignorer</button></div></div>`).join('') || emptyState('fa-phone-slash', 'Aucun appel en attente');
        $('#sta-inters', el).innerHTML = L_.interventions.map(interItem).join('') || emptyState('fa-circle-check', 'Aucune opération en cours');
        $('#sta-vehs', el).innerHTML = L_.vehicles.map(v => { const s = statusOf(v.status); return `<div class="veh-mini" style="--c:${s.color}" data-veh="${v.id}"><div><b>${esc(v.label)}</b><small>${crewMembers(v).length} pers.</small></div><span class="s">${esc(s.short)}</span></div>`; }).join('');
        bindInterItems(el);
        $$('[data-take]', el).forEach(b => b.onclick = e => { e.stopPropagation(); const c = L_.calls.find(x => x.id == b.dataset.take); if (c) openAlertModal({ call: c }); });
        $$('[data-dis]', el).forEach(b => b.onclick = async e => { e.stopPropagation(); result(await api('dismissCall', { id: Number(b.dataset.dis) }), 'Appel ignoré'); });
        $$('[data-call]', el).forEach(b => b.onclick = () => { const c = L_.calls.find(x => x.id == b.dataset.call); if (c?.coords) this.map.flyTo(toLL(c.coords.x, c.coords.y), 5); });
        $$('[data-veh]', el).forEach(b => b.onclick = () => { const p = S.pos[b.dataset.veh]; if (p) this.map.flyTo(toLL(p.x, p.y), 5); else toast('Aucun équipier en ligne pour localiser cet engin.', 'warning'); });

        if (!this.map) return;
        this.layers.inter.clearLayers();
        L_.interventions.forEach(i => {
            if (!i.coords || i.coords.x === undefined) return;
            const m = L.marker(toLL(i.coords.x, i.coords.y), {
                icon: L.divIcon({ className: '', html: `<div class="mk-inter" style="--c:${interColor(i)}"><div class="pin"><i class="fa-solid fa-fire-flame-curved"></i></div><div class="mk-label">${esc(i.motif)}</div></div>`, iconSize: [120, 52], iconAnchor: [60, 30] }),
                zIndexOffset: 500,
            }).addTo(this.layers.inter);
            m.on('click', () => openInterModal(i.id));
        });
        A(S.live.fires).filter(f => f.status === 'actif' && f.coords && !f.interId).forEach(f => {
            L.marker(toLL(f.coords.x, f.coords.y), { icon: L.divIcon({ className: '', html: `<div class="mk-fire"><i class="fa-solid fa-fire"></i></div>`, iconSize: [26, 26], iconAnchor: [13, 13] }) }).addTo(this.layers.inter);
        });
        this.layers.call.clearLayers();
        L_.calls.forEach(c => {
            if (!c.coords) return;
            L.marker(toLL(c.coords.x, c.coords.y), { icon: L.divIcon({ className: 'mk-call', html: `<div class="ring"><i class="fa-solid fa-phone"></i></div>`, iconSize: [22, 22], iconAnchor: [11, 11] }) })
                .bindTooltip(`Appel ${esc(c.type)} — ${esc(c.name)}`, { direction: 'top' }).addTo(this.layers.call);
        });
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
            const html = `<div class="mk-veh" style="--c:${c}"><span class="c"></span><span class="mk-label">${esc(v.label)}</span></div>`;
            if (this.vehMarkers[id]) {
                this.vehMarkers[id].setLatLng(toLL(p.x, p.y));
                this.vehMarkers[id].setIcon(L.divIcon({ className: '', html, iconSize: [90, 18], iconAnchor: [8, 9] }));
            } else {
                this.vehMarkers[id] = L.marker(toLL(p.x, p.y), { icon: L.divIcon({ className: '', html, iconSize: [90, 18], iconAnchor: [8, 9] }), zIndexOffset: 1000 }).addTo(this.layers.veh);
            }
        });
        Object.keys(this.vehMarkers).forEach(id => { if (!seen[id]) { this.vehMarkers[id].remove(); delete this.vehMarkers[id]; } });
    },
};

function proposeFor(motifLabel, exclude = []) {
    const m = A(S.cfg.motifs).find(x => x.label === motifLabel);
    if (!m) return [];
    const out = [];
    A(m.engins).forEach(t => {
        const cands = S.live.vehicles.filter(v => v.type === t && isAvailable(v) && !out.includes(v.id) && !exclude.includes(v.id))
            .sort((a, b) => crewMembers(b).filter(x => x.online).length - crewMembers(a).filter(x => x.online).length);
        if (cands[0]) out.push(cands[0].id);
    });
    return out;
}

function vehPickerHtml(selected, cls = 'pick-veh') {
    return S.live.vehicles.map(v => {
        const s = statusOf(v.status), t = vtype(v.type), on = selected.has(v.id), busy = !isAvailable(v);
        return `<button class="${cls} ${on ? 'on' : ''} ${busy ? 'busy' : ''}" data-pv="${v.id}" style="--c:${s.color}">
            <i class="t fa-solid ${t.icon}"></i><span><b>${esc(v.label)}</b><small>${esc(s.short)}${v.intervention ? ' · engagé' : ''}</small></span>
            <span class="crewn"><i class="fa-solid fa-user"></i> ${crewMembers(v).filter(m => m.online).length}/${crewMembers(v).length}</span></button>`;
    }).join('');
}

function openAlertModal({ call }) {
    const f = {
        motif: '', demandeur: call ? 'TIERS' : A(S.cfg.demandeurs)[0], adresse: call?.street || '', coords: call?.coords || null,
        details: call ? `${call.name} : ${call.message}` : '', conduite: 'orange', sound: S.cfg.defaultSound, callId: call?.id || null,
    };
    const sel = new Set();
    const mode = stationnaireMode();
    const body = `
        <div class="alert-grid">
            <div class="col">
                ${call ? `<div class="call-item" style="cursor:default;margin:0"><div class="ty ${call.type === '15' ? 't15' : ''}">${esc(call.type)}</div><div class="bd"><b>Appel de ${esc(call.name)} — ${fmtTime(call.time)}</b><p style="white-space:normal">${esc(call.message)}</p></div></div>` : ''}
                <div class="grid2">
                    <div class="field"><label>Demandeur</label><select class="inp" id="al-dem">${A(S.cfg.demandeurs).map(d => `<option ${d === f.demandeur ? 'selected' : ''}>${esc(d)}</option>`).join('')}</select></div>
                    <div class="field"><label>Motif d'alerte</label><select class="inp" id="al-motif"><option value="">— Choisir —</option>${A(S.cfg.motifs).map(m => `<option>${esc(m.label)}</option>`).join('')}<option value="__autre">AUTRE (saisie libre)</option></select></div>
                </div>
                <div class="field hidden" id="al-motif-free-wrap"><label>Motif (saisie libre)</label><input class="inp" id="al-motif-free" maxlength="120"></div>
                <div class="grid3">
                    <div class="field"><label>Priorité</label><select class="inp" id="al-prio">${A(S.cfg.priorites).map(p => `<option>${esc(p)}</option>`).join('')}</select></div>
                    <div class="field"><label>Nom du requérant</label><input class="inp" id="al-req" value="${esc(call?.name || '')}" maxlength="80"></div>
                    <div class="field"><label>Téléphone</label><input class="inp" id="al-tel" value="${esc(call?.phone || '')}" maxlength="30"></div>
                </div>
                ${canFire() ? `<div class="field"><label>Catégorie incendie (facultatif)</label><div class="chips" id="al-cat">${fireCats().map(c => `<button class="chip" data-cat="${c.id}" style="--cc:${c.color}"><i class="fa-solid ${c.icon}"></i>${esc(c.short)}</button>`).join('')}</div></div>` : ''}
                <div class="field"><label>Adresse / localisation</label>
                    <div class="input-group"><input class="inp" id="al-addr" value="${esc(f.adresse)}" placeholder="Rue, quartier...">
                        <button class="btn" id="al-me" title="Ma position"><i class="fa-solid fa-person"></i></button>
                        <button class="btn" id="al-wp" title="Mon point GPS"><i class="fa-solid fa-map-pin"></i></button>
                        <button class="btn" id="al-map" title="Choisir sur la carte"><i class="fa-solid fa-map-location-dot"></i></button></div>
                    <small class="muted" id="al-coords" style="font-size:calc(10 * var(--px))">${f.coords ? `<i class="fa-solid fa-crosshairs"></i> Position GPS enregistrée` : 'Aucune position GPS — utilisez les boutons ci-dessus'}</small></div>
                <div class="field"><label>Détails / renseignements</label><textarea class="inp" id="al-details" rows="4">${esc(f.details)}</textarea></div>
                <div class="field"><label>Conduite à tenir</label><div class="conduites">${A(S.cfg.conduites).map(c => `<button class="cond ${c.id === f.conduite ? 'on' : ''}" data-cond="${c.id}" style="background:${c.color};color:${c.text}">${esc(c.label)}</button>`).join('')}</div></div>
            </div>
            <div class="col">
                <div class="sec-title">Moyens à engager <button class="link" id="al-auto" style="margin-left:auto"><i class="fa-solid fa-wand-magic-sparkles"></i> Proposition auto</button></div>
                <div class="pick-grid" id="al-vehs"></div>
                ${Object.keys(S.cfg.jobs).filter(j => j !== S.me.jobKey).length ? `<div class="field"><label>Demande de renforts</label>${Object.entries(S.cfg.jobs).filter(([j]) => j !== S.me.jobKey).map(([j, c]) => `<label class="check" style="margin-bottom:calc(4 * var(--px))"><input type="checkbox" data-renf="${esc(j)}"><span><b>Renfort ${esc(c.shortLabel || j)}</b><br><small class="muted">L'intervention sera partagée (en attente)</small></span></label>`).join('')}</div>` : ''}
                <div class="field"><label>Sonnerie (ronfleur)</label><select class="inp" id="al-sound">${A(S.cfg.sounds).map(s => `<option value="${esc(s.file)}" ${s.file === f.sound ? 'selected' : ''}>${esc(s.label)}</option>`).join('')}</select></div>
                <div class="muted" style="font-size:calc(10.5 * var(--px));line-height:1.5;background:#fff;border:1px solid var(--line);border-radius:calc(7 * var(--px));padding:calc(8 * var(--px)) calc(10 * var(--px))">
                    <i class="fa-solid fa-circle-info"></i> ${mode ? 'Un stationnaire est en poste : l\'alerte lui sera transmise pour déclencher le départ.' : 'Mode automatique : le départ (ronfleur + bips) est déclenché immédiatement. Sans sélection, les moyens sont proposés automatiquement selon le motif.'}
                </div>
            </div>
        </div>`;
    const m = modal({
        title: '<i class="fa-solid fa-phone-volume"></i> Prise d\'alerte', size: 'wide', body,
        foot: `<button class="btn" data-cancel>Annuler</button><button class="btn primary lg" data-send><i class="fa-solid ${mode ? 'fa-share' : 'fa-bell'}"></i>${mode ? 'Transmettre au stationnaire' : 'Déclencher le départ'}</button>`,
        onSync: () => drawVehs(),
    });
    const root = m.el;
    const drawVehs = () => {
        $('#al-vehs', root).innerHTML = vehPickerHtml(sel);
        $$('[data-pv]', root).forEach(b => b.onclick = () => { const id = b.dataset.pv; sel.has(id) ? sel.delete(id) : sel.add(id); drawVehs(); });
    };
    drawVehs();
    const motifValue = () => { const v = $('#al-motif', root).value; return v === '__autre' ? $('#al-motif-free', root).value.trim().toUpperCase() : v; };
    f.categorie = null;
    $$('[data-cat]', root).forEach(b => b.onclick = () => {
        f.categorie = f.categorie === b.dataset.cat ? null : b.dataset.cat;
        $$('[data-cat]', root).forEach(x => x.classList.toggle('on', x.dataset.cat === f.categorie));
        const c = fireCat(f.categorie);
        if (c) {
            const sel = $('#al-motif', root);
            if ([...sel.options].some(o => o.value === c.motif)) { sel.value = c.motif; sel.onchange({ target: sel }); }
            f.conduite = c.conduite; $$('[data-cond]', root).forEach(x => x.classList.toggle('on', x.dataset.cond === f.conduite));
            if (c.priorite) $('#al-prio', root).value = c.priorite;
        }
    });
    $('#al-motif', root).onchange = e => {
        $('#al-motif-free-wrap', root).classList.toggle('hidden', e.target.value !== '__autre');
        const mo = A(S.cfg.motifs).find(x => x.label === e.target.value);
        if (mo?.conduite) { f.conduite = mo.conduite; $$('[data-cond]', root).forEach(b => b.classList.toggle('on', b.dataset.cond === f.conduite)); }
    };
    $$('[data-cond]', root).forEach(b => b.onclick = () => { f.conduite = b.dataset.cond; $$('[data-cond]', root).forEach(x => x.classList.toggle('on', x === b)); });
    $('#al-auto', root).onclick = () => {
        const mo = motifValue();
        if (!mo) return toast('Choisissez d\'abord un motif.', 'warning');
        const ids = proposeFor(mo);
        if (!ids.length) return toast('Aucun moyen disponible pour ce motif.', 'warning');
        ids.forEach(id => sel.add(id)); drawVehs();
    };
    const setLoc = (r) => {
        if (!r || !r.ok) return toast(r?.msg || 'Position indisponible.', 'error');
        f.coords = r.coords;
        if (r.street) $('#al-addr', root).value = r.street;
        $('#al-coords', root).innerHTML = `<i class="fa-solid fa-crosshairs"></i> Position GPS enregistrée (${Math.round(r.coords.x)}, ${Math.round(r.coords.y)})`;
    };
    $('#al-me', root).onclick = async () => setLoc(await cli('myLocation'));
    $('#al-wp', root).onclick = async () => setLoc(await cli('waypoint'));
    $('#al-map', root).onclick = () => {
        const page = currentPage;
        if (!page || !page.map || !$('.map-card', page.el)) return toast('Ouvrez la carte (Golf / STA ou Carte) pour pointer une adresse.', 'warning');
        root.classList.add('peek');
        const hint = document.createElement('div');
        hint.className = 'map-pick-hint'; hint.id = 'sta-pick';
        hint.innerHTML = '<i class="fa-solid fa-crosshairs"></i> Cliquez sur la carte pour placer l\'intervention';
        $('.map-card', page.el).appendChild(hint);
        S.pickCb = async (c) => {
            root.classList.remove('peek');
            const r = await cli('streetAt', c);
            setLoc({ ok: true, coords: { x: c.x, y: c.y, z: 0 }, street: r?.street || '' });
        };
    };
    $('[data-cancel]', root).onclick = () => m.close();
    $('[data-send]', root).onclick = async () => {
        const motif = motifValue();
        if (!motif) return toast('Le motif est obligatoire.', 'warning');
        const btn = $('[data-send]', root); btn.disabled = true;
        const r = await api('createAlert', {
            motif, demandeur: $('#al-dem', root).value, adresse: $('#al-addr', root).value, coords: f.coords,
            details: $('#al-details', root).value, conduite: f.conduite, sound: $('#al-sound', root).value,
            vehicles: [...sel], callId: f.callId, priorite: $('#al-prio', root).value, requerant: $('#al-req', root).value,
            telephone: $('#al-tel', root).value, categorie: f.categorie, renforts: $$('[data-renf]', root).filter(c => c.checked).map(c => c.dataset.renf),
        });
        btn.disabled = false;
        if (result(r, r?.status === 'attente' ? `Alerte ${r.numero} transmise au stationnaire` : `Départ déclenché — ${r?.numero || ''}`)) { m.close(); if (r.id && S.page === 'interventions') go('interventions', { id: r.id }); }
    };
}

function openInterModal(id) { go('interventions', { id: Number(id) }); }

function openCrssModal(i, parent) {
    const engaged = i.vehicles.map(vehById).filter(Boolean).map(v => v.label).join(', ');
    const tpl = `COMPTE RENDU DE SORTIE DE SECOURS — N° ${i.numero}\n\nMotif : ${i.motif}\nAdresse : ${i.adresse || '—'}\nMoyens engagés : ${engaged || '—'}\nPersonnels : ${i.agents.join(', ') || '—'}\n\nCONSTATATIONS À L'ARRIVÉE :\n\n\nACTIONS MENÉES :\n\n\nVICTIME(S) / DEVENIR :\n\n\nOBSERVATIONS :\n`;
    const m = modal({
        title: `Clôture — CRSS ${esc(i.numero)}`, size: 'wide',
        body: `<div class="field"><label>Compte rendu de sortie de secours</label><textarea class="inp" id="crss" style="min-height:calc(380 * var(--px));font-family:ui-monospace,monospace;font-size:calc(12 * var(--px))">${esc(tpl)}</textarea></div>`,
        foot: `<button class="btn" data-c>Annuler</button><button class="btn primary" data-ok><i class="fa-solid fa-box-archive"></i>Clôturer & archiver</button>`,
    });
    $('[data-c]', m.el).onclick = () => m.close();
    $('[data-ok]', m.el).onclick = async () => {
        if (result(await api('closeIntervention', { id: i.id, crss: $('#crss', m.el).value }), `Intervention ${i.numero} archivée`)) { m.close(); parent && parent.close(); }
    };
}

Pages.stationnaire = {
    mount(el) {
        this.el = el;
        this.sel = null;
        this.vehs = new Set();
        this.conduite = 'orange';
        el.innerHTML = `
            <div class="page-head"><h2>Interface stationnaire <small>Gestion des départs</small></h2>
                <div class="actions"><button class="btn" data-go="home"><i class="fa-solid fa-house"></i>Accueil</button></div></div>
            <div id="stn-root" style="flex:1;display:flex;flex-direction:column;min-height:0"></div>`;
        $('[data-go]', el).onclick = () => go('home');
        this.build();
    },
    build() {
        const root = $('#stn-root', this.el);
        this.enabled = !!S.live.settings.stationnaireEnabled;
        if (!this.enabled) {
            root.innerHTML = `<div class="card card-pad" style="margin:auto;max-width:calc(520 * var(--px));text-align:center">
                <i class="fa-solid fa-robot" style="font-size:calc(34 * var(--px));color:var(--muted)"></i>
                <h3 style="margin:calc(12 * var(--px)) 0 calc(6 * var(--px));font-family:Montserrat;font-weight:800">Poste de stationnaire désactivé</h3>
                <p class="muted" style="line-height:1.6">Les départs sont gérés en <b>mode automatique</b> : à chaque alerte, le ronfleur et les bips sont déclenchés immédiatement avec les moyens choisis (ou proposés selon le motif).</p>
                ${S.me.isBoss ? `<button class="btn primary" id="stn-enable" style="margin-top:calc(14 * var(--px))"><i class="fa-solid fa-power-off"></i>Activer le poste de stationnaire</button>` : ''}</div>`;
            const b = $('#stn-enable', root);
            if (b) b.onclick = async () => result(await api('stationnaireSetting', { enabled: true }), 'Poste de stationnaire activé');
            return;
        }
        root.innerHTML = `
            <div class="sta-bar" id="stn-bar"></div>
            <div class="stn-grid">
                <div class="card"><div class="sec-title"><i class="fa-solid fa-hourglass-half"></i>Alertes en attente <span class="count" id="stn-nq">0</span></div><div class="scroll" id="stn-queue" style="flex:1"></div></div>
                <div class="card"><div class="stn-form" id="stn-form">
                    <div id="stn-lock"></div>
                    <div class="grid4">
                        <div class="field"><label>N° intervention</label><input class="inp" id="sf-num" readonly></div>
                        <div class="field"><label>Demandeur</label><input class="inp" id="sf-dem" readonly></div>
                        <div class="field" style="grid-column:span 2"><label>Adresse</label><input class="inp" id="sf-addr" readonly></div>
                    </div>
                    <div class="field"><label>Motif de départ</label><input class="inp" id="sf-motif" style="font-weight:800;color:var(--main)"></div>
                    <div class="field"><label>Renseignements de l'alerte</label><div class="info-box" id="sf-details" style="max-height:calc(90 * var(--px));overflow:auto"></div></div>
                    <div class="field"><label>Observations / détails pour les engins</label><textarea class="inp" id="sf-obs" rows="4"></textarea></div>
                    <div class="field"><label>Conduite à tenir</label><div class="conduites" id="sf-cond">${A(S.cfg.conduites).map(c => `<button class="cond" data-cond="${c.id}" style="background:${c.color};color:${c.text}">${esc(c.label)}</button>`).join('')}</div></div>
                    <div class="row" style="align-items:flex-end">
                        <div class="field"><label>Sonnerie</label><select class="inp" id="sf-sound">${A(S.cfg.sounds).map(s => `<option value="${esc(s.file)}">${esc(s.label)}</option>`).join('')}</select></div>
                        <button class="btn primary lg" id="sf-go" style="flex:1.4"><i class="fa-solid fa-bell"></i>Déclencher le départ</button>
                    </div>
                </div></div>
                <div class="card"><div class="sec-title"><i class="fa-solid fa-truck-field"></i>Moyens disponibles <button class="link" id="sf-auto" style="margin-left:auto">Auto</button></div><div class="scroll" id="stn-moy" style="flex:1"></div></div>
            </div>
            <div class="tools">
                <div class="card"><div class="sec-title dark"><i class="fa-solid fa-volume-high"></i>Tester le ronfleur</div>
                    <div class="input-group"><select class="inp" id="t-cas">${Object.entries(S.cfg.casernes).map(([k, c]) => `<option value="${esc(k)}">${esc(c.label)}</option>`).join('')}</select>
                    <select class="inp" id="t-snd">${A(S.cfg.sounds).map(s => `<option value="${esc(s.file)}">${esc(s.label)}</option>`).join('')}</select><button class="btn" id="t-go"><i class="fa-solid fa-play"></i></button></div></div>
                <div class="card"><div class="sec-title dark"><i class="fa-solid fa-pager"></i>Envoyer un bip</div>
                    <div class="input-group"><select class="inp" id="b-tgt" style="flex:.8"><option value="astreinte">Astreintes</option><option value="all">Tout le personnel</option>${S.live.vehicles.map(v => `<option value="v:${esc(v.id)}">${esc(v.label)}</option>`).join('')}</select>
                    <input class="inp" id="b-msg" placeholder="Message..."><button class="btn" id="b-go"><i class="fa-solid fa-paper-plane"></i></button></div></div>
            </div>`;
        $$('[data-cond]', root).forEach(b => b.onclick = () => { this.conduite = b.dataset.cond; this.drawCond(); });
        $('#sf-auto', root).onclick = () => { const i = interById(this.sel); if (!i) return; proposeFor($('#sf-motif', root).value).forEach(x => this.vehs.add(x)); this.drawMoy(); };
        $('#sf-go', root).onclick = () => this.depart();
        $('#t-go', root).onclick = async () => result(await api('testRonfleur', { caserne: $('#t-cas', root).value, sound: $('#t-snd', root).value }), 'Ronfleur déclenché');
        $('#b-go', root).onclick = async () => {
            const t = $('#b-tgt', root).value, msg = $('#b-msg', root).value;
            const d = t.startsWith('v:') ? { target: 'vehicle', id: t.slice(2) } : { target: t };
            const r = await api('sendBip', { ...d, message: msg });
            if (result(r, `Bip envoyé (${r?.count ?? 0} destinataire(s))`)) $('#b-msg', root).value = '';
        };
        this.update();
    },
    select(id) {
        const i = interById(id);
        this.sel = i ? i.id : null;
        const root = this.el;
        this.vehs = new Set(i ? (i.pending.length ? i.pending : proposeFor(i.motif)) : []);
        this.conduite = i?.conduite || 'orange';
        $('#sf-num', root).value = i?.numero || '';
        $('#sf-dem', root).value = i?.demandeur || '';
        $('#sf-addr', root).value = i?.adresse || '';
        $('#sf-motif', root).value = i?.motif || '';
        $('#sf-details', root).textContent = i?.details || '—';
        $('#sf-obs', root).value = '';
        if (i?.sound) $('#sf-sound', root).value = i.sound;
        this.drawCond(); this.drawMoy(); this.drawQueue();
    },
    drawCond() { $$('#sf-cond [data-cond]', this.el).forEach(b => b.classList.toggle('on', b.dataset.cond === this.conduite)); },
    drawQueue() {
        const q = S.live.interventions.filter(i => i.status === 'attente' && i.own).sort((a, b) => a.id - b.id);
        $('#stn-nq', this.el).textContent = q.length;
        $('#stn-queue', this.el).innerHTML = q.map(i => `
            <div class="queue-item ${i.id === this.sel ? 'on' : ''}" data-q="${i.id}"><b>${esc(i.motif)}</b><p>${esc(i.adresse || '—')}</p>
            <div class="t"><span>N° ${esc(i.numero)}</span><span>${ago(i.createdAt)}</span></div></div>`).join('') || emptyState('fa-mug-hot', 'Aucune alerte en attente');
        $$('[data-q]', this.el).forEach(b => b.onclick = () => this.select(Number(b.dataset.q)));
    },
    drawMoy() {
        $('#stn-moy', this.el).innerHTML = S.live.vehicles.slice().sort((a, b) => isAvailable(b) - isAvailable(a)).map(v => {
            const s = statusOf(v.status), on = this.vehs.has(v.id);
            return `<div class="moy-item ${on ? 'on' : ''}" data-m="${v.id}" style="--c:${s.color};${isAvailable(v) ? '' : 'opacity:.55'}"><span class="ico"><i class="fa-solid ${vtype(v.type).icon}"></i></span>
                <span><b>${esc(v.label)}</b><small>${esc(s.label)}</small></span><span class="crewn"><i class="fa-solid fa-user"></i> ${crewMembers(v).filter(x => x.online).length}/${crewMembers(v).length}</span></div>`;
        }).join('');
        $$('[data-m]', this.el).forEach(b => b.onclick = () => { const id = b.dataset.m; this.vehs.has(id) ? this.vehs.delete(id) : this.vehs.add(id); this.drawMoy(); });
    },
    update() {
        if (!!S.live.settings.stationnaireEnabled !== this.enabled) return this.build();
        if (!this.enabled) return;
        const me = amStationnaire();
        const names = S.live.stationnaires.map(s => s.name).join(', ');
        $('#stn-bar', this.el).innerHTML = `<span class="dot ${me ? 'on' : ''}"></span><b>INTERFACE STATIONNAIRE</b>
            <span class="who">${names ? `En poste : ${esc(names)}` : 'Aucun stationnaire en poste — mode automatique'}</span><span class="sp"></span>
            ${S.me.isBoss ? `<button class="btn sm" id="stn-disable" style="background:transparent;color:#cfc8bb;border-color:#5a554c">Désactiver le poste</button>` : ''}
            <button class="btn sm ${me ? '' : 'ok'}" id="stn-toggle">${me ? '<i class="fa-solid fa-right-from-bracket"></i>Quitter le poste' : '<i class="fa-solid fa-headset"></i>Prendre le poste'}</button>`;
        $('#stn-toggle', this.el).onclick = async () => { const r = await api('stationnaireToggle'); result(r, r?.active ? 'Vous êtes en poste de stationnaire' : 'Vous avez quitté le poste'); };
        const dis = $('#stn-disable', this.el);
        if (dis) dis.onclick = async () => { if (await confirmBox('Désactiver le poste de stationnaire ? Les départs passeront en mode automatique.')) result(await api('stationnaireSetting', { enabled: false }), 'Poste désactivé'); };
        $('#stn-lock', this.el).innerHTML = me ? '' : `<div class="stn-lock"><i class="fa-solid fa-lock"></i>Prenez le poste de stationnaire pour gérer les départs.</div>`;
        if (this.sel && !(interById(this.sel)?.status === 'attente' && interById(this.sel)?.own)) this.sel = null;
        if (!this.sel) {
            const first = S.live.interventions.filter(i => i.status === 'attente' && i.own).sort((a, b) => a.id - b.id)[0];
            if (first) return this.select(first.id);
            this.select(null);
            return;
        }
        this.drawQueue(); this.drawMoy();
    },
    async depart() {
        if (!this.sel) return toast('Sélectionnez une alerte.', 'warning');
        if (!this.vehs.size) return toast('Sélectionnez au moins un moyen.', 'warning');
        const r = await api('stationnaireDepart', {
            id: this.sel, motif: $('#sf-motif', this.el).value, observations: $('#sf-obs', this.el).value,
            conduite: this.conduite, sound: $('#sf-sound', this.el).value, vehicles: [...this.vehs],
        });
        if (result(r, `Départ envoyé : ${A(r?.labels).join(', ')}`)) { this.sel = null; }
    },
};

Pages.engins = {
    mount(el) {
        this.el = el;
        this.filter = 'all';
        const jobs = Object.entries(S.cfg.jobs);
        el.innerHTML = `
            <div class="page-head"><h2>Gestion des engins <small>Armement & équipages</small></h2>
                <div class="actions"><button class="btn" data-go="home"><i class="fa-solid fa-house"></i>Accueil</button></div></div>
            <div class="scroll" style="flex:1"><div class="veh-grid" id="en-grid"></div></div>`;
        $('[data-go]', el).onclick = () => go('home');
        $$('[data-f]', el).forEach(b => b.onclick = () => { this.filter = b.dataset.f; this.update(); });
        this.update();
    },
    update() {
        const el = this.el, me = S.me, manager = canManage();
        $$('[data-f]', el).forEach(b => b.classList.toggle('on', b.dataset.f === this.filter));
        const list = S.live.vehicles.filter(v => this.filter === 'all' || v.job === this.filter);
        $('#en-grid', el).innerHTML = list.map(v => {
            const s = statusOf(v.status), t = vtype(v.type);
            const slot = (role, label, m, idx) => {
                const mine = m && m.identifier === me.identifier;
                return `<div class="slot ${m ? '' : 'free'} ${mine ? 'me' : ''}"><span class="role">${label}</span>
                    ${m ? `<span class="online-dot ${m.online ? 'on' : ''}"></span>` : ''}<span class="nm">${m ? esc(m.name) : '— libre —'}</span>
                    ${m ? ((mine || manager) ? `<button class="x-btn" data-rm="${v.id}|${esc(m.identifier)}" title="Retirer"><i class="fa-solid fa-xmark"></i></button>` : '')
                        : `<button class="btn sm" data-take="${v.id}|${role}">Prendre</button>${manager ? `<button class="x-btn" data-assign="${v.id}|${role}" title="Affecter un agent"><i class="fa-solid fa-user-plus"></i></button>` : ''}`}
                </div>`;
            };
            const nEq = Math.max(t.equipiers ?? 2, v.crew.equipiers.length);
            const eq = [];
            for (let k = 0; k < nEq; k++) eq.push(slot('equipier', `Équipier ${k + 1}`, v.crew.equipiers[k], k));
            const inter = v.intervention ? interById(v.intervention) : null;
            return `<div class="card veh-card" style="--c:${s.color}">
                <div class="vh"><span class="ico"><i class="fa-solid ${t.icon}"></i></span><div><b>${esc(v.label)}</b><small title="${esc(t.label)}">${esc(t.label)}</small></div>
                    <span class="st" data-dd data-stv="${v.id}">${statusChip(v.status)}</span></div>
                <div class="slots">${slot('chef', 'Chef d\'agrès', v.crew.chef)}${slot('conducteur', 'Conducteur', v.crew.conducteur)}${eq.join('')}</div>
                ${inter ? `<div class="eng" data-inter="${inter.id}"><i class="fa-solid fa-fire"></i>${esc(inter.motif)} — ${esc(inter.numero)}</div>` : ''}
            </div>`;
        }).join('') || emptyState('fa-truck', 'Aucun engin');
        $$('[data-take]', el).forEach(b => b.onclick = async () => { const [vid, role] = b.dataset.take.split('|'); result(await api('crewAdd', { vehicleId: vid, role }), 'Affectation enregistrée'); });
        $$('[data-rm]', el).forEach(b => b.onclick = async () => { const [vid, id] = b.dataset.rm.split('|'); result(await api('crewRemove', { vehicleId: vid, identifier: id }), 'Agent retiré'); });
        $$('[data-assign]', el).forEach(b => b.onclick = () => { const [vid, role] = b.dataset.assign.split('|'); pickPerson(`Affecter — ${vehById(vid)?.label}`, async p => result(await api('crewAdd', { vehicleId: vid, role, identifier: p.identifier, name: p.name }), `${p.name} affecté`)); });
        $$('[data-stv]', el).forEach(b => b.onclick = e => {
            e.stopPropagation();
            const v = vehById(b.dataset.stv);
            if (!crewMembers(v).some(m => m.identifier === me.identifier) && !manager) return toast('Vous n\'êtes pas affecté à cet engin.', 'warning');
            statusMenu(b, v);
        });
        bindInterItems(el);
    },
};

async function loadPersonnel(force) {
    if (S.personnel && !force && now() - S.personnel.t < 30) return S.personnel.list;
    const r = await api('personnel');
    S.personnel = { t: now(), list: A(r?.list) };
    return S.personnel.list;
}

function assignmentOf(identifier) {
    for (const v of S.live.vehicles) {
        if (v.crew.chef?.identifier === identifier) return `${v.label} · Chef`;
        if (v.crew.conducteur?.identifier === identifier) return `${v.label} · Cond.`;
        if (v.crew.equipiers.some(e => e.identifier === identifier)) return `${v.label} · Éq.`;
    }
    for (const p of S.live.posts) if (p.armement.some(e => e.identifier === identifier)) return p.label;
    const ast = [...S.live.vehicles.map(v => [v.label, v.astreinte]), ...S.live.posts.map(p => [p.label, p.astreinte])].find(([, l]) => l.some(e => e.identifier === identifier));
    if (ast) return `Astreinte ${ast[0]}`;
    return null;
}

async function pickPerson(title, cb) {
    const list = await loadPersonnel();
    const m = modal({
        title, size: 'sm',
        body: `<input class="inp" id="pp-s" placeholder="Rechercher un agent..." style="margin-bottom:calc(10 * var(--px))"><div id="pp-l" class="scroll" style="max-height:calc(420 * var(--px))"></div>`,
    });
    const draw = () => {
        const q = $('#pp-s', m.el).value.toLowerCase();
        $('#pp-l', m.el).innerHTML = list.filter(p => p.name.toLowerCase().includes(q)).map(p => {
            const a = assignmentOf(p.identifier);
            return `<div class="person" data-pp="${esc(p.identifier)}" style="cursor:pointer"><span class="online-dot ${p.online ? 'on' : ''}"></span><div class="nm"><b>${esc(p.name)}</b><small>${esc(p.gradeLabel || '')}</small></div>${a ? `<span class="tag">${esc(a)}</span>` : ''}</div>`;
        }).join('') || emptyState('fa-user-slash', 'Aucun agent');
        $$('[data-pp]', m.el).forEach(b => b.onclick = () => { const p = list.find(x => x.identifier === b.dataset.pp); m.close(); cb(p); });
    };
    $('#pp-s', m.el).oninput = draw;
    draw();
}

function pickRole(v) {
    return new Promise(res => {
        const t = vtype(v.type);
        const full = { conducteur: !!v.crew.conducteur, chef: !!v.crew.chef, equipier: v.crew.equipiers.length >= (t.equipiers ?? 2) };
        const m = modal({
            title: `Poste sur ${esc(v.label)}`, size: 'sm',
            body: `<div style="display:flex;flex-direction:column;gap:calc(8 * var(--px))">${[['chef', 'Chef d\'agrès'], ['conducteur', 'Conducteur'], ['equipier', 'Équipier']].map(([k, l]) => `<button class="btn lg" data-r="${k}" ${full[k] ? 'disabled' : ''}>${l}${full[k] ? ' (complet)' : ''}</button>`).join('')}</div>`,
            onClose: () => res(null),
        });
        $$('[data-r]', m.el).forEach(b => b.onclick = () => { m.onClose = null; m.close(); res(b.dataset.r); });
    });
}

Pages.garde = {
    mount(el) {
        this.el = el;
        el.innerHTML = `
            <div class="page-head"><h2>Feuille de garde ops <small>Armements principaux & astreintes</small></h2>
                <div class="actions">
                    ${canManage() ? `<button class="btn" id="g-bip"><i class="fa-solid fa-pager"></i>Bip astreintes</button><button class="btn" id="g-reset"><i class="fa-solid fa-eraser"></i>Réinitialiser</button>` : ''}
                    <button class="icon-btn" id="g-ref" title="Actualiser"><i class="fa-solid fa-rotate-right"></i></button>
                    <button class="btn" data-go="home"><i class="fa-solid fa-house"></i>Accueil</button></div></div>
            <div class="garde-grid">
                <div class="card"><div class="sec-title dark"><i class="fa-solid fa-user-group"></i>Réserve / disponibles <span class="count" id="g-n">0</span></div>
                    <input class="inp" id="g-s" placeholder="Rechercher..." style="margin-bottom:calc(8 * var(--px));height:calc(28 * var(--px))"><div class="scroll" id="g-res" style="flex:1"></div></div>
                <div class="card"><div class="sec-title dark"><i class="fa-solid fa-table-cells"></i>Armements & astreintes</div><div class="scroll" style="flex:1"><div class="garde-cards" id="g-cards"></div></div></div>
            </div>`;
        $('[data-go]', el).onclick = () => go('home');
        $('#g-ref', el).onclick = async () => { await loadPersonnel(true); this.update(); };
        $('#g-s', el).oninput = () => this.drawReserve();
        const bip = $('#g-bip', el);
        if (bip) bip.onclick = async () => { const msg = await promptBox('Bip astreintes', 'Message', 'RAPPEL ASTREINTE — PRÉSENTEZ-VOUS AU CS'); if (msg) { const r = await api('sendBip', { target: 'astreinte', message: msg }); result(r, `Bip envoyé (${r?.count ?? 0})`); } };
        const reset = $('#g-reset', el);
        if (reset) reset.onclick = async () => { if (await confirmBox('Vider toute la feuille de garde (armements + astreintes) ?', 'Réinitialiser')) result(await api('gardeReset'), 'Feuille de garde réinitialisée'); };
        this.people = [];
        loadPersonnel().then(l => { this.people = l; this.update(); });
        this.update();
    },
    drawReserve() {
        const q = ($('#g-s', this.el)?.value || '').toLowerCase();
        const free = this.people.filter(p => !assignmentOf(p.identifier) && p.name.toLowerCase().includes(q));
        $('#g-n', this.el).textContent = free.length;
        $('#g-res', this.el).innerHTML = free.map(p => `
            <div class="person" draggable="true" data-drag="${esc(p.identifier)}"><span class="online-dot ${p.online ? 'on' : ''}"></span>
            <div class="nm"><b>${esc(p.name)}</b><small>${esc(p.gradeLabel || '')}</small></div><i class="fa-solid fa-grip-vertical muted"></i></div>`).join('') || emptyState('fa-users', 'Tout le monde est affecté');
        $$('[data-drag]', this.el).forEach(d => d.ondragstart = e => e.dataTransfer.setData('text/plain', d.dataset.drag));
    },
    update() {
        if (this.people) this.drawReserve();
        const me = S.me, manager = canManage();
        const member = (m, kind, id, list, roleLbl) => `
            <div class="gmember ${list === 'astreinte' ? 'ast' : ''}"><i class="fa-solid ${list === 'astreinte' ? 'fa-phone' : 'fa-user'}"></i>
            ${roleLbl ? `<span class="rl">${roleLbl}</span>` : ''}<span class="nm">${esc(m.name)}</span><span class="online-dot ${m.online ? 'on' : ''}"></span>
            ${(m.identifier === me.identifier || manager) ? `<button class="x-btn" data-grm="${kind}|${id}|${list}|${esc(m.identifier)}"><i class="fa-solid fa-xmark"></i></button>` : ''}</div>`;
        const zone = (kind, id, list, inner) => `<div class="gsub">${list === 'astreinte' ? 'Astreinte' : 'Armement'}</div>
            <div class="dropzone" data-dz="${kind}|${id}|${list}">${inner}<button class="add-btn" data-gadd="${kind}|${id}|${list}">+ AJOUTER</button></div>`;
        const cards = [
            ...S.live.posts.map(p => `<div class="gcard"><h4><i class="fa-solid fa-id-badge" style="color:var(--main)"></i>${esc(p.label)}</h4>
                ${zone('post', p.id, 'armement', p.armement.map(m => member(m, 'post', p.id, 'armement')).join(''))}
                ${zone('post', p.id, 'astreinte', p.astreinte.map(m => member(m, 'post', p.id, 'astreinte')).join(''))}</div>`),
            ...S.live.vehicles.map(v => `<div class="gcard"><h4><i class="fa-solid ${vtype(v.type).icon}" style="color:var(--main)"></i>${esc(v.label)}${statusChip(v.status)}</h4>
                ${zone('vehicle', v.id, 'armement', [['Chef', v.crew.chef], ['Cond.', v.crew.conducteur], ...v.crew.equipiers.map(e => ['Éq.', e])].filter(x => x[1]).map(([r, m]) => member(m, 'vehicle', v.id, 'armement', r)).join(''))}
                ${zone('vehicle', v.id, 'astreinte', v.astreinte.map(m => member(m, 'vehicle', v.id, 'astreinte')).join(''))}</div>`),
        ];
        $('#g-cards', this.el).innerHTML = cards.join('');

        const assign = async (kind, id, list, p) => {
            if (!p) return;
            if (p.identifier !== me.identifier && !manager) return toast('Vous ne pouvez affecter que vous-même.', 'warning');
            let role = null;
            if (kind === 'vehicle' && list === 'armement') { role = await pickRole(vehById(id)); if (!role) return; }
            result(await api('gardeAdd', { kind, id, list, role, identifier: p.identifier, name: p.name }), `${p.name} assigné`);
        };
        $$('[data-gadd]', this.el).forEach(b => b.onclick = () => {
            const [kind, id, list] = b.dataset.gadd.split('|');
            if (!manager) return assign(kind, id, list, { identifier: me.identifier, name: me.name });
            pickPerson('Ajouter un agent', p => assign(kind, id, list, p));
        });
        $$('[data-grm]', this.el).forEach(b => b.onclick = async () => { const [kind, id, list, ident] = b.dataset.grm.split('|'); result(await api('gardeRemove', { kind, id, list, identifier: ident }), 'Agent retiré'); });
        $$('[data-dz]', this.el).forEach(z => {
            z.ondragover = e => { e.preventDefault(); z.classList.add('over'); };
            z.ondragleave = () => z.classList.remove('over');
            z.ondrop = e => {
                e.preventDefault(); z.classList.remove('over');
                const ident = e.dataTransfer.getData('text/plain');
                const p = this.people.find(x => x.identifier === ident);
                const [kind, id, list] = z.dataset.dz.split('|');
                assign(kind, id, list, p);
            };
        });
    },
};
