function AddPoints(jobName, activity, points, reason)
  local scriptName = GetInvokingResource() or "unknown"


  if Config.PointsCollect[points] then
    points = Config.PointsCollect[points]
  end

  local colMap = {
    drug = "drug_points",
    atm = "atm_points",
    burglary = "burglary_points",
    heist = "heist_points",
    gofast = "gofast_points",
    munitions = "munitions_points",
    armes = "armes_points"
  }
  local column = colMap[activity]
  if not column then
    return
  end

  local group = MySQL.single.await("SELECT id FROM group_stats WHERE job_name = ?", { jobName })
  if not group then
    return
  end

  local groupId = group.id
  MySQL.update.await(("UPDATE group_stats SET %s = %s + ? WHERE id = ?"):format(column, column), { points, groupId })
end

exports("AddPoints", AddPoints)


function CanPlayerLaunder(playerId)
  local xPlayer = ESX.GetPlayerFromId(playerId)
  if not xPlayer then return false end

  local territory = MySQL.single.await([[
        SELECT t.*, g.job_name
        FROM territories t
        LEFT JOIN group_stats g ON g.id = t.controller_group_id
        WHERE t.id = ?
    ]], { "points_blanchiment" })

  if not territory or not territory.controller_group_id then
    return false
  end

  return xPlayer.job2 and xPlayer.job2.name == territory.job_name
end

-- Pour le blackmarket
function GetClaimsByJobName(jobName)
  local rows = MySQL.query.await([[
    SELECT g.id AS group_id, g.job_name, t.id AS territory_id, t.name, t.type, t.controller_since
    FROM territories t
    JOIN group_stats g ON g.id = t.controller_group_id
    WHERE g.job_name = ?
    ORDER BY t.type, t.name
  ]], { jobName })

  local out = { job_name = jobName, claims = {} }
  for _, r in ipairs(rows or {}) do
    out.group_id = r.group_id
    table.insert(out.claims, {
      territory_id = r.territory_id,
      name         = r.name,
      type         = r.type,
      since        = r.controller_since
    })
  end
  return out
end

exports("GetClaimsByJobName", GetClaimsByJobName)
exports("CanPlayerLaunder", CanPlayerLaunder)
