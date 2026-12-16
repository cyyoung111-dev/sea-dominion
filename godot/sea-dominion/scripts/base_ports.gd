extends RefCounted

const DATA = preload("res://data/base_ports.json")

static func ports() -> Array:
	return DATA.data["ports"]

static func neighbors(port_id: int) -> Array:
	var result: Array = []
	for edge in DATA.data["edges"]:
		if int(edge[0]) == port_id:
			result.append(int(edge[1]))
		elif int(edge[1]) == port_id:
			result.append(int(edge[0]))
	return result

static func validate() -> bool:
	if ports().size() != 68:
		return false
	for i in range(ports().size()):
		if int(ports()[i]["id"]) != i or neighbors(i).is_empty():
			return false
	for side in DATA.data["homes"]:
		if ports()[int(DATA.data["homes"][side])]["owner"] != side:
			return false
	return true
