function CreateZoneBlip(center, radius, item)
    local blip = AddBlipForRadius(center.x, center.y, center.z, radius + 0.0)
    SetBlipColour(blip, 1)
    SetBlipAlpha(blip, 100)
    local point = AddBlipForCoord(center.x, center.y, center.z)
    SetBlipSprite(point, 487)
    SetBlipScale(point, 0.8)
    SetBlipColour(point, 1)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(("Zone revendication: %s"):format(item))
    EndTextCommandSetBlipName(point)
    return blip, point
end
