-- =====================================================================
--  PRLF_Core : limitations de vitesse par zone (module « speedzones »)
--  Zones dessinées en jeu point par point : /limitezone create <vitesse> [nom]
-- =====================================================================
ConfigSpeedzones = {}

-- En dehors des zones : aucune limite de vitesse.

-- Groupes ESX autorisés à utiliser /limitezone
ConfigSpeedzones.AdminGroups = { 'admin', 'superadmin', 'owner' }

-- =====================================================================
--  WHITELIST : véhicules jamais limités (et aucune notification pour eux)
--  Mets ici le nom de spawn des véhicules (ex. police, sirène ou non, ambulances...).
--  Majuscules / minuscules sans importance.
-- =====================================================================
ConfigSpeedzones.Whitelist = {
    -- 'police',
    -- 'police2',
    -- 'police3',
    -- 'ambulance',
    -- 'firetruk',
}

-- Autres exemptions
ConfigSpeedzones.Exempt = {
    emergencyWithSiren = true,   -- véhicules d'urgence (classe GTA « Emergency ») non limités quand la sirène est allumée
    emergencyClass     = false,  -- true = tous les véhicules d'urgence jamais limités, même sans sirène
}

-- Notification quand la limite change
ConfigSpeedzones.Notify = true

-- Mode création : touches
ConfigSpeedzones.Keys = {
    addPoint    = 38,  -- E : ajouter un point à ta position
    removePoint = 73,  -- X : retirer le dernier point
}

-- Affichage des zones (création et /limitezone show)
ConfigSpeedzones.WallHeight   = 25.0   -- hauteur des « murs » dessinés (m)
ConfigSpeedzones.DrawDistance = 400.0  -- distance d'affichage des murs (m)
