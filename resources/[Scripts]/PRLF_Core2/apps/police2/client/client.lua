local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
local DeletePed    = DeletePed
station            = nil
player             = {}
player.nearStation = false
local stations     = {}

ESX = exports["es_extended"]:getSharedObject()
while not ESX.IsPlayerLoaded() do
    Citizen.Wait(100)
end


function DeleteGivenVehicle( veh, timeoutMax )
    local timeout = 0 

    SetEntityAsMissionEntity( veh, true, true )
    DeleteVehicle( veh )

    if ( DoesEntityExist( veh ) ) then
        ESX.ShowNotification("Failed to delete vehicle")
        while ( DoesEntityExist( veh ) and timeout < timeoutMax ) do 
            DeleteVehicle( veh )

            if ( not DoesEntityExist( veh ) ) then 
                ESX.ShowNotification("Vehicle Deleted")
            end 

            timeout = timeout + 1 
            Citizen.Wait( 500 )

            if ( DoesEntityExist( veh ) and ( timeout == timeoutMax - 1 ) ) then
                ESX.ShowNotification("Failed to delete vehicle")
            end 
        end 
    else 
        ESX.ShowNotification("Vehicle Deleted")
    end 
end 


function impoundVehicle(vehicle)
    if lib.progressBar({
        duration = 5000,
        label = "Mise en fourrière",
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true,
            mouse = false,
        },
        anim = {
            dict = 'missheistdockssetup1clipboard@base',
            clip = 'base',
            flags = 1
        },
        prop = {
            {
            model = `prop_notepad_01`,
            bone = 18905,
            pos = { x = 0.1, y = 0.02, z = 0.05 },
            rot = { x = 10.0, y = 0.0, z = 0.0 },
            },
            {
                model = 'prop_pencil_01',
                bone = 58866,
                pos = { x = 0.11, y = -0.02, z = 0.001 },
                rot = { x = -120.0, y = 0.0, z = 0.0 },
            },
        },
    })
    then
        if ( DoesEntityExist( vehicle ) ) then 
            DeleteGivenVehicle( vehicle, 5 )
            ClearPedTasks(cache.ped)
            ESX.ShowNotification("~g~Vous avez bien mis le véhicule en fourrière")
            SetEntityAsMissionEntity(vehicle, true, true)
        else 
            ESX.ShowNotification("No Vehicles Nearby")
        end         
    else
        ClearPedTasks(cache.ped)
    end
end

exports.ox_target:addGlobalVehicle({
    {
        name = 'vehicleImpound:Ryyzeeee',
        icon = "fas fa-car",
        label = 'Mettre en fourrière',
        groups = Config.Interactions.jobs,
        distance = 1.5,
        onSelect = function(data)
            impoundVehicle(data.entity)
        end
    },
})
PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
