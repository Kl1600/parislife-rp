AddEventHandler("esx:setJob", function(id, job, lastJob)
    if not job or not lastJob then return end
    if job.name == lastJob.name and job.grade == lastJob.grade then return end
    if lastJob.name == job.name then return end

    local xPlayer = ESX.GetPlayerFromId(id)
    if not xPlayer then return end

    local playerName = xPlayer.getName()
    local identifier = GetPlayerIdentifier(id, 0) or "N/A"

    local gradeNew   = job.grade_label  or job.grade_name  or "N/A"
    local gradeLast  = lastJob.grade_label or lastJob.grade_name or "N/A"
    local labelNew   = job.label   or job.name   or "Inconnu"
    local labelLast  = lastJob.label or lastJob.name or "Inconnu"

    local message = table.concat({
        "**Joueur :** " .. playerName,
        "**Identifiant :** `" .. identifier .. "`",
        "",
        "```",
        "Ancien : " .. labelLast .. " [" .. gradeLast .. "]",
        "Nouveau : " .. labelNew  .. " [" .. gradeNew  .. "]",
        "```",
    }, "\n")

    Discord.sendLog(Config.Webhooks.JobChange, "Changement de Métier", message, nil, "ParisLife RP Logs Emplois | " .. os.date("%d/%m/%Y %H:%M"))
end)