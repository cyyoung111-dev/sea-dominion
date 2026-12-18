extends RefCounted

static func can_review(game) -> bool:
	return not game.side.is_empty() and not game.battle_active and not game.outcome.get("win",false) and not game.outcome.get("defeat",false)

static func _tree(game,origin: int,terminal: int,avoid: int,owned: bool) -> Dictionary:
	var queue: Array[int] = [origin]
	var seen := {origin:-1}
	var cursor := 0
	while cursor<queue.size():
		var current := queue[cursor]
		cursor += 1
		if current==terminal:
			break
		var adjacent: Array = game.ai.adjacent_ports(current).duplicate()
		adjacent.sort()
		for id: int in adjacent:
			var side: String = game.ports[id]["owner"]
			if id!=avoid and not seen.has(id) and (id==terminal or side==game.side or (not owned and game.diplomacy.relation(game.side,side)=="ally")):
				seen[id]=current
				queue.append(id)
	return seen

static func _path(nodes: Dictionary,dest: int) -> Array[int]:
	var result: Array[int] = []
	while nodes.has(dest):
		result.push_front(dest)
		dest=nodes[dest]
	return result

static func routes(game,id: int) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var fleet: Dictionary = game.naval.find_fleet(id)
	if not can_review(game) or fleet.get("side","")!=game.side:
		return rows
	var home: int = game.goal["home"]
	var owner: String = game.ports[home]["owner"]
	if owner==game.side or (owner!="neutral" and game.diplomacy.relation(game.side,owner)!="war"):
		return rows
	var origin: int = fleet["port"]
	for first: int in game.ai.adjacent_ports(origin):
		var first_owner: String = game.ports[first]["owner"]
		if first!=home and first_owner!=game.side and game.diplomacy.relation(game.side,first_owner)!="ally":
			continue
		for owned in [false,true]:
			if owned and (first==home or first_owner!=game.side):
				continue
			var path := _path(_tree(game,first,home,origin,owned),home)
			if path.is_empty() or rows.any(func(row):return row["path"]==path):
				continue
			var reason: String = game.combat.capture_blocker(id,home,game.side,game.turn,game.ports,game.naval,game.diplomacy,game.economy) if first==home else game.naval.move_blocker(id,first,game.side,game.turn,game.ports,game.diplomacy,game.economy)
			rows.append({"path":path,"first":first,"reason":reason,"own":owned,"fleet":id,"turn":game.turn})
	rows.sort_custom(func(a,b):
		if a["reason"].is_empty()!=b["reason"].is_empty():
			return a["reason"].is_empty()
		if a["path"].size()!=b["path"].size():
			return a["path"].size()<b["path"].size()
		return a["first"]<b["first"])
	return rows

static func refit(game,id: int) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var fleet: Dictionary = game.naval.find_fleet(id)
	if not can_review(game) or fleet.get("side","")!=game.side or fleet["ships"].size()>=12:
		return rows
	var graph := _tree(game,int(fleet["port"]),-1,-1,false)
	for item: Dictionary in game.naval.fleets:
		var loc: int = item["port"]
		if item["id"]==id or item["side"]!=game.side or game.ports[loc]["owner"]!=game.side or not graph.has(loc) or int(game.naval.crew_summary(item)["count"])<2:
			continue
		for key: String in item["ships"]:
			if int(game.naval.ships[key]["hp"])<=0:
				continue
			var path := _path(graph,loc)
			path.pop_front()
			var first := path[0] if not path.is_empty() else -1
			var reason := "" if first<0 else str(game.naval.move_blocker(id,first,game.side,game.turn,game.ports,game.diplomacy,game.economy))
			rows.append({"path":path,"port":loc,"donor":item["id"],"ship":key,"first":first,"reason":reason,"fleet":id,"turn":game.turn})
			break
	rows.sort_custom(func(a,b):return a["path"].size()<b["path"].size() if a["path"].size()!=b["path"].size() else a["donor"]<b["donor"])
	return rows

static func queue_notes(game,id: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var fleet: Dictionary = game.naval.find_fleet(id)
	if not can_review(game) or fleet.get("side","")!=game.side:
		return result
	var graph := _tree(game,int(fleet["port"]),-1,-1,false)
	for item: Dictionary in game.naval.construction:
		if item["side"]==game.side and graph.has(item["port"]) and game.ports[item["port"]]["owner"]==game.side:
			result.append({"key":item["key"],"port":item["port"],"ready":item["ready"]})
	result.sort_custom(func(a,b):return a["ready"]<b["ready"])
	return result
