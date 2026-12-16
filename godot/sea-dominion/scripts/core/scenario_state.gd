extends RefCounted
const WORLD = preload("res://data/world_registry.json")
const YEARS = [1939, 1940, 1941, 1942, 1943, 1944]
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
const TITLES = {1939:"전운이 감도는 바다",1940:"서유럽의 분기점",1941:"폭풍 전야",1942:"미드웨이 이후",1943:"반격의 물결",1944:"제해권의 전환"}
const ALLIED = ["us","uk","fr","nl","au","ca","pl","su"]
const AXIS = ["jp","de","it"]
func month(year: int) -> int:
	return 7 if year in [1940,1942] else 1
func owners(ports: Array, year: int) -> void:
	var index: int = OWNER_INDEX[YEARS.find(year)]
	var homes: Array = WORLD.data["homes"].values()
	for port in ports:
		if port.has("owners"):
			port["owner"] = port["owners"][index]
		# Playable national home is preserved as in the original web scenario.
		if int(port["id"]) in homes:
			continue
		var name: String = port["name"]
		if JANUARY.has(name):
			port["owner"] = JANUARY[name][index]
		if JULY.get(year,{}).has(name):
			port["owner"] = JULY[year][name]
func relations(diplomacy, nations: Array, year: int) -> void:
	for a in nations:
		for b in nations:
			if a == b:
				continue
			var value: String = "peace"
			if (a in ALLIED and b in ALLIED) or (a in AXIS and b in AXIS):
				value = "ally"
			elif (a in ALLIED and b in AXIS) or (a in AXIS and b in ALLIED):
				value = "war"
			if year < 1942 and ("us" in [a,b] or "jp" in [a,b]) and (a in ALLIED or b in ALLIED):
				value = "peace"
			if year < 1941 and "su" in [a,b]:
				value = "peace"
			if year == 1939 and value == "war":
				value = "peace"
			if "su" in [a,b] and "jp" in [a,b]:
				value = "peace"
			if "cn" in [a,b] and "jp" in [a,b]:
				value = "war"
			diplomacy.change(a,b,value)
