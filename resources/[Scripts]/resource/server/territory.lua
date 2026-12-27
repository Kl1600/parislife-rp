TERRITORY_WHITELIST = {
  coke_drugs         = true,
  meth_drugs         = true,
  weed_drugs         = true,
  crack_drugs        = true,
  bank_atm           = true, -- revendication ATM
  rich_district      = true,
  gofast             = true, -- revendication gofast (change l'ID si besoin)
  ammo_pistolet      = true, -- revendication munitions pistolet
  ammo_lourdes       = true, -- revendication munitions lourdes
  rev_pistolet       = true, -- revendication armes pistolet
  rev_sns            = true, -- revendication armes SNS
  rev_c4             = true, -- revendication armes C4
}

TERRITORY_META = {
  coke_drugs         = { category = 'drug', label = "Coke" },
  meth_drugs         = { category = 'drug', label = "Méth" },
  weed_drugs         = { category = 'drug', label = "Weed" },
  crack_drugs        = { category = 'drug', label = "Crack" },

  bank_atm           = { category = 'claim', subtype = 'atm', label = "ATM" },
  rich_district      = { category = 'claim', subtype = 'lockpick', label = "Cambriolage" },

  gofast             = { category = 'claim', subtype = 'gofast', label = "GoFast" },


  ammo_pistolet      = { category = 'munitions', subtype = 'pistolet', label = "Munitions Pistolet" },
  ammo_lourdes       = { category = 'munitions', subtype = 'lourdes', label = "Munitions Lourdes" },

  rev_pistolet       = { category = 'armes', subtype = 'pistolet', label = "Revendication Pistolet" },
  rev_sns            = { category = 'armes', subtype = 'sns',      label = "Revendication SNS" },
  rev_c4             = { category = 'armes', subtype = 'c4',       label = "Revendication C4" },
}

local DRUG_TRANSFER_COOLDOWN_DAYS = 7
local SECS_PER_DAY = 24 * 60 * 60

local function humanizeDuration(seconds)
  if not seconds or seconds <= 0 then return "0s" end
  local d = math.floor(seconds / SECS_PER_DAY); seconds = seconds % SECS_PER_DAY
  local h = math.floor(seconds / 3600); seconds = seconds % 3600
  local m = math.floor(seconds / 60)
  if d > 0 then
    return (("%d jour(s) %dh"):format(d, h))
  elseif h > 0 then
    return (("%d heure(s) %dm"):format(h, m))
  else
    return (("%dm"):format(m))
  end
end

local function getDrugTransferCooldownRemaining(territoryId)
  local row = MySQL.single.await([[
    SELECT
      CASE WHEN controller_since IS NULL THEN NULL
           ELSE TIMESTAMPDIFF(SECOND, controller_since, NOW())
      END AS elapsed
    FROM territories
    WHERE id = ?
  ]], { territoryId })
  if not row or row.elapsed == nil then return 0 end
  local elapsed   = tonumber(row.elapsed) or 0
  local required  = DRUG_TRANSFER_COOLDOWN_DAYS * SECS_PER_DAY
  local remaining = required - elapsed
  return remaining > 0 and remaining or 0
end

function GetLabelFromId(territoryId)
  local meta = TERRITORY_META[territoryId]
  return meta and meta.label or "Inconnu"
end

Territories = {}

-- ========= OUTILS =========
function sanitizeTerritoryId(id)
  if type(id) ~= 'string' then return nil end
  id = id:gsub("\194\160", " "):gsub("[%z\1-\31\127]", "")
  id = id:match("^%s*(.-)%s*$")
  return id ~= "" and id or nil
end

function isClaim(territoryId)
  local meta = TERRITORY_META[territoryId]
  return meta ~= nil and meta.category == 'claim'
end

local function resolvePointsForTerritory(territoryId, meta)
  local cfg = Config.TerritoryPoints[territoryId]
  if cfg and cfg.activity and tonumber(cfg.points) and cfg.points > 0 then
    return cfg.activity, tonumber(cfg.points)
  end

  -- 3) rien trouvé
  return nil, nil
end

-- ========= CHARGEMENT DES TERRITOIRES =========
function loadTerritories()
  local rows = MySQL.query.await('SELECT id, name, type, controller_group_id, controller_since FROM territories')
  Territories = {}
  for _, r in ipairs(rows or {}) do
    Territories[r.id] = {
      id = r.id,
      name = r.name,
      type = r.type,
      controller_group_id = r.controller_group_id,
      controller_since = r.controller_since,
    }
  end
end

-- ========= ASSIGNATION =========
-- Notifie tous les joueurs ayant un job2 valide (hors blacklist) qu'une
-- revendication vient de se libérer.
local function NotifyJob2PlayersTerritoryFree(territoryId)
  local label = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or territoryId
  local msg = ("🔔 La revendication ~b~%s~s~ est maintenant libre !"):format(label)

  for _, pid in ipairs(ESX.GetPlayers()) do
    local p = ESX.GetPlayerFromId(pid)
    local job2 = p and p[Config.SelectedJob]
    if job2 then
      local blacklisted = false
      for _, v in pairs(Config.BlacklistJob2 or {}) do
        if job2.name == v then blacklisted = true break end
      end
      if not blacklisted then
        TriggerClientEvent('revendication:notify', pid, msg)
      end
    end
  end
end

function assignTerritory(territoryId, newGroupId, source, reason)
  if not TERRITORY_WHITELIST[territoryId] then
    return false, 'territoryId invalide'
  end

  local row = MySQL.single.await('SELECT controller_group_id FROM territories WHERE id = ?', { territoryId })
  if not row then return false, 'territoire introuvable' end

  local wasControlled = row.controller_group_id and tonumber(row.controller_group_id) ~= 0

  if newGroupId then
    MySQL.update.await([[
      UPDATE territories
      SET controller_group_id = ?, controller_since = CURRENT_TIMESTAMP
      WHERE id = ?
    ]], { newGroupId, territoryId })

    -- Période de protection : uniquement quand on prend une zone qui était
    -- déjà contrôlée par un autre groupe (victoire en combat). Une première
    -- prise sur une zone libre n'arme aucun cooldown.
    if wasControlled then
      local pointCooldown = (Config.PointCooldowns and Config.PointCooldowns[territoryId])
        or (Config.Rev and Config.Rev.PointCooldownSec)
        or 86400
      MySQL.insert.await([[
        INSERT INTO territory_cooldowns (point_id, cooldown_until)
        VALUES (?, ?)
        ON DUPLICATE KEY UPDATE cooldown_until = VALUES(cooldown_until)
      ]], { territoryId, os.time() + pointCooldown })
    end
  else
    MySQL.update.await([[
      UPDATE territories
      SET controller_group_id = NULL, controller_since = NULL
      WHERE id = ?
    ]], { territoryId })

    -- On ne notifie que si la zone était réellement contrôlée avant
    -- (évite de spammer pour une zone déjà libre).
    if wasControlled then
      NotifyJob2PlayersTerritoryFree(territoryId)
    end
  end

  if Territories[territoryId] then
    Territories[territoryId].controller_group_id = newGroupId
    Territories[territoryId].controller_since    = newGroupId and os.date('%Y-%m-%d %H:%M:%S') or nil
  end

  return true, 'OK'
end

local function callAddPoints(jobName, activity, points, reason)
  -- locale
  if type(AddPoints) == "function" then
    AddPoints(jobName, activity, points, reason)
    return true
  end
  -- export
  if Config.AddPointsExportResource then
    local ok, err = pcall(function()
      exports[Config.AddPointsExportResource]:AddPoints(jobName, activity, points, reason)
    end)
    if ok then return true end
    print(("[territories] AddPoints export error: %s"):format(err or "unknown"))
  end
  print("[territories] ⚠️ AddPoints indisponible (ni locale ni export).")
  return false
end

RegisterNetEvent("territories:tryAssign", function(data)
  local src = source

  if type(data) == "string" then
    local ok, parsed = pcall(json.decode, data)
    if ok and type(parsed) == "table" then
      data = parsed
    else
      return TriggerClientEvent('revendication:notify', src, "Paramètres invalides (json)")
    end
  end
  if type(data) ~= "table" then
    return TriggerClientEvent('revendication:notify', src, "Paramètres invalides")
  end

  local territoryId = data.territoryId or data.id
  if type(territoryId) ~= "string" then
    return TriggerClientEvent('revendication:notify', src, "Territoire manquant")
  end
  territoryId = sanitizeTerritoryId(territoryId)

  if not territoryId or not TERRITORY_WHITELIST[territoryId] then
    return TriggerClientEvent('revendication:notify', src, "Territoire inconnu / non whitelisté")
  end
  local meta = TERRITORY_META[territoryId]
  if not meta then
    return TriggerClientEvent('revendication:notify', src, "Territoire non configuré (META)")
  end

  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer or not xPlayer[Config.SelectedJob] then
    return TriggerClientEvent('revendication:notify', src, "Profil ESX introuvable (job)")
  end
  if xPlayer[Config.SelectedJob].grade_name ~= "boss" then
    return TriggerClientEvent('revendication:notify', src, "Erreur : tu n'es pas le boss de ton groupe (job).")
  end

  local jobName = xPlayer[Config.SelectedJob].name
  local gs = MySQL.single.await('SELECT id FROM group_stats WHERE job_name = ?', { jobName })
  if not gs or not gs.id then
    return TriggerClientEvent('revendication:notify', src, "Groupe introuvable (group_stats)")
  end
  local groupId = tonumber(gs.id)

  local t = MySQL.single.await("SELECT controller_group_id FROM territories WHERE id = ?", { territoryId })
  if not t then return TriggerClientEvent('revendication:notify', src, "Territoire inconnu") end
  if t.controller_group_id and t.controller_group_id ~= 0 then
    return TriggerClientEvent('revendication:notify', src, "Ce territoire est déjà contrôlé.")
  end

  local owned = MySQL.query.await('SELECT id FROM territories WHERE controller_group_id = ?', { groupId }) or {}
  local drugCount, claimCount, blanchCount, munitionsCount, armesCount = 0, 0, 0, 0, 0
  for _, r in ipairs(owned) do
    local m = TERRITORY_META[r.id]
    if m then
      if m.category == 'drug' then drugCount = drugCount + 1 end
      if m.category == 'claim' then claimCount = claimCount + 1 end
      if m.category == 'blanchiment' then blanchCount = blanchCount + 1 end
      if m.category == 'munitions' then munitionsCount = munitionsCount + 1 end
      if m.category == 'armes' then armesCount = armesCount + 1 end
    end
  end

  if meta.category == 'drug' and drugCount >= 1 then
    return TriggerClientEvent('revendication:notify', src,
      ("🚫 Ton groupe possède déjà %d drogue. Maximum 1."):format(drugCount))
  end
  if meta.category == 'claim' and claimCount >= 1 then
    return TriggerClientEvent('revendication:notify', src,
      ("🚫 Ton groupe possède déjà %d revendication (ATM/Lockpick). Maximum 1."):format(claimCount))
  end
  if meta.category == 'blanchiment' and blanchCount >= 1 then
    return TriggerClientEvent('revendication:notify', src,
      ("🚫 Ton groupe possède déjà %d blanchiment. Maximum 1."):format(blanchCount))
  end
  if meta.category == 'munitions' and munitionsCount >= 1 then
    return TriggerClientEvent('revendication:notify', src,
      ("🚫 Ton groupe possède déjà %d munitions. Maximum 1."):format(munitionsCount))
  end
  if meta.category == 'armes' and armesCount >= 1 then
    return TriggerClientEvent('revendication:notify', src,
      ("🚫 Ton groupe possède déjà %d arme(s). Maximum 1."):format(armesCount))
  end

  local okAssign, msg = assignTerritory(territoryId, groupId, src, ('attrib:%s'):format(jobName))
  if not okAssign then
    return TriggerClientEvent('revendication:notify', src, ("Échec : %s"):format(msg or 'inconnu'))
  end

  -- Log
  MySQL.insert.await([[
    INSERT INTO territory_logs (territory_id, action, group_id, details)
    VALUES (?, 'CLAIM', ?, ?)
  ]], {
    territoryId,
    groupId,

    ("Attribué par %s (%s) [%s%s]"):format(
      GetPlayerName(src) or 'n/a',
      jobName,
      meta.category or 'n/a',
      (meta.category == "claim" and meta.subtype) and ("/" .. meta.subtype) or ""
    )
  })

  local activity, points = resolvePointsForTerritory(territoryId, meta)
  if activity and points and points > 0 then
    local reason = ("%s:%s%s"):format(
      meta.category,
      territoryId,
      meta.subtype and ("(" .. meta.subtype .. ")") or ""
    )
    callAddPoints(jobName, activity, points, reason)
  else
    print(("[territories] Aucun barème configuré pour %s (cat=%s, subtype=%s)")
      :format(territoryId, tostring(meta.category), tostring(meta.subtype)))
  end

  local label = GetLabelFromId(territoryId)
  TriggerClientEvent('revendication:notify', src, ("Tu as pris la revendication: %s"):format(label))
end)

-- ========= EVENT: transfert =========
RegisterNetEvent("territories:transfer:request", function(data)
  local src = source
  local territoryId = data and data.territoryId
  local target = data and tonumber(data.target)
  if not territoryId or not target then return end
  if not GetPlayerName(target) then
    return TriggerClientEvent('revendication:notify', src, "Joueur cible invalide")
  end

  local row = MySQL.single.await('SELECT controller_group_id FROM territories WHERE id = ?', { territoryId })
  if not row then return TriggerClientEvent('revendication:notify', src, "Territoire inconnu") end

  if type(getPlayerGroupId) ~= "function" then
    print("^1[territories] ERREUR: getPlayerGroupId manquant (groups.lua)^7")
    return
  end

  local myGid = getPlayerGroupId(src)
  if not myGid or tonumber(row.controller_group_id) ~= myGid then
    return TriggerClientEvent('revendication:notify', src, "Tu n'es pas le propriétaire de ce territoire")
  end

  local targetGid = getPlayerGroupId(target)
  if not targetGid then
    return TriggerClientEvent('revendication:notify', src, "Le joueur cible n'a pas de groupe valide")
  end

  local meta = TERRITORY_META[territoryId]
  if not meta then
    return TriggerClientEvent('revendication:notify', src, "Territoire non configuré (META)")
  end

  local remaining = getDrugTransferCooldownRemaining(territoryId)
  if remaining > 0 then
    local txt = humanizeDuration(remaining)
    return TriggerClientEvent('revendication:notify', src,
      ("⏳ Tu ne peut pas donner cette revendication avant %s."):format(txt))
  end

  local now = os.date('%Y-%m-%d %H:%M:%S')
  MySQL.update.await('UPDATE territories SET controller_group_id = ?, controller_since = ? WHERE id = ?', {
    targetGid, now, territoryId
  })


  MySQL.insert.await([[
    INSERT INTO territory_logs (territory_id, action, from_group_id, to_group_id, details)
    VALUES (?, 'TRANSFER', ?, ?, ?)
  ]], { territoryId, myGid, targetGid, ('transfert %s → %s'):format(GetPlayerName(src), GetPlayerName(target)) })

  local xTarget = ESX.GetPlayerFromId(target)
  if xTarget then
    local label = GetLabelFromId(territoryId)
    TriggerClientEvent('revendication:notify', src, "✅ Territoire donné à " .. xTarget.getName())
    TriggerClientEvent('revendication:notify', target, "🎉 On t’a donné le territoire " .. label)
  end
end)


local function releaseGroupClaimsAndPoints(groupId, reason)
  if not tonumber(groupId) then return false, "groupId invalide" end

  local freedRows = MySQL.query.await(
    'SELECT id FROM territories WHERE controller_group_id = ?', { groupId }
  ) or {}

  MySQL.update.await([[
    UPDATE territories
    SET controller_group_id = NULL, controller_since = NULL
    WHERE controller_group_id = ?
  ]], { groupId })

  for _, r in ipairs(freedRows) do
    NotifyJob2PlayersTerritoryFree(r.id)
  end

  for id, t in pairs(Territories or {}) do
    if t.controller_group_id == groupId then
      t.controller_group_id = nil
      t.controller_since    = nil
    end
  end

  if Config.ResetPointsOnLeadChange then
    local sets = {}
    local args = {}
    for _, col in pairs(Config.PointColumns) do
      sets[#sets + 1] = ("%s = 0"):format(col)
    end
    if #sets > 0 then
      local sql = ("UPDATE group_stats SET %s WHERE id = ?"):format(table.concat(sets, ", "))
      args[#args + 1] = groupId
      MySQL.update.await(sql, args)
    end
  end

  print(("[territories] Groupe %s libéré + points reset (%s)")
    :format(groupId, reason or "lead changed"))
  return true
end

function CleanupOrphanGroups()
  local JOBS_TABLE = Config.TableJobs or 'jobs2'
  JOBS_TABLE = tostring(JOBS_TABLE):gsub("[^%w_]", "")
  local jobsTblRef = ("`%s`"):format(JOBS_TABLE)

  local missingJobs = MySQL.query.await(([[
    SELECT g.id, g.job_name
    FROM group_stats g
    LEFT JOIN %s j ON j.name = g.job_name
    WHERE j.name IS NULL
  ]]):format(jobsTblRef)) or {}

  if #missingJobs == 0 then
    print(("[territories] Cleanup: aucun groupe orphelin (table jobs: %s ok)."):format(JOBS_TABLE))
    return
  end

  for _, row in ipairs(missingJobs) do
    local gid = tonumber(row.id)
    releaseGroupClaimsAndPoints(gid, ("job supprimé (table jobs '%s' manquante): %s"):format(JOBS_TABLE, row.job_name))
  end

  MySQL.update.await(([[
    DELETE g FROM group_stats g
    LEFT JOIN %s j ON j.name = g.job_name
    WHERE j.name IS NULL
  ]]):format(jobsTblRef))

  print(("[territories] Cleanup: supprimé %d groupe(s) orphelin(s) (job inexistant dans '%s') et libéré leurs revendications.")
    :format(#missingJobs, JOBS_TABLE))
end


AddEventHandler("onResourceStart", function(res)
  if res ~= GetCurrentResourceName() then return end
  loadTerritories()
  for id in pairs(TERRITORY_WHITELIST) do
    if not Territories[id] then
      local row = MySQL.single.await('SELECT id FROM territories WHERE id = ?', { id })
      if not row then
        MySQL.insert.await('INSERT IGNORE INTO territories (id, name, type) VALUES (?, ?, ?)', { id, id, 'drug' })
      end
    end
  end
  loadTerritories()
  local c = 0
  for _ in pairs(Territories) do c = c + 1 end


  print(('[territories] %d territoires chargés'):format(c))
end)


RegisterNetEvent("ryze:testChangement")
AddEventHandler('ryze:testChangement', function(a, b, c)
  local source = source
  local xPlayer = ESX.GetPlayerFromId(source)
  if not xPlayer then return end

  local newJob, oldJob = nil, nil
  if type(a) == "table" and (type(b) == "table" or b == nil) and c == nil then
    newJob = a
    oldJob = b
  elseif type(a) == "number" and type(b) == "table" then
    newJob = b
    oldJob = type(c) == "table" and c or nil
  end

  if not oldJob or not oldJob.name then
    return
  end

  local wasBoss = (oldJob.grade_name == "boss")

  if not wasBoss then
    return
  end

  local oldJobName = oldJob.name
  if not oldJobName or oldJobName == "" then return end

  local gs = MySQL.single.await('SELECT id FROM group_stats WHERE job_name = ?', { oldJobName })
  if not gs or not gs.id then return end
  local groupId = tonumber(gs.id)

  releaseGroupClaimsAndPoints(groupId, ("lead:%s -> job2 change"):format(oldJobName))
  TriggerClientEvent('revendication:notify', source, "Tu as perdu tout tes revendications/points")

  for _, playerId in ipairs(ESX.GetPlayers()) do
    local p = ESX.GetPlayerFromId(playerId)
    if p and p[Config.SelectedJob] and p[Config.SelectedJob].grade_name == "boss" then
      TriggerClientEvent('revendication:notify', playerId,
        "Le groupe " ..
        oldJob.label ..
        " a lâché plusieurs revendications.\nC'est le moment de les récupérer ! Premier arrivé, premier servi.")
    end
  end
end)
