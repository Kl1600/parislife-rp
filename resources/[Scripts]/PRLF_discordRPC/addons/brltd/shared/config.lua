Core.RegisterAddon("brltd", "shared")

LTD = {}

LTD.RequirePolice = true
LTD.PoliceCount = 2
LTD.PoliceJobs = { 'police', 'gn' }

LTD.RegisterRobberyItem = 'lockpick'
LTD.RegisterMinCooldown = 10
LTD.RegisterMaxCooldown = 20
LTD.RegisterRewardItem = 'black_money'
LTD.RegisterRewardRandom = true
LTD.RegisterRewardQuantity = 1000
LTD.RegisterRewardMinQuantity = 2000
LTD.RegisterRewardMaxQuantity = 3000
LTD.LockpickBreakChance = 50

LTD.SafeMinCooldown = 10
LTD.SafeMaxCooldown = 20
LTD.SafeRewardItem = 'black_money'
LTD.SafeRewardRandom = true
LTD.SafeRewardQuantity = 2000
LTD.SafeRewardMinQuantity = 2000
LTD.SafeRewardMaxQuantity = 3000

LTD.ProgressCircle = {
    position         = 'middle',
    registerDuration = 50000,
    safeDuration     = 50000,
}

LTD.Locations = {
    Registers = {
        vec3(-3041.3566, 584.2665, 8.0235),
        vec3(-3244.5734, 1000.6577, 12.9453),
        vec3(1729.3294, 6417.1230, 35.1519),
        vec3(1698.3787, 4923.2553, 42.2410),
        vec3(1959.3229, 3742.2895, 32.4584),
        vec3(548.9014, 2668.9414, 42.2711),
        vec3(2676.2124, 3280.9694, 55.3558),
        vec3(2554.875, 381.3857, 108.7376),
        vec3(373.5953, 328.5891, 103.6810),
        vec3(-1820.5584, 793.9172, 138.2765),
        vec3(-47.2251, -1757.5423, 29.5983),
        vec3(1164.1452, -322.7899, 69.3824),
    },
    Safes = {
        [1]  = vec3(-3048.2958, 585.4102, 7.2009),
        [2]  = vec3(1734.9835, 6421.3173, 34.3080),
        [3]  = vec3(1708.1695, 4920.8208, 41.3514),
        [4]  = vec3(1959.0202, 3749.3291, 31.6847),
        [5]  = vec3(546.5106, 2662.3266, 41.5089),
        [6]  = vec3(2672.3398, 3286.8269, 54.6214),
        [7]  = vec3(2548.7395, 384.8841, 107.9211),
        [8]  = vec3(378.2658, 333.8557, 102.9076),
        [9]  = vec3(-1829.5384, 798.4634, 137.5601),
        [10] = vec3(-43.8009, -1748.0804, 28.7776),
        [11] = vec3(1159.0540, -314.1202, 68.5665),
    }
}
