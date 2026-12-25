extends RefCounted

const WORLD = preload("res://data/world_registry.json")
const Scenario = preload("res://scripts/core/scenario_state.gd")

# Display only: ownership and diplomatic relations come from the actual scenario.
# A previously held port is not a mandatory target unless the existing victory mode makes it one.
static func groups(game, references: Array) -> Dictionary:
	var result := {"own":[],"enemy":[],"recapture":[],"other":[]}
	var visited: Dictionary = {}
	var baseline: Array = WORLD.data["ports"].duplicate(true)
	game.scenario.owners(baseline,Scenario.YEARS[0])
	var home: int = int(game.goal["home"])
	var world_goal: bool = str(game.goal["mode"]) == "world"
	var named: Dictionary = {}
	for ref in references:
		named[str(ref[0])] = true
	for p in game.ports:
		var id: int = int(p["id"])
		var owner: String = str(p["owner"])
		if owner != game.side and owner != "neutral" and not owner.is_empty() and baseline[id]["owner"] == game.side:
			var war: bool = game.diplomacy.relation(game.side,owner) == "war"
			if war or id == home or world_goal:
				result["recapture"].append({"port":p,"required":id == home or world_goal})
				visited[id] = true
	for entry in [game.ports[home]] + game.ports:
		var p: Dictionary = entry
		var id: int = int(p["id"])
		if visited.has(id):
			continue
		var owner: String = str(p["owner"])
		var referenced: bool = named.has(str(p["name"]))
		var war: bool = game.diplomacy.relation(game.side,owner) == "war"
		var in_goal_region: bool = int(p["region"]) == int(game.goal["region"])
		var key := ""
		if owner == game.side and (id == home or referenced or (in_goal_region and result["own"].size() < 2)):
			key = "own"
		elif war and (referenced or (in_goal_region and result["enemy"].size() < 2)):
			key = "enemy"
		elif referenced:
			key = "other"
		if not key.is_empty():
			result[key].append({"port":p,"required":key=="own" and (id==home or world_goal)})
			visited[id] = true
	return result
