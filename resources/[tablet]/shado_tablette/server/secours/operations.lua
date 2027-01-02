local function vehicleOf(a, id)
    local v = T.vehicles[id]
    if v and v.job == a.jobKey then return v end
end

local function removeFrom(list, identifier)
    local removed = false
    for i = #list, 1, -1 do
        if list[i].identifier == identifier then table.remove(list, i); removed = true end
    end
    return removed
end

local function removeEverywhere(identifier)
    for _, v in pairs(T.vehicles) do
        if v.crew.chef and v.crew.chef.identifier == identifier then v.crew.chef = nil end
        if v.crew.conducteur and v.crew.conducteur.identifier == identifier then v.crew.conducteur = nil end
        removeFrom(v.crew.equipiers, identifier)
    end
    for _, p in pairs(T.posts) do removeFrom(p.armement, identifier) end
end

local function serviceMember(a, identifier)
    if identifier == a.identifier then return a.name end
    for _, o in ipairs(Agents(a.jobKey)) do
        if o.identifier == identifier then return o.name end
    end
    local row = MySQL.single.await('SELECT firstname, lastname, job FROM users WHERE identifier = ?', { identifier })
    if row and JobKey(row.job) == a.jobKey then
        return ((row.firstname or '') .. ' ' .. (row.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    end
end

local function seat(v, member, role)
    local max = (ConfigSec.VehicleTypes[v.type] or {}).equipiers or 2
    if not role then
        role = (not v.crew.conducteur and 'conducteur') or (not v.crew.chef and 'chef') or 'equipier'
    end
    if role == 'chef' or role == 'conducteur' then
        local cur = v.crew[role]
        if cur and cur.identifier ~= member.identifier then return false, 'Cette place est déjà occupée.' end
        removeEverywhere(member.identifier)
        v.crew[role] = member
    elseif role == 'equipier' then
        local others = 0
        for _, m in ipairs(v.crew.equipiers) do if m.identifier ~= member.identifier then others = others + 1 end end
        if others >= max then return false, 'Équipage complet.' end
        removeEverywhere(member.identifier)
        v.crew.equipiers[#v.crew.equipiers + 1] = member
    else
        return false, 'Poste inconnu.'
    end
    return true
end

Actions.setStatus = function(a, d)
    local v = vehicleOf(a, d.vehicleId)
    if not v then return Fail('Engin inconnu.') end
    local code = tonumber(d.code)
    local def
    for _, s in ipairs(ConfigSec.StatusList) do if s.code == code then def = s end end
    if not def then return Fail('Statut inconnu.') end
    if not Contains(Identifiers(CrewList(v)), a.identifier) and not CanManage(a) then
        return Fail('Vous n\'êtes pas affecté à cet engin.')
    end
    v.status = code
    local i = v.intervention and T.inters[v.intervention]
    if i then
        AddTimeline(i, ('%s : %s'):format(v.label, def.label))
        if code == 3 then i.t_parti = i.t_parti or Now() end
        if code == 4 then i.t_lieux = i.t_lieux or Now() end
        if Contains(ConfigSec.FreeStatus, code) then
            v.intervention = nil
            AddTimeline(i, v.label .. ' libéré de l\'intervention')
        end
        SaveInter(i)
    end
    SaveGarde(); Sync()
    return Ok()
end

Actions.crewAdd = function(a, d)
    local v = vehicleOf(a, d.vehicleId)
    if not v then return Fail('Engin inconnu.') end
    local identifier = d.identifier or a.identifier
    if identifier ~= a.identifier and not CanManage(a) then return Fail('Vous ne pouvez affecter que vous-même.') end
    local name = serviceMember(a, identifier)
    if not name then return Fail('Cet agent ne fait pas partie du service.') end
    local ok, msg = seat(v, { identifier = identifier, name = name }, d.role)
    if not ok then return Fail(msg) end
    SaveGarde(); Sync()
    return Ok()
end

Actions.crewRemove = function(a, d)
    local v = vehicleOf(a, d.vehicleId)
    if not v then return Fail('Engin inconnu.') end
    local identifier = d.identifier or a.identifier
    if identifier ~= a.identifier and not CanManage(a) then return Fail('Action réservée à l\'encadrement.') end
    if v.crew.chef and v.crew.chef.identifier == identifier then v.crew.chef = nil end
    if v.crew.conducteur and v.crew.conducteur.identifier == identifier then v.crew.conducteur = nil end
    removeFrom(v.crew.equipiers, identifier)
    SaveGarde(); Sync()
    return Ok()
end

function Personnel(jobKey)
    local rows = MySQL.query.await('SELECT identifier, firstname, lastname, job, job_grade FROM users WHERE job IN (?)', { JobNames(jobKey) }) or {}
    local labels = {}
    for _, g in ipairs(MySQL.query.await('SELECT job_name, grade, label FROM job_grades WHERE job_name IN (?)', { JobNames(jobKey) }) or {}) do
        labels[g.job_name:lower() .. ':' .. g.grade] = g.label
    end
    local list, byId = {}, {}
    for _, r in ipairs(rows) do
        local p = {
            identifier = r.identifier,
            name = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
            grade = tonumber(r.job_grade) or 0,
            gradeLabel = labels[tostring(r.job):lower() .. ':' .. tostring(r.job_grade)] or '',
            online = false,
        }
        byId[p.identifier] = p
        list[#list + 1] = p
    end
    local online = OnlineByIdentifier()
    for i = #list, 1, -1 do
        local p = list[i]
        local src = online[p.identifier]
        if src then
            local ag = Agent(src)
            if not ag or ag.jobKey ~= jobKey then byId[p.identifier] = nil; table.remove(list, i) end
        end
    end
    for _, ag in ipairs(Agents(jobKey)) do
        local p = byId[ag.identifier]
        if not p then p = { identifier = ag.identifier }; list[#list + 1] = p end
        p.name, p.grade, p.gradeLabel, p.online = ag.name, ag.grade, ag.gradeLabel, true
    end
    table.sort(list, function(x, y)
        if x.grade ~= y.grade then return x.grade > y.grade end
        return x.name < y.name
    end)
    return list
end

Actions.personnel = function(a) return Ok({ list = Personnel(a.jobKey) }) end

Actions.annuaire = function(a, d)
    local filter = tostring((d and d.service) or '')
    local jobKeys = {}
    for k in pairs(ConfigSec.Jobs or {}) do jobKeys[#jobKeys + 1] = k end
    table.sort(jobKeys)
    local services = {}
    for _, k in ipairs(jobKeys) do services[#services + 1] = { key = k, label = (ConfigSec.Jobs[k] or {}).label or k } end
    local list = {}
    for _, k in ipairs(jobKeys) do
        if filter == '' or filter == 'all' or filter == k then
            for _, p in ipairs(Personnel(k)) do
                if p.online then
                    local prof = PV and PV.profileGet and PV.profileGet(p.identifier) or {}
                    list[#list + 1] = {
                        identifier = p.identifier, name = p.name, job = k, jobLabel = (ConfigSec.Jobs[k] or {}).label or k,
                        grade = p.grade, gradeLabel = p.gradeLabel, phone = prof.phone ~= '' and prof.phone or nil,
                        self = p.identifier == a.identifier, status = PV and PV.statusGet and PV.statusGet(p.identifier) or 'dispo',
                    }
                end
            end
        end
    end
    table.sort(list, function(x, y)
        if x.job ~= y.job then return x.job < y.job end
        if x.grade ~= y.grade then return x.grade > y.grade end
        return x.name < y.name
    end)
    return Ok({ list = list, services = services, status = PV and PV.statusGet and PV.statusGet(a.identifier) or 'dispo', statuses = PV and PV.STATUSES or {} })
end

Actions.statusSet = function(a, d)
    if not (PV and PV.statusSet and PV.statusSet(a.identifier, d and d.status)) then return Fail('Statut invalide.') end
    return Ok({ status = PV.statusGet(a.identifier) })
end

local function gardeTarget(a, d)
    if d.kind == 'vehicle' then return vehicleOf(a, d.id) end
    local p = T.posts[d.id]
    if p and p.job == a.jobKey then return p end
end

Actions.gardeAdd = function(a, d)
    local target = gardeTarget(a, d)
    if not target then return Fail('Poste inconnu.') end
    local identifier = d.identifier or a.identifier
    if identifier ~= a.identifier and not CanManage(a) then return Fail('Vous ne pouvez affecter que vous-même.') end
    local name = serviceMember(a, identifier)
    if not name then return Fail('Cet agent ne fait pas partie du service.') end
    local member = { identifier = identifier, name = name }
    if d.list == 'astreinte' then
        removeFrom(target.astreinte, identifier)
        target.astreinte[#target.astreinte + 1] = member
    elseif d.kind == 'vehicle' then
        local ok, msg = seat(target, member, d.role)
        if not ok then return Fail(msg) end
    else
        removeEverywhere(identifier)
        target.armement[#target.armement + 1] = member
    end
    SaveGarde(); Sync()
    return Ok()
end

Actions.gardeRemove = function(a, d)
    local target = gardeTarget(a, d)
    if not target then return Fail('Poste inconnu.') end
    local identifier = d.identifier
    if identifier ~= a.identifier and not CanManage(a) then return Fail('Action réservée à l\'encadrement.') end
    if d.list == 'astreinte' then
        removeFrom(target.astreinte, identifier)
    elseif d.kind == 'vehicle' then
        return Actions.crewRemove(a, { vehicleId = d.id, identifier = identifier })
    else
        removeFrom(target.armement, identifier)
    end
    SaveGarde(); Sync()
    return Ok()
end

Actions.gardeReset = function(a)
    if not CanManage(a) then return Fail('Action réservée à l\'encadrement.') end
    for _, v in pairs(T.vehicles) do
        if v.job == a.jobKey then v.crew, v.astreinte = { equipiers = {} }, {} end
    end
    for _, p in pairs(T.posts) do
        if p.job == a.jobKey then p.armement, p.astreinte = {}, {} end
    end
    SaveGarde(); Sync()
    return Ok()
end

Actions.sendBip = function(a, d)
    if not CanManage(a) then return Fail('Action réservée à l\'encadrement ou au stationnaire.') end
    local msg = Str(d.message, 200)
    if msg == '' then return Fail('Message vide.') end
    local targets = {}
    if d.target == 'all' then
        targets = ServiceIdentifiers(a.jobKey)
    elseif d.target == 'astreinte' then
        for _, set in ipairs({ T.vehicles, T.posts }) do
            for _, o in pairs(set) do
                if o.job == a.jobKey then
                    for _, m in ipairs(o.astreinte) do targets[#targets + 1] = m.identifier end
                end
            end
        end
    elseif d.target == 'vehicle' then
        local v = vehicleOf(a, d.id)
        if not v then return Fail('Engin inconnu.') end
        targets = Identifiers(CrewList(v))
    end
    local n = Bip(targets, { kind = 'message', title = 'MESSAGE', message = msg })
    return Ok({ count = n })
end

Actions.stationnaireSetting = function(a, d)
    if not a.isBoss then return Fail('Réservé au patron.') end
    T.settings.stationnaireEnabled = d.enabled == true
    if not T.settings.stationnaireEnabled then T.stationnaires = {} end
    SaveGarde(); Sync()
    return Ok()
end

Actions.stationnaireToggle = function(a)
    if not T.settings.stationnaireEnabled then return Fail('Le poste de stationnaire est désactivé.') end
    local active = not IsStationnaire(a)
    T.stationnaires[a.src] = active and { src = a.src, name = a.name, job = a.jobKey } or nil
    Sync()
    return Ok({ active = active })
end

function StationnaireMode(jobKey)
    if not T.settings.stationnaireEnabled then return false end
    for src, s in pairs(T.stationnaires) do
        if s.job == jobKey then
            local ag = Agent(src)
            if ag and ag.jobKey == jobKey then return true end
            T.stationnaires[src] = nil
        end
    end
    return false
end

local function validSound(file)
    for _, s in ipairs(ConfigSec.Sounds) do if s.file == file then return true end end
    return false
end

local function autoSound(vehicles)
    if #vehicles >= (ConfigSec.DGMinEngins or 3) then return ConfigSec.SoundGeneral end
    if #vehicles == 1 then
        local v = vehicles[1]
        return v.sound or ConfigSec.SoundByType[v.type] or ConfigSec.SoundMultiple
    end
    return ConfigSec.SoundMultiple
end

local function playRonfleur(caserne, file)
    local c = ConfigSec.Casernes[caserne]
    if not c then return end
    TriggerClientEvent(RES .. ':sec:client:ronfleur', -1, {
        coords = { x = c.coords.x, y = c.coords.y, z = c.coords.z }, radius = c.radius, volume = c.volume, sound = file,
    })
end

function Ronfleur(vehicleIds, sound)
    local byCas = {}
    for _, id in ipairs(vehicleIds) do
        local v = T.vehicles[id]
        if v then
            byCas[v.caserne] = byCas[v.caserne] or {}
            table.insert(byCas[v.caserne], v)
        end
    end
    for cas, list in pairs(byCas) do
        local file = (validSound(sound) and sound ~= 'auto') and sound or autoSound(list)
        playRonfleur(cas, file)
    end
end

Actions.testRonfleur = function(a, d)
    if not CanManage(a) then return Fail('Action réservée à l\'encadrement ou au stationnaire.') end
    local c = ConfigSec.Casernes[d.caserne]
    if not c or JobKey(c.job) ~= a.jobKey then return Fail('Caserne inconnue pour votre service.') end
    local file = (validSound(d.sound) and d.sound ~= 'auto') and d.sound or ConfigSec.SoundMultiple
    playRonfleur(d.caserne, file)
    return Ok()
end

Actions.addAnnonce = function(a, d)
    if not a.isManager then return Fail('Action réservée à l\'encadrement.') end
    local title, content = Str(d.title, 110), Str(d.content, 1500)
    if title == '' then return Fail('Le titre est obligatoire.') end
    local an = { job = a.jobKey, title = title, content = content, author = a.name, created_at = Now() }
    an.id = MySQL.insert.await('INSERT INTO shado_sec_annonces (job, title, content, author, created_at) VALUES (?, ?, ?, ?, ?)',
        { an.job, an.title, an.content, an.author, an.created_at })
    table.insert(T.annonces, 1, an)
    if d.bip then Bip(ServiceIdentifiers(a.jobKey), { kind = 'message', title = 'ANNONCE', message = title }) end
    Sync()
    return Ok()
end

Actions.deleteAnnonce = function(a, d)
    if not a.isManager then return Fail('Action réservée à l\'encadrement.') end
    for k, an in ipairs(T.annonces) do
        if an.id == tonumber(d.id) and an.job == a.jobKey then
            MySQL.query.await('DELETE FROM shado_sec_annonces WHERE id = ?', { an.id })
            table.remove(T.annonces, k)
            Sync()
            return Ok()
        end
    end
    return Fail('Annonce introuvable.')
end
