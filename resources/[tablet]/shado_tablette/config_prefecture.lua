ConfigUrssaf = {
    Job = 'gouv', -- ParislifeRP : le métier préfecture du serveur s'appelle gouv (vPrefetjob)
    Societe = 'society_gouv',
    ItemDocument = 'releve_prefecture', -- objet ox_inventory des documents de la préfecture
    MontantMax = 1000000,

    GradeFacture = 0,
    GradePrelevement = 0,
    GradeRemise = 2,
    GradeChef = 3,

    -- true : un prélèvement passe même si le solde est insuffisant (le compte devient négatif).
    DecouvertAutorise = true,
    Majoration = 10,
    TauxCotisation = 10,
    DelaiCotisationHeures = 24,
    MaxEcheances = 20,
    JobsExclus = { 'unemployed', 'prefecture' },

    -- Un seul job : le service (Préfecture ou URSSAF) se choisit par agent dans « Effectif ».
    -- La hiérarchie (boss ou grade >= GradeChef) accède aux deux.
    ServiceParDefaut = 'prefecture',
    -- true : les agents de la Préfecture ont aussi la rubrique URSSAF. false : réservée au service URSSAF et à la hiérarchie.
    UrssafPourPrefecture = true,

    -- Grade minimum pour chaque action Préfecture (la consultation est ouverte à tous les agents).
    Prefecture = {
        immatriculation = 1,
        assurance = 0,
        opposition = 2,
        delivrer = 1,
        points = 1,
        suspendre = 2,
        restituer = 2,
    },

    PrimeMax = 10000,
    RappelAutoJours = 3,
    RappelToutesLesHeures = 24,
    Journal = { Depot = 50000, Retrait = 50000, Liquide = 30000, Sale = 1, Cumul = 150000, CumulMinutes = 30, ScanMinutes = 5 },

    Vehicules = { table = 'owned_vehicles', owner = 'owner', plate = 'plate', props = 'vehicle' },
    Logements = { table = 'owned_properties', owner = 'owner', label = 'name' },
}
