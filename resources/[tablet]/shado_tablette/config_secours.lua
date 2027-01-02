ConfigSec = {}

ConfigSec.Locale = 'fr'

ConfigSec.Item       = 'tablette_secours'
ConfigSec.Command    = false
ConfigSec.OpenKey    = false
ConfigSec.PagerCommand = 'bipeur'

ConfigSec.CallCommands = {
    ['18'] = { command = '18', label = 'Pompiers (18)', job = 'ambulance' },
    ['15'] = { command = '15', label = 'SAMU (15)',     job = 'ambulance' },
}
ConfigSec.CallCooldown   = 60
ConfigSec.CallExpire     = 30
ConfigSec.AutoCallToAlert = false

ConfigSec.MapRefresh = 3000
ConfigSec.AutoGPS = true
ConfigSec.NotifyNewIntervention = true
ConfigSec.InterPopupTime = 12
ConfigSec.PatientNearbyDistance = 5.0

ConfigSec.SharedAlerts = {
    Enabled   = true,
    Services  = { 'ambulance' },
    Calls     = true,
    AutoFires = false,
    Exclude   = {},
}

ConfigSec.LbPhone = {
    Enabled   = true,
    Companies = { ambulance = 'ambulance' },
    Calls     = true,
    Messages  = true,
    Dedupe    = 45,
}

ConfigSec.BossGrades       = { 'boss' }
ConfigSec.ManagerMinGrade  = 3

ConfigSec.Jobs = {
    ['ambulance'] = {
        label = 'SAMU — Centre 15',
        shortLabel = 'SAMU',
        logo = '',
        headerTitle = 'RÉGULATION MÉDICALE',
        staLabel = 'CRRA 15',
        aliases = { 'ambulance', 'samu', 'Pompiers', 'pompiers', 'pompier', 'bspp' },
        canAccessMedical = true,
        canAccessPatients = true,
        receivesFires = true,
        canAccessIncendie = true,
        theme = { main = '#1c9ad6', dark = '#0a74ad', soft = '#e2f3fc' },
    },
}

function ConfigSec.FindJob(name)
    if not name then return nil end
    if ConfigSec.Jobs[name] then return name, ConfigSec.Jobs[name] end
    local low = name:lower()
    for key, cfg in pairs(ConfigSec.Jobs) do
        if key:lower() == low then return key, cfg end
    end
    for key, cfg in pairs(ConfigSec.Jobs) do
        for _, a in ipairs(cfg.aliases or {}) do
            if a:lower() == low then return key, cfg end
        end
    end
    return nil
end

ConfigSec.StatusList = {
    { code = 1, label = 'Disponible',          short = 'DISPO',   color = '#2e9e5b' },
    { code = 2, label = 'Averti (Départ)',     short = 'AVERTI',  color = '#e0a100' },
    { code = 3, label = 'Parti',               short = 'PARTI',   color = '#e06a00' },
    { code = 4, label = 'Sur les lieux',       short = 'S/LIEUX', color = '#d42a2a' },
    { code = 5, label = 'Transport hôpital',   short = 'TRANSP.', color = '#8e44ad' },
    { code = 6, label = 'Disponible radio',    short = 'DISPO R', color = '#5b8a3a' },
    { code = 7, label = 'Retour base',         short = 'RETOUR',  color = '#16a085' },
    { code = 8, label = 'Indisponible',        short = 'INDISPO', color = '#6b6b6b' },
}
ConfigSec.AvailableStatus = { 1, 6, 7 }
ConfigSec.FreeStatus      = { 1, 8 }

ConfigSec.Conduites = {
    { id = 'blanche',  label = 'BLANCHE',  color = '#f4f1ea', text = '#222' },
    { id = 'verte',    label = 'VERTE',    color = '#2e9e5b', text = '#fff' },
    { id = 'orange',   label = 'ORANGE',   color = '#e67e22', text = '#fff' },
    { id = 'rouge',    label = 'ROUGE',    color = '#d42a2a', text = '#fff' },
    { id = 'nrbc',     label = 'N.R.B.C',  color = '#8e1a7a', text = '#fff' },
    { id = 'bleue',    label = 'BLEUE',    color = '#4b4b4b', text = '#fff' },
    { id = 'exercice', label = 'EXERCICE', color = '#f5c6d0', text = '#7a1030' },
}

ConfigSec.VehicleTypes = {
    FPT   = { label = 'Fourgon Pompe-Tonne',              icon = 'fa-fire-extinguisher', equipiers = 4 },
    FPTL  = { label = 'Fourgon Pompe-Tonne Léger',        icon = 'fa-fire-extinguisher', equipiers = 2 },
    EPA   = { label = 'Échelle Pivotante Automatique',    icon = 'fa-sort-amount-up',    equipiers = 1 },
    VSAV  = { label = 'Véhicule de Secours et d\'Assistance aux Victimes', icon = 'fa-truck-medical', equipiers = 1 },
    PSE   = { label = 'Premier Secours Évacuation',       icon = 'fa-truck-medical',     equipiers = 2 },
    VSR   = { label = 'Véhicule de Secours Routier',      icon = 'fa-car-burst',         equipiers = 2 },
    VLR   = { label = 'Véhicule Léger de Reconnaissance', icon = 'fa-car',               equipiers = 0 },
    VID   = { label = 'Véhicule d\'Intervention Diverse', icon = 'fa-toolbox',           equipiers = 1 },
    CCF   = { label = 'Camion Citerne Feux de Forêts',    icon = 'fa-tree',              equipiers = 2 },
    UMH   = { label = 'Unité Mobile Hospitalière (SMUR)', icon = 'fa-star-of-life',      equipiers = 1 },
    VLM   = { label = 'Véhicule Léger Médicalisé',        icon = 'fa-user-doctor',       equipiers = 0 },
    HELI  = { label = 'Hélicoptère',                      icon = 'fa-helicopter',        equipiers = 2 },
}

ConfigSec.Casernes = {
    principale = { job = 'ambulance',  label = 'Caserne SP',     coords = vector3(-1291.7812, -1363.2722, 4.4290), heading = 210.6618, radius = 160.0, volume = 1.0 },
    hopital    = { job = 'ambulance', label = 'Hôpital / SAMU', coords = vector3(298.60, -584.50, 43.26),   radius = 90.0,  volume = 0.7 },
}

ConfigSec.Vehicles = {
    { id = 'fpt054',  label = 'FPT 054',   type = 'FPT',  job = 'ambulance',   caserne = 'principale' },
    { id = 'fptl018', label = 'FPTL 018',  type = 'FPTL', job = 'ambulance',   caserne = 'principale' },
    { id = 'epa031',  label = 'EPA 031',   type = 'EPA',  job = 'ambulance',   caserne = 'principale' },
    { id = 'vsav308', label = 'VSAV 308',  type = 'VSAV', job = 'ambulance',   caserne = 'principale' },
    { id = 'vsav309', label = 'VSAV 309',  type = 'VSAV', job = 'ambulance',   caserne = 'principale', sound = 'VSAV2.ogg' },
    { id = 'pse229',  label = 'PSE 229',   type = 'PSE',  job = 'ambulance',   caserne = 'principale' },
    { id = 'vsr041',  label = 'VSR 041',   type = 'VSR',  job = 'ambulance',   caserne = 'principale' },
    { id = 'vlr012',  label = 'VLR 012',   type = 'VLR',  job = 'ambulance',   caserne = 'principale' },
    { id = 'vid061',  label = 'VID 061',   type = 'VID',  job = 'ambulance',   caserne = 'principale' },
    { id = 'ccf072',  label = 'CCF 072',   type = 'CCF',  job = 'ambulance',   caserne = 'principale' },
    { id = 'umh01',   label = 'UMH 01',    type = 'UMH',  job = 'ambulance', caserne = 'hopital' },
    { id = 'umh02',   label = 'UMH 02',    type = 'UMH',  job = 'ambulance', caserne = 'hopital' },
    { id = 'vlm03',   label = 'VLM 03',    type = 'VLM',  job = 'ambulance', caserne = 'hopital' },
    { id = 'heli75',  label = 'H.SAMU 75', type = 'HELI', job = 'ambulance', caserne = 'hopital' },
}

ConfigSec.GardePosts = {
    { id = 'chefgarde',    label = 'CHEF DE GARDE',        job = 'ambulance' },
    { id = 'cta',          label = 'CTA / GOLF',           job = 'ambulance' },
    { id = 'stationnaire', label = 'STATIONNAIRE',         job = 'ambulance' },
    { id = 'officier',     label = 'OFFICIER DE GARDE',    job = 'ambulance' },
    { id = 'regulation',   label = 'MÉDECIN RÉGULATEUR',   job = 'ambulance' },
    { id = 'arm',          label = 'ARM (RÉGULATION 15)',  job = 'ambulance' },
    { id = 'chefsamu',     label = 'CHEF DE GARDE SAMU',   job = 'ambulance' },
}

ConfigSec.Stationnaire = {
    Enabled = true,
}

ConfigSec.Sounds = {
    { label = 'Automatique (selon les engins)', file = 'auto' },
    { label = 'Départ Normal',   file = 'DN.ogg' },
    { label = 'Départ Général',  file = 'DG.ogg' },
    { label = 'Départ VSAV 1',   file = 'VSAV1.ogg' },
    { label = 'Départ VSAV 2',   file = 'VSAV2.ogg' },
    { label = 'Départ EPA',      file = 'EPA.ogg' },
    { label = 'Départ FPT',      file = 'FPT.ogg' },
    { label = 'Départ FPTL',     file = 'FPTL.ogg' },
    { label = 'Départ PSE',      file = 'PSE.ogg' },
    { label = 'Départ VID',      file = 'VID.ogg' },
    { label = 'Départ VL',       file = 'VL.ogg' },
}
ConfigSec.DefaultSound = 'auto'

ConfigSec.SoundByType = {
    FPT = 'FPT.ogg', FPTL = 'FPTL.ogg', EPA = 'EPA.ogg', PSE = 'PSE.ogg',
    VID = 'VID.ogg', VLR = 'VL.ogg', VL = 'VL.ogg', VSAV = 'VSAV1.ogg',
}
ConfigSec.DGMinEngins = 3
ConfigSec.SoundMultiple = 'DN.ogg'
ConfigSec.SoundGeneral  = 'DG.ogg'

ConfigSec.BipSound     = 'bip.mp3'
ConfigSec.CallSound    = 'appel.ogg'
ConfigSec.BipVolume    = 0.6

ConfigSec.Motifs = {
    { label = 'MALAISE',                     engins = { 'VSAV' },              conduite = 'orange' },
    { label = 'ARRÊT CARDIAQUE (ACR)',       engins = { 'VSAV', 'UMH' },       conduite = 'rouge' },
    { label = 'PERSONNE BLESSÉE',            engins = { 'VSAV' },              conduite = 'orange' },
    { label = 'AVP / ACCIDENT DE LA ROUTE',  engins = { 'VSAV', 'VSR' },       conduite = 'rouge' },
    { label = 'FEU D\'APPARTEMENT',          engins = { 'FPT', 'EPA', 'VSAV' },conduite = 'rouge' },
    { label = 'FEU DE VÉHICULE',             engins = { 'FPTL' },              conduite = 'orange' },
    { label = 'FEU DE VÉGÉTATION',           engins = { 'CCF' },               conduite = 'orange' },
    { label = 'FEU URBAIN',                  engins = { 'FPT', 'VSAV' },       conduite = 'rouge' },
    { label = 'FEU DE POUBELLE / DÉTRITUS',  engins = { 'FPTL' },              conduite = 'orange' },
    { label = 'FEU ÉLECTRIQUE',              engins = { 'FPT' },               conduite = 'rouge' },
    { label = 'FEU CHIMIQUE / HYDROCARBURES',engins = { 'FPT', 'VSAV' },       conduite = 'nrbc' },
    { label = 'FEU DE CHANTIER / BROUSSAILLES', engins = { 'FPTL' },           conduite = 'orange' },
    { label = 'INCENDIE CRIMINEL',           engins = { 'FPT', 'VSAV' },       conduite = 'rouge' },
    { label = 'INCENDIE URBAIN',             engins = { 'FPT', 'EPA', 'VSAV' },conduite = 'rouge' },
    { label = 'FEU NATUREL / VÉGÉTATION',    engins = { 'CCF', 'FPTL' },       conduite = 'orange' },
    { label = 'FEU À GAZ',                   engins = { 'FPT', 'VSAV' },       conduite = 'nrbc' },
    { label = 'FEU D\'ORIGINE ÉLECTRIQUE',   engins = { 'FPT' },               conduite = 'rouge' },
    { label = 'ODEUR DE GAZ',                engins = { 'FPT' },               conduite = 'orange' },
    { label = 'OUVERTURE DE PORTE',          engins = { 'VID' },               conduite = 'verte' },
    { label = 'PERSONNE NE RÉPOND PAS',      engins = { 'VSAV', 'VID' },       conduite = 'orange' },
    { label = 'NOYADE / SECOURS AQUATIQUE',  engins = { 'VSAV', 'HELI' },      conduite = 'rouge' },
    { label = 'RIXE / BAGARRE',              engins = { 'VSAV' },              conduite = 'orange' },
    { label = 'ASSAUT / FUSILLADE',          engins = { 'VSAV', 'UMH', 'VLR' },conduite = 'rouge' },
    { label = 'ALERTE À LA BOMBE',           engins = { 'VLR', 'FPT' },        conduite = 'nrbc' },
    { label = 'CARENCE AMBULANCE',           engins = { 'VSAV' },              conduite = 'verte' },
    { label = 'DÉTRESSE VITALE (SMUR)',      engins = { 'UMH' },               conduite = 'rouge' },
    { label = 'RENFORT POLICE',              engins = { 'VSAV' },              conduite = 'orange' },
}

ConfigSec.Priorites = { 'Urgence absolue', 'Urgence relative', 'Non urgent' }

ConfigSec.Demandeurs = { 'TIERS', 'VICTIME', 'TÉMOIN', 'POLICE / GENDARMERIE', 'SAMU (15)', 'POMPIERS (18)', 'CTA VOISIN', 'AUTRE' }

ConfigSec.Incendie = {
    Enabled        = true,
    Job            = 'ambulance',

    AutoDetect     = true,
    MinFlames      = 12,
    HugeFlames     = 25,
    CountRadius    = 35.0,
    ScanInterval   = 4000,
    ScanRadius     = 140.0,
    MergeDistance  = 90.0,
    KeepAlive      = 25,
    FireTimeout    = 90,
    ReportCooldown = 8,
    AutoGPS        = true,
    AutoIntervention = true,

    Categories = {
        { id = 'criminel',    label = 'INCENDIE CRIMINEL',          short = 'CRIMINEL',    icon = 'fa-mask',              color = '#7a0a17', motif = 'INCENDIE CRIMINEL',          engins = { 'FPT', 'VSAV' },        conduite = 'rouge',  priorite = 'Urgence absolue' },
        { id = 'urbain',      label = 'INCENDIE URBAIN',            short = 'URBAIN',      icon = 'fa-building',          color = '#d42a2a', motif = 'INCENDIE URBAIN',            engins = { 'FPT', 'EPA', 'VSAV' }, conduite = 'rouge',  priorite = 'Urgence absolue' },
        { id = 'naturel',     label = 'FEU NATUREL / VÉGÉTATION',   short = 'NATUREL',     icon = 'fa-tree',              color = '#4f7a28', motif = 'FEU NATUREL / VÉGÉTATION',   engins = { 'CCF', 'FPTL' },        conduite = 'orange', priorite = 'Urgence relative' },
        { id = 'gaz',         label = 'FEU À GAZ',                  short = 'À GAZ',       icon = 'fa-fire-flame-simple', color = '#e06a00', motif = 'FEU À GAZ',                  engins = { 'FPT', 'VSAV' },        conduite = 'nrbc',   priorite = 'Urgence absolue' },
        { id = 'electricite', label = 'FEU D\'ORIGINE ÉLECTRIQUE',  short = 'ÉLECTRICITÉ', icon = 'fa-bolt',              color = '#c99a00', motif = 'FEU D\'ORIGINE ÉLECTRIQUE',  engins = { 'FPT' },                conduite = 'rouge',  priorite = 'Urgence absolue' },
    },

    CriminalWeapons = { 'WEAPON_MOLOTOV', 'WEAPON_PETROLCAN', 'WEAPON_FLARE' },
    CriminalWindow  = 120,
    GasProps = {
        'prop_gas_pump_1a', 'prop_gas_pump_1b', 'prop_gas_pump_1c', 'prop_gas_pump_1d', 'prop_gas_pump_old2', 'prop_gas_pump_old3',
        'prop_vintage_pump', 'prop_gas_tank_01a', 'prop_gas_tank_02a', 'prop_gas_tank_02b', 'prop_gas_tank_04a',
        'prop_gascyl_01a', 'prop_gascyl_02a', 'prop_gascyl_02b', 'prop_gascyl_03a', 'prop_gascyl_04a', 'prop_gascage01',
    },
    GasRadius = 25.0,
    ElecProps = {
        'prop_sub_trans_01a', 'prop_sub_trans_02a', 'prop_sub_trans_03a', 'prop_sub_trans_04a', 'prop_sub_trans_05a', 'prop_sub_trans_06b',
        'prop_elecbox_01a', 'prop_elecbox_02a', 'prop_elecbox_03a', 'prop_elecbox_04a', 'prop_elecbox_05a', 'prop_elecbox_06a',
        'prop_elecbox_07a', 'prop_elecbox_08', 'prop_elecbox_09', 'prop_elecbox_10', 'prop_elecbox_11', 'prop_elecbox_12',
        'prop_elecbox_13', 'prop_elecbox_14', 'prop_elecbox_15', 'prop_elecbox_16', 'prop_elecbox_17', 'prop_elecbox_24',
    },
    ElecRadius = 18.0,
    NaturalZones = {
        'ALAMO', 'ARMYB', 'BRADP', 'BRADT', 'CALAFB', 'CANNY', 'CCREAK', 'CHIL', 'CMSW', 'DESRT', 'ELGORL', 'GALFISH',
        'GREATC', 'LAGO', 'MTCHIL', 'MTGORDO', 'MTJOSE', 'NCHU', 'PALCOV', 'PALFOR', 'PALHIGH', 'PROCOB', 'RTRAK',
        'SANAND', 'SANCHIA', 'SLAB', 'TATAMO', 'TONGVAH', 'TONGVAV', 'WINDF', 'ZANCUDO', 'ZQ_UAR', 'GRAPES', 'HUMLAB',
    },
    DefaultCategory = 'urbain',
}

ConfigSec.MapPOI = {
    hopitaux = {
        { label = 'Hôpital Pillbox Hill',       x = 298.6,   y = -584.5 },
        { label = 'Mount Zonah Medical Center', x = -449.6,  y = -340.6 },
        { label = 'Hôpital Central LS',         x = 340.2,   y = -1396.5 },
        { label = 'Sandy Shores Medical',       x = 1839.4,  y = 3672.9 },
        { label = 'Paleto Bay Medical',         x = -247.8,  y = 6331.2 },
    },
    police = {
        { label = 'Commissariat Mission Row',   x = 441.8,   y = -982.0 },
        { label = 'Commissariat Vespucci',      x = -1108.4, y = -845.2 },
        { label = 'Commissariat Vinewood',      x = 638.0,   y = 1.9 },
        { label = 'Gendarmerie Sandy Shores',   x = 1853.2,  y = 3686.6 },
        { label = 'Gendarmerie Paleto Bay',     x = -448.4,  y = 6012.6 },
    },
}

ConfigSec.HydrantModels = { 'prop_fire_hydrant_1', 'prop_fire_hydrant_2', 'prop_fire_hydrant_2_l1', 'prop_fire_hydrant_4', 'prop_fire_hydrnt_1' }
ConfigSec.HydrantScanRadius = 200.0

ConfigSec.Medical = {
    HospitalName    = 'Centre Hospitalier de Los Santos',
    HospitalAddress = '324 Boulevard de l\'Hôpital — Los Santos',
    DefaultLocation = 'Los Santos',
    DoctorPrefix    = 'Dr.',
    Services = { 'Urgences', 'Réanimation', 'Traumatologie', 'Cardiologie', 'Pédiatrie', 'Chirurgie', 'Psychiatrie' },
    BloodGroups = { 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'Inconnu' },
}

ConfigSec.Notify = function(msg, kind)
    local kinds = { success = 'ok', error = 'danger', warning = 'warn' }
    TriggerEvent('shado_pv:notify', { cat = 'secours', kind = kinds[kind] or 'info', title = 'Secours', text = msg })
end
