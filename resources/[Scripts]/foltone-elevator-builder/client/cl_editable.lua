ESX = exports.es_extended:getSharedObject()
RegisterCommand("fab", function(source, args)
    ESX.TriggerServerCallback('ryze:checkIfAdmin', function(data)
        if data then
            TriggerEvent("foltone_ascenseur:open_menu")    
        end
    end)
end)

Citizen.CreateThread(function()
    refreshTable()
    while true do
        wait = 500
        local playerCoords = GetEntityCoords(PlayerPedId())
        if #tableSetAscenseur ~= 0 then
            for i = 1, #tableSetAscenseur do
                for k, v in pairs(tableSetAscenseur[i]) do
                    if v.position then
                        pos = v.position
                        local distancevestiaire = GetDistanceBetweenCoords(playerCoords, pos.x, pos.y, pos.z, true)
                        -- vous pouvez ajouter une condition ici avec i qui correspond à l'id de l'ascenseur
                        -- you can add a condition here with i which corresponds to the id of the elevator
                        if distancevestiaire <= 10.0 then
                            wait = 0
                            DrawMarker(Config.marker_type, pos.x, pos.y, pos.z, Config.marker_dirX, Config.marker_dirY, Config.marker_dirZ, Config.marker_rotX, Config.marker_rotY, Config.marker_rotZ, Config.marker_scaleX, Config.marker_scaleY, Config.marker_scaleZ, Config.marker_red, Config.marker_green, Config.marker_blue, Config.marker_alpha, Config.marker_bobUpAndDown, Config.marker_faceCamera, Config.marker_p19, Config.marker_rotate, Config.marker_textureDict, Config.marker_textureName, Config.marker_drawOnEnts)
                        end
                        if distancevestiaire <= 1.0 then
                            wait = 0
                            AddTextEntry('HelpMsg', _U('press_e'))
                            BeginTextCommandDisplayHelp('HelpMsg')
                            EndTextCommandDisplayHelp(0, false, true, -1)
                            if IsControlJustPressed(1,51) then
                                actuelAscenseur = i;
                                openAscenseur(tableSetAscenseur[i], i, v.name);
                            end
                        end
                    end
                end
            end
        end
        Citizen.Wait(wait)
    end
end)
