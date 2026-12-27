local firstplaceshowroomsortie = {}
local secondplaceshowroomsortie = {}
local threeplaceshowroomsortie = {}

FirstPlaceTake = false
SecondPlaceTake = false
ThreePlaceTake = false

local function deleteVehicles(vehicleTable)
    while #vehicleTable > 0 do
        local vehicle = vehicleTable[1]
        ESX.Game.DeleteVehicle(vehicle)
        table.remove(vehicleTable, 1)
    end
end

local function spawnVehicle(vehicleTable, spawnPos, flagSetter)
    local modele = KeyboardInput("Entrez le modèle", "", 100)
    ConcessNotify("Chargement du véhicule...")
    Citizen.Wait(500)
    local modelHash = GetHashKey(modele)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        RequestModel(modelHash)
        Citizen.Wait(0)
    end

    local vehicle = CreateVehicle(modelHash, spawnPos.x, spawnPos.y, spawnPos.z, spawnPos.h, true)
    FreezeEntityPosition(vehicle, true)
    SetVehicleDoorsLocked(vehicle, 4)
    SetEntityAsMissionEntity(vehicle, true, true)
    table.insert(vehicleTable, vehicle)
    flagSetter(true)
end

function spawn1()
    spawnVehicle(firstplaceshowroomsortie, Concess.pos.showroom.show1, function(val) FirstPlaceTake = val end)
end

function spawn2()
    spawnVehicle(secondplaceshowroomsortie, Concess.pos.showroom.show2, function(val) SecondPlaceTake = val end)
end

function spawn3()
    spawnVehicle(threeplaceshowroomsortie, Concess.pos.showroom.show3, function(val) ThreePlaceTake = val end)
end

local function deleteShowroom(vehicleTable, flagSetter)
    deleteVehicles(vehicleTable)
    flagSetter(false)
end

function supprimervehiculeshowroom1()
    deleteShowroom(firstplaceshowroomsortie, function(val) FirstPlaceTake = val end)
end

function supprimervehiculeshowroom2()
    deleteShowroom(secondplaceshowroomsortie, function(val) SecondPlaceTake = val end)
end

function supprimervehiculeshowroom3()
    deleteShowroom(threeplaceshowroomsortie, function(val) ThreePlaceTake = val end)
end

function ShowRoomOpenEnBas()
    local ShowroomMain = RageUI.CreateMenu("ShowRoom", "Concessionnaire")
    ShowroomMain:SetRectangleBanner(Concess.ColorMenuR, Concess.ColorMenuG, Concess.ColorMenuB, Concess.ColorMenuA)

    RageUI.Visible(ShowroomMain, not RageUI.Visible(ShowroomMain))
    while ShowroomMain do
        Citizen.Wait(0)
        RageUI.IsVisible(ShowroomMain, function()

            -- Emplacement 1
            if FirstPlaceTake then 
                RageUI.Button("~r~Supprimer le 1", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        supprimervehiculeshowroom1()
                    end
                })
            else
                RageUI.Button("Emplacement 1", nil, {RightLabel = "Libre"}, true, {
                    onSelected = function()
                        spawn1()
                    end
                })
            end

            -- Emplacement 2
            if SecondPlaceTake then 
                RageUI.Button("~r~Supprimer le 2", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        supprimervehiculeshowroom2()
                    end
                })
            else
                RageUI.Button("Emplacement 2", nil, {RightLabel = "Libre"}, true, {
                    onSelected = function()
                        spawn2()
                    end
                })
            end

            -- Emplacement 3
            if ThreePlaceTake then 
                RageUI.Button("~r~Supprimer le 3", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        supprimervehiculeshowroom3()
                    end
                })
            else
                RageUI.Button("Emplacement 3", nil, {RightLabel = "Libre"}, true, {
                    onSelected = function()
                        spawn3()
                    end
                })
            end

        end)

        if not RageUI.Visible(ShowroomMain) then
            ShowroomMain = RMenu:DeleteType("ShowroomMain", true)
        end
    end
end

Citizen.CreateThread(function()
    while true do
        local Timer = 500
        local iscardealer = (ESX.PlayerData.job and ESX.PlayerData.job.name == 'cardealer') or (ESX.PlayerData.job2 and ESX.PlayerData.job2.name == 'cardealer')

        if iscardealer then
            local plycrdjob = GetEntityCoords(PlayerPedId())
            local jobdist = #(vector3(Concess.pos.showroom.menu.x, Concess.pos.showroom.menu.y, Concess.pos.showroom.menu.z) - plycrdjob)
            if jobdist <= Marker.DrawDistance and Concess.jeveuxmarker then
                Timer = 0
                DrawMarker(Marker.Type, Concess.pos.showroom.menu.x, Concess.pos.showroom.menu.y, Concess.pos.showroom.menu.z - 0.99, nil, nil, nil, -90, nil, nil, Marker.Size.x, Marker.Size.y, Marker.Size.z, Marker.Color.R, Marker.Color.G, Marker.Color.B, 200)
            end
            if jobdist <= 1.0 then
                Timer = 0
                ESX.ShowHelpNotification("Appuyez sur ~b~[E]~s~ pour ouvrir →→ ~b~Showroom")
                if IsControlJustReleased(1, 51) then
                    ShowRoomOpenEnBas()
                end
            end
        end
        Citizen.Wait(Timer)
    end
end)
