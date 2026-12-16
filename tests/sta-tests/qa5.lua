-- Regressions for the 0.1.5 QA pass.
local scenes = require("__sta-suites__/scenes")
local qa5 = {}
local MOD = "smart-turret-ammo"
local YELLOW, RED = "firearm-magazine", "piercing-rounds-magazine"

local function turret(s, f, x, y)
	return s.create_entity{name = "gun-turret", position = {x, y}, force = f}
end

function qa5.setup()
	local s = game.surfaces.nauvis
	local f = game.create_force("sta-qa5")
	for _, other in pairs({game.forces.player, game.forces.enemy}) do
		f.set_cease_fire(other, true)
		other.set_cease_fire(f, true)
	end
	scenes.ground(s, 1180, -1520, 1220, -1480)
	-- No power, so the robot never leaves and the request stays open.
	local rp = s.create_entity{name = "roboport", position = {1200, -1500}, force = f}
	rp.insert{name = "construction-robot", count = 1}
	s.create_entity{name = "storage-chest", position = {1204, -1500}, force = f}.insert{name = RED, count = 10, quality = "uncommon"}
	local first = turret(s, f, 1208, -1494)
	local modules = {}
	for _, line in pairs({{YELLOW, "normal"}, {RED, "uncommon"}}) do
		table.insert(modules, {id = {name = line[1], quality = line[2]},
			items = {in_inventory = {{inventory = defines.inventory.turret_ammo, stack = 0, count = 10}}}})
	end
	s.create_entity{name = "item-request-proxy", position = first.position, force = f, target = first, modules = modules}
	script.raise_script_built{entity = first}
	storage.qa5_force = f
end

function qa5.on_tick(tick)
	if tick == 100 then
		local s = game.surfaces.nauvis
		storage.qa5_second = turret(s, storage.qa5_force, 1208, -1490)
		script.raise_script_built{entity = storage.qa5_second}
	elseif tick == 300 then
		storage.qa5_second_wants = scenes.describe(storage.qa5_second)
		storage.qa5_taken = scenes.wants(storage.qa5_second, RED)

		local t = storage.T.empty_gun
		local function pick()
			local c = remote.call(MOD, "get_turret_ammo", t)
			return c and c.name or "none"
		end
		local before = remote.call(MOD, "get_turret_ammo", t)
		remote.call(MOD, "set_turret_ammo", t, YELLOW)
		remote.call(MOD, "set_turret_ammo", t, "rocket") -- a gun turret can't fire it
		local after_wrong = pick()
		remote.call(MOD, "set_turret_ammo", t, "sta-no-such-ammo")
		storage.qa5_pick = after_wrong .. ", then " .. pick()
		remote.call(MOD, "set_turret_ammo", t, nil)
		storage.qa5_cleared = pick()
		if before then remote.call(MOD, "set_turret_ammo", t, before.name, before.quality) end
	end
end

function qa5.final_checks(check)
	local info = remote.call(MOD, "get_ammo_info", "sta-chain-round")
	check("QA5 chain damage counts towards an ammo's score", info.score == 40, "score " .. tostring(info.score))
	check("QA5 every line of an adopted request is reserved", storage.qa5_taken == false, tostring(storage.qa5_second_wants))
	check("QA5 a rejected remote pick leaves the old one", storage.qa5_pick == YELLOW .. ", then " .. YELLOW, storage.qa5_pick)
	check("QA5 a remote nil pick still clears", storage.qa5_cleared == "none", storage.qa5_cleared)
end

return qa5
