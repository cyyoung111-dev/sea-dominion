extends RefCounted
const Hull = preload("res://scripts/naval/hull_identity.gd")
## Isolated no-save campaign experiment. These values are not biographical facts.
const Leadership = preload("res://scripts/ui/national_representative.gd")
# Playtest tuning, not historical numerical assessments. Unprofiled leaders use shared policy.
const BOARD := {
	"고노에 후미마로":[23,"균형"],"도조 히데키":[31,"전력"],"고이소 구니아키":[26,"거점"],
	"스즈키 간타로":[22,"재정"],"네빌 체임벌린":[23,"재정"],"윈스턴 처칠":[27,"거점"],
	"클레멘트 애틀리":[21,"재정"],"프랭클린 D. 루스벨트":[24,"전력"],"해리 S. 트루먼":[27,"균형"]
}
const CAP := 10
const GUESTS := {"aviation":"CV","submarine":"SS"}
const ROSTER = preload("res://data/naval_roster.json")
const SPECIALISTS = preload("res://data/council_specialists.json")
const SKILLS := {"operations":["command","maneuver"],"logistics":["logistics","command"],"administration":["politics","logistics"],"diplomacy":["diplomacy","politics"],"intelligence":["intel","command"],"shipyard":["navalEngineering","logistics"],"finance":["publicFinance","politics"],"admiral":["command","maneuver"],"deputy":["logistics","intel"]}
var spent := 0
var capacity := 5
var budget_turn := 1
var locked_roles: Dictionary = {}
var locked_people: Dictionary = {}
var fleet_staff: Dictionary = {}
var guest_staff: Dictionary = {}
var reward_turn := 0
var reward_marks: Dictionary = {}
var loyalty: Dictionary = {}
var confidence := 50
var directive: Dictionary = {}
var last_directive := 0
var last_directive_outcome: Dictionary = {}
var last_review := 0
var warning_turn := 0
var warning_authority := ""
var warning_confidence := 0
var dismissed := false
var review_reason := ""
var prior: Dictionary = {}
var resolved_approaches: Dictionary = {}

func retain(game) -> void:
	if budget_turn == game.turn:
		return
	budget_turn = game.turn
	spent = 0
	locked_roles.clear()
	locked_people.clear()
	var home: Dictionary = game.ports[int(game.goal["home"])]
	var office := 0
	if home["owner"] == game.side:
		office = clampi(int(home["port"]) - 3,0,2)
	var suitable := 0
	for role: String in game.government.appointments:
		if quality(game,role,str(game.government.appointments[role])) >= 75:
			suitable += 1
	var staffed := 0
	for fleet: Dictionary in game.naval.fleets:
		if fleet["side"] == game.side and game.combat.strength(fleet,game.naval.ships) > 0:
			var id: int = int(fleet["id"])
			if posting(game,"fleet:%d:admiral" % id) != "" and posting(game,"fleet:%d:deputy" % id) != "":
				staffed += 1
	capacity = mini(CAP,5+office+int(suitable >= 3)+int(staffed >= 2)+int(confidence >= 75))

func remaining() -> int:
	return maxi(0,capacity-spent)

func command_price(action: String) -> int:
	return int({"dispatch_pair":2,"shipbuilding":2,"commerce":1,"fortify":1}.get(action,0))

func people_for(game) -> Array:
	var date: Array = game.current_date()
	var code: int = date[0]*100+date[1]
	var eligible: Array = []
	for entry: Dictionary in SPECIALISTS.data["people"]:
		if entry["side"]==game.side and code>=int(entry["start"]) and code<int(entry["end"]):
			eligible.append(entry)
	return eligible

func person_entry(game, name: String) -> Dictionary:
	var regular: Dictionary = game.government.person_entry(name,game.side,game.current_date()[0],game.current_date()[1])
	if not regular.is_empty():
		return regular
	for person: Dictionary in people_for(game):
		if person["en"]==name:
			return person
	return {}

func guest_eligible(game, role: String, person: String) -> bool:
	if not GUESTS.has(role) or person.is_empty():
		return false
	var date: Array = game.current_date()
	var code: int = int(date[0])*100+int(date[1])
	for profile: Dictionary in SPECIALISTS.data["guest_profiles"]:
		if profile["role"]==role and profile["side"]==game.side and profile["en"]==person and code>=int(profile["start"]) and code<int(profile["end"]):
			return not person_entry(game,person).is_empty()
	return person_entry(game,person).get("expertise","")==role

func guest_agenda(game, role: String, proposal: Dictionary) -> Array[String]:
	var types: Array[String] = []
	if role=="shipyard":
		var design: Dictionary = ROSTER.data["ships"].get(str(proposal.get("ship","")),{})
		for topic: String in GUESTS:
			if design.get("side")==game.side and design.get("abbr")==GUESTS[topic]:
				types.append(topic)
	elif role in ["operations","logistics"]:
		var fleet: Dictionary = game.naval.find_fleet(int(proposal.get("fleet",-1)))
		if fleet.is_empty() or fleet["side"]!=game.side:
			return types
		for topic: String in GUESTS:
			for hull: String in fleet["ships"]:
				var live: Dictionary = game.naval.ships.get(hull,{})
				var design: Dictionary = Hull.spec(hull)
				if int(live.get("hp",0))>0 and design.get("abbr")==GUESTS[topic]:
					types.append(topic)
					break
	return types

func guest_opinions(game, role: String, proposal: Dictionary) -> Array[Dictionary]:
	var replies: Array[Dictionary] = []
	for topic: String in guest_agenda(game,role,proposal):
		var person := posting(game,topic)
		if not guest_eligible(game,topic,person):
			continue
		var supply: int = int(proposal.get("supply",100))
		var stalled: bool = role=="operations" and supply<=30
		var line: String
		if role=="shipyard":
			line = "“이 함정의 인도까지 항공 담당 인력도 준비해야 합니다. 발주만으로 이번 달 전력은 늘지 않습니다.”" if topic=="aviation" else "“발주와 실제 배치는 다릅니다. 다음 정산에도 정비 예산을 남겨 두시죠.”"
			if proposal.get("action")=="repair":
				line = "“정비가 끝나면 기존 함정을 계속 활용할 수 있습니다. 수리분만큼 다른 함대에 쓸 부품은 줄어듭니다.”"
		elif role=="logistics":
			line = "“이 편대는 보급률이 %d%%입니다. 정박 중인 이번 턴에 보급할지, 다른 함대에 부품을 남길지 정해야 합니다.”" % supply
		else:
			line = "“이동 후 보급은 %d%%입니다. %s 정박지 이동 자체로 임무는 끝나지 않습니다.”" % [maxi(0,supply-10),"지금은 보급부터 하시죠." if stalled else "다음 턴에 쓸 자원도 남겨 두시죠."]
		replies.append({"role":topic,"person":person,"stance":"반대" if stalled else "신중","line":line})
	return replies

func quality(game, role: String, person: String) -> int:
	var entry := person_entry(game,person)
	if GUESTS.has(role):
		return roundi(0.7*int(entry.get(role,50))+0.3*int(entry.get("logistics",50))) if guest_eligible(game,role,person) else 0
	var keys: Array = SKILLS.get(role,[])
	if entry.is_empty() or keys.is_empty() or (entry.has("expertise") and entry["expertise"]!=role):
		return 0
	var default_key: String = "logistics" if role == "shipyard" else "politics"
	return roundi(0.7*int(entry.get(keys[0],entry.get(default_key,50)))+0.3*int(entry.get(keys[1],50)))

func posting(game, seat: String) -> String:
	if GUESTS.has(seat):
		return str(guest_staff.get(seat,""))
	if seat.begins_with("fleet:"):
		return str(fleet_staff.get(seat,""))
	return str(game.government.appointments.get(seat,""))

func posted(game, person: String) -> bool:
	return person in guest_staff.values() or person in fleet_staff.values() or person in game.government.appointments.values()

func can_post(game, seat: String, person: String) -> bool:
	if game.battle_active or game.side.is_empty() or person == posting(game,seat) or locked_roles.has(seat) or (not person.is_empty() and (locked_people.has(person) or posted(game,person))):
		return false
	var role := seat
	if seat.begins_with("fleet:"):
		var fields := seat.split(":")
		if fields.size() != 3 or not fields[1].is_valid_int() or not fields[2] in ["admiral","deputy"]:
			return false
		var fleet: Dictionary = game.naval.find_fleet(int(fields[1]))
		if fleet.is_empty() or fleet["side"] != game.side:
			return false
		role = fields[2]
	elif not (GUESTS.has(seat) or seat in ["operations","logistics","administration","diplomacy","intelligence","shipyard","finance"]):
		return false
	return (not posting(game,seat).is_empty()) if person.is_empty() else quality(game,role,person)>0

func post(game, seat: String, person: String) -> bool:
	if not can_post(game,seat,person):
		return false
	var before := posting(game,seat)
	var dest: Dictionary = guest_staff if GUESTS.has(seat) else (fleet_staff if seat.begins_with("fleet:") else game.government.appointments)
	if person.is_empty():
		dest.erase(seat)
	else:
		dest[seat] = person
		loyalty[person] = int(loyalty.get(person,50))
	locked_roles[seat] = true
	for key: String in [before,person]:
		if not key.is_empty():
			locked_people[key] = true
	return true

func compatibility(game, id: int) -> String:
	var admiral := posting(game,"fleet:%d:admiral" % id)
	var deputy := posting(game,"fleet:%d:deputy" % id)
	if admiral.is_empty() or deputy.is_empty():
		return "제독과 부관을 모두 배치하면 협업 성향이 표시됩니다."
	var a: Dictionary = game.government.person_entry(admiral,game.side,game.current_date()[0])
	var b: Dictionary = game.government.person_entry(deputy,game.side,game.current_date()[0])
	if a.is_empty() or b.is_empty():
		return "현재 보직의 재임 여부를 확인하세요."
	var a_focus: int = int(a.get("command",50))-int(a.get("logistics",50))
	var b_focus: int = int(b.get("command",50))-int(b.get("logistics",50))
	if absi(a_focus-b_focus) >= 12:
		return "보완형 · 작전과 보급을 교차 검토합니다. 의견이 갈릴 수 있습니다."
	return "유사형 · 결론은 빠릅니다. 한쪽 판단이 치우치지 않는지 확인하세요."

func reward(game, person: String, promote: bool, merit: int) -> bool:
	# The caller derives merit from in-game events, not a historic loyalty rating.
	if game.battle_active or reward_turn == game.turn or merit <= int(reward_marks.get(person,0)) or person_entry(game,person).is_empty():
		return false
	if promote and not game.government.promote(game,person):
		return false
	var value := int(loyalty.get(person,50))
	loyalty[person] = mini(100,value+(7 if promote else 4))
	reward_turn = game.turn
	reward_marks[person] = merit
	return true

func board_policy(game) -> Dictionary:
	var date: Array = game.current_date()
	var code: int = int(date[0])*100+int(date[1])
	var leadership := Leadership.leadership(game.side,code)
	var authority: Array = leadership["cabinet"] if not leadership["cabinet"].is_empty() else leadership["head"]
	var officer: String = str(authority[1]) if authority.size() > 1 else "상부"
	var stance: Array = BOARD.get(officer,[23,"균형"])
	var phase: int = 0 if code < 194109 else (1 if code < 194401 else 2)
	return {"officer":officer,"focus":stance[1],"threshold":int(stance[0])+[0,3,6][phase]}

func review_text(game) -> String:
	var policy := board_policy(game)
	return "%s · %s 중시  |  신임 %d / 해임 기준 %d 이하" % [policy["officer"],policy["focus"],confidence,policy["threshold"]]

func recovery_text(game) -> String:
	var policy := board_policy(game)
	var needed := maxi(0,int(policy["threshold"])+1-confidence)
	return "다음 월말 신임 %d점 회복 필요 · 실제 개선으로 신임이 상승하면 한 달 재심사, 같은 수준 또는 하락이면 해임. 상부 지시와 재정·운영 보고를 확인하세요." % needed

func seed_review(game) -> void:
	prior = game.monthly_snapshot()
	var base: Dictionary = game.ports[int(game.goal["home"])]
	prior["home"] = base["owner"] == game.side
	prior["fort"] = int(base.get("fort",0))

func evaluate_review(game) -> bool:
	if dismissed:
		return true
	if last_review == game.turn or game.turn < 2 or game.outcome.get("win",false) or game.outcome.get("defeat",false):
		return false
	last_review = game.turn
	review_reason = ""
	var fort_already_accounted: bool = not directive.is_empty() and directive.get("kind","") == "fortify"
	offer_directive(game)
	var policy := board_policy(game)
	var now: Dictionary = game.monthly_snapshot()
	var base: Dictionary = game.ports[int(game.goal["home"])]
	var home: bool = base["owner"] == game.side
	var losses: Array[String] = []
	var raw_delta := 0
	if not prior.is_empty():
		if not home and bool(prior["home"]):
			raw_delta -= 14 if policy["focus"] == "거점" else 10
			losses.append("본거지 상실")
		elif home and not bool(prior["home"]):
			raw_delta += 12
			losses.append("본거지 회복")
		if now["ports"] < prior["ports"] and (home or not bool(prior["home"])):
			raw_delta -= 8 if policy["focus"] == "거점" else 5
			losses.append("보유 항구 감소")
		elif now["ports"] > prior["ports"] and home and bool(prior["home"]):
			raw_delta += 5
			losses.append("보유 항구 증가")
		if now["ships"] < prior["ships"]:
			raw_delta -= 8 if policy["focus"] == "전력" else 5
			losses.append("보유 함정 감소")
		elif now["ships"] > prior["ships"]:
			raw_delta += 4
			losses.append("보유 함정 증가")
		if home and bool(prior["home"]) and int(base.get("fort",0)) > int(prior["fort"]) and not fort_already_accounted:
			raw_delta += 7 if policy["focus"] == "거점" else 5
			losses.append("본거지 방비 강화")
		var reserve: int = maxi(90,game.economy.last_upkeep*2)
		if now["gold"] < reserve and prior["gold"] >= reserve:
			raw_delta -= 8 if policy["focus"] == "재정" else 5
			losses.append("최소 예비금 미달")
		elif now["gold"] >= reserve and prior["gold"] < reserve:
			raw_delta += 5
			losses.append("예비금 회복")
	var delta := clampi(raw_delta,-18,12)
	if not losses.is_empty():
		review_reason += (" · " if review_reason != "" else "") + "%s (%+d)" % [", ".join(losses),delta]
	confidence = clampi(confidence+delta,0,100)
	seed_review(game)
	if confidence > int(policy["threshold"]):
		warning_turn = 0
		warning_authority = ""
		warning_confidence = 0
	elif warning_turn == game.turn-1 and warning_authority == policy["officer"] and confidence <= warning_confidence:
		dismissed = true
		game.outcome["defeat"] = true
		game.outcome["failure_reason"] = "보직 해임 · %s (신임 %d, 기준 %d 이하)" % [policy["officer"],confidence,policy["threshold"]]
	else:
		if warning_turn == game.turn-1 and warning_authority == policy["officer"] and confidence > warning_confidence:
			review_reason += (" · " if not review_reason.is_empty() else "")+"신임 실제 회복 +%d · 다음 월말 재심사" % (confidence-warning_confidence)
		warning_turn = game.turn
		warning_authority = policy["officer"]
		warning_confidence = confidence
	return dismissed

func home_ready(game) -> int:
	var home: int = int(game.goal["home"])
	var ready := 0
	for fleet: Dictionary in game.naval.fleets:
		if fleet["side"] == game.side and int(fleet["port"]) == home and int(fleet["supply"]) >= 60 and game.combat.strength(fleet,game.naval.ships)>0:
			ready += 1
	return ready

func _approach_possible(game, kind: String, home: Dictionary) -> bool:
	match kind:
		"fortify": return home["owner"]==game.side and int(home.get("fort",0))<3
		"ready":
			var home_id: int = int(game.goal["home"])
			for fleet: Dictionary in game.naval.fleets:
				if fleet["side"] != game.side or int(fleet["port"]) == home_id or game.combat.strength(fleet,game.naval.ships) <= 0:
					continue
				if home_id in game.ai.adjacent_ports(int(fleet["port"])) and int(fleet["supply"]) >= 70:
					return true
			return false
		"fuel":
			return int(game.economy.resources["oil"])>=2 and game.trade.policy!="liquidity"
		"reserve": return game.trade.policy!="liquidity" or int(game.trade.cash_reserve)<120
	return false

func _order_met(game, home: Dictionary) -> bool:
	# Checkpoint failure is permanent for this order; restoring cash later
	# cannot rewrite the already filed report.
	if directive.get("conditional_report",{}).get("state","")=="missed":
		return false
	var cost_floor: int = int(directive.get("cash_floor",0))
	match str(directive.get("kind","")):
		"fortify": return home["owner"]==game.side and int(home.get("fort",0))>int(directive.get("before",0))
		"ready": return home["owner"]==game.side and home_ready(game)>=int(directive["ready_goal"])
		"fuel": return game.trade.policy=="liquidity" and int(game.trade.cash_reserve)>=cost_floor and int(game.economy.resources["oil"])>=int(directive["oil_floor"])
		"reserve": return game.trade.policy=="liquidity" and int(game.trade.cash_reserve)>=cost_floor and int(game.economy.gold)>=cost_floor
	return false

func order_title(kind: String) -> String:
	return str({"fortify":"본거지 방비 강화","ready":"가용 함대 재배치","fuel":"석유와 구매 여력 보전","reserve":"비상 예비금 확보"}.get(kind,"상부 지시"))

func order_explanation(kind: String, game) -> String:
	var home: Dictionary = game.ports[int(game.goal["home"])]
	match kind:
		"fortify":
			return "요새 %d단계 필요. 지금 강화하면 자금 %d백만·지휘력 1을 씁니다. 함대는 다른 곳에 쓸 수 있습니다." % [int(directive.get("before",0))+1,60*(int(home.get("fort",0))+1)]
		"ready":
			return "본거지에 보급 60%% 이상 함대 %d개 필요(현재 %d개). 추가 배치는 다른 항구의 가용 함대와 석유를 씁니다." % [int(directive.get("ready_goal",0)),home_ready(game)]
		"fuel":
			return "석유 %d톤 이상·예비금 %d백만 필요. 출항을 줄이면 석유는 남지만 외곽에 대응할 기회가 줄어듭니다." % [int(directive.get("oil_floor",0))*100,int(directive.get("cash_floor",0))]
		"reserve":
			return "비축 정책과 예비금 %d백만 유지. 교역에 즉시 쓸 수 있는 자금이 줄어듭니다." % int(directive.get("cash_floor",0))
	return ""

func order_is_met(game) -> bool:
	return not directive.is_empty() and _order_met(game,game.ports[int(game.goal["home"])])

func conditional_report_line() -> String:
	var report: Dictionary = directive.get("conditional_report",{})
	if report.is_empty():
		return ""
	var floor_cash := int(report["cash_floor"])
	var report_turn := int(report["turn"])-1
	match report["state"]:
		"pending": return "%d턴 정산 직후 중간 보고 · 실제 자금 %d백만 이상" % [report_turn,floor_cash]
		"kept": return "중간 보고 통과 · %d턴 정산 자금 %d백만 / 기준 %d백만" % [report_turn,report["actual_cash"],floor_cash]
		"missed": return "중간 보고 미달 · %d턴 정산 자금 %d백만 / 기준 %d백만. 뒤늦게 채워도 이 보고는 바뀌지 않습니다." % [report_turn,report["actual_cash"],floor_cash]
	return ""

func offer_directive(game) -> void:
	var home: Dictionary = game.ports[int(game.goal["home"])]
	var checkpoint: Dictionary = directive.get("conditional_report",{})
	if not checkpoint.is_empty() and checkpoint["state"]=="pending" and game.turn>=int(checkpoint["turn"]):
		checkpoint["actual_cash"] = int(game.economy.gold)
		checkpoint["state"] = "kept" if game.turn==int(checkpoint["turn"]) and checkpoint["actual_cash"]>=checkpoint["cash_floor"] else "missed"
	if not directive.is_empty() and game.turn >= int(directive["deadline"]):
		var met := _order_met(game,home)
		var award: int = {"extend":3,"conditional":4}.get(directive.get("response",""),5)
		if met:
			resolved_approaches[str(directive["kind"])] = true
		var before_confidence := confidence
		confidence = clampi(confidence + (award if met else -6),0,100)
		review_reason = "상부 지시 이행 +%d" % award if met else "기한 내 상부 지시 미이행 -6"
		last_directive_outcome = {"kind":directive["kind"],"met":met,"trust":confidence-before_confidence,
			"hearing":directive.get("hearing",{}).get("title",""),"conditional_report":conditional_report_line(),
			"checkpoint_state":checkpoint.get("state","")}
		directive.clear()
	if dismissed or not directive.is_empty() or (game.turn-1)%3!=0 or game.turn==last_directive or home["owner"]!=game.side:
		return
	var oil: int = int(game.economy.resources["oil"])
	var cash_tight: bool = game.economy.gold < maxi(120,game.economy.last_upkeep*3)
	var kinds: Array
	var reason: String
	if cash_tight:
		kinds = ["reserve","fortify","ready"]
		reason = "당장 쓸 수 있는 자금이 부족합니다."
	elif game.side=="jp" and oil<=45:
		kinds = ["fuel","fortify"]
		reason = "가용 석유가 빠듯합니다. 출항 여력을 남길지, 본거지를 강화할지 정해야 합니다."
	else:
		kinds = ["fortify","ready","reserve"]
		reason = "상부가 본거지의 대비 태세를 묻고 있습니다. 돈으로 방비할지, 함대를 묶어둘지 선택해야 합니다."
	var focus: String = board_policy(game)["focus"]
	if focus == "보급" and "fuel" in kinds:
		kinds.erase("fuel")
		kinds.push_front("fuel")
	elif focus == "재정" and "reserve" in kinds and not cash_tight:
		kinds.erase("reserve")
		kinds.push_front("reserve")
	var options: Array[String] = []
	for kind: String in kinds:
		if not resolved_approaches.has(kind) and _approach_possible(game,kind,home):
			options.append(kind)
	if options.is_empty():
		return
	var own_fleets: int = game.naval.fleets.filter(func(f): return f["side"]==game.side and game.combat.strength(f,game.naval.ships)>0).size()
	var floor_cash: int = maxi(90,int(game.trade.cash_reserve)+30)
	directive = {"kind":options[0],"alternate":options[1] if options.size()>1 else "","deadline":game.turn+3,"before":int(home.get("fort",0)),
		"issued":game.turn,"cash_floor":floor_cash,"oil_floor":maxi(1,oil-maxi(2,own_fleets)),"ready_goal":home_ready(game)+1,
		"response":"","reason":reason}
	last_directive = game.turn

func answer(choice: String) -> bool:
	if directive.is_empty() or directive["response"] != "" or not choice in ["accept","alternative","extend"]:
		return false
	var alternate: String = str(directive.get("alternate",""))
	if choice == "alternative" and alternate.is_empty():
		return false
	directive["response"] = choice
	if choice == "extend":
		directive["deadline"] += 1
	elif choice == "alternative":
		directive["kind"] = alternate
	return true

# A recorded hearing changes the directive, not the treasury, fleet or trust.
# The next report still scores real execution; one hearing per issued order.
func hearing_options(game, forecast: Dictionary) -> Array[Dictionary]:
	if directive.is_empty() or directive.get("response","")!="" or directive.has("hearing") or game.turn>=int(directive["deadline"]):
		return []
	var home_id: int = int(game.goal["home"])
	var home: Dictionary = game.ports[home_id]
	if home["owner"]!=game.side or order_is_met(game):
		return []
	var kind: String = directive["kind"]
	var alternative: String = directive.get("alternate","")
	var focus: String = board_policy(game)["focus"]
	var gold: int = game.economy.gold
	var cost: int = 60*(int(home.get("fort",0))+1)
	var min_cash: int = int(directive.get("cash_floor",0))
	var oil: int = int(game.economy.resources["oil"])
	var oil_next: int = int(forecast.get("resources",{}).get("oil",oil))
	var cash_next: int = int(forecast.get("cash_due",gold))
	var fleet_gap := maxi(0,int(directive.get("ready_goal",0))-home_ready(game))
	var options: Array[Dictionary] = []
	if not alternative.is_empty():
		var possible := _approach_possible(game,alternative,home)
		var accept := false
		var basis := ""
		var decision := ""
		match alternative:
			"ready":
				basis = "요새에 쓸 자금 %d백만 대신, 함대를 본거지에 배치하겠습니다." % cost
				accept = possible and (focus=="전력" or gold-cost<min_cash or (focus!="거점" and int(home.get("fort",0))>=1))
				decision = "가용 함대를 재배치하는 조건으로 변경합니다." if accept else "주둔 가능한 함대가 확인되지 않아 원안을 유지합니다."
				if not accept and possible:
					decision = "함대 재배치 의견은 알겠습니다. 하지만 이번에는 본거지에 남는 고정 방비를 더 중시하므로 원안을 유지합니다."
			"fortify":
				basis = "요새를 보강하고 함대는 외곽에 남기겠습니다. 공사비는 %d백만입니다." % cost
				accept = possible and gold-cost>=min_cash and cash_next-cost>=min_cash and (focus!="전력" or oil_next<=int(directive.get("oil_floor",0)))
				decision = "예비금을 지킬 수 있으니 요새 보강으로 바꿉니다." if accept else "예비금이나 가용 전력 기준을 충족하지 못합니다. 원안을 유지합니다."
				if not accept and possible and gold-cost>=min_cash and cash_next-cost>=min_cash and focus=="전력":
					decision = "예산 근거는 확인했습니다. 다만 이번에는 요새보다 즉시 움직일 함대를 더 중시합니다. 원안을 유지합니다."
			"reserve","fuel":
				basis = "출동과 공사를 줄이고 예비금 %d백만을 지키겠습니다." % min_cash
				accept = possible and cash_next>=min_cash and home_ready(game)>0 and (focus!="거점" or int(home.get("fort",0))>=1)
				decision = "현 방비를 유지한다는 전제로 비축안을 채택합니다." if accept else "본거지 방비 또는 향후 예산 근거가 부족합니다. 원안을 유지합니다."
		options.append({"id":"alternative","approved":accept,"title":"대안: "+order_title(alternative),"basis":basis,
			"decision":decision,"kind":alternative,"deadline":int(directive["deadline"]),"credit":5})
	var recovering := (kind=="fortify" and gold<cost and cash_next>=cost) or 		(kind=="ready" and fleet_gap>0 and _approach_possible(game,kind,home) and oil_next>=2) or 		(kind=="fuel" and (oil<int(directive["oil_floor"]) or gold<min_cash) and oil_next>=int(directive["oil_floor"]) and cash_next>=min_cash) or 		(kind=="reserve" and gold<min_cash and cash_next>=min_cash)
	var shortfall := "이번 달 자금 %d백만, 다음 달 예상 %d백만입니다." % [gold,cash_next]
	if kind in ["ready","fuel"]:
		shortfall += " 석유 %d톤에서 %d톤으로 전망됩니다." % [oil*100,oil_next*100]
	options.append({"id":"extend","approved":recovering,"title":"같은 목표, 한 달 연장","basis":shortfall+" 한 달 더 주시면 같은 목표를 이행하겠습니다.",
		"decision":"한 달 연장합니다. 기한 내 달성 시 신임 +3입니다." if recovering else "한 달 연장이 실제로 부족분을 메운다는 근거가 없습니다. 원래 기한을 유지합니다.",
		"kind":kind,"deadline":int(directive["deadline"])+1,"credit":3})
	# Unlike an unconditional extension, the extra time here is earned by
	# proving sufficient cash at the original settlement. The floor covers
	# both the contingency reserve and one ordinary month of fleet upkeep.
	var buffer: int = maxi(15,int(game.economy.last_upkeep))
	var interim_floor: int = min_cash+buffer
	var original_deadline: int = int(directive["deadline"])
	var eligible: bool = _approach_possible(game,kind,home) and cash_next>=interim_floor and original_deadline-game.turn>=2
	if kind=="fortify":
		eligible = eligible and cash_next>=cost+min_cash
	elif kind=="fuel":
		eligible = eligible and oil_next>=int(directive["oil_floor"])
	elif kind=="ready":
		eligible = eligible and oil_next>=2
	options.append({"id":"conditional","approved":eligible,"title":"중간 보고를 약속하고 한 달 연장",
		"basis":"%d턴 정산에서 자금 %d백만을 남기겠습니다. 목표는 그대로 두고, 그 결과를 먼저 보고드리겠습니다." % [original_deadline-1,interim_floor],
		"decision":("중간 보고에서 %d백만을 지키고 최종 목표를 이행하는 조건으로 한 달을 더 드립니다." % interim_floor) if eligible else "남은 시간과 예상 잔액으로는 중간 보고 조건과 원래 목표를 함께 지키기 어렵습니다. 원안을 유지합니다.",
		"kind":kind,"deadline":original_deadline+1,"credit":4,"checkpoint_turn":original_deadline,"checkpoint_cash":interim_floor})
	return options

func lodge_hearing(game, forecast: Dictionary, expected: Dictionary) -> Dictionary:
	for offer: Dictionary in hearing_options(game,forecast):
		if offer!=expected:
			continue
		if offer["approved"]:
			if offer["id"]=="conditional":
				directive["response"] = "conditional"
				directive["deadline"] = int(offer["deadline"])
				directive["conditional_report"] = {"turn":offer["checkpoint_turn"],"cash_floor":offer["checkpoint_cash"],"state":"pending"}
			elif not answer(offer["id"]):
				return {}
		directive["hearing"] = offer.duplicate(true)
		return offer
	return {}

func coordinated_move(game, moves: Array, reviewed_turn: int) -> bool:
	var price := command_price("dispatch_pair")
	if moves.size()!=2 or remaining()<price or reviewed_turn!=game.turn or game.battle_active or game.economy.resources["oil"]<4:
		return false
	var used_ids: Array[int] = []
	for move: Dictionary in moves:
		var fleet_id: int = int(move.get("fleet",-1))
		var port: int = int(move.get("port",-1))
		var fleet: Dictionary = game.naval.find_fleet(fleet_id)
		if fleet_id in used_ids or fleet.is_empty() or fleet["side"]!=game.side or int(fleet["used"])==game.turn or int(fleet["supply"])<10 or int(game.naval.crew_summary(fleet)["count"])<=0:
			return false
		if port<0 or port>=game.ports.size() or int(fleet["port"])!=int(move.get("origin",-1)) or not game.ai.adjacent_ports(int(fleet["port"])).has(port) or game.ports[port]["owner"]!=game.side:
			return false
		used_ids.append(fleet_id)
	var fleets: Array = game.naval.fleets.duplicate(true)
	var ships: Dictionary = game.naval.ships.duplicate(true)
	var oil: int = game.economy.resources["oil"]
	for move: Dictionary in moves:
		if not game.naval.move(move["fleet"],move["port"],game.side,game.turn,game.ports,game.diplomacy,game.economy):
			game.naval.fleets = fleets
			game.naval.ships = ships
			game.economy.resources["oil"] = oil
			return false
	spent += price
	return true

func candor(person: String) -> String:
	var trust: int = int(loyalty.get(person,50))
	if trust >= 60:
		return "제 판단도 틀릴 수 있습니다. 다른 참모의 경고도 들어보시죠."
	if trust <= 40:
		return "결정은 맡기겠습니다."
	return ""
