// ParislifeRP : réglages du suivi des véhicules (PRLF_Core > module vehusage, TAZE > Analyse > Véhicules)
global.PRLF_VehUsage = {
    // Ressources de véhicules à surveiller (on lit leurs vehicles.meta)
    Ressources: ['PRLF_CoreVehicules'],

    // Un modèle est « plus utilisé » s'il n'a pas été conduit depuis ce nombre de jours
    Jours: 14,

    // Modèles à ne jamais proposer à la suppression (véhicules de métier, police, etc.)
    // Mets le nom du modèle en minuscules, ex : 'police3', 'ambulance'
    AGarder: [
    ],
};
