ESX = exports.es_extended:getSharedObject()
VIP = {}


Citizen.CreateThread(function()
	Wait(1000)
	print("Ryze Store - VIP Script")
	custom_print("Script loaded", {"green"})
	custom_print("Commande: 'RyzeVIP add {Nombre de jours} {Type (gold, diamond, secret)} {Numéro ID FiveM} {Id du joueurs ou pas}'", {"yellow"})
	custom_print("Commande: 'RyzeVIP renewed {Nombre de jours} {Type (gold, diamond, secret)} {Numéro ID FiveM} {Id du joueurs ou pas}'", {"yellow"})

	Wait(100)
	MySQL.Async.fetchAll('SELECT * FROM ryze_vip', {}, function(result)	
		for k,v in pairs(result) do
			VIP[v.fivem] = {}
			VIP[v.fivem].haveRecompense = v.haveRecomp
			VIP[v.fivem].expiration = v.expiration
			VIP[v.fivem].type = v.type
		end
	end)

	Wait(1000)
	custom_print("Load VIP", {"green"})
end)

print("[Ryze VIP] - Load Init File")