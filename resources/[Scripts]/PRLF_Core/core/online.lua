-- =====================================================================
--  PRLF_Core : cache léger des joueurs connectés (optimisation profiler)
--  ESX.GetExtendedPlayers() copie TOUTES les fiches joueurs d'une ressource à l'autre
--  (très coûteux avec beaucoup de monde). Ici on garde juste l'essentiel en mémoire,
--  mis à jour par les événements ESX :
--    { source, identifier, job = { name, grade_name, grade_salary, onDuty }, job2 = { name, grade_name } }
--  PRLF_Core.Online()        -> liste des joueurs (lecture seule)
--  PRLF_Core.EachXPlayer(fn, pause) -> vraie fiche ESX, 1 joueur à la fois (pour argent, getName…)
-- =====================================================================
local online = {}   -- [src] = entrée légère

local function lightJob(j)
    if type(j) ~= 'table' then return nil end
    return { name = j.name, label = j.label, grade = j.grade, grade_name = j.grade_name,
             grade_salary = j.grade_salary, onDuty = j.onDuty }
end

local function fromX(src, x)
    src = tonumber(src); if not src or type(x) ~= 'table' then return end
    local job2 = x.job2
    if not job2 and x.getJob2 then local ok, j = pcall(x.getJob2); job2 = ok and j or nil end
    online[src] = { source = src, identifier = x.identifier, job = lightJob(x.job), job2 = lightJob(job2) }
end

AddEventHandler('esx:playerLoaded', function(src, x) fromX(src, x) end)
AddEventHandler('esx:setJob', function(src, job)
    local e = online[tonumber(src) or -1]; if e then e.job = lightJob(job) end
end)
AddEventHandler('esx:setJob2', function(src, job2)
    local e = online[tonumber(src) or -1]; if e then e.job2 = lightJob(job2) end
end)
AddEventHandler('esx:playerLogout', function(src) online[tonumber(src) or -1] = nil end)
AddEventHandler('playerDropped', function() online[source] = nil end)

-- démarrage / restart : 1 joueur par frame
CreateThread(function()
    Wait(2000)
    for _, pid in ipairs(GetPlayers()) do
        local id = tonumber(pid)
        if not online[id] then fromX(id, ESX.GetPlayerFromId(id)) end
        Wait(0)
    end
end)

-- le joueur (identifiant ESX) est-il connecté ? (sans appel à ESX)
function PRLF_Core.IsOnline(identifier)
    if not identifier then return false end
    for _, e in pairs(online) do if e.identifier == identifier then return true end end
    return false
end

function PRLF_Core.Online()
    local list = {}
    for _, e in pairs(online) do list[#list + 1] = e end
    return list
end

-- vraie fiche ESX, un joueur à la fois avec une pause entre chaque (pas de pic)
function PRLF_Core.EachXPlayer(fn, pause)
    for _, pid in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(pid))
        if x then pcall(fn, x) end
        Wait(pause or 0)
    end
end
