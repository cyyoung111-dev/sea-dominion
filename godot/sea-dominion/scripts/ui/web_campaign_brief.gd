extends RefCounted
const DATA = preload("res://data/web_campaign_brief.json")

static func edition(year: int) -> Dictionary:
	return DATA.data["years"].get(str(year), {})

static func country(key: String, year: int) -> Dictionary:
	return edition(year).get("countries", {}).get(key, {})

static func name_for(key: String, year: int, fallback: String) -> String:
	return str(country(key,year).get("title",fallback))

static func flag(key: String, year: int) -> Texture2D:
	var file: String = country(key,year).get("flag","")
	return load("res://assets/ensign/" + file) as Texture2D if not file.is_empty() else null
