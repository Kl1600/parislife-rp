Ryze = {}
Ryze.Objects = {}
Ryze.PrevObject = nil

function Ryze:loadProps(model, timeout)
  if type(model) ~= 'number' then model = joaat(model) end
  if HasModelLoaded(model) then return model end

  if not IsModelValid(model) and not IsModelInCdimage(model) then
      print(("attempted to load invalid model '%s'"):format(model))
  end

  model = GetHashKey(model)
  while not HasModelLoaded(model) do
    RequestModel(model)
    Citizen.Wait(0)
  end

  return model
end

function Ryze:LimitAcces(propName, category, cb)
  local dataVip = RyzeMenu.PlayerVip
  if not dataVip then
      dataVip = "Default"
  end

  local totalLimit = RF5.LimitProps[dataVip]
  local remainingLimit = totalLimit - RyzeMenu.Props.posed
  local dataProps = RF5.Props

  local bypassCategories = {"POLICE/GN 👮", "EMS 👨‍🚒👩‍🏭"}

  -- Vérifie si la catégorie peut bypasser la limite
  local bypassLimit = false
  for _, bypassCategory in ipairs(bypassCategories) do
      if category == bypassCategory then
          bypassLimit = true
          break
      end
  end

  if not dataProps[category] then
      return 
  end

  local canSpawnLimitByProps = false

  for k, v in pairs(dataProps[category].data) do
      if v.prop == propName then
          if v.spawned >= v.limit then
              canSpawnLimitByProps = true
          end
      end
  end

  if (RyzeMenu.Props.posed >= totalLimit and not bypassLimit) or canSpawnLimitByProps then
      local notificationMessage = ("Vous avez atteint votre limite d'objets à poser !\n\n" ..
      "Statut VIP actuel : ~b~%s~w~\n" ..
      "Limite totale : ~b~%d~w~ objets\n" ..
      "Nombre d'objets posés : ~b~%d~w~\n\n" ..
      "~g~Veuillez prendre un abonnement ou supprimer des objets pour en poser d'autres.")
      :format(dataVip, totalLimit, RyzeMenu.Props.posed)

      exports.bulletin:SendAdvanced({
          message = notificationMessage, 
          title = 'Information Objet(s)', 
          subject = 'Action VIP', 
          icon = 'CHAR_MANUEL', 
          timeout = 4000, 
          progress = true
      })

      cb(false)
  else
      cb(true)
  end
end


function Ryze:AddSpawnLimit(propName, category)
  local dataProps = RF5.Props

  if not dataProps[category] then
    print("Error")
    return 
  end

  for k, v in pairs(dataProps[category].data) do
    if v.prop == propName then
      local thisP = v
      if thisP.spawned >= v.limit then
        print(("Spawn limit for prop '%s' reached. Max spawns: %d"):format(propName, v.limit))
      else
        v.spawned += 1
        RyzeMenu.Props.posed += 1
        RF5.Props[category].data[k] = v
        
        local dataVip = RyzeMenu.PlayerVip
        if not dataVip then
          dataVip = "Default"
        end

        -- Détails de la notification
        local totalLimit = RF5.LimitProps[dataVip]
        local remainingLimit = totalLimit - RyzeMenu.Props.posed
        local propRemaining = v.limit - (v.spawned + 1)
        
        -- Notification avec détails
        local notificationMessage = ("Vous avez posé un objet : ~b~%s~w~.\n\n"..
        "Statut VIP : ~b~%s~w~\n"..
        "Objet : ~b~%s~w~ (%d/%d posés)\n"..
        "Limite restante pour cet objet : ~b~%d~w~\n"..
        "Limite totale restante d'objets : ~b~%d")
        :format(v.nom, dataVip, v.nom, v.spawned, v.limit, propRemaining, remainingLimit)

        exports.bulletin:SendAdvanced({
          message = notificationMessage, 
          title = 'Information Objet(s)', 
          subject = 'Action VIP', 
          icon = 'CHAR_MANUEL', 
          timeout = 4000, 
          progress = true
        })
      end
    end
  end
end


function Ryze:InstructionInformation(keysTable)
  local scaleform = RequestScaleformMovie("instructional_buttons")
  while not HasScaleformMovieLoaded(scaleform) do
    Wait(10)
  end
  BeginScaleformMovieMethod(scaleform, "CLEAR_ALL")
  EndScaleformMovieMethod()

  BeginScaleformMovieMethod(scaleform, "SET_CLEAR_SPACE")
  ScaleformMovieMethodAddParamInt(200)
  EndScaleformMovieMethod()

  for btnIndex, keyData in ipairs(keysTable) do
    local btn = GetControlInstructionalButton(0, keyData[2], true)

    BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(btnIndex - 1)
    ScaleformMovieMethodAddParamPlayerNameString(btn)
    BeginTextCommandScaleformString("STRING")
    AddTextComponentSubstringKeyboardDisplay(keyData[1])
    EndTextCommandScaleformString()
    EndScaleformMovieMethod()
  end

  BeginScaleformMovieMethod(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
  EndScaleformMovieMethod()

  BeginScaleformMovieMethod(scaleform, "SET_BACKGROUND_COLOUR")
  ScaleformMovieMethodAddParamInt(0)
  ScaleformMovieMethodAddParamInt(0)
  ScaleformMovieMethodAddParamInt(0)
  ScaleformMovieMethodAddParamInt(80)
  EndScaleformMovieMethod()

  return scaleform
end

function Ryze:PrevisualisationProps(model, coords, cb)
  local model = GetHashKey(model)
  Ryze:loadProps(model)

  Citizen.CreateThread(function()
    local obj = CreateObject(model, coords.x, coords.y, coords.z, false, false, true)

		if cb then
			cb(obj)
		end
	end)
end

function Ryze:SpawnObjectPrev(model, coords, heading, cb)
  local model = GetHashKey(model)

  Ryze:loadProps(model)

  Citizen.CreateThread(function()
    local obj = CreateObject(model, coords.x, coords.y, coords.z, false, true, true)

    SetEntityHeading(obj, heading)
    SetEntityCoords(obj, coords, false, false, false, true, true, true)
    FreezeEntityPosition(obj, true)
    SetEntityCollision(obj, true, true)
    SetEntityInvincible(obj, true)
    ResetEntityAlpha(obj)

    
		if cb then
			cb(obj)
		end
	end)
end


function Ryze:SpawnObject(model, coords, heading, rotation, cb)
  local model = GetHashKey(model)

  Ryze:loadProps(model)

  Citizen.CreateThread(function()
    local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)

    SetEntityHeading(obj, heading)
    SetEntityCoords(obj, coords, false, false, false, true, true, true)
    FreezeEntityPosition(obj, true)
    SetEntityCollision(obj, true, true)
    SetEntityInvincible(obj, true)
    ResetEntityAlpha(obj)
    SetEntityRotation(obj, rotation.x, rotation.y, rotation.z, 2, true)


		if cb then
			cb(obj)
		end
	end)
end


function Ryze:DeletePropsData(model, cat)
  local dataProps = RF5.Props

  if not dataProps[cat] then
    print("Error")
    return 
  end

  for k, v in pairs(dataProps[cat].data) do
    if v.prop == model then
      RyzeMenu.Props.posed -= 1
      v.spawned -= 1
      RF5.Props[cat].data[k] = v
    end
  end
end

function Ryze:SetPropsObject(object, category)
  Ryze:LimitAcces(object, category, function(data)
    if not data then return end

    local ped = PlayerPedId()
    local distance, Coords, props = 3.0, {x = 0.0, y = 0.0, z = 0.0}, nil
    local inAction = true
    local onSol = false

    Ryze:PrevisualisationProps(object, GetEntityCoords(ped) + GetEntityForwardVector(ped) * distance, function(previewData)
      props = previewData
    end)
    local InstructionData = {}


    while inAction do
      Citizen.Wait(0)


      print(json.encode(InstructionData))
      Ryze.instruction = Ryze:InstructionInformation({
        {"Distance (+"..distance.."m)", 15 },
        {"Hauteur ("..Coords.z.."m)", 172 },
        {"Rotation", 194 },
        {"Coordonné personnalisé", 101 },
        {"Annuler", 174 },
        {"Poser l'objet", 38 },
        {InstructionData[1], InstructionData[2]}
      })

      
      DrawScaleformMovieFullscreen(Ryze.instruction, 255, 255, 255, 255, 0)

      -- Calcul de la position de l'objet
      local coords = GetEntityCoords(ped)
      local forward = GetEntityForwardVector(ped)
      local objectCoords = vector3(coords.x + forward.x * distance + Coords.x, coords.y + forward.y * distance + Coords.y, coords.z + forward.z * distance + Coords.z)

      SetEntityCoords(props, objectCoords, 0.0, 0.0, 0.0, true, true, true, true)
      SetEntityAlpha(props, 170, true)
      SetEntityCollision(props, false, false)
      if onSol then
        InstructionData = {"Défixer le props au sol", 19}
        PlaceObjectOnGroundProperly(props)
      else
        InstructionData = {"Fixer le props au sol", 19}
      end

      -- Gestion de la rotation de l'objet
      local objectHeading = GetEntityHeading(props)
      if IsControlPressed(0, 175) then
        SetEntityHeading(props, objectHeading + 1.0)
      elseif IsControlPressed(0, 174) then
        SetEntityHeading(props, objectHeading - 1.0)
      end

      if IsControlPressed(0, 14) and distance >= 0.5 then
        distance = distance - 0.05
      elseif IsControlPressed(0, 15) and distance <= 5.0 then
        distance = distance + 0.05
      end

      if IsControlPressed(0, 172) and Coords.z <= 4.0 then
        Coords.z = Coords.z + 0.05
      elseif IsControlPressed(0, 173) then
        Coords.z = Coords.z - 0.05
      end

      if IsControlJustPressed(1, 19) then
        onSol = not onSol
      end

      if IsControlPressed(1, 101) then
        local gizmoData = exports.ryze_gizmo:useGizmo(props)
        if gizmoData and gizmoData.position and gizmoData.rotation then
          SetEntityCoords(props, gizmoData.position.x, gizmoData.position.y, gizmoData.position.z, 0.0, 0.0, 0.0, true, true, true, true)
          SetEntityRotation(props, gizmoData.rotation.x, gizmoData.rotation.y, gizmoData.rotation.z, 2, true)
        end

        local propsCoords = GetEntityCoords(props)
        local propsHeading = GetEntityHeading(props)
        local rotation = GetEntityRotation(props)

        if object == "prop_ld_int_safe_01" then
          DeleteObject(props)
          inAction = false
          exports.ryze_chest:placeCoffre(propsCoords)
        else
          Ryze:SpawnObject(object, propsCoords, propsHeading, rotation, function(spawnData)
            if spawnData then
              lib.callback("ryze:createNewProps", false, function()
              end, {
                id = spawnData,
                coords = propsCoords,
                heading = propsHeading,
                rotation = rotation,
                cat = category,
                model = object,
                showed = false,
              })
            end
          end)

          DeleteObject(props)
          inAction = false
          Ryze:AddSpawnLimit(object, category)
        end
      end

      if IsControlJustPressed(1, 51) then
        local propsCoords = GetEntityCoords(props)
        local propsHeading = GetEntityHeading(props)
        local rotation = GetEntityRotation(props)

        if object == "prop_ld_int_safe_01" then
          DeleteObject(props)
          inAction = false
          exports.ryze_chest:placeCoffre(propsCoords)
        else
          Ryze:SpawnObject(object, propsCoords, propsHeading, rotation, function(spawnData)
            if spawnData then
              lib.callback("ryze:createNewProps", false, function()
              end, {
                id = spawnData,
                coords = propsCoords,
                heading = propsHeading,
                rotation = rotation,
                cat = category,
                model = object,
                showed = false,
              })
            end
          end)

          DeleteObject(props)
          inAction = false
          Ryze:AddSpawnLimit(object, category)
        end
      end

      if IsControlPressed(0, 194) then
        DeleteObject(props)
        inAction = false
      end
    end

    SetScaleformMovieAsNoLongerNeeded()
  end)
end
