state = false
VehicleCustom = {
    menu = nil,
    state = {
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
}

local colourLabels = {}
for i = 0, 159 do
    colourLabels[#colourLabels + 1] = (Lang['vehicle_color_index']):format(i)
end

local windowTints = {
    { label = Lang['vehicle_tint_stock'], value = -1 },
    { label = Lang['vehicle_tint_none'], value = 0 },
    { label = Lang['vehicle_tint_light_smoke'], value = 1 },
    { label = Lang['vehicle_tint_dark_smoke'], value = 2 },
    { label = Lang['vehicle_tint_limo'], value = 3 },
    { label = Lang['vehicle_tint_green'], value = 4 },
}

local plateTypes = {
    { label = Lang['vehicle_plate_blue_on_white'], value = 0 },
    { label = Lang['vehicle_plate_yellow_on_black'], value = 1 },
    { label = Lang['vehicle_plate_yellow_on_blue'], value = 2 },
    { label = Lang['vehicle_plate_blue_on_white_2'], value = 3 },
    { label = Lang['vehicle_plate_blue_on_white_3'], value = 4 },
    { label = Lang['vehicle_plate_yankton'], value = 5 },
}

local headlightColours = {
    { label = Lang['vehicle_xenon_default'], value = -1 },
    { label = Lang['vehicle_xenon_white'], value = 0 },
    { label = Lang['vehicle_xenon_blue'], value = 1 },
    { label = Lang['vehicle_xenon_light_blue'], value = 2 },
    { label = Lang['vehicle_xenon_green'], value = 3 },
    { label = Lang['vehicle_xenon_yellow'], value = 4 },
    { label = Lang['vehicle_xenon_golden'], value = 5 },
    { label = Lang['vehicle_xenon_orange'], value = 6 },
    { label = Lang['vehicle_xenon_red'], value = 7 },
    { label = Lang['vehicle_xenon_pink'], value = 8 },
    { label = Lang['vehicle_xenon_purple'], value = 9 },
    { label = Lang['vehicle_xenon_uv'], value = 10 },
    { label = Lang['vehicle_xenon_mint'], value = 11 },
    { label = Lang['vehicle_xenon_lime'], value = 12 },
    { label = Lang['vehicle_xenon_dark_blue'], value = 13 },
    { label = Lang['vehicle_xenon_dark_purple'], value = 14 },
}

local wheelTypes = {
    { label = Lang['vehicle_wheel_type_stock'], value = 0 },
    { label = Lang['vehicle_wheel_type_sport'], value = 1 },
    { label = Lang['vehicle_wheel_type_muscle'], value = 2 },
    { label = Lang['vehicle_wheel_type_lowrider'], value = 3 },
    { label = Lang['vehicle_wheel_type_suv'], value = 4 },
    { label = Lang['vehicle_wheel_type_offroad'], value = 5 },
    { label = Lang['vehicle_wheel_type_tuner'], value = 6 },
    { label = Lang['vehicle_wheel_type_bike'], value = 7 },
    { label = Lang['vehicle_wheel_type_high_end'], value = 8 },
}

local performanceMods = {
    { type = 11, label = 'vehicle_mod_engine' },
    { type = 12, label = 'vehicle_mod_brakes' },
    { type = 13, label = 'vehicle_mod_transmission' },
    { type = 15, label = 'vehicle_mod_suspension' },
    { type = 16, label = 'vehicle_mod_armor' },
}

local visualMods = {
    { type = 0, label = 'vehicle_mod_spoiler' },
    { type = 1, label = 'vehicle_mod_front_bumper' },
    { type = 2, label = 'vehicle_mod_rear_bumper' },
    { type = 3, label = 'vehicle_mod_side_skirt' },
    { type = 4, label = 'vehicle_mod_exhaust' },
    { type = 5, label = 'vehicle_mod_frame' },
    { type = 6, label = 'vehicle_mod_grille' },
    { type = 7, label = 'vehicle_mod_hood' },
    { type = 8, label = 'vehicle_mod_fender' },
    { type = 9, label = 'vehicle_mod_right_fender' },
    { type = 10, label = 'vehicle_mod_roof' },
    { type = 14, label = 'vehicle_mod_horn' },
}

function buildValueLookup(items)
    local lookup = {}
    for index, item in ipairs(items) do
        lookup[item.value] = index
    end
    return lookup
end

function extractLabels(items)
    local labels = {}
    for i, item in ipairs(items) do
        labels[i] = item.label
    end
    return labels
end

local windowTintLookup = buildValueLookup(windowTints)
local plateLookup = buildValueLookup(plateTypes)
local headlightLookup = buildValueLookup(headlightColours)
local wheelTypeLookup = buildValueLookup(wheelTypes)

local windowTintLabels = extractLabels(windowTints)
local plateLabels = extractLabels(plateTypes)
local headlightLabels = extractLabels(headlightColours)
local wheelTypeLabels = extractLabels(wheelTypes)

function parseRGBInput(defaultText)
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

function getVehicleFromPlayer()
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

function setVehicleInteriorColourCompat(vehicle, colour)
    if SetVehicleInteriorColour then
        SetVehicleInteriorColour(vehicle, colour)
    elseif SetVehicleInteriorColor then
        SetVehicleInteriorColor(vehicle, colour)
    end
end

function setVehicleDashboardColourCompat(vehicle, colour)
    if SetVehicleDashboardColour then
        SetVehicleDashboardColour(vehicle, colour)
    elseif SetVehicleDashboardColor then
        SetVehicleDashboardColor(vehicle, colour)
    end
end

function getVehicleInteriorColourCompat(vehicle)
    if GetVehicleInteriorColour then
        return GetVehicleInteriorColour(vehicle)
    elseif GetVehicleInteriorColor then
        return GetVehicleInteriorColor(vehicle)
    end
    return 0
end

function getVehicleDashboardColourCompat(vehicle)
    if GetVehicleDashboardColour then
        return GetVehicleDashboardColour(vehicle)
    elseif GetVehicleDashboardColor then
        return GetVehicleDashboardColor(vehicle)
    end
    return 0
end


function refreshVehicleState(moduleState, vehicle)
    moduleState.vehicle = vehicle
    moduleState.initialized = true
    moduleState.modIndices = {}
    moduleState.modOptions = {}
    moduleState.toggles = {}
    moduleState.extras = {}

    SetVehicleModKit(vehicle, 0)

    for _, mod in ipairs(performanceMods) do
        local count = GetNumVehicleMods(vehicle, mod.type)
        local options = { Lang['vehicle_mod_stock'] }
        for i = 1, count do
            options[#options + 1] = (Lang['vehicle_mod_level']):format(i)
        end
        moduleState.modOptions[mod.type] = options

        local current = GetVehicleMod(vehicle, mod.type)
        moduleState.modIndices[mod.type] = current >= 0 and current + 2 or 1
    end

    for _, mod in ipairs(visualMods) do
        local count = GetNumVehicleMods(vehicle, mod.type)
        local options = { Lang['vehicle_mod_stock'] }
        for i = 1, count do
            options[#options + 1] = (Lang['vehicle_mod_level']):format(i)
        end
        moduleState.modOptions[mod.type] = options

        local current = GetVehicleMod(vehicle, mod.type)
        moduleState.modIndices[mod.type] = current >= 0 and current + 2 or 1
    end

    moduleState.toggles[18] = IsToggleModOn(vehicle, 18)
    moduleState.toggles[22] = IsToggleModOn(vehicle, 22)

    local headlightColour = GetVehicleXenonLightsColour(vehicle)
    moduleState.headlightColourIndex = headlightLookup[headlightColour] or 1

    local windowTint = GetVehicleWindowTint(vehicle)
    moduleState.windowTintIndex = windowTintLookup[windowTint] or 1

    local plateType = GetVehicleNumberPlateTextIndex(vehicle)
    moduleState.plateIndex = plateLookup[plateType] or 1

    local primaryIndex, secondaryIndex = GetVehicleColours(vehicle)
    moduleState.primaryIndex = math.max(1, (primaryIndex or 0) + 1)
    moduleState.secondaryIndex = math.max(1, (secondaryIndex or 0) + 1)
    moduleState.primaryIndex = math.min(moduleState.primaryIndex, #colourLabels)
    moduleState.secondaryIndex = math.min(moduleState.secondaryIndex, #colourLabels)

    local pearlescent, wheelColour = GetVehicleExtraColours(vehicle)
    moduleState.pearlescentIndex = math.max(1, (pearlescent or 0) + 1)
    moduleState.wheelColourIndex = math.max(1, (wheelColour or 0) + 1)
    moduleState.pearlescentIndex = math.min(moduleState.pearlescentIndex, #colourLabels)
    moduleState.wheelColourIndex = math.min(moduleState.wheelColourIndex, #colourLabels)

    moduleState.usingCustomPrimary = GetIsVehiclePrimaryColourCustom(vehicle)
    moduleState.usingCustomSecondary = GetIsVehicleSecondaryColourCustom(vehicle)

    local pr, pg, pb = GetVehicleCustomPrimaryColour(vehicle)
    moduleState.primaryRGB = { pr or 255, pg or 255, pb or 255 }

    local sr, sg, sb = GetVehicleCustomSecondaryColour(vehicle)
    moduleState.secondaryRGB = { sr or 255, sg or 255, sb or 255 }

    local nr, ng, nb = GetVehicleNeonLightsColour(vehicle)
    moduleState.neonColor = { nr or 255, ng or 255, nb or 255 }

    for i = 0, 3 do
        moduleState.neon[i + 1] = IsVehicleNeonLightEnabled(vehicle, i)
    end

    moduleState.wheelTypeIndex = wheelTypeLookup[GetVehicleWheelType(vehicle) or 0] or 1

    local frontWheel = GetVehicleMod(vehicle, 23)
    moduleState.frontWheelIndex = frontWheel >= 0 and frontWheel + 2 or 1

    local rearWheel = GetVehicleMod(vehicle, 24)
    moduleState.rearWheelIndex = rearWheel >= 0 and rearWheel + 2 or 1

    local interiorColour = getVehicleInteriorColourCompat(vehicle)
    moduleState.interiorColourIndex = math.max(1, (interiorColour or 0) + 1)
    moduleState.interiorColourIndex = math.min(moduleState.interiorColourIndex, #colourLabels)

    local dashboardColour = getVehicleDashboardColourCompat(vehicle)
    moduleState.dashboardColourIndex = math.max(1, (dashboardColour or 0) + 1)
    moduleState.dashboardColourIndex = math.min(moduleState.dashboardColourIndex, #colourLabels)

    moduleState.extras = {}
    for i = 0, 20 do
        if DoesExtraExist(vehicle, i) then
            moduleState.extras[i] = IsVehicleExtraTurnedOn(vehicle, i)
        end
    end

    local liveryCount = GetVehicleLiveryCount(vehicle)
    moduleState.hasLivery = liveryCount and liveryCount > 0
    if moduleState.hasLivery then
        local current = GetVehicleLivery(vehicle)
        moduleState.liveryIndex = (current or -1) + 2
    else
        moduleState.liveryIndex = 1
    end
end

function applyVehicleMod(moduleState, vehicle, modType, listIndex)
    if listIndex <= 1 then
        RemoveVehicleMod(vehicle, modType)
        moduleState.modIndices[modType] = 1
        return
    end

    SetVehicleMod(vehicle, modType, listIndex - 2, false)
    moduleState.modIndices[modType] = listIndex
end

function applyWheelMod(moduleState, vehicle, modType, listIndex)
    if listIndex <= 1 then
        RemoveVehicleMod(vehicle, modType)
        if modType == 23 then
            moduleState.frontWheelIndex = 1
        else
            moduleState.rearWheelIndex = 1
        end
        return
    end

    SetVehicleMod(vehicle, modType, listIndex - 2, false)
    if modType == 23 then
        moduleState.frontWheelIndex = listIndex
    else
        moduleState.rearWheelIndex = listIndex
    end
end

function toggleVehicleExtra(moduleState, vehicle, extraId, state)
    SetVehicleExtra(vehicle, extraId, state and 0 or 1)
    moduleState.extras[extraId] = state
end

function applyMaxVehicleUpgrades(vehicle)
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

function setNeonState(moduleState, vehicle, index, neonState)
    SetVehicleNeonLightEnabled(vehicle, index - 1, neonState)
    moduleState.neon[index] = neonState
end

function setWheelType(moduleState, vehicle, index)
    local item = wheelTypes[index]
    if not item then return end
    SetVehicleWheelType(vehicle, item.value)
    moduleState.wheelTypeIndex = index

    RemoveVehicleMod(vehicle, 23)
    RemoveVehicleMod(vehicle, 24)
    moduleState.frontWheelIndex = 1
    moduleState.rearWheelIndex = 1

    local countFront = GetNumVehicleMods(vehicle, 23)
    local optionsFront = { Lang['vehicle_mod_stock'] }
    for i = 1, countFront do
        optionsFront[#optionsFront + 1] = (Lang['vehicle_mod_level']):format(i)
    end
    moduleState.modOptions[23] = optionsFront

    local countRear = GetNumVehicleMods(vehicle, 24)
    local optionsRear = { Lang['vehicle_mod_stock'] }
    for i = 1, countRear do
        optionsRear[#optionsRear + 1] = (Lang['vehicle_mod_level']):format(i)
    end
    moduleState.modOptions[24] = optionsRear
end

function setInteriorColour(vehicle, moduleState, index)
    local colour = math.max(1, math.min(index, #colourLabels)) - 1
    setVehicleInteriorColourCompat(vehicle, colour)
    moduleState.interiorColourIndex = index
end

function setDashboardColour(vehicle, moduleState, index)
    local colour = math.max(1, math.min(index, #colourLabels)) - 1
    setVehicleDashboardColourCompat(vehicle, colour)
    moduleState.dashboardColourIndex = index
end

function setLivery(vehicle, moduleState, index)
    if not moduleState.hasLivery then return end
    if index <= 1 then
        RemoveVehicleMod(vehicle, 48)
        SetVehicleLivery(vehicle, -1)
        moduleState.liveryIndex = 1
        return
    end

    local liveryIndex = index - 2
    SetVehicleMod(vehicle, 48, liveryIndex, false)
    SetVehicleLivery(vehicle, liveryIndex)
    moduleState.liveryIndex = index
end

function VehicleCustom.setup(menu)
    VehicleCustom.menu = menu
    if menu then
        menu.Closed = function()
            VehicleCustom.state.initialized = false
            VehicleCustom.state.vehicle = nil
        end
    end
end

function ensureVehicleState()
    if not VehicleCustom.state.initialized then
        local vehicle = getVehicleFromPlayer()
        if not vehicle then
            return false
        end
        refreshVehicleState(VehicleCustom.state, vehicle)
    end
    return VehicleCustom.state.initialized
end

function ensureVehicleAndState()
    local vehicle = getVehicleFromPlayer()
    if not vehicle then
        return nil
    end

    if not VehicleCustom.state.initialized or VehicleCustom.state.vehicle ~= vehicle then
        refreshVehicleState(VehicleCustom.state, vehicle)
    end

    return vehicle
end

function renderModList(moduleState, vehicle, mods)
    for _, mod in ipairs(mods) do
        local options = moduleState.modOptions[mod.type] or { Lang['vehicle_mod_stock'] }
        local index = moduleState.modIndices[mod.type] or 1
        RageUI.List(Lang[mod.label], options, index, nil, {}, true, {
            onListChange = function(newIndex)
                moduleState.modIndices[mod.type] = newIndex
                applyVehicleMod(moduleState, vehicle, mod.type, newIndex)
            end
        })
    end
end

function VehicleCustom.render()
    if not VehicleCustom.menu then
        return
    end

    RageUI.IsVisible(VehicleCustom.menu, function()
        if not ensureVehicleState() then
            RageUI.Separator(Lang['vehicle_no_driver'])
            return
        end

        local moduleState = VehicleCustom.state
        local vehicle = moduleState.vehicle

        RageUI.Button(Lang['vehicle_apply_max_upgrade'], nil, {}, true, {
            onSelected = function()
                local veh = ensureVehicleAndState()
                if veh then
                    applyMaxVehicleUpgrades(veh)
                    refreshVehicleState(moduleState, veh)
                end
            end
        })

        RageUI.Separator(Lang['vehicle_mods_performance'])
        renderModList(moduleState, vehicle, performanceMods)

        RageUI.Separator(Lang['vehicle_mods_visual'])
        renderModList(moduleState, vehicle, visualMods)

        RageUI.Separator(Lang['vehicle_toggle_mods'])
        RageUI.Checkbox(Lang['vehicle_mod_turbo'], nil, moduleState.toggles[18] or false, {}, {
            onChecked = function()
                local veh = ensureVehicleAndState()
                if veh then
                    ToggleVehicleMod(veh, 18, true)
                    moduleState.toggles[18] = true
                end
            end,
            onUnChecked = function()
                local veh = ensureVehicleAndState()
                if veh then
                    ToggleVehicleMod(veh, 18, false)
                    moduleState.toggles[18] = false
                end
            end
        })

        RageUI.Checkbox(Lang['vehicle_mod_xenon'], nil, moduleState.toggles[22] or false, {}, {
            onChecked = function()
                local veh = ensureVehicleAndState()
                if veh then
                    ToggleVehicleMod(veh, 22, true)
                    moduleState.toggles[22] = true
                end
            end,
            onUnChecked = function()
                local veh = ensureVehicleAndState()
                if veh then
                    ToggleVehicleMod(veh, 22, false)
                    moduleState.toggles[22] = false
                end
            end
        })

        RageUI.Separator(Lang['vehicle_paint_section'])

        RageUI.List(Lang['vehicle_primary_colour'], colourLabels, moduleState.primaryIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.primaryIndex = newIndex
                    SetVehicleColours(veh, newIndex - 1, moduleState.secondaryIndex - 1)
                end
            end
        })

        RageUI.List(Lang['vehicle_secondary_colour'], colourLabels, moduleState.secondaryIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.secondaryIndex = newIndex
                    SetVehicleColours(veh, moduleState.primaryIndex - 1, newIndex - 1)
                end
            end
        })

        RageUI.Button(Lang['vehicle_primary_custom'], nil, {}, true, {
            onSelected = function()
                local rgb = parseRGBInput(table.concat(moduleState.primaryRGB, ','))
                local veh = ensureVehicleAndState()
                if rgb and veh then
                    SetVehicleCustomPrimaryColour(veh, rgb[1], rgb[2], rgb[3])
                    moduleState.primaryRGB = rgb
                    moduleState.usingCustomPrimary = true
                end
            end
        })

        RageUI.Button(Lang['vehicle_secondary_custom'], nil, {}, true, {
            onSelected = function()
                local rgb = parseRGBInput(table.concat(moduleState.secondaryRGB, ','))
                local veh = ensureVehicleAndState()
                if rgb and veh then
                    SetVehicleCustomSecondaryColour(veh, rgb[1], rgb[2], rgb[3])
                    moduleState.secondaryRGB = rgb
                    moduleState.usingCustomSecondary = true
                end
            end
        })

        RageUI.List(Lang['vehicle_pearlescent_colour'], colourLabels, moduleState.pearlescentIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.pearlescentIndex = newIndex
                    SetVehicleExtraColours(veh, newIndex - 1, moduleState.wheelColourIndex - 1)
                end
            end
        })

        RageUI.List(Lang['vehicle_wheel_colour'], colourLabels, moduleState.wheelColourIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.wheelColourIndex = newIndex
                    SetVehicleExtraColours(veh, moduleState.pearlescentIndex - 1, newIndex - 1)
                end
            end
        })

        RageUI.List(Lang['vehicle_window_tint'], windowTintLabels, moduleState.windowTintIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.windowTintIndex = newIndex
                    SetVehicleWindowTint(veh, windowTints[newIndex].value)
                end
            end
        })

        RageUI.List(Lang['vehicle_plate_type'], plateLabels, moduleState.plateIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.plateIndex = newIndex
                    SetVehicleNumberPlateTextIndex(veh, plateTypes[newIndex].value)
                end
            end
        })

        RageUI.List(Lang['vehicle_headlight_colour'], headlightLabels, moduleState.headlightColourIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    moduleState.headlightColourIndex = newIndex
                    SetVehicleXenonLightsColour(veh, headlightColours[newIndex].value)
                end
            end
        })

        RageUI.Separator(Lang['vehicle_neon_section'])
        for i = 1, 4 do
            RageUI.Checkbox((Lang['vehicle_neon_index']):format(i), nil, moduleState.neon[i], {}, {
                onChecked = function()
                    local veh = ensureVehicleAndState()
                    if veh then
                        setNeonState(moduleState, veh, i, true)
                    end
                end,
                onUnChecked = function()
                    local veh = ensureVehicleAndState()
                    if veh then
                        setNeonState(moduleState, veh, i, false)
                    end
                end
            })
        end

        RageUI.Button(Lang['vehicle_neon_colour'], nil, {}, true, {
            onSelected = function()
                local rgb = parseRGBInput(table.concat(moduleState.neonColor, ','))
                local veh = ensureVehicleAndState()
                if rgb and veh then
                    SetVehicleNeonLightsColour(veh, rgb[1], rgb[2], rgb[3])
                    moduleState.neonColor = rgb
                end
            end
        })

        RageUI.List(Lang['vehicle_wheel_type'], wheelTypeLabels, moduleState.wheelTypeIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    setWheelType(moduleState, veh, newIndex)
                end
            end
        })

        RageUI.List(Lang['vehicle_front_wheels'], moduleState.modOptions[23] or { Lang['vehicle_mod_stock'] }, moduleState.frontWheelIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    applyWheelMod(moduleState, veh, 23, newIndex)
                end
            end
        })

        RageUI.List(Lang['vehicle_rear_wheels'], moduleState.modOptions[24] or { Lang['vehicle_mod_stock'] }, moduleState.rearWheelIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    applyWheelMod(moduleState, veh, 24, newIndex)
                end
            end
        })

        RageUI.List(Lang['vehicle_interior_colour'], colourLabels, moduleState.interiorColourIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    setInteriorColour(veh, moduleState, newIndex)
                end
            end
        })

        RageUI.List(Lang['vehicle_dashboard_colour'], colourLabels, moduleState.dashboardColourIndex, nil, {}, true, {
            onListChange = function(newIndex)
                local veh = ensureVehicleAndState()
                if veh then
                    setDashboardColour(veh, moduleState, newIndex)
                end
            end
        })

        if moduleState.hasLivery then
            local options = { Lang['vehicle_mod_stock'] }
            local count = GetVehicleLiveryCount(vehicle)
            for i = 0, (count or 0) - 1 do
                options[#options + 1] = (Lang['vehicle_livery_index']):format(i)
            end
            RageUI.List(Lang['vehicle_livery'], options, moduleState.liveryIndex, nil, {}, true, {
                onListChange = function(newIndex)
                    local veh = ensureVehicleAndState()
                    if veh then
                        setLivery(veh, moduleState, newIndex)
                    end
                end
            })
        end

        RageUI.Separator(Lang['vehicle_extras_section'])
        for extraId, enabled in pairs(moduleState.extras) do
            RageUI.Checkbox((Lang['vehicle_extra_index']):format(extraId), nil, enabled, {}, {
                onChecked = function()
                    local veh = ensureVehicleAndState()
                    if veh then
                        toggleVehicleExtra(moduleState, veh, extraId, true)
                    end
                end,
                onUnChecked = function()
                    local veh = ensureVehicleAndState()
                    if veh then
                        toggleVehicleExtra(moduleState, veh, extraId, false)
                    end
                end
            })
        end
    end)
end

return VehicleCustom
