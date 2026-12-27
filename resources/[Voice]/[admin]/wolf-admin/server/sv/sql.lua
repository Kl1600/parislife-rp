Citizen.CreateThread(function()
    MySQL.Async.fetchAll('SELECT * FROM jobs', {}, function (data)
        jobName = {}
        jobLabel = {}
        for i=1, #data, 1 do
            jobName[i] = data[i].name
            table.insert(jobLabel, data[i].label)
        end
    end)
end)

Citizen.CreateThread(function()
    MySQL.Async.fetchAll('SELECT * FROM job_grades', {}, function (data)
        jobGradeName = {}
        for i=1, #data, 1 do
            local jobName = data[i].job_name  -- Nom du job
            local gradeName = data[i].grade   -- ID du grade
            local gradeLabel = data[i].label  -- Nom affiché du grade
            
            if jobGradeName[jobName] == nil then
                jobGradeName[jobName] = {
                    {gradeName = gradeName, gradeLabel = gradeLabel}
                }
            else
                table.insert(jobGradeName[jobName], {
                    gradeName = gradeName,
                    gradeLabel = gradeLabel
                })
            end
        end

    end)
end)

Citizen.CreateThread(function()
    MySQL.Async.fetchAll('SELECT * FROM jobs2', {}, function (data)
        factionName = {}
        factionLabel = {}
        for i=1, #data, 1 do
            factionName[i] = data[i].name
            table.insert(factionLabel, data[i].label)
        end
    end)
end)

Citizen.CreateThread(function()
    MySQL.Async.fetchAll('SELECT * FROM job2_grades', {}, function (data)
        factionGradeName = {}
        for i=1, #data, 1 do
            local factionName = data[i].job2_name  -- Nom du job
            local gradeName = data[i].grade   -- ID du grade
            local gradeLabel = data[i].label  -- Nom affiché du grade
            

            if factionGradeName[factionName] == nil then
                factionGradeName[factionName] = {
                    {gradeName = gradeName, gradeLabel = gradeLabel}
                }
            else
                table.insert(factionGradeName[factionName], {
                    gradeName = gradeName,
                    gradeLabel = gradeLabel
                })
            end
        end
    end)
end)

