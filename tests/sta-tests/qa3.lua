-- Regressions for the 0.1.3 QA pass, isolated from the other test networks.
local scenes = require("__sta-suites__/scenes")
local qa3 = {}
local PICK, BETTER, LOADED = "sta-double-shot", "sta-laser-round", "sta-weak-laser"
local TURRET = "sta-laser-turret"
local MOD = "smart-turret-ammo"
local ROW = -1500

function qa3.setup(f)
	local s = game.surfaces.nauvis
	local slow = scenes.slow_force()
	local _, last = scenes.long_network(s, slow, 0, ROW, 2, 40,
		{{name = PICK, count = 20}, {name = BETTER, count = 40}})
	local Q = {}
	storage.qa3 = Q
	Q.waiting = scenes.turret(s, slow, last + 30, ROW + 7, nil, TURRET)
	remote.call(MOD, "set_turret_ammo", Q.waiting, PICK, "normal")

	local chest = scenes.base(s, f, 500, ROW, {{name = BETTER, count = 200}})
	chest.insert{name = TURRET, count = 1}
	Q.loaded = scenes.turret(s, f, 500, ROW + 12, {name = LOADED, count = 20}, TURRET)
	remote.call(MOD, "set_turret_ammo", Q.loaded, PICK, "uncommon")
	Q.ghost_pos = {510, ROW + 12}
end

function qa3.on_tick(tick)
	local Q = storage.qa3
	if not Q.blocked_at and scenes.wants(Q.waiting, PICK) then
		-- Change the rule while this request is open, before the slow robots can deliver.
		Q.blocked_at = tick
		remote.call(MOD, "set_ammo_score", PICK, false)
		Q.withdrawn = not scenes.wants(Q.waiting, PICK)
		Q.clone = Q.loaded.clone{position = {505, ROW + 12}}
		local s = Q.loaded.surface
		s.create_entity{name = "entity-ghost", inner_name = TURRET, force = Q.loaded.force, position = Q.ghost_pos,
			tags = {sta_ammo = {name = PICK, quality = "uncommon"}}}
	end
	if tick == 600 then
		local name, _, count = scenes.ammo_of(Q.loaded)
		Q.kept = name == LOADED and count == 20 and not Q.loaded.item_request_proxy
		Q.kept_detail = scenes.describe(Q.loaded)
		Q.loaded.get_inventory(defines.inventory.turret_ammo).clear()
	elseif tick == 3000 then
		Q.fallback = scenes.ammo_of(Q.loaded)
		Q.pending_result = scenes.describe(Q.waiting)
		-- The blocked pick on the slow turret also waits for it to become eligible again.
		Q.waiting_got_alternative = scenes.ammo_of(Q.waiting) == BETTER
		remote.call(MOD, "set_ammo_score", PICK, nil)
	end
end

function qa3.final_checks(check)
	local Q = storage.qa3
	check("QA3 R1: blocking ammo withdraws a pending delivery and the empty turret gets allowed ammo",
		Q.blocked_at and Q.withdrawn and Q.waiting_got_alternative,
		"blocked at " .. tostring(Q.blocked_at) .. "; withdrawn: " .. tostring(Q.withdrawn) .. "; " .. Q.pending_result)
	check("QA3 R2: a blocked pick leaves loaded ammo alone until it is used up",
		Q.kept and Q.fallback == BETTER, Q.kept_detail .. "; after emptying: " .. tostring(Q.fallback))

	local function pick_text(t)
		local p = t and remote.call(MOD, "get_turret_ammo", t)
		return p and p.name .. "/" .. p.quality or "none"
	end
	local expected = PICK .. "/uncommon"
	local built = game.surfaces.nauvis.find_entities_filtered{name = TURRET, position = Q.ghost_pos, radius = 0.5}[1]
	check("QA3 R3: a clone keeps the pick that was blocked when it was cloned",
		Q.clone and pick_text(Q.clone) == expected, "clone: " .. pick_text(Q.clone))
	check("QA3 R3: a blueprint turret keeps the pick that was blocked when it was built",
		built and pick_text(built) == expected, "turret built: " .. tostring(built ~= nil) .. "; pick: " .. pick_text(built))

	local info = remote.call(MOD, "get_ammo_info", PICK)
	check("QA3 R4: both deliveries of the same 30-damage projectile count",
		info.allowed and info.score == 60, "score " .. tostring(info.score))
end

return qa3
