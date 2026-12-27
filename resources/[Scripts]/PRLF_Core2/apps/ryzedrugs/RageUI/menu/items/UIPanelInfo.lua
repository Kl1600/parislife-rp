local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)
local isDuiCreated, DuiUrl = false, nil
-- Créez le runtime TXD une seule fois
local runtimeTxd = CreateRuntimeTxd('TXD')
local textureName = "DUI"

function CreateOrUpdateDui(ImgUrl, ImgWidth, ImgHeight)
    -- Vérification basique sur l'URL
    if not ImgUrl or ImgUrl == "" then 
        return 
    end

    -- Si la texture n'a pas été créée ou si l'URL a changé
    if not isDuiCreated or DuiUrl ~= ImgUrl then
        local duiObj = CreateDui(ImgUrl, ImgWidth, ImgHeight)
        if duiObj then
            local duiHandle = GetDuiHandle(duiObj)
            if duiHandle then
                CreateRuntimeTextureFromDuiHandle(runtimeTxd, textureName, duiHandle)
                isDuiCreated = true
                DuiUrl = ImgUrl
            else
                print("Erreur : le handle DUI n'est pas valide.")
            end
        else
            print("Erreur : impossible de créer le DUI.")
        end
    end
end

function RageUI.InfoPanel(Img, Title, LeftText, RightText, RightBar)
    CreateOrUpdateDui(Img.Url, Img.Width, Img.Height)

    RenderRectangle(330 + 10 + 95 + 30, 5 + 32, 400, 410, 10, 15, 20, 255)
    RenderSprite('TXD', textureName, 450 + 30, 90, 372, 200, 0.0, 255, 255, 255, 255)
    RenderText("~h~"..Title, 515 + 530 / #Title * 2, 50, 0, 0.30, 255, 255, 255, 255, 3)

    for i = 1, #LeftText do
        RenderText("~bold~"..LeftText[i], 452 + 30, 280 + 30 * i, 0, 0.30, 255, 255, 255, 255, 0, true)
    end

    for i = 1, #RightText do
        RenderText("~bold~"..RightText[i], 452 + 30 + 400 - 30, 280 + 30 * i, 0, 0.30, 255, 255, 255, 255, 2, true)
    end

    for i = 1, #RightBar do
        RenderRectangle(715, 320 + 32 * i, 140, 10, 37, 37, 37, 255)
        RenderRectangle(715, 320 + 32 * i, RightBar[i] / 100 * 140, 10, 190, 190, 190, 255)
    end
end

PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
