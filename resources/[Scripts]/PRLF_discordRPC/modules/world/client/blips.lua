Citizen.CreateThread(function()
    local groups = {
        { sprite=317, scale=0.7, color=0, name='Zone de Pêche', positions={ vec3(-1822.26,-931.6818,1.5968) } },
        { sprite=419, scale=0.7, color=0, name='Préfecture', positions={ vec3(-556.9487,-604.3329,34.6823) } },
        { sprite=43,  scale=0.7, color=0, name='Agence Immobilière', positions={ vec3(-689.8428,269.2197,81.07253) } },
        { sprite=643, scale=0.7, color=5, name='Paris Custom', positions={ vec3(-337.760712, -136.012268, 39.012760) } },
        { sprite=643, scale=0.7, color=3, name='Paris Méca', positions={ vec3(-2197.791504, -368.598816, 13.140454) } },
        { sprite=110, scale=0.7, color=4, name='Paintball', positions={ vec3(16.549755,-1726.270874,29.299232) } },

        { sprite=380, scale=0.7, color=1, name='Go-Fast Voiture', positions={ vec3(711.1720, 4185.3784, 40.10) } },
        { sprite=427, scale=0.7, color=1, name='Go-Fast Bateau', positions={ vec3(5154.165527,-4936.853516,14.228567) } },
        { sprite=500, scale=0.5, color=1, name='Braquage Banque Centrale', positions={ vec3(149.732346,-1040.425781,29.374083) } },
        { sprite=304, scale=0.5, color=1, name='Braquage ATM', positions={
            vec3(-386.73,6045.95,31.5), vec3(-97.35,6455.38,31.47), vec3(174.09,6637.78,31.57),
            vec3(1703.1,6426.2,32.77),  vec3(1968.0,3743.1,32.34),  vec3(1166.95,2709.87,38.16),
            vec3(2683.05,3286.66,55.24),vec3(-1203.93,-325.83,37.83), vec3(-717.61,-915.88,19.21),
            vec3(-526.77,-1223.36,18.45), vec3(2558.68,349.2,108.62)
        }},
        { sprite=313, scale=0.4, color=1, name='Braquage LTD', positions={
            vec3(-3041.3566,584.2665,8.0235), vec3(-3244.5734,1000.6577,12.9453),
            vec3(-3250.0103,1004.3900,12.8307), vec3(1729.3294,6417.1230,35.1519),
            vec3(1698.3787,4923.2553,42.2410), vec3(1959.3229,3742.2895,32.4584),
            vec3(548.9014,2668.9414,42.2711),  vec3(2676.2124,3280.9694,55.3558),
            vec3(2554.8750,381.3857,108.7376), vec3(373.5953,328.5891,103.6810),
            vec3(-1820.5584,793.9172,138.2765), vec3(-47.2251,-1757.5423,29.5983),
            vec3(-706.1160,-914.7234,19.2156),  vec3(1164.1452,-322.7899,69.3824)
        }},
        { sprite=617, scale=0.6, color=3, name='Acheteur de Bijoux (Braquage)', positions={ vec3(-1101.075562,2722.820801,18.800415) } },
        { sprite=310, scale=0.4, color=1, name='Kidnapping', positions={ vec3(-1385.877197,-645.711487,28.673784) } },
        { sprite=398, scale=0.6, color=0, name='Eglise', positions={ vec3(-765.181030,-25.410698,41.023479) } },
        { sprite=36,  scale=0.7, color=9, name='Camp de Gitan', positions={ vec3(-1645.397217,-891.772461,8.833925) } },
        { sprite=479, scale=0.6, color=1, name='Braquage de Conteneurs', positions={
            vec3(961.735840,-3088.096436,5.87038),
            vec3(996.522217,-3090.125488,5.88890),
            vec3(1056.2260742188,-3048.1481933594,5.9082112312317),
            vec3(1113.5239257812,-3031.6027832031,5.9010362625122),
            vec3(1168.0885009766,-2976.4909667969,5.8948378562927),
            vec3(1182.4301757812,-2994.1604003906,5.895679473877)
        }},
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Sevran', positions={ vec3(840.655090, -281.161621, 136.230835) } },
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Barbès', positions={ vec3(-241.224426, -1551.916870, 35.858887) } },
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Belleville', positions={ vec3(106.873474, -1945.069214, 20.803915) } },
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Athéna', positions={ vec3(-2310.610596, 321.433899, 174.569565) } }, 
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Chapelle', positions={ vec3(-827.815002, -758.437439, 20.919540) } },
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Clignancourt', positions={ vec3(807.289917, -2312.361084, 23.490494) } },
        { sprite=475, scale=0.7, color=76, name='~o~Cité | Sarcelles', positions={ vec3(1415.133545, 6546.057129, 17.139765) } },
        { sprite=150, scale=0.7, color=76, name='~o~Favela', positions={ vec3(1409.419067, -746.031189, 71.515884) } },
        { sprite=197, scale=0.7, color=4, name='Tribunal d\'Instance', positions={ vec3(1745.767212, 3628.042969, 35.037354) } },
        { sprite=500, scale=0.5, color=1, name='Blanchiment', positions={
            vec3(554.879395, -2049.073975, 1.897552), vec3(2193.312012, 5596.781250, 59.437218)
        }},
    }

    for _, g in ipairs(groups) do
        for _, p in ipairs(g.positions) do
            local blip = AddBlipForCoord(p.x, p.y, p.z)
            SetBlipSprite(blip, g.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, g.scale or 0.7)
            if g.color then SetBlipColour(blip, g.color) end
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(g.name)
            EndTextCommandSetBlipName(blip)
        end
    end
end)