---@diagnostic disable: param-type-mismatch

local rClothesMenuStatus = false
rClothes = {
    MaxVals = {},
    InVetement = {},
    IndexVetement = {},
    SelectedItems = {},
    Cart = {},
    Gender = "m",
    Vetement = {
        { name = "Hauts", type = "torso" },
        { name = "Sous-hauts", type = "tshirt" },
        { name = "Bras", type = "arms" },
        { name = "Bas", type = "pants" },
        { name = "Chaussures", type = "shoes" },
        { name = "Calques", type = "decals" },
    },

    Accessoire = {
        { type = "helmet", name = "Chapeaux" },
        { type = "glasses", name = "Lunettes" },
        { type = "bags", name = "Sacs" },
        { type = "chain", name = "Chaînes" },
        { type = "bproof", name = "Gilet" },
        { type = "watches", name = "Montres" },
        { type = "bracelets", name = "Bracelets" },
        { type = "ears", name = "Oreilles" },
    },

    ListType = {
        { type = "tshirt", id = "tshirt_1", id2 = "tshirt_2" },
        { type = "torso", id = "torso_1", id2 = "torso_2" },
        { type = "arms", id = "arms", id2 = "arms_2" },
        { type = "pants", id = "pants_1", id2 = "pants_2" },
        { type = "shoes", id = "shoes_1", id2 = "shoes_2" },
        { type = "mask", id = "mask_1", id2 = "mask_2" },
        { type = "bproof", id = "bproof_1", id2 = "bproof_2" },
        { type = "chain", id = "chain_1", id2 = "chain_2" },
        { type = "helmet", id = "helmet_1", id2 = "helmet_2" },
        { type = "glasses", id = "glasses_1", id2 = "glasses_2" },
        { type = "watches", id = "watches_1", id2 = "watches_2" },
        { type = "bracelets", id = "bracelets_1", id2 = "bracelets_2" },
        { type = "bags", id = "bags_1", id2 = "bags_2" },
        { type = "ears", id = "ears_1", id2 = "ears_2" },
        { type = "decals", id = "decals_1", id2 = "decals_2" },
    },

    oldSkin = {}
}

function TypeToId(rType)
    for _, v in ipairs(rClothes.ListType) do
        if v.type == rType then
            return v
        end
    end
    return nil
end
