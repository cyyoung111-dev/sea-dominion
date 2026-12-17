extends RefCounted
const WORLD = preload("res://data/world_registry.json")
const GOALS = preload("res://data/national_goals.json")
const YEARS = [1939, 1940, 1941, 1942, 1943, 1944]
var scenario = preload("res://scripts/core/scenario_state.gd").new()
var start_month: int = 1
var side: String = ""
var year: int = 1939
var turn: int = 1
var ports: Array = []
var participants: Array = []
var goal: Dictionary = {}
var government = preload("res://scripts/core/government_state.gd").new()
var tactical = preload("res://scripts/naval/tactical_battle.gd").new()
var victory = preload("res://scripts/core/victory_state.gd").new()
var outcome: Dictionary = {}
var chronicle: Array = []
var alternate_history: bool = false
var battle_active: bool = false
var battle_attacker: int = -1
var battle_defender: int = -1
var ai = preload("res://scripts/ai/national_ai.gd").new()
var combat = preload("res://scripts/naval/combat_state.gd").new()
var naval = preload("res://scripts/naval/fleet_state.gd").new()
var diplomacy = preload("res://scripts/diplomacy/diplomacy_state.gd").new()
var trade = preload("res://scripts/economy/trade_state.gd").new()
var economy = preload("res://scripts/economy/economy_state.gd").new()

func start(nation: String, year_index: int, active: Array, goal_mode: String = "national", legacy: bool = false) -> bool:
	if not GOALS.data.has(nation) or year_index < 0 or year_index >= YEARS.size() or not active.has(nation) or not goal_mode in ["national","sea","world","survival"]:
		return false
	if active.size() < 2:
		return false
	for participant in active:
		if not GOALS.data.has(participant) or active.count(participant) != 1:
			return false
	battle_active = false
	side = nation
	year = YEARS[year_index]
	start_month = scenario.legacy_month(year) if legacy else scenario.month(year)
	turn = 1
	participants = active.duplicate()
	ports = WORLD.data["ports"].duplicate(true)
	scenario.owners(ports, year, legacy)
	economy.initialize(ports, side)
	government.reset()
	chronicle.clear()
	diplomacy.initialize(participants)
	scenario.relations(diplomacy, participants, year, legacy)
	if year == 1939:
		economy.gold = 270
	elif year == 1944:
		economy.gold = 480
	trade.initialize(participants)
	naval.initialize(participants, year, side, ports, legacy)
	combat.reports.clear()
	ai.initialize(participants, side, ports)
	var profile: Array = GOALS.data[side]
	goal = {"kind": profile[0], "title": profile[1], "region": profile[2], "growth": profile[3], "home": int(WORLD.data["homes"][side]), "mode": goal_mode}
	victory.initialize(self)
	outcome = victory.evaluate(self)
	return true

func current_date() -> Array:
	var elapsed: int = start_month - 1 + turn - 1
	return [year + floori(elapsed / 12.0), elapsed % 12 + 1]

func advance() -> bool:
	if battle_active or side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	var before: Dictionary = monthly_snapshot()
	economy.settle(ports, side, naval.lengths(side))
	trade.settle(side, ports, economy, diplomacy)
	ai.advance(self)
	turn += 1
	government.expire_armistices(self)
	naval.recover_crews()
	naval.finish_orders(turn, ports)
	chronicle.append({"turn":turn,"before":before,"after":monthly_snapshot(),"income":economy.last_income,"upkeep":economy.last_upkeep})
	if chronicle.size() > 12:
		chronicle.pop_front()
	outcome = victory.evaluate(self)
	return true

func owned_count() -> int:
	var count := 0
	for port in ports:
		if port["owner"] == side:
			count += 1
	return count

func capture_port(fleet_id: int, destination: int) -> bool:
	if battle_active or side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	if not combat.capture(fleet_id, destination, side, turn, ports, naval, diplomacy, economy):
		return false
	outcome = victory.evaluate(self)
	return true

func begin_battle(attacker_id: int, defender_id: int, obstacles: Array = []) -> bool:
	if battle_active or side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	var a: Dictionary = naval.find_fleet(attacker_id)
	var b: Dictionary = naval.find_fleet(defender_id)
	if a.is_empty() or b.is_empty() or a["side"] != side or a["used"] == turn or a["supply"] < 10 or diplomacy.relation(side, b["side"]) != "war":
		return false
	var nearby: bool = a["port"] == b["port"]
	for edge in WORLD.data["edges"]:
		if (edge[0] == a["port"] and edge[1] == b["port"]) or (edge[1] == a["port"] and edge[0] == b["port"]):
			nearby = true
	if not nearby or combat.strength(a, naval.ships) <= 0 or combat.strength(b, naval.ships) <= 0:
		return false
	if not tactical.setup(a, b, naval.ships, obstacles) or not economy.consume("oil", 2):
		return false
	battle_active = true
	battle_attacker = attacker_id
	battle_defender = defender_id
	a["used"] = turn
	a["supply"] -= 10
	naval.crew_activity(a, 20, 5)
	naval.crew_activity(b, 20, 5)
	b["supply"] = maxi(0, int(b["supply"]) - 5)
	return true

func finish_battle(retreat: bool = false) -> bool:
	if not battle_active or (not retreat and tactical.winner().is_empty()):
		return false
	for key in tactical.units:
		naval.ships[key]["hp"] = tactical.units[key]["hp"]
	combat.reports.append({"turn": turn, "action": "tactical", "attacker": battle_attacker, "defender": battle_defender, "winner": tactical.sides[1] if retreat else tactical.winner(), "retreat": retreat})
	battle_active = false
	outcome = victory.evaluate(self)
	return true

func monthly_snapshot() -> Dictionary:
	return {"gold":economy.gold,"steel":int(economy.resources["steel"]),"food":int(economy.resources["food"]),"oil":int(economy.resources["oil"]),"parts":int(economy.resources["parts"]),"ports":owned_count(),"ships":naval.lengths(side).size()}
