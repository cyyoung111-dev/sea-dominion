extends Control

const Regional = preload("res://scripts/regional_campaign.gd")
const HistoricalExpansion = preload("res://scripts/historical_expansion.gd")
const StrategicNations = preload("res://scripts/strategic_nations.gd")
const BasePorts = preload("res://scripts/base_ports.gd")
const WorldRegistry = preload("res://scripts/world_registry.gd")
const NavalRoster = preload("res://scripts/naval_roster.gd")
const CampaignState = preload("res://scripts/core/campaign_state.gd")
var campaign = CampaignState.new()
var chosen_side: String = "jp"
var chosen_year: int = 0
var finance_label: Label
var save_status: Label
var port_choice: OptionButton
var partner_choice: OptionButton
var person_choice: OptionButton
var command_choice: OptionButton
var battle_panel: VBoxContainer
var battle_grid: GridContainer
var battle_status: Label
var selected_unit: String = ""
var attacker_choice: OptionButton
var defender_choice: OptionButton
var map_view: Control
var saver = preload("res://scripts/save/campaign_save.gd").new()
var turn: int = 1
@onready var status: Label = $Center/Panel/Status
@onready var end_turn: Button = $Center/Panel/EndTurn

func _ready() -> void:
	_build_campaign_controls()
	end_turn.pressed.connect(_advance_turn)
	if "--smoke-test" in OS.get_cmdline_user_args():
		_run_smoke_test()

func _advance_turn() -> void:
	if campaign.side.is_empty():
		if not campaign.start(chosen_side, chosen_year, Regional.participants(chosen_side, 4, Regional.profiles().keys())):
			return
	if not campaign.advance():
		return
	_refresh_campaign()
	if not "--smoke-test" in OS.get_cmdline_user_args():
		_save_campaign()

func _refresh_campaign() -> void:
	turn = campaign.turn
	map_view.selected_side = campaign.side
	map_view.campaign_index = campaign.YEARS.find(campaign.year)
	map_view.queue_redraw()
	_refresh_fleet_choices()
	_refresh_government_choices()
	finance_label.text = "Treasury: %d | Income: %d | Steel: %d | Food: %d | Oil: %d | Parts: %d" % [campaign.economy.gold, campaign.economy.last_income, campaign.economy.resources["steel"], campaign.economy.resources["food"], campaign.economy.resources["oil"], campaign.economy.resources["parts"]]
	status.text = "Godot prototype | Turn %d" % turn

func _run_smoke_test() -> void:
	if not NavalRoster.validate():
		get_tree().quit(1)
		return
	if not WorldRegistry.validate():
		get_tree().quit(1)
		return
	if not BasePorts.validate():
		push_error("Base port registry invalid")
		get_tree().quit(1)
		return
	if not StrategicNations.validate():
		push_error("Strategic nation catalog invalid")
		get_tree().quit(1)
		return
	if not HistoricalExpansion.validate():
		push_error("Historical expansion data invalid")
		get_tree().quit(1)
		return
	var profiles: Dictionary = Regional.profiles()
	if profiles.size() != 27:
		push_error("Regional profile count mismatch")
		get_tree().quit(1)
		return
	for side in profiles:
		var selected: Array = Regional.participants(side, 4, profiles.keys())
		if selected.size() != 4 or selected[0] != side or profiles[side]["anchor_ports"].is_empty():
			push_error("Invalid regional profile: " + side)
			get_tree().quit(1)
			return
	if Regional.participants("jp", 4, profiles.keys()) != ["jp", "us", "cn", "uk"]:
		push_error("Japan participant order mismatch")
		get_tree().quit(1)
		return
	if turn != 1 or status.text != "Godot prototype | Turn 1":
		push_error("Unexpected initial state")
		get_tree().quit(1)
		return
	end_turn.pressed.emit()
	if turn != 2 or campaign.ports.size() != 202 or campaign.side != "jp" or campaign.owned_count() <= 0 or campaign.economy.gold <= 270 or campaign.economy.resources["steel"] <= 90 or status.text != "Godot prototype | Turn 2":
		push_error("Turn button did not update UI")
		get_tree().quit(1)
		return
	var home: int = int(WorldRegistry.DATA.data["homes"]["jp"])
	var foreign_home: int = int(WorldRegistry.DATA.data["homes"]["us"])
	if not campaign.trade.add_route("jp", "us", "oil", 2, "buy", home, foreign_home, campaign.ports, campaign.diplomacy):
		push_error("Trade route setup failed")
		get_tree().quit(1)
		return
	var before: int = campaign.economy.resources["oil"]
	campaign.trade.settle("jp", campaign.ports, campaign.economy, campaign.diplomacy)
	if campaign.economy.resources["oil"] != before + 2:
		push_error("Trade settlement failed")
		get_tree().quit(1)
		return
	campaign.diplomacy.change("jp", "us", "war")
	campaign.trade.settle("jp", campaign.ports, campaign.economy, campaign.diplomacy)
	if campaign.trade.last[0]["status"] != "blocked":
		push_error("Wartime trade restriction failed")
		get_tree().quit(1)
		return
	if campaign.naval.lengths("jp").is_empty() or campaign.economy.last_upkeep <= 0:
		push_error("Initial fleet or upkeep missing")
		get_tree().quit(1)
		return
	var restored = CampaignState.new()
	var encoded = JSON.parse_string(JSON.stringify(saver.snapshot(campaign)))
	if not saver.restore(restored, encoded) or restored.turn != campaign.turn or restored.economy.gold != campaign.economy.gold or restored.naval.ships.size() != campaign.naval.ships.size():
		push_error("Campaign snapshot round trip failed")
		get_tree().quit(1)
		return
	print("SEA_DOMINION_SMOKE_OK")
	get_tree().quit(0)

func _build_campaign_controls() -> void:
	var panel: VBoxContainer = $Center/Panel
	finance_label = Label.new()
	finance_label.text = "Treasury: 340"
	panel.add_child(finance_label)
	map_view = preload("res://scripts/ui/world_map.gd").new()
	map_view.custom_minimum_size = Vector2(780, 310)
	panel.add_child(map_view)
	panel.move_child(map_view, 1)
	var selector := OptionButton.new()
	var years := OptionButton.new()
	for year in CampaignState.YEARS:
		years.add_item("%d / %02d" % [year, 7 if year in [1940, 1942] else 1])
	panel.add_child(years)
	panel.move_child(years, 1)
	years.item_selected.connect(func(index: int):
		chosen_year = index
		map_view.campaign_index = index
		map_view.queue_redraw()
	)
	var goal := Label.new()
	goal.text = "National objective: " + str(preload("res://data/national_goals.json").data["jp"][1])
	panel.add_child(goal)
	panel.move_child(goal, 4)
	var nations: Dictionary = WorldRegistry.DATA.data["nations"]
	for side in nations:
		if side == "neutral":
			continue
		selector.add_item(str(nations[side]))
		selector.set_item_metadata(selector.item_count - 1, side)
		if side == "jp":
			selector.select(selector.item_count - 1)
	panel.add_child(selector)
	panel.move_child(selector, 2)
	selector.item_selected.connect(func(index: int):
		chosen_side = str(selector.get_item_metadata(index))
		map_view.selected_side = chosen_side
		goal.text = "National objective: " + str(preload("res://data/national_goals.json").data[map_view.selected_side][1])
		map_view.queue_redraw()
	)

	var save_row := HBoxContainer.new()
	var save_button := Button.new()
	save_button.text = "Save"
	save_button.pressed.connect(_save_campaign)
	save_row.add_child(save_button)
	var load_button := Button.new()
	load_button.text = "Load"
	load_button.pressed.connect(_load_campaign)
	save_row.add_child(load_button)
	save_status = Label.new()
	save_row.add_child(save_status)
	panel.add_child(save_row)
	_build_battle_controls(panel)
	_build_government_controls(panel)

func _save_campaign() -> void:
	save_status.text = "Saved" if saver.save(campaign) else "Save unavailable"

func _load_campaign() -> void:
	var restored = CampaignState.new()
	if not saver.load_campaign(restored):
		save_status.text = "No valid save"
		return
	campaign = restored
	chosen_side = campaign.side
	chosen_year = campaign.YEARS.find(campaign.year)
	_refresh_campaign()
	save_status.text = "Loaded"

func _build_battle_controls(panel: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	attacker_choice = OptionButton.new()
	defender_choice = OptionButton.new()
	row.add_child(attacker_choice)
	row.add_child(defender_choice)
	var start := Button.new()
	start.text = "Battle"
	start.pressed.connect(_start_battle)
	row.add_child(start)
	panel.add_child(row)
	battle_panel = VBoxContainer.new()
	battle_panel.hide()
	panel.add_child(battle_panel)
	battle_status = Label.new()
	battle_panel.add_child(battle_status)
	battle_grid = GridContainer.new()
	battle_grid.columns = 12
	battle_panel.add_child(battle_grid)
	var phase := Button.new()
	phase.text = "End phase"
	phase.pressed.connect(func():
		if campaign.battle_active:
			campaign.tactical.end_phase()
			campaign.tactical.ai_phase()
			_paint_battle()
	)
	battle_panel.add_child(phase)
	var retreat := Button.new()
	retreat.text = "Retreat"
	retreat.pressed.connect(func():
		if campaign.finish_battle(true):
			_close_battle()
	)
	battle_panel.add_child(retreat)

func _refresh_fleet_choices() -> void:
	if attacker_choice == null:
		return
	attacker_choice.clear()
	defender_choice.clear()
	for fleet in campaign.naval.fleets:
		var choice: OptionButton = attacker_choice if fleet["side"] == campaign.side else defender_choice
		choice.add_item("%s #%d" % [fleet["side"], fleet["id"]])
		choice.set_item_metadata(choice.item_count - 1, int(fleet["id"]))

func _start_battle() -> void:
	if attacker_choice.selected < 0 or defender_choice.selected < 0:
		return
	if campaign.begin_battle(int(attacker_choice.get_selected_metadata()), int(defender_choice.get_selected_metadata())):
		battle_panel.show()
		end_turn.disabled = true
		selected_unit = ""
		_paint_battle()
	else:
		save_status.text = "Battle unavailable: check war, range and supply"

func _paint_battle() -> void:
	if not campaign.tactical.winner().is_empty():
		campaign.finish_battle()
		_close_battle()
		return
	for child in battle_grid.get_children():
		battle_grid.remove_child(child)
		child.queue_free()
	battle_status.text = "Round %d | AP %d" % [campaign.tactical.round_number, campaign.tactical.points]
	for y in range(12):
		for x in range(12):
			var cell := Vector2i(x, y)
			var occupant: String = ""
			for key in campaign.tactical.units:
				var unit: Dictionary = campaign.tactical.units[key]
				if unit["hp"] > 0 and unit["cell"] == cell:
					occupant = key
					break
			var button := Button.new()
			button.custom_minimum_size = Vector2(32, 32)
			button.text = "." if occupant.is_empty() else ("P" if campaign.tactical.units[occupant]["side"] == campaign.side else "E")
			button.tooltip_text = occupant
			button.pressed.connect(_battle_cell.bind(cell, occupant))
			battle_grid.add_child(button)

func _battle_cell(cell: Vector2i, occupant: String) -> void:
	if not campaign.battle_active:
		return
	if not occupant.is_empty() and campaign.tactical.units[occupant]["side"] == campaign.side:
		selected_unit = occupant
		return
	if selected_unit.is_empty():
		return
	if occupant.is_empty():
		campaign.tactical.move_unit(selected_unit, cell)
	else:
		campaign.tactical.fire(selected_unit, occupant)
	_paint_battle()

func _close_battle() -> void:
	battle_panel.hide()
	end_turn.disabled = false
	_refresh_campaign()
	_save_campaign()

func _build_government_controls(panel: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	port_choice = OptionButton.new()
	partner_choice = OptionButton.new()
	person_choice = OptionButton.new()
	command_choice = OptionButton.new()
	for command in ["commerce", "industry", "port", "defense", "civil", "treaty", "promote", "recon", "counterintelligence", "war", "peace", "ally", "truce", "neutral"]:
		command_choice.add_item(command)
	for control in [port_choice, partner_choice, person_choice, command_choice]:
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(control)
	var execute := Button.new()
	execute.text = "Execute"
	execute.pressed.connect(_government_command)
	row.add_child(execute)
	panel.add_child(row)

func _refresh_government_choices() -> void:
	if port_choice == null:
		return
	port_choice.clear()
	partner_choice.clear()
	person_choice.clear()
	for port in campaign.ports:
		if port["owner"] == campaign.side:
			port_choice.add_item(str(port["name"]))
			port_choice.set_item_metadata(port_choice.item_count - 1, int(port["id"]))
	for partner in campaign.participants:
		if partner != campaign.side:
			partner_choice.add_item(str(partner))
	for person in preload("res://data/naval_roster.json").data["people"]:
		if person["side"] == campaign.side:
			person_choice.add_item(str(person["name"]))
			person_choice.set_item_metadata(person_choice.item_count - 1, person["en"])

func _government_command() -> void:
	if campaign.side.is_empty() or campaign.battle_active:
		return
	var command: String = command_choice.get_item_text(command_choice.selected)
	var partner: String = partner_choice.get_item_text(partner_choice.selected) if partner_choice.selected >= 0 else ""
	var ok: bool = false
	if command in ["commerce", "industry", "port", "defense", "civil"] and port_choice.selected >= 0:
		ok = campaign.government.invest(campaign, int(port_choice.get_selected_metadata()), command)
	elif command == "promote" and person_choice.selected >= 0:
		ok = campaign.government.promote(campaign, str(person_choice.get_selected_metadata()))
	elif command == "treaty":
		ok = campaign.government.treaty(campaign, partner)
	elif command in ["recon", "counterintelligence"]:
		ok = campaign.government.intelligence_operation(campaign, partner, command)
	elif command in ["war", "peace", "ally", "truce", "neutral"]:
		ok = campaign.government.negotiate(campaign, partner, command)
	if ok:
		campaign.outcome = campaign.victory.evaluate(campaign)
		_refresh_campaign()
		_save_campaign()
	else:
		save_status.text = "Command unavailable"
