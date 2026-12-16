extends RefCounted
const WORLD = preload("res://data/world_registry.json")
const GOALS = preload("res://data/national_goals.json")
const YEARS = [1939, 1941, 1943, 1944]
var side: String = ""
var year: int = 1939
var turn: int = 1
var ports: Array = []
var participants: Array = []
var goal: Dictionary = {}
var tactical = preload("res://scripts/naval/tactical_battle.gd").new()
var victory = preload("res://scripts/core/victory_state.gd").new()
var outcome: Dictionary = {}
var ai = preload("res://scripts/ai/national_ai.gd").new()
var combat = preload("res://scripts/naval/combat_state.gd").new()
var naval = preload("res://scripts/naval/fleet_state.gd").new()
var diplomacy = preload("res://scripts/diplomacy/diplomacy_state.gd").new()
var trade = preload("res://scripts/economy/trade_state.gd").new()
var economy = preload("res://scripts/economy/economy_state.gd").new()

func start(nation: String, year_index: int, active: Array) -> bool:
	if not GOALS.data.has(nation) or year_index < 0 or year_index >= YEARS.size() or not active.has(nation):
		return false
	side = nation
	year = YEARS[year_index]
	turn = 1
	participants = active.duplicate()
	ports = WORLD.data["ports"].duplicate(true)
	for port in ports:
		if port.has("owners"):
			port["owner"] = port["owners"][year_index]
	economy.initialize(ports, side)
	diplomacy.initialize(participants)
	trade.initialize(participants)
	naval.initialize(participants, year)
	combat.reports.clear()
	ai.initialize(participants, side, ports)
	var profile: Array = GOALS.data[side]
	goal = {"kind": profile[0], "title": profile[1], "region": profile[2], "growth": profile[3], "home": int(WORLD.data["homes"][side])}
	victory.initialize(self)
	outcome = victory.evaluate(self)
	return true

func advance() -> bool:
	if side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	economy.settle(ports, side, naval.lengths(side))
	trade.settle(side, ports, economy, diplomacy)
	ai.advance(self)
	turn += 1
	naval.finish_orders(turn, ports)
	outcome = victory.evaluate(self)
	return true

func owned_count() -> int:
	var count := 0
	for port in ports:
		if port["owner"] == side:
			count += 1
	return count

func capture_port(fleet_id: int, destination: int) -> bool:
	if side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	if not combat.capture(fleet_id, destination, side, turn, ports, naval, diplomacy, economy):
		return false
	outcome = victory.evaluate(self)
	return true
