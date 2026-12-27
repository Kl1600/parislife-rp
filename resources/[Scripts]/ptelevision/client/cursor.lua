local scale = 1.5
local screenWidth = math.floor(1920 / scale)
local screenHeight = math.floor(1080 / scale)
shouldDraw = false

function SetInteractScreen(state)
    if not shouldDraw and state then 
        shouldDraw = true
        Citizen.CreateThread(function ()
            -- Définition des dimensions
            local mX, mY = 0, 0
            local w, h = screenWidth, screenHeight
            local minX, maxX = (w - (w / 2)) / 2, (w - (w / 4))
            local minY, maxY = (h - (h / 2)) / 2, (h - (h / 4))

            RequestTextureDictionary('fib_pc')
            
            while shouldDraw do
                mX = GetControlNormal(0, 239) * screenWidth
                mY = GetControlNormal(0, 240) * screenHeight
                
                -- Désactivation des contrôles pendant l'interaction
                DisableControlAction(0, 1, true)  -- Déplacement horizontal
                DisableControlAction(0, 2, true)  -- Déplacement vertical
                DisableControlAction(0, 142, true) -- Clic droit
                DisableControlAction(0, 106, true) -- Molette de souris
                DisablePlayerFiring(PlayerPedId(), true) -- Désactive les tirs

                -- Dessin du curseur TV
                DrawSprite("ptelevision_b_dict", "ptelevision_b_txd", 0.5, 0.5, 0.5, 0.5, 0.0, 255, 255, 255, 255)

                -- Contraintes du curseur
                mX = math.max(325, math.min(965, mX))
                mY = math.max(185, math.min(545, mY))

                -- Envoi de la position du curseur
                if duiObj then
                    local duiX = -screenWidth * ((mX - minX) / (minX - maxX))
                    local duiY = -screenHeight * ((mY - minY) / (minY - maxY))
                    SendDuiMouseMove(duiObj, math.floor(duiX), math.floor(duiY))
                end

                DrawSprite('fib_pc', 'arrow', mX / screenWidth, mY / screenHeight, 0.005, 0.01, 0.0, 255, 255, 255, 255)

                -- Gestion des contrôles
                if IsControlPressed(0, 177) then
                    SetInteractScreen(false)
                    OpenTVMenu()
                end
                
                if IsControlPressed(0, 172) then SendDuiMouseWheel(duiObj, 10, 0) end -- Scroll up
                if IsControlPressed(0, 173) then SendDuiMouseWheel(duiObj, -10, 0) end -- Scroll down

                if IsDisabledControlJustPressed(0, 24) then SendDuiMouseDown(duiObj, 'left') end
                if IsDisabledControlJustReleased(0, 24) then SendDuiMouseUp(duiObj, 'left') end

                if IsDisabledControlJustPressed(0, 25) then SendDuiMouseDown(duiObj, 'right') end
                if IsDisabledControlJustReleased(0, 25) then SendDuiMouseUp(duiObj, 'right') end

                Citizen.Wait(10) -- Réduction de la charge CPU
            end
        end)
    else
        shouldDraw = false
    end
end
