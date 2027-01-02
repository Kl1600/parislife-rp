'use strict';

const PROTO_GROUPS = [
    { id: 'vital', label: 'Vital', code: 'V1 · VITAL', color: '#ce1126' },
    { id: 'trauma', label: 'Trauma', code: 'U2 · URGENT', color: '#e06a00' },
    { id: 'medical', label: 'Médical', code: 'U2 · URGENT', color: '#c99a00' },
    { id: 'spe', label: 'SPE', code: 'U3 · SPÉCIFIQUE', color: '#5b8a3a' },
    { id: 'incendie', label: 'Incendie', code: 'V1 · INCENDIE', color: '#7a0a17' },
];

const PROTOCOLES = [
    { id: 'acr', g: 'vital', icon: 'fa-heart-pulse', t: 'Arrêt Cardio-Respiratoire', steps: ['Sécuriser la zone, se protéger', 'Vérifier la conscience (parler, secouer)', 'Libérer les voies aériennes, vérifier la respiration (10 secondes max)', 'ALERTER : appel renfort SMUR + DSA', 'Débuter le massage cardiaque : 30 compressions / 2 insufflations', 'Cadence 100 à 120/min, profondeur 5 à 6 cm', 'Mise en place du DSA dès disponible, suivre les instructions', 'Adrénaline 1 mg IV/IO toutes les 3 à 5 minutes (médicalisé)', 'Choc électrique si FV/TV sans pouls (biphasique)', 'Continuer jusqu\'à reprise d\'activité ou décision médicale d\'arrêt'], med: ['DSA', 'BAVU + O2', 'Adrénaline 1 mg', 'Amiodarone 300 mg', 'Canule de Guedel'] },
    { id: 'oap', g: 'vital', icon: 'fa-lungs', t: 'OAP — Œdème Aigu du Poumon', steps: ['Position demi-assise impérative (jambes pendantes)', 'O2 haut débit au masque haute concentration (15 L/min)', 'Constantes : TA, FC, SpO2 (souvent < 90 %)', 'ECG — rechercher une cause cardiaque', 'Voie veineuse', 'Furosémide 40 à 80 mg IV (médicalisé)', 'Dérivés nitrés en spray sublingual si TAS > 100', 'CPAP si disponible', 'Transport médicalisé en cardiologie / urgence'], med: ['Furosémide 40-80 mg IV', 'Risordan spray 2 bouffées', 'O2 MHC', 'CPAP'] },
    { id: 'hemo', g: 'vital', icon: 'fa-droplet', t: 'Hémorragie externe grave', steps: ['Compression manuelle directe immédiate', 'Allonger la victime', 'Pansement compressif ou garrot si inefficace (noter l\'heure de pose)', 'Prévenir l\'hypothermie (couverture)', 'Surveillance : FC, TA, conscience, recoloration', 'Remplissage et acide tranexamique (médicalisé)', 'Transport vers un centre de traumatologie'], med: ['Garrot tourniquet', 'Pansement hémostatique', 'Acide tranexamique 1 g', 'Couverture de survie'] },
    { id: 'avp', g: 'trauma', icon: 'fa-car-burst', t: 'Accident de la Voie Publique', steps: ['Balisage et protection (feux, cônes), couper le contact', 'Évaluer le nombre de victimes, demander des renforts si besoin', 'Maintien tête-cou-tronc, collier cervical', 'Bilan circulatoire, respiratoire, neurologique', 'Désincarcération si nécessaire (VSR)', 'Immobilisation sur matelas coquille', 'Transmission du bilan au régulateur'], med: ['Collier cervical', 'Matelas coquille', 'Plan dur', 'Attelles', 'O2'] },
    { id: 'brulure', g: 'trauma', icon: 'fa-fire', t: 'Brûlure étendue', steps: ['Soustraire la victime au danger', 'Refroidir : eau tempérée 15 à 25 °C, 10 min sur les brûlures', 'Évaluer la surface — règle des 9 de Wallace', 'Évaluer la profondeur : 1er / 2e / 3e degré', 'Rechercher une atteinte des voies aériennes (suie, voix rauque)', 'Retirer vêtements et bijoux non collés', 'Couvrir d\'un champ stérile, prévenir l\'hypothermie', 'Brûlure > 10 % adulte / 5 % enfant : avis médical', 'Transport vers centre de brûlés si brûlure grave'], med: ['Brulstop / gel d\'eau', 'Champ stérile', 'Couverture de survie', 'Antalgiques (médicalisé)'] },
    { id: 'chute', g: 'trauma', icon: 'fa-person-falling', t: 'Chute de hauteur', steps: ['Ne pas mobiliser la victime', 'Maintien tête en position neutre', 'Bilan complet à la recherche de fractures / hémorragies', 'Évaluer la cinétique (hauteur, réception)', 'Immobilisation générale', 'Surveillance neurologique (GCS)'], med: ['Collier cervical', 'Matelas coquille', 'Attelles'] },
    { id: 'malaise', g: 'medical', icon: 'fa-face-dizzy', t: 'Malaise / Lipothymie', steps: ['Mettre au repos, position adaptée (allongée, jambes surélevées)', 'Questionner : signes, durée, antécédents, traitements', 'Glycémie capillaire', 'Constantes complètes', 'Rechercher signes de gravité (douleur thoracique, AVC)', 'Resucrage si hypoglycémie et victime consciente'], med: ['Glucomètre', 'Sucre / G30', 'O2'] },
    { id: 'intox', g: 'medical', icon: 'fa-pills', t: 'Intoxication / Overdose', steps: ['Sécurité : identifier le toxique, gaz ? (CO, fumées)', 'Conscience et respiration', 'PLS si inconsciente et respire', 'Récupérer les emballages / boîtes', 'Naloxone si suspicion d\'opiacés (médicalisé)', 'Contact centre antipoison via la régulation'], med: ['Naloxone', 'O2', 'Aspiration'] },
    { id: 'avc', g: 'medical', icon: 'fa-brain', t: 'Suspicion d\'AVC', steps: ['Test FAST : visage, bras, parole', 'Noter l\'heure exacte de début des signes', 'Glycémie capillaire (éliminer une hypoglycémie)', 'Position demi-assise, à jeun', 'Alerte filière AVC via la régulation', 'Transport rapide vers une unité neuro-vasculaire'], med: ['Glucomètre', 'O2 si SpO2 < 95 %'] },
    { id: 'accouchement', g: 'spe', icon: 'fa-baby', t: 'Accouchement inopiné', steps: ['Préparer un endroit propre et chaud', 'Prévenir la régulation (sage-femme / SMUR)', 'Accompagner sans tirer sur l\'enfant', 'Sécher et stimuler le nouveau-né, peau à peau', 'Score d\'Apgar à 1 et 5 minutes', 'Clampage du cordon (2 clamps)', 'Surveiller la délivrance et les saignements'], med: ['Kit accouchement', 'Clamps', 'Couverture', 'Bonnet nouveau-né'] },
    { id: 'noyade', g: 'spe', icon: 'fa-water', t: 'Noyade / Secours aquatique', steps: ['Ne pas se mettre en danger, matériel de flottaison', 'Sortir la victime de l\'eau en maintenant l\'axe', 'Commencer par 5 insufflations si arrêt respiratoire', 'RCP si arrêt cardio-respiratoire', 'Lutter contre l\'hypothermie', 'Transport systématique (risque de noyade secondaire)'], med: ['Bouée / gilet', 'BAVU', 'DSA', 'Couverture'] },
    { id: 'feu-appart', g: 'incendie', icon: 'fa-building', t: 'Feu d\'appartement', steps: ['Reconnaissance : type de feu, étage, victimes potentielles', 'Établissement échelle / petite échelle à besoin', 'Couper l\'électricité / gaz de l\'appartement', 'Établissement 2 lances 500 L/min minimum (1 attaque, 1 protection)', 'Binôme reconnaissance + sauvetage en ARI', 'Méthode TOOTEM : tradition, observation, ouverture, tension, équipe, ménagement', 'Attaque indirecte (plafond) puis directe sur le foyer', 'Sondage thermique : caméra thermique recommandée', 'Surveillance après extinction (reprise possible)', 'Bilan : victimes, dégâts, origine'], med: ['ARI', 'LDV 500', 'Caméra thermique', 'Ventilateur (VPP)', 'EPA'] },
    { id: 'feu-veg', g: 'incendie', icon: 'fa-tree', t: 'Feu naturel / végétation', steps: ['Évaluer vent, pente, enjeux menacés', 'Attaque par les flancs, protéger les habitations en priorité', 'Ne jamais se placer en amont du feu (vent dans le dos du feu)', 'Prévoir zones de repli et sorties', 'Demander moyens aériens si besoin', 'Noyer la lisière, surveillance prolongée'], med: ['CCF', 'Batte à feu', 'Lances 250', 'Moyens aériens'] },
    { id: 'feu-gaz', g: 'incendie', icon: 'fa-fire-flame-simple', t: 'Feu à gaz / fuite enflammée', steps: ['Ne JAMAIS éteindre une fuite de gaz enflammée sans pouvoir couper l\'arrivée', 'Périmètre de sécurité (100 m minimum, 400 m citerne)', 'Refroidir les bouteilles / citernes exposées', 'Faire couper le réseau par le gestionnaire gaz', 'Mesures à l\'explosimètre (% LIE)', 'Évacuation des riverains si besoin', 'Pas de flamme, pas d\'étincelle, pas de téléphone à proximité'], med: ['Explosimètre', 'Lance en jet diffusé', 'Rideau d\'eau'] },
    { id: 'feu-elec', g: 'incendie', icon: 'fa-bolt', t: 'Feu d\'origine électrique', steps: ['Faire couper / consigner l\'installation (gestionnaire réseau)', 'Eau INTERDITE tant que l\'installation est sous tension', 'Extinction au CO2 ou à la poudre', 'Distance de sécurité : 3 m BT, 5 m HT', 'Victime électrisée : ne pas toucher avant coupure, puis bilan cardiaque', 'Batterie de véhicule électrique : grande quantité d\'eau après coupure, surveillance prolongée'], med: ['Extincteur CO2', 'Extincteur poudre', 'Gants isolants', 'Perche à corps'] },
    { id: 'feu-crim', g: 'incendie', icon: 'fa-mask', t: 'Incendie criminel', steps: ['Prévenir les forces de l\'ordre dès le départ', 'Sécurité des équipes : risque de nouvelle mise à feu / agression', 'Extinction en préservant les traces (foyers multiples, accélérant)', 'Geler le périmètre après extinction', 'Noter les témoignages et signalements', 'Demander la RCCI (recherche des causes)', 'Remettre les éléments aux enquêteurs'], med: ['Ruban de balisage', 'Appareil photo', 'Fiche RCCI'] },
];

Pages.protocoles = {
    mount(el) {
        this.el = el;
        this.sel = this.sel || 'acr';
        el.innerHTML = `
            <div class="page-head"><h2>Protocoles <small>Bibliothèque des conduites à tenir</small></h2></div>
            <div class="proto-grid">
                <div class="proto-left"><input class="inp" id="pr-s" placeholder="Rechercher un protocole, un geste, un médicament..."><div class="scroll" id="pr-list" style="flex:1;margin-top:calc(8 * var(--px))"></div></div>
                <div class="card proto-main scroll" id="pr-main"></div>
            </div>`;
        $('#pr-s', el).oninput = () => this.drawList();
        this.drawList();
        this.drawMain();
    },
    drawList() {
        const q = ($('#pr-s', this.el).value || '').toLowerCase();
        const match = p => (p.g !== 'incendie' || canFire()) && !q || [p.t, ...p.steps, ...p.med].join(' ').toLowerCase().includes(q);
        $('#pr-list', this.el).innerHTML = PROTO_GROUPS.filter(g => g.id !== 'incendie' || canFire()).map(g => {
            const items = PROTOCOLES.filter(p => p.g === g.id && match(p));
            if (!items.length) return '';
            return `<div class="pr-g">${esc(g.label)}</div>${items.map(p => `<button class="pr-item ${p.id === this.sel ? 'on' : ''}" data-pr="${p.id}" style="--pc:${g.color}"><span class="ic"><i class="fa-solid ${p.icon}"></i></span><b>${esc(p.t)}</b><em>${esc(g.code.split(' ')[0])}</em></button>`).join('')}`;
        }).join('') || emptyState('fa-magnifying-glass', 'Aucun protocole');
        $$('[data-pr]', this.el).forEach(b => b.onclick = () => { this.sel = b.dataset.pr; this.drawList(); this.drawMain(); });
    },
    drawMain() {
        let p = PROTOCOLES.find(x => x.id === this.sel) || PROTOCOLES[0];
        if (p.g === 'incendie' && !canFire()) p = PROTOCOLES[0];
        const g = PROTO_GROUPS.find(x => x.id === p.g);
        $('#pr-main', this.el).innerHTML = `
            <div class="pr-hero" style="--pc:${g.color}"><span class="ic"><i class="fa-solid ${p.icon}"></i></span><div><small>PROTOCOLE ${esc(g.label.toUpperCase())}</small><h3>${esc(p.t)}</h3></div><span class="code">${esc(g.code)}</span></div>
            <div class="sec-title" style="color:${g.color}">Conduite à tenir</div>
            <div class="pr-steps">${p.steps.map((s, k) => `<div class="pr-step" style="--pc:${g.color}"><span>${k + 1}</span><p>${esc(s)}</p></div>`).join('')}</div>
            <div class="sec-title" style="color:${g.color};margin-top:calc(12 * var(--px))">Médicaments / matériel</div>
            <div class="chips">${p.med.map(m => `<span class="chip" style="cursor:default"><i class="fa-solid fa-kit-medical" style="color:${g.color}"></i>${esc(m)}</span>`).join('')}</div>
            <p class="muted" style="font-size:calc(10 * var(--px));margin-top:calc(14 * var(--px))"><i class="fa-solid fa-circle-info"></i> Protocoles simplifiés pour le jeu de rôle.</p>`;
    },
};
