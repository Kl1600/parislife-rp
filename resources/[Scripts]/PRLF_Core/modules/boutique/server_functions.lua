local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("boutique") then return end

function GetIdentifier(source)
    if (Boutique.Framework == "esx" or Boutique.Framework == "newEsx") then
        if ESX ~= nil then
            local player = ESX.GetPlayerFromId(source)
            if player ~= nil then
                return player.identifier
            else
                print("Error: Player is undefined")
            end
        else
            print("Error: ESX is undefined")
        end
    else
        -- IF USE STANDALONE FRAMEWORK, CHANGE IT, DEFAULT LICENSE

        local identifier

        for _, v in pairs(GetPlayerIdentifiers(source)) do
            if string.find(v, "license") then
                identifier = v
                break
            end
        end

        return identifier
    end
end

function GetPlayerFromIdentifier(identifier)
    if (Boutique.Framework == "esx" or Boutique.Framework == "newEsx") then
        return ESX.GetPlayerFromIdentifier(identifier).source
    else
        -- IF USE STANDALONE FRAMEWORK, CHANGE IT
        return -- PLAYER SOURCE
    end
end

function GiveItem(_source, name, count)
    if Boutique.Framework == "esx" or Boutique.Framework == "newEsx" then
        xPlayer = ESX.GetPlayerFromId(_source)
        if xPlayer == nil then
            print("Erreur: xPlayer est nil")
            return
        end
        xPlayer.addInventoryItem(name, count)
    else
        -- Your code for QB or Standalone framework
        -- Your code for QB or Standalone framework
        -- Your code for QB or Standalone framework
    end
end

function GiveWeapon(_source, name)
    if Boutique.Framework == "esx" or Boutique.Framework == "newEsx" then
        xPlayer = ESX.GetPlayerFromId(_source)
        if xPlayer == nil then
            print("Erreur: xPlayer est nil")
            return
        end
        if Boutique.ArmeItem == false then 
            xPlayer.addWeapon(name, 50)
        else
            xPlayer.addInventoryItem(name, 1)
        end
    else
        -- Your code for QB or Standalone framework
        -- Your code for QB or Standalone framework
        -- Your code for QB or Standalone framework
    end
end

function GiveMoney(_source, count)
    if Boutique.Framework == "esx" or Boutique.Framework == "newEsx" then
        xPlayer = ESX.GetPlayerFromId(_source)
        if xPlayer == nil then
            print("Erreur: xPlayer est nil")
            return
        end
        if Boutique.addAccountMoney == false then 
            xPlayer.addMoney(count)
        else
            xPlayer.addAccountMoney(Boutique.AccountName, count)
        end
    else
        -- Your code for QB or Standalone framework
        -- Your code for QB or Standalone framework
        -- Your code for QB or Standalone framework     
    end
end

function GiveVehicle(_source, citizenId, plate, typeVEH, vehicleData)
    ExecuteSql("INSERT INTO "..Boutique.TableNameVehicle.." (owner, plate, vehicle, "..Boutique.NameOfStoreColomn..", type) VALUES ('"..citizenId.."', '"..plate.."', '"..json.encode(vehicleData).."', '"..Boutique.ValueStored.."', '"..typeVEH.."')")
    TriggerEvent('ddx_vehiclelock:registerkey', plate, _source)
end

--[[

-- QBCore function

local vehicles = {}
for _, v in ipairs(Boutique.Vehicles) do
    vehicles[GetHashKey(v.model)] = v.label
end

function GiveVehicle(_source, citizenId, plate, vehicleData)
    local pData = QBCore.Functions.GetPlayer(_source)
    local cid = pData.PlayerData.citizenid        
    local fullName = vehicles[vehicleData.model]

    ExecuteSql("INSERT INTO player_vehicles (license, citizenid, vehicle, hash, mods, plate, state) VALUES ('"..pData.PlayerData.license.."', '"..cid.."', '"..fullname.."', '"..vehicleData.model.."', '"..json.encode(vehicleData).."'), '"..plate.."', 1") 
end
]]

