Citizen.CreateThread(function()
    if Concess.blipsEnable then
        local concessmap = AddBlipForCoord(Concess.pos.blips.position.x, Concess.pos.blips.position.y, Concess.pos.blips.position.z)
        SetBlipSprite(concessmap, 384)
        SetBlipColour(concessmap, 4)
        SetBlipScale(concessmap, 0.7)
        SetBlipAsShortRange(concessmap, true)

        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString("Ay-Luxury - Concessionnaire")
        EndTextCommandSetBlipName(concessmap)
    end
end)