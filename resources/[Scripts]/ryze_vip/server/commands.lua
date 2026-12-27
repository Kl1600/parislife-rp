RegisterCommand("fivem", function(source, args, raw)
	local fivem = false
  	for k,v in pairs(GetPlayerIdentifiers(source)) do
		if string.sub(v, 1, string.len("fivem:")) == "fivem:" then
			fivem = v
		end
	end

	if fivem then
		TriggerClientEvent("ryze_vip:notify", source, "Le numéro de votre compte FiveM est: "..fivem)
	else
		TriggerClientEvent("ryze_vip:notify", source, "~r~Votre compte FiveM n'est pas lié ! (Lors de l'achat de votre VIP vous recevrez rien !)")
	end
end)

RegisterCommand("vip", function(source, args, raw)
	if source then
		local vip = GetVip(source)
		if vip then
			TriggerClientEvent("ryze_vip:notify", source, "Vous avez un VIP de type: "..vip.type.." jusqu'au "..os.date("%d/%m/%Y à %H:%M:%S", vip.expiration).." !")
		else
			TriggerClientEvent("ryze_vip:notify", source, "Vous n'avez pas de VIP!")
		end
	end
end)

print("[Ryze VIP] - Load Commands File")

-- =====================================================================
--  ParislifeRP : /givevip <type> <id> — donne un VIP de 30 jours
--  À taper dans la console txAdmin (ou par un admin autorisé) :
--    givevip secret 12          -> joueur connecté avec l'ID serveur 12
--    givevip secret+ 17788688   -> compte FiveM 17788688 (même hors ligne)
--  Types : gold, diamant (ou diamond), secret, secret+ (ou secrett)
-- =====================================================================
local GIVEVIP_DAYS = 30

local TYPES = {
    gold = "gold",
    diamant = "diamond", diamond = "diamond",
    secret = "secret",
    ["secret+"] = "secrett", secrett = "secrett", secretplus = "secrett", ["secret_plus"] = "secrett",
}
local LABELS = { gold = "GOLD", diamond = "DIAMOND", secret = "SECRET", secrett = "SECRET+" }

local function Reply(source, msg)
    if source == 0 then
        print("[givevip] " .. msg)
    else
        TriggerClientEvent("ryze_vip:notify", source, msg)
    end
end

RegisterCommand("givevip", function(source, args)
    local vipType = TYPES[string.lower(args[1] or "")]
    local target = args[2]

    if not vipType or not target then
        return Reply(source, "Utilisation : givevip <gold|diamant|secret|secret+> <ID serveur ou numéro FiveM>")
    end

    target = target:gsub("^fivem:", "")
    local playerId = tonumber(target)
    local fivemNumber

    -- 1) ID serveur d'un joueur connecté
    if playerId and GetPlayerName(playerId) then
        local fivemID = GetFiveId(playerId)
        if not fivemID then
            return Reply(source, ("Le joueur %s (%s) n'a pas lié son compte FiveM : impossible de lui donner un VIP.")
                :format(GetPlayerName(playerId), playerId))
        end
        fivemNumber = fivemID:gsub("^fivem:", "")
    else
        -- 2) sinon : numéro de compte FiveM (joueur hors ligne)
        if not target:match("^%d+$") then
            return Reply(source, "ID invalide : mets l'ID serveur d'un joueur connecté ou son numéro FiveM.")
        end
        fivemNumber = target
        playerId = nil
        -- si ce compte FiveM est connecté, on récupère son ID pour la récompense et le message
        for _, id in ipairs(GetPlayers()) do
            if GetFiveId(id) == "fivem:" .. fivemNumber then playerId = tonumber(id) break end
        end
    end

    -- même traitement que la commande d'origine « RyzeVIP add » (SQL, récompense, messages)
    ExecuteCommand(("RyzeVIP add %d %s %s %s"):format(GIVEVIP_DAYS, vipType, fivemNumber, playerId and tostring(playerId) or ""))

    Reply(source, ("VIP %s donné pour %d jours à fivem:%s%s (jusqu'au %s).")
        :format(LABELS[vipType], GIVEVIP_DAYS, fivemNumber,
            playerId and (" — " .. (GetPlayerName(playerId) or "?") .. " [" .. playerId .. "]") or " (hors ligne)",
            os.date("%d/%m/%Y à %H:%M", os.time() + GIVEVIP_DAYS * 86400)))
end, true) -- réservé à la console et aux admins autorisés (ace « command.givevip »)
