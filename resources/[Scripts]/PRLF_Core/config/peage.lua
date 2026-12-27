ConfigPeage = {}

-- Groupes autorisés à utiliser /forcerpeage (colonne `group` de la table SQL `users`).
ConfigPeage.StaffGroups = { admin = true, superadmin = true }

-- Son joué à l'approche d'un péage (via interact-sound). Le fichier doit être
-- placé dans le dossier sounds/ de la resource interact-sound, nommé
-- "peage.ogg" (on ne donne PAS l'extension ici, interact-sound l'ajoute).
ConfigPeage.SoundName = "peage"
ConfigPeage.SoundDistance = 200.0
ConfigPeage.SoundVolume = 0.7
ConfigPeage.SoundCooldownMs = 5 * 60 * 1000 -- 5 minutes

-- Limite d'utilisation de la touche N (forçage de barrière) par joueur, pour
-- éviter le spam de notifications sur les tablettes.
ConfigPeage.ForceMaxUses = 3
ConfigPeage.ForceCooldownMinutes = 2 -- durée avant réinitialisation du compteur

-- Prix fixe pour passer un péage.
ConfigPeage.Price = 50

-- Jobs exemptés de péage (nom exact du job, comme dans ta table SQL `jobs`).
ConfigPeage.ExemptJobs = {
    "police",
    "ambulance",
    "gn",
    "pompier",
    "municipale",
    "douane",
}

-- Jobs qui reçoivent une notification sur leur tablette (lb-tablet) quand une
-- barrière de péage est forcée (touche N ou /forcerpeage).
ConfigPeage.TabletNotifyJobs = {
    "police",
    "gn",
    "municipale",
    "douane",
}

-- Distance à laquelle le prompt d'interaction ("Appuyez sur E") apparaît.
ConfigPeage.InteractDistance = 3.0

-- Distance à laquelle la boucle de détection s'active (doit couvrir au moins
-- BrakeDistance pour que le ralentissement se déclenche bien à temps).
ConfigPeage.MarkerDistance = 55.0

-- Distance à partir de laquelle le véhicule commence à ralentir (barrière fermée).
ConfigPeage.BrakeDistance = 50.0
-- Vitesse max autorisée au début de la zone de ralentissement (m/s).
ConfigPeage.BrakeTopSpeed = 15.0
-- Vitesse max autorisée juste avant le blocage total (m/s).
ConfigPeage.BrakeMinSpeed = 3.0

-- Distance à partir de laquelle le véhicule est complètement bloqué (figé).
-- Doit être INFÉRIEURE à InteractDistance, sinon le véhicule se bloque avant
-- même d'atteindre la zone où on peut payer.
ConfigPeage.BlockDistance = 1.5

-- Modèle de la barrière déjà placée en mapping (l'objet doit exister près de
-- chaque "barrierCoords" ci-dessous — le script la retrouve, ne la spawn pas).
ConfigPeage.BarrierModel = "fprop_autoroute_barriere01b"

-- Durée (ms) pendant laquelle la barrière reste levée avant de se refermer.
ConfigPeage.BarrierOpenDuration = 8000

-- Vitesse de rotation de la barrière (degrés par frame, approximatif).
ConfigPeage.BarrierRotationSpeed = 2.0

-- Angle de la barrière fermée (0.0) et ouverte (en degrés, ex: -85 pour se lever).
-- ⚠️ Ces deux angles dépendent du modèle 3D exact de la barrière (son point
-- neutre peut être "fermé" ou "ouvert" selon comment il a été modélisé).
-- Si elle est déjà levée dès le chargement, inverse ces deux valeurs.
ConfigPeage.BarrierClosedAngle = -85.0
ConfigPeage.BarrierOpenAngle   = 0.0

-- ═══════════════════════════════════════════════════════════════════════════
-- Points de péage. Ajoute-en autant que tu veux.
-- coords         : position du point d'interaction (où le joueur appuie sur E)
-- barrierCoords  : position de la barrière elle-même
-- barrierHeading : orientation de la barrière (degrés)
-- ═══════════════════════════════════════════════════════════════════════════
ConfigPeage.Points = {
    {
        label          = "Péage (entrée) Autoroute Nord",
        coords         = vector3(1329.946899, 613.831421, 79.911217),  -- utilisée pour le blocage/freinage
        ticketCoords   = vector3(1330.794, 618.201, 79.939),           -- position visuelle du prompt (au-dessus du ticket)
        ticketHeading  = 42.89,
        barrierCoords  = vector3(1332.354, 619.482, 80.403),
        barrierHeading = 358.19,
    },
    {
        label          = "Péage (entrée) Autoroute Nord 2",
        coords         = vector3(1332.227051, 608.762512, 80.359634),  -- utilisée pour le blocage/freinage vec3(1332.227051, 608.762512, 80.359634)
        ticketCoords   = vector3(1330.794, 618.201, 79.939),           -- position visuelle du prompt (au-dessus du ticket) `fprop_autoroute_ticket1`, vector3(1334.374, 614.349, 79.911), 42.89
        ticketHeading  = 42.89,
        barrierCoords  = vector3(1335.966, 615.501, 80.551),
        barrierHeading = 340.19,
    },
    {
        label          = "Péage (sortie) Autoroute Nord 1",
        coords         = vector3(1320.979736, 617.923889, 79.903046),  -- vec3(1320.979736, 617.923889, 79.903046)
        ticketCoords   = vector3(1317.804, 611.769, 79.597),           -- `fprop_autoroute_ticket2`, vector3(1317.804, 611.769, 79.597), 222.32
        ticketHeading  = 222.32,
        barrierCoords  = vector3(1316.891, 610.380, 80.065),
        barrierHeading = 340.19,
    },
    {
        label          = "Péage (sortie) Autoroute Nord 2",
        coords         = vector3(1317.551147, 622.146973, 80.349419),  -- vec3(1317.551147, 622.146973, 80.349419)
        ticketCoords   = vector3(1313.987, 615.961, 79.758),           -- `fprop_autoroute_ticket2`, vector3(1313.987, 615.961, 79.758), 222.32
        ticketHeading  = 222.32,
        barrierCoords  = vector3(1312.868, 614.568, 80.065), 
        barrierHeading = 340.19,
    },
    {
        label          = "Péage (entrée) Autoroute Sud 1",
        coords         = vector3(-2463.464111, -215.291473, 17.318293),  -- vec3(-2463.464111, -215.291473, 17.318293)
        ticketCoords   = vector3(-2473.773, -213.618, 17.153),           -- ``fprop_autoroute_ticket1`, vector3(-2473.773, -213.618, 17.153), 153.14
        ticketHeading  = 222.32, 
        barrierCoords  = vector3(-2475.953, -212.246, 17.626),
        barrierHeading = 340.19,
    },
    {
        label          = "Péage (entrée) Autoroute Sud 2",
        coords         = vector3(-2464.699951, -208.732132, 17.373243),  -- vec3(-2463.464111, -215.291473, 17.318293) vec3(-2464.699951, -208.732132, 17.373243)
        ticketCoords   = vector3(-2471.596, -208.343, 17.105),           -- ``fprop_autoroute_ticket1`, vector3(-2471.596, -208.343, 17.105), 153.14
        ticketHeading  = 222.32, 
        barrierCoords  = vector3(-2473.274, -207.201, 17.523),
        barrierHeading = 340.19,
    },
    {
        label          = "Péage (sortie) Autoroute Sud 1",
        coords         = vector3(-2473.330566, -221.957718, 17.495922),  -- vec3(-2463.464111, -215.291473, 17.318293) vec3(-2464.699951, -208.732132, 17.373243) vec3(-2473.330566, -221.957718, 17.495922)
        ticketCoords   = vector3(-2464.778, -223.438, 16.869),           -- ``fprop_autoroute_ticket2`, vector3(-2464.778, -223.438, 16.869), 332.35
        ticketHeading  = 222.32, 
        barrierCoords  = vector3(-2462.926, -224.308, 17.295),
        barrierHeading = 340.19,
    },
    {
        label          = "Péage (sortie) Autoroute Sud 2",
        coords         = vector3(-2475.362549, -226.876343, 17.426031),  -- vec3(-2475.362549, -226.876343, 17.426031)
        ticketCoords   = vector3(-2467.492, -228.612, 16.695),           -- `fprop_autoroute_ticket2`, vector3(-2467.492, -228.612, 16.695), 332.35
        ticketHeading  = 222.32, 
        barrierCoords  = vector3(-2465.478, -229.410, 17.105),
        barrierHeading = 340.19,
    },
    -- {
    --     label          = "Péage Autoroute Sud",
    --     coords         = vector3(0.0, 0.0, 0.0),
    --     barrierCoords  = vector3(0.0, 0.0, 0.0),
    --     barrierHeading = 0.0,
    -- },
}
