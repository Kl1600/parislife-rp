ESX =exports["es_extended"]:getSharedObject()

local PlayerData = {}
local enService = false

local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(10)
    end
end

local function KeyboardInput(title, text, default, maxLen)
    AddTextEntry('FMMC_KEY_TIP1', title or 'Entrée')
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', text or '', default or '', '', '', '', maxLen or 30)

    while UpdateOnscreenKeyboard() == 0 do
        DisableAllControlActions(0)
        Wait(0)
    end

    if GetOnscreenKeyboardResult() then
        local result = GetOnscreenKeyboardResult()
        if result and result ~= '' then
            return result
        end
    end
    return nil
end

-- Petite vérif proximité
local function getClosestPlayer(maxDist)
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    if closestPlayer ~= -1 and closestDistance and closestDistance <= (maxDist or 3.0) then
        return closestPlayer, closestDistance
    end
    return nil, nil
end

local Items, Weapons, BlackMoney = {}, {}, {}

---@param player number Client ID
local function fetchOtherPlayerInventory(player)
    Items, Weapons, BlackMoney = {}, {}, {}

    ESX.TriggerServerCallback('kaitovip:getOtherPlayerData', function(data)
        -- Comptes
        if data.accounts then
            for i = 1, #data.accounts do
                local acc = data.accounts[i]
                if acc.name == 'black_money' and (acc.money or 0) > 0 then
                    BlackMoney[1] = {
                        label    = ESX.Math.Round(acc.money),
                        value    = 'black_money',
                        itemType = 'item_account',
                        amount   = acc.money
                    }
                    break
                end
            end
        end

        -- Inventaire
        if data.inventory then
            for i = 1, #data.inventory do
                local item = data.inventory[i]
                if (item.count or 0) > 0 then
                    Items[#Items + 1] = {
                        label    = item.label,
                        right    = item.count,
                        value    = item.name,
                        itemType = 'item_standard',
                        amount   = item.count
                    }
                end
            end
        end

        -- Armes
        if data.weapons then
            for i = 1, #data.weapons do
                local w = data.weapons[i]
                Weapons[#Weapons + 1] = {
                    label    = ESX.GetWeaponLabel(w.name),
                    value    = w.name,
                    right    = w.ammo or 0,
                    itemType = 'item_weapon',
                    amount   = w.ammo or 0
                }
            end
        end
    end, GetPlayerServerId(player))
end


RegisterNetEvent('renfort:setBlip')
AddEventHandler('renfort:setBlip', function(coords, raison)
	if raison == 'petit' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		PlaySoundFrontend(-1, "OOB_Start", "GTAO_FM_Events_Soundset", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Demande de renfort', 'Demande de renfort demandé.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
		color = 2
	elseif raison == 'importante' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		PlaySoundFrontend(-1, "OOB_Start", "GTAO_FM_Events_Soundset", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Demande de renfort', 'Demande de renfort demandé.\nRéponse: ~g~CODE-3\n~w~Importance: ~o~Importante.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
		color = 47
	elseif raison == 'omgad' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		PlaySoundFrontend(-1, "OOB_Start", "GTAO_FM_Events_Soundset", 1)
		PlaySoundFrontend(-1, "FocusIn", "HintCamSounds", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Demande de renfort', 'Demande de renfort demandé.\nRéponse: ~g~CODE-99\n~w~Importance: ~r~URGENTE !\nDANGER IMPORTANT', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
		PlaySoundFrontend(-1, "FocusOut", "HintCamSounds", 1)
		color = 1
	end
	local blipId = AddBlipForCoord(coords)
	SetBlipSprite(blipId, 161)
	SetBlipScale(blipId, 1.2)
	SetBlipColour(blipId, color)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString('Demande renfort')
	EndTextCommandSetBlipName(blipId)
	Wait(80 * 1000)
	RemoveBlip(blipId)
end)


RegisterNetEvent('gnegneserviceeee')
AddEventHandler('gnegneserviceeee', function(service, nom)
	if service == 'prise' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~p~Prise de service', 'Agent : ~b~'..nom..'\n~w~Code : ~y~10-8\n~w~Information : ~g~Prise de service.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	elseif service == 'fin' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~p~Fin de service', 'Agent : ~b~'..nom..'\n~w~Code : ~y~10-10\n~w~Information : ~r~Fin de service.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	elseif service == 'pause' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Pause de service', 'Agent : ~g~'..nom..'\n~w~Code : ~g~10-6\n~w~Information : ~g~Pause de service.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	elseif service == 'standby' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Mise en standby', 'Agent : ~g~'..nom..'\n~w~Code : ~g~10-12\n~w~Information : ~g~Standby, en attente de dispatch.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	elseif service == 'control' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Control routier', 'Agent : ~g~'..nom..'\n~w~Code : ~g~10-48\n~w~Information : ~g~Control routier en cours.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	elseif service == 'refus' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Refus d\'obtemperer', 'Agent : ~g~'..nom..'\n~w~Code : ~g~10-30\n~w~Information : ~g~Refus d\'obtemperer / Delit de fuite en cours.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	elseif service == 'crime' then
		PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
		ESX.ShowAdvancedNotification('Info Prefecture', '~b~Crime en cours', 'Agent : ~g~'..nom..'\n~w~Code : ~g~10-31\n~w~Information : ~g~Crime en cours / poursuite en cours.', 'CHAR_PREFET', 8)
		Wait(1000)
		PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
	end
end)


local function openGovMenu()
    local mainMenu      = RageUI.CreateMenu('', 'Société: ~b~Prefecture')
    local invMenu       = RageUI.CreateSubMenu(mainMenu, '', 'Fouille citoyen')
    local actionsMenu   = RageUI.CreateSubMenu(mainMenu, '', 'État / Infos')
    local requestMenu   = RageUI.CreateSubMenu(mainMenu, '', 'Demande de renfort')
    local annonceMenu   = RageUI.CreateSubMenu(mainMenu, '', 'Annonce')


    RageUI.Visible(mainMenu, not RageUI.Visible(mainMenu))

    while mainMenu do
        Wait(0)

        RageUI.IsVisible(mainMenu, true, true, true, function()
            RageUI.Checkbox(
    "👔 Prendre son service",
    "Active ou désactive ton service.",
    enService,
    {},
    function(Hovered, Selected, Active, Checked)
        if Selected then
            if Checked and not enService then
                enService = true
                ESX.ShowNotification("~g~Vous prenez votre service.")
                TriggerServerEvent('gouv:service', true) -- (optionnel)
            elseif (not Checked) and enService then
                enService = false
                TriggerServerEvent('gouv:service', false)
            end
        end
    end
)
            RageUI.ButtonWithStyle('⚡ Annonces', nil, {RightLabel = enService and "→→" or "🔒"}, enService, nil, annonceMenu)
            RageUI.ButtonWithStyle('⚡ Infos Prefecture', nil, {RightLabel = enService and "→→" or "🔒"}, enService, nil, actionsMenu)
RageUI.ButtonWithStyle('⚡ Intéraction Citoyen', nil, {RightLabel = enService and "→→" or "🔒"}, enService, function(_, _, sel)
    if sel then
        local p = getClosestPlayer(3.0)
        if not p then
            ESX.ShowNotification('~r~Aucun citoyen à proximité.')
        end
    end
end, invMenu)

            RageUI.ButtonWithStyle('⚡ Demande de renfort', nil, {RightLabel = enService and "→→" or "🔒"}, enService, nil, requestMenu)
        end)

        RageUI.IsVisible(annonceMenu, true, true, true, function()
            RageUI.ButtonWithStyle('⚡ Ouverture', nil, { RightLabel = '→→' }, true, function(_, _, sel)
                if sel then
                    TriggerServerEvent('gouv:sendAnnouncement', 'ouverture')
                    ESX.ShowNotification('~g~Annonce envoyée !')
                end
            end)
            
            RageUI.ButtonWithStyle('⚡ Fermeture', nil, { RightLabel = '→→' }, true, function(_, _, sel)
                if sel then
                    TriggerServerEvent('gouv:sendAnnouncement', 'fermeture')
                    ESX.ShowNotification('~g~Annonce envoyée !')
                end
            end)
            RageUI.ButtonWithStyle('✏️ Rédiger l\'annonce', 'Écrivez votre message personnalisé', { RightLabel = '→→' }, true, function(_, _, sel)
                if sel then
                    local message = KeyboardInput('Annonce', 'Entrez votre message', '', 150)
                    if message and message ~= '' then
                        TriggerServerEvent('gouv:sendAnnouncement', 'custom', message)
                        ESX.ShowNotification('~g~Annonce personnalisée envoyée !')
                    else
                        ESX.ShowNotification('~r~Message invalide')
                    end
                end
            end)
        end)

        RageUI.IsVisible(invMenu, true, true, true, function()
            local closestPlayer = getClosestPlayer(3.0)
            if not closestPlayer then
                RageUI.Separator('~r~Aucun joueur proche')
                return
            end

            fetchOtherPlayerInventory(closestPlayer)

            RageUI.Separator('↓ ~r~Argent non déclaré~s~ ↓')
            for _, v in ipairs(BlackMoney) do
                RageUI.ButtonWithStyle('Argent non déclaré :', nil, { RightLabel = ('~g~%s€'):format(v.label) }, true, function(_, _, sel)
                    if sel then
                        local amount = KeyboardInput('Combien ?', 'Saisir le montant à confisquer', '', 8)
                        amount = tonumber(amount or '0') or 0
                        if amount <= 0 or amount > (v.amount or 0) then
                            RageUI.Popup({ message = '~r~Quantité invalide' })
                        else
                            TriggerServerEvent('kaitovip:confiscatePlayerItem', GetPlayerServerId(closestPlayer), v.itemType, v.value, amount)
                        end
                    end
                end)
            end

            RageUI.Separator('↓ ~r~Objets~s~ ↓')
            for _, v in ipairs(Items) do
                RageUI.ButtonWithStyle(v.label, nil, { RightLabel = ('~g~x%s'):format(v.right) }, true, function(_, _, sel)
                    if sel then
                        local amount = KeyboardInput('Combien ?', 'Saisir la quantité', '', 8)
                        amount = tonumber(amount or '0') or 0
                        if amount <= 0 or amount > (v.amount or 0) then
                            RageUI.Popup({ message = '~r~Quantité invalide' })
                        else
                            TriggerServerEvent('kaitovip:confiscatePlayerItem', GetPlayerServerId(closestPlayer), v.itemType, v.value, amount)
                        end
                    end
                end)
            end

            RageUI.Separator('↓ ~r~Armes~s~ ↓')
            for _, v in ipairs(Weapons) do
                RageUI.ButtonWithStyle(v.label, nil, { RightLabel = ('avec ~g~%d ~s~balle(s)'):format(v.right) }, true, function(_, _, sel)
                    if sel then
                        local amount = KeyboardInput('Combien ?', 'Saisir munitions à confisquer', '', 8)
                        amount = tonumber(amount or '0') or 0
                        if amount < 0 or amount > (v.amount or 0) then
                            RageUI.Popup({ message = '~r~Quantité invalide' })
                        else
                            TriggerServerEvent('kaitovip:confiscatePlayerItem', GetPlayerServerId(closestPlayer), v.itemType, v.value, amount)
                        end
                    end
                end)
            end
        end)

        RageUI.IsVisible(actionsMenu, true, true, true, function()
            local function stateButton(lbl, code)
                RageUI.ButtonWithStyle(lbl, nil, {}, true, function(_, _, sel)
                    if sel then
                        TriggerServerEvent('gnegneservice', code)
                    end
                end)
            end

            stateButton('⭐ Prise de service',     'prise')
            stateButton('⭐ Fin de service',       'fin')
            stateButton('⭐ Pause de service',     'pause')
            stateButton('⭐ Standby',              'standby')
            stateButton('⭐ Contrôle en cours',    'control')
            stateButton('⭐ Refus d\'obtempérer',  'refus')
            stateButton('⭐ Crime en cours',       'crime')
        end)

        RageUI.IsVisible(requestMenu, true, true, true, function()
            local function sendReinforcement(raison)
                local playerPed = PlayerPedId()
                local coords    = GetEntityCoords(playerPed)
                TriggerServerEvent('renfortkaito', coords, raison, GetPlayerName(PlayerId()))
            end

            RageUI.ButtonWithStyle('⭐ Petite demande',  nil, {}, true, function(_, _, sel) if sel then sendReinforcement('petit')      end end)
            RageUI.ButtonWithStyle('⭐ Moyenne demande', nil, {}, true, function(_, _, sel) if sel then sendReinforcement('importante') end end)
            RageUI.ButtonWithStyle('⭐ Grosse demande',  nil, {}, true, function(_, _, sel) if sel then sendReinforcement('omgad')      end end)
        end)


        if not RageUI.Visible(mainMenu)
            and not RageUI.Visible(invMenu)
            and not RageUI.Visible(actionsMenu)
            and not RageUI.Visible(requestMenu)
            and not RageUI.Visible(annonceMenu)
        then
            mainMenu = RMenu:DeleteType(mainMenu, true)
            break
        end
    end
end


Keys.Register('F6', 'Gouv', 'Ouvrir le Menu Prefecture', function()
    local playerData = ESX.GetPlayerData()
    if playerData.job and playerData.job.name == 'gouv' then
        openGovMenu()
    end
end)


RegisterNetEvent('gouv:receiveAnnouncement')
AddEventHandler('gouv:receiveAnnouncement', function(type, customMsg, senderName)
    local message = ''
    local title = '~b~Prefecture'
    
    if type == 'ouverture' then
        PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
        PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", 1)
        message = 'Le ~g~Prefecture~s~ est désormais ~g~OUVERT~s~.\n\nN\'hésitez pas à vous présenter pour vos démarches administratives.'
        Wait(1000)
        PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
        
    elseif type == 'fermeture' then
        PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
        message = 'Le ~r~Prefecture~s~ est désormais ~r~FERMÉ~s~.\n\nMerci de revenir ultérieurement.'
        Wait(1000)
        PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
        
    elseif type == 'custom' then
        PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
        message = customMsg or 'Annonce du Prefecture'
        Wait(1000)
        PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
    end
    
    ESX.ShowAdvancedNotification('Annonce', title, message, 'CHAR_PREFET', 9)
end)
