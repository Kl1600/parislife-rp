local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module
if not PRLF_Core.IsEnabled("boutique") then return end

-- =====================================================================
--  RÉCOMPENSE DU JOUR : roue gratuite, 1 tour par jour et par joueur
--  Tout est décidé par le serveur (gain, date, série) : impossible à tricher.
--  Sauvegarde : KVP de la ressource (aucune table SQL à créer).
-- =====================================================================
local busy = {}

local function DayKey(offsetDays)
    return os.date('%Y-%m-%d', os.time() + (offsetDays or 0) * 86400)
end

local function SecondsToMidnight()
    local t = os.date('*t')
    local midnight = os.time({ year = t.year, month = t.month, day = t.day + 1, hour = 0, min = 0, sec = 0 })
    return math.max(0, midnight - os.time())
end

local function LoadState(identifier)
    local raw = GetResourceKvpString('boutique_daily:' .. identifier)
    local state = raw and json.decode(raw) or {}
    return { last = state.last, streak = tonumber(state.streak) or 0 }
end

local function SaveState(identifier, state)
    SetResourceKvp('boutique_daily:' .. identifier, json.encode(state))
end

-- Série affichée : on la remet à zéro si un jour a été raté
local function CurrentStreak(state)
    if state.last == DayKey(0) or state.last == DayKey(-1) then
        return state.streak
    end
    return 0
end

local function PickSegment()
    local segs = Boutique.Daily.segments

    -- 1) gains rares à pourcentage fixe (ex : VIP à 0.01 %)
    for i, s in ipairs(segs) do
        if s.chance and math.random() * 100 < s.chance then return i, s end
    end

    -- 2) sinon tirage pondéré parmi les gains normaux
    local total = 0
    for _, s in ipairs(segs) do
        if not s.chance then total = total + (s.weight or 1) end
    end
    local roll = math.random() * total
    local lastNormal
    for i, s in ipairs(segs) do
        if not s.chance then
            lastNormal = i
            roll = roll - (s.weight or 1)
            if roll <= 0 then return i, s end
        end
    end
    return lastNormal, segs[lastNormal]
end

local function GiveDailyVip(source, identifier, segment)
    local given = false
    if type(Boutique.Daily.GiveVip) == 'function' then
        local ok, res = pcall(Boutique.Daily.GiveVip, source, identifier, segment.vip, segment.days or 30)
        given = ok and res ~= false
        if not ok then print(('[Boutique] Erreur GiveVip : %s'):format(res)) end
    end
    if SendToDiscord then
        SendToDiscord('coins', '🎰 JACKPOT - Récompense du jour',
            ('**Joueur :** %s (%s)\n**Gain :** %s (%d jours)\n%s')
                :format(GetPlayerName(source) or '?', identifier, segment.label or segment.vip, segment.days or 30,
                    given and 'VIP donné automatiquement.' or '⚠️ **À donner manuellement par un staff.**'),
            '15158332')
    end
    return given
end

lib.callback.register('boutique:dailyStatus', function(source)
    if not Boutique.Daily or not Boutique.Daily.enabled then return { enabled = false } end
    local identifier = GetIdentifier(source)
    if not identifier then return { enabled = false } end

    local state = LoadState(identifier)
    local spunToday = state.last == DayKey(0)
    return {
        enabled = true,
        canSpin = not spunToday,
        nextIn = spunToday and SecondsToMidnight() or 0,
        streak = CurrentStreak(state),
        streakDays = Boutique.Daily.streakDays or 7,
        multiplier = Boutique.Daily.streakMultiplier or 1,
    }
end)

lib.callback.register('boutique:dailySpin', function(source)
    if not Boutique.Daily or not Boutique.Daily.enabled then return { ok = false } end
    local identifier = GetIdentifier(source)
    if not identifier or busy[identifier] then return { ok = false } end
    busy[identifier] = true

    local state = LoadState(identifier)
    if state.last == DayKey(0) then
        busy[identifier] = nil
        return { ok = false, reason = 'already' }
    end

    local row = ExecuteSql('SELECT points FROM boutique WHERE citizenID = @id', { ['@id'] = identifier })
    if not row or not row[1] then
        busy[identifier] = nil
        return { ok = false, reason = 'account' }
    end

    -- Série : +1 si le joueur a tourné hier, sinon on recommence à 1
    local days = Boutique.Daily.streakDays or 7
    local streak = (state.last == DayKey(-1)) and (state.streak + 1) or 1
    if streak > days then streak = 1 end
    local bonus = streak == days

    local index, segment = PickSegment()

    -- Jackpot VIP
    if segment.vip then
        SaveState(identifier, { last = DayKey(0), streak = streak })
        busy[identifier] = nil
        local given = GiveDailyVip(source, identifier, segment)
        return {
            ok = true, index = index, vip = segment.label or segment.vip, days = segment.days or 30,
            given = given, streak = streak, streakDays = days, nextIn = SecondsToMidnight(),
        }
    end

    local amount = math.floor(segment.coins * (bonus and (Boutique.Daily.streakMultiplier or 1) or 1))

    local before = tonumber(row[1].points) or 0
    local after = before + amount
    ExecuteSql('UPDATE boutique SET points = points + @amount WHERE citizenID = @id', { ['@amount'] = amount, ['@id'] = identifier })

    SaveState(identifier, { last = DayKey(0), streak = streak })
    busy[identifier] = nil

    TriggerClientEvent('ReceivePlayerCredit', source, after)
    if SendToDiscord then
        SendToDiscord('coins', 'Récompense du jour',
            ('**Joueur :** %s (%s)\n**Gain :** %d GoldCoins%s\n**Série :** %d/%d\n**Solde :** %d → %d')
                :format(GetPlayerName(source) or '?', identifier, amount, bonus and ' (bonus de série)' or '', streak, days, before, after),
            '15844367')
    end

    return {
        ok = true, index = index, coins = amount, base = segment.coins, bonus = bonus,
        streak = streak, streakDays = days, nextIn = SecondsToMidnight(),
    }
end)
