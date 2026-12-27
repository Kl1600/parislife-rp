ESX                  = exports['es_extended']:getSharedObject()

local CHEST_MODEL    = GetHashKey('prop_ld_int_safe_01')
local CODE_LENGTH    = 20
local SHOW_HINT_DIST = 2.8
local INTERACT_DIST  = 1.5

local PlayerData     = {}
local activatedDebug = false

Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end
    PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:setJob', function(job)
    PlayerData.job = job
end)

-- =====================================================================
--  ParislifeRP : notifications dNotif
-- =====================================================================
function ChestNotify(msg)
    msg = tostring(msg or ""):gsub("~%a~", "")
    if msg == "" then return end
    if GetResourceState("dNotif") == "started" then
        exports["dNotif"]:SendIconNotif(msg, "Char_Parislife.png", 4000, "BLEU")
    else
        ESX.ShowNotification(msg)
    end
end

RegisterNetEvent("ryze_chest:notify", ChestNotify)

-- Clavier du jeu (gardé pour la confirmation admin « oui / non »)
function NativeKeyboardInput(title, exampleText, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', title)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", exampleText or "", "", "", "", maxLength or 10)
    local status = UpdateOnscreenKeyboard()
    while status ~= 1 and status ~= 2 do
        Citizen.Wait(0)
        status = UpdateOnscreenKeyboard()
    end
    if status == 2 then return nil end
    return GetOnscreenKeyboardResult()
end

-- =====================================================================
--  ParislifeRP : clavier de code PIN (interface html/)
--  Renvoie le code tapé, ou nil si le joueur annule.
-- =====================================================================
local pinPromise = nil

function KeyboardInput(title, exampleText, maxLength, subtitle, digitsOnly)
    if pinPromise then return nil end
    pinPromise = promise.new()
    SendNUIMessage({ action = "pinOpen", title = title, subtitle = subtitle or "", max = maxLength or CODE_LENGTH, digitsOnly = digitsOnly == true })
    SetNuiFocus(true, true)
    local code = Citizen.Await(pinPromise)
    pinPromise = nil
    SetNuiFocus(false, false)
    if type(code) ~= "string" or code == "" then return nil end
    return code
end

RegisterNUICallback("pin_submit", function(data, cb)
    cb("ok")
    if pinPromise then pinPromise:resolve(tostring(data and data.code or "")) end
end)

RegisterNUICallback("pin_cancel", function(_, cb)
    cb("ok")
    if pinPromise then pinPromise:resolve(nil) end
end)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() and pinPromise then SetNuiFocus(false, false) end
end)

function DrawText3D(x, y, z, text)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    SetTextScale(0.3, 0.3)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(sx, sy)
end

local RYZE_CHEST_DEBUG = false

local function GetNearbyChest()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local entity = GetClosestObjectOfType(coords, SHOW_HINT_DIST, CHEST_MODEL, false, false, false)

    if RYZE_CHEST_DEBUG then
        print(('[ryze_chest] entity=%s exists=%s'):format(tostring(entity),
            tostring(entity ~= 0 and DoesEntityExist(entity))))
    end

    if not entity or entity == 0 or not DoesEntityExist(entity) then
        return nil, nil, nil, "aucun prop 'prop_ld_int_safe_01' trouvé dans " .. SHOW_HINT_DIST .. "m"
    end

    if not NetworkGetEntityIsNetworked(entity) then
        return nil, nil, nil, "prop trouvé mais pas networké (entity=" .. entity .. ")"
    end

    local chestId = Entity(entity).state.ryze_chestId

    if not chestId then
        local chests = GlobalState.ryzeChests or {}
        local entityCoords = GetEntityCoords(entity)
        for id, chest in pairs(chests) do
            if #(entityCoords - vector3(chest.coords.x, chest.coords.y, chest.coords.z)) < 1.0 then
                chestId = id
                break
            end
        end
    end

    if RYZE_CHEST_DEBUG then
        print(('[ryze_chest] netId=%s chestId=%s'):format(tostring(NetworkGetNetworkIdFromEntity(entity)),
            tostring(chestId)))
    end

    if not chestId then
        return nil, nil, nil,
            "prop trouvé (entity=" .. entity .. ") mais state bag ryze_chestId vide et non trouvé dans GlobalState"
    end

    local distance = #(coords - GetEntityCoords(entity))
    return entity, chestId, distance
end

local function TryOpenChest(chestId)
    -- ParislifeRP : ancien code avec des lettres -> le propriétaire en choisit un nouveau en chiffres
    if lib.callback.await('ryze_chest:ownerNeedsNewCode', false, chestId) then
        local newCode = KeyboardInput("Nouveau code", "", CODE_LENGTH,
            "Ton ancien code contient des lettres : choisis un code en chiffres (4 minimum)", true)
        if not newCode then return end
        local ok, msg = lib.callback.await('ryze_chest:ownerChangeCode', false, chestId, newCode)
        ChestNotify(ok and ("~g~" .. (msg or "Nouveau code enregistré.")) or ("~r~" .. (msg or "Erreur.")))
        if not ok then return end
        ChestNotify("Utilise désormais ce nouveau code pour ouvrir ton coffre.")
    end

    local code = KeyboardInput("Code du coffre", "", CODE_LENGTH, "Entrez le code pour ouvrir le coffre")
    if not code then return end

    local success, message = lib.callback.await('ryze_chest:checkCode', false, chestId, code)

    if success then
        ChestNotify('Code ~g~correct.')
        ExecuteCommand("me ouvre le coffre")
        ClearPedTasksImmediately()
    else
        ChestNotify(message and ('~r~' .. message) or 'Code ~r~incorrect.')
        ExecuteCommand("me a tenté d'ouvrir le coffre")
        ClearPedTasksImmediately()
    end
end

local function TryPickupChest(chestId)
    local success, message = lib.callback.await('ryze_chest:pickupChest', false, chestId)

    if success then
        ChestNotify('~g~Coffre récupéré !')
    elseif message then
        ChestNotify('~r~' .. message)
    end
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 2000

        if not activatedDebug then
            local entity, chestId, distance, failReason = GetNearbyChest()

            if RYZE_CHEST_DEBUG and failReason then
                print('[ryze_chest] ' .. failReason)
            end

            if entity and distance <= SHOW_HINT_DIST then
                waitTime = 0

                if distance <= INTERACT_DIST then
                    ESX.ShowHelpNotification(
                        '~INPUT_CONTEXT~ Pour accéder au coffre\n~INPUT_DETONATE~ Pour supprimer le coffre (si vous en êtes propriétaire)')

                    if IsControlJustPressed(0, 38) then -- E
                        TryOpenChest(chestId)
                    end

                    if IsControlJustPressed(0, 47) then -- G
                        TryPickupChest(chestId)
                    end
                end
            end
        end

        Citizen.Wait(waitTime)
    end
end)


local BlacklistZones = {
    { coords = vector3(245.617584, -385.358246, 45.152344), radius = 10.0 },
}

local function IsNearBlacklistedZone(coords)
    for _, zone in ipairs(BlacklistZones) do
        local distance = #(coords - zone.coords)
        if distance <= zone.radius then
            return true, math.ceil(zone.radius - distance)
        end
    end
    return false
end

function PlaceChest(coords)
    local blocked, remaining = IsNearBlacklistedZone(coords)
    if blocked then
        ChestNotify("Zone protégée : impossible de placer un coffre ici. Distance restante : ~r~" ..
            remaining .. "~s~m")
        return
    end

    local code = KeyboardInput("Nouveau coffre", "", CODE_LENGTH, "Choisissez le code de votre coffre (chiffres, 4 minimum)", true)
    if not code then return end

    local heading = GetEntityHeading(PlayerPedId())
    local success, message = lib.callback.await('ryze_chest:addChest', false, heading, code)

    if success then
        ChestNotify(message or 'Coffre ajouté avec succès !')
    else
        ChestNotify('~r~' .. (message or "Impossible de placer le coffre."))
    end
end

exports('placeCoffre', function(coords)
    PlaceChest(coords)
end)

RegisterCommand('ryzedebugprops', function()
    local coords = GetEntityCoords(PlayerPedId())
    local pool = GetGamePool('CObject')
    local found = 0

    for _, obj in ipairs(pool) do
        if GetEntityModel(obj) == CHEST_MODEL then
            local dist = #(coords - GetEntityCoords(obj))
            if dist < 20.0 then
                found = found + 1
                local chestId = Entity(obj).state.ryze_chestId
                if not chestId then
                    local chests = GlobalState.ryzeChests or {}
                    local objCoords = GetEntityCoords(obj)
                    for id, chest in pairs(chests) do
                        if #(objCoords - vector3(chest.coords.x, chest.coords.y, chest.coords.z)) < 1.0 then
                            chestId = id .. " (from GlobalState)"
                            break
                        end
                    end
                end

                print(('[ryze_chest][DEBUG] entity=%s dist=%.2f networked=%s netId=%s chestId=%s'):format(
                    obj,
                    dist,
                    tostring(NetworkGetEntityIsNetworked(obj)),
                    tostring(NetworkGetEntityIsNetworked(obj) and NetworkGetNetworkIdFromEntity(obj) or "n/a"),
                    tostring(chestId)
                ))
            end
        end
    end

    print(('[ryze_chest][DEBUG] %d prop(s) "prop_ld_int_safe_01" trouvé(s) dans 20m'):format(found))
end, false)


RegisterNetEvent('ryze_chest:dev')
AddEventHandler('ryze_chest:dev', function(chestList)
    activatedDebug = not activatedDebug

    Citizen.CreateThread(function()
        while activatedDebug do
            Citizen.Wait(0)

            for _, v in pairs(chestList) do
                if v and v.Coords then
                    local distance = #(GetEntityCoords(PlayerPedId()) - vector3(v.Coords.x, v.Coords.y, v.Coords.z))

                    if distance <= 5.0 then
                        DrawMarker(1, v.Coords.x, v.Coords.y, v.Coords.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 2.0,
                            8.0, 255, 0, 0, 50, false, false, 2, true, nil, nil, false)

                        DrawText3D(v.Coords.x, v.Coords.y, v.Coords.z + 1.5,
                            "[~y~Mode DEBUG - Ryzeee !~s~]\n[G] - Supprimer le coffre\n[H] - Modifier le code")

                        DrawText3D(v.Coords.x, v.Coords.y, v.Coords.z + 0.98,
                            ("[~y~Mode DEBUG - Ryzeee !~s~]\nID: %s\nVIP: %s\nCode: %s\nDistance: %.2fm\nPersonne connectée: %s")
                            :format(v.id, v.vip, v.code, distance, v.connected and "Oui" or "Non"))

                        if IsControlJustPressed(0, 47) then -- G
                            local confirm = NativeKeyboardInput("Êtes-vous sûr de vouloir supprimer le coffre ?", "(oui/non)",
                                10)
                            if confirm == "oui" then
                                local success, message = lib.callback.await('ryze_chest:adminDeleteChest', false, v.id)
                                ChestNotify(success and ('~g~' .. (message or "Coffre supprimé.")) or
                                    ('~r~' .. (message or "Échec.")))
                            else
                                ChestNotify("~r~Suppression annulée !")
                            end
                        end

                        if IsControlJustPressed(0, 74) then -- H
                            local newCode = KeyboardInput("Changer le code", "", CODE_LENGTH, "Nouveau code du coffre (admin)")
                            if newCode then
                                local success, message = lib.callback.await('ryze_chest:adminChangeCode', false, v.id,
                                    newCode)
                                ChestNotify(success and ('~g~' .. (message or "Code modifié !")) or
                                    ('~r~' .. (message or "Échec.")))
                            end
                        end
                    end
                end
            end
        end
    end)
end)
