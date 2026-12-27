--[[
    Taskbar UI Feature
]]

---@param title string
---@param description? string
---@param position? 'top-center' | 'bottom-center' | 'left-center' | 'right-center'
function lib.showTaskbar(title, description, position)
    SendNUIMessage({
        action = 'showTaskbar',
        data = {
            title = title,
            description = description,
            position = position
        }
    })
end

function lib.hideTaskbar()
    SendNUIMessage({
        action = 'hideTaskbar'
    })
end
