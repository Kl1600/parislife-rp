local _ENV = PRLF_Core.Env("barber") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("barber") then return end

Citizen.CreateThread(function()
    local b = Barber.Blip or {}
    if b.Enabled == false then return end
    for _, v in pairs(Barber.Pos) do
        local blip = AddBlipForCoord(v)
        SetBlipSprite(blip, b.Sprite or 71)
        SetBlipScale(blip, b.Scale or 0.6)
        SetBlipColour(blip, b.Color or 4)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(b.Label or "Coiffeur")
        EndTextCommandSetBlipName(blip)
    end
end)
