function CreateNamedRenderTargetForModel(name, model)
    local handle = 0
    if not IsNamedRendertargetRegistered(name) then
        RegisterNamedRendertarget(name, 0)
    end
    if not IsNamedRendertargetLinked(model) then
        LinkNamedRendertarget(model)
    end
    if IsNamedRendertargetRegistered(name) then
        handle = GetNamedRendertargetRenderId(name)
    end
    return handle
end

function RequestTextureDictionary(dict)
    if not dict then return nil end
    RequestStreamedTextureDict(dict)
    
    local timeout = 5000 -- 5 secondes max
    local startTime = GetGameTimer()
    
    while not HasStreamedTextureDictLoaded(dict) do 
        Citizen.Wait(10)
        if GetGameTimer() - startTime > timeout then
            print("[ptelevision] Erreur: Impossible de charger la texture dict:", dict)
            return nil
        end
    end
    
    return dict
end

function LoadModel(model)
    if not model or not IsModelInCdimage(model) then return nil end
    RequestModel(model)

    local timeout = 5000 -- 5 secondes max
    local startTime = GetGameTimer()

    while not HasModelLoaded(model) do
        Citizen.Wait(10)
        if GetGameTimer() - startTime > timeout then
            print("[ptelevision] Erreur: Impossible de charger le modèle:", model)
            return nil
        end
    end

    return model
end

function RenderScaleformTV(renderTarget, scaleform, entity)
    if not DoesEntityExist(entity) then return end -- Vérifie si l'entité TV existe

    -- Active le rendu sur l'écran de la télévision
    SetTextRenderId(renderTarget)
    Set_2dLayer(4)
    SetScriptGfxDrawBehindPausemenu(1)

    -- Vérifie que la texture est bien chargée
    local textureDict = "ptelevision_b_dict"
    local textureName = "ptelevision_b_txd"
    
    if not HasStreamedTextureDictLoaded(textureDict) then
        print("[ptelevision] Texture non chargée, chargement forcé...")
        RequestTextureDictionary(textureDict)
    end

    if HasStreamedTextureDictLoaded(textureDict) then
        DrawSprite(textureDict, textureName, 0.5, 0.5, 1.0, 1.0, 0.0, 255, 255, 255, 255)
    else
        print("[ptelevision] Erreur: Impossible d'afficher la TV, texture manquante.")
    end

    -- Réinitialise le rendu normal
    SetTextRenderId(GetDefaultScriptRendertargetRenderId())
    SetScriptGfxDrawBehindPausemenu(0)
end
