-- variables gardées dans le go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_BATEAU_ENV = PRLF_GOFAST_BATEAU_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_BATEAU_ENV

-- ParislifeRP : appel police par le système d'appels de PRLF_discordRPC
-- (notif dNotif Police / Gendarmerie, [E] pour prendre l'appel, un seul agent, point GPS)
Ryze.policeAlert = function(coords, delivery, gofastIndex)
  local src = source
  local license = GetIdentifier(src)
  local data = license and goFastData[license]
  -- uniquement pour un go fast qui vient vraiment de démarrer (pas d'appels envoyés à volonté)
  if not data or not data.time or os.time() - data.time > 60 or data.alerted then return end
  data.alerted = true

  local gf = Ryze.gofasts[data.gofastIndex or gofastIndex or 1]
  local start = GetEntityCoords(GetPlayerPed(src))
  for _, jobName in ipairs(Ryze.Cops.jobs or { "police", "gn" }) do
    PRLF_AddDispatch({
      job = jobName,
      priority = "high",
      title = gf and gf.Lang.police_alert_title or "Gofast",
      description = gf and gf.Lang.police_alert_message or "Un indic a repéré un départ de GoFast.",
      code = "10-70",
      location = { label = "Point de départ suspect", coords = start },
      time = 600,
    })
  end
end

Ryze.getPoliceCount = function()
  local count = 0
  for _, jobName in ipairs(Ryze.Cops.jobs) do
    count = count + #ESX.GetExtendedPlayers('job', jobName)
  end
  return count
end

RegisterNetEvent("ryze_gofast:policeAlert", Ryze.policeAlert)

local logo = [[
   _____                _____ _                 
  |  __ \              / ____| |                
  | |__) |   _ _______| (___ | |_ ___  _ __ ___ 
  |  _  / | | |_  / _ \\___ \| __/ _ \| '__/ _ \
  | | \ \ |_| |/ /  __/____) | || (_) | | |  __/
  |_|  \_\__, /___\___|_____/ \__\___/|_|  \___|
          __/ |                                 
         |___/                                  
]]

function custom_print(message, styles)
  local default_style = "\27[0m"  -- Style normal (réinitialisation)

  local style_codes = {
      normal = "\27[0m",      -- Style normal (réinitialisation)
      bold = "\27[1m",        -- Texte en gras
      italic = "\27[3m",      -- Texte en italique
      underline = "\27[4m",   -- Texte souligné
      highlight = "\27[7m",   -- Texte inversé (fond et texte)
      red = "\27[31m",        -- Texte en rouge
      green = "\27[32m",      -- Texte en vert
      yellow = "\27[33m",     -- Texte en jaune
      blue = "\27[34m",       -- Texte en bleu
      purple = "\27[35m",     -- Texte en violet
  }

  local styled_message = "[\27[3" .. math.random(1, 6) .. "m" .. "RyzeGofast" .. default_style .. "] - "

  for _, style in ipairs(styles) do
      local code = style_codes[style]
      if code then
          styled_message = styled_message .. code
      end
  end

  styled_message = styled_message .. message .. default_style

  print(styled_message)
end

RegisterCommand("RyzeGofast", function(source, args, rawCommand)
  if source ~= 0 then return end
  print(logo)
  custom_print("Script loaded", {"green"})
  custom_print("Commande: 'RyzeGofast list' show already do gofast", {"green"})

  if args[1] then
    if args[1] == "list" then
      for k,v in pairs(goFastData) do
        custom_print("License: "..k.." - Timer: "..SexyTime(v.time + (Ryze.cooldown.WaitTime) - os.time()), {"yellow"})
      end
    elseif args[1] == "clear" then
      if args[2] then
        local player = GetPlayer(args[2])
        if player then
          goFastData[player.identifier] = nil
        end
      else
        goFastData = {}
      end
    end
  end
end)


AddEventHandler('onResourceStart', function(resource)
  if resource == GetCurrentResourceName() then
    Wait(1000)
    print(logo)
    custom_print("Script loaded", {"green"})
    custom_print("Commande: 'RyzeGofast list' show already do gofast", {"green"})
    custom_print("Commande: 'RyzeGofast clear' delete cooldown for everyon", {"green"})
  end
end)