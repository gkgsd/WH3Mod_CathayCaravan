-- Caravan Operations
-- A regional-stop activity system for Cathayan caravans.

function jbg_caravan_operations()

_G.JBG_CARAVAN_OPS = _G.JBG_CARAVAN_OPS or {}
local ops = _G.JBG_CARAVAN_OPS

ops.version = 18
ops.panel_id = "jbg_caravan_operations_panel"
ops.launcher_holder_id = "jbg_caravan_operations_holder"
ops.launcher_factory_id = "jbg_caravan_operations_factory_v10"
ops.previous_launcher_factory_id = "jbg_caravan_operations_factory_v9"
ops.launcher_button_id = "jbg_caravan_operations_icon_button_v18"
ops.previous_launcher_button_id = "jbg_caravan_operations_icon_button_v17"
ops.launcher_art_id = "jbg_caravan_operations_icon_art_v18"
ops.previous_launcher_art_id = "jbg_caravan_operations_icon_art_v17"
ops.malformed_launcher_button_id = "jbg_caravan_operations_icon"
ops.legacy_launcher_button_id = "jbg_caravan_operations_button"
ops.button_template = "UI/Common UI/scripted_tour_skip_button.twui.xml"
ops.launcher_template = "ui/templates/round_small_button"
ops.launcher_icon_path = "ui/skins/default/jbg_caravan_operations/icons/icon_caravan_operations.png"
ops.panel_template = "UI/Campaign UI/jbg_caravan_operations.twui.xml"
ops.selected_index = ops.selected_index or 1
ops.page = ops.page or "home"
ops.region_by_master = ops.region_by_master or {}
ops.visits = ops.visits or {}
ops.mercenary_contracts = ops.mercenary_contracts or {}
ops.trade_goods = ops.trade_goods or {}
ops.carried_reward = ops.carried_reward or {}
ops.active_contract = ops.active_contract or {}
ops.suspicion = ops.suspicion or {}
ops.republic_support = ops.republic_support or {}
ops.safe_conduct = ops.safe_conduct or {}
ops.last_republic_turn = ops.last_republic_turn or -100
local HOME_HINT = "Choose a place to visit. A caravan receives two Visit Actions in each new region."
local ACTION_HINT = "Choose an action. A successful operation spends one Visit Action."
ops.last_result = ops.last_result or HOME_HINT
ops.ui = ops.ui or {}

local CONFIG = {
	visit_actions = 2,
	mercenary_moves = 3,
	blueprint_cost = 250,
	dissident_gold_cost = 500,
	dissident_cargo_cost = 200,
	peace_cargo_floor = 300,
	republic_support_per_action = 25,
	republic_support_gold = 2000,
	republic_support_cargo = 500,
	republic_final_gold = 5000,
	republic_final_cargo = 500,
	republic_cooldown = 10,
	dragon_hunt_gold = 1500
}

local UNIT_POOLS = {
	wh3_main_cth_cathay = {
		{unit = "wh3_main_cth_inf_peasant_spearmen_1", label = "Peasant Spearmen", cost = 600},
		{unit = "wh3_main_cth_inf_jade_warriors_0", label = "Jade Warriors", cost = 1100}
	},
	wh3_main_ksl_kislev = {
		{unit = "wh3_main_ksl_inf_kossars_0", label = "Kossars", cost = 700},
		{unit = "wh3_main_ksl_inf_armoured_kossars_0", label = "Armoured Kossars", cost = 1200}
	},
	wh3_main_ogr_ogre_kingdoms = {
		{unit = "wh3_main_ogr_inf_ogres_0", label = "Ogre Bulls", cost = 800},
		{unit = "wh3_main_ogr_mon_sabretusk_pack_0", label = "Sabretusk Pack", cost = 1200}
	},
	wh_main_emp_empire = {
		{unit = "wh_main_emp_inf_spearmen_0", label = "Empire Spearmen", cost = 650},
		{unit = "wh_main_emp_inf_crossbowmen", label = "Crossbowmen", cost = 1000}
	},
	wh_main_dwf_dwarfs = {
		{unit = "wh_main_dwf_inf_dwarf_warrior_0", label = "Dwarf Warriors", cost = 800},
		{unit = "wh_main_dwf_inf_quarrellers_0", label = "Quarrellers", cost = 1100}
	},
	wh_main_grn_greenskins = {
		{unit = "wh_main_grn_inf_orc_boyz", label = "Orc Boyz", cost = 650},
		{unit = "wh_main_grn_inf_goblin_archers", label = "Goblin Archers", cost = 800}
	},
	wh_main_vmp_vampire_counts = {
		{unit = "wh_main_vmp_inf_skeleton_warriors_0", label = "Skeleton Warriors", cost = 600},
		{unit = "wh_main_vmp_inf_crypt_ghouls", label = "Crypt Ghouls", cost = 950}
	},
	wh3_dlc23_chd_chaos_dwarfs = {
		{unit = "wh3_dlc23_chd_inf_hobgoblin_cutthroats", label = "Hobgoblin Cutthroats", cost = 700},
		{unit = "wh3_dlc23_chd_inf_hobgoblin_archers", label = "Hobgoblin Archers", cost = 950}
	}
}

local DEFAULT_POOL = {
	{unit = "wh3_main_ogr_inf_ogres_0", label = "Road Ogre Mercenaries", cost = 800},
	{unit = "wh3_main_ogr_mon_sabretusk_pack_0", label = "Sabretusk Handlers", cost = 1200}
}

local GOODS = {
	wh3_main_cth_cathay = {name = "silk and porcelain", buy = 650, cargo = 200, delivery = 900},
	wh3_main_ksl_kislev = {name = "furs and amber", buy = 600, cargo = 200, delivery = 950},
	wh3_main_ogr_ogre_kingdoms = {name = "ivory and mountain spices", buy = 700, cargo = 200, delivery = 1100},
	wh_main_emp_empire = {name = "finished tools and wine", buy = 650, cargo = 200, delivery = 1000},
	wh_main_dwf_dwarfs = {name = "ore and gemstones", buy = 750, cargo = 200, delivery = 1200},
	wh_main_grn_greenskins = {name = "salvaged iron", buy = 500, cargo = 200, delivery = 850},
	wh_main_vmp_vampire_counts = {name = "rare medicinal reagents", buy = 550, cargo = 200, delivery = 1000},
	wh3_dlc23_chd_chaos_dwarfs = {name = "black iron and machinery", buy = 800, cargo = 200, delivery = 1300}
}

local DEFAULT_GOOD = {name = "regional curiosities", buy = 650, cargo = 200, delivery = 950}

local VENUE_ART = {
	mercenary = "ui/skins/default/jbg_caravan_operations/venues/venue_mercenary_hall.png",
	city = "ui/skins/default/jbg_caravan_operations/venues/venue_city_hall.png",
	tavern = "ui/skins/default/jbg_caravan_operations/venues/venue_tavern.png",
	secret = "ui/skins/default/jbg_caravan_operations/venues/venue_secret_gathering.png"
}

local REPUBLIC_BLACKLIST = {
	rebels = true,
	wh3_main_ogr_ogre_kingdoms_qb1 = true,
	wh3_main_rogue_the_hung_warband = true
}

local DYNAMIC_BUTTON_IDS = {
	"jbg_ops_venue_mercenary", "jbg_ops_venue_city", "jbg_ops_venue_tavern", "jbg_ops_venue_secret",
	"jbg_ops_venue_hero",
	"jbg_ops_venue_mercenary_label", "jbg_ops_venue_city_label", "jbg_ops_venue_tavern_label", "jbg_ops_venue_secret_label",
	"jbg_ops_venue_hero_label",
	"jbg_ops_hire_1", "jbg_ops_hire_2", "jbg_ops_hire_bulk",
	"jbg_ops_buy_goods", "jbg_ops_sell_cargo", "jbg_ops_broker_peace", "jbg_ops_republic_support", "jbg_ops_republic_proclaim",
	"jbg_ops_accept_dragon",
	"jbg_ops_steal_blueprint", "jbg_ops_fund_dissidents",
	"jbg_ops_back", "jbg_ops_previous", "jbg_ops_next"
}

local LISTENERS = {
	"jbg_ops_caravan_panel_opened",
	"jbg_ops_caravan_panel_closed",
	"jbg_ops_ui_clicks",
	"jbg_ops_track_position",
	"jbg_ops_dragon_battle_result",
	"jbg_ops_deliver_reward"
}

for _, name in ipairs(LISTENERS) do
	core:remove_listener(name)
end

local function valid_uic(uic)
	return uic and is_uicomponent(uic)
end

local function log(message)
	out("[JBG Caravan Operations] " .. tostring(message))
end

local function get_local_faction()
	local faction = cm:get_local_faction(true)
	if faction and not faction:is_null_interface() then
		return faction
	end
	return nil
end

local function get_master_character(caravan)
	if not caravan or caravan:is_null_interface() then return nil end
	local master = caravan:caravan_master()
	if not master or master:is_null_interface() then return nil end
	local character = master:character()
	if character and not character:is_null_interface() then return character end
	return nil
end

local function get_master_key(caravan)
	local character = get_master_character(caravan)
	return character and tostring(character:command_queue_index()) or nil
end

local function get_active_caravans()
	local faction = get_local_faction()
	local result = {}
	if not faction then return result end
	local system = cm:model():world():caravans_system()
	local faction_caravans = system:faction_caravans_by_key(faction:name())
	if faction_caravans:is_null_interface() then return result end
	local list = faction_caravans:active_caravans()
	for i = 0, faction_caravans:number_of_active_caravans() - 1 do
		result[#result + 1] = list:item_at(i)
	end
	return result
end

local function current_caravan()
	local caravans_list = get_active_caravans()
	if #caravans_list == 0 then
		ops.selected_index = 0
		return nil, caravans_list
	end
	if ops.selected_index < 1 then ops.selected_index = 1 end
	if ops.selected_index > #caravans_list then ops.selected_index = #caravans_list end
	return caravans_list[ops.selected_index], caravans_list
end

local function region_for_caravan(caravan)
	local key = get_master_key(caravan)
	local region_key = key and ops.region_by_master[key] or nil
	if region_key then
		local region = cm:get_region(region_key)
		if region and not region:is_null_interface() then return region end
	end
	local character = get_master_character(caravan)
	if character and character:has_region() then return character:region() end
	return nil
end

local function region_owner(region)
	if not region or region:is_null_interface() then return nil end
	local owner = region:owning_faction()
	if owner and not owner:is_null_interface() then return owner end
	return nil
end

local function localised(key, fallback)
	local text = common.get_localised_string(key)
	if text and text ~= "" then return text end
	return fallback
end

local function display_character_name(character)
	if not character then return "Unknown caravan master" end
	return localised(character:get_forename(), "Caravan master " .. tostring(character:command_queue_index()))
end

local function display_region_name(region)
	if not region then return "Between regions" end
	return localised("regions_onscreen_" .. region:name(), region:name())
end

local function display_faction_name(faction)
	if not faction then return "No recognized ruler" end
	return localised("factions_screen_name_" .. faction:name(), faction:name())
end

local function force_size(caravan)
	if not caravan or caravan:is_null_interface() then return 0 end
	return caravan:caravan_force():unit_list():num_items()
end

local function reward_name(key)
	if key == "stolen_blueprint" then return "Stolen blueprint" end
	if key == "dragon_egg" then return "Dragon egg" end
	return "None"
end

local function contract_name(contract)
	if not contract then return "None" end
	if contract.kind == "dragon_egg" then
		return contract.battle_started and "Dragon Egg Hunt: battle" or "Dragon Egg Hunt: accepted"
	end
	return contract.kind or "Unknown"
end

local function ensure_visit(caravan, region)
	local key = get_master_key(caravan)
	if not key or not region then return nil end
	local visit = ops.visits[key]
	if not visit or visit.region ~= region:name() then
		visit = {
			region = region:name(),
			id = (visit and visit.id or 0) + 1,
			actions = CONFIG.visit_actions,
			rumour_seen = false
		}
		ops.visits[key] = visit
		ops.page = "home"
		log("New regional visit for master " .. key .. " at " .. region:name())
	end
	return visit
end

local function current_context()
	local faction = get_local_faction()
	local caravan, caravans_list = current_caravan()
	local region = caravan and region_for_caravan(caravan) or nil
	local owner = region_owner(region)
	local visit = caravan and region and ensure_visit(caravan, region) or nil
	local key = caravan and get_master_key(caravan) or nil
	return faction, caravan, caravans_list, region, owner, visit, key
end

local function faction_can_pay(faction, amount)
	return faction and faction:treasury() >= amount
end

local function spend_visit_action(visit)
	visit.actions = math.max(0, (visit.actions or 0) - 1)
end

local function set_result(text)
	ops.last_result = text
	if valid_uic(ops.ui.status) then
		ops.ui.status:SetStateText(text, "from script")
	end
	log(text)
end

local function preflight(require_region, require_action)
	if cm:is_multiplayer() then
		return nil, nil, nil, nil, nil, nil, "Caravan Operations is disabled in multiplayer."
	end
	local faction, caravan, _, region, owner, visit, key = current_context()
	if not faction or not caravan then
		return nil, nil, nil, nil, nil, nil, "No active caravan is available."
	end
	if require_region and not region then
		return nil, nil, nil, nil, nil, nil, "The caravan is currently between recognized regions."
	end
	if require_action and (not visit or (visit.actions or 0) < 1) then
		return nil, nil, nil, nil, nil, nil, "No Visit Actions remain in this region."
	end
	return faction, caravan, region, owner, visit, key, nil
end

local function pool_for_owner(owner)
	return UNIT_POOLS[owner and owner:culture() or ""] or DEFAULT_POOL
end

local function goods_for_owner(owner)
	return GOODS[owner and owner:culture() or ""] or DEFAULT_GOOD
end

local function add_mercenary_contract(key, unit_key, count)
	ops.mercenary_contracts[key] = ops.mercenary_contracts[key] or {}
	table.insert(ops.mercenary_contracts[key], {
		unit = unit_key,
		count = count,
		moves = CONFIG.mercenary_moves
	})
end

local function hire_mercenary(pool_index, fill_remaining)
	local faction, caravan, region, owner, visit, key, err = preflight(true, true)
	if err then return set_result(err) end
	local remaining = 20 - force_size(caravan)
	if remaining < 1 then return set_result("The caravan army is already full.") end
	local entry = pool_for_owner(owner)[pool_index]
	if not entry then return set_result("No suitable local mercenaries are available.") end
	local affordable = math.floor(faction:treasury() / entry.cost)
	local count = fill_remaining and math.min(remaining, affordable) or 1
	if count < 1 or not faction_can_pay(faction, entry.cost * count) then
		return set_result("The treasury cannot cover this mercenary order.")
	end
	local payload = cm:create_payload()
	payload:treasury_adjustment(-(entry.cost * count))
	payload:add_unit(caravan:caravan_force(), entry.unit, count, 0, true)
	cm:apply_payload(payload, faction)
	add_mercenary_contract(key, entry.unit, count)
	spend_visit_action(visit)
	set_result(string.format("Hired %d %s unit(s) for %d caravan moves.", count, entry.label, CONFIG.mercenary_moves))
end

local function buy_regional_goods()
	local faction, caravan, _, owner, visit, key, err = preflight(true, true)
	if err then return set_result(err) end
	local goods = goods_for_owner(owner)
	if not faction_can_pay(faction, goods.buy) then return set_result("The treasury cannot purchase these goods.") end
	cm:treasury_mod(faction:name(), -goods.buy)
	cm:set_caravan_cargo(caravan, caravan:cargo() + goods.cargo)
	ops.trade_goods[key] = ops.trade_goods[key] or {}
	table.insert(ops.trade_goods[key], {name = goods.name, value = goods.delivery})
	spend_visit_action(visit)
	set_result(string.format("Purchased %s: +%d cargo and a %d-gold delivery bonus.", goods.name, goods.cargo, goods.delivery))
end

local function sell_cargo()
	local faction, caravan, _, owner, visit, _, err = preflight(true, true)
	if err then return set_result(err) end
	if caravan:cargo() < 250 then return set_result("At least 250 cargo is required for a local sale.") end
	local sale_value = math.floor(goods_for_owner(owner).delivery * 0.8)
	cm:set_caravan_cargo(caravan, caravan:cargo() - 250)
	cm:treasury_mod(faction:name(), sale_value)
	spend_visit_action(visit)
	set_result(string.format("Sold 250 cargo to the local market for %d gold.", sale_value))
end

local function broker_peace()
	local faction, caravan, _, owner, visit, key, err = preflight(true, true)
	if err then return set_result(err) end
	if not owner or owner:name() == faction:name() or owner:is_rebel() then
		return set_result("There is no independent local government to negotiate with.")
	end
	if not faction:at_war_with(owner) then return set_result("Your faction is not at war with the local ruler.") end
	local cargo_cost = math.max(CONFIG.peace_cargo_floor, math.floor(caravan:cargo() * 0.25))
	if caravan:cargo() < cargo_cost then return set_result("The caravan lacks enough cargo to broker peace.") end
	cm:set_caravan_cargo(caravan, caravan:cargo() - cargo_cost)
	cm:force_make_peace(faction:name(), owner:name())
	local safe_conduct_bundle = cm:create_new_custom_effect_bundle("jbg_caravan_ops_safe_conduct_bundle")
	safe_conduct_bundle:add_effect("wh3_main_effect_caravan_cargo_banditry", "faction_to_faction_own_unseen", -50)
	safe_conduct_bundle:set_duration(3)
	cm:apply_custom_effect_bundle_to_faction(safe_conduct_bundle, faction)
	ops.safe_conduct[key] = {faction = owner:name(), moves = 3}
	spend_visit_action(visit)
	set_result(string.format("Peace brokered with %s for %d cargo. Safe conduct lasts three caravan moves.", display_faction_name(owner), cargo_cost))
end

local function republic_target_valid(faction, owner)
	if not owner or owner:is_null_interface() then return false, "There is no valid local government." end
	if owner:name() == faction:name() then return false, "This region is already part of your faction." end
	if owner:is_human() then return false, "A human-controlled faction cannot be absorbed by this action." end
	if owner:is_dead() or owner:is_rebel() or REPUBLIC_BLACKLIST[owner:name()] then
		return false, "This faction cannot participate in the Republic project."
	end
	return true, nil
end

local function build_republic_support()
	local faction, caravan, _, owner, visit, _, err = preflight(true, true)
	if err then return set_result(err) end
	local valid, reason = republic_target_valid(faction, owner)
	if not valid then return set_result(reason) end
	if not faction_can_pay(faction, CONFIG.republic_support_gold) then return set_result("The treasury cannot fund the local reformers.") end
	if caravan:cargo() < CONFIG.republic_support_cargo then return set_result("The caravan lacks the cargo required by the reformers.") end
	local target = owner:name()
	local old = ops.republic_support[target] or 0
	if old >= 100 then return set_result("Republic Support is already at 100. The proclamation may now be attempted.") end
	cm:treasury_mod(faction:name(), -CONFIG.republic_support_gold)
	cm:set_caravan_cargo(caravan, caravan:cargo() - CONFIG.republic_support_cargo)
	ops.republic_support[target] = math.min(100, old + CONFIG.republic_support_per_action)
	spend_visit_action(visit)
	set_result(string.format("Republic Support in %s increased to %d/100.", display_faction_name(owner), ops.republic_support[target]))
end

local function proclaim_republic()
	local faction, caravan, _, owner, visit, _, err = preflight(true, true)
	if err then return set_result(err) end
	local valid, reason = republic_target_valid(faction, owner)
	if not valid then return set_result(reason) end
	local target = owner:name()
	if (ops.republic_support[target] or 0) < 100 then return set_result("Republic Support must reach 100 before proclamation.") end
	local turns_since = cm:model():turn_number() - ops.last_republic_turn
	if turns_since < CONFIG.republic_cooldown then
		return set_result(string.format("The Celestial administration needs %d more turn(s) before another Republic can be integrated.", CONFIG.republic_cooldown - turns_since))
	end
	if not faction_can_pay(faction, CONFIG.republic_final_gold) then return set_result("The treasury cannot finance the final transition.") end
	if caravan:cargo() < CONFIG.republic_final_cargo then return set_result("The caravan lacks the ceremonial cargo required for proclamation.") end
	local target_display = display_faction_name(owner)
	cm:treasury_mod(faction:name(), -CONFIG.republic_final_gold)
	cm:set_caravan_cargo(caravan, caravan:cargo() - CONFIG.republic_final_cargo)
	spend_visit_action(visit)
	ops.last_republic_turn = cm:model():turn_number()
	ops.republic_support[target] = nil
	log("Calling force_confederation: recipient=" .. faction:name() .. " target=" .. target)
	cm:force_confederation(faction:name(), target)
	cm:show_message_event(
		faction:name(),
		"event_feed_strings_text_jbg_caravan_ops_republic_title",
		"event_feed_strings_text_jbg_caravan_ops_republic_primary",
		"event_feed_strings_text_jbg_caravan_ops_republic_secondary",
		true,
		1012
	)
	set_result(target_display .. " proclaimed a Republic and joined Cathay through confederation.")
end

local function start_dragon_hunt(caravan, region, key)
	local contract = ops.active_contract[key]
	if not contract or contract.kind ~= "dragon_egg" or contract.battle_started then return end
	if not _G.caravans or not _G.caravans.spawn_caravan_battle_force then
		set_result("The hunt is accepted and will begin when the caravan event system becomes available.")
		return
	end
	contract.battle_started = true
	local army = table.concat({
		"wh3_main_ogr_mon_giant_0",
		"wh3_main_ogr_mon_sabretusk_pack_0",
		"wh3_main_ogr_mon_sabretusk_pack_0",
		"wh3_main_ogr_inf_ogres_0",
		"wh3_main_ogr_inf_ogres_0",
		"wh3_main_ogr_inf_gnoblars_0",
		"wh3_main_ogr_inf_gnoblars_0"
	}, ",")
	set_result("The monster hunters have been located. Prepare the caravan for battle.")
	if valid_uic(ops.ui.panel) then ops.ui.panel:SetVisible(false) end
	cm:callback(function()
		if ops.active_contract[key] and not caravan:is_null_interface() then
			_G.caravans:spawn_caravan_battle_force(caravan, army, region:name(), false, true)
		end
	end, 0.2)
end

local function accept_dragon_hunt()
	local faction, caravan, region, _, visit, key, err = preflight(true, true)
	if err then return set_result(err) end
	if ops.active_contract[key] then return set_result("This caravan already has an active Tavern contract.") end
	if ops.carried_reward[key] then return set_result("The special acquisition slot is already occupied.") end
	if not faction_can_pay(faction, CONFIG.dragon_hunt_gold) then return set_result("The treasury cannot finance the expedition.") end
	cm:treasury_mod(faction:name(), -CONFIG.dragon_hunt_gold)
	ops.active_contract[key] = {kind = "dragon_egg", accepted_turn = cm:model():turn_number(), battle_started = false}
	spend_visit_action(visit)
	start_dragon_hunt(caravan, region, key)
end

local function suspicion_for(key, owner)
	if not key or not owner then return 0 end
	ops.suspicion[key] = ops.suspicion[key] or {}
	return ops.suspicion[key][owner:name()] or 0
end

local function add_suspicion(key, owner, amount)
	if not key or not owner then return end
	ops.suspicion[key] = ops.suspicion[key] or {}
	local target = owner:name()
	ops.suspicion[key][target] = math.min(100, (ops.suspicion[key][target] or 0) + amount)
end

local function steal_blueprint()
	local faction, caravan, _, owner, visit, key, err = preflight(true, true)
	if err then return set_result(err) end
	if not owner or owner:name() == faction:name() or owner:is_rebel() then return set_result("There is no foreign blueprint target here.") end
	if ops.carried_reward[key] then return set_result("The special acquisition slot is already occupied.") end
	if not faction_can_pay(faction, CONFIG.blueprint_cost) then return set_result("The treasury cannot finance this operation.") end
	local heat = suspicion_for(key, owner)
	local chance = math.max(25, 65 - math.floor(heat / 4))
	cm:treasury_mod(faction:name(), -CONFIG.blueprint_cost)
	spend_visit_action(visit)
	if cm:random_number(100) <= chance then
		ops.carried_reward[key] = "stolen_blueprint"
		add_suspicion(key, owner, 15)
		set_result(string.format("Blueprint stolen successfully. Suspicion: %d/100.", suspicion_for(key, owner)))
	else
		add_suspicion(key, owner, 30)
		local payload = cm:create_payload()
		payload:diplomatic_attitude_adjustment(owner, -3)
		cm:apply_payload(payload, faction)
		cm:set_caravan_cargo(caravan, math.max(0, caravan:cargo() - 200))
		set_result(string.format("The operation failed: 200 cargo lost. Suspicion: %d/100.", suspicion_for(key, owner)))
	end
end

local function fund_dissidents()
	local faction, caravan, region, owner, visit, key, err = preflight(true, true)
	if err then return set_result(err) end
	if not owner or owner:name() == faction:name() or owner:is_rebel() then return set_result("There is no foreign government to undermine here.") end
	if not faction_can_pay(faction, CONFIG.dissident_gold_cost) then return set_result("The treasury cannot fund the dissidents.") end
	if caravan:cargo() < CONFIG.dissident_cargo_cost then return set_result("The caravan lacks supplies for the dissidents.") end
	cm:treasury_mod(faction:name(), -CONFIG.dissident_gold_cost)
	cm:set_caravan_cargo(caravan, caravan:cargo() - CONFIG.dissident_cargo_cost)
	spend_visit_action(visit)
	local chance = math.max(25, 60 - math.floor(suspicion_for(key, owner) / 5))
	if cm:random_number(100) <= chance then
		cm:set_public_order_of_province_for_region(region:name(), math.max(-100, region:public_order() - 10))
		add_suspicion(key, owner, 30)
		set_result("Dissidents supplied: local control fell by 10.")
	else
		add_suspicion(key, owner, 40)
		local payload = cm:create_payload()
		payload:diplomatic_attitude_adjustment(owner, -3)
		cm:apply_payload(payload, faction)
		set_result("The dissident network was exposed and relations deteriorated.")
	end
end

local function count_matching_units(force, unit_key)
	local count = 0
	local list = force:unit_list()
	for i = 0, list:num_items() - 1 do
		if list:item_at(i):unit_key() == unit_key then count = count + 1 end
	end
	return count
end

local function advance_mercenary_contracts(caravan, key)
	local contracts = ops.mercenary_contracts[key]
	if not contracts then return end
	local payload = cm:create_payload()
	local changed = false
	for i = #contracts, 1, -1 do
		local contract = contracts[i]
		contract.moves = (contract.moves or 1) - 1
		if contract.moves <= 0 then
			local remove_count = math.min(contract.count or 1, count_matching_units(caravan:caravan_force(), contract.unit))
			for _ = 1, remove_count do payload:remove_unit(caravan:caravan_force(), contract.unit) end
			table.remove(contracts, i)
			changed = changed or remove_count > 0
		end
	end
	if changed then
		cm:apply_payload(payload, caravan:caravan_force():faction())
		set_result("Expired mercenary contracts were released from the caravan.")
	end
end

local function advance_safe_conduct(key)
	local permit = ops.safe_conduct[key]
	if not permit then return end
	permit.moves = (permit.moves or 1) - 1
	if permit.moves <= 0 then ops.safe_conduct[key] = nil end
end

local function decay_suspicion(key)
	local heat = ops.suspicion[key]
	if not heat then return end
	for faction_key, value in pairs(heat) do
		heat[faction_key] = math.max(0, value - 15)
	end
end

local function create_text_copy(source, id, x, y, w, h)
	local copy = find_uicomponent(ops.ui.panel, id)
	if not valid_uic(copy) then copy = UIComponent(source:CopyComponent(id)) end
	copy:SetVisible(true)
	copy:SetDockingPoint(0)
	copy:SetDockOffset(0, 0)
	copy:Resize(w, h)
	copy:MoveTo(x, y)
	return copy
end

local function create_button(parent, id, text, tooltip, x, y, w, h)
	local button = find_uicomponent(parent, id)
	if not valid_uic(button) then
		local factory_id = id .. "_factory"
		local factory = core:get_or_create_component(factory_id, ops.button_template, parent)
		local source = find_uicomponent(factory, "button_skip_tour")
		if not valid_uic(source) then return nil end
		button = UIComponent(source:CopyComponent(id))
		parent:Adopt(button:Address())
		factory:SetVisible(false)
	end
	button:SetVisible(true)
	button:SetDockingPoint(0)
	button:Resize(w, h)
	button:MoveTo(x, y)
	button:SetState("active")
	button:SetTooltipText(tooltip or "", "from script", true)
	button:PropagatePriority(9101)
	local flame = find_uicomponent(button, "button_flame")
	if valid_uic(flame) then flame:Resize(w, math.max(20, h - 12)) end
	local label = find_uicomponent(button, "button_txt")
	if valid_uic(label) then
		label:Resize(w - 18, h)
		label:SetStateText(text, "from script")
	end
	ops.ui.buttons = ops.ui.buttons or {}
	ops.ui.buttons[id] = button
	return button
end

local function hide_dynamic_buttons()
	if not valid_uic(ops.ui.panel) then return end
	for _, id in ipairs(DYNAMIC_BUTTON_IDS) do
		local button = find_uicomponent(ops.ui.panel, id)
		if valid_uic(button) then button:SetVisible(false) end
	end
end

local function venue_card(id, page, text, tooltip, column, row)
	local x = ops.ui.panel_x + 35 + column * 430
	local y = ops.ui.panel_y + 175 + row * 200
	local card = find_uicomponent(ops.ui.panel, id)
	if not valid_uic(card) then return log("Missing venue art component: " .. id) end
	card:SetVisible(true)
	card:SetDockingPoint(0)
	card:Resize(400, 184)
	card:MoveTo(x, y)
	card:SetTooltipText(tooltip, "from script", true)
	card:PropagatePriority(9101)
	local label = create_text_copy(ops.ui.summary, id .. "_label", x + 18, y + 138, 364, 38)
	label:SetStateText(text, "from script")
	label:PropagatePriority(9102)
	return card
end

local function venue_hero(page, text)
	local x = ops.ui.panel_x + 35
	local y = ops.ui.panel_y + 180
	local hero = find_uicomponent(ops.ui.panel, "jbg_ops_venue_hero")
	if not valid_uic(hero) then return log("Missing venue hero art component") end
	hero:SetVisible(true)
	hero:SetDockingPoint(0)
	hero:SetImagePath(VENUE_ART[page], 0, false)
	hero:Resize(520, 350)
	hero:MoveTo(x, y)
	hero:PropagatePriority(9101)
	local label = create_text_copy(ops.ui.summary, "jbg_ops_venue_hero_label", x + 18, y + 300, 484, 40)
	label:SetStateText(text, "from script")
	label:PropagatePriority(9102)
	return hero
end

local function action_button(id, text, tooltip, row)
	local x = ops.ui.panel_x + 555
	local y = ops.ui.panel_y + 180 + row * 56
	return create_button(ops.ui.panel, id, text, tooltip, x, y, 310, 44)
end

local function page_description(faction, caravan, region, owner, visit, key)
	if ops.page == "mercenary" then
		local pool = pool_for_owner(owner)
		return string.format("MERCENARY HALL — %d open army slot(s)\nLocal contracts last %d caravan moves. One order may fill every available slot.\nAvailable: %s and %s.", 20 - force_size(caravan), CONFIG.mercenary_moves, pool[1].label, pool[2].label)
	elseif ops.page == "city" then
		local support = owner and (ops.republic_support[owner:name()] or 0) or 0
		local good = goods_for_owner(owner)
		return string.format("CITY HALL — %s\nRegional good: %s | Republic Support: %d/100\nTrade cargo, negotiate peace, or build a cross-culture Republic project.", display_faction_name(owner), good.name, support)
	elseif ops.page == "tavern" then
		if visit then visit.rumour_seen = true end
		return string.format("TAVERN RUMOUR — The Ember Cradle\nMonster hunters stole a dragon egg and are camped outside %s.\nDefeat them to carry the egg home. Active contract: %s.", display_region_name(region), contract_name(ops.active_contract[key]))
	elseif ops.page == "secret" then
		return string.format("SECRET GATHERING — Suspicion: %d/100\nSteal a blueprint for delivery or fund dissidents to reduce local control.\nHigher Suspicion lowers success and decays by 15 when the caravan moves.", suspicion_for(key, owner))
	end
	return ""
end

local function render_page()
	if not valid_uic(ops.ui.panel) or not ops.ui.panel:Visible() then return end
	hide_dynamic_buttons()
	local faction, caravan, caravans_list, region, owner, visit, key = current_context()
	if not faction or not caravan then
		ops.ui.summary:SetStateText("No active caravan is currently on the Ivory Road.", "from script")
		return
	end
	local page_titles = {
		home = "CARAVAN OPERATIONS",
		mercenary = "MERCENARY HALL",
		city = "CITY HALL",
		tavern = "TAVERN",
		secret = "SECRET GATHERING"
	}
	local title = page_titles[ops.page] or "CARAVAN OPERATIONS"
	ops.ui.title:SetStateText(title, "from script")
	if ops.page == "home" then
		local goods_count = #(ops.trade_goods[key] or {})
		local summary = string.format(
			"Caravan %d/%d: %s\n%s | Ruler: %s\nCargo: %d | Treasury: %d | Army: %d/20\nVisit Actions: %d/%d | Acquisition: %s | Goods: %d | Contract: %s",
			ops.selected_index, #caravans_list, display_character_name(get_master_character(caravan)),
			display_region_name(region), display_faction_name(owner), caravan:cargo(), faction:treasury(), force_size(caravan),
			visit and visit.actions or 0, CONFIG.visit_actions, reward_name(ops.carried_reward[key]), goods_count, contract_name(ops.active_contract[key])
		)
		ops.ui.summary:SetStateText(summary, "from script")
		venue_card("jbg_ops_venue_mercenary", "mercenary", "MERCENARY HALL", "Hire culture-appropriate temporary units.", 0, 0)
		venue_card("jbg_ops_venue_city", "city", "CITY HALL", "Trade, negotiate peace, and pursue a Republic.", 1, 0)
		venue_card("jbg_ops_venue_tavern", "tavern", "TAVERN", "Hear rumours and accept an encounter contract.", 0, 1)
		venue_card("jbg_ops_venue_secret", "secret", "SECRET GATHERING", "Conduct covert operations.", 1, 1)
	else
		ops.ui.summary:SetStateText(page_description(faction, caravan, region, owner, visit, key), "from script")
		if ops.page == "mercenary" then
			local pool = pool_for_owner(owner)
			venue_hero("mercenary", "MERCENARY HALL")
			action_button("jbg_ops_hire_1", "Hire " .. pool[1].label .. " — " .. pool[1].cost, "Hire one unit for three caravan moves.", 0)
			action_button("jbg_ops_hire_2", "Hire " .. pool[2].label .. " — " .. pool[2].cost, "Hire one unit for three caravan moves.", 1)
			action_button("jbg_ops_hire_bulk", "Fill Army with " .. pool[1].label, "Hire as many levy units as army capacity and treasury allow; consumes one Visit Action.", 2)
		elseif ops.page == "city" then
			local good = goods_for_owner(owner)
			venue_hero("city", "CITY HALL")
			action_button("jbg_ops_buy_goods", "Buy Local Goods — " .. good.buy, "Gain cargo and a delivery bonus.", 0)
			action_button("jbg_ops_sell_cargo", "Sell 250 Cargo", "Convert cargo to gold at the regional price.", 1)
			action_button("jbg_ops_broker_peace", "Broker Peace — 25% Cargo", "If at war, force peace and gain three moves of safe conduct.", 2)
			action_button("jbg_ops_republic_support", "Fund Republic — 2000 + 500 Cargo", "Add 25 Republic Support to this faction.", 3)
			action_button("jbg_ops_republic_proclaim", "PROCLAIM REPUBLIC — 5000 + 500 Cargo", "At 100 Support, confederate the local faction even across cultures.", 4)
		elseif ops.page == "tavern" then
			venue_hero("tavern", "TAVERN")
			action_button("jbg_ops_accept_dragon", "Accept Dragon Egg Hunt — 1500", "Fight a caravan battle; victory fills the acquisition slot with a dragon egg.", 0)
		elseif ops.page == "secret" then
			venue_hero("secret", "SECRET GATHERING")
			action_button("jbg_ops_steal_blueprint", "Steal Blueprint — 250", "Success grants a delivery research reward; failure costs cargo and relations.", 0)
			action_button("jbg_ops_fund_dissidents", "Fund Dissidents — 500 + 200 Cargo", "Attempt to reduce local control by 10.", 1)
		end
		create_button(ops.ui.panel, "jbg_ops_back", "< BACK TO THE STREET", "Return to the four locations.", ops.ui.panel_x + 620, ops.ui.panel_y + 518, 205, 34)
	end
	if #caravans_list > 1 then
		create_button(ops.ui.panel, "jbg_ops_previous", "<", "Previous active caravan.", ops.ui.panel_x + 18, ops.ui.panel_y + 95, 42, 34)
		create_button(ops.ui.panel, "jbg_ops_next", ">", "Next active caravan.", ops.ui.panel_x + 840, ops.ui.panel_y + 95, 42, 34)
	end
	ops.ui.status:SetStateText(ops.last_result, "from script")
end

local function open_operations_panel()
	local root = core:get_ui_root()
	local panel = core:get_or_create_component(ops.panel_id, ops.panel_template, root)
	if not valid_uic(panel) then return log("Could not create operations panel") end
	local panel_w, panel_h = 900, 650
	panel:SetVisible(true)
	panel:SetDockingPoint(0)
	panel:SetDockOffset(0, 0)
	panel:Resize(panel_w, panel_h)
	local screen_w, screen_h = core:get_screen_resolution()
	local actual_w, actual_h = panel:Dimensions()
	local panel_x = math.max(10, math.floor((screen_w - actual_w) / 2))
	local panel_y = math.max(10, math.floor((screen_h - actual_h) / 2))
	panel:MoveTo(panel_x, panel_y)
	panel:PropagatePriority(9100)
	panel:RegisterTopMost()
	for _, id in ipairs({"transaction_holder", "seperator", "button_perform"}) do
		local component = find_uicomponent(panel, id)
		if valid_uic(component) then component:SetVisible(false) end
	end
	local header = find_uicomponent(panel, "top_header_holder")
	local title = find_uicomponent(panel, "tx_header")
	local close = find_uicomponent(panel, "button_close")
	local summary = find_uicomponent(panel, "dy_flavour_text")
	if valid_uic(header) then
		header:SetDockingPoint(0); header:SetDockOffset(0, 0)
		header:Resize(panel_w, 60); header:MoveTo(panel_x, panel_y)
	end
	if valid_uic(title) then
		title:SetDockingPoint(0); title:SetDockOffset(0, 0)
		title:Resize(700, 50); title:MoveTo(panel_x + 100, panel_y + 5)
	end
	if valid_uic(close) then
		close:SetDockingPoint(0); close:SetDockOffset(0, 0)
		close:MoveTo(panel_x + panel_w - 50, panel_y + 10)
	end
	if valid_uic(summary) then
		summary:SetDockingPoint(0); summary:SetDockOffset(0, 0)
		summary:Resize(760, 105); summary:MoveTo(panel_x + 70, panel_y + 65)
	end
	ops.ui.panel = panel
	ops.ui.panel_x = panel_x
	ops.ui.panel_y = panel_y
	ops.ui.title = title
	ops.ui.summary = summary
	local status = find_uicomponent(panel, "jbg_ops_status")
	if not valid_uic(status) and valid_uic(summary) then
		status = create_text_copy(summary, "jbg_ops_status", panel_x + 70, panel_y + 590, 760, 45)
	elseif valid_uic(status) then
		status:SetVisible(true); status:SetDockingPoint(0); status:SetDockOffset(0, 0)
		status:Resize(760, 45); status:MoveTo(panel_x + 70, panel_y + 590)
	end
	ops.ui.status = status
	render_page()
end

local function close_panel()
	if valid_uic(ops.ui.panel) then ops.ui.panel:SetVisible(false) end
end

local function find_caravan_root(root, preferred)
	local panel = preferred and find_uicomponent(root, preferred) or nil
	if valid_uic(panel) then return panel end
	panel = find_uicomponent(root, "cathay_caravans")
	if valid_uic(panel) then return panel end
	panel = find_uicomponent(root, "cp1_cth_bhashiva_caravans")
	if valid_uic(panel) then return panel end
	return nil
end

local function create_launcher(preferred_root_id)
	local root = core:get_ui_root()
	local caravan_root = find_caravan_root(root, preferred_root_id)
	if not caravan_root then return end
	local caravans_panel = find_uicomponent(caravan_root, "caravans_panel")
	if not valid_uic(caravans_panel) then return log("Caravan root found without caravans_panel") end

	-- Remove every earlier launcher variant during a live upgrade.
	local old_holder = find_uicomponent(caravan_root, ops.launcher_holder_id)
	if not valid_uic(old_holder) then old_holder = find_uicomponent(root, ops.launcher_holder_id) end
	if valid_uic(old_holder) then old_holder:SetVisible(false) end
	for _, factory_id in ipairs({ops.launcher_factory_id, ops.previous_launcher_factory_id}) do
		local old_factory = find_uicomponent(caravan_root, factory_id)
		if not valid_uic(old_factory) then old_factory = find_uicomponent(root, factory_id) end
		if valid_uic(old_factory) then old_factory:SetVisible(false) end
	end
	for _, old_id in ipairs({ops.legacy_launcher_button_id, ops.malformed_launcher_button_id}) do
		local old_button = find_uicomponent(caravan_root, old_id)
		if not valid_uic(old_button) then old_button = find_uicomponent(root, old_id) end
		if valid_uic(old_button) then old_button:SetVisible(false) end
	end

	-- Create CA's native round button directly. A standalone TWUI layout adds
	-- a generic root around the control, which is not safe to resize or adopt.
	local button = find_uicomponent(caravan_root, ops.launcher_button_id)
	local created = false
	if not valid_uic(button) then
		local ok, component = pcall(function()
			return UIComponent(caravan_root:CreateComponent(ops.launcher_button_id, ops.launcher_template))
		end)
		if not ok or not valid_uic(component) then return log("Could not create native Caravan Operations launcher") end
		button = component
		created = true
	end

	-- CA's caravan tour identifies child 2 of caravans_panel as the active
	-- caravan list. Anchor to that native container rather than to screen
	-- coordinates so the icon follows panel scale and resolution changes.
	local profile_anchor = nil
	if caravans_panel:ChildCount() > 2 then
		local ok, component = pcall(function()
			return find_child_uicomponent_by_index(caravans_panel, 2)
		end)
		if ok and valid_uic(component) then profile_anchor = component end
	end
	if not valid_uic(profile_anchor) then
		profile_anchor = find_uicomponent(caravans_panel, "active_caravans_listview")
	end
	if not valid_uic(profile_anchor) then profile_anchor = caravans_panel end

	local anchor_x, anchor_y = profile_anchor:Position()
	-- Stable top-left placement inside the active-caravan container.
	-- This is deliberately relative to the container, not screen coordinates.
	local button_size = 44
	local button_x = anchor_x + 24
	local button_y = anchor_y + 43

	button:SetVisible(true)
	button:SetDockingPoint(0)
	button:SetDockOffset(0, 0)
	button:Resize(button_size, button_size)
	button:MoveTo(button_x, button_y)
	button:SetState("active")
	button:SetTooltipText("Caravan Operations — manage this caravan's local activities.", "from script", true)
	button:PropagatePriority(9001)
	button:RegisterTopMost()

	-- The native button's default glyph is drawn above its replaceable image
	-- slot. Draw the wagon in a separate non-interactive image component over
	-- the native frame, keeping the button underneath as the click target.
	local art = find_uicomponent(caravan_root, ops.launcher_art_id)
	if not valid_uic(art) then
		local art_factory = core:get_or_create_component(ops.panel_id, ops.panel_template, root)
		if valid_uic(art_factory) then
			art_factory:SetVisible(false)
			local art_source = find_uicomponent(art_factory, "jbg_ops_venue_hero")
			if valid_uic(art_source) then
				art = UIComponent(art_source:CopyComponent(ops.launcher_art_id))
				caravan_root:Adopt(art:Address())
			end
		end
	end
	if valid_uic(art) then
		art:SetVisible(true)
		art:SetDockingPoint(0)
		art:SetDockOffset(0, 0)
		art:Resize(40, 32)
		art:MoveTo(button_x + 2, button_y + 6)
		pcall(function()
			art:SetImagePath(ops.launcher_icon_path, 0, false)
			art:ResizeCurrentStateImage(0, 40, 32)
		end)
		art:PropagatePriority(9002)
		art:RegisterTopMost()
	end
	ops.ui.launcher_holder = nil
	ops.ui.launcher = button
	ops.ui.launcher_art = art
	if created or ops.ui.launcher_root_id ~= caravan_root:Id() then
		log(string.format("Launcher attached to %s/%s at %d,%d", caravan_root:Id(), profile_anchor:Id(), button_x, button_y))
	end
	ops.ui.launcher_root_id = caravan_root:Id()
end

local function hide_launcher()
	if valid_uic(ops.ui.launcher) then ops.ui.launcher:SetVisible(false) end
	if valid_uic(ops.ui.launcher_art) then ops.ui.launcher_art:SetVisible(false) end
	ops.ui.launcher_root_id = nil
end

local function handle_click(id)
	if id == "jbg_ops_venue_mercenary" then ops.page = "mercenary"; ops.last_result = ACTION_HINT
	elseif id == "jbg_ops_venue_city" then ops.page = "city"; ops.last_result = ACTION_HINT
	elseif id == "jbg_ops_venue_tavern" then ops.page = "tavern"; ops.last_result = ACTION_HINT
	elseif id == "jbg_ops_venue_secret" then ops.page = "secret"; ops.last_result = ACTION_HINT
	elseif id == "jbg_ops_back" then ops.page = "home"; ops.last_result = HOME_HINT
	elseif id == "jbg_ops_hire_1" then hire_mercenary(1, false)
	elseif id == "jbg_ops_hire_2" then hire_mercenary(2, false)
	elseif id == "jbg_ops_hire_bulk" then hire_mercenary(1, true)
	elseif id == "jbg_ops_buy_goods" then buy_regional_goods()
	elseif id == "jbg_ops_sell_cargo" then sell_cargo()
	elseif id == "jbg_ops_broker_peace" then broker_peace()
	elseif id == "jbg_ops_republic_support" then build_republic_support()
	elseif id == "jbg_ops_republic_proclaim" then proclaim_republic()
	elseif id == "jbg_ops_accept_dragon" then accept_dragon_hunt()
	elseif id == "jbg_ops_steal_blueprint" then steal_blueprint()
	elseif id == "jbg_ops_fund_dissidents" then fund_dissidents()
	elseif id == "jbg_ops_previous" or id == "jbg_ops_next" then
		local _, list = current_caravan()
		if #list > 0 then
			ops.selected_index = ops.selected_index + (id == "jbg_ops_next" and 1 or -1)
			if ops.selected_index < 1 then ops.selected_index = #list end
			if ops.selected_index > #list then ops.selected_index = 1 end
			ops.page = "home"
			ops.last_result = HOME_HINT
		end
	end
	render_page()
end

local function deliver_rewards(context)
	if cm:is_multiplayer() then return end
	local master = context:caravan_master():character()
	if not master or master:is_null_interface() then return end
	local key = tostring(master:command_queue_index())
	local faction = context:faction()
	local goods = ops.trade_goods[key] or {}
	local goods_value = 0
	for _, item in ipairs(goods) do goods_value = goods_value + (item.value or 0) end
	if goods_value > 0 then
		cm:treasury_mod(faction:name(), goods_value)
		cm:show_message_event(faction:name(), "event_feed_strings_text_jbg_caravan_ops_goods_title", "event_feed_strings_text_jbg_caravan_ops_goods_primary", "event_feed_strings_text_jbg_caravan_ops_goods_secondary", true, 1012)
	end
	local reward = ops.carried_reward[key]
	if reward == "stolen_blueprint" then
		local bundle = cm:create_new_custom_effect_bundle("jbg_caravan_ops_blueprint_bundle")
		bundle:add_effect("wh3_main_effect_technology_research_rate_mod_hidden", "faction_to_faction_own_unseen", 10)
		bundle:set_duration(10)
		cm:apply_custom_effect_bundle_to_faction(bundle, faction)
		cm:show_message_event(faction:name(), "event_feed_strings_text_jbg_caravan_ops_blueprint_title", "event_feed_strings_text_jbg_caravan_ops_blueprint_primary", "event_feed_strings_text_jbg_caravan_ops_blueprint_secondary", true, 1012)
	elseif reward == "dragon_egg" then
		local leader = faction:faction_leader()
		if leader and not leader:is_null_interface() and leader:has_military_force() and leader:military_force():unit_list():num_items() < 20 then
			cm:grant_unit_to_character(cm:char_lookup_str(leader:command_queue_index()), "wh2_main_hef_mon_sun_dragon", true, 1)
			cm:show_message_event(faction:name(), "event_feed_strings_text_jbg_caravan_ops_dragon_title", "event_feed_strings_text_jbg_caravan_ops_dragon_primary", "event_feed_strings_text_jbg_caravan_ops_dragon_secondary", true, 1012)
		else
			cm:treasury_mod(faction:name(), 5000)
			cm:show_message_event(faction:name(), "event_feed_strings_text_jbg_caravan_ops_dragon_gold_title", "event_feed_strings_text_jbg_caravan_ops_dragon_gold_primary", "event_feed_strings_text_jbg_caravan_ops_dragon_gold_secondary", true, 1012)
		end
	end
	ops.trade_goods[key] = nil
	ops.carried_reward[key] = nil
	ops.active_contract[key] = nil
	ops.mercenary_contracts[key] = nil
end

core:add_listener(
	"jbg_ops_caravan_panel_opened", "PanelOpenedCampaign",
	function(context) return context.string == "cathay_caravans" or context.string == "cp1_cth_bhashiva_caravans" end,
	function(context) cm:callback(function() create_launcher(context.string) end, 0.1) end,
	true
)

core:add_listener(
	"jbg_ops_caravan_panel_closed", "PanelClosedCampaign",
	function(context) return context.string == "cathay_caravans" or context.string == "cp1_cth_bhashiva_caravans" end,
	function() hide_launcher(); close_panel() end,
	true
)

core:add_listener(
	"jbg_ops_ui_clicks", "ComponentLClickUp", true,
	function(context)
		local component = UIComponent(context.component)
		if context.string == ops.launcher_button_id and valid_uic(component) then
			return open_operations_panel()
		end
		if context.string == "button_close" and valid_uic(component) and uicomponent_descended_from(component, ops.panel_id) then
			return close_panel()
		end
		if string.sub(context.string, 1, 8) == "jbg_ops_" and valid_uic(component) and uicomponent_descended_from(component, ops.panel_id) then
			return handle_click(context.string)
		end
	end,
	true
)

core:add_listener(
	"jbg_ops_track_position", "CaravanMoved",
	function(context) return not context:caravan():is_null_interface() end,
	function(context)
		local caravan = context:caravan()
		local key = get_master_key(caravan)
		local position = context:position()
		if key and position and position:node() then
			local region_key = position:node():region_key()
			ops.region_by_master[key] = region_key
			local region = cm:get_region(region_key)
			ensure_visit(caravan, region)
			advance_mercenary_contracts(caravan, key)
			advance_safe_conduct(key)
			decay_suspicion(key)
			local contract = ops.active_contract[key]
			if contract and contract.kind == "dragon_egg" and not contract.battle_started then start_dragon_hunt(caravan, region, key) end
		end
		render_page()
	end,
	true
)

core:add_listener(
	"jbg_ops_dragon_battle_result", "CharacterCompletedBattle",
	function(context)
		local character = context:character()
		return character and not character:is_null_interface() and ops.active_contract[tostring(character:command_queue_index())] ~= nil
	end,
	function(context)
		local character = context:character()
		local key = tostring(character:command_queue_index())
		local contract = ops.active_contract[key]
		if not contract or not contract.battle_started or not character:fought_in_battle() then return end
		if character:won_battle() then
			ops.carried_reward[key] = "dragon_egg"
			set_result("The monster hunters were defeated. The caravan now carries a dragon egg.")
		else
			set_result("The Dragon Egg Hunt failed. The contract has ended.")
		end
		ops.active_contract[key] = nil
	end,
	true
)

core:add_listener(
	"jbg_ops_deliver_reward", "CaravanCompleted",
	function(context) return context:faction():is_human() end,
	function(context) deliver_rewards(context) end,
	true
)

if not ops.persistence_callbacks_registered then
	cm:add_saving_game_callback(function(context)
		cm:save_named_value("jbg_ops_v2_region_by_master", ops.region_by_master, context)
		cm:save_named_value("jbg_ops_v2_visits", ops.visits, context)
		cm:save_named_value("jbg_ops_v2_mercenary_contracts", ops.mercenary_contracts, context)
		cm:save_named_value("jbg_ops_v2_trade_goods", ops.trade_goods, context)
		cm:save_named_value("jbg_ops_v2_carried_reward", ops.carried_reward, context)
		cm:save_named_value("jbg_ops_v2_active_contract", ops.active_contract, context)
		cm:save_named_value("jbg_ops_v2_suspicion", ops.suspicion, context)
		cm:save_named_value("jbg_ops_v2_republic_support", ops.republic_support, context)
		cm:save_named_value("jbg_ops_v2_safe_conduct", ops.safe_conduct, context)
		cm:save_named_value("jbg_ops_v2_last_republic_turn", ops.last_republic_turn, context)
	end)

	cm:add_loading_game_callback(function(context)
		if cm:is_new_game() then return end
		ops.region_by_master = cm:load_named_value("jbg_ops_v2_region_by_master", {}, context)
		ops.visits = cm:load_named_value("jbg_ops_v2_visits", {}, context)
		ops.mercenary_contracts = cm:load_named_value("jbg_ops_v2_mercenary_contracts", {}, context)
		ops.trade_goods = cm:load_named_value("jbg_ops_v2_trade_goods", {}, context)
		ops.carried_reward = cm:load_named_value("jbg_ops_v2_carried_reward", {}, context)
		ops.active_contract = cm:load_named_value("jbg_ops_v2_active_contract", {}, context)
		ops.suspicion = cm:load_named_value("jbg_ops_v2_suspicion", {}, context)
		ops.republic_support = cm:load_named_value("jbg_ops_v2_republic_support", {}, context)
		ops.safe_conduct = cm:load_named_value("jbg_ops_v2_safe_conduct", {}, context)
		ops.last_republic_turn = cm:load_named_value("jbg_ops_v2_last_republic_turn", -100, context)
	end)

	ops.persistence_callbacks_registered = true
end

if ops.loaded_ui_version ~= ops.version then
	local ui_root = core:get_ui_root()
	local stale_panel = find_uicomponent(ui_root, ops.panel_id)
	if valid_uic(stale_panel) then stale_panel:Destroy() end
	for _, stale_id in ipairs({ops.launcher_button_id, ops.previous_launcher_button_id, ops.launcher_art_id, ops.previous_launcher_art_id, ops.malformed_launcher_button_id, ops.launcher_factory_id, ops.previous_launcher_factory_id, "jbg_caravan_operations_icon_button", "jbg_caravan_operations_icon_button_v10"}) do
		local stale_launcher = find_uicomponent(ui_root, stale_id)
		if valid_uic(stale_launcher) then stale_launcher:Destroy() end
	end
	ops.ui = {}
	ops.loaded_ui_version = ops.version
end

local function watch_for_caravan_panel()
	local root = core:get_ui_root()
	local caravan_root = find_caravan_root(root)
	if valid_uic(caravan_root) and caravan_root:Visible() then
		create_launcher(caravan_root:Id())
	else
		hide_launcher()
		close_panel()
	end
end

cm:remove_callback("jbg_ops_launcher_watch")
cm:remove_callback("jbg_ops_launcher_initial")
cm:repeat_callback(watch_for_caravan_panel, 0.25, "jbg_ops_launcher_watch")
cm:callback(watch_for_caravan_panel, 0.05, "jbg_ops_launcher_initial")

log("Version 18 loaded")

end
