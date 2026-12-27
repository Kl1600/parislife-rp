local _ENV = PRLF2_Env('chh') -- PRLF_Core2 : environnement isolé (chh)
local WEAPONS_TO_CLEAR = {
    ['weapon_carbinerifle'] = true,
    ['weapon_pistol'] = true,
    ['weapon_smg'] = true,
    ['weapon_minismg'] = true,
    ['weapon_pumpshotgun_mk2'] = true,
    ['weapon_microsmg'] = true,
    ['weapon_heavypistol'] = true
}

RegisterCommand('clearweapons', function(source, args, rawCommand)
    -- Console uniquement
    if source ~= 0 then
        print('[CLEAR WEAPONS] Commande autorisee uniquement depuis la console.')
        return
    end

    print('====================================================')
    print(' CLEAR WEAPONS - USERS.INVENTORY')
    print('====================================================')

    local users = MySQL.query.await([[
        SELECT identifier, inventory
        FROM users
        WHERE LOWER(inventory) LIKE '%weapon_carbinerifle%'
           OR LOWER(inventory) LIKE '%weapon_pistol%'
           OR LOWER(inventory) LIKE '%weapon_smg%'
           OR LOWER(inventory) LIKE '%weapon_minismg%'
           OR LOWER(inventory) LIKE '%weapon_pumpshotgun_mk2%'
           OR LOWER(inventory) LIKE '%weapon_microsmg%'
           OR LOWER(inventory) LIKE '%weapon_heavypistol%'
    ]])

    if not users or #users == 0 then
        print('[CLEAR WEAPONS] Aucune arme trouvee.')
        return
    end

    local totalWeapons = 0
    local totalPlayers = 0
    local stats = {}

    for weaponName in pairs(WEAPONS_TO_CLEAR) do
        stats[weaponName] = 0
    end

    for _, user in ipairs(users) do
        if user.inventory and user.inventory ~= '' then

            local success, inventory = pcall(json.decode, user.inventory)

            if success and type(inventory) == 'table' then
                local newInventory = {}
                local removedForPlayer = 0

                for _, slot in pairs(inventory) do
                    if type(slot) == 'table' then
                        local itemName = string.lower(tostring(slot.name or ''))

                        if WEAPONS_TO_CLEAR[itemName] then
                            local count = tonumber(slot.count) or 1

                            removedForPlayer = removedForPlayer + count
                            totalWeapons = totalWeapons + count
                            stats[itemName] = stats[itemName] + count

                            print(
                                ('[SUPPRIME] Identifier: %s | Arme: %s | Slot: %s | Serial: %s | Quantite: %s')
                                :format(
                                    tostring(user.identifier),
                                    tostring(slot.name),
                                    tostring(slot.slot or '?'),
                                    tostring(
                                        slot.metadata
                                        and slot.metadata.serial
                                        or 'Aucun'
                                    ),
                                    tostring(count)
                                )
                            )
                        else
                            table.insert(newInventory, slot)
                        end
                    end
                end

                if removedForPlayer > 0 then
                    MySQL.update.await([[
                        UPDATE users
                        SET inventory = ?
                        WHERE identifier = ?
                    ]], {
                        json.encode(newInventory),
                        user.identifier
                    })

                    totalPlayers = totalPlayers + 1

                    print(
                        ('[JOUEUR MODIFIE] %s | %s arme(s) supprimee(s)')
                        :format(
                            tostring(user.identifier),
                            tostring(removedForPlayer)
                        )
                    )
                end
            else
                print(
                    ('[ERREUR JSON] Inventory invalide pour %s')
                    :format(tostring(user.identifier))
                )
            end
        end
    end

    print('')
    print('================ RESULTATS =================')

    print(('WEAPON_CARBINERIFLE : %s'):format(stats['weapon_carbinerifle']))
    print(('WEAPON_PISTOL : %s'):format(stats['weapon_pistol']))
    print(('WEAPON_SMG : %s'):format(stats['weapon_smg']))
    print(('WEAPON_MINISMG : %s'):format(stats['weapon_minismg']))
    print(('WEAPON_PUMPSHOTGUN_MK2 : %s'):format(stats['weapon_pumpshotgun_mk2']))
    print(('WEAPON_MICROSMG : %s'):format(stats['weapon_microsmg']))
    print(('WEAPON_HEAVYPISTOL : %s'):format(stats['weapon_heavypistol']))

    print('============================================')
    print(('TOTAL ARMES SUPPRIMEES : %s'):format(totalWeapons))
    print(('JOUEURS MODIFIES : %s'):format(totalPlayers))
    print('============================================')
end, false)
PRLF2_Done('chh') -- PRLF_Core2 : fichier chargé jusqu'au bout
