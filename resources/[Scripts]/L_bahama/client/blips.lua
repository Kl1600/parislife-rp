
Citizen.CreateThread(function()
    for k,v in pairs(Jobs) do
        v.blips.blip = AddBlipForCoord(v.blips.x, v.blips.y, v.blips.z)
        SetBlipSprite(v.blips.blip, v.blips.id)
        SetBlipDisplay(v.blips.blip, 4)
        SetBlipScale(v.blips.blip, 0.7)
        SetBlipColour(v.blips.blip, v.blips.colour)
        SetBlipAsShortRange(v.blips.blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(v.blips.title)
        EndTextCommandSetBlipName(v.blips.blip)
    end
end)