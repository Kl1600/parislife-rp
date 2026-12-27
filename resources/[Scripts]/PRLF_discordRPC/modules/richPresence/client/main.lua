Core.RegisterModule("richPresence", "client")

if Config.Discord.Enabled then
    Citizen.CreateThread(function()
        while true do
            SetDiscordAppId(Config.Discord.AppId)

            SetDiscordRichPresenceAsset(Config.Discord.Asset)
            SetDiscordRichPresenceAssetText(Config.Discord.AssetText)
            SetDiscordRichPresenceAssetSmall(Config.Discord.SmallAsset)
            SetDiscordRichPresenceAssetSmallText(Config.Discord.SmallAssetText)

            for i, button in ipairs(Config.Discord.Buttons) do
                if i <= 2 then
                    SetDiscordRichPresenceAction(i - 1, button.label, button.url)
                end
            end

            local playerName = GetPlayerName(PlayerId())
            local playerCount = GlobalState.onlineCount or 0
            local maxClients = GetConvarInt("sv_maxclients", 2024)

            SetRichPresence(string.format("%s - %s/%s joueurs", playerName, playerCount, maxClients))

            Citizen.Wait(Config.Discord.UpdateInterval)
        end
    end)
end
