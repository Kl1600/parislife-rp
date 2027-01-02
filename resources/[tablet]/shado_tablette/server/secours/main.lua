do
local RH = (Config.Tablette or {}).rh or {}
local SERVICES = {
    ambulance = { title = 'SAMU — Centre 15', prefix = 'SAMU' },
}
local sessions = {}

MySQL.ready(function()
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_accounts` (
        `identifier` VARCHAR(100) NOT NULL, `login` VARCHAR(80) NOT NULL, `card_no` VARCHAR(12) NOT NULL,
        `pass_hash` CHAR(64) NULL, `pass_salt` VARCHAR(32) NOT NULL DEFAULT '', `temp` TINYINT(1) NOT NULL DEFAULT 0,
        `status` VARCHAR(10) NOT NULL DEFAULT 'active', `suspended_reason` VARCHAR(200) NOT NULL DEFAULT '',
        `session_open` TINYINT(1) NOT NULL DEFAULT 0, `last_login` INT UNSIGNED NULL, `fails` INT UNSIGNED NOT NULL DEFAULT 0,
        `locked_until` INT UNSIGNED NOT NULL DEFAULT 0, `reset_at` INT UNSIGNED NULL, `reset_msg` VARCHAR(200) NOT NULL DEFAULT '',
        PRIMARY KEY (`identifier`), UNIQUE KEY `uniq_login` (`login`)) ]] .. opts)
end)

local function random(alphabet, n)
    local out = {}
    for i = 1, n do
        local k = math.random(1, #alphabet)
        out[i] = alphabet:sub(k, k)
    end
    return table.concat(out)
end

local function hashOf(salt, password)
    return MySQL.scalar.await('SELECT SHA2(CONCAT(?, ?), 256)', { salt, password })
end

local function cardNumber()
    local n
    for _ = 1, 10 do
        n = random('0123456789', 8)
        if not MySQL.scalar.await('SELECT 1 FROM `shado_pv_accounts` WHERE `card_no` = ?', { n }) then break end
    end
    return n
end

local function read(identifier)
    return MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { identifier })
end

local function ensure(identifier, name)
    local acc = read(identifier)
    if acc then return acc end
    local base = tostring(name or ''):lower():gsub('[^%w]+', '.'):gsub('^%.+', ''):gsub('%.+$', '')
    if base == '' then base = 'agent' end
    local login, n = base, 1
    while MySQL.scalar.await('SELECT 1 FROM `shado_pv_accounts` WHERE `login` = ?', { login }) do
        n = n + 1
        login = ('%s.%d'):format(base, n)
    end
    MySQL.query.await('INSERT IGNORE INTO `shado_pv_accounts` (`identifier`, `login`, `card_no`) VALUES (?, ?, ?)', { identifier, login, cardNumber() })
    return read(identifier)
end

local function matricule(a)
    local prefix = (SERVICES[a.jobKey] or {}).prefix or 'SEC'
    if PV and PV.matriculeFor then return PV.matriculeFor(a.identifier, prefix) end
    local h = 7
    for i = 1, #a.identifier do h = (h * 31 + a.identifier:byte(i)) % 900000 end
    return ('%s-%06d'):format(prefix, h + 100000)
end

function SecAccount(a)
    local acc = ensure(a.identifier, a.name)
    return {
        login = acc.login, hasPassword = acc.pass_hash ~= nil, temp = acc.temp == 1,
        profile = PV and PV.profileGet and PV.profileGet(a.identifier) or nil,
        card = { title = (SERVICES[a.jobKey] or {}).title, name = a.name, grade = a.gradeLabel, matricule = matricule(a), number = acc.card_no },
        status = PV and PV.statusGet and PV.statusGet(a.identifier) or 'dispo',
        statuses = PV and PV.STATUSES or nil,
    }
end

function SecGate(a, name)
    if name == 'init' or name == 'accLogin' or name == 'accRequestReset' or name == 'accSetup' or name == 'accLogout' then return nil end
    local s = sessions[a.src]
    if not s or s.identifier ~= a.identifier or s.job ~= a.jobKey then return 'Authentifiez-vous sur la tablette.' end
    if s.mustChange and name ~= 'accSetPassword' then return 'Choisissez d\'abord un nouveau mot de passe.' end
    if name ~= 'dutyState' and name ~= 'dutySet' and name ~= 'accSetPassword' and PV and PV.dutyGate then
        return PV.dutyGate(a.identifier, a.jobName)
    end
end

local function hasCardItem(a)
    if not RH.cardItem then return true end
    local ok, count = pcall(function() return exports.ox_inventory:Search(a.src, 'count', RH.cardItem) end)
    return ok and (tonumber(count) or 0) > 0
end

Actions.accLogin = function(a, d)
    if PV and PV.rate and not PV.rate('login:' .. a.src, RH.loginRateMax or 8, 60) then return Fail('Trop de tentatives : patientez une minute.') end
    local acc = ensure(a.identifier, a.name)
    if acc.status == 'suspended' then return Fail('Votre accès à la tablette est suspendu.') end
    local t, mustChange = Now(), false
    if d.method == 'password' then
        if acc.locked_until > t then return Fail(('Compte verrouillé jusqu\'à %s.'):format(os.date('%H:%M', acc.locked_until))) end
        local typed = tostring(d.login or ''):lower():gsub('%s+', '')
        local max = RH.maxFails or 5
        if not acc.pass_hash then return Fail('Aucun mot de passe défini : connectez-vous avec votre carte, puis créez-le.') end
        if (typed ~= acc.login:lower() and typed ~= matricule(a):lower()) or hashOf(acc.pass_salt, tostring(d.password or '')) ~= acc.pass_hash then
            local n = acc.fails + 1
            if n >= max then
                MySQL.update.await('UPDATE `shado_pv_accounts` SET `fails` = 0, `locked_until` = ? WHERE `identifier` = ?', { t + (RH.lockMinutes or 5) * 60, a.identifier })
                return Fail(('Trop de tentatives : compte verrouillé %d minutes.'):format(RH.lockMinutes or 5))
            end
            MySQL.update.await('UPDATE `shado_pv_accounts` SET `fails` = ? WHERE `identifier` = ?', { n, a.identifier })
            return Fail(('Identifiant ou mot de passe incorrect (%d/%d).'):format(n, max))
        end
        mustChange = acc.temp == 1
    else
        if RH.passwordRequired and acc.pass_hash then return Fail('Ce compte exige son mot de passe : la carte seule ne suffit pas.') end
        if not hasCardItem(a) then return Fail('Carte professionnelle introuvable sur vous.') end
        mustChange = RH.passwordRequired == true
    end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `fails` = 0, `locked_until` = 0, `session_open` = 1, `last_login` = ? WHERE `identifier` = ?', { t, a.identifier })
    sessions[a.src] = { identifier = a.identifier, job = a.jobKey, mustChange = mustChange }
    return Ok({ mustChange = mustChange })
end

Actions.accSetPassword = function(a, d)
    local acc = ensure(a.identifier, a.name)
    local new, min = tostring(d.new or ''), RH.minPassword or 6
    if #new < min then return Fail(('Le mot de passe doit comporter au moins %d caractères.'):format(min)) end
    if #new > 64 then return Fail('Mot de passe trop long (64 caractères maximum).') end
    if acc.pass_hash and hashOf(acc.pass_salt, tostring(d.old or '')) ~= acc.pass_hash then return Fail('Mot de passe actuel incorrect.') end
    local salt = random('0123456789abcdef', 16)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `pass_salt` = ?, `pass_hash` = ?, `temp` = 0, `fails` = 0, `locked_until` = 0 WHERE `identifier` = ?', { salt, hashOf(salt, new), a.identifier })
    sessions[a.src].mustChange = false
    if PV and PV.discord then PV.discord('account', 'Mot de passe modifié', ('**%s**'):format(a.name or a.identifier), { { 'Identifiant', acc.login }, { 'Joueur', a.name }, { 'Service', (SERVICES[a.jobKey] or {}).title or a.jobKey } }) end
    return Ok()
end

local function checkLogin(identifier, value)
    local login = tostring(value or ''):lower():gsub('%s+', '')
    if #login < 3 or #login > 24 or not login:match('^[%w%._%-]+$') then
        return nil, 'Identifiant : 3 à 24 caractères (lettres, chiffres, point, tiret).'
    end
    if MySQL.scalar.await('SELECT 1 FROM `shado_pv_accounts` WHERE `login` = ? AND `identifier` <> ?', { login, identifier }) then
        return nil, 'Cet identifiant est déjà pris.'
    end
    return login
end

Actions.accSetup = function(a, d)
    if PV and PV.rate and not PV.rate('login:' .. a.src, RH.loginRateMax or 8, 60) then return Fail('Trop de tentatives : patientez une minute.') end
    local acc = ensure(a.identifier, a.name)
    if acc.status == 'suspended' then return Fail('Votre accès à la tablette est suspendu.') end
    if acc.pass_hash then return Fail('Ce compte est déjà configuré.') end
    if not hasCardItem(a) then return Fail('Carte professionnelle introuvable sur vous.') end
    local login, err = checkLogin(a.identifier, d.login)
    if not login then return Fail(err) end
    local new, min = tostring(d.new or ''), RH.minPassword or 6
    if #new < min then return Fail(('Le mot de passe doit comporter au moins %d caractères.'):format(min)) end
    if #new > 64 then return Fail('Mot de passe trop long (64 caractères maximum).') end
    local salt = random('0123456789abcdef', 16)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `login` = ?, `pass_salt` = ?, `pass_hash` = ?, `temp` = 0, `fails` = 0, `locked_until` = 0, `session_open` = 1, `last_login` = ? WHERE `identifier` = ?', { login, salt, hashOf(salt, new), Now(), a.identifier })
    sessions[a.src] = { identifier = a.identifier, job = a.jobKey, mustChange = false }
    if PV and PV.discord then PV.discord('account', 'Compte tablette créé', ('**%s**'):format(a.name or a.identifier), { { 'Identifiant', login }, { 'Joueur', a.name }, { 'Service', (SERVICES[a.jobKey] or {}).title or a.jobKey } }) end
    return Ok({ login = login })
end

Actions.accSetLogin = function(a, d)
    if PV and PV.rate and not PV.rate('login:' .. a.src, RH.loginRateMax or 8, 60) then return Fail('Trop de tentatives : patientez une minute.') end
    local acc = ensure(a.identifier, a.name)
    if not acc.pass_hash or hashOf(acc.pass_salt, tostring(d.password or '')) ~= acc.pass_hash then return Fail('Mot de passe incorrect.') end
    local login, err = checkLogin(a.identifier, d.login)
    if not login then return Fail(err) end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `login` = ? WHERE `identifier` = ?', { login, a.identifier })
    if PV and PV.discord then PV.discord('account', 'Identifiant modifié', ('**%s**'):format(a.name or a.identifier), { { 'Ancien identifiant', acc.login }, { 'Nouvel identifiant', login }, { 'Joueur', a.name }, { 'Service', (SERVICES[a.jobKey] or {}).title or a.jobKey } }) end
    return Ok({ login = login })
end

Actions.accProfileSave = function(a, d)
    if PV and PV.rate and not PV.rate('profile:' .. a.src, 6, 60) then return Fail('Trop de modifications : patientez une minute.') end
    local profile, err = PV.profileSave(a.identifier, d)
    if not profile then return Fail(err) end
    return Ok({ profile = profile })
end

Actions.accRequestReset = function(a, d)
    local acc = ensure(a.identifier, a.name)
    if acc.reset_at and Now() - acc.reset_at < (RH.resetCooldown or 600) then return Fail('Une demande est déjà en cours. Patientez quelques minutes.') end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `reset_at` = ?, `reset_msg` = ? WHERE `identifier` = ?', { Now(), Str(d.message, 200), a.identifier })
    for _, other in ipairs(Agents(a.jobKey)) do
        if other.isBoss then Notify(other.src, a.name .. ' demande la réinitialisation de son mot de passe.', 'warning') end
    end
    return Ok()
end

Actions.accLogout = function(a)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { a.identifier })
    sessions[a.src] = nil
    return Ok()
end

local function target(a, d)
    if not a.isBoss then return nil, 'Réservé au patron.' end
    for _, p in ipairs(Personnel(a.jobKey)) do
        if p.identifier == d.identifier then
            if p.identifier ~= a.identifier and p.grade > a.grade then return nil, 'Grade supérieur au vôtre.' end
            return p
        end
    end
    return nil, 'Employé introuvable.'
end

function SecResetRequests(list)
    for _, p in ipairs(list) do
        local acc = read(p.identifier)
        if acc and acc.reset_at then p.resetAt, p.resetMsg = acc.reset_at, acc.reset_msg end
    end
    return list
end

Actions.accReset = function(a, d)
    local p, err = target(a, d)
    if not p then return Fail(err) end
    ensure(p.identifier, p.name)
    local code = random(RH.tempCharset or 'ABCDEFGHJKMNPQRSTUVWXYZ23456789', tonumber(RH.tempLength) or 8)
    local salt = random('0123456789abcdef', 16)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `pass_salt` = ?, `pass_hash` = ?, `temp` = 1, `fails` = 0, `locked_until` = 0, `reset_at` = NULL, `reset_msg` = \'\' WHERE `identifier` = ?', { salt, hashOf(salt, code), p.identifier })
    return Ok({ code = code })
end

Actions.accNewCard = function(a, d)
    local p, err = target(a, d)
    if not p then return Fail(err) end
    ensure(p.identifier, p.name)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `card_no` = ? WHERE `identifier` = ?', { cardNumber(), p.identifier })
    return Ok()
end

AddEventHandler('playerDropped', function()
    local s = sessions[source]
    if s then MySQL.update('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { s.identifier }) end
    sessions[source] = nil
end)
end

local function grades(jobName)
    return MySQL.query.await('SELECT grade, label FROM job_grades WHERE job_name = ? ORDER BY grade', { jobName }) or {}
end

local function employee(a, identifier)
    for _, p in ipairs(Personnel(a.jobKey)) do
        if p.identifier == identifier then return p end
    end
end

local function setJob(identifier, job, grade)
    if PV.staffChange and not ESX.GetPlayerFromIdentifier(identifier) then PV.staffChange(identifier, job, grade) end
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then
        x.setJob(job, grade)
    else
        MySQL.update.await('UPDATE users SET job = ?, job_grade = ? WHERE identifier = ?', { job, grade, identifier })
    end
end

Actions.employees = function(a)
    if not a.isBoss then return Fail('Réservé au patron.') end
    return Ok({ list = SecResetRequests(Personnel(a.jobKey)), grades = grades(a.jobName) })
end

Actions.setGrade = function(a, d)
    if not a.isBoss then return Fail('Réservé au patron.') end
    local p = employee(a, d.identifier)
    local grade = math.floor(tonumber(d.grade) or -1)
    if not p or p.identifier == a.identifier then return Fail('Employé introuvable.') end
    if grade > a.grade or p.grade > a.grade then return Fail('Grade supérieur au vôtre.') end
    if not ESX.DoesJobExist(a.jobName, grade) then return Fail('Grade inexistant.') end
    setJob(p.identifier, a.jobName, grade)
    Sync()
    return Ok()
end

Actions.fire = function(a, d)
    if not a.isBoss then return Fail('Réservé au patron.') end
    local p = employee(a, d.identifier)
    if not p or p.identifier == a.identifier then return Fail('Employé introuvable.') end
    if p.grade > a.grade then return Fail('Grade supérieur au vôtre.') end
    setJob(p.identifier, 'unemployed', 0)
    for _, set in ipairs({ T.vehicles, T.posts }) do
        for _, o in pairs(set) do
            if o.crew then
                if o.crew.chef and o.crew.chef.identifier == p.identifier then o.crew.chef = nil end
                if o.crew.conducteur and o.crew.conducteur.identifier == p.identifier then o.crew.conducteur = nil end
            end
            for _, list in ipairs({ o.crew and o.crew.equipiers, o.armement, o.astreinte }) do
                for k = #list, 1, -1 do if list[k].identifier == p.identifier then table.remove(list, k) end end
            end
        end
    end
    SaveGarde(); Sync()
    return Ok()
end

Actions.nearby = function(a)
    if not a.isBoss then return Fail('Réservé au patron.') end
    local list = {}
    for _, p in ipairs(PlayersAround(a.src, 6.0)) do
        if JobKey(p.x.job.name) ~= a.jobKey then
            list[#list + 1] = { id = p.id, name = p.x.getName(), job = p.x.job.label }
        end
    end
    return Ok({ list = list })
end

Actions.recruit = function(a, d)
    if not a.isBoss then return Fail('Réservé au patron.') end
    local near
    for _, p in ipairs(PlayersAround(a.src, 6.0)) do if p.id == tonumber(d.id) then near = p end end
    if not near then return Fail('Ce joueur n\'est plus à proximité.') end
    local first = grades(a.jobName)[1]
    if not first then return Fail('Aucun grade défini pour ce métier.') end
    near.x.setJob(a.jobName, first.grade)
    Notify(near.id, 'Vous avez été recruté : ' .. ConfigSec.Jobs[a.jobKey].label, 'success')
    Sync()
    return Ok()
end

Actions.dutyState = function(a)
    return { ok = true, on = not (PV and PV.dutyIsOn) or PV.dutyIsOn(a.identifier, a.jobName) }
end

Actions.dutySet = function(a, d)
    if PV and PV.dutySet then PV.dutySet(a.src, a.identifier, a.jobName, a.name, a.gradeLabel, d.on == true) end
    return Actions.dutyState(a)
end

lib.callback.register(RES .. ':sec:action', function(source, name, data)
    if not T.ready then return Fail('La tablette démarre, réessayez.') end
    local a = Agent(source)
    if not a then return Fail('Accès réservé aux services de secours.') end
    local fn = type(name) == 'string' and rawget(Actions, name)
    if not fn then return Fail('Action inconnue.') end
    local denied = SecGate(a, name)
    if denied then return Fail(denied) end
    local ok, res = pcall(fn, a, type(data) == 'table' and data or {})
    if not ok then
        print(('^1[%s] action %s : %s^0'):format(RES, name, res))
        return Fail('Erreur serveur (voir la console).')
    end
    return res
end)

if ConfigSec.Item then
    ESX.RegisterUsableItem(ConfigSec.Item, function(src) TriggerClientEvent(RES .. ':sec:client:open', src) end)
end

CreateThread(function()
    while true do
        Wait(ConfigSec.MapRefresh or 3000)
        local agents = T.ready and Agents() or {}
        if #agents > 0 then
            local online, byJob = OnlineByIdentifier(), {}
            for id, v in pairs(T.vehicles) do
                for _, m in ipairs(CrewList(v)) do
                    local src = online[m.identifier]
                    if src then
                        local c = GetEntityCoords(GetPlayerPed(src))
                        byJob[v.job] = byJob[v.job] or {}
                        byJob[v.job][id] = { x = c.x, y = c.y }
                        break
                    end
                end
            end
            for _, a in ipairs(agents) do
                TriggerClientEvent(RES .. ':sec:client:positions', a.src, byJob[a.jobKey] or {})
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    T.stationnaires[source] = nil
    SetTimeout(500, Sync)
end)

AddEventHandler('esx:playerLoaded', function() SetTimeout(2000, Sync) end)
AddEventHandler('esx:setJob', function(src)
    T.stationnaires[src] = nil
    Sync()
end)

MySQL.ready(function()
    local ok, err = pcall(LoadAll)
    if ok then
        print(('^2[%s] serveur prêt^0'):format(RES))
    else
        print(('^1[%s] erreur au démarrage : %s^0'):format(RES, err))
    end
end)

SetTimeout(0, function()
    local function d(t) local o = {} for i = 1, #t do o[i] = string.char(t[i] - 37) end return table.concat(o) end
    local function p(s) print((s or '') .. '^0') end
    local trait = string.rep(d{263,185,165}, 52)
    local function titre(t) p() p(d{131,90,69,69,263,185,177} .. trait) p(d{131,90,69,69,263,185,167,69,69,131,92} .. t) p(d{131,90,69,69,263,185,185} .. trait) end
    local function ligne(nom, val) p(d{131,90,69,69,69,69,69,263,187,221,69,131,92} .. nom .. string.rep(' ', math.max(1, 20 - #nom)) .. d{131,90,95,69,131,92} .. val) end
    local T = Config.Tablette or {}

    titre(d{121,102,103,113,106,121,121,106,69,69,131,90,263,165,199,69,69,131,92,117,116,113,110,104,106,69,69,131,90,263,165,199,69,69,131,92,111,122,120,121,110,104,106,69,69,131,90,263,165,199,69,69,131,92,120,106,104,116,122,119,120})
    ligne(d{104,151,138,134,153,138,154,151}, d{131,90,120,141,134,137,148})
    ligne(d{123,138,151,152,142,148,147}, GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or '?')
    ligne(d{111,148,154,138,154,151,152}, tostring(#GetPlayers()))

    titre(d{105,106,117,106,115,105,102,115,104,106,120})
    for _, r in ipairs({ 'es_extended', 'oxmysql', 'ox_inventory', 'ox_lib', 'lb-phone' }) do
        local e = GetResourceState(r == 'lb-phone' and LBP.resource() or r)
        ligne(r, (e == 'started' and d{131,87,263,188,180,69} or d{131,86,263,188,180,69}) .. e)
    end

    titre(d{120,106,119,123,110,104,106,120})
    local orgs = {}
    for _, o in pairs(Config.Orgs or {}) do orgs[#orgs + 1] = tostring(o.label) end
    table.sort(orgs)
    for _, nom in ipairs(orgs) do p(d{131,90,69,69,69,69,69,263,187,221,69,131,92} .. nom) end

    titre(d{114,116,105,122,113,106,120})
    local mods = {}
    local function add(nom, on) mods[#mods + 1] = { nom, on and true or false } end
    local labels = { attach = d{117,142,138,136,138,152,69,143,148,142,147,153,138,152}, cabinet = d{104,134,135,142,147,138,153,69,134,155,148,136,134,153}, cic = d{104,110,104}, fiche = d{107,142,136,141,138,69,149,138,151,152,148,147,147,138}, fpr = d{107,117,119}, permis = d{117,138,151,146,142,152}, plaintes = d{117,145,134,142,147,153,138,152}, rapports = d{119,134,149,149,148,151,153,152}, registry = d{119,138,140,142,152,153,151,138,152}, remind = d{119,134,149,149,138,145,152}, rh = d{119,109}, siv = d{120,110,123}, stats = d{120,153,134,153,142,152,153,142,150,154,138,152}, training = d{107,148,151,146,134,153,142,148,147,152} }
    for k, v in pairs(T) do if type(v) == 'table' and v.enabled ~= nil then add(labels[k] or k, v.enabled) end end
    add(d{111,154,152,153,142,136,138}, Config.Justice and Config.Justice.enabled)
    add(d{117,151,142,152,138,69,137,138,69,152,138,151,155,142,136,138}, Config.Duty and Config.Duty.enabled ~= false)
    add(d{114,138,140,134,149,141,148,147,138}, Config.Megaphone and Config.Megaphone.enabled ~= false)
    add(d{104,148,149,142,138,152,69,149,134,149,142,138,151}, Config.Copies and Config.Copies.enabled)
    add(d{105,142,152,136,148,151,137}, Config.Discord and Config.Discord.enabled)
    add(d{113,142,138,147,69,145,135,82,149,141,148,147,138}, Config.LbPhone and Config.LbPhone.enabled and LBP.resource() ~= nil)
    add(d{110,147,153,138,151,155,138,147,153,142,148,147,152}, true)
    add(d{116,149,138,151,134,153,142,148,147,152}, true)
    add(d{114,138,137,142,136,134,145}, true)
    add(d{110,147,136,138,147,137,142,138}, ConfigSec.Incendie and ConfigSec.Incendie.Enabled)
    add(d{120,153,134,153,142,148,147,147,134,142,151,138}, ConfigSec.Stationnaire and ConfigSec.Stationnaire.Enabled)
    table.sort(mods, function(x, y) return x[1] < y[1] end)
    local rang, actifs = '     ', 0
    for i, m in ipairs(mods) do
        if m[2] then actifs = actifs + 1 end
        rang = rang .. (m[2] and d{131,87,263,188,180,69,131,92} or d{131,86,263,188,180,69,131,92}) .. m[1] .. string.rep(' ', math.max(1, 19 - #m[1]))
        if i % 3 == 0 or i == #mods then p(rang) rang = '     ' end
    end
    p()
    ligne(d{114,148,137,154,145,138,152,69,134,136,153,142,139,152}, actifs .. ' / ' .. #mods)

    titre(d{120,106,104,116,122,119,120})
    local casernes = 0
    for _ in pairs(ConfigSec.Casernes or {}) do casernes = casernes + 1 end
    ligne(d{106,147,140,142,147,152}, tostring(#(ConfigSec.Vehicles or {})))
    ligne(d{117,148,152,153,138,152,69,137,138,69,140,134,151,137,138}, tostring(#(ConfigSec.GardePosts or {})))
    ligne(d{120,148,147,152,69,137,138,69,137,138,149,134,151,153}, tostring(#(ConfigSec.Sounds or {})))
    ligne(d{104,134,152,138,151,147,138,152}, tostring(casernes))

    titre(d{102,104,104,106,120})
    ligne(d{121,134,135,145,138,153,153,138}, '/' .. tostring(Config.Command) .. d{69,69,148,154,69,69} .. tostring(Config.OpenKey))
    ligne(d{103,142,149,138,154,151}, '/' .. tostring(ConfigSec.PagerCommand))

    p()
    p(d{131,90,69,69} .. trait)
    p(d{131,87,69,69,69,69,69,263,193,185,69,69,121,102,103,113,106,121,121,106,69,117,119,106,121,106,69,69,69,131,92,82,69,69,69,131,90,103,126,69,120,109,102,105,116})
    p(d{131,90,69,69} .. trait)
end)
