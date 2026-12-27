ESX = exports["es_extended"]:getSharedObject()

function KeyboardInput(TextEntry, ExampleText, MaxStringLenght)
    AddTextEntry('FMMC_KEY_TIP1', TextEntry)

    blockinput = true
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "Somme", ExampleText, "", "", "", MaxStringLenght)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Citizen.Wait(0)
    end

    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Citizen.Wait(500)
        blockinput = false
        return result
    else
        Citizen.Wait(500)
        blockinput = false
        return nil
    end
end

--- MENU ---

local open = false
local mainMenu = RageUI.CreateMenu('', 'TF1')
mainMenu.Closed = function()
    open = false
end


function OpenMenuAccueilJournaliste()
    if open then
        open = false
        RageUI.Visible(mainMenu, false)
        return
    else
        open = true
        RageUI.Visible(mainMenu, true)
        CreateThread(function()
            while open do
                RageUI.IsVisible(mainMenu, function()
                    RageUI.Button("Appeler un Journaliste", nil, { RightLabel = "→" }, not codesCooldown5, {
                        onSelected = function()
                            codesCooldown5 = true
                            TriggerServerEvent('Appel:journaliste')
                            ESX.ShowNotification('~g~Votre message a bien été envoyé aux Journalistes.')
                            Citizen.SetTimeout(5000, function() codesCooldown5 = false end)
                        end
                    })
                end)
                Wait(0)
            end
        end)
    end
end

Citizen.CreateThread(function()
    while true do
        local wait = 1000

        local plyCoords = GetEntityCoords(PlayerPedId(), false)
        local pos = Position.Accueil
        local dist = #(plyCoords - pos)

        if dist <= 2.0 then
            wait = 0
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ ~g~pour parler avec le Secrétaire")
            if IsControlJustPressed(1, 51) then
                OpenMenuAccueilJournaliste()
            end
        end
        Citizen.Wait(wait)
    end
end)


local npc = {
    { hash = "a_m_y_business_02", x = -1083.3657, y = -245.7634, z = 37.7633, a = 210.5991 },
}

Citizen.CreateThread(function()
    for _, item2 in pairs(npc) do
        local hash = GetHashKey(item2.hash)
        while not HasModelLoaded(hash) do
            RequestModel(hash)
            Wait(20)
        end
        ped2 = CreatePed("PED_TYPE_CIVFEMALE", item2.hash, item2.x, item2.y, item2.z - 0.92, item2.a, false, true)
        SetBlockingOfNonTemporaryEvents(ped2, true)
        FreezeEntityPosition(ped2, true)
        SetEntityInvincible(ped2, true)
    end
end)
