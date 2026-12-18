extends RefCounted
const PORTS = preload("res://data/historic_opening_ports.json")
const PROFILES = preload("res://data/historic_opening_profiles.json")

static func profile(game) -> Dictionary:
	if game.alternate_history or game.turn!=1:
		return {}
	var code: Array = game.current_date()
	return PROFILES.data.get("%04d%02d:%s" % [code[0],code[1],game.side],{})

# New campaigns only. Save restoration must keep its stored resources and targets.
static func apply_resources(game) -> Dictionary:
	var data := profile(game)
	_enable_opening_balance(game)
	if not data.is_empty():
		_set_resources(game,data)
		_refresh_objectives(game)
	return data

static func _set_resources(game, data: Dictionary) -> void:
	game.economy.gold = int(data["gold"])
	for resource: String in game.economy.resources:
		game.economy.resources[resource] = int(data[resource])

static func _refresh_objectives(game) -> void:
	game.victory.initialize(game)
	game.outcome = game.victory.evaluate(game)

static func _enable_opening_balance(game) -> void:
	if not game.alternate_history and game.turn==1 and game.current_date()==[1939,9]:
		game.economy.material_storage_balance = true
		for side in game.ai.economies:
			var peer = game.ai.economies[side]
			peer.material_storage_balance = true
			var data: Dictionary = PROFILES.data.get("193909:"+str(side),{})
			if not data.is_empty():
				for key in peer.resources:
					peer.resources[key] = int(data[key])

static func configure(game) -> Dictionary:
	var data := profile(game)
	_enable_opening_balance(game)
	var date: Array = game.current_date()
	var changed := false
	if not game.alternate_history and game.turn == 1:
		changed = adjust_ports(game.ports,int(date[0]),int(date[1]))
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
