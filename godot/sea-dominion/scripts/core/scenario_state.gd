extends RefCounted
const ANCHORS = preload("res://data/web_scenario_anchors.json")
const RECOMMENDED = preload("res://data/recommended_campaign_participants.json")
const WORLD = preload("res://data/world_registry.json")
const YEARS = [1939, 1940, 1941, 1942, 1943, 1944]
const TIMELINE = preload("res://data/campaign_timeline.json")
const OWNER_INDEX = [0, 0, 1, 2, 2, 3]
# Port anchors and July corrections ported from scenario-briefing-v09075.js.
# Non-anchor ports retain the game's baseline rather than inventing historical records.
const JANUARY = {
	"웨이크섬":["us","us","jp","jp"], "사이판":["jp","jp","jp","jp"],
	"콰잘레인":["jp","jp","jp","jp"], "마닐라":["us","us","jp","jp"],
	"싱가포르":["uk","uk","jp","jp"], "바타비아":["nl","nl","jp","jp"],
	"수라바야":["nl","nl","jp","jp"], "암본":["nl","nl","jp","jp"],
	"발릭파판":["nl","nl","jp","jp"], "라바울":["au","au","jp","jp"],
	"마킨":["uk","uk","jp","us"], "타라와":["uk","uk","jp","us"],
	"과달카날":["uk","uk","us","us"], "트리폴리":["it","it","it","uk"],
	"트론헤임":["no","de","de","de"]
}
const JULY = {
	1940: {"브레스트":"de","트론헤임":"de","베르겐":"de","웨이크섬":"us","마닐라":"us","싱가포르":"uk","라바울":"au","사이판":"jp","콰잘레인":"jp"},
	1942: {"브레스트":"de","트론헤임":"de","웨이크섬":"jp","마닐라":"jp","싱가포르":"jp","라바울":"jp","과달카날":"jp","바타비아":"jp","수라바야":"jp","암본":"jp","발릭파판":"jp","사이판":"jp","콰잘레인":"jp"}
}
const TITLES = {1939:"유럽 전쟁 발발",1940:"이탈리아 참전과 지중해 전선",1941:"태평양 전쟁 개전",1942:"미드웨이 이후, 과달카날 반격",1943:"대서양 호송전의 분기점",1944:"레이테만과 필리핀 탈환"}
static func recommended_participants(side:String,year:int) -> Array:
	return RECOMMENDED.data.get(str(year),{}).get(side,[]).duplicate()

static func period(year: int) -> Dictionary:
	return TIMELINE.data[str(year)]

# Political/legal history is distinct from a playable naval foothold. These
# are start-date facts, not dynamically inferred from a later battle.
static func political_status(side: String, year: int) -> Dictionary:
	return period(year).get("political",{}).get(side,{}).duplicate(true)

static func historical_base_note(port: Dictionary, year: int) -> String:
	var historical: String = str(port.get("historical_control",""))
	return "시작 시점 실제 역사: " + historical + " · 게임상 가상 운영 거점(실제 통치권 아님)" if not historical.is_empty() else ""

func month(year: int) -> int:
	return int(period(year)["month"])

static func legacy_month(year: int) -> int:
	return 7 if year in [1940,1942] else 1

func owners(ports: Array, year: int, legacy: bool = false) -> void:
	var index: int = OWNER_INDEX[YEARS.find(year)]
	var homes: Array = WORLD.data["homes"].values()
	var verified: Dictionary = ANCHORS.data[str(year)]["owners"]
	for port in ports:
		if port.has("owners"):
			port["owner"] = port["owners"][index]
		var name: String = port["name"]
		# Explicitly mark occupied/exiled playable bases rather than presenting
		# an abstract starting base as territorial sovereignty. Keep a second
		# commandable foothold only where recorded for the playable country.
		if not legacy:
			var original: String=str(port["owner"])
			var political:=political_status(original,year)
			if name in political.get("game_bases",[]) and not str(political.get("historical_control","")).is_empty():
				port["historical_control"]=political["historical_control"]
				continue
		if int(port["id"]) in homes:
			continue
		if JANUARY.has(name):
			port["owner"] = JANUARY[name][index]
		if JULY.get(year,{}).has(name):
			port["owner"] = JULY[year][name]
		if verified.has(name):
			port["owner"] = verified[name]
		if not legacy and period(year)["owners"].has(name):
			port["owner"] = period(year)["owners"][name]

func relations(diplomacy, nations: Array, year: int, legacy: bool = false) -> void:
	var source: Dictionary = ANCHORS.data[str(year)]["rel"]
	for pair in source:
		var sides := str(pair).split("|")
		if sides[0] in nations and sides[1] in nations:
			diplomacy.change(sides[0],sides[1],source[pair])
	if not legacy:
		var opening := period(year)
		for state in ["war","ally","peace","truce"]:
			for sides in opening.get(state,[]):
				diplomacy.change(sides[0],sides[1],state)

static func opening_relation(a: String, b: String, year: int, legacy: bool = false) -> String:
	if a==b:
		return "ally"
	if not legacy:
		for state: String in ["war","ally","peace","truce"]:
			for sides: Array in period(year).get(state,[]):
				if (sides[0]==a and sides[1]==b) or (sides[0]==b and sides[1]==a):
					return state
	var pairs: Dictionary = ANCHORS.data.get(str(year),{}).get("rel",{})
	return str(pairs.get(a+"|"+b,pairs.get(b+"|"+a,"peace")))
