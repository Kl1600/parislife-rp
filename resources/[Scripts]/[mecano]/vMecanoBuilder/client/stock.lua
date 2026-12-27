-- =====================================================================
--  Stock du patron — nouvelle interface (design location Parislife)
-- =====================================================================
local stockPoint = nil

RegisterNetEvent('ryze_meca:refreshStock')
AddEventHandler('ryze_meca:refreshStock', function(data)
    config.stock = data
    if stockPoint and MecaUI.isOpen then
        MecaUI.Update({ items = { stock = BuildStockItems() } })
    end
end)

function BuildStockItems()
    local list = {}
    local stock = config.stock[ESX.PlayerData.job.name] or {}
    for _, v in ipairs(stock) do
        local full = v.inStock >= v.max
        list[#list + 1] = {
            id = v.name, label = v.label, icon = 'box', price = v.price, off = full,
            desc = "Acheté avec l'argent de l'entreprise, livré dans ton inventaire.",
            rows = { { 'Prix unitaire', v.price .. ' €', 'mc-green' }, { 'Déjà acheté', v.inStock .. ' / ' .. v.max, full and 'mc-red' or '' } },
            button = full and 'Quantité maximale atteinte' or 'Acheter 1x',
        }
    end
    return list
end

function OpenStock(posPoint)
    stockPoint = posPoint
    local soc = GetMecanoSociety()
    MecaUI.Open({
        title = 'Stock', brand = soc and soc.label or 'Mécano',
        hint = "Payé par l'entreprise",
        cats = { { id = 'stock', label = 'Matériel', icon = 'box' } },
        items = { stock = BuildStockItems() }, icon = 'box', pick = 'Choisis un article',
        foot = soc and soc.label or '', empty = 'Aucun article en stock.',
    }, {
        select = function(name)
            for _, v in ipairs(config.stock[ESX.PlayerData.job.name] or {}) do
                if v.name == name then
                    if v.inStock < v.max then
                        TriggerServerEvent("ryze_meca:buyStock", v.name)
                    else
                        MecaNotify("~r~Vous ne pouvez pas acheter plus que la quantité maximale")
                    end
                end
            end
        end,
        close = function() stockPoint = nil end,
    })

    -- trop loin du stock : on ferme
    CreateThread(function()
        while stockPoint and MecaUI.isOpen do
            Wait(500)
            if #(GetEntityCoords(PlayerPedId()) - posPoint) > 5.0 then
                MecaUI.Close()
                MecaNotify("~b~Vous êtes parti trop loin du stock !")
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        local wait = 1000

        if ESX and ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.grade_name == "boss" then
            local data = config.StockPos[ESX.PlayerData.job.name]
            if data and not MecaUI.isOpen then
                local pos = vector3(data.x, data.y, data.z)
                local distance = #(GetEntityCoords(PlayerPedId()) - pos)

                if distance <= 5.0 then
                    wait = 0
                    DrawPill(pos + vector3(0.0, 0.0, 0.3), 'E', 'Stock')
                    if distance <= 1.5 and IsControlJustReleased(1, 51) then
                        OpenStock(pos)
                    end
                end
            end
        end
        Citizen.Wait(wait)
    end
end)
