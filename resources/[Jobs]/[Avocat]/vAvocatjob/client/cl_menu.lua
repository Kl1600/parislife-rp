Citizen.CreateThread(function()
	while ESX == nil do
		ESX = exports["es_extended"]:getSharedObject()
		Citizen.Wait(10)
    end
    while ESX.GetPlayerData().job == nil do
		Citizen.Wait(10)
    end
    if ESX.IsPlayerLoaded() then

		ESX.PlayerData = ESX.GetPlayerData()

    end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
end)


RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	ESX.PlayerData.job = job
end)

local enService = false
local open = false 
local avocatMain2 = RageUI.CreateMenu('', 'Societe: ~b~Avocat')
local subMenu5 = RageUI.CreateSubMenu(avocatMain2, "", "Bienvenue")
avocatMain2.Display.Header = true 
avocatMain2.Closed = function()
  open = false
end

function OpenMenuavocat()
	if open then 
		open = false
		RageUI.Visible(avocatMain2, false)
		return
	else
		open = true 
		RageUI.Visible(avocatMain2, true)
		CreateThread(function()
		while open do 
		   RageUI.IsVisible(avocatMain2,function() 

			

			RageUI.Button("⚡ Annonces", nil, {RightLabel = "→→"}, true , {
				onSelected = function()
				end
			}, subMenu5)

			RageUI.Button("⚡ Facturation", nil, {RightLabel = "→→"}, true , {
				onSelected = function()
					OpenBillingMenu2()
                    RageUI.CloseAll()
				end
			})

			end)
			

			RageUI.IsVisible(subMenu5,function() 

				RageUI.Button("Annonce ~g~[Ouvertures]~s~", nil, {RightLabel = "→"}, true , {
					onSelected = function()
						TriggerServerEvent('Ouvre:avocat')
					end
				})
	
				RageUI.Button("Annonce ~r~[Fermetures]~r~", nil, {RightLabel = "→"}, true , {
					onSelected = function()
						TriggerServerEvent('Ferme:avocat')
					end
				})

				RageUI.Button("Annonce ~b~[Recrutement]", nil, {RightLabel = "→"}, true , {
					onSelected = function()
						TriggerServerEvent('Recru:avocat')
					end
				})


				end)
		 Wait(0)
		end
	 end)
  end
end

local BillingProps = nil
function requestmodel(model)
	RequestModel(model)
	while not HasModelLoaded(model) do 
		Citizen.Wait(1)
		RequestModel(model)
	end
end       

function requestAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(20)
    end
end

function OpenBillingMenu2()

	ESX.UI.Menu.Open(
	  'dialog', GetCurrentResourceName(), 'billing',
	  {
		title = "Facture"
	  },
	  function(data, menu)
	  
		local amount = tonumber(data.value)
		local player, distance = ESX.Game.GetClosestPlayer()
  
		if player ~= -1 and distance <= 3.0 then
			if BillingProps == nil then
				local ped = PlayerPedId()
				local coords = GetEntityCoords(ped)
				requestmodel('bzzz_prop_payment_terminal', 300)
				requestAnim('cellphone@', 100)
				BillingProps = CreateObject(`bzzz_prop_payment_terminal`, coords.x, coords.y, coords.z, true, true, false)
				AttachEntityToEntity(BillingProps, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.01, 0.0, -54.0, 220.0, 43.0, false, false, false, false, 1, true)
				TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0, false, false, false)
			end
			Wait(2000)
			menu.close()
			if amount == nil then
				ESX.ShowNotification("~r~Problèmes~s~: Montant invalide")
			else
				TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(player), 'society_avocat', ('avocat'), amount)
				ESX.ShowNotification("~r~Vous avez bien envoyer la facture")
				Wait(5000)
			end
			DeleteEntity(BillingProps)
			ClearPedTasks(PlayerPedId())
			BillingProps = nil
		else
			ESX.ShowNotification("~r~Problèmes~s~ : Aucun joueur à proximitée")
		end
  
	  end,
	  function(data, menu)
		  menu.close()
	  end
	)
  end

Keys.Register('F6', 'Avocat', 'Ouvrir le menu avocat', function()
	if ESX.PlayerData.job and ESX.PlayerData.job.name == 'avocat' then
    	OpenMenuavocat()
	end
end)