local CELLS = {
    police      = { x = -1075.328125, y = -799.657654, z = 10.951617 },
    gendarmerie = { x = -476.648315,  y = 6034.819336, z = 34.371563 },
    municipale  = { x = -571.353638,  y = -429.414886, z = 31.160089 },
}

local held = {}
local unknown = {}

local function playerOf(identifier)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    return x and x.source or nil
end

local function tell(identifier, message)
    local src = identifier and playerOf(identifier)
    if src then PV.toast(src, message, 'warn', 'Garde à vue') end
end

local function minutesLeft(row) return math.max(1, math.ceil((row.ends - os.time()) / 60)) end

local function jail(row)
    local cell = CELLS[row.org] or CELLS.police
    local minutes = minutesLeft(row)
    MySQL.insert.await('REPLACE INTO gardevue (steam, posx, posy, posz, time) VALUES (?, ?, ?, ?, ?)',
        { row.identifier, cell.x, cell.y, cell.z, minutes })
    local src = playerOf(row.identifier)
    if src then TriggerClientEvent('SetGardeVue', src, cell.x, cell.y, cell.z, minutes) end
end

local function release(dossierId, row)
    MySQL.query.await('DELETE FROM gardevue WHERE steam = ?', { row.identifier })
    MySQL.query.await('DELETE FROM shado_pv_gardevue WHERE dossier_id = ?', { dossierId })
    local src = playerOf(row.identifier)
    if src then TriggerClientEvent('StopGardeVueClient', src) end
    held[dossierId] = nil
end

local function digits(s) return (tostring(s or ''):gsub('%D', '')) end

local function findIdentifier(person)
    local U = (Config.Casier or {}).users or {}
    local rows = MySQL.query.await(('SELECT * FROM `%s` WHERE LOWER(`%s`) = LOWER(?) AND LOWER(`%s`) = LOWER(?) LIMIT 10')
        :format(U.table or 'users', U.last or 'lastname', U.first or 'firstname'),
        { person.nom or '', person.prenom or '' }) or {}
    if #rows > 1 then
        local same = {}
        for _, r in ipairs(rows) do
            if digits(person.naissance) ~= '' and digits(r.dateofbirth) == digits(person.naissance) then same[#same + 1] = r end
        end
        rows = same
    end
    return #rows == 1 and rows[1][U.identifier or 'identifier'] or nil
end

local function sync()
    local now, active = os.time(), {}
    local rows = MySQL.query.await('SELECT `id`, `org`, `gav` FROM `shado_pv_dossiers` WHERE `gav_active` = 1') or {}
    for _, d in ipairs(rows) do
        local gav = d.gav and json.decode(d.gav)
        if gav and gav.status == 'active' and (gav.endsAt or 0) > now then
            active[d.id] = true
            local row = held[d.id]
            if not row then
                local identifier = findIdentifier(gav.person or {})
                if identifier then
                    row = { identifier = identifier, ends = gav.endsAt, org = d.org }
                    held[d.id] = row
                    MySQL.insert.await('REPLACE INTO shado_pv_gardevue (dossier_id, identifier, ends_at, org) VALUES (?, ?, ?, ?)',
                        { d.id, identifier, row.ends, row.org })
                    jail(row)
                    tell(gav.byId, 'Garde à vue : la personne est placée en cellule.')
                elseif not unknown[d.id] then
                    unknown[d.id] = true
                    tell(gav.byId, 'Cellule : personne introuvable. Vérifiez le nom, le prénom et la date de naissance.')
                end
            elseif row.ends ~= gav.endsAt then
                row.ends = gav.endsAt
                MySQL.update.await('UPDATE shado_pv_gardevue SET ends_at = ? WHERE dossier_id = ?', { row.ends, d.id })
                jail(row)
            else
                MySQL.update.await('UPDATE gardevue SET time = ? WHERE steam = ?', { minutesLeft(row), row.identifier })
            end
        end
    end
    for dossierId, row in pairs(held) do
        if not active[dossierId] then release(dossierId, row) end
    end
end

AddEventHandler('esx:playerLoaded', function(_, xPlayer)
    local identifier = xPlayer and xPlayer.identifier
    if not identifier then return end
    SetTimeout(10000, function()
        for _, row in pairs(held) do
            if row.identifier == identifier and row.ends > os.time() then jail(row) end
        end
    end)
end)

CreateThread(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_gardevue` (
        `dossier_id` INT UNSIGNED NOT NULL PRIMARY KEY,
        `identifier` VARCHAR(100) NOT NULL,
        `ends_at` INT UNSIGNED NOT NULL,
        `org` VARCHAR(40) NOT NULL
    )]])
    for _, r in ipairs(MySQL.query.await('SELECT * FROM shado_pv_gardevue') or {}) do
        held[r.dossier_id] = { identifier = r.identifier, ends = r.ends_at, org = r.org }
    end
    Wait(10000)
    while true do
        local ok, err = pcall(sync)
        if not ok then print(('[shado_tablette] garde à vue : %s'):format(err)) end
        Wait(5000)
    end
end)
