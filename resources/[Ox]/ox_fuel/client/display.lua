-- =====================================================================
--  Affichage 3D sur la pompe pendant le plein (repris du lpFuel de la base)
--  « Station essence » : Prix (compteur à rouleaux) + Carburant (litres)
--  La page html/pump.html est rendue dans une DUI, puis dessinée en 3D
--  sur la pompe grâce au scaleform generic_texture_renderer (dossier stream).
-- =====================================================================
local config = require 'config'

local display = {}

local URL = ('nui://%s/html/pump.html'):format(GetCurrentResourceName())
local SF_NAME = 'generic_texture_renderer'
local WIDTH, HEIGHT = 1900, 1000
local SCALE = 0.15
local TXD, TXN = 'oxfuel_pump_txd', 'oxfuel_pump_tex'

local sfHandle, duiObj
local txdHandle = nil      -- dictionnaire de textures (créé une seule fois)
local texName = TXN        -- nom de texture, unique à chaque plein
local textureSet = false
local visible = false
local displayPos, forwardPoint, heading = nil, nil, 0.0
local price, fuel = 0, 0
local session = 0 -- évite qu'un ancien arrêt différé n'éteigne un nouvel écran

local function safeNumber(v, fallback)
	local n = tonumber(v)
	if not n or n ~= n or n == math.huge or n == -math.huge then return fallback or 0 end
	return n
end

local function send(payload)
	if duiObj then SendDuiMessage(duiObj, json.encode(payload)) end
end

local function frontOf(entity, distance)
	local c = GetEntityCoords(entity)
	local rad = math.rad(GetEntityHeading(entity))
	return vector3(c.x + distance * math.sin(rad), c.y + distance * math.cos(rad), c.z)
end

-- Le joueur est-il devant ou derrière la pompe ? (l'écran se place face à lui)
local function sideOfPump(playerCoords)
	local fwd = forwardPoint - displayPos
	fwd = fwd / #fwd
	local dir = playerCoords - displayPos
	dir = dir / #dir
	local dot = fwd.x * dir.x + fwd.y * dir.y
	if dot < -0.3 then return 'back' end
	return 'front'
end

local function cleanup()
	visible = false
	if duiObj then
		DestroyDui(duiObj)
		duiObj = nil
	end
	if sfHandle then
		SetScaleformMovieAsNoLongerNeeded(sfHandle)
		sfHandle = nil
	end
	textureSet = false
	displayPos, forwardPoint = nil, nil
end

--- Trouve l'objet « pompe » le plus proche (ox_fuel ne garde que ses coordonnées)
function display.findPump(coords, radius)
	local best, bestDist = nil, radius or 4.0
	for _, model in ipairs(config.pumpModels) do
		local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, radius or 4.0, model, false, false, false)
		if obj ~= 0 then
			local d = #(GetEntityCoords(obj) - coords)
			if d < bestDist then best, bestDist = obj, d end
		end
	end
	return best
end

--- Allume l'écran sur la pompe
function display.start(pump, startPrice, startFuel)
	cleanup()
	session += 1
	if not pump or not DoesEntityExist(pump) then return end

	price = safeNumber(startPrice, 0)
	fuel = safeNumber(startFuel, 0)

	sfHandle = RequestScaleformMovie(SF_NAME)
	local timeout = GetGameTimer() + 3000
	while not HasScaleformMovieLoaded(sfHandle) and GetGameTimer() < timeout do Wait(0) end
	if not HasScaleformMovieLoaded(sfHandle) then return cleanup() end

	duiObj = CreateDui(('%s?price=%s&fuel=%s'):format(URL, math.floor(price), math.floor(fuel)), WIDTH, HEIGHT)
	if not txdHandle then txdHandle = CreateRuntimeTxd(TXD) end
	-- nouveau nom de texture à chaque plein (un nom déjà utilisé ne peut pas être recréé)
	texName = ('%s_%d'):format(TXN, session)
	CreateRuntimeTextureFromDuiHandle(txdHandle, texName, GetDuiHandle(duiObj))

	local c = GetEntityCoords(pump)
	displayPos = vector3(c.x, c.y, c.z + 1.0)
	forwardPoint = frontOf(pump, 2.0)
	heading = GetEntityHeading(pump)
	visible = true

	SetTimeout(200, function()
		send({ type = 'updateGasStation', price = price, fuel = fuel })
	end)

	-- rendu 3D chaque frame tant que l'écran est allumé
	local mySession = session
	CreateThread(function()
		while session == mySession and visible and sfHandle and displayPos do
			if not textureSet then
				PushScaleformMovieFunction(sfHandle, 'SET_TEXTURE')
				PushScaleformMovieMethodParameterString(TXD)
				PushScaleformMovieMethodParameterString(texName)
				PushScaleformMovieFunctionParameterInt(0)
				PushScaleformMovieFunctionParameterInt(0)
				PushScaleformMovieFunctionParameterInt(WIDTH)
				PushScaleformMovieFunctionParameterInt(HEIGHT)
				PopScaleformMovieFunctionVoid()
				textureSet = true
			end

			local offset, rota = vector3(-2.7, -0.3, 2.3), 360.0 - heading
			if sideOfPump(GetEntityCoords(cache.ped)) == 'back' then
				offset, rota = vector3(2.7, 0.35, 2.3), 180.0 - heading
			end

			local h = math.rad(heading)
			local x = offset.x * math.cos(h) - offset.y * math.sin(h)
			local y = offset.x * math.sin(h) + offset.y * math.cos(h)

			DrawScaleformMovie_3dNonAdditive(sfHandle,
				displayPos.x + x, displayPos.y + y, displayPos.z + offset.z,
				0.0, 0.0, rota,
				0.0, 0.0, 0.0,
				SCALE, SCALE * (9 / 16),
				1, 2)
			Wait(0)
		end
	end)
end

--- Met à jour le prix (€) et le carburant (L) affichés
function display.update(newPrice, newFuel)
	price = safeNumber(newPrice, price)
	fuel = safeNumber(newFuel, fuel)
	send({ type = 'updateGasStation', price = price, fuel = fuel })
end

--- Éteint l'écran (petit délai pour laisser l'animation de fin)
function display.stop()
	if not duiObj then return cleanup() end
	send({ type = 'hideGasStation' })
	local s = session
	SetTimeout(500, function()
		if session == s then cleanup() end
	end)
end

--- Éteint l'écran après un délai, sauf si un nouveau plein a commencé entre-temps
function display.stopAfter(ms)
	local s = session
	SetTimeout(ms, function()
		if session == s then display.stop() end
	end)
end

AddEventHandler('onResourceStop', function(name)
	if name == GetCurrentResourceName() then cleanup() end
end)

return display
