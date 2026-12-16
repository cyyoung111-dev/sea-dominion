extends RefCounted
const SCHEMA: int = 1
const PATH: String = "user://sea_dominion_campaign.json"

func snapshot(game) -> Dictionary:
	var ai_economies: Dictionary = {}
	for side in game.ai.economies:
		var e = game.ai.economies[side]
		ai_economies[side] = {"gold": e.gold, "resources": e.resources, "policy": e.policy}
	return {"schema": SCHEMA, "government": game.government.snapshot(), "side": game.side, "year": game.year, "turn": game.turn, "participants": game.participants, "ports": game.ports, "goal": game.goal, "targets": game.victory.targets, "baseline": game.victory.baseline, "outcome": game.outcome, "economy": {"gold": game.economy.gold, "resources": game.economy.resources, "policy": game.economy.policy}, "relations": game.diplomacy.relations, "trade": {"routes": game.trade.routes, "foreign": game.trade.foreign, "treasury": game.trade.treasury}, "naval": {"ships": game.naval.ships, "fleets": game.naval.fleets, "construction": game.naval.construction, "next_id": game.naval.next_id}, "difficulty": game.ai.difficulty, "ai_economies": ai_economies, "combat_reports": game.combat.reports}.duplicate(true)

func save(game) -> bool:
	if game.side.is_empty() or game.battle_active:
		return false
	var file := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(snapshot(game)))
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	if not ok:
		return false
	var absolute: String = ProjectSettings.globalize_path(PATH)
	if FileAccess.file_exists(PATH):
		if DirAccess.copy_absolute(absolute, absolute + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(absolute + ".tmp", absolute) == OK

func read_snapshot() -> Dictionary:
	for path in [PATH, PATH + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary and int(data.get("schema", 0)) == SCHEMA and data.get("ports") is Array and data.get("participants") is Array and data.get("naval") is Dictionary and data.get("economy") is Dictionary:
			return data
	return {}

func restore(game, data: Dictionary) -> bool:
	if int(data.get("schema", 0)) != SCHEMA:
		return false
	for key in ["side", "year", "turn", "participants", "ports", "goal", "targets", "baseline", "economy", "relations", "trade", "naval", "difficulty", "ai_economies", "combat_reports"]:
		if not data.has(key):
			return false
	if not data["participants"] is Array or not data["ports"] is Array or data["ports"].size() != game.WORLD.data["ports"].size() or int(data["turn"]) < 1:
		return false
	for i in range(data["ports"].size()):
		var port = data["ports"][i]
		if not port is Dictionary or int(port.get("id", -1)) != i or not port.has("owner"):
			return false
	for key in ["economy", "relations", "trade", "naval", "ai_economies", "goal", "targets"]:
		if not data[key] is Dictionary:
			return false
	for key in ["gold", "resources", "policy"]:
		if not data["economy"].has(key):
			return false
	for key in ["ships", "fleets", "construction", "next_id"]:
		if not data["naval"].has(key):
			return false
	for key in ["routes", "foreign", "treasury"]:
		if not data["trade"].has(key):
			return false
	var year_index: int = game.YEARS.find(int(data["year"]))
	if not game.start(str(data["side"]), year_index, data["participants"]):
		return false
	game.turn = int(data["turn"])
	game.ports = data["ports"].duplicate(true)
	game.goal = data["goal"].duplicate(true)
	game.goal["home"] = int(game.goal["home"])
	game.victory.targets = data["targets"].duplicate(true)
	game.victory.baseline = data["baseline"].duplicate(true)
	game.economy.gold = int(data["economy"]["gold"])
	game.economy.resources = data["economy"]["resources"].duplicate(true)
	game.economy.policy = str(data["economy"]["policy"])
	game.diplomacy.relations = data["relations"].duplicate(true)
	game.trade.routes = data["trade"]["routes"].duplicate(true)
	for route in game.trade.routes:
		route["origin"] = int(route["origin"])
		route["destination"] = int(route["destination"])
	game.trade.foreign = data["trade"]["foreign"].duplicate(true)
	game.trade.treasury = data["trade"]["treasury"].duplicate(true)
	game.naval.ships = data["naval"]["ships"].duplicate(true)
	game.naval.fleets = data["naval"]["fleets"].duplicate(true)
	for fleet in game.naval.fleets:
		fleet["port"] = int(fleet["port"])
		fleet["id"] = int(fleet["id"])
	game.naval.construction = data["naval"]["construction"].duplicate(true)
	for order in game.naval.construction:
		order["port"] = int(order["port"])
	game.naval.next_id = int(data["naval"]["next_id"])
	game.ai.difficulty = str(data["difficulty"])
	for side in game.ai.economies:
		if data["ai_economies"].has(side):
			var e = game.ai.economies[side]
			var saved: Dictionary = data["ai_economies"][side]
			e.gold = int(saved["gold"])
			e.resources = saved["resources"].duplicate(true)
			e.policy = str(saved["policy"])
	game.combat.reports = data["combat_reports"].duplicate(true)
	game.government.restore(data.get("government", {}))
	game.outcome = game.victory.evaluate(game)
	return true

func load_campaign(game) -> bool:
	return restore(game, read_snapshot())
