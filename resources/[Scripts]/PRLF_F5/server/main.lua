ESX = exports.es_extended:getSharedObject()

function getMaximumGrade(jobName)
    local p = promise.new()

    MySQL.Async.fetchScalar('SELECT grade FROM job_grades WHERE job_name = @job_name ORDER BY `grade` DESC',
        { ['@job_name'] = jobName }, function(result)
        p:resolve(result)
    end)

    local queryResult = Citizen.Await(p)

    return tonumber(queryResult)
end

function getMaximumGrade2(jobName)
    local p = promise.new()

    MySQL.Async.fetchScalar('SELECT grade FROM job2_grades WHERE job2_name = @job_name ORDER BY `grade` DESC',
        { ['@job_name'] = jobName }, function(result)
        p:resolve(result)
    end)

    local queryResult = Citizen.Await(p)

    return tonumber(queryResult)
end

RegisterNetEvent("ryze:boss", function(rType, target)
    local xPlayer = ESX.GetPlayerFromId(source)
    local sourceJob = xPlayer.getJob()

    if not sourceJob or sourceJob.grade_name ~= 'boss' then
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous n\'avez pas ~r~l\'autorisation~w~.')
        return
    end

    local targetXPlayer = ESX.GetPlayerFromId(target)
    if not targetXPlayer then
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Joueur introuvable.')
        return
    end

    local targetJob = targetXPlayer.getJob()
    if sourceJob.name ~= targetJob.name and (rType == "kick" or rType == "upGrade" or rType == "downGrade") then
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Le joueur n\'est pas dans votre organisation.')
        return
    end

    if rType == "recruit" then
        targetXPlayer.setJob(sourceJob.name, 0)
        TriggerClientEvent('esx:showNotification', xPlayer.source,
            ('Vous avez ~g~recruté %s~w~.'):format(targetXPlayer.name))
        TriggerClientEvent('esx:showNotification', target, ('Vous avez été ~g~embauché par %s~w~.'):format(xPlayer.name))

    elseif rType == "kick" then
        targetXPlayer.setJob('unemployed', 0)
        TriggerClientEvent('esx:showNotification', xPlayer.source,
            ('Vous avez ~r~viré %s~w~.'):format(targetXPlayer.name))
        TriggerClientEvent('esx:showNotification', target, ('Vous avez été ~g~viré par %s~w~.'):format(xPlayer.name))

    elseif rType == "upGrade" then
        local newGrade = tonumber(targetJob.grade) + 1
        if newGrade < getMaximumGrade(targetJob.name) then
            targetXPlayer.setJob(targetJob.name, newGrade)
            TriggerClientEvent('esx:showNotification', xPlayer.source,
                ('Vous avez ~g~promu %s~w~.'):format(targetXPlayer.name))
            TriggerClientEvent('esx:showNotification', target, ('Vous avez été ~g~promu par %s~w~.'):format(xPlayer.name))
        else
            TriggerClientEvent('esx:showNotification', xPlayer.source,
                'Vous devez demander une autorisation ~r~Gouvernementale~w~.')
        end

    elseif rType == "downGrade" then
        local newGrade = tonumber(targetJob.grade) - 1
        if newGrade >= 0 then
            targetXPlayer.setJob(targetJob.name, newGrade)
            TriggerClientEvent('esx:showNotification', xPlayer.source,
                ('Vous avez ~r~rétrogradé %s~w~.'):format(targetXPlayer.name))
            TriggerClientEvent('esx:showNotification', target,
                ('Vous avez été ~r~rétrogradé par %s~w~.'):format(xPlayer.name))
        else
            TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous ne pouvez pas ~r~rétrograder~w~ davantage.')
        end
    end
end)


local pendingRecruits2 = {}

RegisterNetEvent("ryze:boss2")
AddEventHandler("ryze:boss2", function(rType, target)
    local xPlayer = ESX.GetPlayerFromId(source)
    local sourceJob = xPlayer.getJob2()

    if not sourceJob or sourceJob.grade_name ~= 'boss' then
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous n\'avez pas ~r~l\'autorisation~w~.')
        return
    end

    local targetXPlayer = ESX.GetPlayerFromId(target)
    if not targetXPlayer then
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Joueur introuvable.')
        return
    end

    local targetJob = targetXPlayer.getJob2()
    if sourceJob.name ~= targetJob.name and (rType == "kick" or rType == "upGrade" or rType == "downGrade") then
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Le joueur n\'est pas dans votre organisation.')
        return
    end

    if rType == "recruit" then
        pendingRecruits2[target] = source -- Save the boss source who invited the target
        TriggerClientEvent('ryze:showRecruit2Prompt', target, xPlayer.name, sourceJob.label, source)
        TriggerClientEvent('esx:showNotification', xPlayer.source,
            ('Proposition de recrutement envoyée à ~y~%s~w~.'):format(targetXPlayer.name))

        SetTimeout(16000, function()
            if pendingRecruits2[target] == source then
                pendingRecruits2[target] = nil
            end
        end)
    elseif rType == "kick" then
        targetXPlayer.setJob2('unemployed2', 0)
        TriggerClientEvent('esx:showNotification', xPlayer.source,
            ('Vous avez ~r~viré %s~w~.'):format(targetXPlayer.name))
        TriggerClientEvent('esx:showNotification', target, ('Vous avez été ~g~viré par %s~w~.'):format(xPlayer.name))

    elseif rType == "upGrade" then
        local newGrade = tonumber(targetJob.grade) + 1
        if newGrade < getMaximumGrade2(targetJob.name) then
            targetXPlayer.setJob2(targetJob.name, newGrade)
            TriggerClientEvent('esx:showNotification', xPlayer.source,
                ('Vous avez ~g~promu %s~w~.'):format(targetXPlayer.name))
            TriggerClientEvent('esx:showNotification', target, ('Vous avez été ~g~promu par %s~w~.'):format(xPlayer.name))
        else
            TriggerClientEvent('esx:showNotification', xPlayer.source,
                'Vous devez demander une autorisation ~r~Gouvernementale~w~.')
        end

    elseif rType == "downGrade" then
        local newGrade = tonumber(targetJob.grade) - 1
        if newGrade >= 0 then
            targetXPlayer.setJob2(targetJob.name, newGrade)
            TriggerClientEvent('esx:showNotification', xPlayer.source,
                ('Vous avez ~r~rétrogradé %s~w~.'):format(targetXPlayer.name))
            TriggerClientEvent('esx:showNotification', target,
                ('Vous avez été ~r~rétrogradé par %s~w~.'):format(xPlayer.name))
        else
            TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous ne pouvez pas ~r~rétrograder~w~ davantage.')
        end
    end
end)


RegisterNetEvent('ryze:acceptRecruit2')
AddEventHandler('ryze:acceptRecruit2', function(bossId)
    local targetSource = source
    local targetXPlayer = ESX.GetPlayerFromId(targetSource)
    local bossXPlayer = ESX.GetPlayerFromId(bossId)

    if not targetXPlayer or not bossXPlayer then return end

    if pendingRecruits2[targetSource] ~= bossId then
        print(("[PRLF_F5] WARNING: Player %s (ID: %s) tried to accept an invalid recruitment from %s (ID: %s)"):format(targetXPlayer
            .name, targetSource, bossXPlayer.name, bossId))
        return
    end

    pendingRecruits2[targetSource] = nil

    local targetJobName = bossXPlayer.getJob2().name
    targetXPlayer.setJob2(targetJobName, 0)

    TriggerClientEvent('esx:showNotification', bossId,
        ('~g~%s~w~ a accepté votre proposition de recrutement.'):format(targetXPlayer.name))
    TriggerClientEvent('esx:showNotification', targetSource,
        ('Vous avez rejoint ~y~%s~w~.'):format(bossXPlayer.getJob2().label))
end)

alreadyBoombox = {}

RegisterNetEvent("ryze:boombox")
AddEventHandler("ryze:boombox", function(data)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        if alreadyBoombox[xPlayer.identifier] then
            TriggerClientEvent("esx:showNotification", source, "~r~Vous avez déjà pris une boombox")
            return
        end

        exports.ox_inventory:AddItem(source, "boombox", 1, {
            label = "Boombox",
            description = "Cette boombox appartient à " .. xPlayer.getName(),
            owner = xPlayer.identifier
        })

        alreadyBoombox[xPlayer.identifier] = true
    end
end)

Object = {}

RegisterNetEvent('esx:playerLoaded', function(player, xPlayer, isNew)
    TriggerClientEvent("ryze:sendPacketProps", player, Object)
end)

lib.callback.register('ryze:getProps', function(source, data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        return Object
    else
    end
end)

lib.callback.register('ryze:getPropsById', function(source, data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local data = {}

    if xPlayer then
        for k, v in pairs(Object) do
            if v.identifier == xPlayer.identifier then
                table.insert(data, v)
            end
        end

        return data
    else
    end
end)





RegisterNetEvent("ryze:virer2")
AddEventHandler("ryze:virer2", function(targetIdentifier)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.getJob2().grade_name ~= "boss" then
        TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'êtes pas le chef du service.")
        return
    end

    -- Vérification de l'identifiant reçu

    if not targetIdentifier then
        xPlayer.showNotification("~r~Erreur : Identifiant invalide.")
        return
    end

    local xTarget = ESX.GetPlayerFromIdentifier(targetIdentifier)

    if xTarget then
        xTarget.setJob2("unemployed2", 0)
        xTarget.showNotification("~r~Vous avez été viré de votre groupe !")
        xPlayer.showNotification("~r~Vous avez bien viré " .. xTarget.name .. " de votre groupe")
    else
        MySQL.update("UPDATE users SET job2 = ?, job2_grade = ? WHERE identifier = ?", {
            "unemployed2", 0, targetIdentifier
        }, function(affectedRows)
            if affectedRows and affectedRows > 0 then
                xPlayer.showNotification("~r~Vous avez bien viré cette personne !")
            else
                xPlayer.showNotification("~r~Erreur : Identifiant incorrect ou joueur non trouvé en base.")
            end
        end)
    end
end)

ESX.RegisterServerCallback('ryze:getJob2Players', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.query([[ 
        SELECT users.identifier, users.firstname, users.lastname, users.job2_grade, job2_grades.label 
        FROM users 
        LEFT JOIN job2_grades ON users.job2 = job2_grades.job2_name AND users.job2_grade = job2_grades.grade 
        WHERE users.job2 = ?
    ]], { xPlayer.getJob2().name }, function(result)
        cb(result)
    end)
end)

ESX.RegisterServerCallback('ryze:canRecruitJob2', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        local job2Name = xPlayer.getJob2().name
        MySQL.Async.fetchScalar('SELECT COUNT(*) FROM users WHERE job2 = @job2', {
            ['@job2'] = job2Name
        }, function(count)
            if count and tonumber(count) < 15 then
                cb(true)
            else
                cb(false)
            end
        end)
    else
        cb(false)
    end
end)


lib.callback.register("ryze:createNewProps", function(source, data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        data.identifier = xPlayer.identifier
        table.insert(Object, data)

        return true
    else
        return false
    end
end)

lib.callback.register("ryze:removeProps", function(source, id)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        for k, v in pairs(Object) do
            if v.id == id then
                table.remove(Object, k)
            end
        end
        return Object
    else
        return false
    end
end)


RegisterServerEvent('ddx_vehiclelock:preterkey')
AddEventHandler('ddx_vehiclelock:preterkey', function(target, plate)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local toplate = plate
    local xPlayertarget = ESX.GetPlayerFromId(target)

    MySQL.Async.execute('INSERT INTO open_car (label, value, NB, got, identifier) VALUES (@label, @value, @NB, @got, @identifier)'
        ,
        {
            ['@label']      = 'Cles',
            ['@value']      = toplate,
            ['@NB']         = 2,
            ['@got']        = 'true',
            ['@identifier'] = xPlayertarget.identifier

        },
        function(result)
            TriggerClientEvent('esx:showNotification', xPlayertarget.source, 'Vous avez reçu un double de clé ')
            TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous avez prété votre clé')
        end)

end)

RegisterNetEvent("ryze:deletePropTarget")
AddEventHandler("ryze:deletePropTarget", function(netId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        local job = xPlayer.job.name
        if job == 'police' or job == 'gn' or job == 'municipale' or job == 'ambulance' or job == 'pompier' then
            local entity = NetworkGetEntityFromNetworkId(netId)
            if DoesEntityExist(entity) then
                local model = GetEntityModel(entity)
                local coords = GetEntityCoords(entity)

                DeleteEntity(entity)

                TriggerClientEvent("ryze:decrementPropCount", source, model)

                for k, v in pairs(Object) do
                    if (GetHashKey(v.model) == model or v.model == model) and
                        #(vector3(v.coords.x, v.coords.y, v.coords.z) - coords) < 1.5 then
                        table.remove(Object, k)
                        break
                    end
                end
            end
        else
        end
    end
end)
