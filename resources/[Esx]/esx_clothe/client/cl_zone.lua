function CreateBlips(vector3Pos, intSprite, intColor, stringText, boolRoad, floatScale, intDisplay, intAlpha) -- Créer un blips
	local blip = AddBlipForCoord(vector3Pos.x, vector3Pos.y, vector3Pos.z)
	SetBlipSprite(blip, intSprite)
	SetBlipAsShortRange(blip, true)
	if intColor then 
		SetBlipColour(blip, intColor) 
	end
	if floatScale then 
		SetBlipScale(blip, floatScale) 
	end
	if boolRoad then 
		SetBlipRoute(blip, boolRoad) 
	end
	if intDisplay then 
		SetBlipDisplay(blip, intDisplay) 
	end
	if intAlpha then 
		SetBlipAlpha(blip, intAlpha) 
	end
	if stringText and (not intDisplay or intDisplay ~= 8) then
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString(stringText)
		EndTextCommandSetBlipName(blip)
	end
	return blip
end


Citizen.CreateThread(function()
    Wait(1000)
    for k,v in pairs(Clothes.Pos) do 
        if v.name == "clothes" then 
            CreateBlips(v.pos, 366, 1, "Magasin de vêtements", false, 0.5, nil, nil)
        elseif v.name == "mask" then 
            CreateBlips(v.pos, 362, 54, "Magasin de masques", false, 0.7, nil, nil)
        end
    end
    -- Bulle « E » (même style que la location du PRLF_Core)
    local promptVisible = false

    local function HidePrompt()
        if promptVisible then
            SendNUIMessage({ action = "hidePrompt", id = "clothes" })
            promptVisible = false
        end
    end

    local function ShowPrompt(v)
        local p = v.pos + vector3(0.0, 0.0, Clothes.PromptHeight or 1.5)
        local onScreen, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
        if not onScreen then return HidePrompt() end
        SendNUIMessage({
            action = "showPrompt", id = "clothes",
            x = x, y = y, key = "E",
            label = v.name == "mask" and "Magasin de masques" or "Magasin de vêtements"
        })
        promptVisible = true
    end

    AddEventHandler("onResourceStop", function(res)
        if res == GetCurrentResourceName() then HidePrompt() end
    end)

    while true do
        local pPed = PlayerPedId()
        local pPos = GetEntityCoords(pPed)
        local wait = 1000

        -- Point le plus proche
        local closest, closestDist = nil, 9999.0
        for _, v in pairs(Clothes.Pos) do
            local dist = #(pPos - v.pos)
            if dist < closestDist then
                closest, closestDist = v, dist
            end
        end

        if closest and not IsPedInAnyVehicle(pPed, false) and closestDist <= (Clothes.PromptDistance or 15.0) then
            wait = 0

            DrawMarker(
                1,
                closest.pos.x, closest.pos.y, closest.pos.z,
                1.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                2.0, 2.0, 0.1,
                0, 0, 150, 255,
                false, false, 2, true, false, false, false
            )

            if rClothes.InShop then
                HidePrompt()
            else
                ShowPrompt(closest)

                if closestDist <= (Clothes.OpenDistance or 2.5) and IsControlJustPressed(0, 51) then
                    HidePrompt()
                    if closest.name == "clothes" then
                        rClothes:OpenMenu()
                    elseif closest.name == "mask" then
                        rClothes:OpenMask()
                    end
                end
            end
        else
            HidePrompt()
        end

        Wait(wait)
    end
end)
