Core.RegisterAddon("kidnp", "shared")

Kidnapping = {
    ['requiredPoliceCount'] = 4, -- required police count for start heist
    ['dispatchJobs'] = {'police', 'gn'},
    ['nextNapping'] = 7200, -- secondes : 2 h par joueur

    ['start'] = { -- start boss ped
        ped = {model = 'a_m_m_soucent_02', pos = vector3(-1386.66, -642.3594, 28.67375), heading = 211.53}
    },
    
    ['randomSpawnCoords'] = { -- kidnapped ped spawn
        {pos = vector3(-833.02, -350.74, 38.6802), heading = 243.42},
        {pos = vector3(-197.90, -864.60, 29.3243), heading = 246.03},
        {pos = vector3(-1104.408, 285.0004, 64.16111), heading = 246.03},
        {pos = vector3(-1975.924, 579.0988, 116.8162), heading = 246.03},
        {pos = vector3(390.7678, -766.8954, 29.29156), heading = 246.03},
        {pos = vector3(197.4907, 222.532, 105.5607), heading = 246.03},
        {pos = vector3(-1615.196, -488.0446, 36.88095), heading = 246.03},
        {pos = vector3(-1243.807, -1230.409, 7.063914), heading = 246.03},
        {pos = vector3(-576.9971, -1020.349, 22.178), heading = 246.03},
        {pos = vector3(829.864, -191.1314, 72.72975), heading = 246.03},
        {pos = vector3(-292.8145, -745.5143, 38.78014), heading = 246.03},
        {pos = vector3(-20.242, -1721.1, 29.2882), heading = 22.81}
    },
    
    ['query'] = {
        scenePos = vector3(568.450, -3123.8, 18.7686),
        sceneRot = vector3(0.0, 0.0, -90.0),
        laptopScenePos = vector3(565.9, -3123.0, 18.7686),
        laptopSceneRot = vector3(0.0, 0.0, 0.0),
        tripodPos = vector3(570.572, -3123.8, 17.7086),
        cameraPos = vector3(570.572, -3123.755, 19.2986),
        cameraHeading = -90.0
    },
    
    videoRecordItem = 'videorecord', -- add database item
    pedToKidnapped = 'a_m_m_prolhost_01',
    rewardCash = 4000, -- reward cash to video record
    randomRewardItems = { 
      'burger'-- reward random item for sell video record
    },

    ['objects_1'] = {
        'prop_cs_wrench'
    },
    ['animations_1'] = {
        {'wrench_idle_player', 'wrench_idle_victim', 'wrench_idle_chair', 'wrench_idle_wrench'},
        {'wrench_attack_left_player', 'wrench_attack_left_victim', 'wrench_attack_left_chair', 'wrench_attack_left_wrench'},
        {'wrench_attack_mid_player', 'wrench_attack_mid_victim', 'wrench_attack_mid_chair', 'wrench_attack_mid_wrench'},
        {'wrench_attack_right_player', 'wrench_attack_right_victim', 'wrench_attack_right_chair', 'wrench_attack_right_wrench'},
    },
    ['objects_2'] = {
        'w_am_jerrycan',
        'p_loose_rag_01_s'
    },
    ['animations_2'] = {
        {'waterboard_idle_player', 'waterboard_idle_victim', 'waterboard_idle_chair', 'waterboard_idle_jerrycan', 'waterboard_idle_rag'},
        {'waterboard_kick_player', 'waterboard_kick_victim', 'waterboard_kick_chair', 'waterboard_kick_jerrycan', 'waterboard_kick_rag'},
        {'waterboard_loop_player', 'waterboard_loop_victim', 'waterboard_loop_chair', 'waterboard_loop_jerrycan', 'waterboard_loop_rag'},
        {'waterboard_outro_player', 'waterboard_outro_victim', 'waterboard_outro_chair', 'waterboard_outro_jerrycan', 'waterboard_outro_rag'}
    },
    ['objects_3'] = {
        'prop_pliers_01'
    },
    ['animations_3'] = {
        {'pull_tooth_intro_player', 'pull_tooth_intro_victim', 'pull_tooth_intro_pliers'},
        {'pull_tooth_idle_player', 'pull_tooth_idle_victim', 'pull_tooth_idle_pliers'},
        {'pull_tooth_loop_player', 'pull_tooth_loop_victim', 'pull_tooth_loop_pliers'},
        {'pull_tooth_outro_b_player', 'pull_tooth_outro_b_victim', 'pull_tooth_outro_b_pliers'},
    }
}