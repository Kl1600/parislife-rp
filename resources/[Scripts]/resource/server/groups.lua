function InitGroups()
  local jobs = MySQL.query.await("SELECT name, label FROM "..Config.TableJobs) or {}
  for _, job in ipairs(jobs) do
    if job.name ~= "unemployed" and job.name ~= "unemployed2" then
      MySQL.insert.await([[
        INSERT IGNORE INTO group_stats (job_name, label, leader_name, drug_points, atm_points, burglary_points, heist_points, gofast_points, munitions_points, armes_points)
        VALUES (?, ?, 'Unknown', 0, 0, 0, 0, 0, 0, 0)
      ]], { job.name, job.label })

      RefreshLeader(job.name)
    end
  end

  print("[Ryze Groups] Stats initialisées pour " .. tostring(#jobs) .. " ".. Config.TableJobs .. "s.")
end

function RefreshLeader(jobName)
  local existing = MySQL.single.await('SELECT id, leader_name FROM group_stats WHERE job_name = ?', { jobName })
  local groupId   = existing and existing.id or nil
  local oldLeader = (existing and existing.leader_name) or "Unknown"
    
  local JOB_COLUMN = Config.SelectedJob or "job2"
  local GRADE_COLUMN = Config.TableJobsGrade or "grade2"

  JOB_COLUMN   = JOB_COLUMN:gsub("[^%w_]", "")
  GRADE_COLUMN = GRADE_COLUMN:gsub("[^%w_]", "")

  -- Requête dynamique
  local sql = ([[
    SELECT firstname, lastname
    FROM users
    WHERE %s = ?
    ORDER BY %s DESC
    LIMIT 1
  ]]):format(JOB_COLUMN, GRADE_COLUMN)

  local user = MySQL.single.await(sql, { jobName })


  local newLeader = "Unknown"
  if user then
    newLeader = ((user.firstname or "") .. " " .. (user.lastname or "")):gsub("^%s+", ""):gsub("%s+$", "")
    if newLeader == "" then newLeader = "Unknown" end
  end

  MySQL.update.await("UPDATE group_stats SET leader_name = ? WHERE job_name = ?", { newLeader, jobName })
  print(("[Ryze Groups] Leader du job %s mis à jour → %s (ancien: %s)"):format(jobName, newLeader, oldLeader))
end

-- ========= BUILD GROUPS (pour UI/NUI) =========
function BuildGroups(cb)
  -- Nombre de membres par job (tous les joueurs, en ligne ou non)
  local memberCounts = {}
  local memberRows = MySQL.query.await('SELECT job2 AS job_name, COUNT(*) AS cnt FROM users GROUP BY job2') or {}
  for _, r in ipairs(memberRows) do
    memberCounts[r.job_name] = tonumber(r.cnt) or 0
  end

  MySQL.query([[
    SELECT
      g.id,
      g.job_name,
      g.label,
      g.leader_name,
      COALESCE(g.drug_points, 0)     AS drug_points,
      COALESCE(g.atm_points, 0)      AS atm_points,
      COALESCE(g.burglary_points, 0) AS burglary_points,
      COALESCE(g.gofast_points, 0)    AS gofast_points,
      COALESCE(g.heist_points, 0)    AS heist_points,
      (
        COALESCE(g.drug_points, 0)
      + COALESCE(g.atm_points, 0)
      + COALESCE(g.burglary_points, 0)
      + COALESCE(g.gofast_points, 0)
      + COALESCE(g.heist_points, 0)
      ) AS totalScore,
      GROUP_CONCAT(DISTINCT t.id ORDER BY t.id SEPARATOR ',') AS territory_ids
    FROM group_stats g
    LEFT JOIN territories t
      ON t.controller_group_id = g.id
    GROUP BY
      g.id, g.job_name, g.label, g.leader_name,
      g.drug_points, g.atm_points, g.burglary_points, g.heist_points, g.gofast_points
    ORDER BY totalScore DESC, g.label ASC
  ]], {}, function(results)
    local groups = {}
    for i, g in ipairs(results or {}) do
      local territories = {}
      if g.territory_ids and #g.territory_ids > 0 then
        for tid in string.gmatch(g.territory_ids, "([^,]+)") do
          territories[#territories+1] = tid
        end
      end

      groups[#groups+1] = {
        id          = g.id,
        name        = g.label,
        rank        = i,
        totalScore  = tonumber(g.totalScore) or 0,
        activities = {
          drug     = tonumber(g.drug_points)     or 0,
          atm      = tonumber(g.atm_points)      or 0,
          burglary = tonumber(g.burglary_points) or 0,
          gofast   = tonumber(g.gofast_points)   or 0,
          heist    = tonumber(g.heist_points)    or 0,
        },
        leader      = g.leader_name or "Unknown",
        memberCount = memberCounts[g.job_name] or 0,
        territories = territories
      }
    end

    cb(groups)
  end)
end

-- ========= OUTIL: groupId du joueur (boss job) =========
function getPlayerGroupId(src)
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer or not xPlayer[Config.SelectedJob] or xPlayer[Config.SelectedJob].grade_name ~= "boss" then
    return nil
  end
  local row = MySQL.single.await('SELECT id FROM group_stats WHERE job_name = ?', { xPlayer[Config.SelectedJob].name })
  return row and tonumber(row.id) or nil
end

-- ========= EVENTS NUI =========
RegisterNetEvent("groups:requestAll", function()
  local src = source
  BuildGroups(function(data)
    TriggerClientEvent("groups:receiveAll", src, data, getPlayerGroupId(src))
  end)
end)

-- ========= INFOS DU JOUEUR (nom RP + job2 + grade) =========
RegisterNetEvent("player:requestInfo", function()
  local src = source
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then return end

  local row = MySQL.single.await('SELECT firstname, lastname FROM users WHERE identifier = ?', { xPlayer.identifier })

  local job2 = xPlayer[Config.SelectedJob] or {}

  TriggerClientEvent("player:receiveInfo", src, {
    firstname  = (row and row.firstname) or "Inconnu",
    lastname   = (row and row.lastname) or "",
    jobLabel   = job2.label or job2.name or "Sans emploi",
    gradeLabel = job2.grade_label or job2.grade_name or "",
  })
end)

-- ========= COOLDOWNS DES REVENDICATIONS (systeme de combat) =========
-- Expose territory_cooldowns (géré par le système de combat dans
-- newRenvendication.lua) pour affichage dans le NUI.
RegisterNetEvent("territories:requestCooldowns", function()
  local src = source
  local rows = MySQL.query.await('SELECT point_id, cooldown_until FROM territory_cooldowns') or {}
  local cooldowns = {}
  for _, r in ipairs(rows) do
    cooldowns[r.point_id] = tonumber(r.cooldown_until)
  end
  TriggerClientEvent("territories:receiveCooldowns", src, cooldowns)
end)
