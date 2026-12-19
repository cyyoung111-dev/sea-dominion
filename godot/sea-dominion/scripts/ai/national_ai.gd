extends RefCounted
const LEVELS = preload("res://data/ai_difficulty.json")
const WORLD = preload("res://data/world_registry.json")
const ROSTER = preload("res://data/naval_roster.json")
const ECONOMY = preload("res://scripts/economy/economy_state.gd")
var economies: Dictionary = {}
var difficulty: String = "normal"
var last_actions: Array = []
var adjacency: Dictionary = {}
const OPENING_CAPTURE_CAPS := [3,3,4]
var opening_capture_pacing := false

func opening_capture_cap(turn: int) -> int:
	if not opening_capture_pacing or difficulty!="easy" or turn<1 or turn>OPENING_CAPTURE_CAPS.size():
		return -1
	return OPENING_CAPTURE_CAPS[turn-1]

func initialize(nations: Array, player: String, ports: Array) -> void:
	economies.clear()
	opening_capture_pacing = false
	last_actions.clear()
	adjacency.clear()
	for edge in WORLD.data["edges"]:
		var a: int = int(edge[0])
		var b: int = int(edge[1])
		if not adjacency.has(a): adjacency[a] = []
		if not adjacency.has(b): adjacency[b] = []
		adjacency[a].append(b)
		adjacency[b].append(a)
	for side in nations:
		if side == player:
			continue
		var economy = ECONOMY.new()
		economy.nation = side
		economies[side] = economy

func advance(game) -> void:
	last_actions.clear()
	var policy: Dictionary = LEVELS.data.get(difficulty, LEVELS.data["normal"])
	# One budget across AI countries, per month. Only completed captures of
	# the player's ports count. Existing AI attacks and alternate orders still run.
	var player_capture_cap := opening_capture_cap(int(game.turn))
	var player_captures := 0
	for side in economies:
		var economy = economies[side]
		economy.settle(game.ports, side, game.naval.lengths(side), 0.8 if int(game.government.cabinet.get(side, 0)) > game.turn else 1.0)
		var acted: int = 0
		for fleet in game.naval.fleets:
			if fleet["side"] != side or acted >= int(policy["actorCap"]) or fleet["used"] == game.turn or game.naval.crew_summary(fleet)["count"] == 0:
				continue
			if fleet["supply"] < 50 and game.naval.resupply(fleet["id"], side, game.ports, economy):
				acted += 1
				last_actions.append({"side": side, "action": "resupply", "fleet": fleet["id"]})
				continue
			var crew: Dictionary = game.naval.crew_summary(fleet)
			if (crew["fatigue"] >= 45 or crew["morale"] < 55) and game.naval.crew_command(fleet["id"],"rest",side,game.turn,game.ports,economy):
				acted += 1
				last_actions.append({"side":side,"action":"rest","fleet":fleet["id"]})
				continue
			var damaged: String = ""
			var lowest: float = 0.8
			for key in fleet["ships"]:
				var ship: Dictionary = game.naval.ships[key]
				var health: float = float(ship["hp"])/maxf(1,float(ship["max_hp"]))
				if health > 0 and health < lowest:
					lowest = health
					damaged = key
			if not damaged.is_empty() and game.naval.repair(fleet["id"],damaged,side,game.ports,economy):
				acted += 1
				last_actions.append({"side":side,"action":"repair","fleet":fleet["id"],"ship":damaged})
				continue
			var own_strength: float = game.combat.strength(fleet, game.naval.ships)
			if own_strength <= 0:
				continue
			var neighbors: Array = adjacent_ports(int(fleet["port"]))
			# Withdraw low-readiness fleets to their own ports instead of attacking.
			if fleet["supply"] < 25 or crew["fatigue"] >= 70 or lowest < 0.35:
				var refuge: int = route_step(int(fleet["port"]), side, game, true)
				if refuge >= 0 and game.naval.move(fleet["id"],refuge,side,game.turn,game.ports,game.diplomacy,economy):
					acted += 1
					last_actions.append({"side":side,"action":"withdraw","fleet":fleet["id"],"port":refuge})
				continue
			var candidates: Array = []
			for enemy in game.naval.fleets:
				if game.diplomacy.relation(side, enemy["side"]) != "war" or (enemy["port"] != fleet["port"] and not neighbors.has(enemy["port"])):
					continue
				var strength: float = game.combat.strength(enemy, game.naval.ships)
				if strength > 0 and own_strength / strength >= float(policy["threshold"]):
					candidates.append({"id": enemy["id"], "score": own_strength / strength})
			candidates.sort_custom(func(a, b): return a["score"] > b["score"])
			for candidate in candidates:
				var report: Dictionary = game.combat.engage(fleet["id"], candidate["id"], side, game.turn, game.naval, game.diplomacy, economy)
				if not report.is_empty():
					acted += 1
					last_actions.append({"side": side, "action": "engage", "fleet": fleet["id"]})
					break

			if fleet["used"] == game.turn or acted >= int(policy["actorCap"]):
				continue
			for destination in neighbors:
				var owner: String = game.ports[destination]["owner"]
				if owner != "neutral" and game.diplomacy.relation(side, owner) != "war":
					continue
				var is_player_port: bool = owner==game.side
				if is_player_port and player_capture_cap>=0 and player_captures>=player_capture_cap:
					continue
				if game.combat.capture(fleet["id"], destination, side, game.turn, game.ports, game.naval, game.diplomacy, economy):
					if is_player_port:
						player_captures += 1
					acted += 1
					last_actions.append({"side": side, "action": "capture", "port": destination})
					break
			if fleet["used"] == game.turn or acted >= int(policy["actorCap"]):
				continue
			var best_port: int = route_step(int(fleet["port"]),side,game,false)
			if best_port >= 0 and game.naval.move(fleet["id"], best_port, side, game.turn, game.ports, game.diplomacy, economy):
				acted += 1
				last_actions.append({"side": side, "action": "move", "port": best_port})

		if acted < int(policy["actorCap"]) and game.turn % 3 == 0:
			if _reinforce(game,side,economy):
				acted += 1
		if acted < int(policy["actorCap"]) and game.turn % 4 == 0:
			_develop(game,side,economy)

func _reinforce(game, side: String, economy) -> bool:
	for order in game.naval.construction:
		if order["side"] == side:
			return false
	var living: int = game.naval.lengths(side).size()
	if living >= 5 or economy.gold < 100:
		return false
	var yards: Array = []
	for port in game.ports:
		if port["owner"] == side and int(port.get("damage",0)) < 40:
			yards.append(port)
	yards.sort_custom(func(a,b): return a["industry"] > b["industry"])
	for key in ROSTER.data["ships"]:
		for yard in yards:
			if game.naval.order_ship(key,side,int(yard["id"]),game.current_date()[0],game.turn,game.ports,economy):
				last_actions.append({"side":side,"action":"build","ship":key,"port":yard["id"]})
				return true
	return false

func _develop(game, side: String, economy) -> void:
	if economy.gold < 100:
		return
	var owned: Array = []
	for port in game.ports:
		if port["owner"] == side:
			owned.append(port)
	owned.sort_custom(func(a,b): return a["damage"] > b["damage"])
	for port in owned:
		if int(port["damage"]) >= 25 and economy.consume("parts",5):
			economy.gold -= 35
			port["damage"] = maxi(0,int(port["damage"])-25)
			last_actions.append({"side":side,"action":"port_repair","port":port["id"]})
			return
	for port in owned:
		var field: String = "industry" if game.naval.lengths(side).size() < 5 else "commerce"
		if int(port["damage"]) < 40 and economy.gold >= 40*int(port[field])+60 and economy.develop(port,field):
			last_actions.append({"side":side,"action":"develop","port":port["id"],"field":field})
			return

func adjacent_ports(origin: int) -> Array:
	if adjacency.has(origin):
		return adjacency[origin]
	var result: Array = []
	for edge in WORLD.data["edges"]:
		if int(edge[0]) == origin: result.append(int(edge[1]))
		elif int(edge[1]) == origin: result.append(int(edge[0]))
	return result

# Search through friendly sea routes, not only the immediate frontier gradient.
func route_step(origin: int, side: String, game, refuge: bool) -> int:
	if refuge and game.ports[origin]["owner"] == side:
		return -1
	if not refuge and frontier_score(origin,side,game) > 0:
		return -1
	var queue: Array = [{"port":origin,"first":-1}]
	var seen: Dictionary = {origin:true}
	var index: int = 0
	while index < queue.size():
		var node: Dictionary = queue[index]
		index += 1
		for id in adjacent_ports(int(node["port"])):
			if seen.has(id):
				continue
			seen[id] = true
			var owner: String = game.ports[id]["owner"]
			if owner != side and game.diplomacy.relation(side,owner) != "ally":
				continue
			var first: int = id if int(node["first"]) < 0 else int(node["first"])
			if (refuge and owner == side) or (not refuge and owner == side and frontier_score(id,side,game) > 0):
				return first
			queue.append({"port":id,"first":first})
	return -1

func frontier_score(port_id: int, side: String, game) -> int:
	var score: int = 0
	for destination in adjacent_ports(port_id):
		var owner: String = game.ports[destination]["owner"]
		if owner == "neutral":
			score += 1
		elif game.diplomacy.relation(side, owner) == "war":
			score += 2
	return score
