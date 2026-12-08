-- Regressions for the 0.1.4 QA pass.
local scenes = require("__sta-suites__/scenes")
local qa4 = {}
local MOD = "smart-turret-ammo"
local RED = "piercing-rounds-magazine"
local BLOCKED, ALLOWED = "cannon-shell", "explosive-cannon-shell"

function qa4.setup()
	local s = game.surfaces.nauvis
	-- No network can deliver to this force, so both entries are still present at the rule change.
	local f = game.create_force("sta-qa4-isolated")
	for _, other in pairs({game.forces.player, game.forces.enemy}) do
		f.set_cease_fire(other, true)
		other.set_cease_fire(f, true)
	end
	scenes.ground(s, 980, -1520, 1020, -1480)
	local t = s.create_entity{name = "sta-cannon-turret", position = {1000, -1500}, force = f}
	local proxy = s.create_entity{name = "item-request-proxy", position = t.position, force = f, target = t,
		modules = {
			{id = {name = BLOCKED, quality = "normal"}, items = {in_inventory = {{inventory = defines.inventory.turret_ammo, stack = 0, count = 20}}}},
			{id = {name = ALLOWED, quality = "uncommon"}, items = {in_inventory = {{inventory = defines.inventory.turret_ammo, stack = 0, count = 1}}}},
		}}
	script.raise_script_built{entity = t}
	storage.qa4_proxy = proxy
end

function qa4.on_tick(tick)
	if tick ~= 100 then return end
	local proxy = storage.qa4_proxy
	local before = proxy.valid and #proxy.item_requests or 0
	remote.call(MOD, "set_ammo_score", BLOCKED, false)
	local remaining = proxy.valid and proxy.item_requests or {}
	storage.qa4_proxy_ok = before == 2 and #remaining == 1 and remaining[1].name == ALLOWED
		and remaining[1].quality == "uncommon" and remaining[1].count == 1
	storage.qa4_proxy_detail = before .. " items before blocking; " .. #remaining .. " after"
	remote.call(MOD, "set_ammo_score", BLOCKED, nil)
end

function qa4.final_checks(check)
	check("QA4 R3: blocking an item in a multi-item ammo request preserves the other item",
		storage.qa4_proxy_ok, storage.qa4_proxy_detail)
end

local function panel(player)
	return player.gui.relative.sta_panel
end

local function offers(frame, name)
	local picker = frame and frame.children[1].sta_pick
	if not picker then return false end
	for _, allowed in pairs(picker.elem_filters[1].name) do
		if allowed == name then return true end
	end
	return false
end

function qa4.gui_tick(tick, check)
	local player = game.get_player(1)
	if tick == 1 then
		player.set_controller{type = defines.controllers.god}
		player.teleport({8, 10}, game.surfaces.nauvis)
		local t = storage.T.empty_gun
		remote.call(MOD, "set_turret_ammo", t, RED, "uncommon")
		player.opened = t
		local frame = panel(player)
		local selected = frame and frame.children[1].sta_pick.elem_value
		check("QA4 GUI: opening a turret shows its saved pick and quality",
			selected and selected.name == RED and selected.quality == "uncommon", tostring(selected and selected.name))
		remote.call(MOD, "set_ammo_score", RED, false)
		frame = panel(player)
		local blocked = frame and frame.sta_status.caption[1] == "sta-gui.blocked"
		check("QA4 R1: blocking the picked ammo refreshes the open panel",
			blocked and not offers(frame, RED) and frame.children[1].sta_pick.elem_value == nil,
			"red still offered: " .. tostring(offers(frame, RED)))
		remote.call(MOD, "set_ammo_score", RED, nil)
		frame = panel(player)
		selected = frame and frame.children[1].sta_pick.elem_value
		check("QA4 GUI: unblocking restores the saved pick in the open panel",
			selected and selected.name == RED and selected.quality == "uncommon", tostring(selected and selected.name))
		local names = frame.children[1].sta_pick.elem_filters[1].name
		for _, name in pairs(names) do remote.call(MOD, "set_ammo_score", name, false) end
		frame = panel(player)
		local empty = frame and not frame.children[1].sta_pick
		check("QA4 GUI: blocking all ammo removes the picker from the open panel", empty,
			"picker removed: " .. tostring(empty))
		for _, name in pairs(names) do remote.call(MOD, "set_ammo_score", name, nil) end
		check("QA4 GUI: allowing ammo again brings the picker back", offers(panel(player), RED),
			"red offered: " .. tostring(offers(panel(player), RED)))
		t.destroy()
	elseif tick == 70 then
		check("QA4 R2: destroying the open turret removes its relative panel", not panel(player),
			"panel remains: " .. tostring(panel(player) ~= nil))
		player.opened = storage.T.yellow_gun
		player.opened = nil
		check("QA4 GUI: closing another turret removes its relative panel", not panel(player),
			"panel remains: " .. tostring(panel(player) ~= nil))
		player.opened = storage.T.yellow_gun
		local other = game.create_surface("sta-qa4-gui")
		storage.qa4_changed_surface = player.teleport({0, 0}, other)
	elseif tick == 130 then
		check("QA4 GUI: changing surfaces clears the turret panel", storage.qa4_changed_surface and not panel(player),
			"panel remains: " .. tostring(panel(player) ~= nil))
		print("STA DONE failures=" .. (storage.failed or 0))
		script.finish_test((storage.failed or 0) == 0)
	end
end

return qa4
