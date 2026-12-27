ESX = nil

--- Crédits : Vidoul®#7098  -  https://discord.gg/UkAsJTAX8u

local BuilderInfos = {
    PosSpawn = nil,
    HedSpawn = nil,
    society = ""
}

function Refresh()
    return BuilderInfos
end

-- Initialize ESX
Citizen.CreateThread(function()
    ESX = exports["es_extended"]:getSharedObject()
    while not ESX.GetPlayerData().job do
        Citizen.Wait(10)
    end
    if ESX.IsPlayerLoaded() then
        ESX.PlayerData = ESX.GetPlayerData()
    end
end)

-- ESX Events
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
    if MecaUI and MecaUI.isOpen and not GetMecanoSociety() then MecaUI.Close() end
end)

RegisterNetEvent('esx:setJob2')
AddEventHandler('esx:setJob2', function(job2)
    ESX.PlayerData.job2 = job2
end)

function CoffreMenu()
    TriggerServerEvent("ryze:coffre", true)
end

-- ------------------------------------------------------------------ bureau du patron (nouvelle interface)
local function FormatTime(sec)
    sec = math.max(0, math.floor(sec or 0))
    local h, m = math.floor(sec / 3600), math.floor(sec % 3600 / 60)
    if h > 0 then return ('%d h %02d'):format(h, m) end
    return ('%d min'):format(m)
end

function BossMenu()
    local soc = GetMecanoSociety()
    if not soc then return end
    ESX.TriggerServerCallback('vMecano:getStaff', function(staff)
        local list = {}
        for i, e in ipairs(staff or {}) do
            list[#list + 1] = {
                id = 'emp_' .. i, label = e.name, icon = 'user', tag = e.grade,
                rows = { { 'Grade', e.grade }, { 'En service depuis', FormatTime(e.duration), 'mc-green' } },
            }
        end
        MecaUI.Open({
            title = 'Bureau du patron', brand = soc.label,
            hint = #list .. ' employé(s) en service',
            cats = { { id = 'staff', label = 'En service', icon = 'user' } },
            items = { staff = list }, icon = 'user', pick = 'Choisis un employé',
            foot = soc.label, empty = "Personne n'est en service pour le moment.",
        }, {})
    end)
end

-- ------------------------------------------------------------------ points (bulle « E » Parislife)
Citizen.CreateThread(function()
    while true do
        local wait = 500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local soc = ESX and ESX.PlayerData and GetMecanoSociety and GetMecanoSociety()

        if soc and not (MecaUI and MecaUI.isOpen) then
            local c = soc
            local points = {
                { pos = c.Garage and c.Garage.PosPed, text = "Garage", garage = true },
                { pos = c.Coffre, text = "Coffre", func = CoffreMenu },
                { pos = c.ActionBoss, text = "Bureau du patron", func = BossMenu },
            }

            for _, pt in ipairs(points) do
                local pos = pt.pos and vector3(pt.pos.x, pt.pos.y, pt.pos.z)
                if pos and #pos > 1.0 then -- un point à 0,0,0 = désactivé dans la config
                    local dist = #(playerCoords - pos)
                    if dist <= 5.0 then
                        wait = 0
                        DrawPill(pos + vector3(0.0, 0.0, 0.6), 'E', pt.text)
                        if dist <= 2.0 and IsControlJustPressed(1, 51) then
                            if pt.garage then
                                BuilderInfos.PosSpawn = c.Garage.PosSpawn
                                BuilderInfos.HedSpawn = c.Garage.HedSpawn
                                BuilderInfos.society = c.society
                                if GarageMenu then GarageMenu() end
                            else
                                pt.func()
                            end
                        end
                    end
                end
            end
        end

        Citizen.Wait(wait)
    end
end)
