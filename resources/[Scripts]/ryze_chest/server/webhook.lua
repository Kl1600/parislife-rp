
local Webhooks = {
    ["chest_create"] = 'log_parislife',
    ["chest_delete"] = 'log_parislife',
    ["chest_admin"] = 'log_parislife',
    ["chest_code"] = 'log_parislife',
    ["chest_open"] = 'log_parislife'
}

function SendWebhook(webhookType, title, description, color, fields)
    local webhook = Webhooks[webhookType]
    if not webhook then return end

    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["color"] = color or 65280,
            ["fields"] = fields,
            ["footer"] = {["text"] = os.date("%d/%m/%Y %H:%M:%S")}
        }
    }

    exports.PRLF_Logs:Post(webhook, function(err, text, headers) end, 'POST', json.encode({embeds = embed}), {['Content-Type'] = 'application/json'})
end