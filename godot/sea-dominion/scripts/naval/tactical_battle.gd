extends RefCounted
const ROSTER = preload("res://data/naval_roster.json")
var units: Dictionary = {}
var terrain: Array = []
var width: int = 12
var height: int = 12
var active_side: String = ""
var sides: Array = []
var round_number: int = 1
var points: int = 3
var posture: String = "balanced"
var guard_used: bool = false
var posture_locked: bool = false

func setup(attacker: Dictionary, defender: Dictionary, ships: Dictionary, obstacles: Array = []) -> bool:
	if attacker["side"] == defender["side"]:
		return false
	units.clear()
	terrain = obstacles.duplicate()
	sides = [attacker["side"], defender["side"]]
	active_side = sides[0]
	round_number = 1
	points = 3
	posture = "balanced"
	guard_used = false
	posture_locked = false
	for index in range(2):
		var fleet: Dictionary = attacker if index == 0 else defender
		var row: int = 0
		for key in fleet["ships"]:
			if int(ships[key]["hp"]) <= 0:
				continue
			var cell := Vector2i(0 if index == 0 else width - 1, row)
			if row >= height or terrain.has(cell):
				units.clear()
				return false
			units[key] = {"side": fleet["side"], "cell": cell, "hp": int(ships[key]["hp"])}
			row += 1
	return not units.is_empty()

func set_posture(kind: String) -> bool:
	if not kind in ["balanced","scan","rush","guard"] or posture_locked or sides.size() != 2 or round_number != 1 or active_side != sides[0] or points != 3:
		return false
	posture = kind
	posture_locked = true
	points = 4 if kind == "rush" else (2 if kind in ["scan","guard"] else 3)
	return true

func distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

func can_move(key: String, destination: Vector2i) -> bool:
	if not units.has(key) or points <= 0:
		return false
	var unit: Dictionary = units[key]
	if unit["side"] != active_side or unit["hp"] <= 0 or distance(unit["cell"], destination) != 1 or destination.x < 0 or destination.x >= width or destination.y < 0 or destination.y >= height or terrain.has(destination):
		return false
	for other in units.values():
		if other["hp"] > 0 and other["cell"] == destination:
			return false
	return true

func move_unit(key: String, destination: Vector2i) -> bool:
	if not can_move(key,destination):
		return false
	units[key]["cell"] = destination
	points -= 1
	return true

func reach(key: String) -> int:
	if not units.has(key):
		return 0
	var spec: Dictionary = ROSTER.data["ships"][key]
	if spec["weapon"] == "supply":
		return 0
	var result: int = 6 if spec["weapon"] == "air" else (4 if spec["weapon"] == "heavy" else 3)
	if round_number == 1 and active_side == sides[0] and posture == "scan":
		result += 2
	if round_number == 1 and active_side == sides[0] and posture == "rush":
		result = maxi(1,result-1)
	return result

func can_fire(key: String, target: String) -> bool:
	if not units.has(key) or not units.has(target) or points <= 0:
		return false
	var a: Dictionary = units[key]
	var b: Dictionary = units[target]
	return a["side"] == active_side and a["side"] != b["side"] and a["hp"] > 0 and b["hp"] > 0 and reach(key) > 0 and distance(a["cell"],b["cell"]) <= reach(key)

func fire(key: String, target: String) -> bool:
	if not can_fire(key,target):
		return false
	var b: Dictionary = units[target]
	var spec: Dictionary = ROSTER.data["ships"][key]
	var enemy: Dictionary = ROSTER.data["ships"][target]
	var damage: int = maxi(10, 25 * int(spec["len"]) - 8 * int(enemy["armor"]))
	if round_number == 1 and b["side"] == sides[0] and posture == "guard" and not guard_used:
		damage = maxi(0, damage - 25)
		guard_used = true
	b["hp"] = maxi(0, int(b["hp"]) - damage)
	points -= 1
	return true

func end_phase(action_points: int = 3) -> void:
	active_side = sides[1] if active_side == sides[0] else sides[0]
	if active_side == sides[0]:
		round_number += 1
	points = maxi(1, action_points)

func winner() -> String:
	var alive: Array = []
	for unit in units.values():
		if unit["hp"] > 0 and not alive.has(unit["side"]):
			alive.append(unit["side"])
	return str(alive[0]) if alive.size() == 1 else ""

func ai_phase(action_points: int = 3) -> void:
	if sides.size() != 2 or active_side != sides[1]:
		return
	for step in range(points):
		if not winner().is_empty():
			break
		var acted: bool = false
		for key in units:
			if units[key]["side"] != active_side or units[key]["hp"] <= 0 or reach(key) == 0:
				continue
			var targets: Array = []
			for enemy in units:
				if units[enemy]["side"] != active_side and units[enemy]["hp"] > 0:
					targets.append(enemy)
			targets.sort_custom(func(a, b): return distance(units[key]["cell"], units[a]["cell"]) < distance(units[key]["cell"], units[b]["cell"]))
			for enemy in targets:
				if fire(key, enemy):
					acted = true
					break
			if acted:
				break
			if targets.is_empty():
				continue
			var origin: Vector2i = units[key]["cell"]
			var destination: Vector2i = units[targets[0]]["cell"]
			for offset in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next: Vector2i = origin + offset
				if distance(next, destination) < distance(origin, destination) and move_unit(key, next):
					acted = true
					break
			if acted:
				break
		if not acted:
			break
	end_phase(action_points)
