local staffStats = {}

local function ensureStatsTable()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS wolfadmin_staff_stats (
            identifier VARCHAR(60) PRIMARY KEY,
            staff_name VARCHAR(100) DEFAULT '',
            reports_taken INT DEFAULT 0,
            jails_given INT DEFAULT 0,
            kicks_given INT DEFAULT 0,
            warns_given INT DEFAULT 0,
            bans_given INT DEFAULT 0,
            last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]], {})
end

MySQL.ready(function()
    ensureStatsTable()
    
    Citizen.CreateThread(function()
        local lastResetMonth = -1
        
        while true do
            local dateData = os.date("*t")
            local currentDay = dateData.day
            local currentMonth = dateData.month
            
            if currentDay == 25 and lastResetMonth ~= currentMonth then
                MySQL.Async.execute('TRUNCATE TABLE wolfadmin_staff_stats', {}, function()
                    print('^2[WolfAdmin] ^0Le classement staff a ete reinitialise automatiquement (Nous sommes le 25).')
                    lastResetMonth = currentMonth
                end)
            end
            
            Wait(3600000)
        end
    end)
end)

function StaffStats_Increment(src, statName, targetName, detail)
    if not src then return end
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local identifier = xPlayer.identifier
    if not identifier then return end
    local staffName = GetPlayerName(src) or "Inconnu"

    -- ParislifeRP : dashboard staff (historique jour par jour)
    if StaffDash_Log then StaffDash_Log(src, statName, targetName, detail) end

    MySQL.Async.execute(
        "INSERT INTO wolfadmin_staff_stats (identifier, staff_name, " .. statName .. ") VALUES (?, ?, 1) "
        .. "ON DUPLICATE KEY UPDATE " .. statName .. " = " .. statName .. " + 1, staff_name = ?",
        { identifier, staffName, staffName }
    )
end

ESX.RegisterServerCallback('WolfAdmin:staff:getStats', function(src, cb)
    if not staffOnline[src] and not isStaff(src) then
        return cb({})
    end

    MySQL.Async.fetchAll(
        [[
            SELECT s.*, r.avg_stars, COALESCE(r.total_ratings, 0) AS total_ratings
            FROM wolfadmin_staff_stats s
            LEFT JOIN (
                SELECT staff_identifier, ROUND(AVG(stars), 1) AS avg_stars, COUNT(*) AS total_ratings
                FROM wolfadmin_staff_ratings
                GROUP BY staff_identifier
            ) r ON r.staff_identifier = s.identifier
            ORDER BY s.reports_taken DESC, s.jails_given DESC
        ]],
        {},
        function(rows)
            cb(rows or {})
        end
    )
end)
