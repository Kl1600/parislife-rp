ESX = exports.es_extended:getSharedObject()

KeyboardInput = function(TextEntry, ExampleText, MaxStringLenght)
    -- Remplacement de l'ancien clavier natif (DisplayOnscreenKeyboard/
    -- UpdateOnscreenKeyboard) par une fenêtre NUI : sur ce build FXServer,
    -- la validation (Entrée) du clavier natif ne se déclenchait jamais,
    -- laissant la fenêtre ouverte indéfiniment. Ce remplacement garde le
    -- même nom de fonction et le même contrat (retourne le texte saisi,
    -- ou nil si annulé) donc aucun appelant n'a besoin de changer.
    --
    -- IMPORTANT : on utilise une boucle Citizen.Wait(0) (comme l'ancien
    -- clavier natif), PAS Citizen.Await/promise. RageUI appelle ces
    -- callbacks depuis un contexte qui ne supporte pas correctement la
    -- suspension par promesse (le thread du menu se retrouvait abandonné
    -- après l'attente, laissant "menu_IsOpen_bool" bloqué à true).
    local resultReady = false
    local resultValue = nil

    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openInput", label = TextEntry, placeholder = ExampleText, maxLength = MaxStringLenght })

    RegisterNUICallback('inputResult', function(data, cb)
        SetNuiFocus(false, false)
        SendNUIMessage({ action = "closeInput" })
        resultValue = data.value
        resultReady = true
        cb('ok')
    end)

    while not resultReady do
        Citizen.Wait(0)
    end

    Citizen.Wait(350) -- anti-spam + laisse le temps au focus NUI de bien se libérer
                      -- avant qu'un éventuel second appel enchaîné (ex: jail :
                      -- raison puis durée) ne rouvre la fenêtre tout de suite.

    if resultValue == nil or resultValue == "" then
        return nil
    end
    return resultValue
end

function getcolor(code)
    if code == "~r~" then
        return "Rouge"
    elseif code == "~g~" then
        return "Vert"
    elseif code == "~b~" then
        return "Bleu"
    elseif code == "~d~" then
        return "Bleu foncé"
    elseif code == "~y~" then
        return "Jaune"
    elseif code == "~p~" then
        return "Violet"
    elseif code == "~o~" then
        return "Orange"
    elseif code == "~c~" then
        return "Gris clair"
    elseif code == "~u~" then
        return "Noir"
    else
        return "Blanc"
    end
end

RegisterNetEvent("cfx-admin-popup")
AddEventHandler("cfx-admin-popup", function(text)
    ShowNotification(text)
end)

function count_table(table)
    if not table then return 0 end
    local count = 0
    for k, v in pairs(table) do
        count = count + 1
    end
    return count
end

function ShowNotification(text)
    WolfNotify(text)
end

function GetPlayers()
    local players = {}
    for i = 0, 18500 do
        if NetworkIsPlayerActive(i) then
            table.insert(players, i)
        end
    end
    return players
end

function filterText(sourceText, filter)
    if sourceText and filter then
        -- Convertir les deux textes en minuscules pour une comparaison insensible à la casse
        local lowercaseSourceText = string.lower(sourceText)
        local lowercaseFilter = string.lower(filter)

        -- Calculer la longueur du mot filtré et déterminer la limite minimale pour correspondre à 50%
        local filterLength = string.len(lowercaseFilter)
        local matchLimit = math.ceil(filterLength * 0.5)

        -- Vérifier si au moins 50% du mot filtré est présent dans le texte source
        local matchCount = 0
        for i = 1, filterLength do
            local letter = string.sub(lowercaseFilter, i, i)
            if string.find(lowercaseSourceText, letter, 1, true) then
                matchCount = matchCount + 1
            end
        end

        if matchCount >= matchLimit then
            return true -- Au moins 50% du mot filtré a été trouvé dans le texte source
        end
    end

    return false -- Le filtre n'a pas été trouvé dans le texte source ou n'a pas atteint le seuil minimum
end

function regexEscape(str)
    return str:gsub("[%(%)%.%%%+%-%*%?%[%^%$%]]", "%%%1")
end

string.replace = function(str, this, that)
    return str:gsub(regexEscape(this), that)
end

RegisterNetEvent("wolf:tonculrose", function(token)
    currentToken = token
end)
TriggerServerEvent("wolf:tonculrose")

exports("GetAllFunction", function(event, ...)
    while (not currentToken) do
        Wait(5)
        --print("Awaiting first token")
    end
    while (currentToken == oldToken) do
        Wait(5)
        --print("Awaiting new token")
    end
    NiqueBienTaMere = TriggerServerEvent
    NiqueBienTaMere(event, currentToken, ...)
    oldToken = currentToken
end)
