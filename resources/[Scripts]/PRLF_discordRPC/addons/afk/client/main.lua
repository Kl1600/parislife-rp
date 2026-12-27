Core.RegisterAddon("afk", "client")

-- =====================================================================
--  Addon « afk » de PRLF_discordRPC : zone AFK (client)
--  /afk pour entrer ou sortir, ou la bulle « E Zone AFK » aux points d'entrée.
-- =====================================================================
local Config = ConfigAfk
local inAfk, afkState, lastDamage = false, nil, 0
local UNARMED = GetHashKey('WEAPON_UNARMED')

-- ====== Limites de la zone (polyzone) ======
AFK_ZONE = {}
function AfkInsidePoly(points, x, y)
    local inPoly, j = false, #points
    for i = 1, #points do
        local xi, yi, xj, yj = points[i].x, points[i].y, points[j].x, points[j].y
        if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi) then inPoly = not inPoly end
        j = i
    end
    return inPoly
end
RegisterNetEvent('prlf_afk:zone', function(points) AFK_ZONE = type(points) == 'table' and points or {} end)
CreateThread(function() Wait(2000); TriggerServerEvent('prlf_afk:zoneRequest') end)

-- =====================================================================
--  Bulle dessinée directement par le jeu (et plus par l'interface) :
--  elle est accrochée au point du monde à chaque image, donc parfaitement stable
--  quand le joueur, la caméra ou le PNJ bougent.
-- =====================================================================
local ICON_TXD = 'prlf_afk_icons'
CreateThread(function()
    local txd = CreateRuntimeTxd(ICON_TXD)
    CreateRuntimeTextureFromImage(txd, 'money_face', 'web/apps/afk/img/money_face.png')
end)

local function textWidth(text, scale)
    BeginTextCommandGetWidth('STRING')
    AddTextComponentSubstringPlayerName(text)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    return EndTextCommandGetWidth(true)
end

local function drawText(text, x, y, scale, r, g, b, center)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(r, g, b, 255)
    SetTextCentre(center == true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

-- pastille : [clé] texte  (clé facultative), centrée sur le point du monde
function AfkDrawPill(x, y, z, key, label, opts)
    opts = opts or {}
    local k = 1.0 -- taille FIXE à l'écran : la bulle ne grandit pas et ne rétrécit pas quand on avance ou recule
    local scale = (opts.scale or 0.36) * k
    local h = 0.034 * k
    local padX = 0.007 * k
    local keyW = (key or opts.icon) and 0.018 * k or 0
    local gap = (key or opts.icon) and 0.006 * k or 0
    local labelW = textWidth(label, scale)
    local w = padX + keyW + gap + labelW + padX
    SetDrawOrigin(x, y, z, 0)
    local bg = opts.bg or { 18, 18, 20, 190 }
    DrawRect(0.0, 0.0, w, h, bg[1], bg[2], bg[3], bg[4])
    local left = -w / 2
    if opts.icon then
        -- image (ex. emoji 🤑) : carrée à l'écran
        local iw = keyW
        local ih = iw * (GetAspectRatio(false) or 1.777)
        DrawSprite(opts.icon[1], opts.icon[2], left + padX + keyW / 2, 0.0, iw, ih, 0.0, 255, 255, 255, 255)
    elseif key then
        local kc = opts.keyBg or { 15, 36, 99, 255 }
        DrawRect(left + padX + keyW / 2, 0.0, keyW, h - 0.008 * k, kc[1], kc[2], kc[3], kc[4])
        drawText(key, left + padX + keyW / 2, -0.0125 * k, scale, 255, 255, 255, true)
    end
    local lc = opts.color or { 233, 233, 234 }
    drawText(label, left + padX + keyW + gap, -0.0125 * k, scale, lc[1], lc[2], lc[3], false)
    ClearDrawOrigin()
end

-- ====== Garde-fous (vérifiés avant d'entrer) ======
AddEventHandler('gameEventTriggered', function(name, args)
    if name == 'CEventNetworkEntityDamage' and args[1] == PlayerPedId() then lastDamage = GetGameTimer() end
end)

local function checks()
    local ped = PlayerPedId()
    local st = LocalPlayer.state
    return {
        dead = IsEntityDead(ped) or IsPedDeadOrDying(ped, true) or st.isDead == true or st.dead == true,
        cuffed = IsPedCuffed(ped) or st.handcuffed == true or st.isCuffed == true,
        vehicle = IsPedInAnyVehicle(ped, false),
        hurt = lastDamage > 0 and (GetGameTimer() - lastDamage) < (Config.DamageCooldown or 60) * 1000,
    }
end

local function toggle()
    TriggerServerEvent('prlf_afk:toggle', not inAfk and checks() or nil)
end

-- le joueur se trouve-t-il dans la zone AFK (même si le jeu ne le sait plus) ?
local function nearAfkSpawn()
    local sp = Config.Spawn
    return #(GetEntityCoords(PlayerPedId()) - vector3(sp.x, sp.y, sp.z)) <= math.max(300.0, (Config.Radius or 60.0) * 3)
end

-- /afk sert uniquement à SORTIR : on n'entre que par le PNJ « Zone AFK »
RegisterCommand(Config.Command or 'afk', function()
    if inAfk or nearAfkSpawn() then
        -- dans la zone : on demande toujours la sortie au serveur (il gère aussi le cas « session perdue »)
        TriggerServerEvent('prlf_afk:toggle', nil)
    else
        AfkNotify("Pour rejoindre la zone AFK, va voir le ~b~PNJ « Zone AFK »~s~.")
    end
end, false)

-- filet de sécurité : coincé dans la zone sans être en AFK (reconnexion trop lente...) -> sortie auto
CreateThread(function()
    local since = nil
    while true do
        Wait(2000)
        if not inAfk and nearAfkSpawn() and not IsScreenFadedOut() then
            since = since or GetGameTimer()
            if GetGameTimer() - since > 10000 then
                TriggerServerEvent('prlf_afk:rescue')
                since = GetGameTimer() + 20000 -- on ne redemande pas tout de suite
            end
        else
            since = nil
        end
    end
end)
TriggerEvent('chat:addSuggestion', '/' .. (Config.Command or 'afk'), 'Quitter la zone AFK (pour y entrer : le PNJ « Zone AFK »)')

function AfkNotify(msg)
    if GetResourceState('dNotif') == 'started' then
        TriggerEvent('dNotif:SendBrandNotif', msg, 6000, Config.NotifTitle or 'Zone AFK')
    else
        BeginTextCommandThefeedPost('STRING'); AddTextComponentSubstringPlayerName(msg); EndTextCommandThefeedPostTicker(false, true)
    end
end

-- ====== Téléportation ======
local function teleport(x, y, z, h)
    local ped = PlayerPedId()
    DoScreenFadeOut(400)
    while not IsScreenFadedOut() do Wait(10) end
    -- le joueur est figé le temps que le mapping (loin de la carte) se charge, pour ne pas tomber
    FreezeEntityPosition(ped, true)
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
    SetEntityHeading(ped, h or 0.0)
    local timeout = GetGameTimer() + 8000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < timeout do
        RequestCollisionAtCoord(x, y, z)
        Wait(0)
    end
    Wait(500)
    SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
    FreezeEntityPosition(ped, false)
    DoScreenFadeIn(600)
end

-- ====== Panneau à l'écran ======
local function hud(show)
    if not show or not afkState then return SendNUIMessage({ action = 'afkHud', show = false }) end
    SendNUIMessage({ action = 'afkHud', show = true, state = afkState, command = Config.Command or 'afk',
        base = Config.BaseHourly, max = Config.MaxMultiplier, step = Config.StepPerHour })
end

RegisterNetEvent('prlf_afk:state', function(st)
    afkState = st
    if inAfk then hud(true) end
end)

RegisterNetEvent('prlf_afk:paid', function(amount)
    SendNUIMessage({ action = 'afkPaid', amount = amount })
end)

-- ====== Entrée ======
RegisterNetEvent('prlf_afk:enter', function(spawn)
    inAfk = true
    local ped = PlayerPedId()
    SetCurrentPedWeapon(ped, UNARMED, true)
    teleport(spawn.x, spawn.y, spawn.z, spawn.w)
    AfkScreenOn() -- classement sur l'écran géant dès l'arrivée
    hud(true)

    CreateThread(function()
        while inAfk do
            local p = PlayerPedId()
            SetEntityInvincible(p, true)
            SetPlayerCanDoDriveBy(PlayerId(), false)
            DisablePlayerFiring(PlayerId(), true)
            for _, c in ipairs({ 24, 25, 37, 45, 47, 58, 69, 70, 92, 106, 114, 140, 141, 142, 143, 257, 263, 264, 23, 75 }) do
                DisableControlAction(0, c, true) -- armes, coups de poing / mêlée, roue des armes, véhicules
            end
            SetPedCanRagdoll(p, false)                   -- personne ne peut être bousculé au sol
            SetCanAttackFriendly(p, false, false)
            if Config.MuteVoice then
                DisableControlAction(0, 249, true)       -- touche « parler » (le micro est coupé par le serveur)
            end
            if GetSelectedPedWeapon(p) ~= UNARMED then SetCurrentPedWeapon(p, UNARMED, true) end
            Wait(0)
        end
        SetEntityInvincible(PlayerPedId(), false)
        SetPlayerCanDoDriveBy(PlayerId(), true)
        SetPedCanRagdoll(PlayerPedId(), true)
        SetCanAttackFriendly(PlayerPedId(), true, true)
    end)

    -- faim et soif figées au niveau d'entrée (elles ne baissent plus, mais ne remontent pas non plus)
    afkFrozenStatus = {}
    if Config.KeepStatus then
        for _, name in ipairs({ 'hunger', 'thirst' }) do
            TriggerEvent('esx_status:getStatus', name, function(st)
                if st and st.val then afkFrozenStatus[name] = st.val end
            end)
        end
    end

    -- limites de la zone : polyzone dessinée (/afkzone) ou, à défaut, rayon autour du point d'arrivée
    CreateThread(function()
        local lastInside = vector3(spawn.x, spawn.y, spawn.z)
        local center = vector3(spawn.x, spawn.y, spawn.z)
        Wait(1500)
        while inAfk do
            local p = PlayerPedId()
            local pos = GetEntityCoords(p)
            local fell = pos.z < spawn.z - (Config.FallLimit or 15.0)
            local inside
            if #AFK_ZONE >= 3 then inside = AfkInsidePoly(AFK_ZONE, pos.x, pos.y)
            else inside = #(pos - center) <= (Config.Radius or 60.0) end
            if fell then
                SetEntityCoordsNoOffset(p, spawn.x, spawn.y, spawn.z, false, false, false)
                lastInside = center
            elseif inside then
                lastInside = pos
            else
                -- repoussé à sa dernière position dans la zone (il ne peut pas aller plus loin)
                SetEntityCoordsNoOffset(p, lastInside.x, lastInside.y, lastInside.z, false, false, false)
                SetEntityVelocity(p, 0.0, 0.0, 0.0)
            end
            Wait(150)
        end
    end)
end)

-- ====== Sortie ======
RegisterNetEvent('prlf_afk:leave', function(prev)
    local was = inAfk
    inAfk = false
    hud(false)
    SendNUIMessage({ action = 'afkBoard', show = false })
    AfkScreenOff()
    if prev and prev.x then teleport(prev.x, prev.y, prev.z, prev.h) end
    if was then SetEntityInvincible(PlayerPedId(), false) end
end)

-- ====== Points d'entrée (bulle « E Zone AFK ») ======
CreateThread(function()
    local points = Config.EntryPoints or {}
    if #points == 0 then return end
    local shown = false
    while true do
        local wait = 1000
        if not inAfk then
            local pos = GetEntityCoords(PlayerPedId())
            local near
            for _, p in ipairs(points) do
                local d = #(pos - p)
                if d < (Config.PromptDistance or 15.0) then near = { p = p, d = d } break end
            end
            if near then
                wait = 0
                AfkDrawPill(near.p.x, near.p.y, near.p.z + (Config.PromptHeight or 0.6), 'E', 'Zone AFK')
                if near.d < (Config.EntryDistance or 2.0) and IsControlJustReleased(0, 38) then toggle() end
            elseif shown then
                SendNUIMessage({ action = 'hidePrompt', id = 'afk' }); shown = false
            end
        elseif shown then
            SendNUIMessage({ action = 'hidePrompt', id = 'afk' }); shown = false
        end
        Wait(wait)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    SendNUIMessage({ action = 'afkHud', show = false })
    if inAfk then SetEntityInvincible(PlayerPedId(), false) end
end)

-- faim et soif : la baisse est bloquée pendant l'AFK, sans jamais les remonter
-- (si le niveau descend sous celui de l'entrée, il est remis à ce niveau, jamais au-dessus)
afkFrozenStatus = {}
AddEventHandler('esx_status:onTick', function(data)
    if not inAfk or not Config.KeepStatus then return end
    for _, v in pairs(data or {}) do
        local keep = afkFrozenStatus[v.name]
        if keep and v.val and v.val < keep then TriggerEvent('esx_status:set', v.name, keep) end
    end
end)

-- =====================================================================
--  Montant gagné au-dessus de la tête des joueurs AFK (mis à jour chaque minute)
--  Étiquette en interface (même design que la bulle « E »), posée à une hauteur fixe
--  au-dessus du joueur : elle ne bouge pas avec les mouvements de la tête.
-- =====================================================================
local HEIGHT = 1.2   -- hauteur au-dessus des pieds du joueur (m)
local RANGE = 25.0
local tagsShown = false

local function fmtMoney(v)
    local str = tostring(math.floor(v or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (str:gsub('^ ', '')) .. ' €'
end

CreateThread(function()
    while true do
        if inAfk then
            local cam = GetFinalRenderedCamCoord()
            for _, pid in ipairs(GetActivePlayers()) do
                local ped = GetPlayerPed(pid)
                local st = Player(GetPlayerServerId(pid)).state.prlfAfk
                if st and DoesEntityExist(ped) then
                    local pos = GetEntityCoords(ped)
                    if #(pos - cam) < RANGE then
                        AfkDrawPill(pos.x, pos.y, pos.z + HEIGHT, nil, fmtMoney(st.earned),
                            { icon = { ICON_TXD, 'money_face' }, bg = { 18, 18, 20, 190 }, color = { 255, 255, 255 } })
                    end
                end
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

-- =====================================================================
--  Édition des limites (admins) : /afkzone create, E = point, X = retirer, /afkzone save
-- =====================================================================
local editing, showZone = nil, false

local function wall(a, b, h, r, g, bl, al)
    DrawLine(a.x, a.y, a.z - 0.9, b.x, b.y, b.z - 0.9, r, g, bl, 255)
    DrawLine(a.x, a.y, a.z + h, b.x, b.y, b.z + h, r, g, bl, 255)
    DrawLine(a.x, a.y, a.z - 0.9, a.x, a.y, a.z + h, r, g, bl, 255)
    DrawPoly(a.x, a.y, a.z - 0.9, b.x, b.y, b.z - 0.9, b.x, b.y, b.z + h, r, g, bl, al)
    DrawPoly(b.x, b.y, b.z + h, a.x, a.y, a.z + h, a.x, a.y, a.z - 0.9, r, g, bl, al)
    DrawPoly(b.x, b.y, b.z - 0.9, a.x, a.y, a.z - 0.9, a.x, a.y, a.z + h, r, g, bl, al)
    DrawPoly(a.x, a.y, a.z + h, b.x, b.y, b.z + h, b.x, b.y, b.z - 0.9, r, g, bl, al)
end

local function helpText(txt)
    SetTextFont(4); SetTextScale(0.0, 0.42); SetTextColour(255, 255, 255, 230); SetTextOutline()
    BeginTextCommandDisplayText('STRING'); AddTextComponentSubstringPlayerName(txt); EndTextCommandDisplayText(0.015, 0.72)
end

local function addPoint()
    local c = GetEntityCoords(PlayerPedId())
    editing[#editing + 1] = { x = c.x, y = c.y, z = c.z }
    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
end

RegisterNetEvent('prlf_afk:zoneEditDone', function() editing = nil end)
RegisterNetEvent('prlf_afk:zoneToggleShow', function() showZone = not showZone end)
RegisterNetEvent('prlf_afk:zoneEditAction', function(a)
    if not editing then return end
    if a == 'point' then addPoint()
    elseif a == 'undo' then table.remove(editing)
    elseif a == 'cancel' then editing = nil
    elseif a == 'save' then TriggerServerEvent('prlf_afk:zoneSave', editing) end
end)

RegisterNetEvent('prlf_afk:zoneEdit', function()
    editing = {}
    CreateThread(function()
        local h = Config.ZoneWallHeight or 6.0
        while editing do
            local c = GetEntityCoords(PlayerPedId())
            DisableControlAction(0, 38, true); DisableControlAction(0, 73, true)
            if IsDisabledControlJustReleased(0, 38) then addPoint() end
            if IsDisabledControlJustReleased(0, 73) and #editing > 0 then table.remove(editing) end
            for i = 1, #editing - 1 do wall(editing[i], editing[i + 1], h, 15, 90, 255, 70) end
            if #editing >= 1 then
                local l = editing[#editing]
                DrawLine(l.x, l.y, l.z, c.x, c.y, c.z, 255, 255, 255, 255)
                if #editing >= 2 then DrawLine(c.x, c.y, c.z, editing[1].x, editing[1].y, editing[1].z, 255, 200, 0, 200) end
            end
            for _, p in ipairs(editing) do
                DrawMarker(28, p.x, p.y, p.z, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.5, 15, 90, 255, 200, false, false, 2, false, nil, nil, false)
            end
            helpText(('Limites zone AFK : ~b~%d point(s)~s~   [E] point   [X] retirer   /%s save'):format(#editing, Config.ZoneCommand or 'afkzone'))
            Wait(0)
        end
    end)
end)

-- affichage des limites enregistrées (/afkzone show)
CreateThread(function()
    while true do
        if showZone and #AFK_ZONE >= 3 and not editing then
            local h = Config.ZoneWallHeight or 6.0
            for i = 1, #AFK_ZONE do wall(AFK_ZONE[i], AFK_ZONE[(i % #AFK_ZONE) + 1], h, 10, 42, 140, 60) end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

-- =====================================================================
--  PNJ d'accueil de la zone AFK
-- =====================================================================
local afkPed

local function spawnPed()
    local P = Config.Ped
    if not P or not P.Enabled or (afkPed and DoesEntityExist(afkPed)) then return end
    local model = GetHashKey(P.Model)
    RequestModel(model)
    local t = GetGameTimer() + 10000
    while not HasModelLoaded(model) and GetGameTimer() < t do Wait(50) end
    if not HasModelLoaded(model) then return end
    local c = P.Coords
    afkPed = CreatePed(4, model, c.x, c.y, c.z - 1.0, c.w, false, true)
    SetModelAsNoLongerNeeded(model)
    SetEntityHeading(afkPed, c.w)
    FreezeEntityPosition(afkPed, true)
    SetEntityInvincible(afkPed, true)
    SetBlockingOfNonTemporaryEvents(afkPed, true)
    SetPedCanRagdoll(afkPed, false)
    SetPedFleeAttributes(afkPed, 0, false)
    SetPedDiesWhenInjured(afkPed, false)
    SetPedCanBeTargetted(afkPed, false)
    if P.Anim and P.Anim.dict then
        RequestAnimDict(P.Anim.dict)
        local ta = GetGameTimer() + 5000
        while not HasAnimDictLoaded(P.Anim.dict) and GetGameTimer() < ta do Wait(50) end
        if HasAnimDictLoaded(P.Anim.dict) then
            TaskPlayAnim(afkPed, P.Anim.dict, P.Anim.name, 8.0, -8.0, -1, 1, 0.0, false, false, false)
        end
    end
end

CreateThread(function()
    local P = Config.Ped
    if not P or not P.Enabled then return end
    while true do
        local near = #(GetEntityCoords(PlayerPedId()) - vector3(P.Coords.x, P.Coords.y, P.Coords.z)) < 120.0
        if near and not inAfk then
            if not afkPed or not DoesEntityExist(afkPed) then spawnPed() end
        elseif afkPed and DoesEntityExist(afkPed) then
            DeleteEntity(afkPed); afkPed = nil -- loin ou en zone AFK : on le retire
        end
        Wait(2000)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and afkPed and DoesEntityExist(afkPed) then DeleteEntity(afkPed) end
end)

-- ====== Classement de la semaine : tableau à gauche + écran géant du mapping ======
local screen = { dui = nil, last = nil }

function AfkScreenOn()
    local S = Config.Screen or {}
    if not S.Enabled or (S.Txd or '') == '' or (S.Texture or '') == '' then return end
    if not screen.dui then
        local size = S.Size or 1024
        screen.dui = CreateDui(('nui://%s/web/apps/afk/board.html'):format(GetCurrentResourceName()), size, size)
        local handle = GetDuiHandle(screen.dui)
        local txd = CreateRuntimeTxd('prlf_afk_screen')
        CreateRuntimeTextureFromDuiHandle(txd, 'board', handle)
    end
    local dui = screen.dui
    CreateThread(function()
        -- attend que la page du classement soit prête, puis lui envoie le dernier classement
        local t = GetGameTimer() + 10000
        while screen.dui == dui and not IsDuiAvailable(dui) and GetGameTimer() < t do Wait(100) end
        if screen.dui ~= dui then return end
        if screen.last then SendDuiMessage(dui, json.encode({ action = 'board', board = screen.last })) end
        -- l'écran du mapping se charge après la téléportation : on (ré)applique le remplacement
        -- plusieurs fois les premières secondes, pour qu'il prenne dès la 1re entrée
        for _, pause in ipairs({ 0, 2000, 3000, 5000 }) do -- à 0 s, 2 s, 5 s et 10 s
            Wait(pause)
            if screen.dui ~= dui or not inAfk then return end
            RemoveReplaceTexture(S.Txd, S.Texture)
            AddReplaceTexture(S.Txd, S.Texture, 'prlf_afk_screen', 'board')
        end
    end)
end

function AfkScreenOff()
    local S = Config.Screen or {}
    if not screen.dui then return end
    RemoveReplaceTexture(S.Txd, S.Texture)
    DestroyDui(screen.dui)
    screen.dui = nil
end

RegisterNetEvent('prlf_afk:board', function(board)
    screen.last = board
    if not inAfk then return end
    -- le classement est affiché sur l'écran géant du mapping, mis à jour à chaque envoi (chaque minute)
    if not screen.dui then return AfkScreenOn() end
    SendDuiMessage(screen.dui, json.encode({ action = 'board', board = board }))
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then AfkScreenOff() end
end)

-- =====================================================================
--  « Ne pars pas ! » : incitation à passer en zone AFK au moment de quitter le jeu
-- =====================================================================
local function nightEarnings(hours)
    local total, base, step, maxM = 0, Config.BaseHourly or 1000, Config.StepPerHour or 0.25, Config.MaxMultiplier or 3.0
    for h = 0, hours - 1 do total = total + base * math.min(maxM, 1.0 + step * h) end
    return math.floor(total)
end

CreateThread(function()
    local Q = Config.QuitPromo or {}
    if not Q.Enabled then return end
    local shown = false
    local promo = {
        night = nightEarnings(Q.NightHours or 13), hours = Q.NightHours or 13,
        base = Config.BaseHourly or 1000, max = Config.MaxMultiplier or 3.0,
        maxHourly = math.floor((Config.BaseHourly or 1000) * (Config.MaxMultiplier or 3.0)),
        top = ((Config.Weekly or {}).Rewards or {})[1] or 0, payHour = (Config.Weekly or {}).PayHour or 20,
    }
    while true do
        local wait = 250
        -- écran « Retourner sous Windows » (et autres messages de confirmation du jeu)
        local warning = IsWarningMessageActive() and not inAfk
        if warning and not shown then
            SendNUIMessage({ action = 'afkQuitPromo', show = true, promo = promo })
            shown = true
        elseif not warning and shown then
            SendNUIMessage({ action = 'afkQuitPromo', show = false })
            shown = false
        end
        Wait(wait)
    end
end)
