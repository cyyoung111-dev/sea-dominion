extends RefCounted
const LEVELS = preload("res://data/ai_difficulty.json")
const WORLD = preload("res://data/world_registry.json")
const ECONOMY = preload("res://scripts/economy/economy_state.gd")
var economies: Dictionary = {}
var difficulty: String = "normal"
var last_actions: Array = []

func initialize(nations: Array, player: String, ports: Array) -> void:
	economies.clear()
	last_actions.clear()
	for side in nations:
		if side == player:
			continue
		var economy = ECONOMY.new()
		economy.nation = side
		economies[side] = economy

func advance(game) -> void:
	last_actions.clear()
	var policy: Dictionary = LEVELS.data.get(difficulty, LEVELS.data["normal"])
	for side in economies:
		var economy = economies[side]
		economy.settle(game.ports, side, game.naval.lengths(side), 0.8 if int(game.government.cabinet.get(side, 0)) > game.turn else 1.0)
		var acted: int = 0
		for fleet in game.naval.fleets:
			if fleet["side"] != side or acted >= int(policy["actorCap"]):
				continue
			if fleet["supply"] < 50 and game.naval.resupply(fleet["id"], side, game.ports, economy):
				acted += 1
				last_actions.append({"side": side, "action": "resupply", "fleet": fleet["id"]})
				continue
			var own_strength: float = game.combat.strength(fleet, game.naval.ships)
			if own_strength <= 0:
				continue
			var candidates: Array = []
			for enemy in game.naval.fleets:
				if game.diplomacy.relation(side, enemy["side"]) != "war":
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
			var neighbors: Array = adjacent_ports(int(fleet["port"]))
			for destination in neighbors:
				var owner: String = game.ports[destination]["owner"]
				if owner != "neutral" and game.diplomacy.relation(side, owner) != "war":
					continue
				if game.combat.capture(fleet["id"], destination, side, game.turn, game.ports, game.naval, game.diplomacy, economy):
					acted += 1
					last_actions.append({"side": side, "action": "capture", "port": destination})
					break
			if fleet["used"] == game.turn or acted >= int(policy["actorCap"]):
				continue
			var current_score: int = frontier_score(int(fleet["port"]), side, game)
			var best_port: int = -1
			var best_score: int = current_score
			for destination in neighbors:
				if game.ports[destination]["owner"] != side:
					continue
				var score: int = frontier_score(destination, side, game)
				if score > best_score:
					best_score = score
					best_port = destination
			if best_port >= 0 and game.naval.move(fleet["id"], best_port, side, game.turn, game.ports, game.diplomacy, economy):
				acted += 1
				last_actions.append({"side": side, "action": "move", "port": best_port})

func adjacent_ports(origin: int) -> Array:
	var result: Array = []
	for edge in WORLD.data["edges"]:
		if int(edge[0]) == origin:
			result.append(int(edge[1]))
		elif int(edge[1]) == origin:
			result.append(int(edge[0]))
	return result

func frontier_score(port_id: int, side: String, game) -> int:
	var score: int = 0
	for destination in adjacent_ports(port_id):
		var owner: String = game.ports[destination]["owner"]
		if owner == "neutral":
			score += 1
		elif game.diplomacy.relation(side, owner) == "war":
			score += 2
	return score
