local rMaskMenu = RageUI.CreateMenu('Magasin de Masque', 'Voici les actions disponibles')
local rClothesMenuStatus = false
-- ParislifeRP : le magasin de masque ne touche QU'AU masque (composant 1).
-- Avant, il passait par skinchanger qui réappliquait toute la tenue enregistrée.
local maskBefore = nil

local function SetMask(drawable, texture)
    SetPedComponentVariation(PlayerPedId(), 1, tonumber(drawable) or 0, tonumber(texture) or 0, 0)
end

rMaskMenu.Closed = function()
    rClothesMenuStatus = false
    rClothes.InShop = false
    if maskBefore then SetMask(maskBefore[1], maskBefore[2]) end -- remet uniquement l'ancien masque
    maskBefore = nil
    rClothes:CloseCamera()
    FreezeEntityPosition(PlayerPedId(), false)
    rClothes.oldSkin = {}
    rClothes.Cart = {}
end

function ConfigureSelectedVetement(vetementType, maxVals, name, catego)
    rClothes.InVetement = {
        cat = catego,
        type = vetementType,
        label = name
    }
    rClothes.IndexVetement = {}
    rClothes.TextureOptions = {}

    for i = 0, maxVals[vetementType.id] do
        local textureOptions = {}
        for j = 0, GetNumberOfPedTextureVariations(PlayerPedId(), 11, i) do
            table.insert(textureOptions, j)
        end
        rClothes.TextureOptions[i] = #textureOptions >= 1 and textureOptions or { "Aucune couleur" }
        rClothes.IndexVetement[i] = 1
    end
end

function rClothes:OpenMask()
    if rClothesMenuStatus then
        if maskBefore then SetMask(maskBefore[1], maskBefore[2]) end
        maskBefore = nil
        rClothes:CloseCamera()
        FreezeEntityPosition(PlayerPedId(), false)
        RageUI.Visible(rMaskMenu, false)
        rClothesMenuStatus = false
        rClothes.InShop = false
        return
    end

    
    rClothesMenuStatus = true

    
    rClothes.InShop = true
    RageUI.Visible(rMaskMenu, true)

    TriggerEvent('skinchanger:getData', function(_, maxVals)
        rClothes.MaxVals = maxVals
    end)

    local ped = PlayerPedId()
    maskBefore = { GetPedDrawableVariation(ped, 1), GetPedTextureVariation(ped, 1) }
    FreezeEntityPosition(PlayerPedId(), true)
    rClothes:OpenCamera()

    local vetementType = TypeToId("mask")
    if vetementType then
        ConfigureSelectedVetement(vetementType, rClothes.MaxVals, "Masque", "mask")
    end
    

    CreateThread(function()
        while rClothesMenuStatus do
            OnRenderCam()
            RageUI.IsVisible(rMaskMenu, function()
                    if rClothes.InVetement and rClothes.InVetement.type then
                        for i, options in pairs(rClothes.TextureOptions) do
                            options = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}
                            RageUI.List(
                                string.format("%s #%d", rClothes.InVetement.label, i),
                                options,
                                rClothes.IndexVetement[i],
                                "Prix: ~g~50€",
                                {},
                                true,
                                {
                                    onListChange = function(Index)
                                        rClothes.IndexVetement[i] = Index
                                        SetMask(i, rClothes.IndexVetement[i] - 1)
                                    end,
                                    onActive = function()
                                        local ped = PlayerPedId()
                                        if GetPedDrawableVariation(ped, 1) ~= i or GetPedTextureVariation(ped, 1) ~= rClothes.IndexVetement[i] - 1 then
                                            SetMask(i, rClothes.IndexVetement[i] - 1)
                                        end
                                    end,
                                    onSelected = function()
                                        -- achat du masque affiché (va dans l'inventaire, rien d'autre ne change)
                                        TriggerServerEvent("ryze:buyNewClothes", "mask", i, rClothes.IndexVetement[i] - 1)
                                    end
                                }
                            )
                        end
                    end
            end)
            Wait(0)
        end
    end)

    if not RageUI.Visible(rMaskMenu) then 
        rMaskMenu = RMenu:DeleteType('rMaskMenu')
        FreezeEntityPosition(PlayerPedId(), false)
        rClothes:CloseCamera()
    end
end
