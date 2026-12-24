extends RefCounted
const PORTS = preload("res://data/historic_opening_ports.json")
const PROFILES = preload("res://data/historic_opening_profiles.json")
const SCENARIO = preload("res://scripts/core/scenario_state.gd")
const SPECIALIZATIONS = preload("res://data/economic_specializations.json")
const NATIONAL_BALANCE = preload("res://data/national_opening_balance.json")
const START_STOCK := {"steel":90,"food":100,"oil":45,"parts":60}

static func profile(game) -> Dictionary:
	if game.turn != 1 or not storage_balance_eligible(game.side,game.year,game.start_month,game.alternate_history):
		return {}
	return _opening_profile(game.side,game.year,game.start_month,game.ports,game.economy)

static func _opening_profile(side: String, year: int, month: int, ports: Array, economy) -> Dictionary:
	var authored: Dictionary = PROFILES.data.get("%04d%02d:%s" % [year,month,side],{})
	if not authored.is_empty():
		return authored
	# The fallback is a transparent balance model, not a claim about archival inventories.
	var specialty: Array = SPECIALIZATIONS.data.get(side,[])
	var focus: String = str(specialty[2]) if not specialty.is_empty() else ""
	var totals := {"steel":0,"food":0,"oil":0,"parts":0}
	var owned := 0
	for port: Dictionary in ports:
		if port["owner"] != side:
			continue
		owned += 1
		var output: Dictionary = economy.production(port)
		for key: String in totals:
			totals[key] += int(output[key])
	var monthly_baseline := {"steel":18,"food":30,"oil":0,"parts":12}
	var result := {"gold": 270 if year == 1939 else (480 if year == 1944 else 340),"stations":[],"sources":[],"modeled":true,
		"challenge":"개전 시점의 자국 항만 생산·국가 특성으로 산정한 게임 비축입니다. 석유를 포함한 월말 순증감을 보고 첫 달 우선순위를 정하세요."}
	for key: String in totals:
		var influence := clampi(roundi(float(totals[key]-monthly_baseline[key])/3.0),-10,14)
		if key == focus:
			influence += 6
		result[key] = int(START_STOCK[key])+influence
	# Do not change the opening cash cushion for a lightly supported or displaced government.
	if owned > 0:
		result["gold"] = int(result["gold"]) + clampi((owned-5)*2,-8,14)
	return result

# New campaigns only. Save restoration must keep its stored resources and targets.
static func apply_resources(game, opt_in_parts: bool = false) -> Dictionary:
	var data := profile(game)
	_enable_opening_balance(game)
	if game.turn==1:
		game.economy.parts_surplus_balance = opt_in_parts and game.economy.surplus_balance and parts_surplus_eligible(game.ai.difficulty,game.alternate_history)
		game.economy.policy_tradeoffs = opt_in_parts and game.economy.material_storage_balance
	if not data.is_empty():
		_set_resources(game,data)
		_refresh_objectives(game)
	return data

# Abstract strategic balance values, not measured historical production.  The
# map represents ports rather than inland industry, so the national home
# anchors the domestic sector; losing it removes that contribution.
static func sector_rate(side: String, year: int) -> int:
	var caps: Dictionary = {"us":[12,14,16,20,22,24],"su":[12,10,8,7,10,12],"ro":[9,10,10,10,9,5],"ca":[3,4,4,5,5,6],"ar":[3,3,3,4,4,4],"nl":[3,3,2,0,0,0]}
	var row: Array = caps.get(side,[])
	return int(row[SCENARIO.YEARS.find(year)]) if row.size()==6 and year in SCENARIO.YEARS else 0

static func _regular_profile(side: String, year: int, month: int, ports: Array, economy) -> Dictionary:
	var result := _opening_profile(side,year,month,ports,economy).duplicate(true)
	# Bounded game-design offsets, not archival statistics. Previously reviewed
	# profiles keep their exact starting stocks and historical station data.
	var national: Dictionary = NATIONAL_BALANCE.data.get(side,{})
	if bool(result.get("modeled",false)):
		var owned: int = ports.filter(func(p):return p["owner"]==side).size()
		var phase: int = SCENARIO.YEARS.find(year)
		var scale: int = clampi(owned-4,-3,11)
		var pressure: int = clampi(phase-2,-2,3)
		var offsets: Array = national.get("offset",[0,0,0,0,0])
		for i: int in range(4):
			var material: String = ["steel","food","oil","parts"][i]
			var base: int = int(result[material])+int(offsets[i+1])
			if material=="oil":
				base += int(economy.oil_sector_rate)*2+scale-pressure*2
			else:
				base += scale*2+pressure
			result[material] = clampi(base,20 if material!="oil" else 12,180)
		result["gold"] = maxi(100,int(result["gold"])+scale*5+phase*4+int(offsets[0]))
	if not national.is_empty():
		result["national_focus"] = str(national["focus"])
		result["national_priority"] = str(national["priority"])
	return result

static func configure_regular(game, strategy_v2:bool=false) -> Dictionary:
	if game.turn!=1 or not storage_balance_eligible(game.side,game.year,game.start_month,game.alternate_history):
		return apply_resources(game,true)
	adjust_ports(game.ports,game.year,game.start_month)
	game.economy.strategy_balance_v2=strategy_v2
	game.economy.oil_sector_rate = sector_rate(game.side,game.year)
	_enable_opening_balance(game)
	game.economy.parts_surplus_balance = game.economy.surplus_balance and parts_surplus_eligible(game.ai.difficulty,game.alternate_history)
	game.economy.policy_tradeoffs = game.economy.material_storage_balance
	for peer: String in game.ai.economies:
		var e = game.ai.economies[peer]
		e.oil_sector_rate = sector_rate(peer,game.year)
		var peer_profile := _regular_profile(peer,game.year,game.start_month,game.ports,e)
		e.gold = int(peer_profile["gold"])
		for material: String in e.resources:e.resources[material] = int(peer_profile[material])
		# Independent trade offer pool, rather than guaranteed monthly imports.
		game.trade.foreign[peer]["oil"] = clampi(25+e.oil_sector_rate*3,25,100)
	var data := _regular_profile(game.side,game.year,game.start_month,game.ports,game.economy)
	_set_resources(game,data)
	for plan: Dictionary in data["stations"]:_place_garrison(game,plan)
	_refresh_objectives(game)
	return data

static func _set_resources(game, data: Dictionary) -> void:
	game.economy.gold = int(data["gold"])
	for resource: String in game.economy.resources:
		game.economy.resources[resource] = int(data[resource])

static func _refresh_objectives(game) -> void:
	game.victory.initialize(game)
	game.outcome = game.victory.evaluate(game)

# The marked setting is retained only for these new historical openings.
static func storage_balance_eligible(side: String, year: int, month: int, alternate: bool) -> bool:
	if alternate:
		return false
	return SPECIALIZATIONS.data.has(side) and year in [1939,1940,1941,1942,1943,1944] and month == SCENARIO.new().month(year)

static func parts_surplus_eligible(difficulty: String, alternate: bool) -> bool:
	return not alternate and difficulty in ["normal","hard","expert"]

static func port_overhead_eligible(side: String, year: int, month: int, alternate: bool) -> bool:
	return not alternate and side in ["uk","jp","us"] and ((year == 1939 and month == 9) or (year == 1941 and month == 12) or (year == 1942 and month == 8 and side in ["jp","us"]))

static func _enable_opening_balance(game) -> void:
	if game.turn == 1 and storage_balance_eligible(game.side,game.year,game.start_month,game.alternate_history):
		game.economy.material_storage_balance = true
		game.economy.surplus_balance = true
		game.economy.port_overhead_balance = port_overhead_eligible(game.side,game.year,game.start_month,game.alternate_history)
		for side in game.ai.economies:
			var peer = game.ai.economies[side]
			peer.material_storage_balance = true
			peer.surplus_balance = true
			peer.port_overhead_balance = game.economy.port_overhead_balance and port_overhead_eligible(str(side),game.year,game.start_month,game.alternate_history)
			var existing: Dictionary = PROFILES.data.get("193909:"+str(side),{}) if game.year == 1939 else {}
			if not existing.is_empty():
				for key: String in peer.resources:
					peer.resources[key] = int(existing[key])

static func configure(game) -> Dictionary:
	var date: Array = game.current_date()
	var changed := false
	if not game.alternate_history and game.turn == 1:
		changed = adjust_ports(game.ports,int(date[0]),int(date[1]))
	var data := profile(game)
	_enable_opening_balance(game)
	if data.is_empty():
		if changed:
			_refresh_objectives(game)
		return {}
	_set_resources(game,data)
	for plan: Dictionary in data["stations"]:
		_place_garrison(game,plan)
	# Rebind objectives to the actual opening resources, including economy goals.
	_refresh_objectives(game)
	return data

static func _place_garrison(game, plan: Dictionary) -> void:
	var id := -1
	for port: Dictionary in game.ports:
		if port["name"]==plan["port"] and port["owner"]==game.side:
			id=int(port["id"])
			break
	if id<0 or game.naval._owned_opening_routes(id,game.side,game.ports)<1:
		return
	var fleets: Array = game.naval.fleets.filter(func(f): return f["side"]==game.side)
	if fleets.is_empty() or fleets.any(func(f): return int(f["port"])==id):
		return
	if plan["kind"]=="reserve_move" and fleets.size()>=3 and int(fleets.back()["port"])!=int(game.goal["home"]):
		fleets.back()["port"]=id
	elif plan["kind"]=="detach" and fleets[0]["ships"].size()>=2:
		var key: String = fleets[0]["ships"].pop_back()
		game.naval.fleets.append({"id":game.naval.next_id,"side":game.side,"port":id,"supply":90,"used":0,"ships":[key]})
		game.naval.next_id+=1


static func adjust_ports(ports: Array, year: int, month: int) -> bool:
	var key := "%04d%02d" % [year,month]
	var changed := false
	for row: Dictionary in PORTS.data.get(key,[]):
		for port: Dictionary in ports:
			if port["name"]!=row["name"] or port["owner"]!=row["owner"]:
				continue
			for level: String in row["levels"]:
				port[level] = int(row["levels"][level])
			port["historical_development_note"] = row["note"]
			port["historical_development_source"] = row["source"]
			changed = true
			break
	return changed
