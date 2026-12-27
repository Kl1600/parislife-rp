
local Webhooks = {
    ["chest_create"] = "https://discord.com/api/webhooks/1334292271755038770/eF4t2kVncnW1teB6MzELMA-BLL-u8TEnlmx3aHGehPn6sjzb0gkWixZ0DAAEAax9OMq1",
    ["chest_delete"] = "https://discord.com/api/webhooks/1334292271755038770/eF4t2kVncnW1teB6MzELMA-BLL-u8TEnlmx3aHGehPn6sjzb0gkWixZ0DAAEAax9OMq1",
    ["chest_admin"] = "https://discord.com/api/webhooks/1334292271755038770/eF4t2kVncnW1teB6MzELMA-BLL-u8TEnlmx3aHGehPn6sjzb0gkWixZ0DAAEAax9OMq1",
    ["chest_code"] = "https://discord.com/api/webhooks/1334292271755038770/eF4t2kVncnW1teB6MzELMA-BLL-u8TEnlmx3aHGehPn6sjzb0gkWixZ0DAAEAax9OMq1",
    ["chest_open"] = "https://discord.com/api/webhooks/1334292271755038770/eF4t2kVncnW1teB6MzELMA-BLL-u8TEnlmx3aHGehPn6sjzb0gkWixZ0DAAEAax9OMq1"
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

    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({embeds = embed}), {['Content-Type'] = 'application/json'})
end