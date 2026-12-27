local _ENV = PRLF_Core.Env("lits") -- environnement isolé du module (évite les conflits de variables)

-- =====================================================================
--  LITS : s'allonger sur des lits / tables placés par le staff
--  (pour les lits intégrés aux maps, comme mx_ocean_room12_details,
--   qui ne peuvent pas être ciblés comme un objet)
--
--  Monte debout au milieu du lit, regarde vers l'endroit où doit aller
--  la TÊTE, puis :
--    /ajoutmodele : pour TOUS les lits identiques de la map (si c'est un objet)
--    /ajoutlit    : pour ce lit-là uniquement (marche partout, même sur le décor)
--  Autres commandes (staff) : /retirerlit, /tournerlit [angle], /hauteurlit [+/-]
--  /hauteurmodele [-], /tournermodele [angle] : ajustent le lit par modèle le plus proche
--  /retirermodele : retire le dernier lit ajouté avec /ajoutmodele
--  /quelobjet : vise un lit pour savoir si c'est un objet (reconnaissable partout)
-- =====================================================================
BedConfig = {
    StaffGroups = { admin = true, superadmin = true },

    Label = "S'allonger",
    Icon = "fas fa-bed",
    TargetRadius = 1.2,       -- taille de la zone ciblable (m)

    -- Animation allongée sur le dos
    Anim = { dict = "anim@gangops@morgue@table@", name = "body_search" },

    -- Hauteur du corps par rapport à la position où le staff était debout
    DefaultHeightOffset = -0.75,

    GetUpKey = 73,            -- X
    GetUpLabel = "[X] Se lever",
}
