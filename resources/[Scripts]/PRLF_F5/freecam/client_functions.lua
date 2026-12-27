-- Fonctions de la free-cam (préfixées FC_ pour ne pas écraser celles du menu F5)

function FC_GetDistance(pos1, pos2)
    return #(vector3(pos1.x, pos1.y, pos1.z) - vector3(pos2.x, pos2.y, pos2.z))
end

function FC_Notify(text)
    text = tostring(text or "")
    if GetResourceState("dNotif") == "started" then
        exports["dNotif"]:SendBrandNotif(text, 5000, "Free-cam")
    else
        SetNotificationTextEntry("STRING")
        AddTextComponentString(text)
        DrawNotification(false, true)
    end
end

FC_WarningColor = { r = 75, g = 0, b = 130, a = 50 }

function FC_DrawBoundaryZone(center, radius, isNearBoundary)
    local color = isNearBoundary and FC_WarningColor or { r = 0, g = 255, b = 0, a = 0 }
    DrawMarker(1, center.x, center.y, center.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        radius * 2, radius * 2, 100.0, color.r, color.g, color.b, color.a,
        false, false, 2, false, nil, nil, false)
end
