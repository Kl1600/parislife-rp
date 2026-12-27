Core.RegisterModule("debug", "shared")

function Debug:log(message)
    print(("^5[PRLF]^0 %s"):format(message))
end

function Debug:warn(message)
    print(("^3[PRLF ⚠]^0 %s"):format(message))
end

function Debug:error(message)
    print(("^1[PRLF ✘]^0 %s"):format(message))
end

function Debug:success(message)
    print(("^2[PRLF ✔]^0 %s"):format(message))
end