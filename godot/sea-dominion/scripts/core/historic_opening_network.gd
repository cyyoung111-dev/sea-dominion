extends RefCounted
const DATA = preload("res://data/historic_opening_network.json")
const TERM := 4
const NationalStaff = preload("res://scripts/core/national_staff.gd")

static func _rule(game) -> Dictionary:
	if game.alternate_history or game.turn!=1:
		return {}
	var date: Array = game.current_date()
	return DATA.data["starts"].get("%04d%02d:%s" % [date[0],date[1],game.side],{})

static func seed(game, strategy) -> Dictionary:
	var rule := _rule(game)
	if rule.is_empty() and (game.alternate_history or game.turn!=1 or not game.side in ["se","dk"]):
		return {}
	var staffed: Array[Dictionary] = []
	var citations: Array = rule.get("sources",[]).duplicate()
	for person: Array in rule.get("staff",[]):
		var seat: String = person[0]
		if seat.begins_with("admiral:"):
			var station := _port(game,seat.get_slice(":",1),game.side)
			seat = ""
			for fleet: Dictionary in game.naval.fleets:
				if fleet["side"] == game.side and int(fleet["port"]) == station:
					seat = "fleet:%d:admiral" % int(fleet["id"])
					break
		var key: String = person[1]
		if seat.is_empty() or not strategy.can_post(game,seat,key):
			continue
		# Defaults are not player orders, and never lock a seat or consume points.
		if seat.begins_with("fleet:"):
			strategy.fleet_staff[seat] = key
		else:
			game.government.appointments[seat] = key
		var record: Dictionary = strategy.person_entry(game,key)
		staffed.append({"seat":seat,"key":key,"name":display_name(key,str(record["name"])),"actual":person[2]})
		if not person[3] in citations:
			citations.append(person[3])
	# Only sourced civilian incumbents; never fill a vacant seat with a fabricated person.
	var office_sources:Array=[]
	if game.side in ["se","dk"]:
		for role:String in ["finance","diplomacy"]:
			if not strategy.posting(game,role).is_empty():continue
			var exact:=NationalStaff.historical(game.side,game.current_date(),role)
			var key:String=exact.get("person","")
			if key.is_empty() or not strategy.can_post(game,role,key):continue
			game.government.appointments[role]=key
			var record:Dictionary=strategy.person_entry(game,key)
			staffed.append({"seat":role,"key":key,"name":record["name"],"actual":exact["office"]})
			if not exact["source"] in office_sources:office_sources.append(exact["source"])
	for item: Array in rule.get("routes",[]):
		var origin := _port(game,item[3],game.side)
		var dest := _port(game,item[4],item[0])
		if game.trade.add_route(game.side,item[0],item[1],item[5],item[2],origin,dest,game.ports,game.diplomacy):
			var route: Dictionary = game.trade.routes.back()
			route["opening_review"] = game.turn+TERM
			route["opening_expired"] = false
	return {"staff":staffed,"sources":citations.map(func(id):return DATA.data["sources"][id])+office_sources,"note":rule.get("note","확인된 재임 기록만 반영하며 미확인 보직은 공석으로 남깁니다.")}

static func display_name(key: String, original: String) -> String:
	return str(DATA.data["display_names"].get(key,original))

static func _port(game, name: String, owner: String) -> int:
	for port: Dictionary in game.ports:
		if port["name"]==name and port["owner"]==owner:
			return int(port["id"])
	return -1

static func eligible(game, route: Dictionary) -> bool:
	var origin: int = int(route["origin"])
	var dest: int = int(route["destination"])
	if origin<0 or dest<0 or origin>=game.ports.size() or dest>=game.ports.size():
		return false
	var partner: String = route["partner"]
	return game.ports[origin]["owner"]==game.side and game.ports[dest]["owner"]==partner and game.diplomacy.relation(game.side,partner) in ["ally","peace","truce"]

static func lapse(game) -> void:
	for route: Dictionary in game.trade.routes:
		if route.has("opening_review") and game.turn>=int(route["opening_review"]):
			route["paused"] = true
			route["opening_expired"] = true

static func toggle_or_renew(game, index: int) -> bool:
	if index<0 or index>=game.trade.routes.size():
		return false
	var route: Dictionary = game.trade.routes[index]
	if route.get("opening_expired",false):
		if not eligible(game,route):
			return false
		route["opening_expired"] = false
		route["opening_review"] = game.turn+TERM
	return game.trade.toggle_route(index)
