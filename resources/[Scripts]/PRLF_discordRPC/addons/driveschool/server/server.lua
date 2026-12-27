local activeExams = {}

local function loadPlayerLicenses(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.query('SELECT `type` FROM `user_licenses` WHERE `owner` = ?', { xPlayer.identifier }, function(result)
        local licenses = {}
        if result then
            for i = 1, #result do
                table.insert(licenses, { type = result[i].type })
            end
        end
        TriggerClientEvent('ryze_driveschool:cl:getLicenses', src, licenses)
    end)
end

RegisterNetEvent('ryze_driveschool:sv:loadLicensesWithRestartScript', function()
    local src = source
    loadPlayerLicenses(src)
end)

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    loadPlayerLicenses(playerId)
end)

AddEventHandler('playerDropped', function()
    local src = source
    if activeExams[src] then
        activeExams[src] = nil
    end
end)

RegisterNetEvent('ryze_driveschool:sv:cancelExam', function()
    local src = source
    if activeExams[src] then
        activeExams[src] = nil
    end
end)

RegisterNetEvent('ryze_driveschool:sv:buyExamPay', function(examData, paymentType)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not examData or not examData.type or not examData.category then return end

    local ped = GetPlayerPed(src)
    if not DoesEntityExist(ped) then return end

    local menuCoords = DriveSchool.Zones["menu"].coords
    local pedCoords = GetEntityCoords(ped)
    if #(pedCoords - menuCoords) > 15.0 then
        TriggerClientEvent('ryze_driveschool:cl:notify', src, "Vous devez être à l'auto-école pour acheter un examen.")
        return
    end

    if activeExams[src] and (os.time() - activeExams[src].startTime) < 900 then
        TriggerClientEvent('ryze_driveschool:cl:notify', src, "Vous avez déjà un examen en cours.")
        return
    end

    local type = examData.type
    local category = examData.category

    local licenseDriveSchool = DriveSchool.Licenses[type] and DriveSchool.Licenses[type][category]
    if not licenseDriveSchool or not licenseDriveSchool.enabled then
        TriggerClientEvent('ryze_driveschool:cl:notify', src, "Cet examen n'est pas disponible.")
        return
    end

    local price = licenseDriveSchool.price or 0
    local hasEnough = false
    local chosenAccount = 'money'

    if paymentType == 'bank' and DriveSchool.PossibleChargeByBank then
        local bankMoney = xPlayer.getAccount('bank') and xPlayer.getAccount('bank').money or 0
        if bankMoney >= price then
            hasEnough = true
            chosenAccount = 'bank'
        elseif xPlayer.getMoney() >= price then
            hasEnough = true
            chosenAccount = 'money'
        end
    else
        if xPlayer.getMoney() >= price then
            hasEnough = true
            chosenAccount = 'money'
        elseif DriveSchool.PossibleChargeByBank and (xPlayer.getAccount('bank') and xPlayer.getAccount('bank').money >= price) then
            hasEnough = true
            chosenAccount = 'bank'
        end
    end

    if not hasEnough then
        TriggerClientEvent('ryze_driveschool:cl:notify', src,
            DriveSchool.Translate['not_enough_cash'] or "Vous n'avez pas assez d'argent.")
        return
    end

    xPlayer.removeAccountMoney(chosenAccount, price)

    -- Inscription de la session d'examen active sur le serveur
    activeExams[src] = {
        type = type,
        category = category,
        examName = licenseDriveSchool.name,
        startTime = os.time()
    }

    TriggerClientEvent('ryze_driveschool:cl:notify', src,
        ("Vous avez payé %s € (%s) pour l'examen."):format(price,
            chosenAccount == 'bank' and 'carte bancaire' or 'espèces'))
    TriggerClientEvent('ryze_driveschool:cl:startExam', src, type, category)
end)


RegisterNetEvent('ryze_driveschool:sv:addLicense', function(passed, examName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not examName then return end

    -- 1. VERIFICATION EXAMEN ACTIF : Le joueur DOIT avoir payé et démarré un examen sur le serveur
    local session = activeExams[src]
    if not session then
        TriggerClientEvent('ryze_driveschool:cl:notify', src, "Action non autorisée : Aucun examen en cours.")
        print(("[SECURITY ANTI-CHEAT] Player %s (%s) tried to trigger addLicense without an active exam!"):format(
            xPlayer.getName(), xPlayer.identifier))
        return
    end

    -- 2. VERIFICATION DU NOM DU PERMIS CORRESPONDANT
    if session.examName ~= examName then
        activeExams[src] = nil
        TriggerClientEvent('ryze_driveschool:cl:notify', src, "Action non autorisée : Type d'examen invalide.")
        print(("[SECURITY ANTI-CHEAT] Player %s (%s) tried to claim license %s but paid for %s!"):format(
            xPlayer.getName(), xPlayer.identifier, tostring(examName), tostring(session.examName)))
        return
    end

    local ped = GetPlayerPed(src)
    local pedCoords = GetEntityCoords(ped)

    -- 3. VERIFICATION DE POSITION (COORDS CHECK)
    if passed then
        if session.type == "Theory" then
            local menuCoords = DriveSchool.Zones["menu"].coords
            if #(pedCoords - menuCoords) > 25.0 then
                activeExams[src] = nil
                TriggerClientEvent('ryze_driveschool:cl:notify', src, "Validation refusée : Vous devez être à l'auto-école.")
                print(("[SECURITY ANTI-CHEAT] Player %s (%s) tried to validate theory exam from illegal position!")
                    :format(xPlayer.getName(), xPlayer.identifier))
                return
            end
        elseif session.type == "Practical" then
            local returnCoords = DriveSchool.Zones["return_vehicle"].coords
            local menuCoords = DriveSchool.Zones["menu"].coords
            local distReturn = #(pedCoords - returnCoords)
            local distMenu = #(pedCoords - menuCoords)

            if distReturn > 35.0 and distMenu > 35.0 then
                activeExams[src] = nil
                TriggerClientEvent('ryze_driveschool:cl:notify', src,
                    "Validation refusée : Vous n'êtes pas au point de retour de l'auto-école.")
                print(("[SECURITY ANTI-CHEAT] Player %s (%s) tried to validate practical exam from illegal position!")
                    :format(xPlayer.getName(), xPlayer.identifier))
                return
            end

            -- 4. VERIFICATION DU TEMPS MINIMUM (ANTI SPEEDHACK / INSTANT TRIGGER)
            local elapsedTime = os.time() - session.startTime
            if elapsedTime < 15 then
                activeExams[src] = nil
                TriggerClientEvent('ryze_driveschool:cl:notify', src, "Validation refusée : Examen réalisé trop rapidement.")
                print(("[SECURITY ANTI-CHEAT] Player %s (%s) finished practical exam in %s seconds!"):format(
                    xPlayer.getName(), xPlayer.identifier, elapsedTime))
                return
            end
        end
    end

    -- Réinitialisation de la session active
    activeExams[src] = nil

    if passed then
        MySQL.query('SELECT 1 FROM `user_licenses` WHERE `type` = ? AND `owner` = ?', { examName, xPlayer.identifier },
            function(result)
                if not result or #result == 0 then
                    MySQL.insert('INSERT INTO `user_licenses` (`type`, `owner`) VALUES (?, ?)',
                        { examName, xPlayer.identifier }, function()
                            if GetResourceState('esx_license') == 'started' then
                                TriggerEvent('esx_license:addLicense', src, examName)
                            end

                            loadPlayerLicenses(src)
                            TriggerClientEvent('ryze_driveschool:cl:notify', src,
                                DriveSchool.Translate['success_practical'] or
                                "Félicitations, vous avez obtenu votre permis !")
                        end)
                else
                    loadPlayerLicenses(src)
                    TriggerClientEvent('ryze_driveschool:cl:notify', src, "Vous possédez déjà ce permis !")
                end
            end)
    else
        TriggerClientEvent('ryze_driveschool:cl:notify', src,
            DriveSchool.Translate['failed_practical'] or "Vous avez échoué à l'examen.")
    end
end)
