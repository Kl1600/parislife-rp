report_list = {}
lastrank = nil
chow_name = false
boostVehicule = false
instantStopVehicule = false
last_id_search = nil
last_name_search = nil
job_search = nil
rpname_search = nil
color_idx = 1
group_search = nil
filter_player = 1
filter_player_2 = 1
last_player_selected = nil
report_locked_player = false
sort_player_mode = 1
current_player_page = 1
filter_threats = false
filter_newplayers = false
sort_ascending = false
index_tp = 1
no_clip_index = 1
last_selected_report = nil
chow_blips_1 = false
desactivate_clothes = false
desactivate_reportsInfo = false
desactivate_jobsInfo = false -- 2e barre : compteurs métiers (CM, PN, PM, GN, BSPP, CHU, ILLÉ)
deletelazer = false
charge_report = 1
tp_cfg_index = 1
repair_index = 1
freeze_index = 1
custom_index = 1
clean_index = 1
delete_index = 1
copycoords_index = 1
rockstar_index = 1
local vehActions = { "Supprimer", "Fourrière", "Spawn" }
local vehActionIndex = 1
local filtered_players_cache = {}
local last_cache_refresh = 0
local rOnline, rOffline, rTotal = 0, 0, 0
local player_info_cache = {}
local selectedCategory = nil

function RefreshPlayerCache()
    local players_raw = Cplayers:get_all() or {}
    local players = {}
    rOnline, rOffline, rTotal = 0, 0, 0
    
    local onlineList = Cplayers:get_all_online()
    for k, v in pairs(onlineList) do rOnline = rOnline + 1 end
    
    for _, v in pairs(players_raw) do
        players[#players + 1] = v
        rTotal = rTotal + 1
    end
    rOffline = rTotal - rOnline

    table.sort(players, function(a, b)
        if not a or not b then return false end
        if sort_player_mode == 1 then
            local la, lb = (a.last_id or 0), (b.last_id or 0)
            if sort_ascending then return la < lb else return la > lb end
        elseif sort_player_mode == 2 then
            local sa, sb = a.threatScore or 0, b.threatScore or 0
            if a.last_id and type(a.last_id) == "number" and a.last_id > 0 then
                local okA, tsA = pcall(function() return Player(a.last_id).state['WS:threatScore'] end)
                if okA and tsA and type(tsA) == "number" then sa = tsA end
            end
            if b.last_id and type(b.last_id) == "number" and b.last_id > 0 then
                local okB, tsB = pcall(function() return Player(b.last_id).state['WS:threatScore'] end)
                if okB and tsB and type(tsB) == "number" then sb = tsB end
            end
            if sort_ascending then return sa < sb else return sa > sb end
        elseif sort_player_mode == 3 then
            local pa, pb = a.playTime or 0, b.playTime or 0
            if a.last_id and type(a.last_id) == "number" and a.last_id > 0 then
                local okA, ptA = pcall(function() return Player(a.last_id).state['WS:playTime'] end)
                if okA and ptA and type(ptA) == "number" then pa = ptA end
            end
            if b.last_id and type(b.last_id) == "number" and b.last_id > 0 then
                local okB, ptB = pcall(function() return Player(b.last_id).state['WS:playTime'] end)
                if okB and ptB and type(ptB) == "number" then pb = ptB end
            end
            if sort_ascending then return pa < pb else return pa > pb end
        elseif sort_player_mode == 4 then
            local na = (a.name or ""):lower()
            local nb = (b.name or ""):lower()
            if sort_ascending then return na < nb else return na > nb end
        end
        return false
    end)

    local filtered = {}
    for k, v in ipairs(players) do
        local identifier = v.identifier or "unknown"
        local isOnline   = Cplayers:is_online(identifier)

        local passFilter = false
        if filter_player == 1 and isOnline then
            passFilter = true
        elseif filter_player == 2 and not isOnline then
            passFilter = true
        elseif filter_player == 3 then
            passFilter = true
        end

        if passFilter and isOnline and (filter_threats or filter_newplayers) then
            local sid = v.last_id
            if sid and type(sid) == "number" and sid > 0 then
                local passExtra = true
                if filter_threats then
                    local ts = v.threatScore or 0
                    local okT, tsT = pcall(function() return Player(sid).state['WS:threatScore'] end)
                    if okT and tsT and type(tsT) == "number" then ts = tsT end
                    if ts <= 50 then
                        passExtra = false
                    end
                end
                if filter_newplayers and passExtra then
                    local pt = v.playTime or 0
                    local okP, ptP = pcall(function() return Player(sid).state['WS:playTime'] end)
                    if okP and ptP and type(ptP) == "number" then pt = ptP end
                    if pt >= 30 then
                        passExtra = false
                    end
                end
                if passExtra then
                    table.insert(filtered, v)
                end
            end
        elseif passFilter then
            table.insert(filtered, v)
        end
    end

    filtered_players_cache = filtered
    last_cache_refresh = GetGameTimer()
end

main_menu.Closed = function()
    menu_IsOpen_bool = false
end


VehicleCustom.setup(menu_gestion_veh_custom)

local vehicleCustomState = {
    initialized = false,
    vehicle = nil,
    modIndices = {},
    modOptions = {},
    toggles = {},
    extras = {},
    neon = { false, false, false, false },
    neonColor = { 255, 255, 255 },
    primaryRGB = { 255, 255, 255 },
    secondaryRGB = { 255, 255, 255 },
    primaryIndex = 1,
    secondaryIndex = 1,
    pearlescentIndex = 1,
    wheelColourIndex = 1,
    windowTintIndex = 1,
    plateIndex = 1,
    wheelTypeIndex = 1,
    frontWheelIndex = 1,
    rearWheelIndex = 1,
    headlightColourIndex = 1,
    interiorColourIndex = 1,
    dashboardColourIndex = 1,
    liveryIndex = 1,
    hasLivery = false,
    usingCustomPrimary = false,
    usingCustomSecondary = false,
}

local vehicleCustomColourLabels = {}
for i = 0, 159 do
    vehicleCustomColourLabels[#vehicleCustomColourLabels + 1] = (Lang['vehicle_color_index']):format(i)
end

local vehicleCustomWindowTints = {
    { label = Lang['vehicle_tint_stock'],       value = -1 },
    { label = Lang['vehicle_tint_none'],        value = 0 },
    { label = Lang['vehicle_tint_light_smoke'], value = 1 },
    { label = Lang['vehicle_tint_dark_smoke'],  value = 2 },
    { label = Lang['vehicle_tint_limo'],        value = 3 },
    { label = Lang['vehicle_tint_green'],       value = 4 },
}

local vehicleCustomPlateTypes = {
    { label = Lang['vehicle_plate_blue_on_white'],   value = 0 },
    { label = Lang['vehicle_plate_yellow_on_black'], value = 1 },
    { label = Lang['vehicle_plate_yellow_on_blue'],  value = 2 },
    { label = Lang['vehicle_plate_blue_on_white_2'], value = 3 },
    { label = Lang['vehicle_plate_blue_on_white_3'], value = 4 },
    { label = Lang['vehicle_plate_yankton'],         value = 5 },
}

local vehicleCustomHeadlightColours = {
    { label = Lang['vehicle_xenon_default'],     value = -1 },
    { label = Lang['vehicle_xenon_white'],       value = 0 },
    { label = Lang['vehicle_xenon_blue'],        value = 1 },
    { label = Lang['vehicle_xenon_light_blue'],  value = 2 },
    { label = Lang['vehicle_xenon_green'],       value = 3 },
    { label = Lang['vehicle_xenon_yellow'],      value = 4 },
    { label = Lang['vehicle_xenon_golden'],      value = 5 },
    { label = Lang['vehicle_xenon_orange'],      value = 6 },
    { label = Lang['vehicle_xenon_red'],         value = 7 },
    { label = Lang['vehicle_xenon_pink'],        value = 8 },
    { label = Lang['vehicle_xenon_purple'],      value = 9 },
    { label = Lang['vehicle_xenon_uv'],          value = 10 },
    { label = Lang['vehicle_xenon_mint'],        value = 11 },
    { label = Lang['vehicle_xenon_lime'],        value = 12 },
    { label = Lang['vehicle_xenon_dark_blue'],   value = 13 },
    { label = Lang['vehicle_xenon_dark_purple'], value = 14 },
}

local vehicleCustomWheelTypes = {
    { label = Lang['vehicle_wheel_type_stock'],    value = 0 },
    { label = Lang['vehicle_wheel_type_sport'],    value = 1 },
    { label = Lang['vehicle_wheel_type_muscle'],   value = 2 },
    { label = Lang['vehicle_wheel_type_lowrider'], value = 3 },
    { label = Lang['vehicle_wheel_type_suv'],      value = 4 },
    { label = Lang['vehicle_wheel_type_offroad'],  value = 5 },
    { label = Lang['vehicle_wheel_type_tuner'],    value = 6 },
    { label = Lang['vehicle_wheel_type_bike'],     value = 7 },
    { label = Lang['vehicle_wheel_type_high_end'], value = 8 },
}

local vehicleCustomPerformanceMods = {
    { type = 11, label = 'vehicle_mod_engine' },
    { type = 12, label = 'vehicle_mod_brakes' },
    { type = 13, label = 'vehicle_mod_transmission' },
    { type = 15, label = 'vehicle_mod_suspension' },
    { type = 16, label = 'vehicle_mod_armor' },
}

local vehicleCustomVisualMods = {
    { type = 0,  label = 'vehicle_mod_spoiler' },
    { type = 1,  label = 'vehicle_mod_front_bumper' },
    { type = 2,  label = 'vehicle_mod_rear_bumper' },
    { type = 3,  label = 'vehicle_mod_side_skirt' },
    { type = 4,  label = 'vehicle_mod_exhaust' },
    { type = 5,  label = 'vehicle_mod_frame' },
    { type = 6,  label = 'vehicle_mod_grille' },
    { type = 7,  label = 'vehicle_mod_hood' },
    { type = 8,  label = 'vehicle_mod_fender' },
    { type = 9,  label = 'vehicle_mod_right_fender' },
    { type = 10, label = 'vehicle_mod_roof' },
    { type = 14, label = 'vehicle_mod_horn' },
}

local function getVehicleFromPlayer()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        return nil
    end

    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or not DoesEntityExist(veh) then
        return nil
    end

    if GetPedInVehicleSeat(veh, -1) ~= ped then
        return nil
    end

    return veh
end

local function buildValueToIndex(items)
    local lookup = {}
    for index, item in ipairs(items) do
        lookup[item.value] = index
    end
    return lookup
end

local function extractLabels(items)
    local labels = {}
    for i, item in ipairs(items) do
        labels[i] = item.label
    end
    return labels
end

local vehicleCustomWindowTintLookup = buildValueToIndex(vehicleCustomWindowTints)
local vehicleCustomPlateLookup = buildValueToIndex(vehicleCustomPlateTypes)
local vehicleCustomHeadlightLookup = buildValueToIndex(vehicleCustomHeadlightColours)
local vehicleCustomWheelTypeLookup = buildValueToIndex(vehicleCustomWheelTypes)
local vehicleCustomWindowTintLabels = extractLabels(vehicleCustomWindowTints)
local vehicleCustomPlateLabels = extractLabels(vehicleCustomPlateTypes)
local vehicleCustomHeadlightLabels = extractLabels(vehicleCustomHeadlightColours)
local vehicleCustomWheelTypeLabels = extractLabels(vehicleCustomWheelTypes)

local function parseRGBInput(defaultText)
    local input = KeyboardInput(Lang['vehicle_color_input'], defaultText or "255,255,255", 20)
    if not input or input == "" then
        return nil
    end

    local values = {}
    for value in input:gmatch("[^,; ]+") do
        values[#values + 1] = tonumber(value)
    end

    if #values ~= 3 then
        ShowNotification(Lang['vehicle_color_input_invalid'])
        return nil
    end

    for i = 1, 3 do
        if not values[i] or values[i] < 0 or values[i] > 255 then
            ShowNotification(Lang['vehicle_color_input_invalid'])
            return nil
        end
        values[i] = math.floor(values[i])
    end

    return values
end

local function setVehicleInteriorColourCompat(vehicle, colour)
    if SetVehicleInteriorColour then
        SetVehicleInteriorColour(vehicle, colour)
    elseif SetVehicleInteriorColor then
        SetVehicleInteriorColor(vehicle, colour)
    end
end

local function setVehicleDashboardColourCompat(vehicle, colour)
    if SetVehicleDashboardColour then
        SetVehicleDashboardColour(vehicle, colour)
    elseif SetVehicleDashboardColor then
        SetVehicleDashboardColor(vehicle, colour)
    end
end

local function getVehicleInteriorColourCompat(vehicle)
    if GetVehicleInteriorColour then
        return GetVehicleInteriorColour(vehicle)
    elseif GetVehicleInteriorColor then
        return GetVehicleInteriorColor(vehicle)
    end
    return 0
end

local function getVehicleDashboardColourCompat(vehicle)
    if GetVehicleDashboardColour then
        return GetVehicleDashboardColour(vehicle)
    elseif GetVehicleDashboardColor then
        return GetVehicleDashboardColor(vehicle)
    end
    return 0
end

local function refreshVehicleCustomState(vehicle)
    vehicleCustomState.vehicle = vehicle
    vehicleCustomState.initialized = true
    vehicleCustomState.modIndices = {}
    vehicleCustomState.modOptions = {}
    vehicleCustomState.toggles = {}
    vehicleCustomState.extras = {}

    SetVehicleModKit(vehicle, 0)

    for _, mod in ipairs(vehicleCustomPerformanceMods) do
        local count = GetNumVehicleMods(vehicle, mod.type)
        local options = { Lang['vehicle_mod_stock'] }
        for i = 1, count do
            options[#options + 1] = (Lang['vehicle_mod_level']):format(i)
        end
        vehicleCustomState.modOptions[mod.type] = options

        local current = GetVehicleMod(vehicle, mod.type)
        vehicleCustomState.modIndices[mod.type] = current >= 0 and current + 2 or 1
    end

    for _, mod in ipairs(vehicleCustomVisualMods) do
        local count = GetNumVehicleMods(vehicle, mod.type)
        local options = { Lang['vehicle_mod_stock'] }
        for i = 1, count do
            options[#options + 1] = (Lang['vehicle_mod_level']):format(i)
        end
        vehicleCustomState.modOptions[mod.type] = options

        local current = GetVehicleMod(vehicle, mod.type)
        vehicleCustomState.modIndices[mod.type] = current >= 0 and current + 2 or 1
    end

    vehicleCustomState.toggles[18] = IsToggleModOn(vehicle, 18)
    vehicleCustomState.toggles[22] = IsToggleModOn(vehicle, 22)

    local headlightColour = GetVehicleXenonLightsColour(vehicle)
    vehicleCustomState.headlightColourIndex = vehicleCustomHeadlightLookup[headlightColour] or 1

    local windowTint = GetVehicleWindowTint(vehicle)
    vehicleCustomState.windowTintIndex = vehicleCustomWindowTintLookup[windowTint] or 1

    local plateType = GetVehicleNumberPlateTextIndex(vehicle)
    vehicleCustomState.plateIndex = vehicleCustomPlateLookup[plateType] or 1

    local primaryIndex, secondaryIndex = GetVehicleColours(vehicle)
    vehicleCustomState.primaryIndex = math.max(1, (primaryIndex or 0) + 1)
    vehicleCustomState.secondaryIndex = math.max(1, (secondaryIndex or 0) + 1)
    vehicleCustomState.primaryIndex = math.min(vehicleCustomState.primaryIndex, #vehicleCustomColourLabels)
    vehicleCustomState.secondaryIndex = math.min(vehicleCustomState.secondaryIndex, #vehicleCustomColourLabels)

    local pearlescent, wheelColour = GetVehicleExtraColours(vehicle)
    vehicleCustomState.pearlescentIndex = math.max(1, (pearlescent or 0) + 1)
    vehicleCustomState.wheelColourIndex = math.max(1, (wheelColour or 0) + 1)
    vehicleCustomState.pearlescentIndex = math.min(vehicleCustomState.pearlescentIndex, #vehicleCustomColourLabels)
    vehicleCustomState.wheelColourIndex = math.min(vehicleCustomState.wheelColourIndex, #vehicleCustomColourLabels)

    vehicleCustomState.usingCustomPrimary = GetIsVehiclePrimaryColourCustom(vehicle)
    vehicleCustomState.usingCustomSecondary = GetIsVehicleSecondaryColourCustom(vehicle)

    local pr, pg, pb = GetVehicleCustomPrimaryColour(vehicle)
    vehicleCustomState.primaryRGB = { pr or 255, pg or 255, pb or 255 }

    local sr, sg, sb = GetVehicleCustomSecondaryColour(vehicle)
    vehicleCustomState.secondaryRGB = { sr or 255, sg or 255, sb or 255 }

    local nr, ng, nb = GetVehicleNeonLightsColour(vehicle)
    vehicleCustomState.neonColor = { nr or 255, ng or 255, nb or 255 }

    for i = 0, 3 do
        vehicleCustomState.neon[i + 1] = IsVehicleNeonLightEnabled(vehicle, i)
    end

    vehicleCustomState.wheelTypeIndex = vehicleCustomWheelTypeLookup[GetVehicleWheelType(vehicle) or 0] or 1

    local frontWheel = GetVehicleMod(vehicle, 23)
    vehicleCustomState.frontWheelIndex = frontWheel >= 0 and frontWheel + 2 or 1

    local rearWheel = GetVehicleMod(vehicle, 24)
    vehicleCustomState.rearWheelIndex = rearWheel >= 0 and rearWheel + 2 or 1

    -- setWheelModOptions(vehicle)

    local interiorColour = getVehicleInteriorColourCompat(vehicle)
    vehicleCustomState.interiorColourIndex = math.max(1, (interiorColour or 0) + 1)
    vehicleCustomState.interiorColourIndex = math.min(vehicleCustomState.interiorColourIndex, #vehicleCustomColourLabels)

    local dashboardColour = getVehicleDashboardColourCompat(vehicle)
    vehicleCustomState.dashboardColourIndex = math.max(1, (dashboardColour or 0) + 1)
    vehicleCustomState.dashboardColourIndex = math.min(vehicleCustomState.dashboardColourIndex,
        #vehicleCustomColourLabels)

    vehicleCustomState.extras = {}
    for i = 0, 20 do
        if DoesExtraExist(vehicle, i) then
            vehicleCustomState.extras[i] = IsVehicleExtraTurnedOn(vehicle, i)
        end
    end

    local liveryCount = GetVehicleLiveryCount(vehicle)
    vehicleCustomState.hasLivery = liveryCount and liveryCount > 0
    if vehicleCustomState.hasLivery then
        local current = GetVehicleLivery(vehicle)
        vehicleCustomState.liveryIndex = (current or -1) + 2
    else
        vehicleCustomState.liveryIndex = 1
    end
end

local function applyVehicleMod(vehicle, modType, listIndex)
    if listIndex <= 1 then
        RemoveVehicleMod(vehicle, modType)
        vehicleCustomState.modIndices[modType] = 1
        return
    end

    SetVehicleMod(vehicle, modType, listIndex - 2, false)
    vehicleCustomState.modIndices[modType] = listIndex
end

local function applyWheelMod(vehicle, modType, listIndex)
    if listIndex <= 1 then
        RemoveVehicleMod(vehicle, modType)
        if modType == 23 then
            vehicleCustomState.frontWheelIndex = 1
        else
            vehicleCustomState.rearWheelIndex = 1
        end
        return
    end

    SetVehicleMod(vehicle, modType, listIndex - 2, false)
    if modType == 23 then
        vehicleCustomState.frontWheelIndex = listIndex
    else
        vehicleCustomState.rearWheelIndex = listIndex
    end
end

local function toggleVehicleExtra(vehicle, extraId, state)
    SetVehicleExtra(vehicle, extraId, state and 0 or 1)
    vehicleCustomState.extras[extraId] = state
end

local function applyMaxVehicleUpgrades(vehicle)
    local ped = PlayerPedId()
    SetVehicleModKit(vehicle, 0)
    SetVehicleMod(vehicle, 14, 0, true)
    SetVehicleNumberPlateTextIndex(vehicle, 5)
    ToggleVehicleMod(vehicle, 18, true)
    ToggleVehicleMod(vehicle, 20, true)
    ToggleVehicleMod(vehicle, 22, true)
    SetVehicleColours(vehicle, 0, 0)
    SetVehicleExtraColours(vehicle, 111, 111)
    SetVehicleCustomPrimaryColour(vehicle, 0, 0, 0)
    SetVehicleCustomSecondaryColour(vehicle, 0, 0, 0)
    SetVehicleWindowTint(vehicle, 3)
    SetVehicleWheelType(vehicle, 0)
    local modCounts = {
        { type = 11, count = GetNumVehicleMods(vehicle, 11) },
        { type = 12, count = GetNumVehicleMods(vehicle, 12) },
        { type = 13, count = GetNumVehicleMods(vehicle, 13) },
        { type = 15, count = GetNumVehicleMods(vehicle, 15) },
        { type = 16, count = GetNumVehicleMods(vehicle, 16) },
        { type = 23, count = GetNumVehicleMods(vehicle, 23) },
        { type = 24, count = GetNumVehicleMods(vehicle, 24) },
    }

    for _, entry in ipairs(modCounts) do
        if entry.count and entry.count > 0 then
            SetVehicleMod(vehicle, entry.type, entry.count - 1, false)
        end
    end
    SetVehicleTyresCanBurst(vehicle, false)
    SetVehicleWheelsCanBreak(vehicle, false)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleFixed(vehicle)
    SetVehicleDeformationFixed(vehicle)
    SetVehicleTyreSmokeColor(vehicle, 0, 0, 0)
    SetVehicleEngineOn(vehicle, true, true)
    SetVehicleStrong(vehicle, true)
    RollDownWindow(vehicle, 0)
    RollDownWindow(vehicle, 1)
    if DoesEntityExist(ped) then
        SetPedCanBeDraggedOut(ped, false)
        SetPedStayInVehicleWhenJacked(ped, true)
        SetPedRagdollOnCollision(ped, false)
    end
end

local function setPrimaryColourIndex(vehicle, index)
    local targetIndex = math.max(1, math.min(index, #vehicleCustomColourLabels)) - 1
    local _, secondary = GetVehicleColours(vehicle)
    SetVehicleColours(vehicle, targetIndex, secondary)
    if ClearVehicleCustomPrimaryColour then
        ClearVehicleCustomPrimaryColour(vehicle)
    end
    vehicleCustomState.primaryIndex = targetIndex + 1
    vehicleCustomState.usingCustomPrimary = false
end

local function setSecondaryColourIndex(vehicle, index)
    local targetIndex = math.max(1, math.min(index, #vehicleCustomColourLabels)) - 1
    local primary = select(1, GetVehicleColours(vehicle))
    SetVehicleColours(vehicle, primary, targetIndex)
    if ClearVehicleCustomSecondaryColour then
        ClearVehicleCustomSecondaryColour(vehicle)
    end
    vehicleCustomState.secondaryIndex = targetIndex + 1
    vehicleCustomState.usingCustomSecondary = false
end

local function setPearlescentColour(vehicle, index)
    local targetIndex = math.max(1, math.min(index, #vehicleCustomColourLabels)) - 1
    local _, wheelColour = GetVehicleExtraColours(vehicle)
    SetVehicleExtraColours(vehicle, targetIndex, wheelColour)
    vehicleCustomState.pearlescentIndex = targetIndex + 1
end

local function setWheelColour(vehicle, index)
    local targetIndex = math.max(1, math.min(index, #vehicleCustomColourLabels)) - 1
    local pearlescent = select(1, GetVehicleExtraColours(vehicle))
    SetVehicleExtraColours(vehicle, pearlescent, targetIndex)
    vehicleCustomState.wheelColourIndex = targetIndex + 1
end

local function setCustomPrimaryColour(vehicle, rgb)
    SetVehicleCustomPrimaryColour(vehicle, rgb[1], rgb[2], rgb[3])
    vehicleCustomState.primaryRGB = { rgb[1], rgb[2], rgb[3] }
    vehicleCustomState.usingCustomPrimary = true
end

local function setCustomSecondaryColour(vehicle, rgb)
    SetVehicleCustomSecondaryColour(vehicle, rgb[1], rgb[2], rgb[3])
    vehicleCustomState.secondaryRGB = { rgb[1], rgb[2], rgb[3] }
    vehicleCustomState.usingCustomSecondary = true
end

local function setWindowTint(vehicle, index)
    local item = vehicleCustomWindowTints[index]
    if not item then return end
    SetVehicleWindowTint(vehicle, item.value)
    vehicleCustomState.windowTintIndex = index
end

local function setPlateType(vehicle, index)
    local item = vehicleCustomPlateTypes[index]
    if not item then return end
    SetVehicleNumberPlateTextIndex(vehicle, item.value)
    vehicleCustomState.plateIndex = index
end

local function setHeadlightColour(vehicle, index)
    local item = vehicleCustomHeadlightColours[index]
    if not item then return end
    SetVehicleXenonLightsColour(vehicle, item.value)
    vehicleCustomState.headlightColourIndex = index
end

local function setNeonColour(vehicle, rgb)
    SetVehicleNeonLightsColour(vehicle, rgb[1], rgb[2], rgb[3])
    vehicleCustomState.neonColor = { rgb[1], rgb[2], rgb[3] }
end

local function setNeonState(vehicle, index, state)
    SetVehicleNeonLightEnabled(vehicle, index - 1, state)
    vehicleCustomState.neon[index] = state
end

local function setWheelType(vehicle, index)
    local item = vehicleCustomWheelTypes[index]
    if not item then return end
    SetVehicleWheelType(vehicle, item.value)
    vehicleCustomState.wheelTypeIndex = index
    -- Reset wheels to stock when changing category
    RemoveVehicleMod(vehicle, 23)
    RemoveVehicleMod(vehicle, 24)
    vehicleCustomState.frontWheelIndex = 1
    vehicleCustomState.rearWheelIndex = 1
    local countFront = GetNumVehicleMods(vehicle, 23)
    local optionsFront = { Lang['vehicle_mod_stock'] }
    for i = 1, countFront do
        optionsFront[#optionsFront + 1] = (Lang['vehicle_mod_level']):format(i)
    end
    vehicleCustomState.modOptions[23] = optionsFront

    local countRear = GetNumVehicleMods(vehicle, 24)
    local optionsRear = { Lang['vehicle_mod_stock'] }
    for i = 1, countRear do
        optionsRear[#optionsRear + 1] = (Lang['vehicle_mod_level']):format(i)
    end
    vehicleCustomState.modOptions[24] = optionsRear
end



local function setInteriorColour(vehicle, index)
    local colour = math.max(1, math.min(index, #vehicleCustomColourLabels)) - 1
    setVehicleInteriorColourCompat(vehicle, colour)
    vehicleCustomState.interiorColourIndex = index
end

local function setDashboardColour(vehicle, index)
    local colour = math.max(1, math.min(index, #vehicleCustomColourLabels)) - 1
    setVehicleDashboardColourCompat(vehicle, colour)
    vehicleCustomState.dashboardColourIndex = index
end

local function setLivery(vehicle, index)
    if not vehicleCustomState.hasLivery then return end
    if index <= 1 then
        RemoveVehicleMod(vehicle, 48)
        SetVehicleLivery(vehicle, -1)
        vehicleCustomState.liveryIndex = 1
        return
    end

    local liveryIndex = index - 2
    SetVehicleMod(vehicle, 48, liveryIndex, false)
    SetVehicleLivery(vehicle, liveryIndex)
    vehicleCustomState.liveryIndex = index
end

local playerInvisible = false
local playerInvincible = false
show_coords = false
staff_mode = false
local tpCache = {}
local nameTpConcat = {}
local baseTeleports = {}
local dynamicTeleports = {}

function rebuildTeleportCache()
    tpCache = {}
    nameTpConcat = {}
    for _, entry in ipairs(baseTeleports) do
        tpCache[#tpCache + 1] = entry.coords
        nameTpConcat[#nameTpConcat + 1] = entry.name
    end
    requestTeleports()
    Wait(500)
    for _, entry in ipairs(WorldTools.teleports) do
        tpCache[#tpCache + 1] = entry.coords
        nameTpConcat[#nameTpConcat + 1] = entry.name
    end
end

function setDynamicTeleports(entries)
    dynamicTeleports = {}
    for _, entry in ipairs(entries or {}) do
        if entry.coords then
            dynamicTeleports[#dynamicTeleports + 1] = {
                name = entry.name or Lang['world_tp_default'],
                coords = vector3(entry.coords.x + 0.0, entry.coords.y + 0.0, entry.coords.z + 0.0)
            }
        end
    end
    rebuildTeleportCache()
end

RegisterNetEvent("tien_ta_table",
    function(jobLabeltb, jobNametb, jobGradeNametb, factionNametb, factionLabeltb, factionGradeNametb, report)
        jobLabel = {}
        jobName = {}
        jobGradeName = {}
        factionName = {}
        factionLabel = {}
        factionGradeName = {}
        jobLabel = jobLabeltb
        jobName = jobNametb
        jobGradeName = jobGradeNametb
        factionName = factionNametb
        factionLabel = factionLabeltb
        factionGradeName = factionGradeNametb
        report_list = report
    end)


Citizen.CreateThread(function()
    for _, entry in ipairs(WolfAdmin.FastTravel or {}) do
        if entry.Position then
            baseTeleports[#baseTeleports + 1] = {
                name = entry.Name or Lang['world_tp_default'],
                coords = entry.Position
            }
        end
    end
    rebuildTeleportCache()
end)



--- Report System
RegisterNetEvent("WolfAdmin:report")
AddEventHandler("WolfAdmin:report", function(data)
    ShowNotification("~b~Un nouveau report vient d'arriver !")
    report_list = data
end)

RegisterNetEvent("WolfAdmin:report:remove")
AddEventHandler("WolfAdmin:report:remove", function(data)
    report_list = data
end)

RegisterNetEvent("WolfAdmin:report:take")
AddEventHandler("WolfAdmin:report:take", function(identifier, TakenBy, nameTarget)
    ShowNotification(Lang['new_report_take_bystaff'] ..
        "" .. nameTarget .. Lang['new_report_take_bystaff2'] .. TakenBy)
    for k, v in pairs(report_list) do
        if v.identifier == identifier then
            v.IsTaken = true
            v.TakenBy = TakenBy
        end
    end
end)


function GetReportTakenCount()
    local count = 0
    for k, v in pairs(report_list) do
        if v.IsTaken then
            count = count + 1
        end
    end
    return count
end

-- ============================================================
-- Report HUD (NUI) : remplace l'ancien texte natif RageUI
-- "Reports actifs / Pris en charge" par un overlay HTML/CSS
-- style boites+icone. Affiche/actualise tant que le sous-menu
-- Gestion des reports est ouvert, se masque automatiquement
-- des qu'on le quitte.
-- ============================================================
local reportHudVisible = false
local reportHudLastSeenTick = 0
local hudStats = { joueurs = 0, staff = 0, cm = 0, pn = 0, pm = 0, gn = 0, bspp = 0, chu = 0, illegal = 0 }

RegisterNetEvent("WolfAdmin:reportHudStats")
AddEventHandler("WolfAdmin:reportHudStats", function(stats)
    hudStats = stats or hudStats
end)

function UpdateReportHud(actif, prise)
    reportHudLastSeenTick = GetGameTimer()

    if not reportHudVisible then
        reportHudVisible = true
        SendNUIMessage({ action = "show" })
        TriggerServerEvent("WolfAdmin:requestHudStats")
    end

    SendNUIMessage({
        action  = "update",
        joueurs = hudStats.joueurs,
        staff   = hudStats.staff,
        actif   = actif,
        prise   = prise,
        cm      = hudStats.cm,
        pn      = hudStats.pn,
        pm      = hudStats.pm,
        gn      = hudStats.gn,
        bspp    = hudStats.bspp,
        chu     = hudStats.chu,
        illegal = hudStats.illegal
    })
end

-- 2e barre : compteurs métiers
local jobsHudVisible = false

function UpdateJobsHud()
    if not jobsHudVisible then
        jobsHudVisible = true
        SendNUIMessage({ action = "jobsShow" })
        TriggerServerEvent("WolfAdmin:requestHudStats")
    end
    SendNUIMessage({
        action  = "jobsUpdate",
        cm      = hudStats.cm,
        pn      = hudStats.pn,
        pm      = hudStats.pm,
        gn      = hudStats.gn,
        bspp    = hudStats.bspp,
        chu     = hudStats.chu,
        illegal = hudStats.illegal
    })
end

function HideJobsHud()
    if jobsHudVisible then
        jobsHudVisible = false
        SendNUIMessage({ action = "jobsHide" })
    end
end

CreateThread(function()
    while true do
        Wait(300)
        if reportHudVisible and (GetGameTimer() - reportHudLastSeenTick) > 300 then
            reportHudVisible = false
            SendNUIMessage({ action = "hide" })
        end
    end
end)

function gettype()
    if GetHashKey("mp_f_freemode_01") == GetEntityModel(PlayerPedId()) then
        return "f"
    else
        return "h"
    end
end

WolfAdmin.ESX()

exports("WolfAdminStateStaffMode", function()
    return staff_mode
end)

local function applyStaffSkin()
    if WolfAdmin.DisableStaffOutfit then return end -- ParislifeRP : plus de tenue staff
    if WolfAdmin.DoYouUseESX == "yes" then
        local player_rank = my_data.group
        if player_rank == nil or not player_rank or (WolfAdmin.TenuStaff[player_rank] == nil) then
            player_rank = "all"
        end

        local staffSkin = WolfAdmin.TenuStaff[player_rank][gettype()]
        if staffSkin then
            for k, v in pairs(staffSkin) do
                TriggerEvent('skinchanger:change', k, v)
            end
        else
        end
    end
end

function resetPlayerSkin()
    ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
        TriggerEvent('skinchanger:loadSkin', skin)
    end)
end

function GetThreatLabel(score)
    if not score or type(score) ~= "number" then
        return "~c~N/A~s~"
    end
    if score <= 30 then
        return "~g~Safe (" .. score .. ")~s~"
    elseif score <= 70 then
        return "~o~Suspect (" .. score .. ")~s~"
    else
        return "~r~Danger (" .. score .. ")~s~"
    end
end

function GeneratePlayerInfoText(player)
    if not player then
        return {}
    end

    local esx = player.esx or {}
    local logs = player.logs or {}
    local group = player.group or "default"
    local cperm = Cperm:get(group) or { color = "", label = "" }
    local jailCount = player.jail_count or count_table(logs.jail or {})

    local threatScore = nil
    local playTime = nil
    local serverId = player.last_id
    local identifier = player.identifier

    if identifier and player_info_cache[identifier] and (GetGameTimer() - player_info_cache[identifier].time) < 2000 then
        threatScore = player_info_cache[identifier].threatScore
        playTime = player_info_cache[identifier].playTime
    else
        if serverId and type(serverId) == "number" and serverId > 0 then
            local ok, ts = pcall(function() return Player(serverId).state['WS:threatScore'] end)
            if ok and ts then
                threatScore = ts
            elseif player_info_cache[identifier] then
                threatScore = player_info_cache[identifier].threatScore
            else
                threatScore = player.threatScore
            end

            local ok2, pt = pcall(function() return Player(serverId).state['WS:playTime'] end)
            if ok2 and pt then
                playTime = pt
            elseif player_info_cache[identifier] then
                playTime = player_info_cache[identifier].playTime
            else
                playTime = player.playTime
            end
        else
            threatScore = player.threatScore
            playTime = player.playTime
        end

        if identifier then
            player_info_cache[identifier] = {
                threatScore = threatScore,
                playTime = playTime,
                time = GetGameTimer()
            }
        end
    end

    local threatLabel = GetThreatLabel(threatScore)
    local playTimeLabel = "~c~N/A~s~"
    if playTime and type(playTime) == "number" then
        local hours = math.floor(playTime / 60)
        local mins = playTime % 60
        playTimeLabel = "~y~" .. hours .. "h " .. mins .. "min~s~"
    end

    return {
        Lang['RageUI_info4_advanced_search'] .. (cperm.color or "") .. (cperm.label or "") .. "~s~",
        " ",
        "Anti-Cheat: " .. threatLabel .. " ~w~| Temps: " .. playTimeLabel,
        " ",
        Lang['RageUI_info16_advanced_search'] .. (esx.rp_name or "N/A") .. "~s~",
        " ",
        Lang['RageUI_info6_advanced_search'] .. (esx.bank or "0") .. "~s~ €~s~",
        Lang['RageUI_info7_advanced_search'] .. (esx.cash or "0") .. "~s~ €~s~",
        Lang['RageUI_info8_advanced_search'] .. (esx.dirty or "0") .. "~s~ €~s~",
        " ",
        Lang['RageUI_info10_advanced_search'] .. (esx.job_label or "N/A") .. " -~y~" .. (esx.job_grade or "N/A") .. "~w~",
        "Cité/Groupe : ~y~" .. (esx.job2_label or "N/A") .. " - ~y~" .. (esx.job2_grade or "N/A") .. "~s~",
        "  ",
        Lang['RageUI_info15_advanced_search'] .. jailCount .. "~s~",
    }
end

local function createCheckbox(label, permKey)
    RageUI.Checkbox(label, nil, Cperm_data[lastrank].permission[permKey], {}, {
        onChecked = function()
            Cperm_data[lastrank].permission[permKey] = true
            exports["wolf-admin"]:GetAllFunction("WolfAdmin:perm:update", Cperm_data[lastrank])
        end,
        onUnChecked = function()
            Cperm_data[lastrank].permission[permKey] = false
            exports["wolf-admin"]:GetAllFunction("WolfAdmin:perm:update", Cperm_data[lastrank])
        end,
    })
end


function ToggleInvisible(state)
    local playerPed = PlayerPedId()

    if state then
        SetEntityVisible(playerPed, false, false)
        NetworkSetEntityInvisibleToNetwork(playerPed, true)
        SetLocalPlayerVisibleLocally(true)
        SetEveryoneIgnorePlayer(PlayerId(), true)
    else
        SetEntityVisible(playerPed, true, false)
        NetworkSetEntityInvisibleToNetwork(playerPed, false)
        SetLocalPlayerVisibleLocally(true)
        SetEveryoneIgnorePlayer(PlayerId(), false)
    end

    playerInvisible = state
end

function ToggleInvincible(state)
    local playerPed = PlayerPedId()

    if state then
        SetEntityInvincible(playerPed, true)
        SetPlayerInvincible(PlayerId(), true)
        SetPedCanRagdoll(playerPed, false)
        ClearPedBloodDamage(playerPed)
        ResetPedVisibleDamage(playerPed)
        ClearPedLastWeaponDamage(playerPed)
        SetEntityProofs(playerPed, true, true, true, true, true, true, true, true)
    else
        SetEntityInvincible(playerPed, false)
        SetPlayerInvincible(PlayerId(), false)
        SetPedCanRagdoll(playerPed, true)
        SetEntityProofs(playerPed, false, false, false, false, false, false, false, false)
    end

    playerInvincible = state
end

function count_report(data)
    local count = 0
    for k, v in pairs(data) do
        if v ~= nil then
            count = count + 1
        end
    end

    return count
end

local jobsData = {}
local jobsList = {}
local selectedJobIndex = 1
local selectedJobName = nil

local selectedPlayerIndex = 1

-- Job2 / Group data
local groupsData = {}
local groupsList = {}
local selectedGroupIndex = 1
local selectedGroupName = nil

-- Staff leaderboard
local staffLeaderboard = {}

-- Give Items
local allItemsList = {}
local filteredItems = {}
local giveItemSearch = ""
local giveItemCount = 1

-- filtre la liste selon la recherche (nom affiché ou nom technique)
local function FilterGiveItems()
    if giveItemSearch == "" then
        filteredItems = allItemsList
        return
    end
    filteredItems = {}
    local search = string.lower(giveItemSearch)
    for _, item in ipairs(allItemsList) do
        if string.find(string.lower(item.label or ""), search, 1, true) or
            string.find(string.lower(item.name or ""), search, 1, true) then
            table.insert(filteredItems, item)
        end
    end
end


function RefreshJobs()
    ESX.TriggerServerCallback('ryze:getjobsPlayer', function(data)
        jobsData = data or {}
        jobsList = {}

        for jobName, jobData in pairs(jobsData) do
            if jobName ~= 'unemployed' and jobName ~= 'unemployed2' then
                table.insert(jobsList, jobName)
            end
        end

        table.sort(jobsList, function(a, b)
            local la = jobsData[a].label or a
            local lb = jobsData[b].label or b
            return la < lb
        end)

        if #jobsList == 0 then
            selectedJobIndex = 1
            selectedJobName = nil
        else
            if selectedJobIndex > #jobsList then
                selectedJobIndex = 1
            end
            selectedJobName = jobsList[selectedJobIndex]
        end
    end)
end

function RefreshGroups()
    ESX.TriggerServerCallback('ryze:getjobs2Player', function(data)
        groupsData = data or {}
        groupsList = {}
        for groupName, _ in pairs(groupsData) do
            if groupName ~= 'unemployed' and groupName ~= 'unemployed2' then
                table.insert(groupsList, groupName)
            end
        end
        table.sort(groupsList, function(a, b)
            local la = groupsData[a].label or a
            local lb = groupsData[b].label or b
            return la < lb
        end)
        if #groupsList == 0 then
            selectedGroupIndex = 1
            selectedGroupName = nil
        else
            if selectedGroupIndex > #groupsList then selectedGroupIndex = 1 end
            selectedGroupName = groupsList[selectedGroupIndex]
        end
    end)
end

function RefreshStaffLeaderboard()
    ESX.TriggerServerCallback('WolfAdmin:staff:getStats', function(data)
        staffLeaderboard = data or {}
    end)
end

function RunStaffMenu()
    if menu_IsOpen_bool then
        menu_IsOpen_bool = false
        RageUI.Visible(main_menu, false)
        return
    else
        menu_IsOpen_bool = true
        RageUI.Visible(main_menu, true)
        Citizen.CreateThread(function()
            while menu_IsOpen_bool do
                RageUI.IsVisible(main_menu, function()
                    local serviceLang = staff_mode and "~r~Désactiver le mode STAFF" or "~g~Activer le mode STAFF"
                    RageUI.Checkbox(serviceLang, nil, staff_mode, {}, {
                        onChecked = function()
                            applyStaffSkin()
                            exports["wolf-admin"]:GetAllFunction('WolfAdmin:player:staff_mode', 1)
                            staff_mode = true
                            desactivate_reportsInfo = true
                        end,
                        onUnChecked = function()
                            if not WolfAdmin.DisableStaffOutfit then resetPlayerSkin() end -- ParislifeRP : tenue inchangée
                            staff_mode = false
                            chow_name = false
                            chow_blips_1 = false
                            desactivate_reportsInfo = false
                            desactivate_jobsInfo = false
                            showNames(chow_name)
                            exports["wolf-admin"]:GetAllFunction('WolfAdmin:player:staff_mode', 0)
                        end,
                    })
                    -- ParislifeRP : TAZE (dashboard staff affiché par PRLF_Core)
                    -- En cours de développement : verrouillé, accessible uniquement au Fondateur
                    -- (vérifié aussi côté serveur dans PRLF_Core/config/staffdash.lua > FounderOnly)
                    local tazeOpen = IsFounder and IsFounder()
                    RageUI.Button(tazeOpen and "~b~TAZE" or "~c~TAZE ~s~(en développement)",
                        tazeOpen and "Statistiques, équipe, joueurs, analyse, objectifs, absences et référents."
                            or "~o~En cours de développement~s~ : accès réservé au Fondateur pour le moment.",
                        { RightLabel = tazeOpen and "→→" or nil }, tazeOpen, {
                            onSelected = function()
                                if not tazeOpen then return end
                                menu_IsOpen_bool = false
                                RageUI.Visible(main_menu, false)
                                TriggerEvent('prlf_staffdash:open')
                            end
                        })
                    if staff_mode then
                    local rank = Cperm:get(my_data.group) or {}
                    -- ParislifeRP : après un « restart wolf-admin », la liste des joueurs peut ne pas
                    -- encore être rechargée -> on évite l'erreur en attendant
                    local player = Cplayers:getById(my_data.identifier)
                        or { name = GetPlayerName(PlayerId()), group = my_data.group }
                    RageUI.Line()
                    RageUI.Separator(Lang['pseudo_staff'] .. "~b~" .. player.name .. "~s~")
                    RageUI.Separator(Lang['rank_staff'] ..
                        ((rank.color or "~w~") .. ((Cperm:get(player.group) or {}).label or "Inconnu") .. "~s~"))
                    RageUI.Separator("Joueurs: ~r~" ..
                        (count_table(Cplayers:get_all_online())) ..
                        " ~w~| Staff connecté: ~b~" .. count_table(Cplayers:getAllStaff()) ..
                        " ~w~| Service: ~g~" .. count_table(Cplayers:getAllStaffOnDuty()))
                    RageUI.Line()
                    RageUI.Button((Lang['second_button']):format(count_report(report_list)), nil,
                        { RightLabel = "→→" },
                        Cperm:can("open.gestion.report"), {
                        }, Menu_report)
                    RageUI.Button(Lang['first_button'], nil, { RightLabel = "→→" }, Cperm:can("open.gestion.player"),
                        {
                        }, menu_gestion_player)
                    RageUI.Button(Lang['third_button'] .. "", nil, { RightLabel = "→→" }, Cperm:can("open.my.option"),
                        {
                        }, menu_my_option)
                    RageUI.Button(Lang['fourth_button'] .. "", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.vehicle"), {
                        }, menu_gestion_veh)
                    RageUI.Button(Lang['main_title_vehicle_catalogue'] or "Catalogue Véhicules", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.vehicle"), {
                        }, menu_vehicle_catalogue)
                    RageUI.Button(Lang['gestion_metier'] .. "", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.metier"), {
                            onSelected = function()
                                RefreshJobs()
                            end
                        }, menu_gestion_jobs)
                    RageUI.Button("Gestion Groupe/Cité", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.metier"), {
                            onSelected = function()
                                RefreshGroups()
                            end
                        }, menu_gestion_groups)
                    RageUI.Button(Lang['staff_tools_button'], nil, { RightLabel = "→→" },
                        Cperm:can("open.outils.staff"), {}, menu_staff_tools)
                    RageUI.Button(Lang['world_tools_button'], nil, { RightLabel = "→→" },
                        Cperm:can("open.world.tools"), {}, menu_world_tools)
                    RageUI.Button("Classement Staff", nil, { RightLabel = "→→" },
                        true, {
                            onSelected = function()
                                RefreshStaffLeaderboard()
                            end
                        }, menu_staff_leaderboard)
                    -- ParislifeRP : onglet réservé au Fondateur (vérifié aussi côté serveur)
                    if IsFounder() then
                        RageUI.Button("~r~Événements", "Lancer un événement automatique (Brinks, camion...) à l'emplacement de ton choix.",
                            { RightLabel = "→→" }, true, {
                                onSelected = function() RefreshFounderEvents() end
                            }, menu_founder_events)
                    end
                    RageUI.Button(Lang['fifth_button'] .. "", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.rank"), {
                        }, menu_gestion_rank)
                    RageUI.Button("Give Items", "Se donner des items (ox_inventory)", { RightLabel = "→→" },
                        Cperm:can("open.gestion.rank") and not (my_data and my_data.group == "gm"), {
                            onSelected = function()
                                if #allItemsList == 0 then
                                    ESX.TriggerServerCallback('WolfAdmin:getItemList', function(items)
                                        allItemsList = items or {}
                                        filteredItems = allItemsList
                                    end)
                                end
                                giveItemSearch = ""
                                filteredItems = allItemsList
                            end
                        }, menu_give_items)
                    else
                        RageUI.Separator("")
                        RageUI.Separator("Joueurs: ~r~" .. (count_table(Cplayers:get_all_online())) .. " ~w~| Staff: ~g~" .. count_table(Cplayers:getAllStaffOnDuty()))
                        RageUI.Separator("Reports en attente : ~o~" .. count_report(report_list))
                        if Cperm:can("desactivate.player.reportInfo") then
                            RageUI.Checkbox("Activer les informations report", nil, desactivate_reportsInfo, {}, {
                                onUnChecked = function()
                                    desactivate_reportsInfo = false
                                end,
                                onChecked = function()
                                    desactivate_reportsInfo = true
                                end,
                            })
                            RageUI.Checkbox("Activer les informations métiers", nil, desactivate_jobsInfo, {}, {
                                onUnChecked = function()
                                    desactivate_jobsInfo = false
                                end,
                                onChecked = function()
                                    desactivate_jobsInfo = true
                                end,
                            })
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_jobs, function()
                    if #jobsList == 0 then
                        RageUI.Separator("~r~Aucun métier trouvé")
                        RageUI.Button("~g~Actualiser les métiers", nil, {}, true, {
                            onSelected = function()
                                RefreshJobs()
                            end
                        })
                        return
                    end

                    selectedJobName = jobsList[selectedJobIndex]
                    local job = jobsData[selectedJobName]
                    local jobLabel = job.label or selectedJobName
                    local players = job.players or {}
                    local countPlayers = #players

                    RageUI.Separator(("Entreprise : ~b~%s"):format(jobLabel))
                    RageUI.Separator(("Employés connectés : ~b~%d"):format(countPlayers))

                    RageUI.List(
                        "Sélectionner un métier",
                        (function()
                            local labels = {}
                            for _, jobName in ipairs(jobsList) do
                                local j = jobsData[jobName]
                                local lbl = j and j.label or jobName
                                table.insert(labels, lbl)
                            end
                            return labels
                        end)(),
                        selectedJobIndex,
                        nil,
                        {},
                        true,
                        {
                            onListChange = function(i, item)
                                selectedJobIndex = i
                                selectedJobName = jobsList[selectedJobIndex]
                                selectedPlayerIndex = 1
                            end
                        }
                    )

                    RageUI.Button("Gérer les employés", "Voir et gérer les employés de cette entreprise.", {},
                        countPlayers > 0, {
                            onSelected = function()
                                selectedPlayerIndex = 1
                            end
                        }, menu_gestion_jobs_players)

                    -- ParislifeRP : coffres d'entreprise (gérés par PRLF_discordRPC > coffrejob)
                    RageUI.Button("Créer un coffre", "Crée un coffre pour cette entreprise, à ta position.", { RightLabel = "→" }, true, {
                        onSelected = function()
                            local jobName = selectedJobName
                            menu_IsOpen_bool = false
                            RageUI.Visible(menu_gestion_jobs, false)
                            RageUI.Visible(main_menu, false)
                            TriggerEvent('prlf_coffres:openCreate', jobName)
                        end
                    })
                    RageUI.Button("Liste des coffres", "Tous les coffres de cette entreprise (config + créés en jeu).", { RightLabel = "→→" }, true, {
                        onSelected = function()
                            PRLF_CoffresJob = selectedJobName
                            PRLF_CoffresList = nil -- chargement en cours
                            PRLF_CoffreDeleteConfirm = false
                            CreateThread(function()
                                local ok, list = pcall(function() return exports['PRLF_discordRPC']:CoffresList(PRLF_CoffresJob) end)
                                PRLF_CoffresList = (ok and list) or {}
                            end)
                        end
                    }, menu_gestion_jobs_coffres)

                    RageUI.Button("~g~Actualiser la liste", nil, {}, true, {
                        onSelected = function()
                            RefreshJobs()
                        end
                    })
                end)

                -- ParislifeRP : liste des coffres de l'entreprise (PRLF_discordRPC > coffrejob)
                RageUI.IsVisible(menu_gestion_jobs_coffres, function()
                    if PRLF_CoffresList == nil then
                        RageUI.Separator("~c~Chargement des coffres...")
                        return
                    end
                    if #PRLF_CoffresList == 0 then
                        RageUI.Separator("~r~Aucun coffre pour cette entreprise")
                        return
                    end
                    RageUI.Separator(("~b~%d~s~ coffre(s)"):format(#PRLF_CoffresList))
                    for i, c in ipairs(PRLF_CoffresList) do
                        local tag = c.origin == 'created' and "~g~créé en jeu" or "~b~config"
                        RageUI.Button(c.label, ("Accès : %s\nOrigine : %s"):format(c.access or "-", tag), { RightLabel = "→" }, true, {
                            onSelected = function()
                                PRLF_CoffreSelected = c
                                PRLF_CoffreDeleteConfirm = false
                            end
                        }, menu_gestion_jobs_coffre)
                    end
                end)

                RageUI.IsVisible(menu_gestion_jobs_coffre, function()
                    local c = PRLF_CoffreSelected
                    if not c then
                        RageUI.Separator("~r~Aucun coffre sélectionné")
                        return
                    end
                    RageUI.Separator(("~b~%s"):format(c.label))
                    RageUI.Separator(("Accès : ~b~%s"):format(c.access or "-"))
                    RageUI.Button("Me téléporter au coffre", nil, {}, true, {
                        onSelected = function()
                            SetEntityCoords(PlayerPedId(), c.x + 0.0, c.y + 0.0, c.z + 0.0, false, false, false, false)
                        end
                    })
                    RageUI.Button("Déplacer le coffre ici", "Le coffre est remis à ta position actuelle.", {}, true, {
                        onSelected = function()
                            CreateThread(function()
                                local ok = exports['PRLF_discordRPC']:CoffreMove(c.id)
                                if ok then
                                    local p = GetEntityCoords(PlayerPedId())
                                    c.x, c.y, c.z = p.x, p.y, p.z
                                end
                            end)
                        end
                    })
                    if not PRLF_CoffreDeleteConfirm then
                        RageUI.Button("~r~Supprimer le coffre", "Le point disparaît. Le contenu n'est pas effacé.", {}, true, {
                            onSelected = function()
                                PRLF_CoffreDeleteConfirm = true
                            end
                        })
                    else
                        RageUI.Button("~r~Confirmer la suppression", "Appuie encore pour supprimer définitivement ce coffre.", {}, true, {
                            onSelected = function()
                                PRLF_CoffreDeleteConfirm = false
                                CreateThread(function()
                                    local ok = exports['PRLF_discordRPC']:CoffreDelete(c.id)
                                    if ok and PRLF_CoffresList then
                                        for i, v in ipairs(PRLF_CoffresList) do
                                            if v.id == c.id then table.remove(PRLF_CoffresList, i) break end
                                        end
                                        PRLF_CoffreSelected = nil -- « Aucun coffre sélectionné » : retour avec Échap
                                    end
                                end)
                            end
                        })
                    end
                end)

                RageUI.IsVisible(menu_gestion_jobs_players, function()
                    if not selectedJobName or not jobsData[selectedJobName] then
                        RageUI.Separator("~r~Aucun métier sélectionné")
                        return
                    end

                    local job = jobsData[selectedJobName]
                    local jobLabel = job.label or selectedJobName
                    local players = job.players or {}

                    RageUI.Separator(("Entreprise : ~b~%s"):format(jobLabel))
                    RageUI.Separator(("Employés connectés : ~b~%d"):format(#players))

                    if #players == 0 then
                        RageUI.Separator("~r~Aucun employé connecté")
                        return
                    end

                    for _, ply in ipairs(players) do
                        local status = ply.isOnline and "~g~[EN LIGNE]~s~" or "~r~[HORS LIGNE]~s~"
                        local srcText = ply.isOnline and ("[ID: %d] "):format(ply.source) or ""
                        local line = ("%s %s%s"):format(
                            status,
                            srcText,
                            ply.name or "Inconnu"
                        )

                        local desc = ("Nom: %s\nGrade: %s (n°%s)\nMétier: %s\nStatut: %s"):format(
                            ply.name or "Inconnu",
                            ply.grade_label or "?",
                            tostring(ply.grade or "?"),
                            ply.job_label or ply.job or "?",
                            ply.isOnline and "En ligne" or "Hors ligne"
                        )

                        RageUI.Button(line, desc, {}, true, {
                            onSelected = function()
                                if ply.isOnline and ply.source then
                                    TriggerServerEvent('ryze:firePlayerFromJob', ply.source, selectedJobName)
                                else
                                    TriggerServerEvent('ryze:fireOfflinePlayerFromJob', ply.identifier, selectedJobName)
                                end
                            end
                        })
                    end
                end)

                -- ============================================================
                -- GESTION GROUPE/CITÉ (job2)
                -- ============================================================
                RageUI.IsVisible(menu_gestion_groups, function()
                    if #groupsList == 0 then
                        RageUI.Separator("~r~Aucun groupe trouvé")
                        RageUI.Button("~g~Actualiser les groupes", nil, {}, true, {
                            onSelected = function() RefreshGroups() end
                        })
                        return
                    end

                    selectedGroupName = groupsList[selectedGroupIndex]
                    local group = groupsData[selectedGroupName]
                    local groupLabel = group.label or selectedGroupName
                    local players = group.players or {}

                    RageUI.Separator(("Groupe/Cité : ~b~%s"):format(groupLabel))
                    RageUI.Separator(("Membres : ~b~%d"):format(#players))

                    RageUI.List(
                        "Sélectionner un groupe",
                        (function()
                            local labels = {}
                            for _, gName in ipairs(groupsList) do
                                local g = groupsData[gName]
                                table.insert(labels, g and g.label or gName)
                            end
                            return labels
                        end)(),
                        selectedGroupIndex, nil, {}, true,
                        {
                            onListChange = function(i, item)
                                selectedGroupIndex = i
                                selectedGroupName = groupsList[selectedGroupIndex]
                            end
                        }
                    )

                    RageUI.Button("Gérer les membres", "Voir et gérer les membres du groupe.", {},
                        #players > 0, {}, menu_gestion_groups_players)

                    RageUI.Button("~g~Actualiser la liste", nil, {}, true, {
                        onSelected = function() RefreshGroups() end
                    })
                end)

                RageUI.IsVisible(menu_gestion_groups_players, function()
                    if not selectedGroupName or not groupsData[selectedGroupName] then
                        RageUI.Separator("~r~Aucun groupe sélectionné")
                        return
                    end

                    local group = groupsData[selectedGroupName]
                    local groupLabel = group.label or selectedGroupName
                    local players = group.players or {}

                    RageUI.Separator(("Groupe/Cité : ~b~%s"):format(groupLabel))
                    RageUI.Separator(("Membres : ~b~%d"):format(#players))

                    if #players == 0 then
                        RageUI.Separator("~r~Aucun membre")
                        return
                    end

                    for _, ply in ipairs(players) do
                        local status = ply.isOnline and "~g~[EN LIGNE]~s~" or "~r~[HORS LIGNE]~s~"
                        local srcText = ply.isOnline and ("[ID: %d] "):format(ply.source) or ""
                        local line = ("%s %s%s"):format(
                            status, srcText, ply.name or "Inconnu"
                        )

                        local desc = ("Nom: %s\nGrade: %s (n°%s)\nGroupe: %s\nStatut: %s"):format(
                            ply.name or "Inconnu",
                            ply.grade_label or "?",
                            tostring(ply.grade or "?"),
                            ply.job_label or ply.job or "?",
                            ply.isOnline and "En ligne" or "Hors ligne"
                        )

                        RageUI.Button(line, desc, {}, true, {
                            onSelected = function()
                                if ply.isOnline and ply.source then
                                    TriggerServerEvent('ryze:firePlayerFromJob2', ply.source, selectedGroupName)
                                else
                                    TriggerServerEvent('ryze:fireOfflinePlayerFromJob2', ply.identifier,
                                        selectedGroupName)
                                end
                                Citizen.SetTimeout(500, RefreshGroups)
                            end
                        })
                    end
                end)

                RageUI.IsVisible(menu_founder_events, FounderEventsMenu)
                RageUI.IsVisible(menu_founder_events_loc, FounderEventsLocationMenu)

                RageUI.IsVisible(menu_staff_leaderboard, function()
                    if #staffLeaderboard == 0 then
                        RageUI.Separator("~r~Aucune donnée de classement")
                        RageUI.Button("~g~Actualiser", nil, {}, true, {
                            onSelected = function() RefreshStaffLeaderboard() end
                        })
                        return
                    end

                    RageUI.Separator("~y~Classement du Staff")
                    RageUI.Button("~g~Actualiser", nil, {}, true, {
                        onSelected = function() RefreshStaffLeaderboard() end
                    })

                    for rank, staff in ipairs(staffLeaderboard) do
                        local medalColor = rank == 1 and "~y~" or (rank == 2 and "~c~" or (rank == 3 and "~o~" or "~w~"))
                        local label = ("%s#%d ~w~%s"):format(medalColor, rank, staff.staff_name or "Inconnu")
                        local ratingText = "aucun avis"
                        if (tonumber(staff.total_ratings) or 0) > 0 then
                            ratingText = ("%.1f/5 (%d avis)"):format(tonumber(staff.avg_stars) or 0,
                                tonumber(staff.total_ratings))
                        end
                        local desc = ("Reports: %d | Jails: %d | Note: %s"):format(
                            staff.reports_taken or 0, staff.jails_given or 0, ratingText
                        )

                        RageUI.Button(label, desc, { RightLabel = ("~b~%d reports"):format(staff.reports_taken or 0) },
                            true, {})
                    end
                end)

                -- ============================================================
                -- GIVE ITEMS (ox_inventory)
                -- ============================================================
                RageUI.IsVisible(menu_give_items, function()
                    RageUI.Separator("~p~Give Items (ox_inventory)")

                    local searchLabel = giveItemSearch ~= "" and ("~b~Recherche: ~w~" .. giveItemSearch) or
                        "~c~Rechercher un item..."
                    RageUI.Button(searchLabel, "Tapez pour filtrer les items", {}, true, {
                        onSelected = function()
                            -- fenêtre de saisie NUI (le clavier natif bugue sur ce build)
                            local input = KeyboardInput("Rechercher un item", giveItemSearch, 50)
                            giveItemSearch = input or ""
                            FilterGiveItems()
                        end
                    })

                    if giveItemSearch ~= "" then
                        RageUI.Button("~r~Effacer la recherche", "Afficher tous les items", {}, true, {
                            onSelected = function()
                                giveItemSearch = ""
                                FilterGiveItems()
                            end
                        })
                    end

                    -- ParislifeRP : quantité rapide (liste) ou saisie libre (1 à 1000, limite du serveur)
                    local presets = { 1, 5, 10, 25, 50, 100, 250, 500, 1000 }
                    local labels, presetIndex = {}, nil
                    for i, v in ipairs(presets) do
                        labels[i] = tostring(v)
                        if v == giveItemCount then presetIndex = i end
                    end
                    if not presetIndex then
                        labels[#labels + 1] = tostring(giveItemCount) .. " (saisi)"
                        presetIndex = #labels
                    end
                    RageUI.List("Quantité", labels, presetIndex, "Quantité rapide (flèches gauche / droite)", { RightLabel = "~g~x" .. giveItemCount }, true, {
                        onListChange = function(i)
                            if presets[i] then giveItemCount = presets[i] end
                        end
                    })
                    RageUI.Button("Saisir une quantité", "Taper la quantité exacte (1 à 1000)", { RightLabel = "~g~x" .. giveItemCount }, true, {
                        onSelected = function()
                            local input = KeyboardInput("Quantité (1 à 1000)", tostring(giveItemCount), 4)
                            local n = tonumber(input)
                            if n then
                                n = math.floor(n)
                                if n < 1 then n = 1 end
                                if n > 1000 then n = 1000 end
                                giveItemCount = n
                            else
                                ShowNotification("~r~Quantité invalide.")
                            end
                        end
                    })

                    -- Refresh
                    RageUI.Button("~g~Actualiser la liste", "Recharger les items depuis ox_inventory", {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('WolfAdmin:getItemList', function(items)
                                allItemsList = items or {}
                                FilterGiveItems()
                            end)
                        end
                    })

                    RageUI.Separator(("~w~Résultats: ~b~%d items"):format(#filteredItems))

                    -- Item list (cap at 50)
                    local maxShow = math.min(#filteredItems, 50)
                    for i = 1, maxShow do
                        local item = filteredItems[i]
                        RageUI.Button(
                            item.label,
                            ("Item: %s | Quantité: %d"):format(item.name, giveItemCount),
                            { RightLabel = "~g~Give" },
                            true,
                            {
                                onSelected = function()
                                    exports["wolf-admin"]:GetAllFunction("WolfAdmin:giveItem", item.name, giveItemCount)
                                end
                            }
                        )
                    end

                    if #filteredItems > 50 then
                        RageUI.Separator("~o~+ " .. (#filteredItems - 50) .. " items masqués, utilisez la recherche")
                    end

                    if #filteredItems == 0 then
                        RageUI.Separator("~r~Aucun item trouvé")
                    end
                end)

                RageUI.IsVisible(Menu_report, function()
                    if count_report(report_list) > 0 then
                        RageUI.Separator("Gestion des reports")
                        UpdateReportHud(count_report(report_list), GetReportTakenCount())

                        RageUI.List("Type de report", { "Tous", "Non pris en charge", "Pris en charge" }, charge_report,
                            nil, {}, true, {
                                onListChange = function(Index, Item)
                                    charge_report = Index
                                end
                            })

                        for k, v in pairs(report_list) do
                            if (charge_report == 1) or (charge_report == 2 and not v.IsTaken) or (charge_report == 3 and v.IsTaken) then
                                local reportedPlayer = Cplayers:getId(v.id)
                                local rpName = (reportedPlayer and reportedPlayer.esx and reportedPlayer.esx.rp_name) or v.name or "Inconnu"

                                RageUI.Button(
                                    "[" ..
                                    (v.IsTaken and Lang['takeee'] or Lang['not_takeee']) ..
                                    "~s~]~s~ " .. ('%s (ID: %s)'):format(rpName, tostring(v.id or "?")),
                                    ('%s - %s'):format(Lang['reason_report_'], v.raison) or "Raison non détecté !",
                                    { RightLabel = "→→" }, true, {
                                        onSelected = function()
                                            last_selected_report = v
                                        end,
                                        onActive = function()
                                            local isTakenStr = v.IsTaken and ("~b~" .. (v.TakenBy or "Inconnu")) or "~r~Non"
                                            local reportData = {
                                                { "Nom du joueur",     "Id du joueur", "Date",           "Joueurs à proximité", "Pris en charge" },
                                                { rpName,              v.id,           v.date or "Aucune", v.playersProximity, isTakenStr }
                                            }

                                            RageUI.Info("Information du report:", reportData[1], reportData[2])
                                        end
                                    }, Menu_report2)
                            end
                        end
                    else
                        RageUI.Separator()
                        RageUI.Separator(Lang['no_report'])
                        RageUI.Separator()
                    end
                end)

                RageUI.IsVisible(Menu_report2, function()
                    if last_selected_report then
                        RageUI.Separator(Lang['separator_report'])
                        if last_selected_report.IsTaken then
                            RageUI.Separator("Pris en charge par : ~b~" .. (last_selected_report.TakenBy or "Inconnu"))
                        end
                        RageUI.Button(Lang['take_report'], nil, { RightLabel = "→→" }, true, {
                            onSelected = function()
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:report:take",
                                    last_selected_report.identifier)
                                local reportPlayer = Cplayers:getById(last_selected_report.identifier)
                                if reportPlayer then
                                    last_player_selected = reportPlayer
                                    report_locked_player = true
                                end
                            end
                        }, menu_gestion_player_advenced)
                        RageUI.Button("~g~Prendre & Bring", "Prend le report et bring le joueur vers vous.",
                            { RightLabel = "→→" }, true, {
                                onSelected = function()
                                    exports["wolf-admin"]:GetAllFunction("WolfAdmin:report:takeAndBring",
                                        last_selected_report.identifier)
                                    local reportPlayer = Cplayers:getById(last_selected_report.identifier)
                                    if reportPlayer then
                                        last_player_selected = reportPlayer
                                        report_locked_player = true
                                    end
                                end
                            }, menu_gestion_player_advenced)
                        RageUI.Button(Lang['delete_report'], nil, { RightLabel = "→→" }, true, {
                            onSelected = function()
                                RageUI.GoBack()
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:report:remove",
                                    last_selected_report.identifier)
                            end
                        })
                    end
                end)


                RageUI.IsVisible(menu_gestion_veh, function()
                    Target_veh = ESX.Game.GetClosestVehicle()
                    if Target_veh ~= nil then
                        DrawMarker(20, GetEntityCoords(Target_veh).x, GetEntityCoords(Target_veh).y,
                            GetEntityCoords(Target_veh).z + 2.0, 0, 0, 0, 0, 180.0, 0, 1.0, 1.0, 1.0, 255, 255, 255, 255,
                            1, 1, 0, 0)
                    end
                    RageUI.Separator(Lang['separator_vehicle_option'])
                    RageUI.Line()
                    RageUI.Button(Lang['main_title_vehicle_troll_option'] .. "", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.vehicle.troll.menu"), {
                            onSelected = function()
                            end
                        }, menu_gestion_veh_troll)
                    RageUI.Button(Lang['spawn_vehicle'], nil, { RightLabel = "→→" }, Cperm:can("veh.spawn"), {
                        onSelected = function()
                            -- ParislifeRP : nom nettoyé, chargement limité à 10 s (avant : attente infinie
                            -- qui figeait le menu) et spawn réseau via ESX comme le reste du menu
                            local input = KeyboardInput(Lang['spawn_KeyboardInput_vehicle'], "", 100)
                            if not input then return end
                            input = tostring(input):gsub('^%s+', ''):gsub('%s+$', '')
                            local hash = GetHashKey(input)
                            if input == '' or not IsModelInCdimage(hash) or not IsModelAVehicle(hash) then
                                ShowNotification(Lang['spawn_error_vehicle'] .. " : ~w~" .. input)
                                return
                            end
                            RequestModel(hash)
                            local timeout = GetGameTimer() + 10000
                            while not HasModelLoaded(hash) and GetGameTimer() < timeout do
                                Citizen.Wait(10)
                            end
                            if not HasModelLoaded(hash) then
                                ShowNotification("~r~Chargement du modèle trop long : ~w~" .. input)
                                return
                            end
                            local ped = PlayerPedId()
                            ESX.Game.SpawnVehicle(hash, GetEntityCoords(ped), GetEntityHeading(ped), function(veh)
                                if veh and DoesEntityExist(veh) then
                                    SetPedIntoVehicle(ped, veh, -1)
                                    SetEntityAsMissionEntity(veh, true, true)
                                    ShowNotification("~g~Véhicule spawné : ~w~" .. input)
                                else
                                    ShowNotification("~r~Le véhicule n'a pas pu être créé : ~w~" .. input)
                                end
                                SetModelAsNoLongerNeeded(hash)
                            end)
                        end
                    })
                    RageUI.Button(Lang['vehicle_custom_menu_button'], nil, { RightLabel = "→→" }, Cperm:can("veh.custom"),
                        {}, menu_gestion_veh_custom)
                    RageUI.Button(Lang['clean_vehicle'], nil, { RightLabel = "→→" }, Cperm:can("veh.cleen"), {
                        onSelected = function()
                            TriggerEvent("Wolf-Shield-On-Top:staff:clean_veh", Target_veh)
                        end
                    })
                    if Cperm:can("veh.freeze") then
                        RageUI.List(Lang['freeze_vehicle'], { Lang['freeze_vehicle_yes'], Lang['freeze_vehicle_no'] },
                            freeze_index, nil, {}, true, {
                                onListChange = function(Index, Item)
                                    freeze_index = Index
                                end,
                                onSelected = function(Index, Item)
                                    if Index == 1 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:freeze_veh", true, Target_veh)
                                    elseif Index == 2 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:freeze_veh", false, Target_veh)
                                    end
                                end
                            })
                    end
                    if Cperm:can("veh.repair.radius") then
                        RageUI.List(Lang['repair_distance_vehicle'],
                            { Lang['repair_distance_vehicle_1'], Lang['repair_distance_vehicle_10'], Lang
                                ['repair_distance_vehicle_20'], Lang['repair_distance_vehicle_50'], Lang
                                ['repair_distance_vehicle_100'] }, repair_index, nil, {}, Cperm:can("veh.repair.radius"),
                            {
                                onListChange = function(Index, Item)
                                    repair_index = Index
                                end,
                                onSelected = function(Index, Item)
                                    if Index == 1 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:repair_veh", Target_veh)
                                    elseif Index == 2 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:repair_veh_rad", 10, Target_veh)
                                    elseif Index == 3 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:repair_veh_rad", 20, Target_veh)
                                    elseif Index == 4 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:repair_veh_rad", 50, Target_veh)
                                    elseif Index == 5 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:repair_veh_rad", 100, Target_veh)
                                    end
                                end
                            })
                    end

                    if Cperm:can("veh.custom") then
                        RageUI.List(Lang['custom_distance_vehicle'],
                            { Lang['custom_distance_vehicle_1'], Lang['custom_distance_vehicle_10'], Lang
                                ['custom_distance_vehicle_20'], Lang['custom_distance_vehicle_50'], Lang
                                ['custom_distance_vehicle_100'] }, custom_index, nil, {}, Cperm:can("veh.custom"), {
                                onListChange = function(Index, Item)
                                    custom_index = Index
                                end,
                                onSelected = function(Index, Item)
                                    if Index == 1 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:custom_veh_rad", 1, Target_veh)
                                    elseif Index == 2 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:custom_veh_rad", 10, Target_veh)
                                    elseif Index == 3 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:custom_veh_rad", 20, Target_veh)
                                    elseif Index == 4 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:custom_veh_rad", 50, Target_veh)
                                    elseif Index == 5 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:custom_veh_rad", 100, Target_veh)
                                    end
                                end
                            })
                    end
                    if Cperm:can("veh.cleen.radius") then
                        RageUI.List(Lang['clean_distance_vehicle'],
                            { Lang['clean_distance_vehicle_10'], Lang['clean_distance_vehicle_20'], Lang
                                ['clean_distance_vehicle_50'], Lang['clean_distance_vehicle_100'] }, clean_index, nil, {},
                            Cperm:can("veh.cleen.radius"), {
                                onListChange = function(Index, Item)
                                    clean_index = Index
                                end,
                                onSelected = function(Index, Item)
                                    if Index == 1 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:clean_veh_rad", 10, Target_veh)
                                    elseif Index == 2 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:clean_veh_rad", 20, Target_veh)
                                    elseif Index == 3 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:clean_veh_rad", 50, Target_veh)
                                    elseif Index == 4 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:clean_veh_rad", 100, Target_veh)
                                    end
                                end
                            })
                    end

                    if Cperm:can("veh.delete.radius") then
                        RageUI.List(Lang['delete_distance_vehicle'],
                            { Lang['delete_distance_vehicle_1'], Lang['delete_distance_vehicle_10'], Lang
                                ['delete_distance_vehicle_20'], Lang['delete_distance_vehicle_50'], Lang
                                ['delete_distance_vehicle_100'] }, delete_index, nil, {}, Cperm:can("veh.delete.radius"),
                            {
                                onListChange = function(Index, Item)
                                    delete_index = Index
                                end,
                                onSelected = function(Index, Item)
                                    if Index == 1 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:delete_veh_rad", 1, Target_veh)
                                    elseif Index == 2 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:delete_veh_rad", 10, Target_veh)
                                    elseif Index == 3 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:delete_veh_rad", 20, Target_veh)
                                    elseif Index == 4 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:delete_veh_rad", 50, Target_veh)
                                    elseif Index == 5 then
                                        TriggerEvent("Wolf-Shield-On-Top:staff:delete_veh_rad", 100, Target_veh)
                                    end
                                end
                            })
                    end
                end)

                RageUI.IsVisible(menu_gestion_veh_custom, function()
                    local vehicle = getVehicleFromPlayer()
                    if not vehicle then
                        RageUI.Separator(Lang['vehicle_custom_need_vehicle'])
                        RageUI.Separator(Lang['vehicle_custom_need_vehicle_hint'])
                        return
                    end

                    if vehicleCustomState.vehicle ~= vehicle or not vehicleCustomState.initialized then
                        refreshVehicleCustomState(vehicle)
                    end

                    SetVehicleModKit(vehicle, 0)

                    RageUI.Separator((Lang['vehicle_custom_plate']):format(GetVehicleNumberPlateText(vehicle)))

                    RageUI.Button(Lang['vehicle_custom_apply_max'], nil, { RightLabel = "→→" }, true, {
                        onSelected = function()
                            applyMaxVehicleUpgrades(vehicle)
                            refreshVehicleCustomState(vehicle)
                            ShowNotification(Lang['vehicle_custom_apply_max_done'])
                        end
                    })

                    RageUI.Separator(Lang['vehicle_custom_section_performance'])
                    for _, mod in ipairs(vehicleCustomPerformanceMods) do
                        local list = vehicleCustomState.modOptions[mod.type] or { Lang['vehicle_mod_stock'] }
                        local index = vehicleCustomState.modIndices[mod.type] or 1
                        RageUI.List(Lang[mod.label], list, index, nil, {}, #list > 0, {
                            onListChange = function(newIndex)
                                applyVehicleMod(vehicle, mod.type, newIndex)
                            end
                        })
                    end

                    RageUI.Separator(Lang['vehicle_custom_section_visual'])
                    for _, mod in ipairs(vehicleCustomVisualMods) do
                        local list = vehicleCustomState.modOptions[mod.type] or { Lang['vehicle_mod_stock'] }
                        local index = vehicleCustomState.modIndices[mod.type] or 1
                        RageUI.List(Lang[mod.label], list, index, nil, {}, #list > 0, {
                            onListChange = function(newIndex)
                                applyVehicleMod(vehicle, mod.type, newIndex)
                            end
                        })
                    end

                    RageUI.Separator(Lang['vehicle_custom_section_toggle'])
                    RageUI.Checkbox(Lang['vehicle_mod_turbo'], nil, vehicleCustomState.toggles[18] or false, {}, {
                        onChecked = function()
                            ToggleVehicleMod(vehicle, 18, true)
                            vehicleCustomState.toggles[18] = true
                        end,
                        onUnChecked = function()
                            ToggleVehicleMod(vehicle, 18, false)
                            vehicleCustomState.toggles[18] = false
                        end
                    })

                    RageUI.Checkbox(Lang['vehicle_mod_xenon'], Lang['vehicle_mod_xenon_desc'],
                        vehicleCustomState.toggles[22] or false, {}, {
                            onChecked = function()
                                ToggleVehicleMod(vehicle, 22, true)
                                vehicleCustomState.toggles[22] = true
                            end,
                            onUnChecked = function()
                                ToggleVehicleMod(vehicle, 22, false)
                                vehicleCustomState.toggles[22] = false
                            end
                        })

                    if vehicleCustomState.toggles[22] then
                        RageUI.List(Lang['vehicle_mod_headlight_color'], vehicleCustomHeadlightLabels,
                            vehicleCustomState.headlightColourIndex, nil, {}, true, {
                                onListChange = function(newIndex)
                                    setHeadlightColour(vehicle, newIndex)
                                end
                            })
                    end

                    RageUI.Separator(Lang['vehicle_custom_section_paint'])
                    RageUI.List(Lang['vehicle_color_primary'], vehicleCustomColourLabels, vehicleCustomState
                        .primaryIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setPrimaryColourIndex(vehicle, newIndex)
                            end
                        })

                    RageUI.Button(Lang['vehicle_color_primary_custom'], nil,
                        { RightLabel = ('%d, %d, %d'):format(table.unpack(vehicleCustomState.primaryRGB)) }, true, {
                            onSelected = function()
                                local rgb = parseRGBInput(('%d,%d,%d'):format(table.unpack(vehicleCustomState.primaryRGB)))
                                if rgb then
                                    setCustomPrimaryColour(vehicle, rgb)
                                end
                            end
                        })

                    RageUI.List(Lang['vehicle_color_secondary'], vehicleCustomColourLabels,
                        vehicleCustomState.secondaryIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setSecondaryColourIndex(vehicle, newIndex)
                            end
                        })

                    RageUI.Button(Lang['vehicle_color_secondary_custom'], nil,
                        { RightLabel = ('%d, %d, %d'):format(table.unpack(vehicleCustomState.secondaryRGB)) }, true, {
                            onSelected = function()
                                local rgb = parseRGBInput(('%d,%d,%d'):format(table.unpack(vehicleCustomState
                                    .secondaryRGB)))
                                if rgb then
                                    setCustomSecondaryColour(vehicle, rgb)
                                end
                            end
                        })

                    RageUI.List(Lang['vehicle_color_pearl'], vehicleCustomColourLabels,
                        vehicleCustomState.pearlescentIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setPearlescentColour(vehicle, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_color_wheel'], vehicleCustomColourLabels,
                        vehicleCustomState.wheelColourIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setWheelColour(vehicle, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_interior_color'], vehicleCustomColourLabels,
                        vehicleCustomState.interiorColourIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setInteriorColour(vehicle, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_dashboard_color'], vehicleCustomColourLabels,
                        vehicleCustomState.dashboardColourIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setDashboardColour(vehicle, newIndex)
                            end
                        })

                    RageUI.Separator(Lang['vehicle_custom_section_wheels'])
                    RageUI.List(Lang['vehicle_wheel_type'], vehicleCustomWheelTypeLabels,
                        vehicleCustomState.wheelTypeIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setWheelType(vehicle, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_wheel_front'],
                        vehicleCustomState.modOptions[23] or { Lang['vehicle_mod_stock'] },
                        vehicleCustomState.frontWheelIndex or 1, nil, {}, true, {
                            onListChange = function(newIndex)
                                applyWheelMod(vehicle, 23, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_wheel_rear'],
                        vehicleCustomState.modOptions[24] or { Lang['vehicle_mod_stock'] },
                        vehicleCustomState.rearWheelIndex or 1, nil, {}, true, {
                            onListChange = function(newIndex)
                                applyWheelMod(vehicle, 24, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_window_tint'], vehicleCustomWindowTintLabels,
                        vehicleCustomState.windowTintIndex, nil, {}, true, {
                            onListChange = function(newIndex)
                                setWindowTint(vehicle, newIndex)
                            end
                        })

                    RageUI.List(Lang['vehicle_plate_type'], vehicleCustomPlateLabels, vehicleCustomState.plateIndex, nil,
                        {}, true, {
                            onListChange = function(newIndex)
                                setPlateType(vehicle, newIndex)
                            end
                        })

                    RageUI.Separator(Lang['vehicle_custom_section_neon'])
                    RageUI.Checkbox(Lang['vehicle_neon_left'], nil, vehicleCustomState.neon[1], {}, {
                        onChecked = function()
                            setNeonState(vehicle, 1, true)
                        end,
                        onUnChecked = function()
                            setNeonState(vehicle, 1, false)
                        end
                    })
                    RageUI.Checkbox(Lang['vehicle_neon_right'], nil, vehicleCustomState.neon[2], {}, {
                        onChecked = function()
                            setNeonState(vehicle, 2, true)
                        end,
                        onUnChecked = function()
                            setNeonState(vehicle, 2, false)
                        end
                    })
                    RageUI.Checkbox(Lang['vehicle_neon_front'], nil, vehicleCustomState.neon[3], {}, {
                        onChecked = function()
                            setNeonState(vehicle, 3, true)
                        end,
                        onUnChecked = function()
                            setNeonState(vehicle, 3, false)
                        end
                    })
                    RageUI.Checkbox(Lang['vehicle_neon_back'], nil, vehicleCustomState.neon[4], {}, {
                        onChecked = function()
                            setNeonState(vehicle, 4, true)
                        end,
                        onUnChecked = function()
                            setNeonState(vehicle, 4, false)
                        end
                    })

                    RageUI.Button(Lang['vehicle_neon_color'], nil,
                        { RightLabel = ('%d, %d, %d'):format(table.unpack(vehicleCustomState.neonColor)) }, true, {
                            onSelected = function()
                                local rgb = parseRGBInput(('%d,%d,%d'):format(table.unpack(vehicleCustomState.neonColor)))
                                if rgb then
                                    setNeonColour(vehicle, rgb)
                                end
                            end
                        })

                    if vehicleCustomState.hasLivery then
                        local liveryOptions = { Lang['vehicle_mod_stock'] }
                        local liveryCount = GetVehicleLiveryCount(vehicle) or 0
                        for i = 1, liveryCount do
                            liveryOptions[#liveryOptions + 1] = (Lang['vehicle_mod_level']):format(i)
                        end
                        RageUI.List(Lang['vehicle_mod_livery'], liveryOptions, vehicleCustomState.liveryIndex, nil, {},
                            true, {
                                onListChange = function(newIndex)
                                    setLivery(vehicle, newIndex)
                                end
                            })
                    end

                    RageUI.Separator(Lang['vehicle_custom_section_extras'])
                    local hasExtras = false
                    for extraId = 0, 20 do
                        local state = vehicleCustomState.extras[extraId]
                        if state ~= nil then
                            hasExtras = true
                            RageUI.Checkbox((Lang['vehicle_extra_label']):format(extraId), nil, state, {}, {
                                onChecked = function()
                                    toggleVehicleExtra(vehicle, extraId, true)
                                end,
                                onUnChecked = function()
                                    toggleVehicleExtra(vehicle, extraId, false)
                                end
                            })
                        end
                    end
                    if not hasExtras then
                        RageUI.Separator(Lang['vehicle_extra_none'])
                    end
                end)

                RageUI.IsVisible(menu_gestion_veh_troll, function()
                    RageUI.Separator(Lang['separator_vehicle_option'])
                    RageUI.Line()
                    if Cperm:can("show.player.name") then
                        RageUI.Checkbox(Lang['vehicle_boost'], nil, boostVehicule, {}, {
                            onChecked = function()
                                boostVehicule = true
                                local veh = GetVehiclePedIsIn(PlayerPedId(), 0)
                                SetVehicleGravityAmount(veh, 60.0)
                            end,
                            onUnChecked = function()
                                boostVehicule = false
                                local veh = GetVehiclePedIsIn(PlayerPedId(), 0)
                                SetVehicleGravityAmount(veh, 9.8)
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    if Cperm:can("show.player.name") then
                        RageUI.Checkbox(Lang['vehicle_horn_boost'], nil, boostHornVehicule, {}, {
                            onChecked = function()
                                boostHornVehicule = true
                                BoostVehicule(boostHornVehicule)
                            end,
                            onUnChecked = function()
                                boostHornVehicule = false
                                BoostVehicule(boostHornVehicule)
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    if Cperm:can("show.player.name") then
                        RageUI.Checkbox(Lang['vehicle_instant_stop'], nil, instantStopVehicule, {}, {
                            onChecked = function()
                                instantStopVehicule = true
                                InstantStopVehicule(instantStopVehicule)
                            end,
                            onUnChecked = function()
                                instantStopVehicule = false
                                InstantStopVehicule(instantStopVehicule)
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    if Cperm:can("show.player.name") then
                        RageUI.Checkbox(Lang['vehicle_godmode'], nil, vehicleGodMode, {}, {
                            onChecked = function()
                                vehicleGodMode = true
                                SetEntityInvincible(GetVehiclePedIsUsing(PlayerPedId(-1)), vehicleGodMode)
                            end,
                            onUnChecked = function()
                                vehicleGodMode = false
                                SetEntityInvincible(GetVehiclePedIsUsing(PlayerPedId(-1)), vehicleGodMode)
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    RageUI.Button(Lang['do_kick_flip'], nil, { RightLabel = "→→" }, Cperm:can("veh.cleen"), {
                        onSelected = function()
                            local playerPed = PlayerPedId()
                            local playerVeh = GetVehiclePedIsIn(playerPed, true)

                            if DoesEntityExist(playerVeh) then
                                ApplyForceToEntity(playerVeh, 1, 0.0, 0.0, 10.0, 90.0, 0.0, 0.0, 0, 0, 1, 1, 0, 1)
                            end
                        end
                    })

                    RageUI.Button(Lang['do_back_flip'], nil, { RightLabel = "→→" }, Cperm:can("veh.cleen"), {
                        onSelected = function()
                            local playerPed = PlayerPedId()
                            local playerVeh = GetVehiclePedIsIn(playerPed, true)

                            if DoesEntityExist(playerVeh) then
                                ApplyForceToEntity(playerVeh, 1, 0.0, 0.0, 15.0, 0.0, 60.0, 0.0, 0, 0, 1, 1, 0, 0)
                            end
                        end
                    })

                    RageUI.Button(Lang['do_jump'], nil, { RightLabel = "→→" }, Cperm:can("veh.cleen"), {
                        onSelected = function()
                            local playerPed = PlayerPedId()
                            local playerVeh = GetVehiclePedIsIn(playerPed, true)

                            if DoesEntityExist(playerVeh) then
                                ApplyForceToEntity(playerVeh, 1, 0.0, 0.0, 15.0, 0.0, 0.0, 00.0, 0, 1, 0, 1, 0, 0)
                            end
                        end
                    })
                end)
 
 
                RageUI.IsVisible(menu_vehicle_catalogue, function()
                    for _, category in ipairs(WolfAdmin.VehicleCatalogue) do
                        RageUI.Button(category.label, nil, { RightLabel = "→→" }, true, {
                            onSelected = function()
                                selectedCategory = category
                            end
                        }, menu_vehicle_catalogue_list)
                    end
                end)
 
                RageUI.IsVisible(menu_vehicle_catalogue_list, function()
                    if selectedCategory then
                        for _, vehicle in ipairs(selectedCategory.vehicles) do
                            RageUI.Button(vehicle.label, nil, { RightLabel = "→→" }, true, {
                                onSelected = function()
                                    exports["wolf-admin"]:GetAllFunction('WolfAdmin:vehicle:spawnWithKeys', vehicle.model)
                                end
                            })
                        end
                    end
                end)


                RageUI.IsVisible(menu_my_option, function()
                    RageUI.Separator(Lang['separator_personal_option'])
                    if Cperm:can("show.player.name") then
                        RageUI.Checkbox(Lang['show_player_name'], nil, chow_name, {}, {
                            onChecked = function()
                                chow_name = true
                                showNames(chow_name)
                            end,
                            onUnChecked = function()
                                chow_name = false
                                showNames(chow_name)
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    if Cperm:can("desactivate.player.reportInfo") then
                        RageUI.Checkbox("Activer les informations report", nil, desactivate_reportsInfo, {}, {
                            onUnChecked = function()
                                desactivate_reportsInfo = false
                            end,
                            onChecked = function()
                                desactivate_reportsInfo = true
                            end,
                        })
                        RageUI.Checkbox("Activer les informations métiers", nil, desactivate_jobsInfo, {}, {
                            onUnChecked = function()
                                desactivate_jobsInfo = false
                            end,
                            onChecked = function()
                                desactivate_jobsInfo = true
                            end,
                        })
                    end

                    if Cperm:can("desactivate.player.tenue") then
                        RageUI.Checkbox("Désactiver la tenue staff", nil, desactivate_clothes, {}, {
                            onChecked = function()
                                desactivate_clothes = true
                                if not WolfAdmin.DisableStaffOutfit then resetPlayerSkin() end -- ParislifeRP
                            end,
                            onUnChecked = function()
                                desactivate_clothes = false
                                applyStaffSkin()
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    if Cperm:can("show.player.blips") then
                        RageUI.Checkbox(Lang['show_blip_player'], nil, chow_blips_1, {}, {
                            onChecked = function()
                                chow_blips_1 = true
                            end,
                            onUnChecked = function()
                                chow_blips_1 = false
                            end,
                        })
                    end

                    if Cperm:can("delete.lazer") then
                        RageUI.Checkbox(Lang['delete_lazer'], nil, deleteLazer, {}, {
                            onChecked = function()
                                deleteLazer = true
                            end,
                            onUnChecked = function()
                                deleteLazer = false
                            end,
                            onSelected = function(Index)
                            end
                        })
                    end

                    if Cperm:can("open.gestion.player.no.clip") and Cperm:can("open.gestion.player.freecam") then
                        RageUI.Checkbox(Lang["no_clip"], nil, noclip, {}, {
                            onChecked = function()
                                ExecuteCommand("RyzeNoclip")
                                noclip = true
                            end,
                            onUnChecked = function()
                                ExecuteCommand("RyzeNoclip")
                                noclip = false
                            end
                        })
                    end

                    if Cperm:can("admin.player.invisible") then
                        RageUI.Checkbox("Désactiver/Activer l'invisibilité", "Devenir invisible pour les autres joueurs",
                            playerInvisible, {}, {
                                onUnChecked = function()
                                    ToggleInvisible(false)
                                end,
                                onChecked = function()
                                    ToggleInvisible(true)
                                end,
                            })
                    end

                    -- Pour l'invincibilité
                    if Cperm:can("admin.player.invincible") then
                        RageUI.Checkbox("Désactiver/Activer l'invincibilité", "Devenir invincible aux dégâts",
                            playerInvincible, {}, {
                                onUnChecked = function()
                                    ToggleInvincible(false)
                                end,
                                onChecked = function()
                                    ToggleInvincible(true)
                                end,
                            })
                    end

                    RageUI.Button(Lang['tp_marker'], nil, { RightLabel = "→→" }, Cperm:can("tp.marker"), {
                        onSelected = function()
                            TeleportMarker()
                        end
                    })

                    RageUI.Button(Lang['show_coords'], nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.player.show.coords"), {
                            onSelected = function()
                                TriggerEvent("Wolf-Shield-On-Top:staff:show_coord")
                            end
                        })
                end)


                RageUI.IsVisible(menu_gestion_player_advenced, function()
                    report_locked_player = false

                    if last_player_selected then
                        if not last_player_selected.logs and not last_player_selected.fetchingDetails then
                            last_player_selected.fetchingDetails = true
                            TriggerServerCallback("WolfAdmin:player:getDetails", function(data)
                                if data then
                                    for k, v in pairs(data) do
                                        last_player_selected[k] = v
                                    end
                                end
                                last_player_selected.fetchingDetails = nil
                            end, last_player_selected.identifier)
                        end

                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            local isPlayerOnline = Cplayers:is_online(playerExist.identifier)
                            if isPlayerOnline then
                                --------------------------------------------------------------------
                                -- Informations Joueur
                                RageUI.Separator(Lang['separator_player_management'] ..
                                    playerExist.name .. Lang['separator_player_management_2'] .. playerExist.last_id)

                                RageUI.Info(last_player_selected.name, GeneratePlayerInfoText(playerExist), {})

                                --------------------------------------------------------------------
                                -- Communication
                                RageUI.List(Lang['tp_location_config'], nameTpConcat, tp_cfg_index, nil, {},
                                    Cperm:can("tp.in.config.location"), {
                                        onListChange = function(Index, Item)
                                            tp_cfg_index = Index
                                        end,
                                        onSelected = function(Index, Item)
                                            exports["wolf-admin"]:GetAllFunction(
                                                "WolfAdmin:TpConfig",
                                                last_player_selected.last_id, tpCache[Index])
                                        end
                                    })
                                RageUI.Button(Lang['button_revive'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.revive"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction(
                                                "WolfAdmin:revive",
                                                last_player_selected.last_id)
                                        end
                                    })

                                RageUI.Button("Revive (cheater/freekill)", "Réanime le joueur ~g~sans béquilles~s~ (victime de cheat ou de freekill)", { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.revive"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction(
                                                "WolfAdmin:reviveNoCrutch",
                                                last_player_selected.last_id)
                                        end
                                    })

                                RageUI.Button('Heal un joueur', nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.heal"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction("WolfAdmin:heal",
                                                last_player_selected.last_id)
                                        end
                                    })
                                RageUI.Button(Lang['player_identity_button'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.edit"), {
                                        onSelected = function()
                                            PlayerIdentity.prepare(last_player_selected)
                                        end
                                    }, menu_player_identity)
                                RageUI.Button(Lang['button_teleport_to'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.tp"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction("WolfAdmin:tp",
                                                last_player_selected.last_id)
                                        end
                                    })
                                RageUI.Button(Lang['button_bring'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.bring"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction(
                                                "WolfAdmin:tp-to-me",
                                                last_player_selected.last_id)
                                        end
                                    })
                                RageUI.Button(Lang['button_bring-back'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.bringback"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction(
                                                "WolfAdmin:tp-back",
                                                last_player_selected.last_id)
                                        end
                                    })

                                if Cperm:can("open.gestion.player.spectate") then
                                    RageUI.Button(Lang['button_spectate'], nil, { RightLabel = "→→" }, true, {
                                        onSelected = function()
                                            if not isSpectateEnabled then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "ryze:spectate", last_player_selected.last_id)
                                            else
                                                ShowNotification(
                                                    "~r~Vous êtes déjà entrain de surveiller une personne !")
                                            end
                                        end
                                    })
                                end


                                RageUI.Button(Lang['button_send_msg'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.message"), {
                                        onSelected = function()
                                            canControl = false -- NoclipConfig
                                            local message = KeyboardInput(Lang['button_send_msg_keyboardInput'], "", 100)
                                            if message then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:message",
                                                    last_player_selected.last_id,
                                                    message)
                                            end
                                            canControl = true
                                        end
                                    })

                                RageUI.Button(
                                    "Freeze/Défreeze le joueur",
                                    nil,
                                    { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.freeze"),
                                    {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction(
                                                "ryze:freezePlayer", last_player_selected.last_id)
                                        end
                                    }
                                )

                                RageUI.Button(Lang['button_jail'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.jail"), {
                                        onSelected = function()
                                            -- ParislifeRP : fenêtre des sanctions (+ Autre)
                                            OpenJailMenu(last_player_selected.last_id, last_player_selected.name)
                                        end
                                    })


                                RageUI.Button(Lang['button_wipe'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.wipe"), {
                                        onSelected = function()
                                            local suroupas = KeyboardInput("Vous êtes sur de le Wipe ? (oui ou non)", "",
                                                100)
                                            if suroupas == "oui" then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:wipe",
                                                    last_player_selected.identifier, last_player_selected.last_id)
                                            end
                                        end
                                    })

                                if WolfAdmin.DoYouUseESX == "yes" then
                                    RageUI.Button(Lang['button_change_job'], "Changer le métier principal",
                                        { RightLabel = "→→" }, Cperm:can("open.gestion.player.setjob"), {
                                            onSelected = function(Index, Item)
                                                local rLogique = {}
                                                local rGrade = {}
                                                for i = 1, #jobName do
                                                    table.insert(rLogique, {
                                                        label = jobLabel[i],
                                                        value = jobName[i]
                                                    })
                                                    rGrade[jobName[i]] = {}
                                                    for r = 1, #jobGradeName[jobName[i]] do
                                                        table.insert(rGrade[jobName[i]], {
                                                            value = jobGradeName[jobName[i]][r].gradeName,
                                                            label = jobGradeName[jobName[i]][r].gradeLabel
                                                        })
                                                    end
                                                end
                                                local jobSelected = JobMenu(rLogique, rGrade)
                                                if jobSelected then
                                                    exports["wolf-admin"]:GetAllFunction(
                                                        "WolfAdmin:setjob",
                                                        last_player_selected.last_id,
                                                        jobSelected)
                                                end
                                            end
                                        })

                                    RageUI.Button(Lang['button_change_job2'], "Changer le second métier",
                                        { RightLabel = "→→" }, Cperm:can("open.gestion.player.setjob2"), {
                                            onSelected = function(Index, Item)
                                                local rLogique = {}
                                                local rGrade = {}
                                                for i = 1, #factionName do
                                                    table.insert(rLogique, {
                                                        label = factionLabel[i],
                                                        value = factionName[i]
                                                    })
                                                    rGrade[factionName[i]] = {}
                                                    if factionGradeName[factionName[i]] then
                                                        for r = 1, #factionGradeName[factionName[i]] do
                                                            table.insert(rGrade[factionName[i]], {
                                                                value = factionGradeName[factionName[i]][r].gradeName,
                                                                label = factionGradeName[factionName[i]][r].gradeLabel
                                                            })
                                                        end
                                                    end
                                                end
                                                local jobSelected = JobMenu(rLogique, rGrade)
                                                if jobSelected then
                                                    exports["wolf-admin"]:GetAllFunction(
                                                        "WolfAdmin:setjob2",
                                                        last_player_selected.last_id,
                                                        jobSelected)
                                                else
                                                end
                                            end
                                        })
                                end

                                RageUI.Button(Lang['button_change_skin'], nil, { RightLabel = "→→" }, true, {
                                    onSelected = function()
                                        TriggerServerEvent("WolfShield-Best-AntiCheat:open-menu-skin",
                                            last_player_selected.last_id)
                                    end
                                })

                                RageUI.Button(Lang['button_give_cashmoney'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.giveargent"), {
                                        onSelected = function()
                                            local nombre = KeyboardInput(Lang['button_give_cashmoney_KeyboardInput'], "",
                                                100)
                                            if nombre then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:giveargent",
                                                    last_player_selected.last_id,
                                                    nombre)
                                            end
                                        end
                                    })

                                RageUI.Button(Lang['button_give_bankmoney'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.giveargentbank"), {
                                        onSelected = function()
                                            local nombre_banque = KeyboardInput(
                                                Lang['button_give_bankmoney_KeyboardInput'],
                                                "", 100)
                                            if nombre_banque then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:giveargentbank",
                                                    last_player_selected.last_id, nombre_banque)
                                            end
                                        end
                                    })

                                RageUI.Button(Lang['button_give_dirtymoney'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.giveargentdirty"), {
                                        onSelected = function()
                                            local nombre_banque = KeyboardInput(
                                                Lang['button_give_dirtymoney_KeyboardInput'],
                                                "", 100)
                                            if nombre_banque then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:giveargentsale",
                                                    last_player_selected.last_id, nombre_banque)
                                            end
                                        end
                                    })

                                RageUI.Button("~b~Ouvrir Inventaire", "Ouvre l'inventaire via ox_inventory",
                                    { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.see.inventory"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction("WolfAdmin:openStaffInventory",
                                                last_player_selected.last_id)
                                            menu_IsOpen_bool = false
                                        end
                                    })
                                RageUI.Button(Lang['button_take_player_screen'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.take.screen"), {
                                        onSelected = function()
                                            exports["wolf-admin"]:GetAllFunction(
                                                "WolfAdmin:screenshot",
                                                last_player_selected.last_id)
                                        end
                                    })
                                --------------------------------------------------------------------
                                -- Historique / Listes
                                RageUI.Button(Lang['button_list_screen'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.list.screen"), {
                                        onSelected = function() end
                                    }, menu_gestion_player_screenshot)
                                RageUI.Button(Lang['button_list_jail'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.list.jail"), {
                                        onSelected = function() end
                                    }, menu_gestion_player_jail)
                                RageUI.Button(Lang['button_list_vehicule'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.list.veh"), {
                                        onSelected = function() end
                                    }, menu_gestion_player_veh)
                            else
                                --------------------------------------------------------------------
                                -- Gestion Joueur Hors Ligne
                                RageUI.Separator(playerExist.name ..
                                    Lang['separator_list_offline2'] .. playerExist.last_id .. Lang
                                    ['separator_list_offline3'])
                                RageUI.Line()

                                RageUI.Info(last_player_selected.name, GeneratePlayerInfoText(playerExist), {})


                                RageUI.Button("Changer la position (hors ligne)", nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.posihl"), {
                                        onSelected = function()
                                            local coords = GetEntityCoords(PlayerPedId())
                                            local x = coords.x
                                            local y = coords.y
                                            local z = coords.z
                                            if x and y and z then
                                                coords = vector3(tonumber(x), tonumber(y), tonumber(z))
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:changecoordsof",
                                                    last_player_selected.identifier, json.encode(coords))
                                            end
                                        end
                                    })

                                RageUI.Button("Changer métier (hors ligne)", "Changer le métier principal",
                                    { RightLabel = "→→" }, Cperm:can("open.gestion.player.changejoboff"), {
                                        onSelected = function(Index, Item)
                                            local rLogique = {}
                                            local rGrade = {}
                                            for i = 1, #jobName do
                                                table.insert(rLogique, {
                                                    label = jobLabel[i],
                                                    value = jobName[i]
                                                })
                                                rGrade[jobName[i]] = {}
                                                for r = 1, #jobGradeName[jobName[i]] do
                                                    table.insert(rGrade[jobName[i]], {
                                                        value = jobGradeName[jobName[i]][r].gradeName,
                                                        label = jobGradeName[jobName[i]][r].gradeLabel
                                                    })
                                                end
                                            end
                                            local jobSelected = JobMenu(rLogique, rGrade)
                                            if jobSelected then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:setjobOffline",
                                                    last_player_selected.identifier, jobSelected)
                                            end
                                        end
                                    })

                                RageUI.Button("Changer cité/groupe (hors ligne)", "Changer le métier principal",
                                    { RightLabel = "→→" }, Cperm:can("open.gestion.player.changejob2off"),
                                    {
                                        onSelected = function(Index, Item)
                                            local rLogique = {}
                                            local rGrade = {}
                                            for i = 1, #factionName do
                                                table.insert(rLogique, {
                                                    label = factionLabel[i],
                                                    value = factionName[i]
                                                })
                                                rGrade[factionName[i]] = {}
                                                if factionGradeName[factionName[i]] then
                                                    for r = 1, #factionGradeName[factionName[i]] do
                                                        table.insert(rGrade[factionName[i]], {
                                                            value = factionGradeName[factionName[i]][r].gradeName,
                                                            label = factionGradeName[factionName[i]][r].gradeLabel
                                                        })
                                                    end
                                                end
                                            end
                                            local jobSelected = JobMenu(rLogique, rGrade)
                                            if jobSelected then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:setjob2Offline",
                                                    last_player_selected.identifier, jobSelected)
                                            end
                                        end
                                    })

                                RageUI.Button(Lang['button_wipe'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.wipe"), {
                                        onSelected = function()
                                            local suroupas = KeyboardInput("Vous êtes sur de le Wipe ? (oui ou non)", "",
                                                100)
                                            if suroupas == "oui" then
                                                exports["wolf-admin"]:GetAllFunction(
                                                    "WolfAdmin:wipe",
                                                    last_player_selected.identifier, last_player_selected.last_id)
                                            end
                                        end
                                    })

                                RageUI.Button(Lang['button_list_screen'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.list.screen"), {
                                        onSelected = function() end
                                    }, menu_gestion_player_screenshot)
                                RageUI.Button(Lang['button_list_jail'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.list.jail"), {
                                        onSelected = function() end
                                    }, menu_gestion_player_jail)
                                RageUI.Button(Lang['button_list_vehicule'], nil, { RightLabel = "→→" },
                                    Cperm:can("open.gestion.player.list.veh"), {
                                        onSelected = function() end
                                    }, menu_gestion_player_veh)
                            end
                        else
                            RageUI.Separator("~r~ERROR 404")
                        end
                    end
                end)


                RageUI.IsVisible(menu_gestion_player_veh, function()
                    RageUI.Separator(Lang['button_list_vehicule_offline_after'])
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            if playerExist.esx then
                                if playerExist.esx.veh then
                                    for k, v in pairs(playerExist.esx.veh) do
                                        RageUI.List(v.plate, vehActions, vehActionIndex,
                                            Lang['button_list_vehicule_offline_after_soustiltle_button'],
                                            {}, Cperm:can("open.gestion.player.list.veh.delete"),
                                            {
                                                onListChange = function(i, item)
                                                    vehActionIndex = i
                                                end,
                                                onSelected = function(i, item)
                                                    if i == 1 then
                                                        exports["wolf-admin"]:GetAllFunction(
                                                            "WolfAdmin:deleteVeh", v.plate,
                                                            last_player_selected.identifier)
                                                    elseif i == 2 then
                                                        exports["wolf-admin"]:GetAllFunction(
                                                            "WolfAdmin:vehicle:impound", v.plate)
                                                    elseif i == 3 then
                                                        if v.veh_props and v.veh_props.model then
                                                            local ped = PlayerPedId()
                                                            local coords = GetEntityCoords(ped)
                                                            local heading = GetEntityHeading(ped)
                                                            ESX.Game.SpawnVehicle(v.veh_props.model, coords, heading,
                                                                function(spawnedVeh)
                                                                    ESX.Game.SetVehicleProperties(spawnedVeh, v
                                                                        .veh_props)
                                                                    SetVehicleNumberPlateText(spawnedVeh, v.plate)
                                                                    SetPedIntoVehicle(ped, spawnedVeh, -1)
                                                                    ShowNotification("~g~Véhicule spawné: ~w~" ..
                                                                        (v.veh_name or v.plate))
                                                                end)
                                                        else
                                                            ShowNotification(
                                                                "~r~Impossible de spawn: données véhicule manquantes.")
                                                        end
                                                    end
                                                end
                                            })
                                    end
                                end
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_screenshot, function()
                    RageUI.Separator(Lang['button_list_screen_offline_after'])
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            for k, v in pairs(playerExist.logs.screenshot) do
                                RageUI.Button(Lang['button_list_screen_offline_after_button'] .. "" .. k .. v.date, nil,
                                    { RightLabel = "→→" }, true, {
                                        onSelected = function()
                                            DrawScreen(v.screenshot)
                                        end
                                    })
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_warn, function()
                    RageUI.Separator(Lang['button_list_warn_offline_after'])
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            for k, v in pairs(playerExist.logs.warn) do
                                RageUI.Button(Lang['button_list_warn_offline_after_button'] .. "" .. k .. v.date, nil,
                                    { RightLabel = "→→" }, true, {
                                        onActive = function()
                                            RageUI.Info(
                                                Lang['button_list_warn_offline_after_button'] .. "" .. k .. v.date,
                                                { Lang['button_list_warn_offline_after_reason'] .. "" .. v.raison }, {})
                                        end
                                    })
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_ban, function()
                    RageUI.Separator(Lang['button_list_ban_offline_after'])
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            for k, v in pairs(playerExist.logs.ban) do
                                RageUI.Button(Lang['button_list_screen_offline_after_button'] .. "" .. k .. v.date, nil,
                                    { RightLabel = "→→" }, true, {
                                        onSelected = function()

                                        end
                                    })
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_kick, function()
                    RageUI.Separator(Lang['button_list_kick_offline_after'])
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            for k, v in pairs(playerExist.logs.kick) do
                                RageUI.Button(Lang['button_list_kick_offline_after_button'] .. "" .. k .. v.date, nil,
                                    { RightLabel = "→→" }, true, {

                                    })
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_note, function()
                    RageUI.Separator(Lang['button_list_note_offline_after'])
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        if playerExist then
                            for k, v in pairs(playerExist.logs.note) do
                                RageUI.Button(Lang['button_list_note_offline_after_button'] .. "" .. k .. v.date, nil,
                                    { RightLabel = "→→" }, true, {
                                        onActive = function()
                                            RageUI.Info(
                                                Lang['button_list_note_offline_after_button'] .. "" .. k .. v.date,
                                                { v.note }, {})
                                        end,
                                    })
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_jail, function()
                    if last_player_selected then
                        local playerExist = Cplayers:getById(last_player_selected.identifier)
                        RageUI.Separator(Lang['button_list_jail_offline_after'] .. " (" .. #playerExist.logs.jail .. ")")
                        if playerExist then
                            for k, v in pairs(playerExist.logs.jail) do
                                RageUI.Button(Lang['button_list_jail_offline_after_button'] .. "" .. k .. v.date, nil,
                                    { RightLabel = "→→" }, true, {
                                        onActive = function()
                                            RageUI.Info(
                                                Lang['button_list_jail_offline_after_button'] ..
                                                "" .. k .. " : " .. v.date,
                                                { "Raison : " .. v.reason, "Temps : " .. v.temps, "Par : " .. v.admin },
                                                {})
                                        end,
                                    })
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menu_gestion_rank, function()
                    local _rank = Cperm:get_all()
                    RageUI.Separator("Copier les ")
                    RageUI.List(
                        "Copier les coords",
                        {
                            "vec(x, y, z, h)",
                            "vec(x, y, z)",
                            "x, y, z",
                            "x",
                            "y",
                            "z",
                            "heading (h)",
                            "{x = y = z = h =}"
                        },
                        copycoords_index,
                        nil,
                        {},
                        Cperm:can("copy.coordsvec(xyz)"),
                        {
                            onListChange = function(Index, _)
                                copycoords_index = Index
                            end,
                            onSelected = function(Index, _)
                                -- Récupère une seule fois les coordonnées et l'heading
                                local coords = GetEntityCoords(PlayerPedId())
                                local heading = GetEntityHeading(PlayerPedId())

                                local dataToCopy

                                if Index == 1 then
                                    dataToCopy = string.format("vector4(%f, %f, %f, %f)", coords.x, coords.y, coords.z,
                                        heading)
                                elseif Index == 2 then
                                    dataToCopy = string.format("vector3(%f, %f, %f)", coords.x, coords.y, coords.z)
                                elseif Index == 3 then
                                    dataToCopy = string.format("%f, %f, %f", coords.x, coords.y, coords.z)
                                elseif Index == 4 then
                                    dataToCopy = tostring(coords.x)
                                elseif Index == 5 then
                                    dataToCopy = tostring(coords.y)
                                elseif Index == 6 then
                                    dataToCopy = tostring(coords.z)
                                elseif Index == 7 then
                                    dataToCopy = tostring(heading)
                                elseif Index == 8 then
                                    dataToCopy = string.format("{x = %f, y = %f, z = %f, h = %f},", coords.x, coords.y,
                                        coords.z, heading)
                                end

                                exports.ox_lib:setClipboard(dataToCopy)
                            end
                        }
                    )


                    RageUI.List("Rockstar Editor",
                        { "Start Record", "Stop and Save Record", "Start Record Replay", "Stop Discard Record",
                            "Open Rockstart Editor" }, rockstar_index, nil, {}, Cperm:can("rockstar.tkt"), {
                            onListChange = function(Index, Item)
                                rockstar_index = Index
                            end,
                            onSelected = function(Index, Item)
                                if Index == 1 then
                                    StartRecording(1)
                                elseif Index == 2 then
                                    StopRecordingAndSaveClip()
                                elseif Index == 3 then
                                    StartRecording(0)
                                elseif Index == 4 then
                                    StopRecordingAndDiscardClip()
                                elseif Index == 5 then
                                    NetworkSessionLeaveSinglePlayer()
                                    ActivateRockstarEditor()
                                end
                            end
                        })

                    RageUI.Separator(Lang['separator_dev_grade_option'] ..
                        "" .. count_table(Cperm:get_all()) .. "" .. Lang['separator_dev_grade2_option'])
                    RageUI.Button(Lang['create_rank'], nil, { RightLabel = "→→" }, Cperm:can("open.gestion.rank.create"),
                        {
                            onSelected = function()
                                nom = KeyboardInput(Lang['create_rank_name'], "", 20)
                                label = KeyboardInput(Lang['create_rank_label'], "", 20)
                                if nom == "" or label == "" then
                                    return
                                end
                                template = {
                                    name = nom,
                                    label = label,
                                    color = "~r~",
                                    permission = {
                                        ["open.gestion.player.search"] = true,
                                        ["open.gestion.player.searchalea"] = false,
                                        ["open.gestion.rank"] = false,
                                        ["open.gestion.rank.edit"] = false,
                                        ["open.menu"] = false,
                                        ["open.gestion.player.ad"] = false,
                                        ["open.gestion.vehicle"] = false,
                                        ["open.gestion.vehicle.troll.menu"] = false,
                                        ["open.gestion.rank.create"] = false,
                                        ["open.gestion.player.message"] = false,
                                        ["open.gestion.player.averto"] = false,
                                        ["open.gestion.player"] = false,
                                        ["open.gestion.report"] = false,
                                        ["open.gestion.player.posihl"] = false,
                                        ["open.gestion.player.changejoboff"] = false,
                                        ["open.gestion.player.changejob2off"] = false,
                                        ["open.gestion.player.tp"] = false,
                                        ["open.gestion.player.bring"] = false,
                                        ["open.gestion.player.bringback"] = false,
                                        ["open.gestion.player.jail"] = false,
                                        ["open.gestion.player.msg"] = false,
                                        ["open.gestion.player.kick"] = false,
                                        ["open.gestion.player.ban"] = false,
                                        ["open.gestion.player.wipe"] = false,
                                        ["open.gestion.player.setjob"] = false,
                                        ["open.gestion.player.setjob2"] = false,
                                        ["open.gestion.player.freeze"] = false,
                                        ["open.gestion.player.giveargent"] = false,
                                        ["open.gestion.player.giveargentbank"] = false,
                                        ["open.gestion.player.giveargentdirty"] = false,
                                        ["open.gestion.player.revive"] = false,
                                        ["open.gestion.player.edit"] = false,
                                        ["open.gestion.player.take.screen"] = false,
                                        ["open.gestion.player.take.video"] = false,
                                        ["open.gestion.player.list.screen"] = false,
                                        ["open.gestion.player.warn"] = false,
                                        ["open.gestion.player.list.warn"] = false,
                                        ["open.gestion.player.list.ban"] = false,
                                        ["open.gestion.player.list.kick"] = false,
                                        ["open.gestion.add.note"] = false,
                                        ["open.gestion.list.note"] = false,
                                        ["open.gestion.list.jail"] = false,
                                        ["open.my.option"] = false,
                                        ["open.outils.staff"] = false,
                                        ["open.gestion.metier"] = false,
                                        ["open.world.tools"] = false,
                                        ["chow.name"] = false,
                                        ["rockstar.tkt"] = false,
                                        ["open.gestion.player.see.inventory"] = false,
                                        ["open.gestion.player.list.veh"] = false,
                                        ["open.gestion.player.list.veh.spawn"] = false,
                                        ["open.banlistwolfshield"] = false,
                                        ["open.banlistewolfadmin"] = false,
                                        ["open.gestion.player.list.veh.delete"] = false,
                                        ["show.player.name"] = false,
                                        ["delete.lazer"] = false,
                                        ["tp.marker"] = false,
                                        ["copy.coordsvec(xyz)"] = false,
                                        ["open.gestion.player.no.clip"] = false,
                                        ["open.gestion.player.freecam"] = false,
                                        ["admin.player.invisible"] = false,
                                        ["admin.player.invincible"] = false,

                                        ["open.gestion.player.show.coords"] = false,
                                        --    ["veh.repair"]= false,
                                        ["veh.cleen"] = false,
                                        ["veh.freeze"] = false,
                                        ["veh.repair.radius"] = false,
                                        ["veh.custom"] = false,
                                        ["veh.delete.radius"] = false,
                                        ["veh.spawn"] = false,
                                        ["open.gestion.player.spectate"] = false,
                                        ["chow_blips"] = false,
                                        ["open.gestion.vehicle"] = false,
                                        ["open.gestion.vehicle"] = false,
                                        ["tp.in.config.location"] = false,
                                    },
                                    skin = ''
                                }
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:perm:register",
                                    template)
                            end
                        })
                    RageUI.Button(Lang['list_rank'], nil, { RightLabel = "→→" }, Cperm:can("open.gestion.vehicle"), {
                        onSelected = function()
                        end
                    }, menu_gestion_grade)

                    RageUI.Button(Lang['give_rank'], nil, { RightLabel = "→→" }, true, {
                        onSelected = function()
                            local iddujoueurs = KeyboardInput(Lang['give_rank_id_player'], "", 100)
                            local nomdugrade = KeyboardInput(Lang['give_rank_name_rank'], "", 100)
                            if nomdugrade then
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:setrole",
                                    iddujoueurs, nomdugrade)
                            end
                        end
                    })
                end)
                -- (optionnel) rends getcolor tolérante au nil
                local function getcolor_safe(code)
                    code = code or "~w~"
                    return getcolor and getcolor(code) or "Blanc"
                end

                RageUI.IsVisible(menu_gestion_grade, function()
                    local _rank = Cperm:get_all()
                    for k, v in pairs(_rank) do
                        local color = v.color or "~w~"     -- défaut blanc si nil
                        local label = v.label or "Inconnu" -- fallback label
                        local name  = v.name or "Inconnu"  -- fallback name

                        RageUI.Button(
                            color .. label .. "~s~", -- ⚠️ toujours refermer avec ~s~
                            nil,
                            { RightLabel = "→→" },
                            Cperm:can("open.gestion.rank.edit"),
                            {
                                onSelected = function()
                                    lastrank = v.name
                                end,
                                onActive = function()
                                    local t = {
                                        "Name : ~b~" .. name .. "~s~",
                                        "Color : ~b~" .. getcolor_safe(color) .. "~s~",
                                    }
                                    RageUI.Info(name, t, {})
                                end
                            },
                            menu_gestion_rank_edit
                        )
                    end
                end)

                RageUI.IsVisible(menu_gestion_rank_edit, function()
                    _rank = Cperm:get_all()
                    if Cperm_data and lastrank then
                        RageUI.Separator(Lang['separator_edit_rank'])
                        RageUI.Line()

                        -- Bouton pour modifier le label du rank
                        RageUI.Button(Lang['button_label'], nil, { RightLabel = Cperm_data[lastrank].label }, true, {
                            onSelected = function()
                                local name = KeyboardInput(Lang['button_label_KeyboardInput'], "", 30)
                                if name then
                                    Cperm_data[lastrank].label = name
                                    exports["wolf-admin"]:GetAllFunction("WolfAdmin:perm:update",
                                        Cperm_data[lastrank])
                                end
                            end
                        })

                        -- Liste pour choisir la couleur du rank
                        RageUI.List(
                            Lang['liste_color_rank'],
                            {
                                Lang['red'],
                                Lang['green'],
                                Lang['blue'],
                                Lang['darkblue'],
                                Lang['yellow'],
                                Lang['violet'],
                                Lang['orange'],
                                Lang['grey'],
                                Lang['black'],
                                Lang['white']
                            },
                            color_idx,
                            nil,
                            {},
                            true,
                            {
                                onListChange = function(Index, Item)
                                    color_idx = Index
                                end,

                                onSelected = function(Index, Item)
                                    -- Table des codes correspondant à chaque entrée du menu
                                    local colors = {
                                        [1]  = "~r~", -- Rouge
                                        [2]  = "~g~", -- Vert
                                        [3]  = "~b~", -- Bleu
                                        [4]  = "~d~", -- Bleu foncé
                                        [5]  = "~y~", -- Jaune
                                        [6]  = "~p~", -- Violet
                                        [7]  = "~o~", -- Orange
                                        [8]  = "~c~", -- Gris clair
                                        [9]  = "~u~", -- Noir (fictif)
                                        [10] = "~w~"  -- Blanc
                                    }

                                    -- Appliquer la couleur choisie au grade
                                    Cperm_data[lastrank].color = colors[Index]

                                    -- Sauvegarde / mise à jour côté ressource
                                    exports["wolf-admin"]:GetAllFunction(
                                        "WolfAdmin:perm:update",
                                        Cperm_data[lastrank]
                                    )
                                end,
                            }
                        )

                        RageUI.Separator(Lang['separator_permission_rank'])

                        local permissions = {
                            { label = Lang['open_staff_menu'],                             key = "open.menu" },
                            { label = Lang['report_gestion'],                              key = "open.gestion.report" },
                            { label = Lang['player_gestion'],                              key = "open.gestion.player" },
                            { label = Lang['seach_player'],                                key = "open.gestion.player.search" },
                            { label = Lang['random_teleport'],                             key = "open.gestion.player.searchalea" },
                            { label = Lang['show_player_name'],                            key = "show.player.name" },
                            { label = Lang['delete_lazer'],                                key = "delete.lazer" },
                            { label = Lang['send_msg'],                                    key = "open.gestion.player.message" },
                            { label = Lang['send_avertissement'],                          key = "open.gestion.player.averto" },
                            { label = Lang['rockstar_editor'],                             key = "rockstar.tkt" },
                            { label = Lang['tp_marker'],                                   key = "tp.marker" },
                            { label = Lang['copy_coords_save'],                            key = "copy.coordsvec(xyz)" },
                            { label = Lang['rank_gestion'],                                key = "open.gestion.rank" },
                            { label = Lang['rank_edit'],                                   key = "open.gestion.rank.edit" },
                            { label = Lang['change_player_position_offline_save'],         key = "open.gestion.player.posihl" },
                            { label = "Changer le job offline",                            key = "open.gestion.player.changejoboff" },
                            { label = "Changer le job2 offline",                           key = "open.gestion.player.changejob2off" },
                            { label = Lang['tp_player_s'],                                 key = "open.gestion.player.tp" },
                            { label = Lang['bring_s'],                                     key = "open.gestion.player.bring" },
                            { label = Lang['bring-back_s'],                                key = "open.gestion.player.bringback" },
                            { label = Lang['jail_s'],                                      key = "open.gestion.player.jail" },
                            { label = Lang['send_msg_adv'],                                key = "open.gestion.player.msg" },
                            { label = Lang['kick_s'],                                      key = "open.gestion.player.kick" },
                            { label = Lang['ban_s'],                                       key = "open.gestion.player.ban" },
                            { label = "Wipe un joueur",                                    key = "open.gestion.player.wipe" },
                            { label = Lang['change_job_s'],                                key = "open.gestion.player.setjob" },
                            { label = Lang['change_job2_s'],                               key = "open.gestion.player.setjob2" },
                            { label = "Freeze/Défreeze",                                   key = "open.gestion.player.freeze" },
                            { label = Lang['adv_gestion_player2_s'],                       key = "open.gestion.player.ad" },
                            { label = Lang['revive_s'],                                    key = "open.gestion.player.revive" },
                            { label = "Heal un joueur",                                    key = "open.gestion.player.heal" },
                            { label = "Spectate un joueur",                                key = "open.gestion.player.spectate" },
                            { label = "Modifier l'identité d'un joueur",                   key = "open.gestion.player.edit" },
                            { label = Lang['take_screen_player_s'],                        key = "open.gestion.player.take.screen" },
                            { label = Lang['take_video_player_s'],                         key = "open.gestion.player.take.video" },
                            { label = Lang['list_screen_s'],                               key = "open.gestion.player.list.screen" },
                            { label = Lang['add_warn_s'],                                  key = "open.gestion.player.warn" },
                            { label = Lang['list_warn_s'],                                 key = "open.gestion.player.list.warn" },
                            { label = Lang['list_ban_s'],                                  key = "open.gestion.player.list.ban" },
                            { label = Lang['list_kick_s'],                                 key = "open.gestion.player.list.kick" },
                            { label = Lang['add_note_s'],                                  key = "open.gestion.add.note" },
                            { label = Lang['list_note_s'],                                 key = "open.gestion.list.note" },
                            { label = Lang['list_jail_s'],                                 key = "open.gestion.list.jail" },
                            { label = Lang['my_option_s'],                                 key = "open.my.option" },
                            { label = "Outils staff",                                      key = "open.outils.staff" },
                            { label = "Géstion métier",                                    key = "open.gestion.metier" },
                            { label = "Outils du monde",                                   key = "open.world.tools" },
                            { label = Lang['show_inventory_s'],                            key = "open.gestion.player.see.inventory" },
                            { label = Lang['list_vehicle_s'],                              key = "open.gestion.player.list.veh" },
                            { label = Lang['delelte_player_vehicle'],                      key = "open.gestion.player.list.veh.spawn" },
                            { label = Lang['noclip_s'],                                    key = "open.gestion.player.no.clip" },
                            { label = Lang['freecam_s'],                                   key = "open.gestion.player.freecam" },
                            { label = "Mode Invisible",                                    key = "admin.player.invisible" },
                            { label = "Mode Invincible",                                   key = "admin.player.invincible" },
                            { label = Lang['show_coords_s'],                               key = "open.gestion.player.show.coords" },
                            { label = Lang['clean_vehicle_s'],                             key = "veh.cleen" },
                            { label = Lang['freeze_vehicle_s'],                            key = "veh.freeze" },
                            { label = Lang['freeze_vehicle_s'],                            key = "veh.repair.radius" },
                            { label = Lang['custom_vehicle_s'],                            key = "veh.custom" },
                            { label = Lang['delete_vehicle_radius_s'],                     key = "veh.delete.radius" },
                            { label = Lang['vehicle_gestion_s'],                           key = "open.gestion.vehicle" },
                            { label = Lang['tp_config_s'],                                 key = "tp.in.config.location" },
                            { label = Lang['vehicle_gestion_s_troll'],                     key = "open.gestion.vehicle.troll.menu" },
                            { label = Lang['spawn_vehicle_s'],                             key = "veh.spawn" },
                            { label = Lang['give_cash_money'],                             key = "open.gestion.player.giveargent" },
                            { label = Lang['give_bank_money'],                             key = "open.gestion.player.giveargentbank" },
                            { label = Lang['give_bank_money'],                             key = "open.gestion.player.giveargentdirty" },
                            { label = Lang['spectate_s'],                                  key = "open.gestion.player.spectate" },
                            { label = Lang['show_blips_s'],                                key = "show.player.blips" },
                            { label = "Possibilité de désactiver la tenue staff",          key = "desactivate.player.tenue" },
                            { label = "Possibilité de désactiver les informations report", key = "desactivate.player.reportInfo" },
                        }

                        for _, perm in ipairs(permissions) do
                            createCheckbox(perm.label, perm.key)
                        end

                        RageUI.Button(Lang['delete_rank_s'], nil, { RightLabel = "→→" }, lastrank ~= "user", {
                            onSelected = function()
                                RageUI.GoBack()
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:perm:unregister",
                                    Cperm_data[lastrank])
                            end
                        })
                    end
                end)

                RageUI.IsVisible(menu_gestion_player_search, function()
                    RageUI.Separator(Lang['separator_advanced_search'])
                    RageUI.Line()

                    local searchOptions = {
                        {
                            varName = "last_id_search",
                            label = "Rechercher par ID",
                            prompt = Lang['first_button_KeyboardInput_advanced_search'],
                            transform = tonumber
                        },
                        {
                            varName = "last_name_search",
                            label = "Rechercher par Nom de Joueur",
                            prompt = Lang['second_button_KeyboardInput_advanced_search']
                        },
                        {
                            varName = "job_search",
                            label = "Rechercher par Métier",
                            prompt = "Métier :"
                        },
                        {
                            varName = "group_search",
                            label = "Rechercher par Groupe/Cité",
                            prompt = "Groupe/Cité :"
                        },
                        {
                            varName = "rpname_search",
                            label = "Rechercher un Nom RP",
                            prompt = "Nom RP :",
                            transform = function(input) return string.lower(input) end
                        }
                    }

                    for _, option in ipairs(searchOptions) do
                        if _G[option.varName] == nil then
                            RageUI.Button(option.label, nil, { RightLabel = "→→" }, true, {
                                onSelected = function()
                                    local input = KeyboardInput(option.prompt, "",
                                        option.varName == "rpname_search" and 50 or 30)
                                    if input ~= nil then
                                        _G[option.varName] = option.transform and option.transform(input) or input
                                    end
                                end
                            })
                        end
                    end

                    local anyFilterActive = last_id_search or last_name_search or job_search or rpname_search or
                        group_search

                    if anyFilterActive then
                        RageUI.Separator(Lang['search_advanced_search'])
                        RageUI.Line()

                        local allPlayers = Cplayers:get_all()
                        local filteredPlayers = {}

                        for _, player in pairs(allPlayers) do
                            local matches = false

                            if rpname_search and player and player.esx then
                                local rpNameMatch = false
                                if player.esx.rp_name and string.find(string.lower(player.esx.rp_name), rpname_search) then
                                    rpNameMatch = true
                                elseif player.esx.firstname and player.esx.lastname then
                                    local fullName = string.lower(player.esx.firstname .. " " .. player.esx.lastname)
                                    if string.find(fullName, rpname_search) then
                                        rpNameMatch = true
                                    end
                                end

                                if rpNameMatch then
                                    matches = true
                                end
                            end

                            if group_search and player.esx and player.esx.job2_label and
                                string.find(string.lower(player.esx.job2_label), string.lower(group_search)) then
                                matches = true
                            end

                            if job_search and player.esx and player.esx.job == job_search then
                                matches = true
                            end

                            if last_id_search and player and player.last_id == last_id_search and Cplayers:is_online(player.identifier) then
                                matches = true
                            end

                            if last_name_search and string.find(string.lower(player.name), last_name_search) then
                                matches = true
                            end

                            if matches then
                                table.insert(filteredPlayers, player)
                            end
                        end

                        for _, player in ipairs(filteredPlayers) do
                            local buttonConfig = {
                                onSelected = function() end,
                                onActive = function()
                                    last_player_selected = player
                                    RageUI.Info(player.name, GeneratePlayerInfoText(last_player_selected), {})
                                end
                            }

                            local buttonLabel = Lang['after_advanced_search'] .. "" .. player.last_id ..
                                "~s~] " .. player.name .. Cperm:get(player.group).color ..
                                " [" .. Cperm:get(player.group).label .. "]"

                            RageUI.Button(buttonLabel, nil, { RightLabel = "→→" },
                                Cperm:can("open.gestion.player.ad"), buttonConfig,
                                menu_gestion_player_advenced)
                        end

                        RageUI.Separator(Lang['end_separator_advanced_search'])
                    end

                    -- Reset button
                    RageUI.Button(Lang['third_button_advanced_search'], nil, { RightLabel = "→→" }, true, {
                        onSelected = function()
                            for _, option in ipairs(searchOptions) do
                                _G[option.varName] = nil
                            end
                        end
                    })
                end)

                RageUI.IsVisible(menu_gestion_player, function()
                    RageUI.Separator(Lang['player_gestion'])

                    if (GetGameTimer() - last_cache_refresh) > 5000 then
                        RefreshPlayerCache()
                    end

                    local rPlayers = 0
                    if filter_player == 1 then
                        rPlayers = rOnline
                    elseif filter_player == 2 then
                        rPlayers = rOffline
                    else
                        rPlayers = rTotal
                    end

                    local activeFilters = {}
                    if filter_threats then table.insert(activeFilters, "~r~Menaces") end
                    if filter_newplayers then table.insert(activeFilters, "~y~Nouveaux") end
                    local sort_names = { "ID", "Sécurité", "Temps", "Nom" }
                    local sortInfo = (sort_names[sort_player_mode] or "ID") .. (sort_ascending and " Décroissant" or " Croissant")
                    local filterInfo = #activeFilters > 0 and (" | " .. table.concat(activeFilters, "~s~, ")) or ""


                    RageUI.List(
                        Lang['filter'] .. " (Joueurs: ~y~" .. rPlayers .. "~s~)",
                        { Lang['filter_online'], Lang['filter_offline'], Lang['filter_total'] },
                        filter_player,
                        "Filtrez les joueurs à afficher (En Ligne, Hors Ligne, Tous).",
                        {},
                        true,
                        {
                            onListChange = function(Index, Item)
                                filter_player = Index;
                                current_player_page = 1
                                RefreshPlayerCache()
                            end
                        })

                    RageUI.Button("Filtres & Tri", "Actuel: ~s~[" .. sortInfo .. filterInfo .. "~s~".." ]", { RightLabel = "→→" }, true, {}, menu_gestion_player_sort)

                    RageUI.Button(Lang['advanded_search'], nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.player.search"), {
                            onSelected = function()
                                last_id_search = nil
                                last_name_search = nil
                            end
                        }, menu_gestion_player_search)

                    RageUI.Button((isSpectateEnabled and "Surveiller un autre joueur" or "Surveillance aléatoire"), nil,
                        { RightLabel = "→→" }, Cperm:can("open.gestion.player.searchalea"), {
                            onSelected = function()
                                -- ParislifeRP : on passe d'abord en noclip ; en sortant de la surveillance (E)
                                -- on revient à sa position, toujours en noclip
                                CreateThread(function()
                                    if not noclip and not isSpectateEnabled and Cperm:can("open.gestion.player.no.clip") then
                                        ExecuteCommand("RyzeNoclip")
                                        Wait(400)
                                    end
                                    exports["wolf-admin"]:GetAllFunction("ryzeAdmin:spectateRandom")
                                end)
                            end
                        })

                    RageUI.Button(Lang['ramdom_teleport_button'], nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.player.searchalea"), {
                            onSelected = function()
                                local source = source
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:tpalearoire")
                            end
                        })

                    RageUI.Button("Téléportation JAIL", nil, { RightLabel = "→→" },
                        Cperm:can("open.gestion.player.searchalea"), {
                            onSelected = function()
                                exports["wolf-admin"]:GetAllFunction("WolfAdmin:TpPlayer",
                                    vector3(1651.0923, 2568.4417, 45.5649))
                            end
                        })

                    RageUI.Separator(Lang['separator_player_gestion'])

                    local filtered_players = filtered_players_cache

                    local total_players = #filtered_players
                    local use_pages = (filter_player == 2 or filter_player == 3)
                    local players_per_page = 20
                    local start_idx = 1
                    local end_idx = total_players

                    if use_pages then
                        if not current_player_page then current_player_page = 1 end
                        local total_pages = math.ceil(total_players / players_per_page)
                        if total_pages == 0 then total_pages = 1 end
                        if current_player_page > total_pages then current_player_page = total_pages end

                        RageUI.Separator("~b~Page " ..
                            current_player_page .. " / " .. total_pages .. " ~s~(" .. total_players .. " joueurs)")

                        if total_pages > 1 then
                            if current_player_page > 1 then
                                RageUI.Button("← Page Précédente", nil, {}, true, {
                                    onSelected = function()
                                        current_player_page = current_player_page - 1
                                    end
                                })
                            end
                            if current_player_page < total_pages then
                                RageUI.Button("Page Suivante →", nil, {}, true, {
                                    onSelected = function()
                                        current_player_page = current_player_page + 1
                                    end
                                })
                            end
                        end

                        start_idx = (current_player_page - 1) * players_per_page + 1
                        end_idx = math.min(start_idx + players_per_page - 1, total_players)
                    end

                    for i = start_idx, end_idx do
                        local v = filtered_players[i]
                        if v then
                            local identifier = v.identifier or "unknown"
                            local isOnline   = Cplayers:is_online(identifier)

                            local name       = v.name or ("ID: " .. identifier)
                            local rpName     = (v.esx and (v.esx.rp_name or v.esx.name)) or v.name or "Inconnu"

                            local group      = v.group or "user"
                            local perm       = Cperm:get(group) or {}
                            local color      = perm.color or ""

                            local lastId     = v.last_id or "N/A"

                            local rightLabel = ("Id: %s →"):format(lastId)

                            local mainLabel  = ""
                            if isOnline then
                                mainLabel = ("%s%s - %s"):format(color, name, rpName)
                                if filter_player == 3 then
                                    mainLabel = Lang['if_filter_==_online'] ..
                                        " " .. name .. " " .. color
                                end
                            else
                                mainLabel = name
                                if filter_player == 3 then
                                    mainLabel = Lang['if_filter_==_all'] ..
                                        " " .. name .. " " .. color
                                end
                                rightLabel = "Ancien ID: ~g~" .. lastId .. " ->"
                            end

                            RageUI.Button(
                                mainLabel,
                                nil,
                                { RightLabel = rightLabel },
                                Cperm:can("open.gestion.player.ad"),
                                {
                                    onActive = function()
                                        last_player_selected = v
                                        RageUI.Info(name, GeneratePlayerInfoText(v), {})
                                    end,
                                    onSelected = function()
                                        last_player_selected = v
                                    end
                                },
                                menu_gestion_player_advenced
                            )
                        end
                    end

                    RageUI.Button("Autre joueurs en Jails et Autre", "Cette option est uniquement reservé au fondateur et au développeur", {RightLabel = "→"}, false, {})
                end)

                RageUI.IsVisible(menu_gestion_player_sort, function()
                    RageUI.Separator("~b~Tri")

                    local sort_labels = { "ID", "Sécurité (Threat Score)", "Temps de jeu", "Nom (A-Z)" }
                    RageUI.List(
                        "Trier par",
                        sort_labels,
                        sort_player_mode,
                        nil,
                        {},
                        true,
                        {
                            onListChange = function(Index, Item)
                                sort_player_mode = Index
                                current_player_page = 1
                                RefreshPlayerCache()
                            end
                        }
                    )

                    RageUI.Checkbox(sort_ascending and "Ordre croissant" or "Ordre décroissant",
                        "Inverser l'ordre du tri", sort_ascending, {}, {
                            onChecked = function()
                                sort_ascending = true
                                current_player_page = 1
                                RefreshPlayerCache()
                            end,
                            onUnChecked = function()
                                sort_ascending = false
                                current_player_page = 1
                                RefreshPlayerCache()
                            end,
                            onSelected = function() end
                        })

                    RageUI.Separator("~b~Filtres")

                    RageUI.Checkbox("~y~Menaces potentielles",
                        "Afficher uniquement les joueurs avec un threat score > 50", filter_threats, {}, {
                            onChecked = function()
                                filter_threats = true
                                current_player_page = 1
                                RefreshPlayerCache()
                            end,
                            onUnChecked = function()
                                filter_threats = false
                                current_player_page = 1
                                RefreshPlayerCache()
                            end,
                            onSelected = function() end
                        })

                    RageUI.Checkbox("~g~Nouveaux joueurs < 30 min",
                        "Afficher uniquement les joueurs avec moins de 30 min de jeu", filter_newplayers, {}, {
                            onChecked = function()
                                filter_newplayers = true
                                current_player_page = 1
                                RefreshPlayerCache()
                            end,
                            onUnChecked = function()
                                filter_newplayers = false
                                current_player_page = 1
                                RefreshPlayerCache()
                            end,
                            onSelected = function() end
                        })

                    RageUI.Separator("~b~Actions")

                    RageUI.Button("~r~Réinitialiser les filtres", "Remettre tous les filtres par défaut", {}, true, {
                        onSelected = function()
                            sort_player_mode = 1
                            sort_ascending = false
                            filter_threats = false
                            filter_newplayers = false
                            current_player_page = 1
                            RefreshPlayerCache()
                        end
                    })
                end)

                StaffTools.render()
                WorldTools.render()
                PlayerIdentity.render()
                VehicleCustom.render()

                Citizen.Wait(0)
            end
        end)
    end
end

RegisterCommand("adminNames", function()
    if Cperm:can("show.player.name") then
        chow_name = not chow_name
        showNames(chow_name)
        if chow_name then
            ShowNotification("~g~Affichage des noms activé")
        else
            ShowNotification("~r~Affichage des noms désactivé")
        end

    end
end, false)