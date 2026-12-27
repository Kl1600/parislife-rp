            

-- Set your API keys for uploading media here.
-- Please note that the API key needs to match the correct upload method defined in Config.UploadMethod.
-- The default upload method is Fivemanage
-- You can get your API keys from https://fivemanage.com/
-- Use code LBPHONE10 for 10% off on Fivemanage
-- A video tutorial for how to set up Fivemanage can be found here: https://www.youtube.com/watch?v=y3bCaHS6Moc
API_KEYS = {
    Video = "2gNPmMtCQL22nnxcfcVtKHpcBVuktLaI",
    Image = "2gNPmMtCQL22nnxcfcVtKHpcBVuktLaI",
    Audio = "2gNPmMtCQL22nnxcfcVtKHpcBVuktLaI",
}

-- Discord webhook or API key for server logs
-- We recommend https://fivemanage.com/ for logs. Use code "LBLOGS" for 20% off the Logs Pro plan.
LOG_WEBHOOKS = {
    Default = "https://discord.com/api/webhooks/1522305420381786291/lbpKtWMpsie3LEwd7CSOJqVF6heojWXm5_eOf7n2m3KX4hSbKLl4PMBipqTZK4h7ZFdv", -- set to false to disable
    Police = "https://discord.com/api/webhooks/1522305513709371412/wFm245dxQ9_iNbuslYgjLzWpGYZSlUzMPwFWj9VxmZqbguazQludkVkZIK9g0uVc4nBJ",
    Ambulance = "https://discord.com/api/webhooks/1522305612854067271/SMRqnj3SFCtO-MKKDfOJiPq1FIjnZNeYoYZHdY0teHK3onGZ3HIME9hVYb-mbw_Ijdo6",
    Dispatch = "https://discord.com/api/webhooks/1522305676100112415/6YOOSxsqssTGa-dcOWBhtC3w-S9MjZv1GPN7V79iP8rxCh0b-0sUkI6EppxjNgR1Ws24"
}

DISCORD_TOKEN = nil -- you can set a discord bot token here to get the players discord avatar for logs

-- Here you can set your credentials for Config.DynamicWebRTC
-- You can get your credentials from https://dash.cloudflare.com/?to=/:account/realtime/turn/overview
WEBRTC = {
    TokenID = nil,
    APIToken = nil,
}