extends RefCounted
const ROSTER = preload("res://data/naval_roster.json")

static func family(key: String) -> String:
	if ROSTER.data["ships"].has(key):
		return key
	var parts := key.split("|")
	if parts.size()==3 and parts[1]=="replica" and parts[2] in ["1","2","3"] and ROSTER.data["ships"].has(parts[0]):
		return parts[0]
	return ""

static func spec(key: String) -> Dictionary:
	return ROSTER.data["ships"].get(family(key),{})

static func caption(key: String) -> String:
	var base := family(key)
	var title := str(spec(key).get("name",""))
	return title if base==key or base.is_empty() else "%s 설계 · 가상 %s호" % [title,key.get_slice("|",2)]
