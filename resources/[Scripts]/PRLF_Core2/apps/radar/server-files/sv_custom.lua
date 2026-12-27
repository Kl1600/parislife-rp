local _ENV = PRLF2_Env('radar') -- PRLF_Core2 : environnement isolé (PRLF_Radar)
ESX = exports['es_extended']:getSharedObject()

-- Liste blanche des véhicules
local whitelistVehicles = {
    'pagottegn',
    'ppgn',
    'mhm01',
    'rok',
    'ggvb',
    'idaily_gn',
    '200gig',
    '909_seahawk',
    'supervolito',
    'bpsstwoo',
    'bpsstwo',
    'nksvolitoems',
    'nksvolito',
    'Parislife_Vhl8',
    'Parislife_Vhl2',
    'Parislife_Vhl21',
    'Parislife_Vhl33',
    'Parislife_Vhl45',
    'Parislife_Vhl42',
    'Parislife_Vhl40',
    'Parislife_Vhl11',
    'Parislife_Vhl12',
    'Parislife_Vhl4',
    'Parislife_Vhl49',
    'Parislife_Vhl39',
    'Parislife_Vhl35',
    'mhm02',
    'chu2',
    'grf360',
    'rtfchu',
    'pigottechu',
    'Parislife_Vhl19',
    'pagottepn',
    'riot',
    'taviopn',
    'Parislife_Vhl31',
    'Parislife_Vhl5',
    'Parislife_Vhl7',
    'Parislife_Vhl9',
    'pigottebana',
    'taviobana',
    'Parislife_Vhl10',
    'Parislife_Vhl38',
    'Parislife_Vhl48',
    'Parislife_Vhl24',
    'Parislife_Vhl18',
    'airhess',
    '317cr',
    'Parislife_Vhl41',
    'Parislife_Vhl46',
    'Parislife_Vhl32',
    'pppn',
    'Parislife_Vhl20',
    'brtit',
    'Parislife_Vhl1',
    'Parislife_Vhl23',
    'Parislife_Vhl13',
    'Parislife_Vhl15',
    'Parislife_Vhl29',
    'Parislife_Vhl16',
    'Parislife_Vhl14',
    'Parislife_Vhl50',
    'Parislife_Vhl22',
    'dukakaf',
    'r312pomp',
    'r317',
    'cargeu',
    'epp',
    'Parislife_Vhl43',
    'Parislife_Vhl26',
    'Parislife_Vhl36',
    'douaneparis',
    'ambulancemc5',
'ambulancemc6',
'ambulancemc7',
'ambulancemc11',
'ambulancemc13',
'autrevl3',
'debadge21gtedouane',
'debadge21gtedouane2',
'gendmc18',
'police1vl90',
'police1vl97',
'police2mc23',
'police2mc39',
'spmc2',
'spmc30',
'spmc31',
'DBpd_escalader',
'DB21ramtrx',
'DBescaladeprimePD',
'DBvc_polgolf8r',
'DBvc_polc63b',
'DBnm_ramtrx',
'alpp',
'ACTRPavant',
'offcar',
'RBvc_polm2g87',
'w212police',
'DBpd_mh3',
'tracetrace',
'police2mc36',
}

local function isVehicleWhitelisted(vehicle)
    local model = GetEntityModel(vehicle)
    for _, whitelisted in ipairs(whitelistVehicles) do
        if GetHashKey(whitelisted) == model then
            return true
        end
    end
    return false
end

RegisterNetEvent('fs:radar-system:sv:flashPlayer')
AddEventHandler('fs:radar-system:sv:flashPlayer', function(flashPrice, flashSpeedLimit, playerSpeed)
    local src = source

    local xPlayer = ESX.GetPlayerFromId(src)
    local playerPed = GetPlayerPed(src)
    local playerVehicle = GetVehiclePedIsIn(playerPed, false)

    if isVehicleWhitelisted(playerVehicle) then
        return
    end

    local bankBalance = xPlayer.getAccount('bank').money

    if bankBalance >= flashPrice then
        xPlayer.removeAccountMoney('bank', flashPrice)
    else
        TriggerClientEvent('fs:radar-system:cl:notification', src,
            'Vous n\'avez pas assez d\'argent sur votre compte pour payer l\'amende.')
    end
end)

PRLF2_Done('radar') -- PRLF_Core2 : fichier chargé jusqu'au bout
