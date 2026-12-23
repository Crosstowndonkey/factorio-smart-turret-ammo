-- Regressions for the 0.1.6 QA pass.
local scenes = require("__sta-suites__/scenes")
local qa6 = {}
local MOD = "smart-turret-ammo"
local YELLOW, RED = "firearm-magazine", "piercing-rounds-magazine"

local function pick(t)
	local c = remote.call(MOD, "get_turret_ammo", t)
	return c and (c.name .. "/" .. c.quality) or "none"
end

function qa6.setup()
	scenes.ground(game.surfaces.nauvis, 1380, -1520, 1420, -1480)
end

function qa6.on_tick(tick)
	if tick ~= 100 then return end
	local s = game.surfaces.nauvis
	local function turret(x, y)
		return s.create_entity{name = "gun-turret", position = {x, y}, force = "player", raise_built = true}
	end
	local source = turret(1390, -1510)
	local inv = game.create_inventory(1)
	local bp = inv[1]
	bp.set_stack{name = "blueprint"}
	bp.create_blueprint{surface = s, force = "player", area = source.selection_box}
	-- the game's own build of a blueprint over a turret that is already standing
	local function paste_over(old, tag)
		local t = turret(1400, -1500)
		remote.call(MOD, "set_turret_ammo", t, old)
		if tag then bp.set_blueprint_entity_tag(1, "sta_ammo", tag) else bp.set_blueprint_entity_tags(1, {}) end
		bp.build_blueprint{surface = s, force = "player", position = t.position, raise_built = true}
		local result = pick(t)
		t.destroy()
		return result
	end
	storage.qa6 = {
		new = paste_over(nil, {name = RED, quality = "normal"}),
		changed = paste_over(YELLOW, {name = RED, quality = "normal"}),
		untagged = paste_over(YELLOW, nil),
		bad = paste_over(YELLOW, {name = "sta-no-such-ammo"}) .. " " .. paste_over(YELLOW, 42),
	}
	source.destroy()
	inv.destroy()
end

function qa6.final_checks(check)
	local function score(name) return remote.call(MOD, "get_ammo_info", name).score end
	local same, special, none = score("sta-same-for-all"), score("sta-turret-special"), score("sta-no-turret-entry")
	check("QA6 ammo with the same effect listed per shooter is counted once", same == 6, "score " .. tostring(same))
	check("QA6 ammo with an effect of its own for turrets is ranked by that", special == 9, "score " .. tostring(special))
	check("QA6 ammo without a turret entry is ranked by its default one", none == 4, "score " .. tostring(none))
	local Q = storage.qa6
	check("QA6 a blueprint pasted over a standing turret sets its pick", Q.new == RED .. "/normal", Q.new)
	check("QA6 ... and replaces an older pick", Q.changed == RED .. "/normal", Q.changed)
	check("QA6 a blueprint without a pick leaves the turret's own", Q.untagged == YELLOW .. "/normal", Q.untagged)
	check("QA6 a broken tag in a pasted blueprint is ignored", Q.bad == YELLOW .. "/normal " .. YELLOW .. "/normal", Q.bad)
end

return qa6
