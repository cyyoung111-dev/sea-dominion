extends RefCounted

# Independent monthly civilian distributions. Existing spot purchase and war,
# movement, foreign relations and victory rules are not modified.
const HOST_FOOD_FLOOR := 100
const AI_STOCK_TARGET := 160
const AI_CASH_FLOOR := 55
var pending: Dictionary = {}
var report: Dictionary = {}
var mediation_pending: Dictionary = {}
var mediation_result: Dictionary = {}
var follow: Dictionary = {}
var history: Array[Dictionary] = []

func reset() -> void:
	pending.clear()
	report.clear()
	mediation_pending.clear()
	mediation_result.clear()
	follow.clear()
	history.clear()

func terms(game, port: int) -> Dictionary:
	if port<0 or port>=game.ports.size():
		return {"error":"신청할 항구가 없습니다."}
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false):
		return {"error":"현재 보급 신청을 할 수 없습니다."}
	var host: String=game.ports[port]["owner"]
	var quote: Dictionary={"port":port,"host":host,"turn":game.turn,"side":game.side,"fee":game.government.CIVIL_SUPPLY_FEE,"food":game.government.CIVIL_SUPPLY_FOOD}
	if not game.ai.economies.has(host):
		quote["error"]="참가 중인 평화 상대의 항구여야 합니다."
	elif not mediation_pending.is_empty():
		quote["error"]="먼저 이번 달 주선 요청을 취소하세요."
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
	if reply_failed(game) or latest_failure(game):
		follow={"month":game.turn,"action":"retry" if not reply_failed(game) and actual["port"]==report["port"] else "switch"}
	return true

func cancel(game, reviewed: Dictionary) -> bool:
	if pending.is_empty() or pending!=reviewed or pending["turn"]!=game.turn or pending["side"]!=game.side:
		return false
	pending.clear()
	if follow.get("month")==game.turn: follow.clear()
	return true

func latest_failure(game) -> bool:
	return report.get("month",0)==game.turn-1 and not report.is_empty() and report.get("status")!="filled"

func reply_failed(game) -> bool:
	return not mediation_result.is_empty() and mediation_result.get("month")==game.turn-1 and not mediation_result.get("status") in ["approved","already"]

func previous_broker_blocked(game, port: int, mediator: String) -> bool:
	return reply_failed(game) and port>=0 and port<game.ports.size() and game.ports[port]["owner"]==mediation_result["host"] and mediator==mediation_result["mediator"]

func hold(game, month: int) -> bool:
	if month!=game.turn or not (latest_failure(game) or reply_failed(game)) or not pending.is_empty() or not mediation_pending.is_empty() or follow.get("month")==month:
		return false
	follow={"month":month,"action":"hold"}
	return true

func mediation_terms(game, port: int, mediator: String) -> Dictionary:
	if not (latest_failure(game) or reply_failed(game)) or not mediation_pending.is_empty() or not pending.is_empty():
		return {"error":"지난달 미수령 건을 검토 중이고 이번 달 다른 신청이 없을 때 주선을 요청할 수 있습니다."}
	if port<0 or port>=game.ports.size() or not game.ai.economies.has(game.ports[port]["owner"]):
		return {"error":"주선을 요청할 항구가 없습니다."}
	if previous_broker_blocked(game,port,mediator):
		return {"error":"같은 주선국의 직전 요청은 무산됐습니다. 이번 달은 다른 주선국을 선택하세요."}
	var host: String=game.ports[port]["owner"]
	if game.government.civil_affinity(game,host)>=game.government.CIVIL_AFFINITY_MIN:
		return {"error":"이 공급국에는 직접 기항을 요청할 수 있습니다."}
	return game.government.civil_access_quote(game,port,false,mediator) if not mediator.is_empty() else {"error":"양국과 협의할 주선국이 없습니다."}

func request_mediation(game, quote: Dictionary) -> bool:
	var actual:=mediation_terms(game,int(quote.get("port",-1)),str(quote.get("mediator","")))
	if actual.has("error") or actual!=quote:
		return false
	mediation_pending={"month":game.turn,"port":quote["port"],"host":quote["owner"],"mediator":quote["mediator"]}
	follow={"month":game.turn,"action":"renegotiate" if reply_failed(game) and actual["port"]==mediation_result["port"] else "mediate"}
	return true

func cancel_mediation(game, reviewed: Dictionary) -> bool:
	if mediation_pending.is_empty() or mediation_pending!=reviewed or int(mediation_pending["month"])!=game.turn:
		return false
	mediation_pending.clear()
	if follow.get("month")==game.turn: follow.clear()
	return true

func _finish_mediation(game) -> void:
	if mediation_pending.is_empty():
		return
	var row:=mediation_pending.duplicate(true)
	mediation_pending.clear()
	var port: int=row["port"]
	var host: String=row["host"]
	var mediator: String=row["mediator"]
	var reason := ""
	var paid := 0
	if game.ports[port]["owner"]!=host:
		reason="ownership"
	elif game.diplomacy.relation(game.side,host)!="peace":
		reason="relation"
	elif not game.government.civil_mediator_available(game,host,mediator):
		reason="mediator"
	elif game.government.active_civil_access(game,port):
		reason="already"
	else:
		var q: Dictionary=game.government.civil_access_quote(game,port,false,mediator)
		if q.has("error") or not game.government.confirm_civil_access(game,q):
			reason="cash" if game.economy.gold-game.government.CIVIL_ACCESS_FEE-game.government.CIVIL_MEDIATION_FEE<game.trade.cash_reserve else "not_granted"
		else:
			paid=int(q["fee"])
			game.record_foreign_civil_case(q,0)
	mediation_result=row
	mediation_result["status"]="approved" if reason.is_empty() else reason
	mediation_result["paid"]=paid

static func mediation_status(status: String) -> String:
	return {"approved":"기항 협정 체결 · 식량은 별도 신청", "ownership":"항구 소유국 변경", "relation":"공급국과 평화 관계 종료",
		"mediator":"주선국이 양쪽과 협의할 수 없게 됨", "already":"이미 직접 기항권을 확보함", "cash":"예비금 기준 미충족", "not_granted":"기항 조건이 바뀌어 체결되지 않음"}.get(status,"")

func _restore_mediation_row(game, entry: Variant, pending_row: bool) -> Dictionary:
	if not entry is Dictionary or not game._plan_int(entry.get("port"),0,game.ports.size()-1) or not game._plan_int(entry.get("month"),game.turn if pending_row else 1,game.turn if pending_row else game.turn-1):
		return {}
	var host: Variant=entry.get("host")
	var mediator: Variant=entry.get("mediator")
	if not host is String or not mediator is String or host==mediator or not game.ai.economies.has(host) or not game.ai.economies.has(mediator):
		return {}
	var row: Dictionary={"month":int(entry["month"]),"port":int(entry["port"]),"host":host,"mediator":mediator}
	if not pending_row:
		var status := str(entry.get("status",""))
		if mediation_status(status).is_empty(): return {}
		row["status"]=status
		row["paid"]=game.government.CIVIL_ACCESS_FEE+game.government.CIVIL_MEDIATION_FEE if status=="approved" else 0
	return row

func _history_row(month: int) -> Dictionary:
	for row: Dictionary in history:
		if row["month"]==month:
			return row
	var row := {"month":month,"action":"","access":0,"supply":0,"food":0,"delivery":"","broker":""}
	history.append(row)
	return row

func note_civil_payment(month: int, supply: bool, fee: int, food: int) -> void:
	var row := _history_row(month)
	var field := "supply" if supply else "access"
	row[field]+=fee
	if supply:
		row["food"]+=food
		row["delivery"]="filled"

func _close_history(game, did_request: bool) -> void:
	var month: int=game.turn
	if follow.get("month")==month:
		_history_row(month)["action"]=follow["action"]
	if mediation_result.get("month")==month:
		_history_row(month)["broker"]=mediation_result["status"]
	if did_request and report.get("month")==month:
		var row := _history_row(month)
		if report["status"]=="filled":
			row["food"]+=report["food"]
			row["supply"]+=report["paid"]
		if int(row["food"])==0 or report["status"]=="filled":
			row["delivery"]=report["status"]
	history=history.filter(func(row):return int(row["month"])>=month-2)

func recent_history(turn: int) -> Array[Dictionary]:
	return history.filter(func(row):return int(row["month"])>=turn-3 and int(row["month"])<turn)

func _restore_history(game, rows: Variant) -> void:
	if not rows is Array or rows.size()>4:
		return
	var seen := {}
	for raw: Variant in rows:
		if not raw is Dictionary or not game._plan_int(raw.get("month"),maxi(1,game.turn-3),game.turn) or seen.has(int(raw["month"])):
			continue
		if not raw.get("action") in ["","hold","retry","switch","mediate","renegotiate"] or not game._plan_int(raw.get("access"),0,(game.government.CIVIL_ACCESS_FEE+game.government.CIVIL_MEDIATION_FEE)*game.ports.size()):
			continue
		var delivery: Variant=raw.get("delivery")
		var broker: Variant=raw.get("broker")
		if not delivery is String or (not delivery.is_empty() and status_text(delivery).is_empty()) or not broker is String or (not broker.is_empty() and mediation_status(broker).is_empty()):
			continue
		var filled: bool=delivery=="filled"
		if not game._plan_int(raw.get("food"),game.government.CIVIL_SUPPLY_FOOD if filled else 0,game.government.CIVIL_SUPPLY_FOOD if filled else 0) or not game._plan_int(raw.get("supply"),game.government.CIVIL_SUPPLY_FEE if filled else 0,game.government.CIVIL_SUPPLY_FEE if filled else 0):
			continue
		var month: int=int(raw["month"])
		var row := _history_row(month)
		row.merge({"action":raw["action"],"access":int(raw["access"]),"supply":int(raw["supply"]),"food":int(raw["food"]),"delivery":delivery,"broker":broker},true)
		seen[month]=true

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
	_finish_mediation(game)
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

	_close_history(game,not quote.is_empty())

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

	if pending.is_empty():
		mediation_pending=_restore_mediation_row(game,raw.get("mediation_pending"),true)
	mediation_result=_restore_mediation_row(game,raw.get("mediation_result"),false)
	var decision: Variant=raw.get("follow")
	if decision is Dictionary and game._plan_int(decision.get("month"),maxi(1,game.turn-1),game.turn) and decision.get("action") in ["hold","retry","switch","mediate","renegotiate"]:
		follow={"month":int(decision["month"]),"action":decision["action"]}
	if raw.has("history"):
		_restore_history(game,raw["history"])
	else:
		# Older saves retain only the latest verified receipts, not a complete ledger.
		if not mediation_result.is_empty() and int(mediation_result["month"])>=game.turn-3:
			var month: int=mediation_result["month"]
			note_civil_payment(month,false,int(mediation_result["paid"]),0)
			_history_row(month)["broker"]=mediation_result["status"]
		if not report.is_empty() and int(report["month"])>=game.turn-3:
			var month: int=report["month"]
			if report["status"]=="filled":
				note_civil_payment(month,true,int(report["paid"]),int(report["food"]))
			_history_row(month)["delivery"]=report["status"]
		if not follow.is_empty() and int(follow["month"])<game.turn:
			_history_row(follow["month"])["action"]=follow["action"]
