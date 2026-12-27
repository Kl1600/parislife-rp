Config = {}

Config.Locale = "fr"
Config.BlanchimentPoint = vector3(549.034729, -2050.398926, 1.897652)
Config.BlanchimentRadius = 60.0

Config.CommandeName = "illegal"      -- Si problème commande alors "gangui"
Config.SelectedJob = "job2"          -- or job2

Config.TableJobs = "jobs2"           -- or jobs2
Config.TableJobsGrade = "job2_grade" -- or job2_grade

Config.SetJobTrigger = "esx:setJob2" -- or "esx:setJob2"

Config.BlacklistJob2 = {
  "unemployed2"
}

Config.AddPointsExportResource = nil

Config.TerritoryPoints = {
  coke_drugs    = { activity = "drug", points = 80 },
  meth_drugs    = { activity = "drug", points = 60 },
  weed_drugs    = { activity = "drug", points = 50 },
  crack_drugs   = { activity = "drug", points = 100 },
  bank_atm      = { activity = "atm", points = 30 },
  rich_district = { activity = "burglary", points = 6 },
  gofast        = { activity = "gofast", points = 8 },
  ammo_pistolet = { activity = "munitions", points = 40 },
  ammo_lourdes  = { activity = "munitions", points = 60 },
  rev_pistolet  = { activity = "armes", points = 70 },
  rev_sns       = { activity = "armes", points = 70 },
  rev_c4        = { activity = "armes", points = 70 },
}

Config.ReleaseOnLeadChange = true
Config.ResetPointsOnLeadChange = true
Config.PointColumns = {
  drug      = "drug_points",
  atm       = "atm_points",
  burglary  = "burglary_points",
  heist     = "heist_points",
  gofast    = "gofast_points",
  munitions = "munitions_points",
  armes     = "armes_points",
}

Config.PointsCollect = {
  config_bijouterie  = 50,
  braquage_superette = 5,
  braquage_atm       = 5,
  vente_drogue       = 2,
  gofast_bateau      = 10,
  braquage_fleeca    = 50,
  cambriolage        = 3,
  gofast_voiture     = 5
}

Config.CheckIfPlayerDie = function(playerId)
  local player = GetPlayerPed(playerId)
  if not player then return false end
  return exports.wasabi_ambulance:isPlayerDead(playerId)
end

Config.Lang = {
  fr = {
    not_boss_target  = "Le joueur ciblé n'est pas un boss.",
    not_boss_self    = "Tu n'es pas un boss.",
    already_pending  = "Tu as déjà une revendication en cours.",
    request_sent     = "Revendication demandée pour l'item : %s.",
    request_received = "%s souhaite revendiquer l'item : %s.",
    no_request       = "Aucune demande correspondante.",
    invalid_item     = "Item invalide pour cette demande.",
    accept_self      = "Revendication acceptée. Rendez-vous dans la zone.",
    accept_target    = "Tu as accepté la revendication.",
    reject_self      = "Revendication refusée.",
    reject_target    = "Tu as refusé la revendication.",
    invalid_choice   = "Choix invalide.",
    not_enough       = "Pas assez de membres en zone (min 5 / groupe).",
    player_left      = "%s a quitté la zone de revendication.",
    rev_closed       = "Revendication terminée (%s).",
    rev_no_players   = "aucun joueur en ligne, fermeture.",
    rev_round_end    = "~y~Attaque terminée~s~ : ~b~%s~s~ l’emporte.",
    rev_cancel_disc  = "Revendication annulée : un joueur s'est déconnecté.",
    ZonePinTitle     = "~r~Zone de revendication",
    ZonePinSubject   = "~w~%s",
    ZonePinMessage   = "Rendez-vous dans la zone et défendez-la.",
  },
  en = {
    not_boss_target  = "The targeted player is not a boss.",
    not_boss_self    = "You are not a boss.",
    already_pending  = "You already have an ongoing claim.",
    request_sent     = "Claim requested for item: %s.",
    request_received = "%s wants to claim the item: %s.",
    no_request       = "No matching request.",
    invalid_item     = "Invalid item for this request.",
    accept_self      = "Claim accepted. Go to the zone.",
    accept_target    = "You accepted the claim.",
    reject_self      = "Claim rejected.",
    reject_target    = "You rejected the claim.",
    invalid_choice   = "Invalid choice.",
    not_enough       = "Not enough members in the zone (min 5 / group).",
    player_left      = "%s has left the claim zone.",
    rev_closed       = "Claim ended (%s).",
    rev_no_players   = "no players online, closing.",
    rev_round_end    = "~y~Round ended~s~: ~b~%s~s~ wins. Reviving...",
    rev_cancel_disc  = "Claim canceled: a player disconnected.",
    ZonePinTitle     = "~r~Claim Zone",
    ZonePinSubject   = "~w~%s",
    ZonePinMessage   = "Go to the zone and defend it.",
  }
}


-- IDs Tu mets les mêmes que dans Config.TerritoryPoints
Config.Points = {
  { id = "bank_atm",           name = "ATM",                    coords = vector3(-1111.813477, 4905.263672, 218.595245 - 0.9), radius = 60.0 },
  { id = "rich_district",      name = "Kit de Crochetage",      coords = vector3(4436.830078, -4446.115234, 4.328436 - 0.9),   radius = 65.0 },
  { id = "gofast",             name = "GoFast Docks",           coords = vector3(901.5, -2916.2, 5.9 - 0.9),                   radius = 80.0 },
  { id = "coke_drugs",         name = "Coke",                   coords = vector3(197.719040, -2225.118652, 6.983257 - 0.9),    radius = 70.0 },
  { id = "meth_drugs",         name = "Méth",                   coords = vector3(1030.402832, -1586.370728, 14.336428 - 0.9),  radius = 60.0 },
  { id = "weed_drugs",         name = "Weed",                   coords = vector3(1702.661499, 4764.533691, 42.002975 - 0.9),   radius = 70.0 },
  { id = "crack_drugs",        name = "Crack",                  coords = vector3(733.551208, -708.903320, 32.121067 - 0.9),    radius = 60.0 },
  { id = "ammo_pistolet",      name = "Munitions Pistolet",     coords = vector3(1017.980713, 2457.515625, 49.565384),         radius = 150.0 }, --
  { id = "ammo_lourdes",       name = "Munitions Lourdes",      coords = vector3(-519.260254, 5308.384766, 80.239777),         radius = 150.0 }, -- TODO: Mettre les bonnes coordonnées vec3(-519.260254, 5308.384766, 80.239777)
  { id = "rev_pistolet",       name = "Revendication Pistolet", coords = vector3(2434.136719, 4970.682129, 46.810600),         radius = 80.0 },
  { id = "rev_sns",            name = "Revendication SNS",      coords = vector3(-3665.940918, 3866.016357, 14.822912),         radius = 80.0 },
  { id = "rev_c4",             name = "Revendication C4",       coords = vector3(-2143.953369, 3306.861816, 32.810272),          radius = 80.0 },
}

Config.Debug = false



Config.GetPointsInArea = function(origin, maxDist)
  local found = {}
  local r = maxDist or 5.0
  for _, p in ipairs(Config.Points) do
    local dist = #(origin - p.coords)
    if dist <= r then
      found[p.id] = p
    end
  end
  return next(found) and found or nil
end

Config.Rev = {
  JoinMinutes       = 20.00,
  GFFallbackMinutes = 10,
  GlobalEverySec    = 72 * 3600,
  PointCooldownSec  = 72 * 3600, -- Cooldown par défaut (72h)
  MinAttackers      = 5,
  MinDefenders      = 1,
  DefaultRadius     = 60.0
}

-- Cooldowns spécifiques par point (override le PointCooldownSec par défaut)
-- Si un point n'est pas listé ici, il utilise Config.Rev.PointCooldownSec
Config.PointCooldowns = {
  rev_pistolet = 7 * 24 * 3600, -- 1 semaine
  rev_sns      = 7 * 24 * 3600, -- 1 semaine
  rev_c4       = 7 * 24 * 3600, -- 1 semaine
}

-- ===================== Véhicules interdits en attaque de zone =====================
-- S'applique aux joueurs qui participent à l'attaque (attaquants + défenseurs),
-- pendant toute l'attaque (attente des défenseurs + combat).
Config.NoVehicle = {
  Enabled      = true,
  ExtraRadius  = 50.0,  -- marge en mètres autour de la zone (zone 60 m + 50 = interdit à 110 m du centre)
  StopSeconds  = 2,     -- temps pour freiner avant d'être éjecté
  Message      = "~r~Attaque de zone~s~ : véhicules interdits, continue à pied !",
  AirMessage   = "~r~Attaque de zone~s~ : pose-toi en dehors de la zone !",
}
