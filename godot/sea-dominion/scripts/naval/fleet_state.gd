extends RefCounted
const Hull = preload("res://scripts/naval/hull_identity.gd")
const ROSTER = preload("res://data/naval_roster.json")
const WORLD = preload("res://data/world_registry.json")
var fleets: Array = []
var ships: Dictionary = {}
var next_id: int = 1

# Verified fixes for the new opening dates. The rest of the roster uses year-level availability.
# Bismarck: https://www.rmg.co.uk/collections/objects/rmgc-object-66120
# Scharnhorst: https://www.iwm.org.uk/file-download/download/public/2703
const NOT_AT_OPENING = {1940:["deBismarck"],1941:["deBismarck"],1942:["deBismarck"],1944:["deScharnhorst"]}

func initialize(nations: Array, year: int, player: String, ports: Array, legacy: bool = false) -> void:
	fleets.clear()
	construction.clear()
	ships.clear()
	next_id = 1
	for nation in nations:
		var light: Array = []
		var medium: Array = []
		var big: Array = []
		var support: Array = []
		for key in ROSTER.data["ships"]:
			var spec: Dictionary = ROSTER.data["ships"][key]
			var dates: Array = ROSTER.data["ship_dates"].get(key, [1939, 9999])
			if spec["side"] != nation or year < int(dates[0]) or year > int(dates[1]) or (not legacy and key in NOT_AT_OPENING.get(year,[])):
				continue
			if spec["abbr"] == "AO":
				support.append(key)
			elif int(spec["len"]) == 2:
				light.append(key)
			elif int(spec["len"]) == 3:
				medium.append(key)
			elif int(spec["len"]) >= 4:
				big.append(key)
		var home: int = int(WORLD.data["homes"][nation])
		if nation == player:
			var front: int = int(WORLD.data["fronts"][nation])
			if ports[front]["owner"] != nation:
				front = home
			if legacy:
				_add_starting_fleet(nation, front, [_take([light]), _take([medium,light]), _take([light])])
				_add_starting_fleet(nation, home, [_take([big,medium,light]), _take([light]), _take([support,light])])
			else:
				_seed_player_formation(nation,year,home,front,ports,light,medium,big,support)
		else:
			for port in ports:
				if port["owner"] != nation:
					continue
				var keys: Array = [_take([light])]
				if int(port["size"]) >= 2:
					keys.append(_take([medium]))
				if int(port["size"]) >= 3:
					keys.append(_take([big]))
				_add_starting_fleet(nation, int(port["id"]), keys)

# Candidate for playtesting. Strategic group counts, not a claim of literal
# historical order of battle. Always choose from the filtered in-service roster.
func _seed_player_formation(nation: String, year: int, home: int, front: int, ports: Array, light: Array, medium: Array, big: Array, support: Array) -> void:
	var detachments: int = 2
	var ship_cap: int = 6
	match nation:
		"us":
			detachments = 2 if year < 1942 else 3
			ship_cap = 6 if year < 1942 else (8 if year < 1944 else 9)
		"jp":
			detachments = 3 if year >= 1941 and year <= 1943 else 2
			ship_cap = 8 if detachments == 3 else 6
		"uk":
			detachments = 2 if year == 1939 else 3
			ship_cap = 6 if year == 1939 else 8
		"de":
			ship_cap = 6
		"fi","dk","th","nz":
			detachments = 1 if year < 1941 else 2
			ship_cap = 3 if detachments == 1 else 4
		"no","pl","gr","ro","pt","za":
			ship_cap = 4
		"br","ar","cl","tr","es","se":
			ship_cap = 5
	var forward := [_take([light]),_take([medium,light]),_take([light])]
	var home_group := [_take([big,medium,light]),_take([light]),_take([support,light])]
	if detachments == 1:
		var one: Array = []
		# Keep the player’s only fleet on a commandable owned route.
		var entry := front
		for port in [front,home]:
			if _owned_opening_routes(port,nation,ports) > _owned_opening_routes(entry,nation,ports):
				entry = port
		for ship in [home_group[0],forward[1],forward[0],home_group[1],forward[2],home_group[2]]:
			if not str(ship).is_empty() and one.size()<ship_cap:
				one.append(ship)
		_add_starting_fleet(nation,entry,one)
		return
	# Preserve the base game’s two key formations for major powers. An added
	# group uses the remaining in-service roster instead of weakening either.
	var count: int = forward.filter(func(k):return not k.is_empty()).size()+home_group.filter(func(k):return not k.is_empty()).size()
	if count > ship_cap:
		for slot in [home_group,forward]:
			for k in [2,1]:
				if count <= ship_cap:
					break
				if not str(slot[k]).is_empty():
					slot[k] = ""
					count -= 1
	_add_starting_fleet(nation,front,forward)
	_add_starting_fleet(nation,home,home_group)
	if detachments < 3 or count >= ship_cap:
		return
	var reserve: Array = []
	for port in ports:
		var id: int = int(port["id"])
		if port["owner"] == nation and id not in [home,front] and _owned_opening_routes(id,nation,ports)>0:
			reserve.append(id)
	reserve.sort_custom(func(a:int,b:int):
		if int(ports[a]["size"])!=int(ports[b]["size"]):
			return int(ports[a]["size"])>int(ports[b]["size"])
		return a<b)
	if reserve.size() == 0:
		return
	var keys: Array = []
	for slot in range(mini(3,ship_cap-count)):
		var key := _take([medium,light,big]) if slot == 0 else _take([light,medium,support,big])
		if not key.is_empty():
			keys.append(key)
	_add_starting_fleet(nation,int(reserve[0]),keys)

func _owned_opening_routes(origin: int,nation: String,ports: Array) -> int:
	var result: int = 0
	for edge in WORLD.data["edges"]:
		var a: int = int(edge[0])
		var b: int = int(edge[1])
		if a==origin and ports[b]["owner"]==nation or b==origin and ports[a]["owner"]==nation:
			result+=1
	return result

func _take(groups: Array) -> String:
	for group in groups:
		if not group.is_empty():
			return str(group.pop_front())
	return ""

func _add_starting_fleet(nation: String, port_id: int, keys: Array) -> void:
	var fleet: Dictionary = {"id": next_id, "side": nation, "port": port_id, "supply": 100, "used": 0, "ships": []}
	for key in keys:
		if key.is_empty() or ships.has(key):
			continue
		var hp: int = int(Hull.spec(key)["len"]) * 100
		ships[key] = {"side": nation, "hp": hp, "max_hp": hp, "xp": 20, "morale": 75, "fatigue": 0, "trained": -1}
		fleet["ships"].append(key)
	if not fleet["ships"].is_empty():
		fleets.append(fleet)
		next_id += 1

func lengths(side: String) -> Array:
	var result: Array = []
	for key in ships:
		if ships[key]["side"] == side and ships[key]["hp"] > 0:
			result.append(Hull.spec(key)["len"])
	return result

func find_fleet(id: int) -> Dictionary:
	for fleet in fleets:
		if fleet["id"] == id:
			return fleet
	return {}

const MOVE_OIL := 2
const MOVE_SUPPLY := 10
const MOVE_FATIGUE := 15

func move_blocker(id: int, destination: int, side: String, turn: int, ports: Array, diplomacy, economy) -> String:
	var fleet := find_fleet(id)
	if fleet.is_empty() or fleet["side"] != side or crew_summary(fleet)["count"] == 0:
		return "fleet"
	if destination < 0 or destination >= ports.size():
		return "port"
	if fleet["used"] == turn:
		return "used"
	if fleet["supply"] < MOVE_SUPPLY:
		return "supply"
	var origin: int = fleet["port"]
	var adjacent := false
	for edge in WORLD.data["edges"]:
		if (int(edge[0]) == origin and int(edge[1]) == destination) or (int(edge[1]) == origin and int(edge[0]) == destination):
			adjacent = true
			break
	if not adjacent:
		return "range"
	var owner: String = ports[destination]["owner"]
	if owner != side and diplomacy.relation(side, owner) != "ally":
		return "relation"
	if int(economy.resources["oil"]) < MOVE_OIL:
		return "oil"
	return ""

func movement_readiness(fleet: Dictionary) -> Dictionary:
	# Calculate average after saturation for each surviving ship, as crew_activity does.
	var totals := crew_summary(fleet)
	var tired := 0
	for key in fleet.get("ships",[]):
		var ship: Dictionary = ships[key]
		if int(ship["hp"]) > 0:
			tired += clampi(int(ship.get("fatigue",0)) + MOVE_FATIGUE,0,100)
	return {"supply":int(fleet["supply"])-MOVE_SUPPLY,"morale":totals["morale"],
		"fatigue_before":totals["fatigue"],"fatigue_after":roundi(float(tired)/maxi(1,totals["count"]))}

func move(id: int, destination: int, side: String, turn: int, ports: Array, diplomacy, economy) -> bool:
	if not move_blocker(id,destination,side,turn,ports,diplomacy,economy).is_empty():
		return false
	var fleet := find_fleet(id)
	if not economy.consume("oil", MOVE_OIL):
		return false
	fleet["port"] = destination
	fleet["supply"] -= MOVE_SUPPLY
	fleet["used"] = turn
	crew_activity(fleet, MOVE_FATIGUE, 0)
	return true

func resupply_blocker(id: int, side: String, ports: Array, economy) -> String:
	var fleet := find_fleet(id)
	if fleet.is_empty() or fleet["side"] != side:
		return "fleet"
	if ports[fleet["port"]]["owner"] != side:
		return "supply_ownership"
	if int(fleet["supply"]) >= 100:
		return "supply_full"
	return "parts" if int(economy.resources["parts"]) < 2 else ""

func resupply(id: int, side: String, ports: Array, economy, bonus: int = 0) -> bool:
	if not resupply_blocker(id,side,ports,economy).is_empty():
		return false
	var fleet := find_fleet(id)
	if not economy.consume("parts", 2):
		return false
	fleet["supply"] = mini(100, int(fleet["supply"]) + 30 + clampi(bonus,0,8))
	return true

var construction: Array = []

func construction_cost(key: String) -> Dictionary:
	var spec: Dictionary = ROSTER.data["ships"].get(key,{})
	if spec.is_empty():
		return {}
	return {"cash":int(spec["cost"]),"steel":int(spec["len"])*5}

func order_ship(key: String, side: String, port_id: int, year: int, turn: int, ports: Array, economy) -> bool:
	if not ROSTER.data["ships"].has(key) or ships.has(key) or port_id < 0 or port_id >= ports.size():
		return false
	var spec: Dictionary = ROSTER.data["ships"][key]
	var dates: Array = ROSTER.data["ship_dates"].get(key, [1939, 9999])
	if spec["side"] != side or year < int(dates[0]) or year > int(dates[1]) or ports[port_id]["owner"] != side or int(ports[port_id]["industry"]) < int(spec["req"]):
		return false
	for order in construction:
		if order["key"] == key:
			return false
	var price := construction_cost(key)
	var cost: int = price["cash"]
	var steel: int = price["steel"]
	if economy.gold < cost or int(economy.resources["steel"]) < steel:
		return false
	economy.gold -= cost
	economy.consume("steel", steel)
	construction.append({"key": key, "side": side, "port": port_id, "ready": turn + int(spec["len"])})
	return true

func repeat_identity(design: String) -> String:
	if not ROSTER.data["ships"].has(design) or not ships.has(design):
		return ""
	for order: Dictionary in construction:
		if order["key"]!=design and Hull.family(order["key"])==design:
			return ""
	for n in range(1,4):
		var id := "%s|replica|%d" % [design,n]
		if not ships.has(id):
			return id
	return ""

func order_repeat(id: String, side: String, port: int, year: int, turn: int, ports: Array, economy) -> bool:
	var design := Hull.family(id)
	if id.is_empty() or id==design or repeat_identity(design)!=id or port<0 or port>=ports.size():
		return false
	var spec := Hull.spec(id)
	var dates: Array = ROSTER.data["ship_dates"].get(design,[1939,9999])
	if spec["side"]!=side or year<int(dates[0]) or year>int(dates[1]) or ports[port]["owner"]!=side or int(ports[port]["industry"])<int(spec["req"]):
		return false
	var price := construction_cost(design)
	if economy.gold<int(price["cash"]) or not economy.consume("steel",price["steel"]):
		return false
	economy.gold -= int(price["cash"])
	construction.append({"key":id,"side":side,"port":port,"ready":turn+int(spec["len"])})
	return true

func finish_orders(turn: int, ports: Array) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for i in range(construction.size() - 1, -1, -1):
		var order: Dictionary = construction[i]
		if ports[order["port"]]["owner"] != order["side"]:
			events.push_front({"key":order["key"],"side":order["side"],"port":order["port"],"state":"lost_yard"})
			construction.remove_at(i)
			continue
		if turn < order["ready"]:
			continue
		var key: String = order["key"]
		var hp: int = int(Hull.spec(key)["len"]) * 100
		ships[key] = {"side": order["side"], "hp": hp, "max_hp": hp, "xp": 20, "morale": 75, "fatigue": 0, "trained": -1}
		fleets.append({"id": next_id, "side": order["side"], "port": order["port"], "supply": 100, "used": 0, "ships": [key]})
		next_id += 1
		events.push_front({"key":key,"side":order["side"],"port":order["port"],"state":"delivered"})
		construction.remove_at(i)
	return events

func repair(id: int, key: String, side: String, ports: Array, economy) -> bool:
	var fleet := find_fleet(id)
	if fleet.is_empty() or fleet["side"] != side or not fleet["ships"].has(key) or ports[fleet["port"]]["owner"] != side:
		return false
	var ship: Dictionary = ships[key]
	if ship["hp"] <= 0 or ship["hp"] >= ship["max_hp"] or economy.gold < 10 or int(economy.resources["parts"]) < 2:
		return false
	economy.gold -= 10
	economy.consume("parts", 2)
	ship["hp"] = mini(int(ship["max_hp"]), int(ship["hp"]) + 50)
	return true

func transfer_ship(from_id: int, to_id: int, key: String, side: String) -> bool:
	var source := find_fleet(from_id)
	var target := find_fleet(to_id)
	if from_id == to_id or source.is_empty() or target.is_empty() or source["side"] != side or target["side"] != side or source["port"] != target["port"] or not source["ships"].has(key) or target["ships"].has(key) or source["ships"].size() <= 1 or target["ships"].size() >= 12:
		return false
	source["ships"].erase(key)
	target["ships"].append(key)
	target["supply"] = mini(int(source["supply"]), int(target["supply"]))
	target["used"] = maxi(int(source["used"]), int(target["used"]))
	return true

func split_fleet(id: int, key: String, side: String) -> bool:
	var fleet := find_fleet(id)
	if fleet.is_empty() or fleet["side"] != side or not fleet["ships"].has(key) or fleet["ships"].size() <= 1 or int(ships[key]["hp"]) <= 0:
		return false
	fleet["ships"].erase(key)
	fleets.append({"id": next_id, "side": side, "port": fleet["port"], "supply": fleet["supply"], "used": fleet["used"], "ships": [key]})
	next_id += 1
	return true

# Fictional crew progression, stored with each ship; legacy saves have defaults.
func crew_activity(fleet: Dictionary, fatigue: int, experience: int) -> void:
	for key in fleet["ships"]:
		var ship: Dictionary = ships[key]
		if int(ship["hp"]) <= 0:
			continue
		ship["fatigue"] = clampi(int(ship.get("fatigue", 0)) + fatigue, 0, 100)
		ship["xp"] = clampi(int(ship.get("xp", 20)) + experience, 0, 100)

func crew_summary(fleet: Dictionary) -> Dictionary:
	var totals := {"xp": 0, "morale": 0, "fatigue": 0, "count": 0}
	for key in fleet.get("ships", []):
		var ship: Dictionary = ships[key]
		if int(ship["hp"]) <= 0:
			continue
		totals["count"] += 1
		for field in ["xp", "morale", "fatigue"]:
			totals[field] += int(ship.get(field, {"xp":20,"morale":75,"fatigue":0}[field]))
	for field in ["xp", "morale", "fatigue"]:
		totals[field] = roundi(float(totals[field]) / maxi(1, totals["count"]))
	return totals

func crew_command(id: int, kind: String, side: String, turn: int, ports: Array, economy, bonus: int = 0) -> bool:
	var fleet := find_fleet(id)
	if not kind in ["rest","train"] or fleet.is_empty() or fleet["side"] != side or int(fleet["used"]) == turn:
		return false
	var port: Dictionary = ports[int(fleet["port"])]
	if port["owner"] != side or int(port.get("damage",0)) >= 40:
		return false
	var eligible: Array = []
	for key in fleet["ships"]:
		var ship: Dictionary = ships[key]
		if int(ship["hp"]) <= 0 or int(ship.get("trained",-1)) == turn:
			continue
		if kind == "train" and int(ship.get("xp",20)) < 100 or kind == "rest" and (int(ship.get("fatigue",0)) >= 15 or int(ship.get("morale",75)) <= 92):
			eligible.append(key)
	var cost: int = eligible.size() * (10 if kind == "train" else 5)
	if eligible.is_empty() or economy.gold < cost:
		return false
	economy.gold -= cost
	for key in eligible:
		var ship: Dictionary = ships[key]
		ship["trained"] = turn
		if kind == "train":
			ship["xp"] = mini(100,int(ship.get("xp",20))+10+clampi(bonus,0,8))
			ship["fatigue"] = mini(100,int(ship.get("fatigue",0))+10)
		else:
			ship["fatigue"] = maxi(0,int(ship.get("fatigue",0))-35)
			ship["morale"] = mini(100,int(ship.get("morale",75))+8)
	fleet["used"] = turn
	return true

func recover_crews() -> void:
	for ship in ships.values():
		if int(ship["hp"]) > 0:
			ship["fatigue"] = maxi(0,int(ship.get("fatigue",0))-5)

# Optional local campaign balance test: scale Japan's 1941 opening only.
# This is not an historical order of battle.
func add_trial_detachments(side: String, year: int, ports: Array) -> int:
	if side != "jp" or year != 1941:
		return 0
	var occupied: Dictionary = {}
	for fleet: Dictionary in fleets:
		if fleet["side"] == side:
			occupied[int(fleet["port"])] = true
	if occupied.size() < 2:
		return 0
	var added := 0
	for port: Dictionary in ports:
		var id: int = int(port["id"])
		if port["owner"] != side or occupied.has(id) or int(port["size"]) < 2 or _owned_opening_routes(id,side,ports) == 0:
			continue
		var reserve: Array = []
		for key: String in ROSTER.data["ships"]:
			var spec: Dictionary = ROSTER.data["ships"][key]
			var dates: Array = ROSTER.data["ship_dates"].get(key,[1939,9999])
			if spec["side"] == side and int(spec["len"]) == 2 and not ships.has(key) and year >= int(dates[0]) and year <= int(dates[1]):
				reserve.append(key)
				if reserve.size() == 2:
					break
		if reserve.size() < 2:
			break
		_add_starting_fleet(side,id,reserve)
		added += 1
		if added >= 2:
			break
	return added
