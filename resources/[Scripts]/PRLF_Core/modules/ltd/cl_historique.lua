local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ltd") then return end

-- =====================================================================
--  Historique des achats au fournisseur — onglet « Historique » de la
--  tablette F6, réservé au patron (plus de point au sol).
-- =====================================================================
local PER_PAGE = 50
local H = { page = 1, pages = 1, query = nil, rows = {}, loading = false }

LtdHistory = {}

function LtdHistory.Items()
    local list = {}
    if H.loading then return list end -- « Chargement… » s'affiche
    list[#list + 1] = {
        id = 'h_search', label = 'Rechercher', icon = 'search',
        desc = "Cherche par nom de joueur ou d'article (100 résultats maximum).",
        input = true, inputMin = 1, inputPh = 'Nom du joueur ou de l’article', button = 'Rechercher',
        tag = H.query and (#H.rows .. ' résultat(s)') or ('Page ' .. H.page .. '/' .. H.pages),
    }
    if H.query then
        list[#list + 1] = {
            id = 'h_clear', label = 'Effacer la recherche', icon = 'clear',
            desc = "Revenir à l'historique complet.",
            rows = { { 'Recherche', H.query } }, button = 'Effacer',
        }
    else
        if H.page > 1 then
            list[#list + 1] = { id = 'h_prev', label = 'Page précédente', icon = 'prev', tag = (H.page - 1) .. '/' .. H.pages, button = 'Page ' .. (H.page - 1) }
        end
        if H.page < H.pages then
            list[#list + 1] = { id = 'h_next', label = 'Page suivante', icon = 'next', tag = (H.page + 1) .. '/' .. H.pages, button = 'Page ' .. (H.page + 1) }
        end
    end
    for i, e in ipairs(H.rows) do
        local qty, price = tonumber(e.quantity) or 1, tonumber(e.price) or 0
        list[#list + 1] = {
            id = 'e_' .. tostring(e.id or i), label = LtdClean(e.item_label or e.item_name or '?'), icon = 'box',
            tag = qty .. 'x',
            rows = {
                { 'Joueur', e.player_name or 'Inconnu' },
                { 'Quantité', tostring(qty) },
                { 'Prix unitaire', LtdMoney(price), 'mc-green' },
                { 'Total', LtdMoney(price * qty), 'mc-green' },
                { 'Date', tostring(e.date or 'Inconnue') },
            },
        }
    end
    return list
end

local function Refresh()
    if LtdUI.isOpen then LtdUI.Update({ items = { hist = LtdHistory.Items() } }) end
end

function LtdHistory.Load(page)
    H.loading = true
    Refresh()
    local total = lib.callback.await('prlf_ltd:getHistoryCount', false) or 0
    H.pages = math.max(1, math.ceil((tonumber(total) or 0) / PER_PAGE))
    H.page = math.min(math.max(1, page or 1), H.pages)
    H.rows = lib.callback.await('prlf_ltd:getHistory', false, H.page) or {}
    H.query = nil
    H.loading = false
    Refresh()
end

function LtdHistory.Search(q)
    H.loading = true
    Refresh()
    H.rows = lib.callback.await('prlf_ltd:searchHistory', false, q) or {}
    H.query = q
    H.loading = false
    Refresh()
end

function LtdHistory.Reset()
    H.page, H.pages, H.query, H.rows, H.loading = 1, 1, nil, {}, true
end

-- boutons de l'onglet (true = l'action appartient à l'historique)
function LtdHistory.Select(sel, text)
    if sel == 'h_search' then
        text = tostring(text or ''):gsub('^%s+', ''):gsub('%s+$', '')
        if #text > 0 and #text <= 50 then CreateThread(function() LtdHistory.Search(text) end) end
    elseif sel == 'h_clear' then CreateThread(function() LtdHistory.Load(1) end)
    elseif sel == 'h_prev' then CreateThread(function() LtdHistory.Load(H.page - 1) end)
    elseif sel == 'h_next' then CreateThread(function() LtdHistory.Load(H.page + 1) end)
    elseif sel:match('^e_') then -- fiche d'un achat : rien à faire
    else return false end
    return true
end
