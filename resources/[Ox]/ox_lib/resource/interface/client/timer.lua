--[[
    Timer UI Feature
]]

---@param duration number
---@param title? string
---@param type? 'up' | 'down'
---@param position? 'top-center' | 'bottom-center' | 'left-center' | 'right-center'
function lib.showTimer(duration, title, type, position)
    SendNUIMessage({
        action = 'showTimer',
        data = {
            duration = duration,
            title = title,
            type = type,
            position = position
        }
    })
end

function lib.hideTimer()
    SendNUIMessage({
        action = 'hideTimer'
    })
end
