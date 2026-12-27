

local function ReceiveOpportunity(item)
    local DURATION = 20000 -- 20s
    local start = GetGameTimer()
    local remaining = math.ceil(DURATION / 1000)
    local choice = nil

    local function buildMessage(sec)
        return ("Une opportunité se présente pour prendre le contrôle de la <b>%s</b>.<br><br>" ..
                "~g~[E] Accepter~s~  |  ~r~[X] Refuser<br><br>" ..
                "<span class='c'>Temps restant : %ds</span>"):format(item, sec)
    end

    local pinID = exports.bulletin:SendPinned({
        type = 'advanced',
        title = "~y~Revendication disponible",
        subject = "Territoire : ~b~" .. item,
        message = buildMessage(remaining),
        icon = "CHAR_MP_MEX_BOSS",
        theme = "default",
        position = "bottomleft",
        flash = false
    })

    while true do
        Wait(0)

        if IsControlJustPressed(1, 51) then -- E
            choice = "accepted"
            break
        end
        if IsControlJustPressed(1, 73) then -- X
            choice = "rejected"
            break
        end

        local elapsed = GetGameTimer() - start
        local newRemaining = math.max(0, math.ceil((DURATION - elapsed) / 1000))
        if newRemaining ~= remaining then
            remaining = newRemaining
            exports.bulletin:UpdatePinned(pinID, { message = buildMessage(remaining) })
        end

        if elapsed >= DURATION then
            choice = "rejected"
            break
        end
    end

    if choice == "accepted" then
        exports.bulletin:UpdatePinned(pinID, {
            theme = "success",
            flash = true,
            message = "✅ Vous avez ~g~accepté~s~ l'opportunité.<br><small>Préparation en cours...</small>"
        })
        exports.bulletin:SendSuccess({ message = ("Revendication ~h~%s~h~ acceptée."):format(item), position = "bottomleft" })
    else
        exports.bulletin:UpdatePinned(pinID, {
            theme = "error",
            message = "❌ Vous avez ~r~refusé~s~ l'opportunité (ou le temps est écoulé)."
        })
        exports.bulletin:SendError({ message = ("Revendication ~h~%s~h~ refusée."):format(item), position = "bottomleft" })
    end

    Wait(1200)
    if pinID then exports.bulletin:Unpin(pinID) end
    return choice
end

RegisterNetEvent("revendication:requestOpportunity", function(revId, sourceServerId, item)
    local choice = ReceiveOpportunity(item)
    if choice then
        TriggerServerEvent("revendication:handleChoose", choice, revId, item)
    end
end)
