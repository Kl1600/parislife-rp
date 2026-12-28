-- ParislifeRP : les liens des logs staff sont dans server.cfg (set prlf_logs_<salon> "URL")
local function prlfLog(name)
    local url = GetConvar('prlf_logs_' .. name, '')
    if url == '' then return "https://discord.com/api/webhooks/" end -- = log désactivé
    return url
end

-- Webhook for instapic posts, recommended to be a public channel
INSTAPIC_WEBHOOK = "https://discord.com/api/webhooks/1342713376014340126/xKawfKHJVhhU3woJvIt073n_FlEWiyfhTZXuizaklu9iLooNFs6d7DOj338ibLjfuO0T"
-- Webhook for birdy posts, recommended to be a public channel
BIRDY_WEBHOOK = "https://discord.com/api/webhooks/1342713376014340126/xKawfKHJVhhU3woJvIt073n_FlEWiyfhTZXuizaklu9iLooNFs6d7DOj338ibLjfuO0T"

-- Discord webhook or API key for server logs
-- We recommend Fivemanage for logs
-- Use code "LBPHONE25" at https://refer.fivemanage.com/lb for 25% off forever
-- Affiliate link - purchases made through this link will give us a commission at no extra cost to you
LOGS = {
    Default = prlfLog('telephone'), -- set to false to disable
    Calls = prlfLog('telephone'),
    Messages = prlfLog('telephone'),
    InstaPic = prlfLog('telephone'),
    Birdy = "https://discord.com/api/webhooks/",
    YellowPages = "https://discord.com/api/webhooks/",
    Marketplace = "https://discord.com/api/webhooks/",
    Mail = "https://discord.com/api/webhooks/",
    Wallet = "https://discord.com/api/webhooks/",
    DarkChat = prlfLog('telephone'),
    Services = "https://discord.com/api/webhooks/",
    Crypto = "https://discord.com/api/webhooks/",
    Trendy = "https://discord.com/api/webhooks/",
    Uploads = "https://discord.com/api/webhooks/" -- all camera uploads will go here
}

DISCORD_TOKEN = nil -- you can set a discord bot token here to get the players discord avatar for logs

-- Set your API keys for uploading media here.
-- Please note that the API key needs to match the correct upload method defined in Config.UploadMethod.
-- The default and recommended upload method is Fivemanage
-- Use code "LBPHONE25" at https://refer.fivemanage.com/lb for 25% off forever
-- Affiliate link - purchases made through this link will give us a commission at no extra cost to you
-- A video tutorial for how to set up Fivemanage can be found here: https://www.youtube.com/watch?v=y3bCaHS6Moc
API_KEYS = {
    Video = "2gNPmMtCQL22nnxcfcVtKHpcBVuktLaI",
    Image = "2gNPmMtCQL22nnxcfcVtKHpcBVuktLaI",
    Audio = "2gNPmMtCQL22nnxcfcVtKHpcBVuktLaI",
}

-- Here you can set your credentials for Config.DynamicWebRTC
-- This is needed if video calls or InstaPic live streams are not working
-- You can get your credentials from https://dash.cloudflare.com/?to=/:account/realtime/turn/overview
WEBRTC = {
    TokenID = nil,
    APIToken = nil,
}
