extends RefCounted

const DATA = preload("res://data/historical_expansion.json")

static func historical_ports() -> Array:
	return DATA.data["historical_ports"]

static func expansion_nations() -> Dictionary:
	return DATA.data["expansion_nations"]

static func validate() -> bool:
	var names: Dictionary = {}
	for port in historical_ports():
		if names.has(port["name"]) or port["geo"].size() != 2 or port["owners"].size() != 4 or port["links"].is_empty():
			return false
		names[port["name"]] = true
	for nation in expansion_nations().values():
		if nation["ports"].is_empty() or nation["ships"].is_empty() or nation["people"].is_empty():
			return false
	return not names.is_empty() and not expansion_nations().is_empty()
