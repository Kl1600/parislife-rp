-- =====================================================================
--  ParislifeRP : onglet « Événements » réservé au Fondateur
--  Lance les événements automatiques de PRLF_Core (Brinks, camion blindé)
--  à l'emplacement de son choix.
-- =====================================================================
local FOUNDER_GROUPS = { f = true } -- groupes wolf-admin autorisés (f = Fondateur)

local presets, active = {}, {}
local loadError, loading = nil, false

function IsFounder()
    return my_data and FOUNDER_GROUPS[my_data.group] == true
end

function RefreshFounderEvents()
    loading = true
    ESX.TriggerServerCallback('WolfAdmin:founderEvents:get', function(data)
        data = data or {}
        presets = data.presets or {}
        active = data.active or {}
        loadError = data.error
        loading = false
    end)
end

local function StreetName(x, y, z)
    local s1, s2 = GetStreetNameAtCoord(x, y, z)
    local name = GetStreetNameFromHashKey(s1)
    local zone = GetLabelText(GetNameOfZone(x, y, z))
    if zone and zone ~= "" and zone ~= "NULL" then
        return (name ~= "" and (name .. ", ") or "") .. zone
    end
    return name ~= "" and name or ("%.0f, %.0f"):format(x, y)
end

local function Fmt(sec)
    sec = math.floor(tonumber(sec) or 0)
    return ("%02d:%02d"):format(math.floor(sec / 60), sec % 60)
end

local selectedPreset = nil

local function Launch(mode, locIdx)
    if not selectedPreset then return end
    TriggerServerEvent('WolfAdmin:founderEvents:start', selectedPreset.index, mode, locIdx)
    SetTimeout(1500, RefreshFounderEvents)
    RageUI.GoBack()
end

-- Liste de tous les événements : un clic -> choix de l'emplacement
function FounderEventsMenu()
    if #presets == 0 and not loading and not loadError then RefreshFounderEvents() end
    if not IsFounder() then
        RageUI.Separator("~r~Réservé au Fondateur")
        return
    end

    if #active > 0 then
        RageUI.Separator("~r~Événement en cours")
        for _, ev in ipairs(active) do
            RageUI.Button(("%s ~s~(%s restant)"):format(ev.label, Fmt(ev.remaining)),
                "Entrée : arrêter l'événement (GPS posé sur sa position).", { RightLabel = "~r~Arrêter" }, true, {
                    onSelected = function()
                        if ev.x then SetNewWaypoint(ev.x, ev.y) end
                        TriggerServerEvent('WolfAdmin:founderEvents:stop', ev.id)
                        SetTimeout(500, RefreshFounderEvents)
                    end
                })
        end
    end

    RageUI.Separator("~b~Événements disponibles")
    if loading then
        RageUI.Separator("~c~Chargement...")
    elseif loadError then
        RageUI.Separator("~r~Impossible de charger les événements")
        RageUI.Button("~o~Pourquoi ?", loadError, {}, true, {})
    elseif #presets == 0 then
        RageUI.Separator("~o~Aucun événement configuré")
    end
    for _, p in ipairs(presets) do
        RageUI.Button(p.label,
            ("Récompense : %s €  ·  Durée : %d min\nClique pour choisir l'emplacement."):format(tostring(p.reward or 0), tonumber(p.duration) or 0),
            { RightLabel = (#active == 0) and "→→" or "~c~en cours" }, #active == 0, {
                onSelected = function() selectedPreset = p end
            }, menu_founder_events_loc)
    end

    RageUI.Button("~g~Actualiser", nil, {}, true, { onSelected = RefreshFounderEvents })
end

-- Choix de l'emplacement : un clic lance directement l'événement
function FounderEventsLocationMenu()
    if not IsFounder() or not selectedPreset then return end
    RageUI.Separator(("~b~%s"):format(selectedPreset.label))

    RageUI.Button("🎲 Emplacement aléatoire", "Un des lieux configurés, au hasard.", { RightLabel = "▶" }, true, {
        onSelected = function() Launch("random") end
    })
    RageUI.Button("📍 Ma position", "L'événement se lance là où tu te trouves.", { RightLabel = "▶" }, true, {
        onSelected = function() Launch("coords") end
    })

    if #(selectedPreset.locations or {}) > 0 then
        RageUI.Separator("Lieux configurés")
    end
    for i, l in ipairs(selectedPreset.locations or {}) do
        RageUI.Button(("Lieu %d : %s"):format(i, StreetName(l.x, l.y, l.z)),
            "Entrée : lancer ici.", { RightLabel = "▶" }, true, {
                onActive = function() end,
                onSelected = function() Launch("location", l.index) end
            })
    end
end
