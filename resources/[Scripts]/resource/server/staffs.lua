local function isStaff(src)
  if IsPlayerAceAllowed(src, "ryze.claims") then return true end

  local xP = ESX.GetPlayerFromId(src)
  if not xP then return false end
  local g = (xP.getGroup and xP.getGroup()) or xP.group
  return g == "admin" or g == "superadmin"
end

local function notify(src, msg) TriggerClientEvent('revendication:notify', src, msg) end

function resolveGroupIdByJob(jobName)
  if not jobName or jobName == "" then return nil end
  local row = MySQL.single.await('SELECT id FROM group_stats WHERE job_name = ?', { jobName })
  return row and tonumber(row.id) or nil
end

local function getOwnerInfo(territoryId)
  local row = MySQL.single.await([[
    SELECT t.controller_group_id as gid, g.label, g.job_name
    FROM territories t
    LEFT JOIN group_stats g ON g.id = t.controller_group_id
    WHERE t.id = ?
  ]], { territoryId })
  return row and row.gid and {
    id = tonumber(row.gid),
    label = row.label or ("Group #" .. tostring(row.gid)),
    job = row.job_name or "unknown"
  } or nil
end

local function freeSingleClaim(territoryId, actorSrc, reason)
  territoryId = sanitizeTerritoryId(territoryId)
  if not territoryId or not TERRITORY_WHITELIST[territoryId] then
    return false, "Territoire inconnu / non whitelisté"
  end
  if not isClaim(territoryId) then
    return false, "Ce territoire n'est pas une revendication"
  end

  local owner = getOwnerInfo(territoryId)
  local ok, err = assignTerritory(territoryId, nil, actorSrc, reason or "staff:free")
  if not ok then return false, err end

  local label = GetLabelFromId(territoryId)

  notify(actorSrc, ("✅ Revendication ~b~%s~s~ (%s) libérée."):format(territoryId, label))
  if owner then
    broadcast(("⚠️ La revendication ~b~%s~s~ (%s) a été libérée par l'administration.")
      :format(territoryId, label))
  end
  return true
end

local function giveSingleClaim(territoryId, jobName, actorSrc)
  territoryId = sanitizeTerritoryId(territoryId)
  if not territoryId or not TERRITORY_WHITELIST[territoryId] then
    return false, "Territoire inconnu / non whitelisté"
  end

  local gid = resolveGroupIdByJob(jobName)
  if not gid then return false, "Groupe/job introuvable" end

  local t = MySQL.single.await("SELECT controller_group_id FROM territories WHERE id = ?", { territoryId })
  if not t then return false, "Territoire introuvable" end
  if t.controller_group_id and t.controller_group_id ~= 0 and tonumber(t.controller_group_id) == gid then
    return false, "Ce groupe possède déjà cette revendication"
  end

  local owned = MySQL.single.await([[
    SELECT COUNT(*) AS c
    FROM territories
    WHERE controller_group_id = ? AND id IN (
      SELECT id FROM territories WHERE id = id
    )
  ]], { gid }) -- simple comptage; on filtrera avec META
  local claimCount = 0
  local rows = MySQL.query.await('SELECT id FROM territories WHERE controller_group_id = ?', { gid }) or {}
  for _, r in ipairs(rows) do
    local m = TERRITORY_META[r.id]
    if m and m.category == 'claim' then claimCount = claimCount + 1 end
  end
  if claimCount >= 1 then
    return false, ("Ce groupe possède déjà %d revendication."):format(claimCount)
  end

  local ok, err = assignTerritory(territoryId, gid, actorSrc, ('staff:give:%s'):format(jobName))
  if not ok then return false, err end

  local meta  = TERRITORY_META[territoryId]
  local label = GetLabelFromId(territoryId)

  notify(actorSrc, ("✅ Revendication ~b~%s~s~ (%s) donnée à ~y~%s~s~.")
    :format(territoryId, label, jobName))
  broadcast(("ℹ️ La revendication ~b~%s~s~ (%s) a été attribuée par l'administration.")
    :format(territoryId, label))
  return true
end

local function freeAllClaimsForGroup(jobName, actorSrc)
  local gid = resolveGroupIdByJob(jobName)
  if not gid then return false, "Groupe/job introuvable" end

  local rows = MySQL.query.await('SELECT id FROM territories WHERE controller_group_id = ?', { gid }) or {}
  local count = 0
  for _, r in ipairs(rows) do
    if isClaim(r.id) then
      local ok = assignTerritory(r.id, nil, actorSrc, ('staff:freeall:%s'):format(jobName))
      if ok then
        count = count + 1
      end
    end
  end

  notify(actorSrc, ("✅ %d revendication(s) libérée(s) pour %s."):format(count, jobName))
  if count > 0 then
    broadcast(("⚠️ Les revendications du groupe ~b~%s~s~ ont été remises en jeu par l'administration."):format(jobName))
  end
  return true, count
end

local function listClaimsTo(src)
  local rows = MySQL.query.await([[
    SELECT t.id, g.label, g.job_name
    FROM territories t
    LEFT JOIN group_stats g ON g.id = t.controller_group_id
    ORDER BY t.id ASC
  ]]) or {}

  notify(src, "📋 Revendications (claim) :")
  for _, r in ipairs(rows) do
    if TERRITORY_META[r.id] and TERRITORY_META[r.id].category == "claim" then
      local label = GetLabelFromId(r.id)
      local owner = r.label and (r.label .. " (" .. (r.job_name or "?") .. ")") or "libre"
      TriggerClientEvent('chat:addMessage', src,
        { args = { "[CLAIMS]", ("%-16s | %-14s | %s"):format(r.id, label, owner) } })
    end
  end
end

-- ========= COMMANDES =========
-- /claim.list
RegisterCommand("claim.list", function(src)
  if not isStaff(src) then return notify(src, "⛔ Accès refusé.") end
  listClaimsTo(src)
end, false)

-- /claim.free <territoryId>
RegisterCommand("claim.free", function(src, args)
  if not isStaff(src) then return notify(src, "⛔ Accès refusé.") end
  local tid = args[1]
  if not tid then return notify(src, "Usage: /claim.free <territoryId>") end
  local ok, err = freeSingleClaim(tid, src, "staff:cmd:free")
  if not ok then notify(src, "❌ " .. (err or "échec")) end
end, false)

-- /claim.give <territoryId> <jobName>
RegisterCommand("claim.give", function(src, args)
  if not isStaff(src) then return notify(src, "⛔ Accès refusé.") end
  local tid, job = args[1], args[2]
  if not tid or not job then return notify(src, "Usage: /claim.give <territoryId> <jobName>") end
  local ok, err = giveSingleClaim(tid, job, src)
  if not ok then notify(src, "❌ " .. (err or "échec")) end
end, false)

-- /claim.freeall <jobName>
RegisterCommand("claim.freeall", function(src, args)
  if not isStaff(src) then return notify(src, "⛔ Accès refusé.") end
  local job = args[1]
  if not job then return notify(src, "Usage: /claim.freeall <jobName>") end
  local ok, res = freeAllClaimsForGroup(job, src)
  if not ok then notify(src, "❌ " .. (res or "échec")) end
end, false)

-- /claim.owner <territoryId>
RegisterCommand("claim.owner", function(src, args)
  if not isStaff(src) then return notify(src, "⛔ Accès refusé.") end
  local tid = args[1]
  if not tid then return notify(src, "Usage: /claim.owner <territoryId>") end
  tid = sanitizeTerritoryId(tid)
  if not tid or not TERRITORY_WHITELIST[tid] then return notify(src, "Territoire inconnu / non whitelisté") end
  local owner = getOwnerInfo(tid)
  local label = GetLabelFromId(tid)
  if owner then
    notify(src, ("👑 %s (%s) | Proprio: %s (%s)")
      :format(tid, label, owner.label, owner.job))
  else
    notify(src, ("👑 %s (%s) | Proprio: aucun (libre)"):format(tid, label))
  end
end, false)

-- /claim.reload  (recharge le cache Territories)
RegisterCommand("claim.reload", function(src)
  if not isStaff(src) then return notify(src, "⛔ Accès refusé.") end
  loadTerritories()
  local c = 0
  for _ in pairs(Territories) do c = c + 1 end
  notify(src, ("🔁 Cache territoires rechargé (%d entrées)."):format(c))
end, false)


-- Fonction pour réinitialiser les points
function ResetAllGroupPoints()
  MySQL.update.await([[
        UPDATE group_stats
        SET drug_points = 0,
            atm_points = 0,
            burglary_points = 0,
            heist_points = 0,
            gofast_points = 0,
            munitions_points = 0,
            armes_points = 0
    ]], {})
  print("[Ryze Groups] Points de tous les groupes réinitialisés")
end

local function ClearAllClaimsInTerritories()
  local CATS = { claim = true, blanchiment = true, drug = true }

  local ids = {}
  for id, meta in pairs(TERRITORY_META or {}) do
    if meta and CATS[meta.category] and TERRITORY_WHITELIST[id] then
      ids[#ids + 1] = id
    end
  end

  if #ids == 0 then
    print("[Ryze Groups] ClearAllClaimsInTerritories: aucun id à libérer (META vide ?)")
    return 0
  end

  local qMarks = {}
  for i = 1, #ids do qMarks[i] = "?" end
  local sql = ("UPDATE territories SET controller_group_id = NULL, controller_since = NULL WHERE id IN (%s)")
      :format(table.concat(qMarks, ","))
  MySQL.update.await(sql, ids)

  for _, id in ipairs(ids) do
    if Territories[id] then
      Territories[id].controller_group_id = nil
      Territories[id].controller_since    = nil
    end
  end

  print(("[Ryze Groups] %d revendication(s) libérée(s) dans territories."):format(#ids))
  return #ids
end



Citizen.CreateThread(function()
  while true do
    Wait(1000 * 60)

    local date = os.date("*t")

    if date.day == 25 and date.hour == 0 and date.min == 0 then
      ResetAllGroupPoints()

      local freed = ClearAllClaimsInTerritories()

      local xPlayers = ESX.GetPlayers()
      for _, playerId in ipairs(xPlayers) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer then
          local job2 = xPlayer.job2
          if job2 and job2.grade_name == 'boss' then
            TriggerClientEvent('revendication:notify', playerId,
              ("~r~Les points de tous les groupes ont été réinitialisés !~n~~y~%d revendication(s) ont été libérées.")
              :format(freed))
          end
        end
      end
    end
  end
end)
