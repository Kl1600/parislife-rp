local isRDR = not TerraingridActivate and true or false

local chatInputActive = false
local chatInputActivating = false
local chatLoaded = false
local currentResourceName = GetCurrentResourceName()

local function UsePreSecurityBehavior()
    return GetConvar('sysresource_chat_disableOriginSecurityChecks', 'true') == 'true'
end

RegisterRawNuiCallback('chatResult', function(requestData, cb)
    local resource = requestData.resource
    local securityDisabled = UsePreSecurityBehavior();

    if resource == nil and not securityDisabled then
      return
    end
  
    chatInputActive = false
    SetNuiFocus(false)
  
    local data = json.decode(requestData.body)
  
    if not data.canceled then
        if data.message:sub(1, 1) == '/' then
            if resource == currentResourceName then
                ExecuteCommand(data.message:sub(2))
            end
        else
            local id = PlayerId()
            local r, g, b = 0, 0x99, 255 --deprecated
            TriggerServerEvent('_chat:messageEntered', GetPlayerName(id), { r, g, b }, data.message, data.mode)
        end
    end
    cb({ body = 'ok' })
end)

local function refreshCommands()
	  local registeredCommands = GetRegisteredCommands()
	  local suggestions = {}

	  for i = 1, #registeredCommands, 1 do
		    if IsAceAllowed(('command.%s'):format(registeredCommands[i].name)) then
			      table.insert(suggestions, {
				        name = '/' .. registeredCommands[i].name,
				        help = ''
			      })
		    end
	  end

	  TriggerEvent('chat:addSuggestions', suggestions)
end


local function refreshThemes()
  local themes = {}

  for resIdx = 0, GetNumResources() - 1 do
      local resource = GetResourceByFindIndex(resIdx)

      if GetResourceState(resource) == 'started' then
          local numThemes = GetNumResourceMetadata(resource, 'chat_theme')

          if numThemes > 0 then
              local themeName = GetResourceMetadata(resource, 'chat_theme')
              local themeData = json.decode(GetResourceMetadata(resource, 'chat_theme_extra') or 'null')

              if themeName and themeData then
                  themeData.baseUrl = 'nui://' .. resource .. '/'
                  themes[themeName] = themeData
              end
          end
      end
  end

  SendNUIMessage({
      type = 'ON_UPDATE_THEMES',
      themes = themes
  })
end

RegisterNetEvent('__cfx_internal:serverPrint')
AddEventHandler('__cfx_internal:serverPrint', function(msg)
    SendNUIMessage({
        type = 'ON_MESSAGE',
        message = {
            templateId = 'print',
            multiline = true,
            args = { msg },
            mode = '_global'
        }
    })
end)

RegisterNetEvent('chatMessage')
AddEventHandler('chatMessage', function(author, color, text)
    local args = {text}
    if author ~= "" then
      table.insert(args, 1, author)
    end
    SendNUIMessage({
        type = 'ON_MESSAGE',
        message = {
            color = color,
            multiline = true,
            args = args
        }
    })
end)

RegisterNetEvent('chat:addMessage')
AddEventHandler('chat:addMessage', function(message)
	  SendNUIMessage({
		    type = 'ON_MESSAGE',
		    message = message
	  })
end)

RegisterNetEvent('chat:addSuggestion')
AddEventHandler('chat:addSuggestion', function(name, help, params)
	  SendNUIMessage({
		    type = 'ON_SUGGESTION_ADD',
		    suggestion = {
			      name = name,
			      help = help,
			      params = params or nil
		    }
	  })
end)

RegisterNetEvent('chat:addSuggestions')
AddEventHandler('chat:addSuggestions', function(suggestions)
	  for i = 1, #suggestions, 1 do
		    SendNUIMessage({
			    type = 'ON_SUGGESTION_ADD',
			    suggestion = suggestions[i]
		    })
	  end
end)

RegisterNetEvent('chat:removeSuggestion')
AddEventHandler('chat:removeSuggestion', function(name)
    SendNUIMessage({
        type = 'ON_SUGGESTION_REMOVE',
        name = name
    })
end)

RegisterNetEvent('chat:clear')
AddEventHandler('chat:clear', function(name)
    SendNUIMessage({
        type = 'ON_CLEAR'
    })
end)

AddEventHandler('onClientResourceStart', function(resName)
    Wait(500) 
    refreshCommands() 
    refreshThemes() 
end)

AddEventHandler('onClientResourceStop', function(resName)
    Wait(500)
    refreshCommands()
    refreshThemes()
end)

RegisterNUICallback('loaded', function(data, cb)
    refreshCommands()
    refreshThemes()
    chatLoaded = true
    cb('ok')
end)

function ChatThread()
	  Citizen.CreateThread(function()
		    while true do
			      Citizen.Wait(0)
			      if chatInputActive then
				        if chatInputActivating then
					          if not IsControlPressed(0, 245) then
						            SetNuiFocus(true)
						            chatInputActivating = false
					          end
				        end
				        if chatLoaded then
					          local shouldBeHidden = false
					          if IsScreenFadedOut() or IsPauseMenuActive() then
						            shouldBeHidden = true
					          end
					          if (shouldBeHidden and not chatHidden) or (not shouldBeHidden and chatHidden) then
						            chatHidden = shouldBeHidden
						            SendNUIMessage({
							            type = 'ON_SCREEN_STATE_CHANGE',
							            shouldHide = shouldBeHidden
						            })
					          end
				        end
			      else
				        break
			      end
		    end
	  end)
end

Citizen.CreateThread(function()
	  SetTextChatEnabled(false)
	  SetNuiFocus(false)
end)

RegisterCommand('chat', function()
	  if LocalPlayer.state.wsbDeathScreen then return end -- Bloqué pendant le death screen (wasabi_ambulance)
	  if not chatInputActive and not IsPauseMenuActive() then
		    chatInputActive = true
		    chatInputActivating = true
		    SendNUIMessage({type = 'ON_OPEN'})
		    ChatThread()
	  end
end, false)

RegisterKeyMapping('chat', 'Ouvrir le chat', 'keyboard', 'T')