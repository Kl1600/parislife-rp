local _ENV = PRLF2_Env('ratelimit') -- PRLF_Core2 : environnement isolé (weapon_event_ratelimit)
local ratelimit = {}
local blocked = {}

local WINDOW_MS = 500
local MAX_EVENTS = 10

-- armes qui ne comptent pas dans l'anti-spam (le gaz du lgcougar envoie
-- beaucoup de petits dégâts d'affilée, ce n'est pas un exploit)
local IGNORED_WEAPONS = {}
for _, name in ipairs({ 'WEAPON_LGCOUGAR' }) do
    local h = GetHashKey(name)
    IGNORED_WEAPONS[h] = true
    IGNORED_WEAPONS[h % 4294967296] = true -- même hash en version non signée
end

AddEventHandler('weaponDamageEvent', function(sender, data)
    if blocked[sender] then
        CancelEvent()
        return
    end

    if data and IGNORED_WEAPONS[data.weaponType] then
        return
    end

    local now = GetGameTimer()
    local data = ratelimit[sender]

    if not data or (now - data.startTime) > WINDOW_MS then
        ratelimit[sender] = {
            count = 1,
            startTime = now
        }
        return
    end

    data.count = data.count + 1

    if data.count > MAX_EVENTS then
        CancelEvent()

        blocked[sender] = true

        print(('[weapon_event_ratelimit] Dropping player %s for excessive weaponDamageEvent spam (%s events in %sms).')
            :format(sender, data.count, WINDOW_MS))

        DropPlayer(sender, 'Crash exploit')
        return
    end
end)

AddEventHandler('playerDropped', function()
    local src = source

    ratelimit[src] = nil

    SetTimeout(10000, function()
        blocked[src] = nil
    end)
end)
PRLF2_Done('ratelimit') -- PRLF_Core2 : fichier chargé jusqu'au bout
