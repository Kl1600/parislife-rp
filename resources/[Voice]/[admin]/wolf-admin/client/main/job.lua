function JobMenu(param_jobs, param_grade)
    local select = {
        nil,
        nil
    }
    local input = exports.ox_lib:inputDialog("Ryze métier", {
        {
            type = 'select',
            label = 'Choix du métier',
            options = param_jobs
        }
    })

    if input then
        if input[1] then
            local selectJob = input[1]
            if selectJob then
                select[1] = selectJob
                local grade = exports.ox_lib:inputDialog("Ryze métier", {
                    {
                        type = 'select',
                        label = 'Choix du grade',
                        options = param_grade[selectJob]
                    }
                })

                if grade then
                    if grade[1] then
                        local selectGrade = grade[1]
                        select[2] = selectGrade
                    end
                end
            else
            end
        end
    else
    end

    return select
end
