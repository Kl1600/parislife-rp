local state = {
    reportList = {},
    lastRank = nil,
    showName = false,
    vehicleBoostEnabled = false,
    vehicleInstantStop = false,
    search = {
        lastId = nil,
        lastName = nil,
        job = nil,
        rpname = nil,
        group = nil,
        colorIndex = 1,
        filterPlayer = 1,
        filterPlayerSecondary = 1,
    },
    selection = {
        lastPlayer = nil,
        lastReport = nil,
        teleportIndex = 1,
        noclipIndex = 1,
    },
    toggles = {
        showBlips = false,
        clothingLocked = false,
        reportsInfoHidden = false,
        lazerDisabled = false,
    },
    reportFilterIndex = 1,
    vehicle = {
        freezeIndex = 1,
        cleanIndex = 1,
        copyCoordsIndex = 1,
        rockstarIndex = 1,
        customIndex = 1,
        repairIndex = 1,
        deleteIndex = 1,
        tpConfigIndex = 1,
        jobIndex = 1,
        job2Index = 1,
    }
}

return state
