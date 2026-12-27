-- =====================================================================
--  PRLF_Core : dashboard du staff (module « staffdash »)
--  Données fournies par wolf-admin (reports, sanctions, temps de jeu, avis).
-- =====================================================================
ConfigStaffdash = {
    -- ouverture : bouton « Dashboard staff » du menu wolf-admin (plus de commande /staffdash)

    -- ===== EN COURS DE DÉVELOPPEMENT =====
    -- true = TAZE accessible UNIQUEMENT aux groupes ci-dessous (bouton verrouillé pour les autres)
    -- false = accès normal (gérants + référents, voir AllowedGroups)
    FounderOnly = true,
    FounderGroups = { 'f' },

    -- groupes wolf-admin qui peuvent ouvrir le dashboard
    -- (gs = Gérant Staff, gm = Gérant Modérateur, cm = Gérant CM, f = Fondateur)
    AllowedGroups = { 'gs', 'gm', 'cm', 'f' },

    -- Badge de chaque rang (lettres + couleur), affiché partout dans le dashboard
    RankStyles = {
        m  = { code = 'M',  color = '#1e6fff' },  -- Modérateur : bleu
        cm = { code = 'GCM', color = '#1e6fff' }, -- Gérant CM : bleu
        gm = { code = 'GM', color = '#0f2463' },  -- Gérant Modérateurs : bleu foncé
        gs = { code = 'GS', color = '#7a4a24' },  -- Gérant Staffs : marron
        f  = { code = 'F',  color = '#c33131' },  -- Fondateur : rouge
    },

    -- Adresse txAdmin et webhook : dans config/server/staffdash.lua (côté serveur uniquement)

    InactiveDays = 7,                   -- « inactif » si aucune connexion depuis X jours
    DefaultPeriod = 7,                  -- période affichée à l'ouverture (jours)
}

-- =====================================================================
--  RÉFÉRENTS (onglet « Référents » du dashboard)
-- =====================================================================
-- Appel des métiers aussi sur le Discord de chaque métier (webhook réglé dans TAZE > Référents).
-- false = désactivé : rien n'est envoyé sur les Discord des métiers et la partie est cachée dans TAZE.
ConfigStaffdash.JobDiscord = false

ConfigStaffdash.Referents = {
    -- qui peut nommer / retirer des référents et traiter les remontées
    ManagerGroups = { 'gs', 'f' },

    -- nombre maximum de métiers dont un membre peut être référent
    -- (une catégorie « countsAsOne » compte pour 1 seul métier, quel que soit le nombre de ses métiers)
    MaxPerMember = 2,

    -- salon de logs (webhook Discord) : dans config/server/staffdash.lua (côté serveur uniquement)

    -- types de remontées
    Types = {
        { key = 'probleme',   label = 'Problème',   color = '#c33131' },
        { key = 'suggestion', label = 'Suggestion', color = '#2a7de1' },
        { key = 'info',       label = 'Information', color = '#5a5f69' },
    },

    -- STATS DES MÉTIERS (affichées aux référents) :
    --   esxJobs = noms des jobs ESX du métier (colonne `name` de la table `jobs`)
    --   society = compte de société à afficher (facultatif ; par défaut society_<premier job>)
    --   Les noms ci-dessous sont à VÉRIFIER avec ta table `jobs` (ceux connus du serveur sont déjà bons).
    -- catégories et métiers (key = identifiant unique, ne pas le changer une fois utilisé)
    Categories = {
        {
            label = 'Entreprise',
            jobs = {
                { key = 'pizzeria', label = 'Pizzeria - Délice Kebab - BurgerShot', emoji = '🍔' , esxJobs = { 'pizzeria', 'kebab', 'burgershot' } },
                { key = 'concess',  label = 'Ay-Luxury (Concessionnaire)',          emoji = '🚗' , esxJobs = { 'cardealer' } },
                { key = 'meca',     label = 'Paris Meca - Paris Custom',            emoji = '🚘' , esxJobs = { 'mechanic' } },
                { key = 'taxi',     label = 'Taxi Paris',                           emoji = '🚕' , esxJobs = { 'taxi' } },
                { key = 'immo',     label = 'Agence Immobilière de Paris',          emoji = '🏡' , esxJobs = { 'realestateagent' } },
                { key = 'gruppe6',  label = 'Gruppe6 - Douane',                     emoji = '🚚' , esxJobs = { 'gruppe', 'douane' } },
                { key = 'vigneron', label = 'Vigneron',                             emoji = '🍸' , esxJobs = { 'vigneron' } },
                { key = 'ltd',      label = 'LTD Centre, Sud',                      emoji = '🛒' , esxJobs = { 'ltd', 'ltdsud', 'ltdnord' } },
                { key = 'bahamas',  label = 'Bahamas / Paradise Club',              emoji = '🍷' , esxJobs = { 'bahamas' } },
                { key = 'journal',  label = 'Le Journal Parisien',                  emoji = '🎥' , esxJobs = { 'journaliste' } },
                { key = 'avocat',   label = "Bureau d'Avocat",                      emoji = '⚖️' , esxJobs = { 'avocat' } },
                { key = 'farm',     label = 'Entreprise de Farm',                   emoji = '👨‍🌾' , esxJobs = { 'tabac', 'fruitik', 'metaux' } },
            },
        },
        {
            label = 'Secours',
            jobs = {
                { key = 'bspp', label = 'BSPP - CHU', emoji = '🚒' , esxJobs = { 'pompier', 'ambulance' } },
            },
        },
        {
            label = "Force de l'ordre",
            countsAsOne = true, -- tout le pôle compte pour 1 seul métier dans la limite
            jobs = {
                { key = 'pn',         label = 'Police Nationale',      emoji = '👮' , esxJobs = { 'police' } },
                { key = 'gn',         label = 'Gendarmerie Nationale', emoji = '👮' , esxJobs = { 'gn' } },
                { key = 'pm',         label = 'Police Municipale',     emoji = '👮' , esxJobs = { 'municipale' } },
                { key = 'pj',         label = 'Pôle Judiciaire',       emoji = '👮' , esxJobs = { } },
                { key = 'prefecture', label = 'Préfecture',            emoji = '🏛️' , esxJobs = { 'mairie', 'gouv' } },
            },
        },
        {
            label = 'Justice',
            jobs = {
                { key = 'justice', label = 'Justice', emoji = '⚖️' , esxJobs = { 'justice' } },
            },
        },
    },
}
