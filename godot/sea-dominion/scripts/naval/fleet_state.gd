extends RefCounted
const ROSTER = preload("res://data/naval_roster.json")
const WORLD = preload("res://data/world_registry.json")
var fleets: Array = []
var ships: Dictionary = {}
var next_id: int = 1

func initialize(nations: Array, year: int) -> void:
	fleets.clear()
	ships.clear()
	next_id = 1
	for nation in nations:
		var fleet: Dictionary = {"id": next_id, "side": nation, "port": int(WORLD.data["homes"][nation]), "supply": 100, "used": 0, "ships": []}
		next_id += 1
		for key in ROSTER.data["ships"]:
			var spec: Dictionary = ROSTER.data["ships"][key]
			var dates: Array = ROSTER.data["ship_dates"].get(key, [1939, 9999])
			if spec["side"] != nation or year < int(dates[0]) or year > int(dates[1]):
				continue
			ships[key] = {"side": nation, "hp": int(spec["len"]) * 100, "max_hp": int(spec["len"]) * 100}
			fleet["ships"].append(key)
			if fleet["ships"].size() >= 6:
				break
		if not fleet["ships"].is_empty():
			fleets.append(fleet)

func lengths(side: String) -> Array:
	var result: Array = []
	for key in ships:
		if ships[key]["side"] == side and ships[key]["hp"] > 0:
			result.append(ROSTER.data["ships"][key]["len"])
	return result

func find_fleet(id: int) -> Dictionary:
	for fleet in fleets:
		if fleet["id"] == id:
			return fleet
	return {}

func move(id: int, destination: int, side: String, turn: int, ports: Array, diplomacy, economy) -> bool:
	var fleet := find_fleet(id)
	if fleet.is_empty() or fleet["side"] != side or fleet["used"] == turn or destination < 0 or destination >= ports.size() or fleet["supply"] < 10:
		return false
	var origin: int = fleet["port"]
	var adjacent: bool = false
	for edge in WORLD.data["edges"]:
		if (int(edge[0]) == origin and int(edge[1]) == destination) or (int(edge[1]) == origin and int(edge[0]) == destination):
			adjacent = true
			break
	var owner: String = ports[destination]["owner"]
	if not adjacent or (owner != side and diplomacy.relation(side, owner) != "ally"):
		return false
	if not economy.consume("oil", 2):
		return false
	fleet["port"] = destination
	fleet["supply"] -= 10
	fleet["used"] = turn
	return true

func resupply(id: int, side: String, ports: Array, economy) -> bool:
	var fleet := find_fleet(id)
	if fleet.is_empty() or fleet["side"] != side or ports[fleet["port"]]["owner"] != side or fleet["supply"] >= 100:
		return false
	if not economy.consume("parts", 2):
		return false
	fleet["supply"] = mini(100, int(fleet["supply"]) + 30)
	return true
