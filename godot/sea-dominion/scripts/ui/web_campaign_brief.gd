extends RefCounted
const DATA = preload("res://data/web_campaign_brief.json")

static func edition(year: int) -> Dictionary:
	return DATA.data["years"].get(str(year), {})

static func country(key: String, year: int, month: int = 0) -> Dictionary:
	if year == 1939 and month >= 9 and key in ["th","es"]:
		return edition(1940).get("countries", {}).get(key, {})
	return edition(year).get("countries", {}).get(key, {})

static func name_for(key: String, year: int, fallback: String, month: int = 0) -> String:
	return str(country(key,year,month).get("title",fallback))

static func flag(key: String, year: int, month: int = 0) -> Texture2D:
	var file: String = country(key,year,month).get("flag","")
	return load("res://assets/ensign/" + file) as Texture2D if not file.is_empty() else null
