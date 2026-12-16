extends RefCounted
const SCHEMA: int = 1
const PATH: String = "user://sea_dominion_campaign.json"

func snapshot(game) -> Dictionary:
	var ai_economies: Dictionary = {}
	for side in game.ai.economies:
		var e = game.ai.economies[side]
		ai_economies[side] = {"gold": e.gold, "resources": e.resources, "policy": e.policy}
	return {"schema": SCHEMA, "side": game.side, "year": game.year, "turn": game.turn, "participants": game.participants, "ports": game.ports, "goal": game.goal, "targets": game.victory.targets, "baseline": game.victory.baseline, "outcome": game.outcome, "economy": {"gold": game.economy.gold, "resources": game.economy.resources, "policy": game.economy.policy}, "relations": game.diplomacy.relations, "trade": {"routes": game.trade.routes, "foreign": game.trade.foreign, "treasury": game.trade.treasury}, "naval": {"ships": game.naval.ships, "fleets": game.naval.fleets, "construction": game.naval.construction, "next_id": game.naval.next_id}, "difficulty": game.ai.difficulty, "ai_economies": ai_economies, "combat_reports": game.combat.reports}.duplicate(true)

func save(game) -> bool:
	if game.side.is_empty():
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
