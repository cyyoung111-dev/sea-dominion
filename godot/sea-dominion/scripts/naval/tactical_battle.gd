extends RefCounted
const Hull = preload("res://scripts/naval/hull_identity.gd")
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
const HISTORY_LIMIT := 120
var recent_events: Array[Dictionary] = []
var history_events: Array[Dictionary] = []
var history_omitted := 0

func setup(attacker: Dictionary, defender: Dictionary, ships: Dictionary, obstacles: Array = []) -> bool:
	if attacker["side"] == defender["side"]:
		return false
	units.clear()
	recent_events.clear()
	history_events.clear()
	history_omitted = 0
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
			units[key] = {"side":fleet["side"],"cell":cell,"hp":int(ships[key]["hp"]),"max_hp":int(ships[key].get("max_hp",ships[key]["hp"]))}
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
	_remember({"type":"move","actor":key,"cell":destination})
	return true

# The game board uses the existing one-point cardinal step. Search once per
# board paint; occupied cells and terrain are never traversed.
func reachable_paths(key: String) -> Dictionary:
	var mover: Dictionary = units.get(key,{})
	if mover.is_empty() or mover["side"]!=active_side or mover["hp"]<=0 or points<=0:
		return {}
	var blocked := {}
	for u: Dictionary in units.values():
		if u["hp"]>0:
			blocked[u["cell"]] = true
	for cell: Vector2i in terrain:
		blocked[cell] = true
	var start: Vector2i = mover["cell"]
	var queue: Array[Vector2i] = [start]
	var paths := {start: []}
	var i := 0
	while i<queue.size():
		var here: Vector2i = queue[i]
		i += 1
		var route: Array = paths[here]
		if route.size()>=points:
			continue
		for direction: Vector2i in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
			var next := here+direction
			if next.x<0 or next.y<0 or next.x>=width or next.y>=height or blocked.has(next) or paths.has(next):
				continue
			paths[next] = route+[next]
			queue.append(next)
	paths.erase(start)
	return paths

func move_to_tile(key: String, destination: Vector2i) -> int:
	var route: Array = reachable_paths(key).get(destination,[])
	# Inputs cannot interleave between these synchronous board steps.
	for step: Vector2i in route:
		if not move_unit(key,step):
			return 0
	return route.size()

func reach(key: String) -> int:
	if not units.has(key):
		return 0
	var spec: Dictionary = Hull.spec(key)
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
	var spec: Dictionary = Hull.spec(key)
	var enemy: Dictionary = Hull.spec(target)
	var damage: int = maxi(10, 25 * int(spec["len"]) - 8 * int(enemy["armor"]))
	if round_number == 1 and b["side"] == sides[0] and posture == "guard" and not guard_used:
		damage = maxi(0, damage - 25)
		guard_used = true
	var before: int = b["hp"]
	b["hp"] = maxi(0,before-damage)
	points -= 1
	_remember({"type":"fire","actor":key,"target":target,"damage":before-int(b["hp"]),"hp":b["hp"]})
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

func _remember(event: Dictionary) -> void:
	event["side"] = active_side
	event["round"] = round_number
	recent_events.append(event)
	if recent_events.size()>12:
		recent_events.pop_front()
	history_events.append(event)
	if history_events.size()>HISTORY_LIMIT:
		history_events.pop_front()
		history_omitted += 1

# Find a legal approach to firing range, even when a barrier requires an
# initial sideways step. The route is planning only; one move uses one point.
func _approach(key: String, enemies: Array) -> Vector2i:
	var start: Vector2i = units[key]["cell"]
	var occupied: Dictionary = {}
	for u: Dictionary in units.values():
		if u["hp"]>0 and u["cell"]!=start:
			occupied[u["cell"]] = true
	var queue: Array[Vector2i] = [start]
	var first: Dictionary = {start:start}
	var head := 0
	while head<queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if cell!=start:
			for enemy: String in enemies:
				if distance(cell,units[enemy]["cell"])<=reach(key):
					return first[cell]
		for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = cell+offset
			if next.x<0 or next.x>=width or next.y<0 or next.y>=height or first.has(next) or occupied.has(next) or terrain.has(next):
				continue
			first[next] = next if cell==start else first[cell]
			queue.append(next)
	return start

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
			var next := _approach(key,targets)
			if move_unit(key,next):
				acted = true
				break
		if not acted:
			_remember({"type":"hold","actor":""})
			break
	end_phase(action_points)
