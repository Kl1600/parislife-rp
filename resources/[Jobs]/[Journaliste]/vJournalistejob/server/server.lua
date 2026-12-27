ESX = exports["es_extended"]:getSharedObject()

TriggerEvent('esx_society:registerSociety', 'journaliste', 'journaliste', 'society_journaliste', 'society_journaliste',
	'society_journaliste', { type = 'public' })

--Annonces
local cooldown = 0

RegisterServerEvent('ryze:journaliste:annonce')
AddEventHandler('ryze:journaliste:annonce', function(type)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if xPlayer.job.name ~= 'journaliste' then
		DropPlayer(_source, 'Vous n\'avez pas le droit de faire ça')
		return
	end

	local timeLeft = cooldown - os.time()
	if timeLeft > 0 then
		TriggerClientEvent('esx:showAdvancedNotification', _source, 'Le Journal', '~r~Annonce',
			'Vous devez attendre ' .. timeLeft .. ' secondes avant de faire une annonce', 'CHAR_ANDREAS', 8)
		return
	end

	cooldown = os.time() + 60

	if type == 'ouvertures' then
		TriggerClientEvent('esx:showAdvancedNotification', -1, 'Le Journals', '~r~Annonce',
			'Le Journal est désormais ~g~Ouvert~s~ !', 'CHAR_ANDREAS', 8)
	elseif type == 'fermetures' then
		TriggerClientEvent('esx:showAdvancedNotification', -1, 'Le Journals', '~r~Annonce',
			'Le Journal est désormais ~r~Fermer~s~ !', 'CHAR_ANDREAS', 8)
	elseif type == 'recrutement' then
		TriggerClientEvent('esx:showAdvancedNotification', -1, 'Le Journals', '~r~Annonce', 'Le Journals recrutent !',
			'CHAR_ANDREAS', 8)
	end
end)



local cooldownAppel = 0

RegisterServerEvent('Appel:journaliste')
AddEventHandler('Appel:journaliste', function()
	local _source = source

	local timeLeft = cooldownAppel - os.time()
	if timeLeft > 0 then
		TriggerClientEvent('esx:showAdvancedNotification', _source, 'Le Journal', '~r~Appel',
			'Vous devez attendre ' .. timeLeft .. ' secondes avant de faire un appel', 'CHAR_ANDREAS', 8)
		return
	end

	cooldownAppel = os.time() + 60

	local journalisteJob = ESX.GetExtendedPlayers('job', 'journaliste')
	for _, xTarget in pairs(journalisteJob) do
		TriggerClientEvent('esx:showAdvancedNotification', xTarget.source, 'Le Journal', '~r~Accueil',
			'Un Journaliste est appelé l\'accueil !', 'CHAR_ANDREAS', 8)
	end
end)
