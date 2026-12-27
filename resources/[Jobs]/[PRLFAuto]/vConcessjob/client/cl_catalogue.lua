ESX = exports.es_extended:getSharedObject()

nomcategorie = nomcategorie or ""

enos_conc = {
	catevehi = {},
	listecatevehi = {},
}

local selectedCar = nil
local vehicleSpawned = nil
local derniervoituresorti = {}

function SpawnPreviewVehicle(car)
	local car = GetHashKey(car)
    RequestModel(car)
    while not HasModelLoaded(car) do
        RequestModel(car)
        Citizen.Wait(0)
    end

    local vehicle = CreateVehicle(car, Concess.pos.viewvehicatalogue.position.x, Concess.pos.viewvehicatalogue.position.y, Concess.pos.viewvehicatalogue.position.z - 0.1, Concess.pos.viewvehicatalogue.position.h, false, false)
	table.insert(derniervoituresorti, vehicle)
	FreezeEntityPosition(vehicle, true)
	SetModelAsNoLongerNeeded(vehicle)
	SetVehicleDoorsLocked(vehicle, 4)

	return vehicle
end

function SpawnTestCar(car)
    local car = GetHashKey(car)
    RequestModel(car)
    while not HasModelLoaded(car) do
        RequestModel(car)
        Citizen.Wait(0)
    end
	
	local posessaie = GetEntityCoords(PlayerPedId())
	local vehicle = CreateVehicle(car, Concess.pos.posEssai.position.x, Concess.pos.posEssai.position.y, Concess.pos.posEssai.position.z, Concess.pos.posEssai.position.h, true, false)
    SetEntityAsMissionEntity(vehicle, true, true) 
    SetPedIntoVehicle(GetPlayerPed(-1),vehicle,-1)
	SetVehicleDoorsLocked(vehicle, 4)
    ConcessNotify("~o~Vous avez 30 secondes pour tester le véhicule")
	local timer =30
	local breakable = false
	breakable = false
	while not breakable do
		Wait(1000)
		timer = timer - 1
		if timer == 15 then
            ConcessNotify("~o~Il vous reste 15 secondes")
		end
		if timer == 5 then
            ConcessNotify("~r~Il vous reste 5 secondes")
		end
		if timer <= 0 then
			local veh,dist4 = ESX.Game.GetClosestVehicle(playerCoords)
			DeleteEntity(vehicle)
            ConcessNotify("~r~Vous avez terminé la période d'essai")
			SetEntityCoords(PlayerPedId(), posessaie)
			breakable = true
			break
		end
	end
end

function CatalogueMenu(coords)
	local catalogueee = RageUI.CreateMenu("Catalogue", "Véhicules")
	local vehiclemenu = RageUI.CreateSubMenu(catalogueee, "Catalogue", "Catégorie véhicule")
	catalogueee:SetRectangleBanner(Concess.ColorMenuR, Concess.ColorMenuG, Concess.ColorMenuB, Concess.ColorMenuA)
	vehiclemenu:SetRectangleBanner(Concess.ColorMenuR, Concess.ColorMenuG, Concess.ColorMenuB, Concess.ColorMenuA)
	
	catalogueee.Closed = function()
        DeleteVehiculeCata()
    end
	vehiclemenu.Closed = function()
        DeleteVehiculeCata()
    end

     RageUI.Visible(catalogueee, not RageUI.Visible(catalogueee))
		while catalogueee do
			Citizen.Wait(0)

			local openedMenuCoords = GetEntityCoords(PlayerPedId())
			local distance = #(openedMenuCoords - coords)
			if distance > 10.5 then
				DeleteVehiculeCata()
				RageUI.CloseAll()
				break
			end


			RageUI.IsVisible(catalogueee, function()
				for i = 1, #enos_conc.catevehi, 1 do
					RageUI.Button("⭐ Catégorie - "..enos_conc.catevehi[i].label, nil, {RightLabel = "→"},true, {
						onSelected = function()
							nomcategorie = enos_conc.catevehi[i].label
							ESX.TriggerServerCallback('enos_concess:recupererlistevehicule', function(listevehi)
									enos_conc.listecatevehi = listevehi
							end, enos_conc.catevehi[i].name)
						end
					}, vehiclemenu)
				end
			end)

		RageUI.IsVisible(vehiclemenu, function()
			RageUI.Separator("↓ Catégorie : "..nomcategorie.." ↓")
				
			for i2 = 1, #enos_conc.listecatevehi, 1 do
				RageUI.Button(enos_conc.listecatevehi[i2].name, "Appuyez sur [~r~ENTRER~s~] pour essayer le véhicule", {RightLabel =  "~g~"..ESX.Math.GroupDigits(ESX.Math.Round(enos_conc.listecatevehi[i2].price * 1.20)).."€"},true, {
					onActive = function()
						if selectedCar ~= enos_conc.listecatevehi[i2].model then
							DeleteVehiculeCata()
							vehicleSpawned = SpawnPreviewVehicle(enos_conc.listecatevehi[i2].model)
							selectedCar = enos_conc.listecatevehi[i2].model
						end

						if vehicleSpawned ~= nil then
							SetEntityHeading(vehicleSpawned, GetEntityHeading(vehicleSpawned) + 0.1)
						end
					end,
					onSelected = function()
						SpawnTestCar(enos_conc.listecatevehi[i2].model)
					end
				})
			end
		end)

    	if not RageUI.Visible(catalogueee) and not RageUI.Visible(vehiclemenu) then
        	catalogueee = RMenu:DeleteType("Catalogue", true)
        end
    end
end


Citizen.CreateThread(function()
	while true do
		local sleep = 1500
		if Concess.jeveuxmarker then
			local playerCoords = GetEntityCoords(PlayerPedId())
			
			for k, v in pairs(Concess.pos.catalogue) do
				local distance = #(playerCoords - v)

				if distance <= Marker.DrawDistance then
					sleep = 0
					DrawMarker(Marker.Type, v.x, v.y, v.z-0.99, nil, nil, nil, -90, nil, nil, Marker.Size.x, Marker.Size.y, Marker.Size.z, Marker.Color.R, Marker.Color.G, Marker.Color.B, 200)
				
					if distance <= 1.0 then
						ESX.ShowHelpNotification("Appuyez sur ~b~[E]~s~ pour ouvrir →→ ~b~Catalogue")
						if IsControlJustReleased(1,51) then
							ESX.TriggerServerCallback('enos_concess:recuperercategorievehicule', function(catevehi)
								enos_conc.catevehi = catevehi
							end)
							CatalogueMenu(v)
						end
					end
				end
			end
		end

		Citizen.Wait(sleep)		
	end
end)

function DeleteVehiculeCata()
	while #derniervoituresorti > 0 do
		local vehicle = derniervoituresorti[1]

		ESX.Game.DeleteVehicle(vehicle)
		table.remove(derniervoituresorti, 1)
	end

	vehicleSpawned = nil
end