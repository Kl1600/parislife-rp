'use strict';

const FIRE_ALERT_FIELDS = {
    criminel: [
        { k: 'cible', l: 'Cible', t: 'select', o: ['Véhicule', 'Habitation', 'Commerce', 'Bâtiment public', 'Poubelles / mobilier urbain', 'Autre'] },
        { k: 'moyen', l: 'Moyen utilisé', t: 'select', o: ['Inconnu', 'Cocktail Molotov', 'Liquide accélérant (essence...)', 'Engin explosif / pyrotechnique', 'Mise à feu directe', 'Autre'] },
        { k: 'suspects', l: 'Suspect(s) aperçu(s)', t: 'select', o: ['Non', 'Oui — en fuite', 'Oui — encore sur place', 'Interpellé(s)'] },
        { k: 'fdo', l: 'Forces de l\'ordre', t: 'select', o: ['À prévenir', 'Prévenues', 'Sur place'] },
        { k: 'signalement', l: 'Signalement / direction de fuite', t: 'text', ph: 'Tenue, véhicule, direction...', wide: true },
        { k: 'menaces', l: 'Personnes menacées / victimes', t: 'text', wide: true },
        { k: 'traces', l: 'Préserver les traces (RCCI / police scientifique)', t: 'check' },
    ],
    urbain: [
        { k: 'batiment', l: 'Type de bâtiment', t: 'select', o: ['Habitation individuelle', 'Immeuble d\'habitation', 'ERP (commerce, bureaux...)', 'Établissement industriel', 'Parking couvert', 'Véhicule sur voie publique', 'Local poubelles / cave', 'Autre'] },
        { k: 'etage', l: 'Étage(s) concerné(s)', t: 'text', ph: 'RDC, 3e étage...' },
        { k: 'niveaux', l: 'Nombre de niveaux', t: 'number' },
        { k: 'occupants', l: 'Personnes à l\'intérieur', t: 'select', o: ['Aucune', 'Inconnu', 'Oui', 'Personnes bloquées / aux fenêtres'] },
        { k: 'nombre', l: 'Nombre estimé', t: 'number' },
        { k: 'fumees', l: 'Fumées', t: 'select', o: ['Blanches', 'Grises', 'Noires / épaisses', 'Visibles de loin'] },
        { k: 'propagation', l: 'Propagation', t: 'select', o: ['Locale (1 pièce)', 'Logement entier', 'Plusieurs niveaux', 'Bâtiments voisins menacés'] },
        { k: 'acces', l: 'Accès / échelle', t: 'text', ph: 'Façade accessible EPA, cour intérieure...' },
    ],
    naturel: [
        { k: 'vegetation', l: 'Type de végétation', t: 'select', o: ['Forêt', 'Broussailles / garrigue', 'Herbes sèches / champ', 'Cultures', 'Haie / jardin', 'Autre'] },
        { k: 'surface', l: 'Surface estimée (ha)', t: 'number' },
        { k: 'vent', l: 'Vent', t: 'select', o: ['Nul', 'Faible', 'Moyen', 'Fort', 'Violent'] },
        { k: 'direction', l: 'Direction de propagation', t: 'select', o: ['Inconnue', 'Nord', 'Nord-Est', 'Est', 'Sud-Est', 'Sud', 'Sud-Ouest', 'Ouest', 'Nord-Ouest'] },
        { k: 'enjeux', l: 'Enjeux menacés', t: 'select', o: ['Aucun', 'Habitations', 'Route / autoroute', 'Camping / ERP', 'Zone industrielle'] },
        { k: 'acces', l: 'Accès engins', t: 'select', o: ['Facile (route)', 'Piste', 'Difficile — moyens aériens nécessaires'] },
        { k: 'aerien', l: 'Demande de moyens aériens (bombardier d\'eau / hélicoptère)', t: 'check' },
    ],
    gaz: [
        { k: 'gaz', l: 'Type de gaz', t: 'select', o: ['Gaz de ville (réseau)', 'Butane / propane (bouteille)', 'Citerne GPL', 'Station-service', 'Inconnu'] },
        { k: 'fuite', l: 'Situation', t: 'select', o: ['Fuite enflammée', 'Fuite non enflammée (odeur)', 'Explosion survenue'] },
        { k: 'bouteilles', l: 'Bouteilles / citernes exposées', t: 'number' },
        { k: 'perimetre', l: 'Périmètre de sécurité (m)', t: 'number', ph: '100' },
        { k: 'evacuation', l: 'Évacuation', t: 'select', o: ['Non nécessaire', 'À réaliser', 'En cours', 'Effectuée'] },
        { k: 'coupure', l: 'Coupure du réseau par le gestionnaire gaz demandée', t: 'check' },
    ],
    electricite: [
        { k: 'origine', l: 'Origine', t: 'select', o: ['Tableau électrique', 'Transformateur / poste', 'Ligne aérienne / poteau', 'Câble souterrain', 'Véhicule électrique / batterie', 'Appareil électroménager', 'Panneaux solaires'] },
        { k: 'tension', l: 'Tension', t: 'select', o: ['Basse tension (domestique)', 'Moyenne tension', 'Haute tension', 'Inconnue'] },
        { k: 'sousTension', l: 'Installation encore sous tension', t: 'select', o: ['Oui', 'Non', 'Inconnu'] },
        { k: 'electrisation', l: 'Victime électrisée', t: 'select', o: ['Non', 'Oui'] },
        { k: 'extinction', l: 'Moyen d\'extinction', t: 'select', o: ['CO2', 'Poudre', 'Eau INTERDITE tant que sous tension'] },
        { k: 'coupure', l: 'Coupure par le gestionnaire du réseau électrique demandée', t: 'check' },
    ],
};

const FIRE_OPS = ['Reconnaissance', 'Sauvetage', 'Mise en sécurité', 'Établissement', 'Extinction', 'Ventilation (VPP)', 'Déblai', 'Surveillance', 'Coupure gaz', 'Coupure électricité', 'Bâchage / protection des biens', 'Périmètre de sécurité', 'Évacuation', 'Caméra thermique'];
const FIRE_CAUSES = ['Inconnue', 'Accidentelle', 'Défaillance électrique', 'Imprudence (cigarette, cuisson...)', 'Criminelle / volontaire', 'Naturelle (foudre)', 'Fuite de gaz', 'Écobuage / travaux'];
const FIRE_ARRIVEE = ['Fumées seules', 'Feu localisé', 'Feu développé', 'Feu généralisé', 'Feu éteint à l\'arrivée'];
const FIRE_BILAN_SPECIFIC = {
    criminel: [
        { k: 'plainte', l: 'OPJ / police judiciaire sur place', t: 'select', o: ['Non', 'Oui', 'Prévenu'] },
        { k: 'traces', l: 'Traces / indices conservés', t: 'select', o: ['Non', 'Oui — périmètre gelé', 'Remis aux enquêteurs'] },
        { k: 'foyers', l: 'Nombre de foyers distincts', t: 'number' },
    ],
    urbain: [
        { k: 'logements', l: 'Logements sinistrés', t: 'number' },
        { k: 'reloger', l: 'Personnes à reloger', t: 'number' },
        { k: 'etat', l: 'État du bâtiment', t: 'select', o: ['Habitable', 'Inhabitable', 'Péril — arrêté à demander'] },
    ],
    naturel: [
        { k: 'brule', l: 'Surface brûlée (ha)', t: 'number' },
        { k: 'essences', l: 'Végétation détruite', t: 'text' },
        { k: 'lisiere', l: 'Lisière traitée / noyée', t: 'select', o: ['Oui', 'Partiellement', 'Non'] },
    ],
    gaz: [
        { k: 'gestionnaire', l: 'Gestionnaire gaz présent', t: 'select', o: ['Non', 'Oui', 'Prévenu'] },
        { k: 'mesures', l: 'Mesures explosimètre', t: 'text', ph: '% LIE relevés' },
        { k: 'bouteilles', l: 'Bouteilles refroidies / évacuées', t: 'number' },
    ],
    electricite: [
        { k: 'gestionnaire', l: 'Gestionnaire réseau présent', t: 'select', o: ['Non', 'Oui', 'Prévenu'] },
        { k: 'consignation', l: 'Consignation effectuée', t: 'select', o: ['Oui', 'Non'] },
        { k: 'equipement', l: 'Équipement en cause', t: 'text' },
    ],
};

function fireFieldHtml(f, prefix = 'fields') {
    const b = `data-b="${prefix}.${f.k}"`;
    if (f.t === 'select') return `<div class="field ${f.wide ? 'span2' : ''}"><label>${esc(f.l)}</label><select class="inp" ${b}><option value="">—</option>${f.o.map(o => `<option>${esc(o)}</option>`).join('')}</select></div>`;
    if (f.t === 'number') return `<div class="field"><label>${esc(f.l)}</label><input class="inp" type="number" min="0" step="any" ${b} placeholder="${esc(f.ph || '')}"></div>`;
    if (f.t === 'check') return `<div class="field span2"><label class="check"><input type="checkbox" data-c="${prefix}.${f.k}">${esc(f.l)}</label></div>`;
    return `<div class="field ${f.wide ? 'span2' : ''}"><label>${esc(f.l)}</label><input class="inp" ${b} placeholder="${esc(f.ph || '')}"></div>`;
}
function bindChecks(root, obj) {
    $$('[data-c]', root).forEach(c => {
        c.checked = !!getP(obj, c.dataset.c);
        c.onchange = () => { setP(obj, c.dataset.c, c.checked ? 'Oui' : ''); c.closest('.check')?.classList.toggle('on', c.checked); };
        c.closest('.check')?.classList.toggle('on', c.checked);
    });
}

function openFireAlert({ inter, fire, categorie }) {
    let cat = categorie || inter?.categorie || fire?.categorie || null;
    const f = {
        adresse: inter?.adresse || fire?.street || '', coords: inter?.coords || fire?.coords || null,
        requerant: inter?.requerant || '', telephone: inter?.telephone || '', priorite: '', renseignements: '', fields: {},
        sound: S.cfg.defaultSound,
    };
    const sel = new Set();
    const linked = inter && inter.status !== 'cloturee' ? inter : null;
    const m = modal({ title: '', size: 'xl', body: '<div id="fa"></div>', onSync: () => drawVehs() });
    const root = m.el;
    const draw = () => {
        const c = fireCat(cat);
        $('.modal-head', root).style.background = c ? c.color : 'var(--main)';
        $('.modal-head h3', root).innerHTML = `<i class="fa-solid ${c ? c.icon : 'fa-fire'}"></i> Fiche alerte incendie${c ? ' — ' + esc(c.label) : ''}${linked ? ` · ${esc(linked.numero)}` : ''}`;
        if (!c) {
            $('#fa', root).innerHTML = `<div class="sec-title dark" style="justify-content:center;margin:calc(6 * var(--px)) 0 calc(14 * var(--px))">Choisissez la catégorie d'incendie</div>
                <div class="cat-pick">${fireCats().map(x => `<button class="cat-card" data-pc="${x.id}" style="--cc:${x.color}"><i class="fa-solid ${x.icon}"></i><b>${esc(x.short)}</b><small>${esc(x.label)}</small></button>`).join('')}</div>`;
            $$('[data-pc]', root).forEach(b => b.onclick = () => { cat = b.dataset.pc; f.priorite = fireCat(cat).priorite || ''; proposeFor(fireCat(cat).motif).forEach(x => sel.add(x)); draw(); });
            $('.modal-foot', root)?.remove();
            return;
        }
        if (!f.priorite) f.priorite = c.priorite || '';
        $('#fa', root).innerHTML = `
            <div class="fa-grid">
                <div class="col">
                    <div class="cat-tabs">${fireCats().map(x => `<button class="${x.id === cat ? 'on' : ''}" data-pc="${x.id}" style="--cc:${x.color}"><i class="fa-solid ${x.icon}"></i>${esc(x.short)}</button>`).join('')}</div>
                    <div class="fieldset"><div class="sec-title">Localisation & requérant</div>
                        <div class="field" style="margin-bottom:calc(9 * var(--px))"><label>Adresse</label>
                            <div class="input-group"><input class="inp" data-b="adresse" placeholder="Rue, quartier...">
                                <button class="btn" id="fa-me" title="Ma position"><i class="fa-solid fa-person"></i></button>
                                <button class="btn" id="fa-wp" title="Mon point GPS"><i class="fa-solid fa-map-pin"></i></button></div>
                            <small class="muted" id="fa-co" style="font-size:calc(10 * var(--px))">${f.coords ? '<i class="fa-solid fa-crosshairs"></i> Position GPS enregistrée' : 'Aucune position GPS'}</small></div>
                        <div class="grid3"><div class="field"><label>Requérant</label><input class="inp" data-b="requerant"></div><div class="field"><label>Téléphone</label><input class="inp" data-b="telephone"></div>
                            <div class="field"><label>Priorité</label><select class="inp" data-b="priorite">${A(S.cfg.priorites).map(p => `<option>${esc(p)}</option>`).join('')}</select></div></div></div>
                    <div class="fieldset"><div class="sec-title" style="color:${c.color}"><i class="fa-solid ${c.icon}"></i>Renseignements spécifiques — ${esc(c.short)}</div>
                        <div class="grid2">${A(FIRE_ALERT_FIELDS[cat]).map(x => fireFieldHtml(x)).join('')}</div></div>
                    <div class="field"><label>Renseignements complémentaires</label><textarea class="inp" rows="3" data-b="renseignements" placeholder="Ce que décrit le requérant..."></textarea></div>
                </div>
                <div class="col">
                    ${linked ? `<div class="info-box" style="margin-bottom:calc(10 * var(--px))"><b>Intervention liée : ${esc(linked.numero)}</b> — ${esc(linked.motif)}<br><span class="muted">La fiche complète l'intervention existante (pas de nouveau départ).</span></div>`
                    : `<div class="sec-title">Moyens à engager <button class="link" id="fa-auto" style="margin-left:auto"><i class="fa-solid fa-wand-magic-sparkles"></i> Proposition auto</button></div>
                        <div class="pick-grid" id="fa-vehs"></div>
                        <div class="field" style="margin-top:calc(10 * var(--px))"><label>Sonnerie (ronfleur)</label><select class="inp" data-b="sound">${A(S.cfg.sounds).map(s => `<option value="${esc(s.file)}">${esc(s.label)}</option>`).join('')}</select></div>
                        ${Object.keys(S.cfg.jobs).filter(j => j !== S.cfg.incendie?.job).map(j => `<label class="check" style="margin-top:calc(8 * var(--px))"><input type="checkbox" data-renf="${esc(j)}">Demander un renfort ${esc(jobCfg(j).shortLabel || j)}</label>`).join('')}
                        <div class="muted" style="font-size:calc(10.5 * var(--px));line-height:1.5;margin-top:calc(10 * var(--px))"><i class="fa-solid fa-circle-info"></i> ${stationnaireMode() ? 'Un stationnaire est en poste : l\'alerte lui est transmise.' : 'Mode automatique : ronfleur + bips déclenchés immédiatement.'} Conduite à tenir : ${conduiteBadge(c.conduite)}</div>`}
                </div>
            </div>`;
        bind(root, f);
        bindChecks(root, f);
        $$('[data-pc]', root).forEach(b => b.onclick = () => { cat = b.dataset.pc; f.fields = {}; f.priorite = fireCat(cat).priorite || f.priorite; if (!linked) { sel.clear(); proposeFor(fireCat(cat).motif).forEach(x => sel.add(x)); } draw(); });
        const setLoc = r => {
            if (!r?.ok) return toast(r?.msg || 'Position indisponible.', 'error');
            f.coords = r.coords;
            if (r.street) { f.adresse = r.street; $('[data-b="adresse"]', root).value = r.street; }
            $('#fa-co', root).innerHTML = `<i class="fa-solid fa-crosshairs"></i> Position GPS enregistrée (${Math.round(r.coords.x)}, ${Math.round(r.coords.y)})`;
        };
        $('#fa-me', root).onclick = async () => setLoc(await cli('myLocation'));
        $('#fa-wp', root).onclick = async () => setLoc(await cli('waypoint'));
        const auto = $('#fa-auto', root);
        if (auto) auto.onclick = () => { proposeFor(c.motif).forEach(x => sel.add(x)); drawVehs(); };
        drawVehs();
        if (!$('.modal-foot', root)) {
            const foot = document.createElement('div');
            foot.className = 'modal-foot';
            foot.innerHTML = `<button class="btn" data-cancel>Annuler</button><button class="btn primary lg" data-send><i class="fa-solid fa-fire"></i>${linked ? 'Compléter l\'intervention' : (stationnaireMode() ? 'Transmettre au stationnaire' : 'Déclencher le départ')}</button>`;
            $('.modal', root).appendChild(foot);
            $('[data-cancel]', root).onclick = () => m.close();
            $('[data-send]', root).onclick = send;
        }
    };
    const drawVehs = () => {
        const box = $('#fa-vehs', root);
        if (!box) return;
        box.innerHTML = vehPickerHtml(sel);
        $$('[data-pv]', box).forEach(b => b.onclick = () => { const id = b.dataset.pv; sel.has(id) ? sel.delete(id) : sel.add(id); drawVehs(); });
    };
    const send = async () => {
        const c = fireCat(cat);
        if (!c) return;
        if (!f.adresse && !f.coords) return toast('Renseignez une adresse ou une position.', 'warning');
        const summary = A(FIRE_ALERT_FIELDS[cat]).map(x => [x.l, f.fields[x.k] || '']).filter(x => x[1] !== '');
        const btn = $('[data-send]', root); btn.disabled = true;
        const r = await api('createFireAlert', {
            categorie: cat, adresse: f.adresse, coords: f.coords, requerant: f.requerant, telephone: f.telephone, priorite: f.priorite,
            renseignements: f.renseignements, fields: f.fields, summary, vehicles: [...sel], sound: f.sound,
            renforts: $$('[data-renf]', root).filter(x => x.checked).map(x => x.dataset.renf), interventionId: linked?.id || null,
        });
        btn.disabled = false;
        if (result(r, linked ? 'Fiche alerte ajoutée à l\'intervention' : (r?.status === 'attente' ? `Alerte ${r.numero} transmise au stationnaire` : `Départ incendie déclenché — ${r?.numero || ''}`))) {
            m.close();
            if (r.id) go('interventions', { id: r.id });
        }
    };
    draw();
}

function newFireBilan(inter) {
    const d = new Date();
    const hm = t => { const x = new Date(t * 1000); return `${pad(x.getHours())}:${pad(x.getMinutes())}`; };
    return {
        interventionId: inter?.id || null, categorie: inter?.categorie || '', adresse: inter?.adresse || '',
        chrono: { appel: inter ? hm(inter.createdAt) : '', arrivee: '', maitrise: '', eteint: '', fin: `${pad(d.getHours())}:${pad(d.getMinutes())}` },
        arrivee: '', surface: '', degats: '',
        humain: { impliques: '', indemnes: '', ur: '', ua: '', dcd: '', sauvetages: '', misesSecurite: '', evacues: '' },
        moyens: { engins: inter ? inter.vehicles.map(id => vehById(id)?.label).filter(Boolean) : [], ldv500: '', ldv1000: '', ldt: '', eau: '', ari: '', echelle: '' },
        operations: [], cause: '', rcci: '', police: '', specific: {}, observations: '',
    };
}

function openFireBilan({ inter, data }) {
    const d = data || newFireBilan(inter);
    const m = modal({ title: '', size: 'xl', body: '<div id="fb"></div>', foot: '<button class="btn" data-c>Annuler</button><button class="btn primary lg" data-ok><i class="fa-solid fa-paper-plane"></i>Transmettre le bilan</button>' });
    const root = m.el;
    const inters = [...S.live.interventions];
    if (inter && !inters.some(i => i.id === inter.id)) inters.unshift(inter);
    const draw = () => {
        const c = fireCat(d.categorie);
        $('.modal-head', root).style.background = c ? c.color : 'var(--main)';
        $('.modal-head h3', root).innerHTML = `<i class="fa-solid fa-file-circle-check"></i> Fiche bilan incendie${c ? ' — ' + esc(c.label) : ''}`;
        const num = (k, l, p = 'humain') => `<div class="field"><label>${l}</label><input class="inp" type="number" min="0" data-b="${p}.${k}"></div>`;
        $('#fb', root).innerHTML = `
            <div class="fieldset"><div class="sec-title">Intervention & catégorie</div>
                <div class="grid3" style="margin-bottom:calc(10 * var(--px))">
                    <div class="field"><label>Intervention liée</label><select class="inp" id="fb-inter"><option value="">— Aucune —</option>${inters.map(i => `<option value="${i.id}" ${Number(d.interventionId) === Number(i.id) ? 'selected' : ''}>${esc(i.numero)} — ${esc(i.motif)}</option>`).join('')}</select></div>
                    <div class="field span2"><label>Adresse</label><input class="inp" data-b="adresse"></div></div>
                <div class="cat-tabs">${fireCats().map(x => `<button class="${x.id === d.categorie ? 'on' : ''}" data-pc="${x.id}" style="--cc:${x.color}"><i class="fa-solid ${x.icon}"></i>${esc(x.short)}</button>`).join('')}</div></div>
            <div class="fb-grid">
                <div>
                    <div class="fieldset"><div class="sec-title">Chronologie</div>
                        <div class="grid5">${[['appel', 'Appel'], ['arrivee', 'Arrivée s/ lieux'], ['maitrise', 'Feu maîtrisé'], ['eteint', 'Feu éteint'], ['fin', 'Fin d\'inter.']].map(([k, l]) => `<div class="field"><label>${l}</label><input class="inp" data-b="chrono.${k}" placeholder="HH:MM" maxlength="5"></div>`).join('')}</div></div>
                    <div class="fieldset"><div class="sec-title">Situation</div>
                        <div class="grid3"><div class="field"><label>À l'arrivée</label><select class="inp" data-b="arrivee"><option value="">—</option>${FIRE_ARRIVEE.map(o => `<option>${esc(o)}</option>`).join('')}</select></div>
                            <div class="field"><label>Surface / volume touché</label><input class="inp" data-b="surface" placeholder="ex : 40 m², 2 ha..."></div>
                            <div class="field"><label>Dégâts</label><input class="inp" data-b="degats" placeholder="Pièce détruite, toiture..."></div></div></div>
                    <div class="fieldset"><div class="sec-title">Bilan humain</div>
                        <div class="grid4">${num('impliques', 'Impliqués')}${num('indemnes', 'Indemnes')}${num('ur', 'Urg. relatives (UR)')}${num('ua', 'Urg. absolues (UA)')}${num('dcd', 'Décédés')}${num('sauvetages', 'Sauvetages')}${num('misesSecurite', 'Mises en sécurité')}${num('evacues', 'Évacués')}</div></div>
                    ${c ? `<div class="fieldset"><div class="sec-title" style="color:${c.color}"><i class="fa-solid ${c.icon}"></i>Spécifique ${esc(c.short)}</div><div class="grid3">${A(FIRE_BILAN_SPECIFIC[d.categorie]).map(x => fireFieldHtml(x, 'specific')).join('')}</div></div>` : ''}
                </div>
                <div>
                    <div class="fieldset"><div class="sec-title">Moyens engagés</div>
                        <div class="chips" style="margin-bottom:calc(10 * var(--px))">${S.live.vehicles.map(v => `<button class="chip ${d.moyens.engins.includes(v.label) ? 'on' : ''}" data-eng="${esc(v.label)}">${esc(v.label)}</button>`).join('')}</div>
                        <div class="grid3">${num('ldv500', 'LDV 500', 'moyens')}${num('ldv1000', 'LDV 1000', 'moyens')}${num('ldt', 'LDT', 'moyens')}${num('eau', 'Eau utilisée (m³)', 'moyens')}${num('ari', 'Binômes ARI', 'moyens')}
                            <div class="field"><label>Échelle</label><select class="inp" data-b="moyens.echelle"><option value="">Non</option><option>EPA</option><option>Échelle à coulisse</option><option>Bras élévateur</option></select></div></div></div>
                    <div class="fieldset"><div class="sec-title">Opérations réalisées</div>
                        <div class="chips">${FIRE_OPS.map(o => `<button class="chip ${d.operations.includes(o) ? 'on' : ''}" data-op="${esc(o)}">${esc(o)}</button>`).join('')}</div></div>
                    <div class="fieldset"><div class="sec-title">Cause présumée</div>
                        <div class="grid3"><div class="field"><label>Cause</label><select class="inp" data-b="cause"><option value="">—</option>${FIRE_CAUSES.map(o => `<option>${esc(o)}</option>`).join('')}</select></div>
                            <div class="field"><label>RCCI demandée</label><select class="inp" data-b="rcci"><option value="">Non</option><option>Oui</option></select></div>
                            <div class="field"><label>Transmis police / gendarmerie</label><select class="inp" data-b="police"><option value="">Non</option><option>Oui</option></select></div></div></div>
                    <div class="field"><label>Observations</label><textarea class="inp" rows="4" data-b="observations"></textarea></div>
                </div>
            </div>`;
        bind(root, d);
        $('#fb-inter', root).onchange = e => {
            d.interventionId = e.target.value ? Number(e.target.value) : null;
            const i = inters.find(x => Number(x.id) === d.interventionId);
            if (i) {
                d.adresse = d.adresse || i.adresse || '';
                if (i.categorie) d.categorie = i.categorie;
                if (!d.moyens.engins.length) d.moyens.engins = i.vehicles.map(id => vehById(id)?.label).filter(Boolean);
                if (!d.chrono.appel) d.chrono.appel = fmtTime(i.createdAt);
            }
            draw();
        };
        $$('[data-pc]', root).forEach(b => b.onclick = () => { d.categorie = b.dataset.pc; d.specific = {}; draw(); });
        $$('[data-eng]', root).forEach(b => b.onclick = () => { const k = b.dataset.eng; d.moyens.engins = d.moyens.engins.includes(k) ? d.moyens.engins.filter(x => x !== k) : [...d.moyens.engins, k]; b.classList.toggle('on'); });
        $$('[data-op]', root).forEach(b => b.onclick = () => { const k = b.dataset.op; d.operations = d.operations.includes(k) ? d.operations.filter(x => x !== k) : [...d.operations, k]; b.classList.toggle('on'); });
    };
    draw();
    $('[data-c]', root).onclick = async () => { if (await confirmBox('Abandonner ce bilan incendie ?', 'Abandonner')) m.close(); };
    $('[data-ok]', root).onclick = async () => {
        if (!d.categorie) return toast('Choisissez la catégorie d\'incendie.', 'warning');
        const r = await api('saveFireBilan', { categorie: d.categorie, interventionId: d.interventionId, adresse: d.adresse, data: d });
        if (result(r, 'Bilan incendie transmis')) { m.close(); if (S.page === 'incendie') currentPage.load?.(); }
    };
}

function fireDocHtml(doc) {
    const c = fireCat(doc.categorie) || { label: doc.categorie, color: 'var(--main)', icon: 'fa-fire' };
    const x = doc.data || {};
    const head = `<div class="fd-head" style="--cc:${c.color}"><span class="ic"><i class="fa-solid ${c.icon}"></i></span>
        <div><small>${doc.type === 'bilan' ? 'FICHE BILAN INCENDIE' : 'FICHE ALERTE INCENDIE'}</small><h2>${esc(c.label)}</h2><p>${esc(doc.adresse || '—')}</p></div>
        <div class="r"><b>${esc(doc.numero ? 'Intervention ' + doc.numero : 'Hors intervention')}</b><span>${fmtDT(doc.created_at)}</span><span>${esc(doc.author || '')}</span></div></div>`;
    const kv = (pairs) => `<div class="fd-kv">${pairs.filter(p => p[1] !== '' && p[1] !== undefined && p[1] !== null).map(([k, v]) => `<div><small>${esc(k)}</small><b>${esc(v)}</b></div>`).join('') || '<span class="muted">—</span>'}</div>`;
    if (doc.type === 'alerte') {
        return `${head}
            <div class="bv-sec"><h4>Requérant</h4>${kv([['Nom', x.requerant], ['Téléphone', x.telephone], ['Priorité', x.priorite]])}</div>
            <div class="bv-sec"><h4>Renseignements spécifiques</h4>${kv(A(x.summary))}</div>
            ${x.renseignements ? `<div class="bv-sec"><h4>Renseignements complémentaires</h4><div class="info-box">${esc(x.renseignements)}</div></div>` : ''}`;
    }
    const h = x.humain || {}, mo = x.moyens || {}, ch = x.chrono || {};
    const specDefs = A(FIRE_BILAN_SPECIFIC[doc.categorie]);
    return `${head}
        <div class="bv-sec"><h4>Chronologie</h4>${kv([['Appel', ch.appel], ['Arrivée sur les lieux', ch.arrivee], ['Feu maîtrisé', ch.maitrise], ['Feu éteint', ch.eteint], ['Fin d\'intervention', ch.fin]])}</div>
        <div class="bv-sec"><h4>Situation</h4>${kv([['À l\'arrivée', x.arrivee], ['Surface / volume', x.surface], ['Dégâts', x.degats]])}</div>
        <div class="bv-sec"><h4>Bilan humain</h4>${kv([['Impliqués', h.impliques], ['Indemnes', h.indemnes], ['UR', h.ur], ['UA', h.ua], ['Décédés', h.dcd], ['Sauvetages', h.sauvetages], ['Mises en sécurité', h.misesSecurite], ['Évacués', h.evacues]])}</div>
        <div class="bv-sec"><h4>Moyens</h4>${kv([['Engins', A(mo.engins).join(', ')], ['LDV 500', mo.ldv500], ['LDV 1000', mo.ldv1000], ['LDT', mo.ldt], ['Eau (m³)', mo.eau], ['Binômes ARI', mo.ari], ['Échelle', mo.echelle]])}</div>
        <div class="bv-sec"><h4>Opérations réalisées</h4><div class="chips">${A(x.operations).map(o => `<span class="chip on">${esc(o)}</span>`).join('') || '<span class="muted">—</span>'}</div></div>
        <div class="bv-sec"><h4>Cause présumée</h4>${kv([['Cause', x.cause], ['RCCI', x.rcci], ['Transmis FDO', x.police]])}</div>
        ${specDefs.length ? `<div class="bv-sec"><h4>Spécifique ${esc(c.short || '')}</h4>${kv(specDefs.map(f => [f.l, (x.specific || {})[f.k]]))}</div>` : ''}
        ${x.observations ? `<div class="bv-sec"><h4>Observations</h4><div class="info-box">${esc(x.observations)}</div></div>` : ''}`;
}

async function openFireDoc(id, onDelete) {
    const r = await api('fireDoc', { id });
    if (!r?.ok) return toast('Fiche introuvable.', 'error');
    const m = modal({
        title: '<i class="fa-solid fa-fire"></i> Fiche incendie', size: 'wide', light: true, body: `<div class="fire-doc">${fireDocHtml(r.doc)}</div>`,
        foot: `${S.me.isBoss ? '<button class="btn danger" data-del><i class="fa-solid fa-trash"></i>Supprimer</button>' : ''}<span style="flex:1"></span>${r.doc.intervention_id ? '<button class="btn" data-inter><i class="fa-solid fa-tower-broadcast"></i>Intervention</button>' : ''}<button class="btn primary" data-x2>Fermer</button>`,
    });
    $('[data-x2]', m.el).onclick = () => m.close();
    const bi = $('[data-inter]', m.el); if (bi) bi.onclick = () => { m.close(); go('interventions', { id: Number(r.doc.intervention_id) }); };
    const del = $('[data-del]', m.el);
    if (del) del.onclick = async () => { if (await confirmBox('Supprimer définitivement cette fiche ?', 'Supprimer')) { if (result(await api('deleteFireDoc', { id }), 'Fiche supprimée')) { m.close(); onDelete && onDelete(); } } };
}

Pages.incendie = {
    mount(el, params) {
        this.el = el;
        if (!canFire()) { el.innerHTML = emptyState('fa-lock', 'Module Incendie réservé aux pompiers.'); return; }
        this.tab = params.tab || 'feux';
        this.filter = '';
        el.innerHTML = `
            <div class="page-head"><h2>Incendie <small>Feux détectés, fiches alerte & bilans</small></h2>
                <div class="actions"><button class="btn" id="in-bilan"><i class="fa-solid fa-file-circle-check"></i>Fiche bilan</button><button class="btn primary" id="in-alert"><i class="fa-solid fa-fire"></i>Fiche alerte</button></div></div>
            <div class="seg" id="in-tabs"><button data-t="feux">Feux en cours</button><button data-t="alerte">Fiches alerte</button><button data-t="bilan">Fiches bilan</button></div>
            <div id="in-root" style="flex:1;display:flex;flex-direction:column;min-height:0"></div>`;
        $$('[data-t]', el).forEach(b => b.onclick = () => { this.tab = b.dataset.t; this.render(); });
        $('#in-alert', el).onclick = () => openFireAlert({});
        $('#in-bilan', el).onclick = () => openFireBilan({});
        this.render();
    },
    render() {
        $$('[data-t]', this.el).forEach(b => b.classList.toggle('on', b.dataset.t === this.tab));
        const root = $('#in-root', this.el);
        if (this.tab === 'feux') {
            root.innerHTML = `<div class="cat-strip">${fireCats().map(c => `<button class="cat-mini" data-new="${c.id}" style="--cc:${c.color}"><i class="fa-solid ${c.icon}"></i><span><b>${esc(c.short)}</b><small>Nouvelle fiche alerte</small></span></button>`).join('')}</div>
                <div class="scroll" style="flex:1"><div class="fire-grid" id="in-fires"></div></div>`;
            $$('[data-new]', root).forEach(b => b.onclick = () => openFireAlert({ categorie: b.dataset.new }));
            this.update();
            return;
        }
        root.innerHTML = `<div class="row" style="flex:none;margin-bottom:calc(10 * var(--px));align-items:center">
                <input class="inp" id="in-s" placeholder="N° intervention, adresse, auteur..." style="max-width:calc(320 * var(--px))">
                <div class="chips" style="flex:none"><button class="chip ${!this.filter ? 'on' : ''}" data-fc="">Toutes</button>${fireCats().map(c => `<button class="chip ${this.filter === c.id ? 'on' : ''}" data-fc="${c.id}" style="--cc:${c.color}">${esc(c.short)}</button>`).join('')}</div></div>
            <div class="card scroll" style="flex:1"><table class="table"><thead><tr><th>Date</th><th>Catégorie</th><th>Intervention</th><th>Adresse</th><th>Auteur</th></tr></thead><tbody id="in-b"></tbody></table></div>`;
        let t; $('#in-s', root).oninput = () => { clearTimeout(t); t = setTimeout(() => this.load(), 300); };
        $$('[data-fc]', root).forEach(b => b.onclick = () => { this.filter = b.dataset.fc; this.render(); });
        this.load();
    },
    async load() {
        if (this.tab === 'feux') return;
        const r = await api('fireDocs', { type: this.tab, categorie: this.filter, search: $('#in-s', this.el)?.value || '' });
        $('#in-b', this.el).innerHTML = A(r?.rows).map(x => `<tr class="click" data-fd="${x.id}"><td>${fmtDT(x.created_at)}</td><td>${catBadge(x.categorie)}</td><td><b>${esc(x.numero || '—')}</b></td><td>${esc(x.adresse || '—')}</td><td>${esc(x.author || '')}</td></tr>`).join('')
            || `<tr><td colspan="5">${emptyState('fa-file-circle-xmark', this.tab === 'bilan' ? 'Aucune fiche bilan incendie' : 'Aucune fiche alerte incendie')}</td></tr>`;
        $$('[data-fd]', this.el).forEach(tr => tr.onclick = () => openFireDoc(Number(tr.dataset.fd), () => this.load()));
    },
    update() {
        if (!canFire() || this.tab !== 'feux') return;
        const box = $('#in-fires', this.el);
        if (!box) return;
        const list = A(S.live.fires);
        box.innerHTML = list.map(f => {
            const c = fireCat(f.categorie) || { color: '#e06a00', icon: 'fa-fire', label: 'Feu' };
            const inter = f.interId ? interById(f.interId) : null;
            const on = f.status === 'actif';
            return `<div class="card fire-card ${on ? '' : 'out'}" style="--cc:${c.color}">
                <div class="fh"><span class="ic"><i class="fa-solid ${on ? c.icon : 'fa-fire-extinguisher'}"></i></span><div><b>${esc(c.label)}</b><small>${on ? `<span class="live"></span>En cours · ${ago(f.createdAt)}` : 'Éteint'}</small></div>${f.count > 1 ? `<span class="cnt" title="Foyers détectés">${f.count} foyers</span>` : ''}</div>
                <div class="fb"><p><i class="fa-solid fa-location-dot"></i>${esc(f.street || 'Adresse inconnue')}</p>
                    <p><i class="fa-solid fa-satellite-dish"></i>${esc(f.source || 'Détection')}${f.lastSeen ? ` · confirmé ${ago(f.lastSeen)}` : ''}</p>
                    <p><i class="fa-solid fa-tower-broadcast"></i>${inter ? `Intervention <b>${esc(inter.numero)}</b> — ${inter.status === 'attente' ? 'en attente' : 'engagée'}` : f.interId ? `Intervention #${f.interId} (clôturée)` : 'Aucune intervention'}</p></div>
                <div class="fire-actions">
                    ${f.interId ? `<button class="btn sm" data-fi="${f.interId}"><i class="fa-solid fa-eye"></i>Intervention</button>` : ''}
                    <button class="btn sm" data-fg="${f.id}"><i class="fa-solid fa-route"></i>GPS</button>
                    <button class="btn sm" data-fal="${f.id}"><i class="fa-solid fa-file-pen"></i>Fiche alerte</button>
                    <button class="btn sm" data-fbl="${f.id}"><i class="fa-solid fa-file-circle-check"></i>Bilan</button>
                    ${on ? `<button class="btn sm ok" data-fx="${f.id}"><i class="fa-solid fa-fire-extinguisher"></i>Éteint</button>` : ''}
                </div></div>`;
        }).join('') || `<div style="grid-column:1/-1">${emptyState('fa-fire-extinguisher', `Aucun feu détecté sur la map.<br><small>La détection automatique signale les feux (molotov, explosions, /startfire...) et crée l'intervention.</small>`)}</div>`;
        const fireOf = id => list.find(x => x.id == id);
        $$('[data-fi]', box).forEach(b => b.onclick = () => go('interventions', { id: Number(b.dataset.fi) }));
        $$('[data-fg]', box).forEach(b => b.onclick = () => { const f = fireOf(b.dataset.fg); if (f) cli('gps', f.coords); });
        $$('[data-fal]', box).forEach(b => b.onclick = () => { const f = fireOf(b.dataset.fal); openFireAlert({ fire: f, inter: f?.interId ? interById(f.interId) : null }); });
        $$('[data-fbl]', box).forEach(b => b.onclick = () => { const f = fireOf(b.dataset.fbl); const i = f?.interId ? interById(f.interId) : null; const d = newFireBilan(i); d.categorie = f?.categorie || d.categorie; d.adresse = d.adresse || f?.street || ''; openFireBilan({ inter: i, data: d }); });
        $$('[data-fx]', box).forEach(b => b.onclick = async () => { if (await confirmBox('Déclarer ce feu éteint ?', 'Feu éteint')) result(await api('extinguishFire', { id: Number(b.dataset.fx) }), 'Feu déclaré éteint'); });
    },
};
