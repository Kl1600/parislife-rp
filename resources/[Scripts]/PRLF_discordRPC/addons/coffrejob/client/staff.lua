-- =====================================================================
--  ParislifeRP : /coffres (staff) - créer, lister, déplacer, supprimer
--  les coffres d'entreprise. La partie serveur est dans server/main.lua.
-- =====================================================================

local function notify(msg)
    ESX.ShowNotification(msg)
end

local function result(ok, err, okMsg)
    if ok then notify(okMsg) else notify('~r~' .. tostring(err or 'Erreur')) end
end

local openMain

local function gradeLabel(job, grade)
    if job then
        for _, g in ipairs(job.grades or {}) do
            if tonumber(g.grade) == tonumber(grade) then return g.label end
        end
    end
    return 'grade ' .. tostring(grade)
end

local function createFor(job)
    local gradeOptions = {}
    for _, g in ipairs(job.grades or {}) do
        gradeOptions[#gradeOptions + 1] = { value = tostring(g.grade), label = ('%s - %s'):format(g.grade, g.label) }
    end
    if #gradeOptions == 0 then
        gradeOptions[1] = { value = '0', label = '0 - tous les employés' }
    end

    local input = lib.inputDialog('Nouveau coffre - ' .. job.label, {
        { type = 'input', label = 'Nom du coffre', placeholder = 'Ex : Coffre CHU', required = true, min = 2, max = 40 },
        { type = 'select', label = 'Grade minimum pour y accéder', options = gradeOptions, required = true, default = gradeOptions[1].value },
    })
    if not input then return end

    local ok, err = lib.callback.await('prlf_coffres:create', false, job.name, input[1], tonumber(input[2]) or 0)
    result(ok, err, ('Coffre ~b~%s~s~ créé ici pour ~b~%s~s~.'):format(input[1], job.label))
end

local function chooseJob(data)
    local options = {}
    for _, job in ipairs(data.jobs) do
        if job.name ~= 'unemployed' then
            options[#options + 1] = {
                title = job.label,
                description = job.name,
                onSelect = function() createFor(job) end,
            }
        end
    end
    lib.registerContext({ id = 'prlf_coffres_jobs', title = 'Choisir l\'entreprise', menu = 'prlf_coffres_main', options = options })
    lib.showContext('prlf_coffres_jobs')
end

local function manageCoffre(coffre, job)
    lib.registerContext({
        id = 'prlf_coffres_one',
        title = coffre.label,
        menu = 'prlf_coffres_list',
        options = {
            {
                title = 'Me téléporter au coffre',
                icon = 'location-dot',
                onSelect = function()
                    SetEntityCoords(PlayerPedId(), coffre.x + 0.0, coffre.y + 0.0, coffre.z + 0.0, false, false, false, false)
                end,
            },
            {
                title = 'Déplacer le coffre ici',
                description = 'Le coffre est remis à ta position actuelle',
                icon = 'arrows-up-down-left-right',
                onSelect = function()
                    local ok, err = lib.callback.await('prlf_coffres:move', false, coffre.id)
                    result(ok, err, ('Coffre ~b~%s~s~ déplacé ici.'):format(coffre.label))
                end,
            },
            {
                title = 'Supprimer le coffre',
                description = 'Le point disparaît. Le contenu n\'est pas effacé.',
                icon = 'trash',
                iconColor = 'red',
                onSelect = function()
                    local confirm = lib.alertDialog({
                        header = 'Supprimer le coffre ?',
                        content = ('Supprimer **%s** (%s) ?'):format(coffre.label, job and job.label or coffre.job),
                        centered = true,
                        cancel = true,
                    })
                    if confirm ~= 'confirm' then return end
                    local ok, err = lib.callback.await('prlf_coffres:delete', false, coffre.id)
                    result(ok, err, ('Coffre ~b~%s~s~ supprimé.'):format(coffre.label))
                end,
            },
        },
    })
    lib.showContext('prlf_coffres_one')
end

local function openList(data, jobsByName, onlyJob)
    local options = {}
    for _, coffre in ipairs(data.coffres) do
        if onlyJob and coffre.job ~= onlyJob then goto continue end
        local job = jobsByName[coffre.job]
        options[#options + 1] = {
            title = coffre.label,
            description = ('%s - accès : %s'):format(job and job.label or coffre.job, coffre.access or '-'),
            icon = 'box-archive',
            onSelect = function() manageCoffre(coffre, job) end,
        }
        ::continue::
    end
    if #options == 0 then
        options[1] = { title = 'Aucun coffre créé pour le moment', disabled = true }
    end
    local title = 'Liste des coffres'
    if onlyJob then title = title .. ' - ' .. (jobsByName[onlyJob] and jobsByName[onlyJob].label or onlyJob) end
    lib.registerContext({ id = 'prlf_coffres_list', title = title, menu = not onlyJob and 'prlf_coffres_main' or nil, options = options })
    lib.showContext('prlf_coffres_list')
end

openMain = function()
    local data = lib.callback.await('prlf_coffres:data', false)
    if not data then return notify('~r~Commande réservée au staff.') end

    local jobsByName = {}
    for _, job in ipairs(data.jobs) do jobsByName[job.name] = job end

    lib.registerContext({
        id = 'prlf_coffres_main',
        title = 'Coffres entreprises',
        options = {
            {
                title = 'Créer un coffre',
                description = 'Le coffre est placé à ta position',
                icon = 'plus',
                onSelect = function() chooseJob(data) end,
            },
            {
                title = 'Liste des coffres',
                description = ('%d coffre(s) créé(s) en jeu'):format(#data.coffres),
                icon = 'list',
                onSelect = function() openList(data, jobsByName) end,
            },
        },
    })
    lib.showContext('prlf_coffres_main')
end

RegisterCommand('coffres', function() openMain() end, false)

-- ---------------------------------------------------------------------
-- Ouverture depuis le menu staff wolf-admin (Gestion métier > Liste des métiers)
-- ---------------------------------------------------------------------
local function loadFor(jobName)
    local data = lib.callback.await('prlf_coffres:data', false)
    if not data then notify('~r~Réservé au staff (groupe admin).') return end
    local jobsByName = {}
    for _, job in ipairs(data.jobs) do jobsByName[job.name] = job end
    return data, jobsByName, jobsByName[jobName]
end

AddEventHandler('prlf_coffres:openCreate', function(jobName)
    local data, _, job = loadFor(jobName)
    if not data then return end
    if not job then return notify('~r~Entreprise introuvable : ' .. tostring(jobName)) end
    createFor(job)
end)

AddEventHandler('prlf_coffres:openList', function(jobName)
    local data, jobsByName = loadFor(jobName)
    if not data then return end
    openList(data, jobsByName, jobName)
end)

-- ---------------------------------------------------------------------
-- Exports pour le menu staff wolf-admin (liste affichée directement dans le menu)
-- ---------------------------------------------------------------------
exports('CoffresList', function(jobName)
    local data = lib.callback.await('prlf_coffres:data', false)
    if not data then return nil end
    local list = {}
    for _, c in ipairs(data.coffres) do
        if not jobName or c.job == jobName then list[#list + 1] = c end
    end
    return list
end)

exports('CoffreMove', function(id)
    local ok, err = lib.callback.await('prlf_coffres:move', false, id)
    result(ok, err, 'Coffre ~b~déplacé~s~ à ta position.')
    return ok
end)

exports('CoffreDelete', function(id)
    local ok, err = lib.callback.await('prlf_coffres:delete', false, id)
    result(ok, err, 'Coffre ~r~supprimé~s~ (son contenu est conservé).')
    return ok
end)
