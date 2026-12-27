StaffTools = {
    menus = {},
    pedSearch = '',
    pedList = {},
    offlineStaff = {},
    selectedStaffIndex = nil,
    pendingGroup = nil,
}

local function normalisePedList()
    StaffTools.pedList = {}
    if not WolfAdmin or not WolfAdmin.PedList then
        return
    end

    for _, entry in ipairs(WolfAdmin.PedList) do
        if type(entry) == 'table' and entry.model then
            StaffTools.pedList[#StaffTools.pedList + 1] = {
                label = entry.label or entry.model,
                model = entry.model,
                description = entry.description or '',
            }
        elseif type(entry) == 'string' then
            StaffTools.pedList[#StaffTools.pedList + 1] = {
                label = entry,
                model = entry,
                description = '',
            }
        end
    end

    table.sort(StaffTools.pedList, function(a, b)
        return a.label < b.label
    end)
end

normalisePedList()

local function filterPed(entry, query)
    if not query or query == '' then
        return true
    end

    query = query:lower()
    return (entry.label and entry.label:lower():find(query, 1, true)) or entry.model:lower():find(query, 1, true)
end

local function requestPedModel(model)
    local hash = GetHashKey(model)
    if not IsModelInCdimage(hash) or not IsModelValid(hash) then
        ShowNotification(Lang['staff_ped_invalid'])
        return false
    end

    RequestModel(hash)
    local timeout = GetGameTimer() + 7500
    while not HasModelLoaded(hash) do
        if GetGameTimer() > timeout then
            ShowNotification(Lang['staff_ped_timeout'])
            return false
        end
        Citizen.Wait(0)
    end

    SetPlayerModel(PlayerId(), hash)
    SetModelAsNoLongerNeeded(hash)
    SetPedDefaultComponentVariation(PlayerPedId())
    return true
end

function StaffTools.setup(menus)
    StaffTools.menus = menus or {}
end

function StaffTools.refreshOffline()
    TriggerServerCallback('WolfAdmin:staff:getOffline', function(staff)
        StaffTools.offlineStaff = staff or {}
        StaffTools.selectedStaffIndex = nil
        StaffTools.pendingGroup = nil
    end)
end

local function applyPendingGroup()
    if not StaffTools.selectedStaffIndex then
        return
    end

    local entry = StaffTools.offlineStaff[StaffTools.selectedStaffIndex]
    if not entry then
        return
    end

    local group = StaffTools.pendingGroup or entry.group
    if not group or group == '' then
        return
    end

    TriggerServerEvent('WolfAdmin:staff:updateGroup', entry.identifier, group)
end

local function getSortedGroups()
    local groups = {}
    for name, data in pairs(Cperm:get_all() or {}) do
        groups[#groups + 1] = {
            name = name,
            label = data.label or name,
        }
    end

    table.sort(groups, function(a, b)
        return a.label < b.label
    end)

    return groups
end

RegisterNetEvent('WolfAdmin:staff:syncOffline', function(data)
    StaffTools.offlineStaff = data or {}
    StaffTools.selectedStaffIndex = nil
    StaffTools.pendingGroup = nil
end)

RegisterNetEvent('WolfAdmin:staff:groupUpdated', function(identifier, group)
    for _, entry in ipairs(StaffTools.offlineStaff) do
        if entry.identifier == identifier then
            entry.group = group
            break
        end
    end
end)

StaffTools.menus.tools = menu_staff_tools
StaffTools.menus.peds = menu_staff_ped
StaffTools.menus.offline = menu_staff_offline
StaffTools.menus.objects = menu_staff_objects
StaffTools.menus.offlineDetail = menu_staff_offline_detail


function StaffTools.render()
    if not StaffTools.menus.tools then
        return
    end


    if StaffTools.menus.objects then
        RageUI.IsVisible(StaffTools.menus.objects, function()
            local pCoords = GetEntityCoords(PlayerPedId())
            local objects = GetGamePool('CObject')
            local nearbyObjects = {}
            StaffTools.distanceProps = 1

            for _, obj in ipairs(objects) do
                if DoesEntityExist(obj) then
                    local oCoords = GetEntityCoords(obj)
                    local dist = #(pCoords - oCoords)
                    if dist < StaffTools.distanceProps * 50 then
                        table.insert(nearbyObjects,
                            { entity = obj, distance = dist, coords = oCoords, model = GetEntityModel(obj) })
                    end
                end
            end

            table.sort(nearbyObjects, function(a, b) return a.distance < b.distance end)

            if #nearbyObjects == 0 then
                RageUI.Separator("Aucun objet à proximité.")
            else
                RageUI.Separator("Paramètres")
                RageUI.List("Distance des props", { "50m", "100m", "150m", "200m", "250m", "300m" },
                    StaffTools.distanceProps, nil, { RightLabel = "~g~" .. StaffTools.distanceProps .. "m" }, true,
                    {
                        onListChange = function(index)
                            StaffTools.distanceProps = index * 50
                        end
                    })
                RageUI.Separator("Objets à proximité:")

                for _, data in ipairs(nearbyObjects) do
                    RageUI.Button("Obj: " .. data.model, "Distance: " .. math.floor(data.distance) .. "m",
                        { RightLabel = "~r~Supprimer" }, true, {
                            onActive = function()
                                DrawMarker(2, data.coords.x, data.coords.y, data.coords.z + 1.2, 0.0, 0.0, 0.0, 0.0,
                                    180.0,
                                    0.0, 0.4, 0.4, 0.4, 255, 0, 0, 200, true, true, 2, nil, nil, false)
                            end,
                            onSelected = function()
                                if NetworkGetEntityIsNetworked(data.entity) then
                                    local netId = NetworkGetNetworkIdFromEntity(data.entity)
                                    exports["wolf-admin"]:GetAllFunction("WolfAdmin:deleteObject",
                                        netId)
                                else
                                    SetEntityAsMissionEntity(data.entity, true, true)
                                    DeleteObject(data.entity)
                                    if DoesEntityExist(data.entity) then DeleteEntity(data.entity) end
                                end
                                ShowNotification("Objet supprimé.")
                            end
                        })
                end
            end
        end)
    end

    RageUI.IsVisible(StaffTools.menus.tools, function()
        RageUI.Button(Lang['staff_tools_open_ped'], nil, { RightLabel = '→→' }, Cperm:can('open.outils.staff'), {},
            StaffTools.menus.peds)

        RageUI.Button(Lang['staff_tools_open_inventory'], nil, {}, Cperm:can('open.my.option'), {
            onSelected = function()
                local idPlayer = KeyboardInput('Entrez l ID du joueur', '', 10)
                if not idPlayer or idPlayer ~= '' then
                    TriggerServerEvent('WolfAdmin:inventory:openStaff', idPlayer)
                end
            end
        })

        RageUI.Button("Liste des objets a proximité", nil, {}, Cperm:can('open.my.option'), {
            onSelected = function()

            end
        }, StaffTools.menus.objects)


        RageUI.Button(Lang['staff_tools_manage_offline'], nil, { RightLabel = '→→' }, Cperm:can('open.gestion.rank'), {
            onSelected = function()
                StaffTools.refreshOffline()
            end
        }, StaffTools.menus.offline)
    end)

    if StaffTools.menus.peds then
        RageUI.IsVisible(StaffTools.menus.peds, function()
            RageUI.Button(Lang['staff_ped_custom'] or "~g~Saisir un ped personnalisé",
                Lang['staff_ped_custom_desc'] or "Entrer manuellement un model de ped", { RightLabel = "→" }, true, {
                    onSelected = function()
                        local input = KeyboardInput(Lang['staff_ped_custom_input'] or 'Entrez le model du ped', '', 30)
                        if input and input ~= '' then
                            if IsModelValid(input) and IsModelInCdimage(input) then
                                if requestPedModel(input) then
                                    ShowNotification((Lang['staff_ped_applied']):format(input))
                                else
                                    ShowNotification(Lang['staff_ped_error'] or "~r~Erreur lors du chargement du ped")
                                end
                            else
                                ShowNotification(Lang['staff_ped_invalid'] or "~r~Model de ped invalide: " .. input)
                            end
                        end
                    end
                })

            RageUI.Separator("~b~" .. (Lang['staff_ped_list'] or "Liste des peds"))

            if #StaffTools.pedList == 0 then
                RageUI.Separator(Lang['staff_ped_empty'])
            else
                RageUI.Button(Lang['staff_ped_search'],
                    StaffTools.pedSearch ~= '' and StaffTools.pedSearch or Lang['staff_ped_search_hint'], {}, true, {
                        onSelected = function()
                            local input = KeyboardInput(Lang['staff_ped_search'], StaffTools.pedSearch or '', 30)
                            if input then
                                StaffTools.pedSearch = input
                            else
                                StaffTools.pedSearch = ''
                            end
                        end
                    })

                for _, ped in ipairs(StaffTools.pedList) do
                    if filterPed(ped, StaffTools.pedSearch) then
                        RageUI.Button(ped.label, ped.description or '', { RightLabel = ped.model }, true, {
                            onSelected = function()
                                if requestPedModel(ped.model) then
                                    ShowNotification((Lang['staff_ped_applied']):format(ped.label))
                                end
                            end
                        })
                    end
                end
            end

            RageUI.Separator("~o~" .. (Lang['staff_ped_actions'] or "Actions"))

            RageUI.Button(Lang['staff_ped_revert'], nil, { RightLabel = "→" }, true, {
                onSelected = function()
                    resetPlayerSkin()
                end
            })
        end)
    end
    if StaffTools.menus.offline then
        RageUI.IsVisible(StaffTools.menus.offline, function()
            if #StaffTools.offlineStaff == 0 then
                RageUI.Separator(Lang['staff_offline_empty'])
                return
            end

            for index, staff in ipairs(StaffTools.offlineStaff) do
                local name = staff.name or staff.identifier
                if staff.online then
                    name = name .. ' ~g~(' .. Lang['staff_offline_online'] .. ')'
                end

                RageUI.Button(name, (Lang['staff_offline_group']):format(staff.group or 'user'), { RightLabel = '→→' },
                    true, {
                        onSelected = function()
                            StaffTools.selectedStaffIndex = index
                            StaffTools.pendingGroup = staff.group
                        end
                    }, StaffTools.menus.offlineDetail)
            end
        end)
    end

    if StaffTools.menus.offlineDetail then
        RageUI.IsVisible(StaffTools.menus.offlineDetail, function()
            if not StaffTools.selectedStaffIndex then
                RageUI.Separator(Lang['staff_offline_no_selection'])
                return
            end

            local staff = StaffTools.offlineStaff[StaffTools.selectedStaffIndex]
            if not staff then
                RageUI.Separator(Lang['staff_offline_no_selection'])
                return
            end

            RageUI.Separator(staff.name or staff.identifier)
            RageUI.Separator((Lang['staff_offline_current_group']):format(staff.group or 'user'))

            local groups = getSortedGroups()
            local labels = {}
            local currentIndex = 1
            for idx, group in ipairs(groups) do
                labels[idx] = group.label
                if StaffTools.pendingGroup == group.name or (not StaffTools.pendingGroup and staff.group == group.name) then
                    currentIndex = idx
                end
            end

            RageUI.List(Lang['staff_offline_choose_group'], labels, currentIndex, nil, {}, #labels > 0, {
                onListChange = function(index)
                    local group = groups[index]
                    if group then
                        StaffTools.pendingGroup = group.name
                    end
                end
            })

            RageUI.Button(Lang['staff_offline_apply_group'], nil, {}, StaffTools.pendingGroup ~= nil, {
                onSelected = function()
                    applyPendingGroup()
                end
            })
        end)
    end
end
