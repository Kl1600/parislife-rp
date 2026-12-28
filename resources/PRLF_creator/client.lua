savePromise = nil
visible = false
local customCam = nil
local isCameraActive = false
local cameraDistance = 1.0
local minDistance = 1.0
local maxDistance = 2.5

local cameraPosition = nil
local cameraTarget = nil


function CreateCustomCam()
    if customCam and DoesCamExist(customCam) then
        DestroyCam(customCam, true)
    end

    customCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)

    SetCamActive(customCam, true)
    RenderScriptCams(true, true, 500, true, true)

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)

    local radHeading = math.rad(heading + 90.0)
    local offsetX = cameraDistance * math.cos(radHeading)
    local offsetY = cameraDistance * math.sin(radHeading)

    cameraPosition = vector3(playerCoords.x + offsetX, playerCoords.y + offsetY, playerCoords.z + 0.6)
    cameraTarget = vector3(playerCoords.x, playerCoords.y, playerCoords.z + 0.6)

    SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
    PointCamAtCoord(customCam, cameraTarget.x, cameraTarget.y, cameraTarget.z)

    return customCam
end

function UpdateCameraZoom(zoomDirection)
    if not customCam or not DoesCamExist(customCam) or not cameraPosition or not cameraTarget then
        return
    end

    local direction = vector3(
        cameraTarget.x - cameraPosition.x,
        cameraTarget.y - cameraPosition.y,
        cameraTarget.z - cameraPosition.z
    )

    local length = math.sqrt(direction.x ^ 2 + direction.y ^ 2 + direction.z ^ 2)
    direction = vector3(direction.x / length, direction.y / length, direction.z / length)

    cameraDistance = cameraDistance + (zoomDirection * 0.5)

    if cameraDistance < minDistance then
        cameraDistance = minDistance
    elseif cameraDistance > maxDistance then
        cameraDistance = maxDistance
    end

    cameraPosition = vector3(
        cameraTarget.x - direction.x * cameraDistance,
        cameraTarget.y - direction.y * cameraDistance,
        cameraTarget.z - direction.z * cameraDistance
    )

    SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
end

function DestroyCustomCam()
    if customCam and DoesCamExist(customCam) then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(customCam, true)
        customCam = nil
    end

    cameraPosition = nil
    cameraTarget = nil
end

CreateThread(function()
    while true do
        if isCameraActive and customCam then
            if Config.PlayerPed.Animation.PlayAnimation then
                RequestAnimDict(Config.PlayerPed.Animation.dict)
                while not HasAnimDictLoaded(Config.PlayerPed.Animation.dict) do
                    Wait(100)
                end
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

function PlayPlayerAnimation()
    local playerPed = PlayerPedId()
    if Config.PlayerPed.Animation.PlayAnimation then
        RequestAnimDict(Config.PlayerPed.Animation.dict)
        while not HasAnimDictLoaded(Config.PlayerPed.Animation.dict) do
            Wait(100)
        end
        TaskPlayAnim(playerPed, Config.PlayerPed.Animation.dict, Config.PlayerPed.Animation.anim, 8.0, -8, -1, 1, 0,
            false, false, false)
    end
end

function ForceAnimation()
    local playerPed = PlayerPedId()
    if IsEntityPlayingAnim(playerPed, Config.PlayerPed.Animation.dict, Config.PlayerPed.Animation.anim, 3) then
        TaskPlayAnim(playerPed, Config.PlayerPed.Animation.dict, Config.PlayerPed.Animation.anim, 8.0, -8, -1, 1, 0,
            false, false, false)
    end
end

-- ParislifeRP : charge bien le décor avant d'y placer le joueur
local function LoadCreatorScene(c)
    RequestCollisionAtCoord(c.x, c.y, c.z)
    local interior = GetInteriorAtCoords(c.x, c.y, c.z)
    if interior ~= 0 then
        PinInteriorInMemory(interior)
        local t = GetGameTimer()
        while not IsInteriorReady(interior) and GetGameTimer() - t < 5000 do Wait(50) end
    end
    local t = GetGameTimer()
    while not HasCollisionLoadedAroundEntity(PlayerPedId()) and GetGameTimer() - t < 5000 do
        RequestCollisionAtCoord(c.x, c.y, c.z)
        Wait(50)
    end
end

-- ParislifeRP : HUD et mini-carte masqués pendant la création
local function HideHudWhileCreating()
    TriggerEvent('prlf_hud:cinema', true) -- HUD Parislife (PRLF_HUDF)
    CreateThread(function()
        local tick = 0
        while visible do
            HideHudAndRadarThisFrame()
            -- ParislifeRP : le personnage reste visible pendant toute la création
            -- (un mode invisible resté actif, ex. staff wolf-admin / spectate, le cachait après un wype)
            tick = tick + 1
            if tick >= 15 then
                tick = 0
                local ped = PlayerPedId()
                if not IsEntityVisible(ped) then SetEntityVisible(ped, true, false) end
                if GetEntityAlpha(ped) < 255 then ResetEntityAlpha(ped) end
                NetworkSetEntityInvisibleToNetwork(ped, false)
                SetLocalPlayerVisibleLocally(true)
            end
            Wait(0)
        end
        TriggerEvent('prlf_hud:cinema', false)
    end)
end

function Creator_Open()
    TriggerEvent('player:loadCharacter', { sex = 0, skin = { pedModel = "mp_m_freemode_01" } })

    -- ParislifeRP : photos des têtes des parents (textures du jeu, affichées dans l'interface)
    RequestStreamedTextureDict('char_creator_portraits', false)
    local tStart = GetGameTimer()
    while not HasStreamedTextureDictLoaded('char_creator_portraits') and GetGameTimer() - tStart < 3000 do Wait(10) end

    DoScreenFadeOut(300)
    while not IsScreenFadedOut() do Wait(50) end
    SetEntityCoords(PlayerPedId(), Config.Utils.Coords.x, Config.Utils.Coords.y, Config.Utils.Coords.z, false, false, false, false)
    LoadCreatorScene(Config.Utils.Coords)

    -- ParislifeRP : pose le personnage au sol (sinon il flotte, la tête dans le plafond)
    do
        local c = Config.Utils.Coords
        local found, groundZ = false, 0.0
        for _ = 1, 20 do
            found, groundZ = GetGroundZFor_3dCoord(c.x, c.y, c.z + 0.5, false)
            if found then break end
            Wait(50)
        end
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, false)
        if found then
            SetEntityCoordsNoOffset(ped, c.x, c.y, groundZ + 1.0, false, false, false)
        else
            -- au pire, on laisse le jeu le poser au sol
            SetPedCoordsKeepVehicle(ped, c.x, c.y, c.z)
            PlaceObjectOnGroundProperly(ped)
            Wait(300)
        end
        SetEntityHeading(ped, c.w)
        Config.Utils._groundCoords = GetEntityCoords(ped)
    end

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    -- Coords est un vector4 (x, y, z, heading) : on ne compare que la position
    local c = Config.Utils.Coords
    local distance = #(playerCoords - vector3(c.x, c.y, c.z))
    if distance > 3 then
        local g = Config.Utils._groundCoords or vector3(Config.Utils.Coords.x, Config.Utils.Coords.y, Config.Utils.Coords.z)
        SetEntityCoordsNoOffset(playerPed, g.x, g.y, g.z, false, false, false)
        SetEntityHeading(playerPed, Config.Utils.Coords.w)
    end

    visible = not visible

    if visible then
        FreezeEntityPosition(PlayerPedId(), true)
        CreateCustomCam()
        HideHudWhileCreating()
        DoScreenFadeIn(600)


        DisableControlAction(0, 30, true) -- Mouvement
        DisableControlAction(0, 31, true) -- Mouvement
        DisableControlAction(0, 32, true) -- W
        DisableControlAction(0, 33, true) -- S
        DisableControlAction(0, 34, true) -- A
        DisableControlAction(0, 35, true) -- D

        PlayPlayerAnimation()

        if Config.Utils.Scaleforms.UseScaleForm then
            ShowCameraInstructions()
        end
    else
        DestroyCustomCam()

        HideCameraInstructions()
        DoScreenFadeIn(300)
    end

    local hairNumber = GetNumberOfPedDrawableVariations(playerPed, 2)
    local beardNumber = GetNumHeadOverlayValues(1)
    local eyeColorNumber = GetPedEyeColor(playerPed)
    local eyeBrowsNumber = GetNumHeadOverlayValues(2)
    local poilsTorseNumber = GetNumHeadOverlayValues(10)
    local imperfectionsNumber = GetNumHeadOverlayValues(11)
    local rougealevremax = GetNumHeadOverlayValues(8)

    if not visible then
        SendNUIMessage({ type = 'hideMenu' })
        SetNuiFocus(false, false)
        return
    end

    SendNUIMessage({
        type = 'showMenu',
        visible = visible,
        parents = (function()
            local f, m = PRLF_ParentLists()
            return { fathers = f, mothers = m }
        end)(),
        apparence = {
            hairs = hairNumber,
            beards = beardNumber,
            eyeColor = eyeColorNumber,
            eyeBrows = eyeBrowsNumber,
            poilsTorse = poilsTorseNumber,
            imperfections = imperfectionsNumber,
            rougealevremax = rougealevremax
        },
        Cloths = Config.UI.Cloths
    })
    SetNuiFocus(visible, visible)
end

RegisterNUICallback('close', function(data, cb)
    SendNUIMessage({ type = 'hideMenu' })
    TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
    visible = false
    SetNuiFocus(visible, visible)
    DestroyCustomCam()
    HideCameraInstructions()
    local playerPed = PlayerPedId()
    ClearPedTasksImmediately(playerPed)
    FreezeEntityPosition(playerPed, false)
    cb('ok')
end)

RegisterNUICallback('Identity', function(data, cb)
    if data.sex then
        local pedModel = (data.sex == 'homme') and 'mp_m_freemode_01' or 'mp_f_freemode_01'
        local sex = (data.sex == 'homme') and 0 or 1
        TriggerEvent('player:loadCharacter', { sex = sex, skin = { pedModel = pedModel } })

        SendNUIMessage({
            type = 'updateDatas',
            apparence = {
                hairs = GetNumberOfPedDrawableVariations(PlayerPedId(), 2),
                beards = GetNumHeadOverlayValues(1),
                eyeColor = GetPedEyeColor(PlayerPedId()),
                eyeBrows = GetNumHeadOverlayValues(2),
                poilsTorse = GetNumHeadOverlayValues(10),
                imperfections = GetNumHeadOverlayValues(11),
                rougealevremax = GetNumHeadOverlayValues(8)
            }
        })

        PlayPlayerAnimation()
    end
    cb('ok')
end)

-- ParislifeRP : application d'une tenue complète (format skinchanger)
local clothComponents = {
    tshirt = 8, torso = 11, decals = 10, pants = 4, shoes = 6,
    mask = 1, bproof = 9, chain = 7, bags = 5,
}
local clothProps = { helmet = 0, glasses = 1, ears = 2 }

-- valeurs par défaut quand une tenue ne précise pas un élément
-- (évite de garder les lunettes / le chapeau de la tenue précédente)
local clothDefaults = {
    tshirt_1 = 15, tshirt_2 = 0, decals_1 = 0, decals_2 = 0,
    mask_1 = 0, mask_2 = 0, bproof_1 = 0, bproof_2 = 0,
    chain_1 = 0, chain_2 = 0, bags_1 = 0, bags_2 = 0,
    helmet_1 = -1, helmet_2 = 0, glasses_1 = -1, glasses_2 = 0, ears_1 = -1, ears_2 = 0,
}

local function applyOutfit(ped, outfit)
    local function val(key)
        if outfit[key] ~= nil then return tonumber(outfit[key]) end
        return clothDefaults[key]
    end

    for key, comp in pairs(clothComponents) do
        local drawable = val(key .. "_1")
        if drawable then
            SetPedComponentVariation(ped, comp, drawable, val(key .. "_2") or 0, 2)
        end
    end

    if outfit.arms then
        SetPedComponentVariation(ped, 3, tonumber(outfit.arms), tonumber(outfit.arms_2) or 0, 2)
    end

    for key, prop in pairs(clothProps) do
        local drawable = val(key .. "_1")
        if drawable == nil or drawable < 0 then
            ClearPedProp(ped, prop)
        else
            SetPedPropIndex(ped, prop, drawable, val(key .. "_2") or 0, true)
        end
    end
end

RegisterNUICallback('Clothes', function(data, cb)
    local cloth = data and data.cloth
    if type(cloth) == "table" then
        local playerPed = PlayerPedId()
        if cloth.torso_1 or cloth.pants_1 or cloth.shoes_1 then
            applyOutfit(playerPed, cloth) -- tenue complète
        else
            -- ancien format (top / pants / shoes)
            if cloth.top then SetPedComponentVariation(playerPed, 11, cloth.top, 0, 2) end
            if cloth.pants then SetPedComponentVariation(playerPed, 4, cloth.pants, 0, 2) end
            if cloth.shoes then SetPedComponentVariation(playerPed, 6, cloth.shoes, 0, 2) end
        end
    end
    cb('ok')
end)

RegisterNUICallback('startCameraControl', function(data, cb)
    isCameraActive = true
    cb({})
end)

RegisterNUICallback('stopCameraControl', function(data, cb)
    isCameraActive = false
    cb({})
end)

RegisterNUICallback('updateCameraPosition', function(data, cb)
    if isCameraActive then
        local deltaX = data.deltaX
        local playerPed = PlayerPedId()

        if playerPed ~= 0 then
            local heading = GetEntityHeading(playerPed)
            SetEntityHeading(playerPed, heading + deltaX * 0.1)
        end
    end
    cb({})
end)

RegisterNUICallback('mouseWheel', function(data, cb)
    if isCameraActive then
        local zoomDirection = data.deltaY > 0 and 1 or -1

        UpdateCameraZoom(zoomDirection)
    end
    cb({})
end)

RegisterNetEvent('player:loadCharacter')
AddEventHandler('player:loadCharacter', function(characterData)
    local playerId = PlayerId()
    local model = GetHashKey(characterData.skin.pedModel)

    if not IsModelInCdimage(model) then
        print("Erreur: Modèle invalide - " .. characterData.skin.pedModel)
        return
    end

    FreezeEntityPosition(PlayerPedId(), true)

    local health = GetEntityHealth(PlayerPedId())
    local armor = GetPedArmour(PlayerPedId())
    local coords = GetEntityCoords(PlayerPedId())
    local heading = GetEntityHeading(PlayerPedId())

    local cameraPosBackup = nil
    local cameraTargetBackup = nil
    if customCam and DoesCamExist(customCam) and cameraPosition and cameraTarget then
        cameraPosBackup = vector3(cameraPosition.x, cameraPosition.y, cameraPosition.z)
        cameraTargetBackup = vector3(cameraTarget.x, cameraTarget.y, cameraTarget.z)
    end

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 5000 do
        Wait(100)
        timeout = timeout + 100
    end

    if not HasModelLoaded(model) then
        print("Erreur: Impossible de charger le modèle - " .. characterData.skin.pedModel)
        FreezeEntityPosition(PlayerPedId(), false)
        return
    end

    SetPlayerInvincible(playerId, true)

    SetPlayerModel(playerId, model)
    SetModelAsNoLongerNeeded(model)

    local playerPed = PlayerPedId()

    FreezeEntityPosition(playerPed, true)

    SetEntityCollision(playerPed, false, false)
    SetEntityHasGravity(playerPed, false)

    SetEntityCoordsNoOffset(playerPed, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(playerPed, heading)
    SetEntityHealth(playerPed, health)
    SetPedArmour(playerPed, armor)

    SetPedDefaultComponentVariation(playerPed)
    ClearPedDecorations(playerPed)
    ClearAllPedProps(playerPed)

    local sex = GetEntityArchetypeName(PlayerPedId()) == "mp_m_freemode_01" and "male" or "female"
    SetPedComponentVariation(playerPed, 3, Config.PlayerPed.ClothsSpawn[sex].arms, 0, 2)
    SetPedComponentVariation(playerPed, 11, Config.PlayerPed.ClothsSpawn[sex].torse, 0, 2)
    SetPedComponentVariation(playerPed, 4, Config.PlayerPed.ClothsSpawn[sex].pants, 0, 2)
    SetPedComponentVariation(playerPed, 5, Config.PlayerPed.ClothsSpawn[sex].hands, 0, 2)
    SetPedComponentVariation(playerPed, 6, Config.PlayerPed.ClothsSpawn[sex].shoes, 0, 2)
    SetPedComponentVariation(playerPed, 8, Config.PlayerPed.ClothsSpawn[sex].accessories, 0, 2)
    SetPedComponentVariation(playerPed, 2, Config.PlayerPed.ClothsSpawn[sex].hair, 0, 2)

    NetworkSetEntityInvisibleToNetwork(playerPed, false)
    SetEntityVisible(playerPed, true)
    SetEntityAlpha(playerPed, 255, false)

    Wait(100)

    SetEntityCollision(playerPed, true, true)
    SetEntityHasGravity(playerPed, true)
    SetPlayerInvincible(playerId, false)

    if visible then
        if cameraPosBackup and cameraTargetBackup then
            cameraPosition = cameraPosBackup
            cameraTarget = cameraTargetBackup

            if not customCam or not DoesCamExist(customCam) then
                customCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
                SetCamActive(customCam, true)
                RenderScriptCams(true, true, 500, true, true)
            end

            SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
            PointCamAtCoord(customCam, cameraTarget.x, cameraTarget.y, cameraTarget.z)
        else
            CreateCustomCam()
        end
    end

    if not visible then
        FreezeEntityPosition(playerPed, false)
    end
end)

function EnsureCameraExists()
    if not DoesCamExist(customCam) then
        customCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamActive(customCam, true)
        RenderScriptCams(true, false, 1, true, true)
    end
end

local heritage = {
    faces = {
        sliderValue = 50,
        fatherIndex = 0,
        motherIndex = 0
    },
    skin = {
        sliderValue = 50,
        fatherIndex = 0,
        motherIndex = 0
    },
    currentOption = "faces"
}

-- ParislifeRP : dans l'interface, chaque liste (Pères / Mères) commence à 0, mais dans GTA
-- les visages d'hommes sont les numéros 0 à 20 + 42, 43, 44 et ceux de femmes 21 à 41 + 45.
-- Sans conversion, choisir une « mère » donnait un visage d'homme.
-- Les deux listes proposent les 46 visages : « Père » = hommes puis femmes, « Mère » = femmes puis hommes
-- (on peut donc choisir deux mères, deux pères ou un mélange).
local PRLF_MALE_IDS   = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 42, 43, 44 }
local PRLF_FEMALE_IDS = { 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 45 }
local PRLF_FATHER_IDS, PRLF_MOTHER_IDS = {}, {}
for _, id in ipairs(PRLF_MALE_IDS) do PRLF_FATHER_IDS[#PRLF_FATHER_IDS + 1] = id end
for _, id in ipairs(PRLF_FEMALE_IDS) do PRLF_FATHER_IDS[#PRLF_FATHER_IDS + 1] = id end
for _, id in ipairs(PRLF_FEMALE_IDS) do PRLF_MOTHER_IDS[#PRLF_MOTHER_IDS + 1] = id end
for _, id in ipairs(PRLF_MALE_IDS) do PRLF_MOTHER_IDS[#PRLF_MOTHER_IDS + 1] = id end

-- listes envoyées à l'interface, dans le même ordre que ci-dessus
function PRLF_ParentLists()
    local fathers, mothers = {}, {}
    for _, p in ipairs(Config.UI.Fathers) do fathers[#fathers + 1] = { name = p.name, value = p.value } end
    for _, p in ipairs(Config.UI.Mothers) do fathers[#fathers + 1] = { name = '♀ ' .. p.name, value = p.value } end
    for _, p in ipairs(Config.UI.Mothers) do mothers[#mothers + 1] = { name = p.name, value = p.value } end
    for _, p in ipairs(Config.UI.Fathers) do mothers[#mothers + 1] = { name = '♂ ' .. p.name, value = p.value } end
    return fathers, mothers
end
function PRLF_FatherId(i) i = tonumber(i) or 0; return PRLF_FATHER_IDS[i + 1] or i end
function PRLF_MotherId(i) i = tonumber(i) or 0; return PRLF_MOTHER_IDS[i + 1] or i end

-- remet l'hérédité choisie (au lieu de « parent 0 », qui transformait le visage en visage d'homme)
function PRLF_HeadBlend(ped)
    SetPedHeadBlendData(ped,
        PRLF_FatherId(heritage.faces.fatherIndex), PRLF_MotherId(heritage.faces.motherIndex), 0,
        PRLF_FatherId(heritage.skin.fatherIndex), PRLF_MotherId(heritage.skin.motherIndex), 0,
        heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0, true)
end

local lastAppliedFaces = nil
local lastAppliedSkin = nil
local playerPed = nil

local function areTablesEqual(t1, t2)
    if t1 == nil or t2 == nil then return false end
    for k, v in pairs(t1) do
        if t2[k] ~= v then return false end
    end
    for k, v in pairs(t2) do
        if t1[k] ~= v then return false end
    end
    return true
end

local function GetPlayerPed()
    if not playerPed or not DoesEntityExist(playerPed) then
        playerPed = PlayerPedId()
    end
    return playerPed
end

RegisterNUICallback("updateHeritageData", function(data, cb)
    if data.type == "faces" then
        if data.action == "reset" then
            heritage.faces.sliderValue = 50
            heritage.faces.fatherIndex = 0
            heritage.faces.motherIndex = 0
        else
            heritage.faces.sliderValue = data.sliderValue or heritage.faces.sliderValue
            if data.updatedParent == "father" then
                heritage.faces.fatherIndex = data.updatedIndex or heritage.faces.fatherIndex
            elseif data.updatedParent == "mother" then
                heritage.faces.motherIndex = data.updatedIndex or heritage.faces.motherIndex
            else
                heritage.faces.fatherIndex = data.fatherIndex or heritage.faces.fatherIndex
                heritage.faces.motherIndex = data.motherIndex or heritage.faces.motherIndex
            end
        end
        ApplyHeritageToPed()
    elseif data.type == "skin" then
        if data.action == "reset" then
            heritage.skin.sliderValue = 50
            heritage.skin.fatherIndex = 0
            heritage.skin.motherIndex = 0
        else
            heritage.skin.sliderValue = data.sliderValue or heritage.skin.sliderValue
            if data.updatedParent == "father" then
                heritage.skin.fatherIndex = data.updatedIndex or heritage.skin.fatherIndex
            elseif data.updatedParent == "mother" then
                heritage.skin.motherIndex = data.updatedIndex or heritage.skin.motherIndex
            else
                heritage.skin.fatherIndex = data.fatherIndex or heritage.skin.fatherIndex
                heritage.skin.motherIndex = data.motherIndex or heritage.skin.motherIndex
            end
        end
        ApplyHeritageToPed()
    elseif data.type == "optionChange" then
        heritage.currentOption = data.selectedOption
    end
    cb({ status = "success" })
end)

function ApplyHeritageToPed()
    local ped = GetPlayerPed()
    if not areTablesEqual(heritage.faces, lastAppliedFaces) or not areTablesEqual(heritage.skin, lastAppliedSkin) then
        lastAppliedFaces = table.clone(heritage.faces)
        lastAppliedSkin = table.clone(heritage.skin)
        local faceMixValue = heritage.faces.sliderValue / 100
        local skinMixValue = heritage.skin.sliderValue / 100
        if IsPedHuman(ped) then
            if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") or GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
                SetPedHeadBlendData(
                    ped,
                    PRLF_FatherId(heritage.faces.fatherIndex),
                    PRLF_MotherId(heritage.faces.motherIndex),
                    0,
                    PRLF_FatherId(heritage.skin.fatherIndex),
                    PRLF_MotherId(heritage.skin.motherIndex),
                    0,
                    faceMixValue,
                    skinMixValue,
                    0.0,
                    true
                )
                UpdatePedHeadBlendData(ped, faceMixValue, skinMixValue, 0.0)
            else
                Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x84D6, heritage.faces.fatherIndex / 100.0)
                Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x3303, heritage.faces.motherIndex / 100.0)
                Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x2FF9, faceMixValue)
                Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0xED30, heritage.skin.fatherIndex / 100.0)
                Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x3304, heritage.skin.motherIndex / 100.0)
                Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x2FFa, skinMixValue)
                Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, 0, 1, 1, 1, false)
            end
        end
        TriggerEvent("heritage:appearanceUpdated", {
            faces = heritage.faces,
            skin = heritage.skin
        })
    end
end

function table.clone(org)
    local copy
    if type(org) == 'table' then
        copy = {}
        for k, v in pairs(org) do
            copy[k] = table.clone(v)
        end
    else
        copy = org
    end
    return copy
end

exports("GetHeritageData", GetHeritageData)
exports("SetHeritageData", SetHeritageData)
exports("ApplyHeritageToPed", ApplyHeritageToPed)

RegisterNetEvent("heritage:saveCharacter")
AddEventHandler("heritage:saveCharacter", function()
    TriggerServerEvent("heritage:saveCharacterData", heritage)
end)



local eyeData = {
    height = 0,
    openness = 0
}

function ApplyEyeDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        SetPedHeadBlendData(
            ped,
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 11, eyeData.openness / 100)

        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateEyeData(data)
    if data.height ~= nil then
        eyeData.height = data.height
    end
    if data.openness ~= nil then
        eyeData.openness = data.openness
    end
    ApplyEyeDataToPed()
end

function ResetEyeData()
    eyeData = {
        height = 0,
        openness = 0
    }
    ApplyEyeDataToPed()
end

RegisterNUICallback('updateEyeData', function(data, cb)
    UpdateEyeData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetEyeData', function(data, cb)
    ResetEyeData()
    cb({ status = "success" })
end)

local noseData = {
    noseWidth = 0,
    noseLength = 0,
    noseRotation = 0,
    noseHeight = 0,
    noseBase = 0,
    noseBridge = 0
}

function ApplyNoseDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        SetPedHeadBlendData(
            ped,
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 0, noseData.noseWidth / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 2, noseData.noseLength / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 3, noseData.noseRotation / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 1, noseData.noseHeight / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 4, noseData.noseBase / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 5, noseData.noseBridge / 100)

        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateNoseData(data)
    if data.noseWidth ~= nil then
        noseData.noseWidth = data.noseWidth
    end
    if data.noseLength ~= nil then
        noseData.noseLength = data.noseLength
    end
    if data.noseRotation ~= nil then
        noseData.noseRotation = data.noseRotation
    end
    if data.noseHeight ~= nil then
        noseData.noseHeight = data.noseHeight
    end
    if data.noseBase ~= nil then
        noseData.noseBase = data.noseBase
    end
    if data.noseBridge ~= nil then
        noseData.noseBridge = data.noseBridge
    end
    ApplyNoseDataToPed()
end

function ResetNoseData()
    noseData = {
        noseWidth = 0,
        noseLength = 0,
        noseRotation = 0,
        noseHeight = 0,
        noseBase = 0,
        noseBridge = 0
    }
    ApplyNoseDataToPed()
end

RegisterNUICallback('updateNoseData', function(data, cb)
    UpdateNoseData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetNoseData', function(data, cb)
    ResetNoseData()
    cb({ status = "success" })
end)


local cheekData = {
    cheekBones = 0
}

function ApplyCheekDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        SetPedHeadBlendData(
            ped,
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 9, cheekData.cheekBones / 100)
        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateCheekData(data)
    if data.cheekBones ~= nil then
        cheekData.cheekBones = data.cheekBones
    end
    ApplyCheekDataToPed()
end

function ResetCheekData()
    cheekData = {
        cheekBones = 0
    }
    ApplyCheekDataToPed()
end

RegisterNUICallback('updateCheekData', function(data, cb)
    UpdateCheekData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetCheekData', function(data, cb)
    ResetCheekData()
    cb({ status = "success" })
end)



local mouthData = {
    lipThickness = 0,
    lipWidth = 0,
    lipHeight = 0
}

function ApplyMouthDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        PRLF_HeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 12, mouthData.lipThickness / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 13, mouthData.lipWidth / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 14, mouthData.lipHeight / 100)
    end
end

function UpdateMouthData(data)
    if data.lipThickness ~= nil then
        mouthData.lipThickness = data.lipThickness
    end
    if data.lipWidth ~= nil then
        mouthData.lipWidth = data.lipWidth
    end
    if data.lipHeight ~= nil then
        mouthData.lipHeight = data.lipHeight
    end
    ApplyMouthDataToPed()
end

function ResetMouthData()
    mouthData = {
        lipThickness = 0,
        lipWidth = 0,
        lipHeight = 0
    }
    ApplyMouthDataToPed()
end

RegisterNUICallback('updateMouthData', function(data, cb)
    UpdateMouthData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetMouthData', function(data, cb)
    ResetMouthData()
    cb({ status = "success" })
end)


local chinData = {
    chinLength = 0,
    chinWidth = 0,
    chinHeight = 0,
    chinDepth = 0
}

function ApplyChinDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        PRLF_HeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 15, chinData.chinLength / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 16, chinData.chinWidth / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 17, chinData.chinHeight / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 18, chinData.chinDepth / 100)
    end
end

function UpdateChinData(data)
    if data.chinLength ~= nil then
        chinData.chinLength = data.chinLength
    end
    if data.chinWidth ~= nil then
        chinData.chinWidth = data.chinWidth
    end
    if data.chinHeight ~= nil then
        chinData.chinHeight = data.chinHeight
    end
    if data.chinDepth ~= nil then
        chinData.chinDepth = data.chinDepth
    end
    ApplyChinDataToPed()
end

function ResetChinData()
    chinData = {
        chinLength = 0,
        chinWidth = 0,
        chinHeight = 0,
        chinDepth = 0
    }
    ApplyChinDataToPed()
end

RegisterNUICallback('updateChinData', function(data, cb)
    UpdateChinData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetChinData', function(data, cb)
    ResetChinData()
    cb({ status = "success" })
end)


local neckData = {
    neckThickness = 0
}

function ApplyNeckDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        PRLF_HeadBlend(ped)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 19, neckData.neckThickness / 100)
    end
end

function UpdateNeckData(data)
    if data.neckThickness ~= nil then
        neckData.neckThickness = data.neckThickness
    end
    ApplyNeckDataToPed()
end

function ResetNeckData()
    neckData = {
        neckThickness = 0
    }
    ApplyNeckDataToPed()
end

RegisterNUICallback('updateNeckData', function(data, cb)
    UpdateNeckData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetNeckData', function(data, cb)
    ResetNeckData()
    cb({ status = "success" })
end)

RegisterNUICallback("updateHairData", function(data, cb)
    -- ParislifeRP : valeurs converties en nombres (une valeur texte était ignorée par le jeu)
    local ped = PlayerPedId()
    local hair = tonumber(data.hair)
    if hair then
        SetPedComponentVariation(ped, 2, math.floor(hair), 0, 0)
    end
    local c1, c2 = tonumber(data.primaryColor), tonumber(data.secondaryColor) or 0
    if c1 then
        SetPedHairColor(ped, math.floor(c1), math.floor(c2))
    end
    cb({ status = "success" })
end)

local opacityData = {
    opacity = 1.0
}

RegisterNUICallback("updateBeardData", function(data, cb)
    SetPedHeadBlendData(
        PlayerPedId(),
        PRLF_FatherId(heritage.faces.fatherIndex),
        PRLF_MotherId(heritage.faces.motherIndex),
        0,
        PRLF_FatherId(heritage.skin.fatherIndex),
        PRLF_MotherId(heritage.skin.motherIndex),
        0,
        heritage.faces.sliderValue / 100,
        heritage.skin.sliderValue / 100,
        0.0,
        true
    )

    if data.opacity then
        opacityData.opacity = data.opacity / 100

        print("Opacity: " .. opacityData.opacity)

        SetPedHeadOverlay(PlayerPedId(), 1, GetPedHeadOverlayValue(PlayerPedId(), 1), opacityData.opacity)
    end

    if data.beard then
        SetPedHeadOverlay(PlayerPedId(), 1, data.beard, opacityData.opacity)
    end

    if data.color then
        SetPedHeadOverlayColor(PlayerPedId(), 1, 1, data.color, data.color)
    end

    cb({ status = "success" })
end)

local eyeData = {
    eyeBrowsOpacity = 1.0
}

RegisterNUICallback("updateEyeData", function(data, cb)
    if data.eyeColor then
        SetPedEyeColor(PlayerPedId(), data.eyeColor)
    end

    if data.eyeBrowsOpacity then
        eyeData.eyeBrowsOpacity = data.eyeBrowsOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 2, GetPedHeadOverlayValue(PlayerPedId(), 2), eyeData.eyeBrowsOpacity)
    end

    if data.eyeBrows then
        SetPedHeadOverlay(PlayerPedId(), 2, data.eyeBrows, eyeData.eyeBrowsOpacity)
    end

    if data.eyeBrowsColor then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        SetPedHeadOverlayColor(PlayerPedId(), 2, 1, data.eyeBrowsColor, data.eyeBrowsColor)

        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end
    cb({ status = "success" })
end)

local poilsTorseData = {
    Torseopacity = 1.0,
    ImperfectionsOpacity = 1.0,
    RougeALevreOpacity = 1.0
}

RegisterNUICallback("updatePilosite", function(data, cb)
    if data.pilosite then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        SetPedHeadOverlay(PlayerPedId(), 10, data.pilosite, poilsTorseData.Torseopacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.pilositeOpacity then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        poilsTorseData.Torseopacity = data.pilositeOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 10, GetPedHeadOverlayValue(PlayerPedId(), 10), poilsTorseData.Torseopacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.pilositeColorIndex then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        SetPedHeadOverlayColor(PlayerPedId(), 10, 1, data.pilositeColorIndex, data.pilositeColorIndex)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.imperfection then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        SetPedHeadOverlay(PlayerPedId(), 11, data.imperfection, poilsTorseData.ImperfectionsOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.imperfectionOpacity then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        poilsTorseData.ImperfectionsOpacity = data.imperfectionOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 11, GetPedHeadOverlayValue(PlayerPedId(), 11),
            poilsTorseData.ImperfectionsOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    cb({ status = "success" })
end)

RegisterNuiCallback("updateMaquillage", function(data, cb)
    if data.rougealevre then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        SetPedHeadOverlay(PlayerPedId(), 8, data.rougealevre, poilsTorseData.RougeALevreOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.rougealevreOpacity then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        poilsTorseData.RougeALevreOpacity = data.rougealevreOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 8, GetPedHeadOverlayValue(PlayerPedId(), 8), poilsTorseData.RougeALevreOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.rougealevreColorPrimary then
        SetPedHeadBlendData(
            PlayerPedId(),
            PRLF_FatherId(heritage.faces.fatherIndex),
            PRLF_MotherId(heritage.faces.motherIndex),
            0,
            PRLF_FatherId(heritage.skin.fatherIndex),
            PRLF_MotherId(heritage.skin.motherIndex),
            0,
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0,
            true
        )
        SetPedHeadOverlayColor(PlayerPedId(), 8, 1, data.rougealevreColorPrimary, data.rougealevreColorPrimary)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    cb({ status = "success" })
end)


RegisterNuiCallback("ValidateCharacter", function(data, cb)
    local playerPed        = PlayerPedId()
    local skin             = {}

    local model            = GetEntityModel(playerPed)
    skin.sex               = (model == GetHashKey("mp_m_freemode_01")) and 0 or 1

    skin.mom_skin          = PRLF_MotherId(heritage.skin.motherIndex)
    skin.dad_skin          = PRLF_FatherId(heritage.skin.fatherIndex)
    skin.mom_face          = PRLF_MotherId(heritage.faces.motherIndex)
    skin.dad_face          = PRLF_FatherId(heritage.faces.fatherIndex)
    skin.face_md_weight    = heritage.faces.sliderValue or 0.0
    skin.skin_md_weight    = heritage.skin.sliderValue or 0.0

    skin.eye_color         = GetPedEyeColor(playerPed)

    local faceFeatureNames = {
        "eyebrows_5", "eyebrows_6", "cheeks_1", "cheeks_2", "cheeks_3",
        "eye_squint", "lip_thickness", "jaw_1", "jaw_2", "chin_1",
        "chin_2", "chin_3", "chin_4", "neck_thickness"
    }

    for i, key in ipairs(faceFeatureNames) do
        local value = GetPedFaceFeature(playerPed, i + 5)
        skin[key] = math.max(-1.0, math.min(1.0, value))
    end

    skin.nose_1 = noseData.noseWidth
    skin.nose_2 = noseData.noseLength
    skin.nose_3 = noseData.noseRotation
    skin.nose_4 = noseData.noseHeight
    skin.nose_5 = noseData.noseBase
    skin.nose_6 = noseData.noseBridge

    local overlayIndices = {
        nose = 0,
        beard = 1,
        eyebrows = 2,
        age = 3,
        makeup = 4,
        blush = 5,
        complexion = 6,
        sun = 7,
        lipstick = 8,
        moles = 9,
        chest = 10,
        bodyb = 11
    }

    for name, index in pairs(overlayIndices) do
        skin[name .. "_1"] = GetPedHeadOverlayValue(playerPed, index)
    end

    skin.hair_1 = GetPedDrawableVariation(playerPed, 2)
    skin.hair_2 = GetPedTextureVariation(playerPed, 2)
    local hairColor1, hairColor2 = GetPedHairColor(playerPed)
    skin.hair_color_1 = hairColor1
    skin.hair_color_2 = hairColor2

    local components = {
        { key = "tshirt", index = 8 }, { key = "torso", index = 11 },
        { key = "decals", index = 10 }, { key = "arms", index = 3 },
        { key = "pants", index = 4 }, { key = "shoes", index = 6 },
        { key = "mask",  index = 1 }, { key = "bproof", index = 9 },
        { key = "chain", index = 7 }
    }

    for _, item in ipairs(components) do
        skin[item.key .. "_1"] = GetPedDrawableVariation(playerPed, item.index)
        skin[item.key .. "_2"] = GetPedTextureVariation(playerPed, item.index)
    end

    local props = {
        { key = "helmet",    index = 0 },
        { key = "glasses",   index = 1 },
        { key = "watches",   index = 6 },
        { key = "bracelets", index = 7 }
    }

    for _, item in ipairs(props) do
        skin[item.key .. "_1"] = GetPedPropIndex(playerPed, item.index)
        skin[item.key .. "_2"] = GetPedPropTextureIndex(playerPed, item.index)
    end

    -- ParislifeRP : l'identité (prénom, nom, date de naissance, nationalité) est envoyée avec l'apparence
    local identity = (data and data.identity) or {}
    _G.characterSkinData = skin -- ParislifeRP : hérédité de la création, remise après chaque tenue
    TriggerServerEvent(GetCurrentResourceName() .. ":saveCharacterData", skin, {
        firstname   = identity.firstname,
        lastname    = identity.lastname,
        dateofbirth = identity.dateofbirth,
        nationality = identity.nationality,
        sex         = (skin.sex == 0) and "m" or "f",
        -- carnet de santé
        blood        = identity.blood,
        allergies    = identity.allergies,
        maladies     = identity.maladies,
        specificites = identity.specificites,
        addictions   = identity.addictions,
        parrain      = identity.parrain, -- ParislifeRP : code parrain (ID boutique), facultatif
    })

    -- ParislifeRP : on attend la réponse du serveur avant de dire à l'interface que c'est bon
    -- (sinon, en cas de refus, l'interface se vidait et restait affichée)
    savePromise = promise.new()
    SetTimeout(10000, function()
        if savePromise then savePromise:resolve({ ok = false, msg = "Le serveur ne répond pas, réessaie." }) end
    end)
    local result = Citizen.Await(savePromise)
    savePromise = nil

    if result and result.ok then
        cb({ status = "success" })
    else
        cb({ status = "error", canValidate = true })
    end
end)

RegisterNetEvent(GetCurrentResourceName() .. ":saveResult")
AddEventHandler(GetCurrentResourceName() .. ":saveResult", function(ok, msg)
    if savePromise then savePromise:resolve({ ok = ok, msg = msg }) end
end)

-- ParislifeRP : fin de la création -> fermeture, apparition à l'aéroport, accueil + guide d'arrivée
RegisterNetEvent(GetCurrentResourceName() .. ":creationSaved")
AddEventHandler(GetCurrentResourceName() .. ":creationSaved", function(identity)
    -- ParislifeRP : met à jour l'identité côté client (comme l'ancien 4p-identity),
    -- sinon les autres scripts (menu F5...) lisent des données vides ou incorrectes
    identity = identity or {}
    pcall(function()
        local ESX = exports['es_extended']:getSharedObject()
        if ESX and ESX.SetPlayerData then
            ESX.SetPlayerData('firstName', tostring(identity.firstname or ''))
            ESX.SetPlayerData('lastName', tostring(identity.lastname or ''))
            ESX.SetPlayerData('name', ('%s %s'):format(identity.firstname or '', identity.lastname or ''))
            if identity.dateofbirth then ESX.SetPlayerData('dateofbirth', tostring(identity.dateofbirth)) end
            if identity.sex then ESX.SetPlayerData('sex', tostring(identity.sex)) end
            if identity.height then ESX.SetPlayerData('height', tonumber(identity.height) or 180) end
        end
    end)
    TriggerEvent('esx_identity:setPlayerData', identity) -- compatibilité avec les scripts qui l'écoutent

    visible = false
    -- l'interface se cache avec « hideMenu » (« showMenu » la réaffichait toujours)
    SendNUIMessage({ type = 'hideMenu' })
    SetNuiFocus(false, false)
    DestroyCustomCam()
    HideCameraInstructions()

    local ped = PlayerPedId()
    ClearPedTasksImmediately(ped)
    FreezeEntityPosition(ped, false)

    local s = Config.Utils.SpawnAfterCreation
    if s then
        DoScreenFadeOut(500)
        while not IsScreenFadedOut() do Wait(50) end
        SetEntityCoords(ped, s.x, s.y, s.z, false, false, false, false)
        SetEntityHeading(ped, s.w)
        -- caméra derrière le personnage : il regarde l'aéroport, pas derrière lui
        SetGameplayCamRelativeHeading(0.0)
        SetGameplayCamRelativePitch(0.0, 1.0)
        Wait(800)
        DoScreenFadeIn(800)
    end

    -- même événement que l'ancien créateur : l'accueil et le guide d'arrivée (PRLF_Arrivee) s'y branchent
    TriggerEvent('sotekCharCreator:creationFinished', identity or {})
    TriggerEvent('prlf:characterCreated', identity or {})
end)

RegisterNetEvent(GetCurrentResourceName() .. ":notify")
AddEventHandler(GetCurrentResourceName() .. ":notify", function(msg)
    msg = tostring(msg or "")
    if GetResourceState("dNotif") == "started" then
        -- notif « Parislife RP » (logo + sous-titre), comme PRLF_Core et esx_shop
        exports["dNotif"]:SendBrandNotif(msg, 5000, "Création")
    else
        msg = msg:gsub("~%a~", "")
        -- ParislifeRP : repli si dNotif n'est pas lancé (sinon le joueur ne voit pas pourquoi c'est refusé)
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(msg)
        EndTextCommandThefeedPostTicker(false, true)
    end
end)


local function DrawText2D(text, x, y, scale)
    SetTextFont(0)
    SetTextProportional(1)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

-- =====================================================================
--  ParislifeRP : arrivée d'un joueur
--  Au premier spawn, l'écran reste noir et le perso est figé + invincible
--  tant qu'on ne sait pas si c'est un nouveau joueur. Un nouveau joueur part
--  donc DIRECTEMENT dans la création, sans jamais être libre dans le monde
--  (avant : 3 s « Chargement... » en liberté -> bans anticheat noclip etc.).
-- =====================================================================
local creatorOpening = false   -- la création est en train de s'ouvrir / est ouverte
local arrivalPending = false   -- on attend la réponse du serveur (nouveau joueur ou non)
local arrivalDone = false      -- ne le faire qu'une seule fois par session

local function LockPlayer(lock)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, lock)
    SetEntityInvincible(ped, lock)
    SetPlayerInvincible(PlayerId(), lock)
end

local function BusySpinner(text)
    if text then
        BeginTextCommandBusyspinnerOn("STRING")
        AddTextComponentSubstringPlayerName(text)
        EndTextCommandBusyspinnerOn(4)
    else
        BusyspinnerOff()
    end
end

-- fin d'attente pour un joueur qui a déjà un personnage
local function FinishArrival()
    LockPlayer(false)
    DoScreenFadeIn(500)
end

local function ReleaseArrival()
    if not arrivalPending then return end
    arrivalPending = false
    BusySpinner(nil)
    -- ParislifeRP : écran « Jouer » de PRLF_Arrivee avant d'apparaître en ville
    if GetResourceState('PRLF_Arrivee') == 'started' then
        local acked = false
        local hAck = AddEventHandler('prlf_jouer:ack', function() acked = true end)
        local hDone
        hDone = AddEventHandler('prlf_jouer:done', function()
            RemoveEventHandler(hDone)
            FinishArrival()
        end)
        TriggerEvent('prlf_jouer:show')
        -- sécurité : si l'écran « Jouer » ne répond pas, on libère quand même le joueur
        SetTimeout(3000, function()
            RemoveEventHandler(hAck)
            if not acked then
                RemoveEventHandler(hDone)
                FinishArrival()
            end
        end)
        return
    end
    FinishArrival()
end

local function BeginArrival()
    if arrivalDone then return end
    arrivalDone = true
    arrivalPending = true
    DoScreenFadeOut(0)
    LockPlayer(true)
    BusySpinner("Chargement")
    -- sécurité : si le serveur ne répond pas, on ne laisse pas le joueur dans le noir
    SetTimeout(15000, function()
        if arrivalPending and not creatorOpening then ReleaseArrival() end
    end)
end

RegisterNetEvent(GetCurrentResourceName() .. ":openCharacterCreation")
AddEventHandler(GetCurrentResourceName() .. ":openCharacterCreation", function()
    -- le serveur peut l'envoyer 2 fois au démarrage : on n'ouvre qu'une fois
    if creatorOpening or visible then return end
    creatorOpening = true
    arrivalPending = false

    -- écran noir + joueur figé IMMÉDIATEMENT, avant toute téléportation
    DoScreenFadeOut(0)
    LockPlayer(true)
    BusySpinner("Préparation de ton personnage")

    local playerPed = PlayerPedId()
    while not DoesEntityExist(playerPed) do
        Wait(100)
        playerPed = PlayerPedId()
    end

    Creator_Open()
    BusySpinner(nil)
    SetEntityInvincible(PlayerPedId(), false)
    SetPlayerInvincible(PlayerId(), false)
    creatorOpening = false -- ensuite c'est « visible » qui bloque une 2e ouverture
end)

function GetCurrentSkin()
    return _G.characterSkinData or {}
end

RegisterNetEvent(GetCurrentResourceName() .. ':loadCharacter')
AddEventHandler(GetCurrentResourceName() .. ':loadCharacter', function(characterData)
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) then
        DeleteEntity(playerPed)
    end

    local tempModel = `player_zero`
    RequestModel(tempModel)
    while not HasModelLoaded(tempModel) do
        Citizen.Wait(50)
    end
    SetPlayerModel(PlayerId(), tempModel)
    SetModelAsNoLongerNeeded(tempModel)

    TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
end)

AddEventHandler('playerSpawned', function()
    BeginArrival() -- écran noir + figé tout de suite, pas après 1 s
    Citizen.Wait(1000)
    TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
end)

-- ESX a fini de charger le joueur (sa ligne users existe) : moment le plus sûr pour demander
RegisterNetEvent('esx:playerLoaded', function()
    BeginArrival()
    TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
end)

Citizen.CreateThread(function()
    Citizen.Wait(2000)

    TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
end)

-- =====================================================================
--  ParislifeRP : couleur de peau gardée quand on met une tenue
--  skinchanger réapplique le skin à chaque changement de vêtement avec ses propres réglages
--  d'hérédité : le perso (noir à la création) redevenait blanc. On remet l'hérédité de la
--  création juste après chaque passage de skinchanger.
-- =====================================================================
local function PRLF_ReapplyHeritage()
    local s = _G.characterSkinData
    if type(s) ~= 'table' or s.mom_skin == nil then return end
    local ped = PlayerPedId()
    if not DoesEntityExist(ped) then return end
    local model = GetEntityModel(ped)
    if model ~= GetHashKey("mp_m_freemode_01") and model ~= GetHashKey("mp_f_freemode_01") then return end
    local face = (tonumber(s.face_md_weight) or 50) / 100
    local skin = (tonumber(s.skin_md_weight) or 50) / 100
    SetPedHeadBlendData(ped,
        tonumber(s.dad_face) or 0, tonumber(s.mom_face) or 0, 0,
        tonumber(s.dad_skin) or 0, tonumber(s.mom_skin) or 0, 0,
        face, skin, 0.0, true)
end

local prlfHeritageToken = 0
local function PRLF_ScheduleHeritage()
    prlfHeritageToken = prlfHeritageToken + 1
    local token = prlfHeritageToken
    CreateThread(function()
        -- après skinchanger (qui applique le skin sur plusieurs frames)
        for _, delay in ipairs({ 150, 600 }) do
            Wait(delay)
            if token ~= prlfHeritageToken then return end
            PRLF_ReapplyHeritage()
        end
    end)
end

for _, ev in ipairs({ 'skinchanger:loadSkin', 'skinchanger:loadClothes', 'skinchanger:change', 'skinchanger:modelLoaded', 'esx:onPlayerSpawn' }) do
    AddEventHandler(ev, PRLF_ScheduleHeritage)
end
exports('ReapplyHeritage', PRLF_ReapplyHeritage)

function ApplySkinToPed(ped, skinData)
    if not skinData then
        print("Erreur: Données de skin invalides")
        return false
    end

    if not DoesEntityExist(ped) then
        print("Erreur: Ped invalide")
        return false
    end

    TriggerEvent('skinchanger:loadSkin', skinData)

    return true
end

RegisterNetEvent(GetCurrentResourceName() .. ":loadCharacterSkin")
AddEventHandler(GetCurrentResourceName() .. ":loadCharacterSkin", function(skinData)
    local playerPed = PlayerPedId()
    local success = ApplySkinToPed(playerPed, skinData)

    if success then
        print("Skin chargé avec succès")
        _G.characterSkinData = skinData
        PRLF_ScheduleHeritage()
        -- joueur déjà créé : on libère l'écran noir d'arrivée (une fois le skin posé)
        SetTimeout(700, ReleaseArrival)
    else
        print("Échec du chargement du skin")
    end
end)
