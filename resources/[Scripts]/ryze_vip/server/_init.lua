ESX = exports.es_extended:getSharedObject()
VIP = {}


Citizen.CreateThread(function()
	Wait(1000)
	print("ParisLife RP - VIP")
	custom_print("Script loaded", {"green"})
	custom_print("Commande: 'plvip add {Nombre de jours} {Type (gold, diamond, secret)} {Numéro ID FiveM} {Id du joueurs ou pas}'", {"yellow"})
	custom_print("Commande: 'plvip renewed {Nombre de jours} {Type (gold, diamond, secret)} {Numéro ID FiveM} {Id du joueurs ou pas}'", {"yellow"})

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

print("[PL-VIP] - Load Init File")