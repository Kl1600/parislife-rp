
function GetFiveId(id)
	local fivem = nil
  	for k,v in pairs(GetPlayerIdentifiers(id)) do
		if string.sub(v, 1, string.len("fivem:")) == "fivem:" then
			fivem = v
		end
	end

	return fivem
end

function SexyTime(seconds)
	local days = seconds / 86400
	local hours = (days - math.floor(days)) * 24
	local minutes = (hours - math.floor(hours)) * 60
	seconds = (minutes - math.floor(minutes)) * 60
	return ('%s jours %s heures %s minutes %s secondes'):format(math.floor(days), math.floor(hours), math.floor(minutes), math.floor(seconds))
end

function SetVIPRecomp(fivemID, newRecomp)
	MySQL.update('UPDATE ryze_vip SET haveRecomp = ? WHERE fivem = ?', {
    newRecomp, fivemID
	}, function(affectedRows)
		print("Une personne a recu l'argent de son VIP "..tostring(newRecomp).." FivemID: "..fivemID)
	end)
end

function SaveSQL(fivemID, expiration, type, haveRecomp)
	MySQL.query('SELECT * FROM `ryze_vip` WHERE `fivem` = ?', {
		fivemID
	}, function(response)
		if response[1] then
			MySQL.update('UPDATE ryze_vip SET haveRecomp = ? WHERE fivem = ?', {
				haveRecomp, fivemID
			}, function(affectedRows)
				print("SET VIP ", json.encode(affectedRows))
			end)
		else
			MySQL.insert('INSERT INTO `ryze_vip` (fivem, expiration, type, haveRecomp) VALUES (?, ?, ?, ?)', {
				fivemID, expiration, type, haveRecomp
			}, function(id)
				print("ADD VIP ", json.encode(affectedRows))
			end)
		end
	end)
end

function SetVIPType(fivemID, newType)
	MySQL.update('UPDATE ryze_vip SET type = ? WHERE fivem = ?', {
    newType, fivemID
	}, function(affectedRows)
		print("Une personne a fait un changer de VIP en "..newType.." FivemID: "..fivemID)
		VIP[fivemID].type = newType
	end)
end

function SetVIPExpiration(fivemID, expiration)
	MySQL.update('UPDATE ryze_vip SET expiration = ? WHERE fivem = ?', {
    expiration, fivemID
	}, function(affectedRows)
		print("Une personne a repris le même vip en "..expiration.." FivemID: "..fivemID)
		VIP[fivemID].expiration = expiration
	end)
end

function DeleteVIPId(fivemID)
	if fivemID then
		if VIP[fivemID] then
			VIP[fivemID] = nil
			if RemoveVipDiscord then RemoveVipDiscord(fivemID) end -- ParislifeRP : retire le rôle Discord

			MySQL.update('DELETE FROM ryze_vip WHERE fivem = ?', {
				fivemID
			}, function(affectedRows)
				custom_print("Delete VIP FivemID: "..fivemID.."", {"yellow"})
			end)
		end
	end
end

function GetVip(src)
	local fivemID = GetFiveId(src)
	return fivemID and VIP[fivemID] or false
end

exports("GetVip", GetVip)

print("[Ryze VIP] - Load Functions File")