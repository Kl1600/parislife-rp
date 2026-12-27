if not Config.GUI.Enabled then return end

-- ==========
-- Sons / SFX
-- ==========
local Sounds = {
    ["Close"]  = {"TOGGLE_ON",      "HUD_FRONTEND_DEFAULT_SOUNDSET"},
    ["Open"]   = {"NAV_LEFT_RIGHT", "HUD_FRONTEND_DEFAULT_SOUNDSET"},
    ["Select"] = {"SELECT",         "HUD_FRONTEND_DEFAULT_SOUNDSET"}
}

function SoundPlay(which)
    if not Config.GUI.Sound then return end
    local s = Sounds[which]
    if s then PlaySoundFrontend(-1, s[1], s[2]) end
end

-- ==========
-- Utils
-- ==========
local function fastDistance(x1, y1, x2, y2) -- évite sqrt si tu veux un seuil au carré (mais on garde sqrt pour garder le seuil identique)
    local dx, dy = x1 - x2, y1 - y2
    return math.sqrt(dx*dx + dy*dy)
end

local function DisableControl()
    -- Désactive uniquement quand le menu est OUVERT (appelé depuis DrawGUI)
    DisableControlAction(1, 1,  true)
    DisableControlAction(1, 2,  true)
    DisableControlAction(1, 18, true)
    DisableControlAction(1, 68, true)
    DisableControlAction(1, 69, true)
    DisableControlAction(1, 70, true)
    DisableControlAction(1, 91, true)
    DisableControlAction(1, 92, true)
    DisableControlAction(1, 24, true)
    DisableControlAction(1, 25, true)
    DisableControlAction(1, 14, true)
    DisableControlAction(1, 15, true)
    DisableControlAction(1, 16, true)
    DisableControlAction(1, 17, true)
    DisablePlayerFiring(PlayerId(), true)
    -- ShowCursorThisFrame() est ok; optionnellement: SetMouseCursorActiveThisFrame()
    ShowCursorThisFrame()
end

-- Curseur: éviter 2x le calcul par frame -> on le demandera UNE fois et on le passera aux fonctions
local function GetCursor()
    local sx, sy = GetActiveScreenResolution()
    local cx, cy = GetNuiCursorPosition()
    -- évite la redéclaration locale "local cx, cy" ; garde un seul couple
    cx, cy = (cx / sx) + 0.008, (cy / sy) + 0.027
    return cx, cy
end

-- ==========
-- Boutons
-- ==========
local DefaultButton  = {x = 0.0254, y = 0.0445}
local DefaultCircle  = {x = 0.0345 / 1.2, y = 0.06 / 1.2}
local Buttons        = {}
local ExtraButtons   = {}
local InfoButtonRot  = 0.0
MenuOpened           = false

local function DrawButton(b, cursorX, cursorY)
    if b.Shadow then
        DrawSprite("dp_clothing", "circle", b.x, b.y, b.Size.Circle.x/0.80, b.Size.Circle.y/0.80, (b.Rotate or 0.0), b.Colour.r, b.Colour.g, b.Colour.b, b.Alpha)
    end
    DrawSprite("dp_clothing", b.Sprite, b.x, b.y, b.Size.Sprite.x/0.68, b.Size.Sprite.y/0.68, b.Rotation, 255, 255, 255, b.Alpha)

    -- Utilise le curseur déjà calculé + évite l’ombre de fonction "Distance"
    if IsDisabledControlJustPressed(1, 24) then -- click gauche
        local dist = fastDistance(b.x+0.005, b.y+0.025, cursorX, cursorY)
        if dist < 0.025 then return true end
    elseif IsDisabledControlJustPressed(1, 25) and Config.Debug then -- click droit (debug)
        local dist = fastDistance(b.x+0.005, b.y+0.025, cursorX, cursorY)
        if dist < 0.025 then
            DevTestVariants(FirstUpper(b.Sprite))
        end
    end
    return false
end

local function Check(ped)
    if IsPedInAnyVehicle(ped) and not Config.GUI.AllowInCars then return false end
    if IsPedSwimmingUnderWater(ped) then return false end
    if IsPedRagdoll(ped) and not Config.GUI.AllowWhenRagdolled then return false end
    if IsHudComponentActive(19) then return false end -- weapon wheel ouvert
    return true
end

local function GenerateTheButtons()
    local x, y, rx, ry = Config.GUI.Position.x, Config.GUI.Position.y, 0.1, 0.175
    for k, v in pairs(Config.Commands) do
        local i     = v.Button
        local angle = i * math.pi / 7
        local Ptx   = x + rx * math.cos(angle)
        local Pty   = y + ry * math.sin(angle)
        Buttons[i] = {
            Command  = k,
            Desc     = v.Desc or "",
            Size     = { Sprite = DefaultButton },
            Sprite   = v.Sprite,
            Text     = v.Name,
            x = Ptx,  y = Pty,
            Rotation = v.Rotation or 0.0
        }
    end

    if Config.ExtrasEnabled then
        for k, v in pairs(Config.ExtraCommands) do
            local Enabled = (v.Enabled ~= nil) and v.Enabled or true
            ExtraButtons[k] = {
                Command    = k,
                Desc       = v.Desc or "",
                OffsetX    = v.OffsetX, OffsetY = v.OffsetY,
                Size       = { Circle = {x = DefaultCircle.x, y = DefaultCircle.y}, Sprite = {x = DefaultButton.x/1.35, y = DefaultButton.y/1.35}},
                Sprite     = v.Sprite,
                SpriteFunc = v.SpriteFunc,
                Text       = v.Name,
                Enabled    = Enabled,
                Rotate     = v.Rotate,
                Rotation   = v.Rotation or 0.0
            }
        end
    end
end

local function PushedButton(button, extra, rotate, info)
    -- 1 thread court quand il y a une anim → OK
    Citizen.CreateThread(function()
        SoundPlay("Select")
        local Button
        if extra then
            Button = ExtraButtons[button]
        elseif info then
            Button = nil -- InfoButton n'est pas stocké comme table dédiée ici; on n'anime que la rot info
        else
            Button = Buttons[button]
        end

        if rotate then
            for i = 1, 18 do
                local r = -i*20 + 0.0
                if info then
                    InfoButtonRot = r
                elseif Button then
                    Button.Rotation = r
                end
                Wait(1)
            end
            return
        end

        if not extra then
            if Button then
                Button.Size = {Sprite = {x = DefaultButton.x/1.1, y = DefaultButton.y/1.1}}
                Wait(100)
                Button.Size = {Sprite = {x = DefaultButton.x, y = DefaultButton.y}}
            end
        else
            if Button then
                Button.Size = { Circle = {x = DefaultCircle.x, y = DefaultCircle.y}, Sprite = {x = DefaultButton.x/1.3/1.1, y = DefaultButton.y/1.3/1.1}}
                Wait(100)
                Button.Size = { Circle = {x = DefaultCircle.x, y = DefaultCircle.y}, Sprite = {x = DefaultButton.x/1.35, y = DefaultButton.y/1.35}}
            end
        end
    end)
end

local function HoveredButton(cursorX, cursorY)
    local gx, gy = Config.GUI.Position.x, Config.GUI.Position.y

    for _, v in pairs(Buttons) do
        local dist = fastDistance(v.x+0.005, v.y+0.025, cursorX, cursorY)
        if dist < 0.025 then
            Text(gx, gy-0.10, 0.3,  v.Text, false, false, true)
            Text(gx, gy-0.08, 0.22, v.Desc, {210,210,210}, false, true, {x = 0.1, y = 0.2})
        end
    end

    for _, v in pairs(ExtraButtons) do
        if v.Enabled then
            local sprite = v.Sprite
            if v.SpriteFunc then
                local SpriteVar = v.SpriteFunc()
                sprite = SpriteVar or false
            end
            if sprite then
                local dist = fastDistance(gx+v.OffsetX+0.005, gy+v.OffsetY+0.025, cursorX, cursorY)
                if dist < 0.025 then
                    Text(gx, gy-0.10, 0.3,  v.Text, false, false, true)
                    Text(gx, gy-0.08, 0.22, v.Desc, {210,210,210}, false, true, {x = 0.1, y = 0.2})
                end
            end
        end
    end

    local distInfo = fastDistance(gx+0.005, gy+0.025, cursorX, cursorY)
    if distInfo < 0.015 then
        Text(gx, gy-0.09, 0.3, Lang("Info"), false, false, true)
    end
end

-- ==========
-- Rendu GUI
-- ==========
local function DrawGUI()
    DisableControl()

    local x, y = Config.GUI.Position.x, Config.GUI.Position.y
    local cursorX, cursorY = GetCursor()

    HoveredButton(cursorX, cursorY)

    local rx, ry = 0.1, 0.175 -- non utilisé ici mais je garde la logique si tu veux réutiliser

    for k, v in pairs(Buttons) do
        local alpha, colour
        if LastEquipped[FirstUpper(v.Sprite)] then
            alpha, colour = 180, {r=0,g=100,b=210,a=220}
        else
            alpha, colour = 255, {r=0,g=0,b=0,a=255}
        end

        DrawSprite("dp_wheel", tostring(k), x, y, 0.4285, 0.7714, 0.0, colour.r, colour.g, colour.b, colour.a)

        local clicked = DrawButton({
            Alpha   = alpha,
            Colour  = colour,
            Size    = v.Size,
            Sprite  = v.Sprite,
            Text    = v.Text,
            x       = v.x,
            y       = v.y,
            Rotation= v.Rotation
        }, cursorX, cursorY)

        if clicked and not Cooldown then
            if v.Sprite == "gloves" then
                if not LastEquipped["Shirt"] then
                    PushedButton(k)
                    ExecuteCommand(v.Command)
                else
                    Notify(Lang("NoShirtOn"))
                end
            else
                PushedButton(k)
                ExecuteCommand(v.Command)
            end
        end
    end

    for k, v in pairs(ExtraButtons) do
        if v.Enabled then
            local alpha, colour
            if LastEquipped[FirstUpper(v.Sprite)] then
                alpha, colour = 180, {r=0,g=100,b=210,a=220}
            else
                alpha, colour = 255, {r=0,g=0,b=0,a=255}
            end
            local sprite = v.Sprite
            if v.SpriteFunc then
                local SpriteVar = v.SpriteFunc()
                sprite = SpriteVar or false
            end
            if sprite then
                local clicked = DrawButton({
                    Alpha   = alpha,
                    Colour  = colour,
                    Shadow  = true,
                    Size    = v.Size,
                    Sprite  = sprite,
                    Text    = v.Text,
                    x       = x + v.OffsetX,
                    y       = y + v.OffsetY,
                    Rotation= v.Rotation
                }, cursorX, cursorY)

                if clicked and not Cooldown then
                    PushedButton(k, true, v.Rotate)
                    ExecuteCommand(v.Command)
                end
            end
        end
    end

    if Cooldown then
        Text(x, y+0.05, 0.28, Lang("PleaseWait"), false, false, true)
    end

    local infoClicked = DrawButton({
        Alpha   = 255,
        Colour  = {r=0,g=0,b=0},
        Shadow  = true,
        Size    = {Circle = {x = 0.0345, y = 0.06}, Sprite = {x = 0.0234, y = 0.0425}},
        Sprite  = "info",
        Text    = Lang("Info"),
        x       = x, y = y,
        Rotation= InfoButtonRot
    }, cursorX, cursorY)

    if infoClicked then
        PushedButton(nil, true, true, true)
        Notify(Lang("Information"))
        for k, v in pairs(LastEquipped) do log(k.." : "..json.encode(v)) end
    end
end

-- ==========
-- Main loop
-- ==========
local TextureDicts = {"dp_clothing", "dp_wheel"}

Citizen.CreateThread(function()
    -- Charge les textures une fois
    for _, dict in ipairs(TextureDicts) do
        if not HasStreamedTextureDictLoaded(dict) then
            RequestStreamedTextureDict(dict, true)
            while not HasStreamedTextureDictLoaded(dict) do
                Wait(50)
            end
        end
    end

    GenerateTheButtons()

    -- Boucle principale : DORS fort quand rien ne se passe.
    while true do
        -- si menu fermé ET touche pas pressée → dors plus longtemps
        if not MenuOpened then
            -- Gestion input
            if not Config.GUI.Toggle then
                -- Mode Hold (maintenir)
                if IsControlPressed(1, Config.GUI.Key) then
                    local ped = PlayerPedId()
                    if Check(ped) then
                        if not MenuOpened then
                            MenuOpened = true
                            SoundPlay("Open")
                            SetCursorLocation(Config.GUI.Position.x, Config.GUI.Position.y)
                        end
                        -- on dessine seulement quand ouvert
                        DrawGUI()
                        Wait(0)
                    else
                        MenuOpened = false
                        Wait(100)
                    end
                else
                    -- Relâché
                    if MenuOpened then
                        MenuOpened = false
                        SoundPlay("Close")
                    end
                    -- personne n’appuie → dors
                    Wait(150)
                end
            else
                -- Mode Toggle
                if IsControlJustPressed(1, Config.GUI.Key) then
                    local ped = PlayerPedId()
                    if Check(ped) then
                        MenuOpened = not MenuOpened
                        if MenuOpened then
                            SoundPlay("Open")
                            SetCursorLocation(Config.GUI.Position.x, Config.GUI.Position.y)
                        else
                            SoundPlay("Close")
                        end
                    end
                end
                if MenuOpened then
                    DrawGUI()
                    Wait(0)
                else
                    Wait(150)
                end
            end
        else
            -- Menu ouvert : dessin à 0 ms (nécessaire pour sprites/clics fluides)
            DrawGUI()
            -- En mode Hold, on ferme si la touche n'est plus enfoncée
            if not Config.GUI.Toggle and not IsControlPressed(1, Config.GUI.Key) then
                MenuOpened = false
                SoundPlay("Close")
                Wait(100)
            else
                Wait(0)
            end
        end

        if Config.Debug then
            -- si tu as DrawDev(), garde-le mais évite de le dessiner quand fermé
            -- DrawDev()
        end
    end
end)
