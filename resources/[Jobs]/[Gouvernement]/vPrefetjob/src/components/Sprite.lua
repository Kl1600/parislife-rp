---RenderSprite
---
--- Reference : https://github.com/iTexZoz/NativeUILua_Reloaded/blob/master/UIElements/Sprite.lua#L90
---
---@param TextureDictionary string
---@param TextureName string
---@param X number
---@param Y number
---@param Width number
---@param Height number
---@param Heading number
---@param R number
---@param G number
---@param B number
---@param A number
---@return nil
---@public
-- =====================================================================
--  ParislifeRP : même design que le menu F5 (noir & bleu nuit + bannière
--  Parislife). Les textures d'origine du menu sont remplacées ici.
-- =====================================================================
PL_THEME = {
    Bg        = { 6, 7, 10, 205 },     -- fond du menu
    Subtitle  = { 4, 5, 8, 235 },      -- barre sous le bandeau
    Accent    = { 22, 49, 128, 255 },  -- liserés bleu nuit
    Select    = { 15, 36, 99, 235 },   -- ligne sélectionnée
    SelectBar = { 22, 49, 128, 255 },  -- trait à gauche de la sélection
    Banner    = { Dictionary = "prlf_f5_banner", Texture = "interaction_bgd" }, -- stream/prlf_f5_banner.ytd
}

local function PL_Rect(x, y, w, h, c)
    DrawRect((x + w * 0.5) / 1920, (y + h * 0.5) / 1080, w / 1920, h / 1080, c[1], c[2], c[3], c[4])
end

function RenderSprite(TextureDictionary, TextureName, X, Y, Width, Height, Heading, R, G, B, A)
    local plAccent
    if TextureDictionary == "commonmenu" then
        local x, y, w, h = tonumber(X) or 0, tonumber(Y) or 0, tonumber(Width) or 0, tonumber(Height) or 0
        if TextureName == "gradient_bgd" then
            return PL_Rect(x, y, w, h, PL_THEME.Bg)
        elseif TextureName == "gradient_nav" then
            PL_Rect(x, y, w, h, PL_THEME.Select)
            return PL_Rect(x, y, 3, h, PL_THEME.SelectBar)
        elseif TextureName == "interaction_bgd" then
            TextureDictionary, TextureName = PL_THEME.Banner.Dictionary, PL_THEME.Banner.Texture
            R, G, B, A = 255, 255, 255, 255
            plAccent = { x, y + h - 3, w }
        end
    end
    ---@type number
    local X, Y, Width, Height = (tonumber(X) or 0) / 1920, (tonumber(Y) or 0) / 1080, (tonumber(Width) or 0) / 1920, (tonumber(Height) or 0) / 1080

    if not HasStreamedTextureDictLoaded(TextureDictionary) then
        RequestStreamedTextureDict(TextureDictionary, true)
    end

    DrawSprite(TextureDictionary, TextureName, X + Width * 0.5, Y + Height * 0.5, Width, Height, Heading or 0, tonumber(R) or 255, tonumber(G) or 255, tonumber(B) or 255, tonumber(A) or 255)
    if plAccent then PL_Rect(plAccent[1], plAccent[2], plAccent[3], 3, PL_THEME.Accent) end -- liseré bleu nuit sous la bannière
end