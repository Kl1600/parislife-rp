--[[
    Paper UI Feature
]]

---@param title? string
---@param description? string
---@param title? string
---@param description? string
function lib.showPaper(title, description)
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'showPaper',
        data = {
            title = title,
            description = description
        }
    })
end

function lib.hidePaper()
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'hidePaper'
    })
end

RegisterNUICallback('closePaper', function(_, cb)
    lib.hidePaper()
    cb(1)
end)
