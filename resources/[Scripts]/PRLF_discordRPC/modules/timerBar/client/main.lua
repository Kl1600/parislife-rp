Core.RegisterModule("TimerBars", "client")

TimerBars = {}
TimerBars.__index = TimerBars
local open = false
local cache = {}

function TimerBars:create(type)
    local self = setmetatable({}, TimerBars)

    self.id = Utils.generateUuid()
    self.type = type
    self.title = ""

    table.insert(cache, self)

    if type == "progress" then
        self.value = 0
    elseif type == "checkpoints" then
        self.checkpoints = {}
    elseif type == "text" then
        self.value = ""
        self.titleColor = "white"
        self.valueColor = "white"
    end

    return self
end

function TimerBars:set(name, value)
    self[name] = value
end

function TimerBars:destroy()
    for i, timerBar in ipairs(cache) do
        if (timerBar.id == self.id) then
            table.remove(cache, i)
        end
    end
end

cache = {
--[[     {
        id = "maptime",
        type = "text",
        title = "MAP TIME",
        value = "00:08"
    },
    {
        id = "title3",
        type = "text",
        title = "title3",
        value = "text"
    },
    {
        id = "bases",
        type = "checkpoints",
        title = "BASES",
        checkpoints = {
            { active = true },
            { active = true },
            { active = true },
            { active = false }
        }
    },
    {
        id = "capturing",
        type = "progress",
        title = "CAPTURING",
        value = 65
    } ]]
}

local function reverseTable(t)
    local reversed = {}
    for i = #t, 1, -1 do
        reversed[#reversed + 1] = t[i]
    end
    return reversed
end

CreateThread(function()
    Wait(2000)
    while true do
        if (#cache > 0) then
            if not open then
                SendNUIMessage({ action = "openTimer" })
                open = true
            end

            SendNUIMessage({
                action = "updateTimer",
                timerBars = reverseTable(cache)
            })
        else
            if open then
                SendNUIMessage({ action = "close" })
                open = false
            end
        end

        Wait(#cache > 0 and 0 or 750)
    end
end)