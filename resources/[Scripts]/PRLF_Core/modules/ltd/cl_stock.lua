local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ltd") then return end

-- =====================================================================
--  Fournisseur du LTD (stock acheté par l'entreprise)
--  Même interface que le stock du mécano.
-- =====================================================================
ESX = ESX or exports.es_extended:getSharedObject()

local stockShop, stockPoint = nil, nil

local function BuildStockItems(id)
    local list = {}
    for k, v in ipairs(Config.rLTD[id].StockItem) do
        local left = math.max(0, v.Limit - v.Taked)
        local full = left <= 0
        list[#list + 1] = {
            id = 'item_' .. k, label = LtdClean(v.Name), icon = 'box', price = v.Price, off = full,
            desc = "Acheté avec l'argent de l'entreprise, livré dans ton inventaire.",
            rows = {
                { 'Prix unitaire', LtdMoney(v.Price), 'mc-green' },
                { "Limite du jour", v.Taked .. ' / ' .. v.Limit, full and 'mc-red' or '' },
                { 'Encore possible', tostring(left) },
            },
            amount = not full, amountLabel = 'Quantité', amountPh = '1 à ' .. left, amountMax = left,
            button = full and 'Limite du jour atteinte' or 'Acheter',
        }
    end
    return list
end

-- le serveur met à jour la quantité déjà prise (pour tout le monde)
RegisterNetEvent('dpr:addItem')
AddEventHandler('dpr:addItem', function(k, limit, id)
    if not Config.rLTD[id] or not Config.rLTD[id].StockItem[k] then return end
    Config.rLTD[id].StockItem[k].Taked = limit
    if stockShop == id and LtdUI.isOpen then
        LtdUI.Update({ items = { stock = BuildStockItems(id) } })
    end
end)

RegisterNetEvent("ryze:addPuff")
AddEventHandler("ryze:addPuff", function(data)
    data.onSelect()
end)

function OpenStockMenu(id, pos)
    if LtdUI.isOpen then return LtdUI.Close() end
    -- quantités du jour à jour (sinon on ne voit que celles prises depuis notre connexion)
    local taked = lib.callback.await('prlf_ltd:getStock', false)
    if type(taked) == 'table' then
        for k, v in pairs(taked) do
            local it = Config.rLTD[id].StockItem[tonumber(k)]
            if it then it.Taked = tonumber(v) or it.Taked end
        end
    end
    stockShop, stockPoint = id, pos
    local rlang = Config.rLTD[id].lang
    LtdUI.Open({
        title = 'Fournisseur', brand = rlang.title_f6 or 'LTD',
        hint = "Payé par l'entreprise", hintClass = 'mc-green',
        cats = { { id = 'stock', label = 'Articles', icon = 'box' } },
        items = { stock = BuildStockItems(id) }, icon = 'truck', pick = 'Choisis un article',
        empty = 'Aucun article chez le fournisseur.',
    }, {
        select = function(sel, _, _, qty)
            local k = tonumber(sel:match('^item_(%d+)$'))
            local v = k and Config.rLTD[id].StockItem[k]
            if not v then return end
            qty = math.floor(tonumber(qty) or 0)
            if qty < 1 then return PRLF_Core.Notify("Quantité invalide") end
            if v.Taked >= v.Limit or qty > v.Limit - v.Taked then
                return PRLF_Core.Notify("Vous avez atteint la limite journalière")
            end
            TriggerServerEvent('dpr_LTDshop:TakeItem', v.Name, v.Item, id, qty)
        end,
        close = function() stockShop, stockPoint = nil, nil end,
    })

    -- trop loin du fournisseur : on ferme
    CreateThread(function()
        while stockPoint and LtdUI.isOpen do
            Wait(500)
            if stockPoint and #(GetEntityCoords(PlayerPedId()) - stockPoint) > 5.0 then
                LtdUI.Close()
                PRLF_Core.Notify("~b~Vous êtes parti trop loin du fournisseur !")
            end
        end
    end)
end

CreateThread(function()
    while true do
        local wait = 750
        local id = ESX.GetPlayerData and LtdMyShop()
        local v = id and Config.rLTD[id]
        if v and not LtdUI.isOpen then
            local p_coords = GetEntityCoords(PlayerPedId())
            for _, pos in pairs(v.Positions.Stock) do
                local distance = #(p_coords - pos)
                if distance <= v.MarkerDistance then
                    wait = 0
                    DrawMarker(1, pos.x, pos.y, pos.z - 1.0, 0, 0, 0, 0, 0, 0, 0.8, 0.8, 0.8, 15, 36, 99, 160, false, true, 2, false)
                    if distance <= 1.5 then
                        PRLF_Core.DrawPill(pos + vector3(0.0, 0.0, 0.3), 'E', 'Fournisseur')
                        if IsControlJustReleased(1, 51) then
                            OpenStockMenu(id, pos)
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)
