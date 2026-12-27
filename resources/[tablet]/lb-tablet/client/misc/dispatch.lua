local dispatches = {}
local controls = {
  "NotificationUp",
  "NotificationDown",
  "NotificationDismiss",
  "NotificationView",
  "NotificationRespond",
  "NotificationExpand"
}
local dispatchVisible = true
local dutyDispatchVisible = true
local currentDispatchJob = nil
local dismissedDispatches = {}

function DismissDispatch(id)
  local dispatch = dispatches[id]
  if not dispatch then
    debugprint("DismissDispatch: No dispatch found with id", id)
    return
  end

  if dispatch.blip and dispatch.blip.handle then
    RemoveBlip(dispatch.blip.handle)
  end

  dismissedDispatches[id] = true
end

ReactCallback("Dispatch", function(data)
  local action = data.action

  if action == "respondDispatch" then
    if data.id then
      local dispatch = dispatches[data.id]
      if dispatch then
        RespondToDispatch(dispatch)
      end
    else
      debugprint("Invalid dispatch id for respond", data.id)
    end
    return "ok"
  elseif action == "deleteDispatch" then
    return AwaitCallback("deleteDispatch", data.id)
  elseif action == "clearDispatches" then
    if data.removeForEveryone then
      return AwaitCallback("clearDispatches")
    else
      RemoveAllDispatches()
      return true
    end
  elseif action == "dismissDispatch" then
    if data.id then
      DismissDispatch(data.id)
    end
    return "ok"
  end
end)

function GetDispatchControls()
  local dispatchControls = {}
  for i = 1, #controls do
    local controlName = controls[i]
    local bindData = Config.KeyBinds[controlName] and Config.KeyBinds[controlName].bindData
    if bindData then
      local instructionalButton = GetControlInstructionalButton(0, bindData.hash, true)
      local prefix = string.sub(instructionalButton, 1, 2)
      if prefix == "b_" then
        dispatchControls[controlName] = GetInstructionalButtonName(instructionalButton)
      elseif prefix == "t_" then
        dispatchControls[controlName] = string.sub(instructionalButton, 3)
      end
    end
  end
  return dispatchControls
end

function SendDispatchControls()
  SendReactMessage("dispatch:setControls", GetDispatchControls())
end

function UpdateDispatchZIndex()
  if not Config.DispatchUpdateZIndex then
    debugprint("Config.DispatchUpdateZIndex is false, not updating z-index")
    return
  end

  if TabletOpen then
    debugprint("Tablet is open, already has high z-index")
    return
  end

  if not SetNuiZindex then
    debugprint("SetNuiZindex does not exist")
    return
  end

  if dispatchVisible then
    debugprint("Dispatch is visible; setting z-index to 99")
    SetNuiZindex(99)
  else
    debugprint("Dispatch not visible & tablet not open; setting z-index to 0")
    SetNuiZindex(0)
  end
end

function CreateDispatchBlip(dispatch)
  if not Config.DispatchBlip.Enabled then return end
  if dispatch.blip == false then return end
  if dispatch.blip == nil and not Config.DispatchBlip.Default then return end

  if not IsOnDuty() then
    if dispatch.blip and dispatch.blip.handle then
      RemoveBlip(dispatch.blip.handle)
    end
    return
  end

  if not dispatch.blip then
    dispatch.blip = {}
  end

  local sprite = dispatch.blip.sprite or Config.DispatchBlip.Default.Sprite
  local color = dispatch.blip.color or Config.DispatchBlip.Default.Color
  local label = dispatch.blip.label or Config.DispatchBlip.Default.Label
  local size = dispatch.blip.size or Config.DispatchBlip.Default.Size
  local shortRange = dispatch.blip.shortRange or Config.DispatchBlip.Default.ShortRange

  local coords = dispatch.location.coords
  local formattedLabel = FormatString(label, {
    dispatch_title = dispatch.title,
    id = dispatch.id,
    priority = dispatch.priority
  })

  dispatch.blip.handle = CreateBlip(vector2(coords.x, coords.y), sprite, color, formattedLabel, size, shortRange)
end

function AddDispatchInternal(dispatch)
  dispatches[dispatch.id] = dispatch
  CreateDispatchBlip(dispatch)
  SendDispatchControls()
  SendReactMessage("dispatch:add", dispatch)
  UpdateDispatchZIndex()
  debugprint("Dispatch: Added dispatch", dispatch.id, dispatch.title)
end

function UpdateDispatchInternal(dispatch)
  if not dispatches[dispatch.id] then
    debugprint("Old dispatch not found", dispatch.id)
    return
  end

  if dismissedDispatches[dispatch.id] then
    debugprint("Dispatch is dismissed, not updating", dispatch.id)
    return
  end

  local oldDispatch = dispatches[dispatch.id]
  if oldDispatch and oldDispatch.blip and oldDispatch.blip.handle then
    RemoveBlip(oldDispatch.blip.handle)
  end

  dispatches[dispatch.id] = dispatch
  CreateDispatchBlip(dispatch)
  SendDispatchControls()
  SendReactMessage("dispatch:update", dispatch)
end

function RemoveDispatchInternal(id)
  local dispatch = dispatches[id]
  if not dispatch then return end

  if dispatch.blip and dispatch.blip.handle then
    RemoveBlip(dispatch.blip.handle)
  end

  dispatches[id] = nil
  dismissedDispatches[id] = nil
  SendReactMessage("dispatch:remove", id)
end

RegisterNetEvent("tablet:addDispatch", function(dispatch)
  if Config.DispatchEnabled == false then
    debugprint("tablet:addDispatch - Config.DispatchEnabled is set to false")
    return
  end

  if currentDispatchJob ~= dispatch.job then
    debugprint("Not adding dispatch as job is different", currentDispatchJob, dispatch.job)
    return
  end

  AddDispatchInternal(dispatch)
end)

RegisterNetEvent("tablet:updateDispatch", function(dispatch)
  if currentDispatchJob ~= dispatch.job then
    debugprint("Not updating dispatch as job is different")
    return
  end

  UpdateDispatchInternal(dispatch)
end)

RegisterNetEvent("tablet:removeAllDispatches", function(job)
  if currentDispatchJob ~= job then
    debugprint("Not removing all dispatches as job is different", currentDispatchJob, job)
    return
  end

  RemoveAllDispatches()
end)

RegisterNetEvent("tablet:removeDispatch", function(id)
  RemoveDispatchInternal(id)
end)

function ToggleDispatchVisible(visible)
  dispatchVisible = (visible == true)

  if dutyDispatchVisible then
    SendReactMessage("dispatch:toggleDispatch", dispatchVisible)
    UpdateDispatchZIndex()
  else
    debugprint("Dispatch is not visible as dutyDispatchVisible is false")
  end
end

exports("ToggleDispatchVisible", ToggleDispatchVisible)

exports("IsDispatchVisible", function()
  return dispatchVisible
end)

function RemoveAllDispatches()
  debugprint("Removing all dispatches")
  for id, dispatch in pairs(dispatches) do
    RemoveDispatchInternal(id)
  end
end

function RefreshAllDispatches()
  local newJob = nil
  local fetchedDispatches = {}

  local jobObj = GetJob()
  local jobName = (type(jobObj) == "table" and jobObj.name) or (type(jobObj) == "string" and jobObj) or nil

  if IsPolice() then
    local perms = GetPermissions("Police")
    if not (perms and perms.dispatch and perms.dispatch.view == false) then
      newJob = jobName or "police"
      fetchedDispatches = AwaitCallback("police:getDispatches") or {}
      debugprint("Dispatch: RefreshAllDispatches - newJob = " .. tostring(newJob))
    end
  elseif IsAmbulance() then
    local perms = GetPermissions("Ambulance")
    if not (perms and perms.dispatch and perms.dispatch.view == false) then
      newJob = jobName or "ambulance"
      fetchedDispatches = AwaitCallback("ambulance:getDispatches") or {}
      debugprint("Dispatch: RefreshAllDispatches - newJob = ambulance")
    end
  elseif jobName then
    newJob = jobName
    fetchedDispatches = AwaitCallback("police:getDispatches") or {}
    debugprint("Dispatch: RefreshAllDispatches - newJob = " .. tostring(newJob))
  else
    debugprint("Dispatch: RefreshAllDispatches - No job found, removing all dispatches")
    RemoveAllDispatches()
    currentDispatchJob = nil
    return
  end

  if newJob ~= currentDispatchJob then
    debugprint("Dispatch: RefreshAllDispatches - newJob is different from currentDispatchJob", newJob, currentDispatchJob)
    RemoveAllDispatches()
    currentDispatchJob = newJob
  end

  SendDispatchControls()

  for id, dispatch in pairs(fetchedDispatches) do
    if dispatches[id] then
      UpdateDispatchInternal(dispatch)
    else
      AddDispatchInternal(dispatch)
    end
    dispatches[id] = dispatch
  end

  for id, dispatch in pairs(dispatches) do
    if not fetchedDispatches[id] then
      RemoveDispatchInternal(id)
    end
  end
end

local dispatchKeyActions = {
  ["NotificationUp"] = "up",
  ["NotificationDown"] = "down",
  ["NotificationDismiss"] = "dismiss",
  ["NotificationView"] = "view",
  ["NotificationRespond"] = "respond",
  ["NotificationExpand"] = "expand"
}

AddEventHandler("lb-tablet:keyReleased", function(key)
  local action = dispatchKeyActions[key]
  if action and dispatchVisible then
    if IsNuiFocused() and not TabletOpen then
      return
    end

    if not IsNuiFocused() or not TabletOpen or IsNuiFocusKeepingInput() then
      SendReactMessage("dispatch:" .. action)
    end
  end
end)

AddEventHandler("lb-tablet:jobUpdated", function()
  debugprint("Dispatch: job updated, refreshing all dispatches & visibility")

  if Config.RequireDutyDispatch then
    dutyDispatchVisible = IsOnDuty()

    if dutyDispatchVisible then
      SendReactMessage("dispatch:toggleDispatch", dispatchVisible)
    else
      SendReactMessage("dispatch:toggleDispatch", false)
    end

    debugprint("Dispatch: dutyDispatchVisible:", dutyDispatchVisible, "dispatchVisible:", dispatchVisible)
  end

  RefreshAllDispatches()
end)

exports("AddDispatch", function(dispatch)
  if not Config.AllowClientDispatch then
    infoprint("error", "AddDispatch: Config.AllowClientDispatch is set to false")
    return false
  end

  TriggerServerEvent("lb-tablet:addDispatch", dispatch)
end)
