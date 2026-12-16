extends RefCounted
const DATA = preload("res://data/naval_roster.json")
static func validate() -> bool:
	if DATA.data["country"].size() != 27:
		return false
	for ship in DATA.data["ships"].values():
		if int(ship["len"]) <= 0 or int(ship["cost"]) <= 0:
			return false
	for person in DATA.data["people"]:
		if int(person["command"]) < 35 or int(person["command"]) > 99:
			return false
	return true
