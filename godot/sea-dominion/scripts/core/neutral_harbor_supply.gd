extends RefCounted

# Independent monthly civilian distributions. Existing spot purchase and war,
# movement, foreign relations and victory rules are not modified.
const HOST_FOOD_FLOOR := 100
const AI_STOCK_TARGET := 160
const AI_CASH_FLOOR := 55
var pending: Dictionary = {}
var report: Dictionary = {}

func reset() -> void:
	pending.clear()
	report.clear()

func terms(game, port: int) -> Dictionary:
	if port<0 or port>=game.ports.size():
		return {"error":"신청할 항구가 없습니다."}
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false):
		return {"error":"현재 보급 신청을 할 수 없습니다."}
	var host: String=game.ports[port]["owner"]
	var quote: Dictionary={"port":port,"host":host,"turn":game.turn,"side":game.side,"fee":game.government.CIVIL_SUPPLY_FEE,"food":game.government.CIVIL_SUPPLY_FOOD}
	if not game.ai.economies.has(host):
		quote["error"]="참가 중인 평화 상대의 항구여야 합니다."
	elif not pending.is_empty():
		quote["error"]="이번 달 신청이 이미 있습니다. 항구를 바꾸려면 먼저 기존 신청을 취소하세요."
	else:
		var reason: String=_player_blocker(game,port,host)
		if not reason.is_empty():
			quote["error"]=status_text(reason)
	return quote

func request(game, reviewed: Dictionary) -> bool:
	var actual:=terms(game,int(reviewed.get("port",-1)))
	if actual.has("error") or actual!=reviewed:
		return false
	pending=actual.duplicate(true)
	return true

func cancel(game, reviewed: Dictionary) -> bool:
	if pending.is_empty() or pending!=reviewed or pending["turn"]!=game.turn or pending["side"]!=game.side:
		return false
	pending.clear()
	return true

func _player_blocker(game, port: int, host: String) -> String:
	if game.ports[port]["owner"]!=host:
		return "ownership"
	if game.diplomacy.relation(game.side,host)!="peace":
		return "relation"
	if not game.government.active_civil_access(game,port):
		return "expired"
	if game.government.civil_supply_turn==game.turn:
		return "instant"
	if game.economy.gold-game.government.CIVIL_SUPPLY_FEE<game.trade.cash_reserve:
		return "cash"
	return "warehouse" if int(game.economy.resources["food"])+game.government.CIVIL_SUPPLY_FOOD>9999 else ""

static func status_text(status: String) -> String:
	return {"filled":"실제 공급 완료","ownership":"항구 소유국 변경","relation":"평화 관계 종료","expired":"기항권 없음 또는 만료","instant":"이번 달 이미 민간 보급을 받음","cash":"예비금 기준 미충족","warehouse":"식량 저장 한도","competition":"같은 항구의 접수 한도에 밀림","port_capacity":"항구 상태로 배분 자리 없음","host_reserve":"공급국이 자국 비축분을 먼저 보존"}.get(status,"")

func _berths(port: Dictionary) -> int:
	return maxi(0,clampi(int(port["size"])-1,1,3)-int(int(port.get("damage",0))>=25))

# AI import intent depends only on its own shortages and peaceful host ports in regions where they operate. The player's request is never used to generate rival demand.
func _ai_applications(game) -> Dictionary:
	var nearby: Dictionary={}
	for edge: Array in game.WORLD.data["edges"]:
		var a: int=int(edge[0])
		var b: int=int(edge[1])
		var one: String=game.ports[a]["owner"]
		var two: String=game.ports[b]["owner"]
		if one==two or not game.ai.economies.has(one) or not game.ai.economies.has(two) or game.diplomacy.relation(one,two)!="peace":
			continue
		if not nearby.has(one): nearby[one]={}
		if not nearby.has(two): nearby[two]={}
		nearby[one][b]=true
		nearby[two][a]=true
	var regions: Dictionary={}
	for p: Dictionary in game.ports:
		var owner: String=p["owner"]
		if not game.ai.economies.has(owner):
			continue
		if not regions.has(owner): regions[owner]={}
		regions[owner][int(p["region"])]=true
	var result: Dictionary={}
	for buyer: String in game.ai.economies:
		var economy=game.ai.economies[buyer]
		if int(economy.resources["food"])>=AI_STOCK_TARGET or economy.gold-game.government.CIVIL_SUPPLY_FEE<AI_CASH_FLOOR:
			continue
		var adjacent: Dictionary=nearby.get(buyer,{})
		var reach: Dictionary=regions.get(buyer,{})
		var best := -1
		var best_score := -1
		for port: int in range(game.ports.size()):
			var p: Dictionary=game.ports[port]
			var owner: String=p["owner"]
			if owner==buyer or not game.ai.economies.has(owner) or game.diplomacy.relation(buyer,owner)!="peace" or not reach.has(int(p["region"])):
				continue
			var host=game.ai.economies[owner]
			# Adjacent routes break ties, but a viable same-region civil route also counts.
			var score: int=_berths(p)*8+clampi(int(host.resources["food"])-HOST_FOOD_FLOOR,0,30)+int(adjacent.has(port))*3
			if _berths(p)>0 and int(host.resources["food"])>HOST_FOOD_FLOOR and score>best_score:
				best=port
				best_score=score
		if best>=0:
			if not result.has(best): result[best]=[]
			result[best].append({"buyer":buyer,"stock":int(economy.resources["food"])})
	return result

func settle(game) -> void:
	var by_port := _ai_applications(game)
	var port := -1
	var quote := pending.duplicate(true)
	pending.clear()
	if not quote.is_empty():
		port=int(quote["port"])
		var failure := _player_blocker(game,port,quote["host"])
		report={"month":game.turn,"host":quote["host"],"port":port,"status":failure,"food":0,"paid":0,"others":0}
		if failure.is_empty():
			if not by_port.has(port): by_port[port]=[]
			by_port[port].append({"buyer":game.side,"stock":int(game.economy.resources["food"])})
	var ports: Array=by_port.keys()
	ports.sort()
	for port_id: int in ports:
		var p: Dictionary=game.ports[port_id]
		var host=game.ai.economies.get(p["owner"])
		if host==null:
			continue
		var slots := _berths(p)
		var initial_slots := slots
		var applicants: Array=by_port[port_id]
		applicants.sort_custom(func(a,b):return a["stock"]<b["stock"] if a["stock"]!=b["stock"] else a["buyer"]<b["buyer"])
		for item: Dictionary in applicants:
			var buyer: String=item["buyer"]
			var own: bool=buyer==game.side
			var costs: int=game.government.CIVIL_SUPPLY_FEE
			var amount: int=game.government.CIVIL_SUPPLY_FOOD
			var economy=game.economy if own else game.ai.economies[buyer]
			var cause := ""
			if int(host.resources["food"])-amount<HOST_FOOD_FLOOR:
				cause="host_reserve"
			elif slots<=0:
				cause="competition" if initial_slots>0 else "port_capacity"
			elif int(economy.resources["food"])+amount>9999:
				cause="warehouse"
			elif economy.gold-costs<(game.trade.cash_reserve if own else AI_CASH_FLOOR):
				cause="cash"
			if cause.is_empty():
				slots-=1
				host.resources["food"]-=amount
				host.gold+=costs
				economy.resources["food"]+=amount
				economy.gold-=costs
				if own:
					game.government.civil_supply_turn=game.turn
			if own:
				report={"month":game.turn,"host":quote["host"],"port":port_id,"status":"filled" if cause.is_empty() else cause,"food":amount if cause.is_empty() else 0,"paid":costs if cause.is_empty() else 0,"others":applicants.size()-1}

func restore(game, raw: Variant) -> void:
	reset()
	if not raw is Dictionary:
		return
	var data: Variant=raw.get("pending",{})
	if data is Dictionary and game._plan_int(data.get("port"),0,game.ports.size()-1) and data.get("side")==game.side and game._plan_int(data.get("turn"),game.turn,game.turn) and game.ai.economies.has(data.get("host")):
		pending={"port":int(data["port"]),"host":data["host"],"turn":game.turn,"side":game.side,"fee":game.government.CIVIL_SUPPLY_FEE,"food":game.government.CIVIL_SUPPLY_FOOD}
	var history: Variant=raw.get("report",{})
	if history is Dictionary and game._plan_int(history.get("month"),1,game.turn-1) and game._plan_int(history.get("port"),0,game.ports.size()-1) and game.ai.economies.has(history.get("host")) and not status_text(str(history.get("status",""))).is_empty() and game._plan_int(history.get("others"),0,game.participants.size()-2):
		var filled: bool=history["status"]=="filled"
		report={"month":int(history["month"]),"host":history["host"],"port":int(history["port"]),"status":history["status"],"food":game.government.CIVIL_SUPPLY_FOOD if filled else 0,"paid":game.government.CIVIL_SUPPLY_FEE if filled else 0,"others":int(history["others"])}
