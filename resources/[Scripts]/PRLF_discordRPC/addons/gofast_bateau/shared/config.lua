-- =====================================================================
--  Go fast bateau (ancien ryze_gofast), intégré à PRLF_discordRPC
-- =====================================================================
-- variables gardées dans le go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_BATEAU_ENV = PRLF_GOFAST_BATEAU_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_BATEAU_ENV

Ryze = {}

Ryze.Debug = false

Ryze.cooldown = {
  WaitTime = 24 * 3600, -- 24 hours
  InGofast = false, -- If a person are doing a gofast

  timeDoingGofast = 960000, -- 480000ms = 480 seconds = 8 minutes
}

Ryze.FuelSystem = "ox_fuel" -- 'ox_fuel', 'legacy_fuel', 'ti_fuel', 'x-fuel', 'custom'

Ryze.Cops = {
  dispatch = "default",
  requiredStartGofast = 3,
  -- You can edit the blips on client/editable.lua
  BlipDelivery = {
    SizeRadius = 50.0,
    Radius = true,
    Point = true,
  },
  BlipStarting = {
    SizeRadius = 50.0,
    Radius = true,
    Point = true,
  },

  -- Jobs can get police alert
  jobs = {
    "police",
    "gn",
    "douane",
  }
}

Ryze.gofasts = {

  {
    id = "bateau",

    ped = "a_m_y_stbla_02",
    coords = vector4(5153.8765, -4933.0742, 30.8734 - 0.9, 137.5850),

    target = {
      label = "Démarrer le gofast bateau",
      description = "Commencer un gofast en bateau avec une cargaison à aller chercher !"
    },

    Items = {
      Active = false,
      List = {
        {name = "cargaisond", count = 1, required = false},
      },
    },

    spawnVeh = {
      model = "dinghy3",
      coords = vector4(5193.824219, -4858.351562, -0.426392, 311.8110355),
      plate = false,
      engineFail = 100.0,
      checkAnyVehicle = true,
      spawnInVeh = false,
    },

    Lang = {
      already_gofast = "Quelqu'un est déjà en train de faire un gofast !",
      take_vehicle = "Il faut monter sur le bateau !",
      delivery = "Presse ~INPUT_CONTEXT~ pour livrer le bateau !",
      not_in_water = "Tu as %s seconde(s) pour se remettre à l'eau !",

      reward_gofast = "Vous avez terminé avec succès votre GoFast Bateau !",

      fail_engine = "Le moteur est trop endommagé, vous ne pouvez pas continuer le gofast.",
      fail_entity_not_exist = "Le bateau a disparu ? Vous avez raté votre gofast !",
      fail_time = "Vous avez pris trop de temps !",

      -- appel police (notif Police / Gendarmerie + [E] pour prendre l'appel)
      police_alert_title = "Gofast Bateau",
      police_alert_message = "Un indic vient de repérer une cargaison de drogues en bateau !",

      cant_carry_item = "Vous n'avez pas assez de place dans votre inventaire",
      dont_have_item = "Vous devez venir avec les items !",

      point_not_clear = "Il y'a déjà un véhicule à l'emplacement",

      police_blip_start = "[~r~Gofast Bateau~w~] - Point de départ",
      police_blip_end   = "[~r~Gofast Bateau~w~] - Point d'arrivée",
    },

    -- Vérification : le joueur doit être dans un bateau
    vehicleCheck = function(veh)
      return IsPedInAnyBoat(PlayerPedId())
    end,

    Delivery = {
      MarkerColor = {
        r = 255,
        g = 0,
        b = 0,
        a = 150
      },
      price = function(source)
        local price = math.random(4850, 6000)
        AddMoney(source, "black_money", price)
      end,
      MarkerSize = 3.0,
      BlipName = "DeliveryPoint",
      position = {
        vector3(-1229.785, -936.6113, -0.5034218),
        vector3(-433.1758, -2879.128, -0.1662256),
        vector3(84.72894, -2266.141, -0.4331586)
      }
    },

    -- Nom du point pour les logs/Discord
    logName = "Bateau",
    -- Clé AddPoints (pour le système de points)
    pointsKey = "gofast_bateau",
    pointsLabel = "Gofast Bateau",
  },


}

Ryze.startingPoint = Ryze.gofasts[1]

Ryze.MissionSound = "Boss_Message_Orange"
Ryze.Soundset = "GTAO_Boss_Goons_FM_Soundset"

-- ParislifeRP : notifications dNotif (même style que le reste du serveur)
if not IsDuplicityVersion() then
  RegisterNetEvent("Ryze:Notify", function(title, desc, type)
    PRLF_Notify({ title = title or "Gofast", description = desc })
  end)
end

function getLang(data, gofastIndex)
  local gf = Ryze.gofasts[gofastIndex or 1]
  return gf and gf.Lang[data] or ""
end

function SetVehicleFuel(vehicle)
  if Ryze.FuelSystem == 'ox_fuel' then
      Entity(vehicle).state.fuel = 100.0
  elseif Ryze.FuelSystem == 'legacy_fuel' then
      exports["LegacyFuel"]:SetFuel(vehicle, 100)
  elseif Ryze.FuelSystem == 'ti_fuel' then
      exports["ti_fuel"]:setFuel(vehicle, 100.0)
  elseif Ryze.FuelSystem == 'x-fuel' then
      exports['x-fuel']:SetFuel(vehicle, 100.0)
  elseif Ryze.FuelSystem == 'custom' then
      -- your code for setfuel
  end
end
