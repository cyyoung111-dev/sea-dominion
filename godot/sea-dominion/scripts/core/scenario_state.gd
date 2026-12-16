extends RefCounted
const YEARS = [1939, 1940, 1941, 1942, 1943, 1944]
const OWNER_INDEX = [0, 0, 1, 2, 2, 3]
const HISTORY = {3:["jp","jp"],4:["us","jp"],8:["us","jp"],11:["jp","jp"],13:["uk","jp","us"],14:["au","jp"],45:["uk","jp"],46:["nl","jp"],57:["nl","jp"]}
const ALLIED = ["us","uk","fr","nl","au","ca","pl","su"]
const AXIS = ["jp","de","it"]
func month(year: int) -> int:
	return 7 if year in [1940,1942] else 1
func owners(ports: Array, year: int) -> void:
	var index: int = OWNER_INDEX[YEARS.find(year)]
	for port in ports:
		if port.has("owners"):
			port["owner"] = port["owners"][index]
	if year == 1939:
		ports[15]["owner"] = "neutral"
	if year == 1941:
		ports[15]["owner"] = "neutral"
	if year == 1944:
		for id in [3,4,12,13,15]:
			ports[id]["owner"] = "us"
		ports[40]["owner"] = "uk"
	for id in HISTORY:
		var values: Array = HISTORY[id]
		ports[id]["owner"] = values[0] if year < 1942 else (values[2] if year >= 1944 and values.size() > 2 else values[1])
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
			if year < 1941 and ("su" in [a,b] or ("us" in [a,b] and (a in AXIS or b in AXIS)) or ("jp" in [a,b] and (a in ALLIED or b in ALLIED))):
				value = "peace"
			if year >= 1941 and "su" in [a,b] and "jp" in [a,b]:
				value = "peace"
			diplomacy.change(a,b,value)
