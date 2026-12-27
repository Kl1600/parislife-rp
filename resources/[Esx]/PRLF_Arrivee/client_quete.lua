-- =====================================================================
--  PRLF_Arrivee - quête de bienvenue (client)
--  Affiche le panneau, le GPS, les marqueurs et les dialogues du guide.
-- =====================================================================
local RES = 'prlf_quete' -- préfixe des événements de la quête
local Steps = QueteConfig.Steps

local current = nil      -- { index, total, name, step }
local blip = nil
local panelVisible = true
local reachedSent = 0    -- anti-spam de l'événement « arrivé »
local choiceOpen = false

local function Fmt(text, name)
    return (tostring(text or ''):gsub('{name}', name or ''))
end

local function Notify(msg)
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(msg, 6000, QueteConfig.NotifSubtitle or 'Quête')
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(msg)
        EndTextCommandThefeedPostTicker(false, true)
    end
end

local function RemoveQuestBlip()
    if blip and DoesBlipExist(blip) then
        SetBlipRoute(blip, false)
        RemoveBlip(blip)
    end
    blip = nil
end

local function SetQuestBlip(coords, label)
    RemoveQuestBlip()
    if not coords then return end
    blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 280)
    SetBlipColour(blip, 3)
    SetBlipScale(blip, 0.95)
    SetBlipRoute(blip, true)
    SetBlipRouteColour(blip, 3)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label or 'Quête')
    EndTextCommandSetBlipName(blip)
end

local function StepTarget(step)
    return step.coords or step.gps
end

local function SendPanel(extra)
    if not current then return end
    local step = current.step
    local msg = {
        action = 'quete_panel',
        visible = panelVisible,
        title = QueteConfig.Title,
        index = current.index,
        total = current.total,
        stepTitle = step.title,
        objective = Fmt(step.objective, current.name),
        hint = step.hint and Fmt(step.hint, current.name) or nil,
        reward = step.rewardText,
        skip = QueteConfig.AllowSkip,
        key = QueteConfig.ToggleKey,
    }
    if extra then for k, v in pairs(extra) do msg[k] = v end end
    SendNUIMessage(msg)
end

local function RewardText(reward)
    if type(reward) ~= 'table' then return nil end
    local parts = {}
    if (reward.bank or 0) > 0 then parts[#parts + 1] = reward.bank .. ' €' end
    if (reward.money or 0) > 0 then parts[#parts + 1] = reward.money .. ' € liquide' end
    for _, it in ipairs(reward.items or {}) do parts[#parts + 1] = (it.count or 1) .. 'x ' .. (it.label or it.name) end
    if #parts == 0 then return nil end
    return table.concat(parts, ' + ')
end

local function ShowDialogue(text)
    SendNUIMessage({
        action = 'quete_dialogue',
        name = QueteConfig.Guide.name,
        role = QueteConfig.Guide.role,
        text = text,
    })
    PlaySoundFrontend(-1, 'Text_Arrive_Tone', 'Phone_SoundSet_Default', true)
end

local function OpenChoice()
    if choiceOpen or not current then return end
    choiceOpen = true
    local list = {}
    for _, c in ipairs(current.step.choices or {}) do
        list[#list + 1] = { id = c.id, label = c.label, text = c.text }
    end
    SendNUIMessage({ action = 'quete_choice', title = current.step.title, text = Fmt(current.step.objective, current.name), choices = list })
    SetNuiFocus(true, true)
end

local function CloseChoice()
    if not choiceOpen then return end
    choiceOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'quete_closeChoice' })
end

local function StopQuest()
    current = nil
    RemoveQuestBlip()
    CloseChoice()
    SendNUIMessage({ action = 'quete_hide' })
end

-- ---------------------------------------------------------------------
--  Événements du serveur
-- ---------------------------------------------------------------------
RegisterNetEvent(RES .. ':state', function(s)
    local step = Steps[s.index]
    if not step then return end
    step.rewardText = step.rewardText or RewardText(step.reward)
    current = { index = s.index, total = s.total, name = s.name, step = step }
    reachedSent = 0

    SetQuestBlip(StepTarget(step), step.title)
    SendPanel({ progress = false })

    if s.showDialogue and step.dialogue then
        ShowDialogue(Fmt(step.dialogue, s.name))
    end
    if step.type == 'choice' then
        SetTimeout(4000, OpenChoice)
    end
end)

RegisterNetEvent(RES .. ':progress', function(text)
    SendNUIMessage({ action = 'quete_progress', text = text })
end)

RegisterNetEvent(RES .. ':stepDone', function(index, summary)
    PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', true)
    RemoveQuestBlip()
    local step = Steps[index]
    SendNUIMessage({ action = 'quete_stepDone', title = step and step.title or '', reward = summary })
    if summary then Notify('Étape réussie ! Récompense : ' .. summary) end
end)

RegisterNetEvent(RES .. ':choiceText', function(text)
    CloseChoice()
    if text then ShowDialogue(text) end
end)

RegisterNetEvent(RES .. ':finished', function(name)
    PlaySoundFrontend(-1, 'PROPERTY_PURCHASE', 'HUD_AWARDS', true)
    RemoveQuestBlip()
    CloseChoice()
    current = nil
    SendNUIMessage({ action = 'quete_finished', text = Fmt(QueteConfig.FinishText, name) })
end)

RegisterNetEvent(RES .. ':stop', StopQuest)
RegisterNetEvent(RES .. ':notify', Notify)

-- ---------------------------------------------------------------------
--  Boucle : distance, marqueur, arrivée
-- ---------------------------------------------------------------------
local function DrawHelp(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

CreateThread(function()
    local lastDist = -1
    while true do
        local wait = 500
        if current then
            local step = current.step
            local target = StepTarget(step)
            if target then
                local ped = PlayerPedId()
                local dist = #(GetEntityCoords(ped) - target)
                local d = math.floor(dist)
                if d ~= lastDist then
                    lastDist = d
                    SendNUIMessage({ action = 'quete_distance', meters = d })
                end

                if (step.type == 'goto' or step.type == 'interact') and step.coords then
                    local radius = step.radius or 4.0
                    if dist < 60.0 then
                        wait = 0
                        DrawMarker(1, target.x, target.y, target.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                            radius * 2.0, radius * 2.0, 0.6, 30, 64, 255, 90, false, false, 2, false, nil, nil, false)
                    end
                    if dist < radius then
                        local now = GetGameTimer()
                        if step.type == 'goto' then
                            if now - reachedSent > 3000 then
                                reachedSent = now
                                TriggerServerEvent(RES .. ':reached', current.index)
                            end
                        else
                            DrawHelp('Appuie sur ~INPUT_CONTEXT~ pour valider l\'étape')
                            if IsControlJustReleased(0, 38) and now - reachedSent > 3000 then
                                reachedSent = now
                                TriggerServerEvent(RES .. ':reached', current.index)
                            end
                        end
                    end
                end
            elseif lastDist ~= -2 then
                lastDist = -2
                SendNUIMessage({ action = 'quete_distance', meters = false })
            end
        end
        Wait(wait)
    end
end)

-- ---------------------------------------------------------------------
--  NUI
-- ---------------------------------------------------------------------
RegisterNUICallback('queteChoice', function(data, cb)
    cb('ok')
    if not current or current.step.type ~= 'choice' then return CloseChoice() end
    TriggerServerEvent(RES .. ':choice', current.index, data.id)
end)

-- ---------------------------------------------------------------------
--  Commandes
-- ---------------------------------------------------------------------
RegisterCommand('quete', function()
    if not current then
        Notify("Tu n'as pas de quête en cours.")
        return
    end
    panelVisible = not panelVisible
    SendPanel()
end, false)
RegisterKeyMapping('quete', 'Afficher / cacher la quête', 'keyboard', QueteConfig.ToggleKey or 'K')

-- position actuelle, pour remplir les coordonnées de config.lua
RegisterCommand('quetepos', function()
    local c = GetEntityCoords(PlayerPedId())
    local txt = ('vector3(%.2f, %.2f, %.2f)'):format(c.x, c.y, c.z)
    print('[PRLF_Arrivee/quête] ' .. txt)
    TriggerEvent('chat:addMessage', { args = { 'Position', txt } })
end, false)

-- démarrage : appelé par client.lua à la fin de la vidéo d'intro
AddEventHandler(RES .. ':begin', function()
    TriggerServerEvent(RES .. ':begin')
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    RemoveQuestBlip()
    if choiceOpen then SetNuiFocus(false, false) end
end)
