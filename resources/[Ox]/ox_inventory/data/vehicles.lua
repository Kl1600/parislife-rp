return {
	-- 0	vehicle has no storage
	-- 1	vehicle has no trunk storage
	-- 2	vehicle has no glovebox storage
	-- 3	vehicle has trunk in the hood
	Storage = {
		[`jester`] = 3,
		[`adder`] = 3,
		[`osiris`] = 1,
		[`pfister811`] = 1,
		[`penetrator`] = 1,
		[`autarch`] = 1,
		[`bullet`] = 1,
		[`cheetah`] = 1,
		[`cyclone`] = 1,
		[`voltic`] = 1,
		[`reaper`] = 3,
		[`entityxf`] = 1,
		[`t20`] = 1,
		[`taipan`] = 1,
		[`tezeract`] = 1,
		[`torero`] = 3,
		[`turismor`] = 1,
		[`fmj`] = 1,
		[`infernus`] = 1,
		[`italigtb`] = 3,
		[`italigtb2`] = 3,
		[`nero2`] = 1,
		[`vacca`] = 3,
		[`vagner`] = 1,
		[`visione`] = 1,
		[`prototipo`] = 1,
		[`zentorno`] = 1,
		[`trophytruck`] = 0,
		[`trophytruck2`] = 0,
	},

	-- slots, maxWeight; default weight is 8000 per slot
	glovebox = {
		[0] = {11, 16000},		-- Compact
		[1] = {11, 16000},		-- Sedan
		[2] = {11, 16000},		-- SUV
		[3] = {11, 16000},		-- Coupe
		[4] = {11, 16000},		-- Muscle
		[5] = {11, 16000},		-- Sports Classic
		[6] = {11, 16000},		-- Sports
		[7] = {11, 16000},		-- Super
		[8] = {5, 10000},		-- Motorcycle
		[9] = {11, 16000},		-- Offroad
		[10] = {11, 16000},		-- Industrial
		[11] = {11, 16000},		-- Utility
		[12] = {11, 16000},		-- Van
		[14] = {31, 16000},	-- Boat
		[15] = {31, 16000},	-- Helicopter
		[16] = {51, 60000},	-- Plane
		[17] = {11, 16000},		-- Service
		[18] = {11, 16000},		-- Emergency
		[19] = {11, 16000},		-- Military
		[20] = {11, 16000},		-- Commercial (trucks)
		models = {
			[`xa21`] = {11, 16000}
		}
	},

	trunk = {
		[0] = {21, 50000},		-- Compact
		[1] = {41, 50000},		-- Sedan
		[2] = {51, 50000},		-- SUV
		[3] = {31, 50000},		-- Coupe
		[4] = {41, 50000},		-- Muscle
		[5] = {31, 50000},		-- Sports Classic
		[6] = {31, 50000},		-- Sports
		[7] = {21, 50000},		-- Super
		[8] = {5, 25000},		-- Motorcycle
		[9] = {51, 50000},		-- Offroad
		[10] = {51, 50000},	-- Industrial
		[11] = {41, 50000},	-- Utility
		[12] = {61, 55000},	-- Van
		-- [14] -- Boat
		-- [15] -- Helicopter
		-- [16] -- Plane
		[17] = {41, 50000},	-- Service
		[18] = {41, 50000},	-- Emergency
		[19] = {41, 50000},	-- Military
		[20] = {61, 50000},	-- Commercial
		models = {
			[`box`] = {11, 150000},
			[`cam5`] = {11, 150000},
			[`cam6`] = {11, 150000},
			[`cam7`] = {11, 150000},
			[`mule2`] = {11, 150000}
		},
	}
}
