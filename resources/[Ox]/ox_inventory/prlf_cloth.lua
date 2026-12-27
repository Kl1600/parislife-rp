-- =====================================================================
--  ParislifeRP : compatibilité vêtements esx_clothe <-> ox_inventory (Blankaa)
--  esx_clothe crée des items cloth_* avec { type, id, color } et des tenues
--  outfit_cloth avec { data = { {type={type=...}, texture, texture2}, ... } }.
--  Cet inventaire attend { component|prop, drawable, texture } et des tenues
--  { components = {...}, props = {...} }. On remplit les deux formats.
-- =====================================================================
PRLF_CLOTH_TYPES = {
    tshirt    = { component = 8 },
    torso     = { component = 11 },
    arms      = { component = 3 },
    pants     = { component = 4 },
    shoes     = { component = 6 },
    mask      = { component = 1 },
    bproof    = { component = 9 },
    chain     = { component = 7 },
    bags      = { component = 5 },
    decals    = { component = 10 },
    helmet    = { prop = 0 },
    glasses   = { prop = 1 },
    ears      = { prop = 2 },
    watches   = { prop = 6 },
    bracelets = { prop = 7 },
}

local COMPONENT_TO_TYPE, PROP_TO_TYPE = {}, {}
for clothType, def in pairs(PRLF_CLOTH_TYPES) do
    if def.component then COMPONENT_TO_TYPE[def.component] = clothType end
    if def.prop then PROP_TO_TYPE[def.prop] = clothType end
end

-- Noms d'items considérés comme une tenue complète (slot 86)
function PRLF_IsOutfitName(name)
    if type(name) ~= 'string' then return false end
    name = name:lower()
    return name == 'outfit_cloth' or name == 'outfit' or name == 'tenue'
end

function PRLF_NormalizeClothMetadata(name, meta)
    if type(meta) ~= 'table' or type(name) ~= 'string' then return meta end

    if name == 'outfit_cloth' then
        if type(meta.data) == 'table' and meta.outfitData == nil then
            local components, props = {}, {}
            for _, entry in pairs(meta.data) do
                if type(entry) == 'table' then
                    local clothType = type(entry.type) == 'table' and entry.type.type or entry.type
                    local def = PRLF_CLOTH_TYPES[clothType]
                    local drawable = tonumber(entry.texture)
                    local texture = tonumber(entry.texture2) or 0
                    if def and drawable then
                        if def.component then
                            components[#components + 1] = { component_id = def.component, drawable = drawable, texture = texture }
                        else
                            props[#props + 1] = { prop_id = def.prop, drawable = drawable, texture = texture }
                        end
                    end
                end
            end
            meta.outfitData = { components = components, props = props }
        end
        return meta
    end

    if name:sub(1, 6) ~= 'cloth_' then return meta end

    -- format esx_clothe -> format inventaire
    local def = PRLF_CLOTH_TYPES[meta.type]
    if def and meta.drawable == nil and meta.id ~= nil then
        if def.component then meta.component = def.component else meta.prop = def.prop end
        meta.drawable = tonumber(meta.id)
        meta.texture = tonumber(meta.color) or 0
    end

    -- format inventaire -> format esx_clothe (pièces issues d'une tenue)
    if meta.type == nil and meta.drawable ~= nil then
        local clothType = meta.component ~= nil and COMPONENT_TO_TYPE[meta.component] or (meta.prop ~= nil and PROP_TO_TYPE[meta.prop]) or nil
        if clothType then
            meta.type = clothType
            meta.id = meta.drawable
            meta.color = meta.texture or 0
        end
    end

    return meta
end

-- =====================================================================
--  ParislifeRP : sauvegarde de la tenue via skinchanger / esx_skin
--  Les vêtements sont posés directement sur le ped par l'inventaire : on
--  recopie l'état réel du ped dans le skin de skinchanger, puis on sauvegarde.
-- =====================================================================
if not IsDuplicityVersion() then
    local COMPONENTS = {
        { 8, 'tshirt_1', 'tshirt_2' }, { 11, 'torso_1', 'torso_2' }, { 3, 'arms', 'arms_2' },
        { 4, 'pants_1', 'pants_2' }, { 6, 'shoes_1', 'shoes_2' }, { 1, 'mask_1', 'mask_2' },
        { 9, 'bproof_1', 'bproof_2' }, { 7, 'chain_1', 'chain_2' }, { 5, 'bags_1', 'bags_2' },
        { 10, 'decals_1', 'decals_2' },
    }
    local PROPS = {
        { 0, 'helmet_1', 'helmet_2' }, { 1, 'glasses_1', 'glasses_2' }, { 2, 'ears_1', 'ears_2' },
        { 6, 'watches_1', 'watches_2' }, { 7, 'bracelets_1', 'bracelets_2' },
    }

    function PRLF_SaveSkinchanger()
        if GetResourceState('skinchanger') ~= 'started' then return end
        local ped = PlayerPedId()
        TriggerEvent('skinchanger:getSkin', function(skin)
            if type(skin) ~= 'table' then return end
            for _, c in ipairs(COMPONENTS) do
                skin[c[2]] = GetPedDrawableVariation(ped, c[1])
                skin[c[3]] = GetPedTextureVariation(ped, c[1])
            end
            for _, p in ipairs(PROPS) do
                local index = GetPedPropIndex(ped, p[1])
                local texture = GetPedPropTextureIndex(ped, p[1])
                skin[p[2]] = index
                skin[p[3]] = texture >= 0 and texture or 0
            end
            TriggerServerEvent('esx_skin:save', skin)
        end)
    end
end
