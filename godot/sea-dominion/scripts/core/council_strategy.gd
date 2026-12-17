extends RefCounted
## Isolated no-save campaign experiment. These values are not biographical facts.
const Leadership = preload("res://scripts/ui/national_representative.gd")
# Playtest tuning, not historical numerical assessments. Unprofiled leaders use shared policy.
const BOARD := {
	"고노에 후미마로":[23,"균형"],"도조 히데키":[31,"전력"],"고이소 구니아키":[26,"거점"],
	"스즈키 간타로":[22,"재정"],"네빌 체임벌린":[23,"재정"],"윈스턴 처칠":[27,"거점"],
	"클레멘트 애틀리":[21,"재정"],"프랭클린 D. 루스벨트":[24,"전력"],"해리 S. 트루먼":[27,"균형"]
}
const CAP := 10
const SPECIALISTS = preload("res://data/council_specialists.json")
const SKILLS := {"operations":["command","maneuver"],"logistics":["logistics","command"],"administration":["politics","logistics"],"diplomacy":["diplomacy","politics"],"intelligence":["intel","command"],"shipyard":["navalEngineering","logistics"],"finance":["publicFinance","politics"],"admiral":["command","maneuver"],"deputy":["logistics","intel"]}
var spent := 0
var capacity := 5
var budget_turn := 1
var locked_roles: Dictionary = {}
var locked_people: Dictionary = {}
var fleet_staff: Dictionary = {}
var reward_turn := 0
var reward_marks: Dictionary = {}
var loyalty: Dictionary = {}
var confidence := 50
var directive: Dictionary = {}
var last_directive := 0
var last_review := 0
var warning_turn := 0
var warning_authority := ""
var dismissed := false
var review_reason := ""
var prior: Dictionary = {}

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
	var regular: Dictionary = game.government.person_entry(name,game.side,game.current_date()[0])
	if not regular.is_empty():
		return regular
	for person: Dictionary in people_for(game):
		if person["en"]==name:
			return person
	return {}

func quality(game, role: String, person: String) -> int:
	var entry := person_entry(game,person)
	var keys: Array = SKILLS.get(role,[])
	if entry.is_empty() or keys.is_empty() or (entry.has("expertise") and entry["expertise"]!=role):
		return 0
	var default_key: String = "logistics" if role == "shipyard" else "politics"
	return roundi(0.7*int(entry.get(keys[0],entry.get(default_key,50)))+0.3*int(entry.get(keys[1],50)))

func posting(game, seat: String) -> String:
	if seat.begins_with("fleet:"):
		return str(fleet_staff.get(seat,""))
	return str(game.government.appointments.get(seat,""))

func posted(game, person: String) -> bool:
	return person in fleet_staff.values() or person in game.government.appointments.values()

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
	elif not seat in ["operations","logistics","administration","diplomacy","intelligence","shipyard","finance"]:
		return false
	return (not posting(game,seat).is_empty()) if person.is_empty() else quality(game,role,person)>0

func post(game, seat: String, person: String) -> bool:
	if not can_post(game,seat,person):
		return false
	var before := posting(game,seat)
	var dest: Dictionary = fleet_staff if seat.begins_with("fleet:") else game.government.appointments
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
		if home and bool(prior["home"]) and int(base.get("fort",0)) > int(prior["fort"]) and not review_reason.begins_with("상부 지시 이행"):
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
	elif warning_turn == game.turn-1 and warning_authority == policy["officer"]:
		dismissed = true
		game.outcome["defeat"] = true
		game.outcome["failure_reason"] = "보직 해임 · %s (신임 %d, 기준 %d 이하)" % [policy["officer"],confidence,policy["threshold"]]
	else:
		warning_turn = game.turn
		warning_authority = policy["officer"]
	return dismissed

func offer_directive(game) -> void:
	if not directive.is_empty() and game.turn >= int(directive["deadline"]):
		var home: Dictionary = game.ports[int(game.goal["home"])]
		var met: bool = (int(home.get("fort",0)) > int(directive["before"]) if directive["kind"]=="fortify" else game.trade.policy=="liquidity")
		confidence = clampi(confidence + (5 if met else -6),0,100)
		review_reason = "상부 지시 이행 +5" if met else "기한 내 상부 지시 미이행 −6"
		directive.clear()
	if dismissed or not directive.is_empty() or game.turn < 2 or game.turn-last_directive < 3:
		return
	var home: Dictionary = game.ports[int(game.goal["home"])]
	if home["owner"] != game.side:
		return
	var is_budget: bool = game.economy.gold < maxi(120,game.economy.last_upkeep*3)
	if (is_budget and game.trade.policy=="liquidity") or (not is_budget and int(home.get("fort",0))>=3):
		return
	directive = {"kind":"reserve" if is_budget else "fortify","deadline":game.turn+2,"before":int(home.get("fort",0)),"response":"","reason":"보유 자금이 부족해졌습니다." if is_budget else "본거지 방어를 우선 검토하라는 요청입니다."}
	last_directive = game.turn

func answer(choice: String) -> bool:
	if directive.is_empty() or directive["response"] != "" or not choice in ["accept","alternative","extend"]:
		return false
	directive["response"] = choice
	if choice == "extend":
		directive["deadline"] += 1
	elif choice == "alternative":
		directive["kind"] = "reserve" if directive["kind"]=="fortify" else "fortify"
	return true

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
