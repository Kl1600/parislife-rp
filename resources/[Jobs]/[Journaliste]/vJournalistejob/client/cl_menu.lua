local BillingProps = nil

Citizen.CreateThread(function()
	while ESX == nil do
		ESX = exports["es_extended"]:getSharedObject()
		Citizen.Wait(10)
	end
	while ESX.GetPlayerData().job == nil do
		Citizen.Wait(10)
	end
end)



local open = false
local journalisteMain2 = RageUI.CreateMenu('', 'Le Journal')
local subMenu5 = RageUI.CreateSubMenu(journalisteMain2, "", "Le Journal")
local weazelMenu6 = RageUI.CreateSubMenu(journalisteMain2, "", "Le Journal")
journalisteMain2.Closed = function()
	open = false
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

function OpenMenujournaliste()
	if open then
		open = false
		RageUI.Visible(journalisteMain2, false)
		return
	else
		open = true
		RageUI.Visible(journalisteMain2, true)
		CreateThread(function()
			while open do
				RageUI.IsVisible(journalisteMain2, function()
					RageUI.Separator("~b~↓ Annonces ↓")
					RageUI.Button("Annonces", nil, { RightLabel = "→→" }, true, {}, subMenu5)


					RageUI.Separator("~b~↓ Facture ↓")
					RageUI.Button("Faire une Facture", nil, { RightLabel = "→→" }, true, {
						onSelected = function()
							local player, distance = ESX.Game.GetClosestPlayer()
							local billing = tonumber(KeyboardInput('Montant de la facture', '', 45))
							if billing and billing > 0 then
								if BillingProps == nil then
									local ped = PlayerPedId()
									local coords = GetEntityCoords(ped)
									requestmodel('bzzz_prop_payment_terminal', 300)
									requestAnim('cellphone@', 100)
									BillingProps = CreateObject(`bzzz_prop_payment_terminal`, coords.x, coords.y,
										coords.z, true, true, false)
									AttachEntityToEntity(BillingProps, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.01, 0.0,
										-54.0, 220.0, 43.0, false, false, false, false, 1, true)
									TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0,
										false, false, false)
								end
								Wait(2000)
								if player ~= -1 and distance <= 3.0 then
									TriggerServerEvent("esx_billing:sendBill", GetPlayerServerId(player),
										"society_journaliste", "Journaliste", billing)
								end
								ESX.ShowNotification("Vous avez envoyé une facture")
								Wait(5000)
								DeleteEntity(BillingProps)
								ClearPedTasks(PlayerPedId())
								BillingProps = nil
							end
						end
					})

					RageUI.Button("Matériel", nil, { RightLabel = "→→" }, true, {},
						weazelMenu6)
				end)

				--Matériel
				RageUI.IsVisible(weazelMenu6, function()
					RageUI.Button(holdingMic and "Ranger le ~b~Microphone" or "Prendre le ~b~Microphone", nil,
						{ RightLabel = "→" }, true, {
							onSelected = function()
								ToggleBMic()
							end
						})
					RageUI.Button(holdingCam and "Ranger la ~b~Caméra" or "Prendre la ~b~Caméra", nil,
						{ RightLabel = "→" }, true, {
							onSelected = function()
								TriggerEvent('Cam:ToggleCam')
							end
						})
				end)

				RageUI.IsVisible(subMenu5, function() --Annonces
					RageUI.Button("Annonce ~g~[Ouvertures]~s~", nil, { RightLabel = "→" }, true, {
						onSelected = function()
							TriggerServerEvent('ryze:journaliste:annonce', 'ouvertures')
						end
					})

					RageUI.Button("Annonce ~r~[Fermetures]~r~", nil, { RightLabel = "→" }, true, {
						onSelected = function()
							TriggerServerEvent('ryze:journaliste:annonce', 'fermetures')
						end
					})

					RageUI.Button("Annonce ~b~[Recrutement]", nil, { RightLabel = "→" }, true, {
						onSelected = function()
							TriggerServerEvent('ryze:journaliste:annonce', 'recrutement')
						end
					})

					RageUI.Line()

					RageUI.Button("Annonce Générale Journal", nil, { RightLabel = "→" }, true, {
						onSelected = function()
							RageUI.CloseAll()
							OpenGlobalAnnnounceMenu()
						end
					})
				end)
				Wait(0)
			end
		end)
	end
end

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

RegisterKeyMapping('OpenMenuJournaliste', 'Ouvrir le menu Le Journal', 'keyboard', 'F6')
RegisterCommand("OpenMenuJournaliste", function()
	local playerData = ESX.GetPlayerData()
	if playerData and playerData.job.name == 'journaliste' then
		OpenMenujournaliste()
	end
end)

Citizen.CreateThread(function()
	local blip = AddBlipForCoord(-1084.1796875, -254.50956726074, 37.763381958008)
	SetBlipSprite(blip, 409)
	SetBlipDisplay(blip, 4)
	SetBlipScale(blip, 0.6)
	SetBlipColour(blip, 50)
	SetBlipAsShortRange(blip, true)

	BeginTextCommandSetBlipName('STRING')
	AddTextComponentSubstringPlayerName('Le Journal')
	EndTextCommandSetBlipName(blip)
end)
