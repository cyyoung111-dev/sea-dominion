extends RefCounted

const DATA = preload("res://data/strategic_nations.json")

static func nations() -> Dictionary:
	return DATA.data["nations"]

static func validate() -> bool:
	if nations().size() != 7:
		return false
	for nation in nations().values():
		if nation["ports"].is_empty() or nation["ships"].is_empty() or nation["people"].is_empty():
			return false
		for port in nation["ports"]:
			if port.size() != 4 or absf(float(port[1])) > 180 or absf(float(port[2])) > 90:
				return false
	return true
