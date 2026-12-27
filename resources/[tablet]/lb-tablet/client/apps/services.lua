local companiesByJob = {}
for i = 1, #Config.Services.Companies do
  local company = Config.Services.Companies[i]
  companiesByJob[company.job] = company
end

function GetEmployees(companyJob)
  if not companyJob then
    return false
  end

  if Config.Services.SeeEmployees == "none" then
    debugprint("No one is allowed to see employees")
    return false
  elseif Config.Services.SeeEmployees == "employees" then
    if GetJob() ~= companyJob then
      debugprint("Player has the wrong job")
      return false
    end
  end

  return AwaitCallback("services:getEmployeeList", companyJob)
end

function GetRecentMessages(page)
  local messages = AwaitCallback("services:getRecentMessages", page)

  for i = 1, #messages do
    local message = messages[i]
    local companyData = companiesByJob[message.company]

    if companyData then
      message.company = {
        icon = companyData.icon,
        name = companyData.name,
        job = companyData.job
      }
    end
  end

  return messages
end

function GetMessages(id, lastId)
  local messages = AwaitCallback("services:getMessages", id, lastId)
  local myPhoneNumber

  if Config.LBPhone then
    myPhoneNumber = GetPhoneNumber()
  end

  for i = 1, #messages do
    local message = messages[i]
    message.isSender = (message.sender == myPhoneNumber)
  end

  return messages
end

ReactCallback("Services", function(data)
  local action = data.action

  if action == "getCompanies" then
    return AwaitCallback("services:getCompanies")
  elseif action == "getEmployees" then
    return GetEmployees(data.company)
  elseif action == "getRecentMessages" then
    return GetRecentMessages(data.page)
  elseif action == "getMessages" then
    return GetMessages(data.id, data.lastId)
  elseif action == "getCompany" then
    return GetCompanyData()
  elseif action == "depositMoney" then
    if Config.Services.Management.Deposit then
      return DepositMoney(data.amount)
    end
  elseif action == "withdrawMoney" then
    if Config.Services.Management.Withdraw then
      return WithdrawMoney(data.amount)
    end
  elseif action == "hireEmployee" then
    if Config.Services.Management.Hire then
      return HireEmployee(data.source)
    end
  elseif action == "fireEmployee" then
    if Config.Services.Management.Fire then
      return FireEmployee(data.employee)
    end
  elseif action == "setGrade" then
    if Config.Services.Management.Promote then
      return SetGrade(data.employee, data.grade)
    end
  elseif action == "toggleDuty" then
    if ToggleDuty then
      if Config.Services.Management.Duty then
        ToggleDuty()
        return true
      end
    end
  elseif action == "toggleCalls" then
    if ToggleCompanyCalls then
      local oldStatus = false
      if GetCompanyCallsStatus then
        oldStatus = GetCompanyCallsStatus() == true
      end
      ToggleCompanyCalls()
      return not oldStatus
    end
  else
    debugprint("Services: invalid action", action)
  end
end)

RegisterNetEvent("phone:services:newMessage", function(data)
  data.isSender = (data.sender == GetPhoneNumber())
  SendReactMessage("services:newMessage", data)
end)

RegisterNetEvent("phone:services:channelDeleted", function(data)
  SendReactMessage("services:channelDeleted", data)
end)
