RESCB("brutal_skills:server:getPlayerData",function(source,cb)
    local src = source

    MySQL.Async.fetchAll('SELECT * FROM brutal_skills WHERE player = @player', { ['@player'] = GetIdentifier(src)}, function(result)
        result = result[1]
        if result then
            local data = json.decode(result.skills)
            cb(data)
        else
            MySQL.Async.execute("INSERT INTO brutal_skills(player,skills) VALUES (@player,@skills)", {
                ["@player"] = GetIdentifier(src),
                ["@skills"] = json.encode({['Stamina'] = 0, ['Running'] = 0, ['Driving'] = 0, ['Strength'] = 0, ['Swimming'] = 0, ['Shooting'] = 0})
            }, function(rowsChanged)
            end)
            cb({['Stamina'] = 0, ['Running'] = 0, ['Driving'] = 0, ['Strength'] = 0, ['Swimming'] = 0, ['Shooting'] = 0})
        end
    end)
end)

RegisterServerEvent('brutal_skills:server:UpdateSkill')
AddEventHandler('brutal_skills:server:UpdateSkill', function(Skills)
    MySQL.Async.execute('UPDATE brutal_skills SET skills = @skills WHERE player = @player', {["@player"] = GetIdentifier(source), ["skills"] = json.encode(Skills)}, nil)
end)