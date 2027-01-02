local M = Config.Megaphone or {}

local function deny(src, msg) PV.toast(src, msg, 'warn', 'Mégaphone') end

RegisterNetEvent('shado_pv:megaPlay', function(audio, wantedRange, wantedVolume)
    local src = source
    if M.enabled == false then return end
    local x = ESX.GetPlayerFromId(src)
    local job = x and (x.getJob and x.getJob() or x.job)
    if not job or not PV.jobToOrg[job.name] or (Config.RequireDuty and job.onDuty == false) then return deny(src, 'Mégaphone réservé au service.') end
    if type(audio) ~= 'string' or #audio > 400000 or audio:sub(1, 11) ~= 'data:audio/' then return deny(src, 'Message vocal invalide.') end
    local ped = GetPlayerPed(src)
    if M.requireVehicle and GetVehiclePedIsIn(ped, false) == 0 then return deny(src, 'Montez dans un véhicule pour utiliser le mégaphone.') end
    if not PV.rate('mega:' .. x.identifier, 1, M.cooldown or 8) then return deny(src, 'Mégaphone : patientez quelques secondes.') end
    local from, bucket, range = GetEntityCoords(ped), GetPlayerRoutingBucket(src), math.max(10.0, math.min((M.maxRange or 150.0) + 0.0, tonumber(wantedRange) or M.range or 60.0))
    local volume = math.max(0.5, math.min(2.0, tonumber(wantedVolume) or 1.0))
    for _, id in ipairs(GetPlayers()) do
        local target = tonumber(id)
        local other = GetPlayerPed(target)
        if other ~= 0 and GetPlayerRoutingBucket(target) == bucket and #(GetEntityCoords(other) - from) <= range then
            TriggerLatentClientEvent('shado_pv:megaHear', target, 200000, audio, src, range, volume)
        end
    end
end)

local register, fail = PV.JX.register, PV.JX.fail

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_megaorg` (
        `org` VARCHAR(40) NOT NULL, `slot` INT NOT NULL, `name` VARCHAR(40) NOT NULL, `audio` MEDIUMTEXT NOT NULL,
        PRIMARY KEY (`org`, `slot`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
end)

register('t_megaOrg', function(ctx)
    if not ctx.org or ctx.readOnly then return fail('Accès refusé.') end
    return { list = MySQL.query.await('SELECT `slot`, `name`, `audio` FROM `shado_pv_megaorg` WHERE `org` = ? ORDER BY `slot`', { ctx.org }) or {}, canEdit = true }
end)

register('t_megaOrgSave', function(ctx, p)
    if not ctx.org or ctx.readOnly then return fail('Accès refusé.') end
    local audio = p.audio
    if type(audio) ~= 'string' or #audio > 400000 or audio:sub(1, 11) ~= 'data:audio/' then return fail('Message vocal invalide.') end
    local used = {}
    for _, r in ipairs(MySQL.query.await('SELECT `slot` FROM `shado_pv_megaorg` WHERE `org` = ?', { ctx.org }) or {}) do used[tonumber(r.slot)] = true end
    local slot
    for i = 1, 5 do if not used[i] then slot = i break end end
    if not slot then return fail('5 messages de service maximum : supprimez-en un.') end
    local name = PV.oneLine(p.name, 40)
    MySQL.query.await('INSERT INTO `shado_pv_megaorg` (`org`, `slot`, `name`, `audio`) VALUES (?, ?, ?, ?)', { ctx.org, slot, name ~= '' and name or ('Message ' .. slot), audio })
    return { ok = true }
end)

register('t_megaOrgDelete', function(ctx, p)
    if not ctx.org or ctx.readOnly then return fail('Accès refusé.') end
    MySQL.update.await('DELETE FROM `shado_pv_megaorg` WHERE `org` = ? AND `slot` = ?', { ctx.org, tonumber(p.slot) or 0 })
    return { ok = true }
end)
