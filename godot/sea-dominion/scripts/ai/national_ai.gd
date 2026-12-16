extends RefCounted
const LEVELS = preload("res://data/ai_difficulty.json")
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
		economy.settle(game.ports, side, game.naval.lengths(side))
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
