local BANNER = "https://cdn.discordapp.com/attachments/1245484612470177876/1499816449223692461/header.png?ex=69fd6caa&is=69fc1b2a&hm=4f83702925cf7b2e9838d54b5711514b565ede63336a0ba0177bb4e83aac1b97&"

local MarkerData = {
    id          = "marker_custom_1",
    x           = 0.0,
    y           = 0.0,
    z           = 0.0,
    type        = 1,
    scaleX      = 1.0,
    scaleY      = 1.0,
    scaleZ      = 0.5,
    r           = 0,
    g           = 150,
    b           = 255,
    a           = 180,
    zOffset     = -0.95,
    renderDist  = 15.0,
    radius      = 1.5,
    label       = "Interagir",
    text3D      = "",
    previewing  = false,
}

-- ────────────────────────────────────────────────────────────
--  Utilitaires
-- ────────────────────────────────────────────────────────────
local function KeyboardInput(hint, example, maxLen)
    AddTextEntry("FMMC_KEY_TIP1", hint)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", example, "", "", "", maxLen)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Wait(0)
    end
    if UpdateOnscreenKeyboard() ~= 2 then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

local function RefreshPreview()
    if not MarkerData.previewing then return end
    TriggerEvent("ryze_admin:marker:update", "__creator_preview__", {
        x              = MarkerData.x,
        y              = MarkerData.y,
        z              = MarkerData.z,
        type           = MarkerData.type,
        scale          = vector3(MarkerData.scaleX, MarkerData.scaleY, MarkerData.scaleZ),
        r              = MarkerData.r,
        g              = MarkerData.g,
        b              = MarkerData.b,
        a              = MarkerData.a,
        zOffset        = MarkerData.zOffset,
        renderDistance = MarkerData.renderDist,
        radius         = MarkerData.radius,
        label          = MarkerData.label,
        text3D         = MarkerData.text3D ~= "" and MarkerData.text3D or nil,
    })
end

local function StopPreview()
    MarkerData.previewing = false
    TriggerEvent("ryze_admin:marker:update", "__creator_preview__", nil)
end

-- ────────────────────────────────────────────────────────────
--  Listes de valeurs
-- ────────────────────────────────────────────────────────────
local MARKER_TYPES   = { "1 - Cylindre", "2 - Cercle épais", "3 - CheckerCercle", "4 - Tirets V",
                          "6 - Chevron haut", "20 - Plan horiz.", "25 - Voiture", "27 - Sphère debug",
                          "28 - Dollar", "29 - Numéro", "36 - Flèche vert.", "38 - Flèche bas",
                          "40 - Cercle fin", "43 - Demi-cercle" }
local MARKER_TYPE_IDS = { 1, 2, 3, 4, 6, 20, 25, 27, 28, 29, 36, 38, 40, 43 }

local COLOR_PRESETS = { "Bleu (défaut)", "Rouge", "Vert", "Jaune", "Violet", "Orange", "Blanc", "Noir", "Rose", "Cyan" }
local COLOR_DATA    = {
    {r=0,g=150,b=255,a=180}, {r=255,g=50,b=50,a=180},  {r=50,g=220,b=80,a=180},
    {r=255,g=220,b=0,a=180}, {r=180,g=50,b=255,a=180}, {r=255,g=140,b=0,a=180},
    {r=255,g=255,b=255,a=180},{r=0,g=0,b=0,a=120},     {r=255,g=80,b=180,a=180},
    {r=0,g=220,b=220,a=180},
}

local SCALE_VALUES = {}
for i = 1, 50 do SCALE_VALUES[i] = string.format("%.1f", i * 0.1) end

local ZOFFSET_VALUES = {}
for i = 1, 40 do ZOFFSET_VALUES[i] = string.format("%.2f", -2.0 + (i - 1) * 0.1) end

local RENDER_DIST_VALUES = { "5", "10", "15", "20", "30", "50", "75", "100" }
local RENDER_DIST_IDS    = { 5.0, 10.0, 15.0, 20.0, 30.0, 50.0, 75.0, 100.0 }

local RADIUS_VALUES = { "0.5", "1.0", "1.5", "2.0", "3.0", "5.0" }
local RADIUS_IDS    = { 0.5, 1.0, 1.5, 2.0, 3.0, 5.0 }

-- ────────────────────────────────────────────────────────────
--  Générateur de code Lua
-- ────────────────────────────────────────────────────────────
local function GenerateMarkerCode()
    local text3DLine = MarkerData.text3D ~= ""
        and ('        text3D         = "' .. MarkerData.text3D .. '",\n')
        or  ""

    return string.format([[
TriggerEvent("ryze_admin:marker:update", %q, {
        x              = %.4f,
        y              = %.4f,
        z              = %.4f,
        type           = %d,
        scale          = vector3(%.1f, %.1f, %.1f),
        r              = %d, g = %d, b = %d, a = %d,
        zOffset        = %.2f,
        renderDistance = %.1f,
        radius         = %.1f,
        label          = %q,
%s        action         = function()
            -- TODO: ta logique ici
        end
})]], MarkerData.id,
      MarkerData.x, MarkerData.y, MarkerData.z,
      MarkerData.type,
      MarkerData.scaleX, MarkerData.scaleY, MarkerData.scaleZ,
      MarkerData.r, MarkerData.g, MarkerData.b, MarkerData.a,
      MarkerData.zOffset, MarkerData.renderDist, MarkerData.radius,
      MarkerData.label, text3DLine)
end
--[[ 
-- ────────────────────────────────────────────────────────────
--  Création des menus
-- ────────────────────────────────────────────────────────────
local MainMenu     = Menus.Create("📍 Créateur de Marker", BANNER)
local ShapeMenu    = Menus.CreateSub(MainMenu, "🔷 Forme & Type", BANNER)
local ColorMenu    = Menus.CreateSub(MainMenu, "🎨 Couleur", BANNER)
local SizeMenu     = Menus.CreateSub(MainMenu, "📏 Taille & Offset Z", BANNER)
local DistMenu     = Menus.CreateSub(MainMenu, "📡 Distance & Rayon", BANNER)
local LabelMenu    = Menus.CreateSub(MainMenu, "✏️  Textes", BANNER)

-- ─── Menu Principal ──────────────────────────────────────
Menus.CreateThread(MainMenu, function()
    Menus.IsVisible(MainMenu, function()
        local previewTxt = MarkerData.previewing and "✅ Prévisualisation : ON" or "⬜ Prévisualisation : OFF"
        Menus.AddButton(previewTxt, false, "", "", function()
            if MarkerData.previewing then
                StopPreview()
            else
                local coords = GetEntityCoords(PlayerPedId())
                MarkerData.x, MarkerData.y, MarkerData.z = coords.x, coords.y, coords.z
                MarkerData.previewing = true
                RefreshPreview()
            end
        end)

        Menus.AddSeparator("Paramètres")
        Menus.AddButton("🔷 Forme & Type",       false, "Type " .. MarkerData.type, "→", function() end, ShapeMenu)
        Menus.AddButton("🎨 Couleur",             false, ("R:%d G:%d B:%d"):format(MarkerData.r, MarkerData.g, MarkerData.b), "→", function() end, ColorMenu)
        Menus.AddButton("📏 Taille & Offset Z",   false, ("%.1f × %.1f × %.1f"):format(MarkerData.scaleX, MarkerData.scaleY, MarkerData.scaleZ), "→", function() end, SizeMenu)
        Menus.AddButton("📡 Distance & Rayon",    false, ("%.0fm / r%.1f"):format(MarkerData.renderDist, MarkerData.radius), "→", function() end, DistMenu)
        Menus.AddButton("✏️  Textes",             false, MarkerData.label, "→", function() end, LabelMenu)

        Menus.AddSeparator("Position")
        Menus.AddButton("📌 Capturer ma position", false,
            ("%.1f, %.1f, %.1f"):format(MarkerData.x, MarkerData.y, MarkerData.z), "", function()
            local coords = GetEntityCoords(PlayerPedId())
            MarkerData.x, MarkerData.y, MarkerData.z = coords.x, coords.y, coords.z
            RefreshPreview()
            print(("^2[MarkerCreator] Position : %.2f, %.2f, %.2f^0"):format(coords.x, coords.y, coords.z))
        end)

        Menus.AddSeparator("Finaliser")
        Menus.AddButton("💾 Générer le code Lua", false, "", "", function()
            local code = GenerateMarkerCode()
            print("^3[MarkerCreator] ════════════════════════^0")
            print(code)
            print("^3[MarkerCreator] ════════════════════════^0")
        end)
        Menus.AddButton("📤 Sauvegarder sur le serveur", false, MarkerData.id, "", function()
            if type(MarkerData.action) == "function" then
                print("^1[MarkerCreator] Impossible : l'action est une function. Utilise une string ID via RegisterAction.^0")
                return
            end
            SaveMarker(MarkerData.id, {
                x              = MarkerData.x,
                y              = MarkerData.y,
                z              = MarkerData.z,
                type           = MarkerData.type,
                scale          = vector3(MarkerData.scaleX, MarkerData.scaleY, MarkerData.scaleZ),
                r              = MarkerData.r, g = MarkerData.g, b = MarkerData.b, a = MarkerData.a,
                zOffset        = MarkerData.zOffset,
                renderDistance = MarkerData.renderDist,
                radius         = MarkerData.radius,
                label          = MarkerData.label,
                text3D         = MarkerData.text3D ~= "" and MarkerData.text3D or nil,
                action         = MarkerData.action,
            })
            print(("^2[MarkerCreator] Marker '%s' envoyé au serveur !^0"):format(MarkerData.id))
        end)
        Menus.AddButton("🗑️  Supprimer du serveur", false, MarkerData.id, "", function()
            DeleteMarker(MarkerData.id)
            StopPreview()
            print(("^3[MarkerCreator] Marker '%s' supprimé^0"):format(MarkerData.id))
        end)
        Menus.AddButton("❌ Supprimer la preview", false, "", "", function()
            StopPreview()
        end)

    end)
end)

-- ─── Forme & Type ─────────────────────────────────────────
Menus.CreateThread(ShapeMenu, function()
    Menus.IsVisible(ShapeMenu, function()
        local currentIdx = 1
        for i, id in ipairs(MARKER_TYPE_IDS) do
            if id == MarkerData.type then currentIdx = i; break end
        end
        Menus.AddList("🔷 Type de marker", MARKER_TYPES, currentIdx, false, function(_, idx)
            MarkerData.type = MARKER_TYPE_IDS[idx]
            RefreshPreview()
        end)
    end)
end)

-- ─── Couleur ──────────────────────────────────────────────
Menus.CreateThread(ColorMenu, function()
    Menus.IsVisible(ColorMenu, function()
        Menus.AddList("🎨 Preset de couleur", COLOR_PRESETS, 1, false, function(_, idx)
            local c = COLOR_DATA[idx]
            MarkerData.r, MarkerData.g, MarkerData.b, MarkerData.a = c.r, c.g, c.b, c.a
            RefreshPreview()
        end)
        Menus.AddSeparator("Personnaliser (R G B A)")
        Menus.AddButton("🔴 Rouge : " .. MarkerData.r, false, "", "", function()
            local v = KeyboardInput("Rouge (0-255):", tostring(MarkerData.r), 3)
            if v then MarkerData.r = math.max(0, math.min(255, tonumber(v) or MarkerData.r)); RefreshPreview() end
        end)
        Menus.AddButton("🟢 Vert : " .. MarkerData.g, false, "", "", function()
            local v = KeyboardInput("Vert (0-255):", tostring(MarkerData.g), 3)
            if v then MarkerData.g = math.max(0, math.min(255, tonumber(v) or MarkerData.g)); RefreshPreview() end
        end)
        Menus.AddButton("🔵 Bleu : " .. MarkerData.b, false, "", "", function()
            local v = KeyboardInput("Bleu (0-255):", tostring(MarkerData.b), 3)
            if v then MarkerData.b = math.max(0, math.min(255, tonumber(v) or MarkerData.b)); RefreshPreview() end
        end)
        Menus.AddButton("👻 Alpha : " .. MarkerData.a, false, "", "", function()
            local v = KeyboardInput("Alpha (0=invisible, 255=opaque):", tostring(MarkerData.a), 3)
            if v then MarkerData.a = math.max(0, math.min(255, tonumber(v) or MarkerData.a)); RefreshPreview() end
        end)
    end)
end)

-- ─── Taille & Offset Z ────────────────────────────────────
Menus.CreateThread(SizeMenu, function()
    Menus.IsVisible(SizeMenu, function()
        local idxX = math.max(1, math.min(#SCALE_VALUES, math.floor(MarkerData.scaleX * 10)))
        Menus.AddList("↔️  Largeur (X)", SCALE_VALUES, idxX, false, function(_, idx)
            MarkerData.scaleX = idx * 0.1; RefreshPreview()
        end)
        local idxY = math.max(1, math.min(#SCALE_VALUES, math.floor(MarkerData.scaleY * 10)))
        Menus.AddList("↕️  Profondeur (Y)", SCALE_VALUES, idxY, false, function(_, idx)
            MarkerData.scaleY = idx * 0.1; RefreshPreview()
        end)
        local idxZ = math.max(1, math.min(#SCALE_VALUES, math.floor(MarkerData.scaleZ * 10)))
        Menus.AddList("📐 Hauteur (Z)", SCALE_VALUES, idxZ, false, function(_, idx)
            MarkerData.scaleZ = idx * 0.1; RefreshPreview()
        end)
        Menus.AddSeparator("Offset vertical")
        local idxOff = math.max(1, math.min(#ZOFFSET_VALUES, math.floor((MarkerData.zOffset + 2.0) * 10) + 1))
        Menus.AddList("⬆️  Offset Z (hauteur sol)", ZOFFSET_VALUES, idxOff, false, function(_, idx)
            MarkerData.zOffset = -2.0 + (idx - 1) * 0.1; RefreshPreview()
        end)
    end)
end)

-- ─── Distance & Rayon ─────────────────────────────────────
Menus.CreateThread(DistMenu, function()
    Menus.IsVisible(DistMenu, function()
        local idxDist = 3
        for i, v in ipairs(RENDER_DIST_IDS) do if v == MarkerData.renderDist then idxDist = i; break end end
        Menus.AddList("👁️  Distance d'affichage", RENDER_DIST_VALUES, idxDist, false, function(_, idx)
            MarkerData.renderDist = RENDER_DIST_IDS[idx]; RefreshPreview()
        end)
        local idxRad = 3
        for i, v in ipairs(RADIUS_IDS) do if v == MarkerData.radius then idxRad = i; break end end
        Menus.AddList("�� Rayon d'interaction (E)", RADIUS_VALUES, idxRad, false, function(_, idx)
            MarkerData.radius = RADIUS_IDS[idx]; RefreshPreview()
        end)
    end)
end)

-- ─── Textes ───────────────────────────────────────────────
Menus.CreateThread(LabelMenu, function()
    Menus.IsVisible(LabelMenu, function()
        Menus.AddButton("📝 Label (touche E)", false, MarkerData.label, "", function()
            local v = KeyboardInput("Texte après 'Appuyez sur E pour...':", MarkerData.label, 40)
            if v and v ~= "" then MarkerData.label = v; RefreshPreview() end
        end)
        Menus.AddButton("🔤 Texte 3D (au-dessus)", false,
            MarkerData.text3D ~= "" and MarkerData.text3D or "(aucun)", "", function()
            local v = KeyboardInput("Texte 3D (vide = désactiver):", MarkerData.text3D, 60)
            if v ~= nil then MarkerData.text3D = v; RefreshPreview() end
        end)
        Menus.AddButton("🆔 ID du marker", false, MarkerData.id, "", function()
            local v = KeyboardInput("ID unique du marker:", MarkerData.id, 40)
            if v and v ~= "" then MarkerData.id = v end
        end)
    end)
end)

-- ────────────────────────────────────────────────────────────
--  Commande d'ouverture
-- ────────────────────────────────────────────────────────────
RegisterCommand("markerMenu", function()
    Menus.Visible(MainMenu, true)
end, false)
 ]]