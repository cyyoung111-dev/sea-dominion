extends RefCounted
const DATA = preload("res://data/web_campaign_brief.json")
const IDENTITY = preload("res://data/nation_identity.json")
const ENSIGN_SOURCES = preload("res://data/naval_ensign_sources.json")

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

# Country identity is distinct from the dated naval ensign artwork.
static func identity(key: String, year: int, month: int = 0) -> Texture2D:
	var entry: Dictionary = IDENTITY.data.get(key,{})
	if entry.is_empty():
		return flag(key,year,month)
	return load("res://assets/nation_identity/"+str(entry["asset"])) as Texture2D

static func identity_note(key: String) -> String:
	return str(IDENTITY.data.get(key,{}).get("label",""))

static func ensign_info(key: String, year: int, month: int = 0) -> Dictionary:
	var row: Dictionary = ENSIGN_SOURCES.data.get(key,{}).duplicate()
	if country(key,year,month).get("flag_kind","")=="civil-overlap":
		row["note"]="내전 중립 식별 배지 · 실제 군함기가 아닙니다."
		row["asset"]=country(key,year,month).get("flag","")
		row["art_source"]=""
		row["license"]=""
	return row
