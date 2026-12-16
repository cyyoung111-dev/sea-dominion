extends RefCounted
const DATA = preload("res://data/world_registry.json")
static func ports() -> Array:
	return DATA.data["ports"]
static func validate() -> bool:
	if ports().size() != 202 or DATA.data["nations"].size() != 28:
		return false
	for i in range(ports().size()):
		if int(ports()[i]["id"]) != i or ports()[i]["geo"].size() != 2:
			return false
	for edge in DATA.data["edges"]:
		for endpoint in edge:
			if int(endpoint) < 0 or int(endpoint) >= 202:
				return false
	return true
