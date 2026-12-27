---Gets the specified job object data
---@param jobName string
---@return xJob?
function ESX.GetJob2(jobName) ---@diagnostic disable-line: duplicate-set-field
    return GlobalState["Jobs2"]?[jobName]
end

---Gets all of the job objects
---@return table<string, xJob>
function ESX.GetJobs2() ---@diagnostic disable-line: duplicate-set-field
    return GlobalState["Jobs2"]
end

ESX.RegisterSafeEvent("esx:setJob2", function(value)
    TriggerEvent("esx:setJob2", value.currentJob, value.lastJob)
end)

ESX.RegisterSafeEvent("esx:setDuty2", function(value)
    TriggerEvent("esx:setDuty2", value.duty)
end)

AddEventHandler("esx:setJob2", function(job)
    ESX.SetPlayerData("job2", job)
end)
