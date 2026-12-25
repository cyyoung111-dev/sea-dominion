extends RefCounted
var treaties: Array = []
var treaty_turns: Dictionary = {}
var civil: Array = []
const ROSTER = preload("res://data/naval_roster.json")
const ROLES = {"operations":"command", "logistics":"logistics", "intelligence":"intel"}
const ADVISORY_ROLES := ["finance","diplomacy","administration","shipyard"]
const NationalStaff = preload("res://scripts/core/national_staff.gd")
var appointments: Dictionary = {}
var staff: Dictionary = {}
var intelligence: Array = []
var used: Dictionary = {}
var cabinet: Dictionary = {}
var armistices: Dictionary = {}
const EDUCATION_COST := 30
const EDUCATION_TURNS := 2
var field_postings: Dictionary = {}
var posting_turns: Dictionary = {}
var education: Dictionary = {}
var graduates: Dictionary = {}
const CIVIL_ACCESS_FEE := 40
const CIVIL_MEDIATION_FEE := 5
const CIVIL_ACCESS_TURNS := 6
const CIVIL_SUPPLY_FEE := 12
const CIVIL_SUPPLY_FOOD := 1
const CIVIL_AFFINITY_MIN := -12
const Scenario = preload("res://scripts/core/scenario_state.gd")
var civil_access: Dictionary = {}
var civil_supply_turn: int = 0

func reset() -> void:
	treaties.clear()
	treaty_turns.clear()
	civil.clear()
	staff.clear()
	appointments.clear()
	intelligence.clear()
	used.clear()
	cabinet.clear()
	armistices.clear()
	field_postings.clear()
	posting_turns.clear()
	education.clear()
	graduates.clear()
	civil_access.clear()
	civil_supply_turn = 0

const CIVIL_PROGRAMS := {
	"relief": {"label":"민생 지원","cash":25,"food":8,"parts":0,"morale":12,"order":0},
	"services": {"label":"행정 정비","cash":30,"food":0,"parts":4,"morale":0,"order":14},
	"recovery": {"label":"민간 재건","cash":40,"food":4,"parts":6,"morale":7,"order":8}
}

func civil_program_quote(game, port_id: int, kind: String) -> Dictionary:
	if not CIVIL_PROGRAMS.has(kind) or game.battle_active or port_id < 0 or port_id >= game.ports.size():
		return {"error":"지금은 이 항구에 민간 사업을 지시할 수 없습니다."}
	var port: Dictionary = game.ports[port_id]
	if port["owner"] != game.side or used.get(str(port_id),0) == game.turn:
		return {"error":"자국 항구에서 턴당 한 번만 시설·민생 명령을 내릴 수 있습니다."}
	var quote: Dictionary = CIVIL_PROGRAMS[kind].duplicate()
	var person := str(field_postings.get("port:%d:administrator" % port_id,""))
	var entry := person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0) if not person.is_empty() else {}
	var bonus := clampi(floori(float(entry.get("politics",0))/25.0),0,3)
	if not entry.is_empty() and graduates.has(person) and service_months(game,person)>=2 and used.get("focus/"+person,0)==2:
		bonus += 2
	for key in ["morale","order"]:
		quote[key+"_was"] = int(port[key])
		quote[key] = mini(100,int(port[key]) + (int(quote[key])+bonus if int(quote[key])>0 else 0))
	var reserve := int(game.trade.cash_reserve)
	if game.economy.gold-int(quote["cash"])<reserve:
		quote["error"] = "사업비를 지불하면 설정한 예비 자금 %d백만을 밑돕니다." % reserve
	elif int(game.economy.resources["food"])<int(quote["food"]) or int(game.economy.resources["parts"])<int(quote["parts"]):
		quote["error"] = "사업에 필요한 식량 또는 부품이 부족합니다."
	elif quote["morale"]==quote["morale_was"] and quote["order"]==quote["order_was"]:
		quote["error"] = "이 사업으로 더 회복할 수 있는 민심이나 치안이 없습니다."
	return quote

const CIVIL_INVESTMENTS := {"commerce":"상업 개발","industry":"산업 개발","repair":"민간 시설 복구"}

func civil_investment_terms(economy, port: Dictionary, kind: String) -> Dictionary:
	if kind=="repair":
		var damage := int(port["damage"])
		return {"cash":35,"parts":5,"field":"damage","was":damage,"next":maxi(0,damage-25)} if damage>0 else {}
	if not kind in ["commerce","industry"]:
		return {}
	var level := int(port[kind])
	var cost: int = economy.development_cost(port,kind)
	return {"cash":cost,"parts":0,"field":kind,"was":level,"next":level+1} if cost>=0 else {}

func civil_investment_quote(game, id: int, kind: String) -> Dictionary:
	if not CIVIL_INVESTMENTS.has(kind) or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or id<0 or id>=game.ports.size():
		return {"error":"현재 민간 투자 불가"}
	var port: Dictionary = game.ports[id]
	if port["owner"]!=game.side or int(used.get(str(id),0))==game.turn:
		return {"error":"자국 항구에서 턴당 한 번만 집행할 수 있습니다."}
	var q := civil_investment_terms(game.economy,port,kind)
	if q.is_empty():
		return {"error":"수리나 개발 가능한 단계가 아닙니다."}
	q.merge({"id":id,"kind":kind,"turn":game.turn,"balance":game.economy.gold-int(q["cash"]),"reserve":game.trade.cash_reserve})
	if int(q["balance"])<int(q["reserve"]) or int(game.economy.resources["parts"])<int(q["parts"]):
		q["error"] = "설정한 예비금 또는 필요한 부품이 부족합니다."
	return q

func apply_civil_investment_terms(economy, port: Dictionary, q: Dictionary) -> bool:
	if q.is_empty() or economy.gold<int(q["cash"]) or int(economy.resources["parts"])<int(q["parts"]):
		return false
	economy.gold -= int(q["cash"])
	economy.consume("parts",int(q["parts"]))
	port[q["field"]] = int(q["next"])
	return true

func confirm_civil_investment(game, approved: Dictionary) -> bool:
	var q := civil_investment_quote(game,int(approved.get("id",-1)),str(approved.get("kind","")))
	return q==approved and not q.has("error") and invest(game,int(q["id"]),str(q["kind"]))

func defense_cost(game,port:Dictionary) -> int:
	return (35 if game.strategic_balance_enabled else 60)*(int(port.get("fort",0))+1)

func has_monthly_defense(game,id:int) -> bool:
	return game.strategic_balance_enabled and id>=0 and id<game.ports.size() and game.ports[id]["owner"]==game.side and int(game.ports[id].get("fort",0))>0 and int(used.get(str(id),0))==game.turn and int(used.get("fortify/"+str(id),0))==game.turn

func invest(game, port_id: int, kind: String) -> bool:
	if game.battle_active or port_id < 0 or port_id >= game.ports.size() or used.get(str(port_id), 0) == game.turn:
		return false
	var port: Dictionary = game.ports[port_id]
	if port["owner"] != game.side:
		return false
	if CIVIL_INVESTMENTS.has(kind):
		if not apply_civil_investment_terms(game.economy,port,civil_investment_terms(game.economy,port,kind)):
			return false
	elif kind=="port":
		if not game.economy.develop(port, kind):
			return false
	elif kind == "defense":
		var fort: int = int(port.get("fort", 0))
		var cost:int=defense_cost(game,port)
		if fort >= 3 or game.economy.gold < cost:
			return false
		game.economy.gold -= cost
		port["fort"] = fort + 1
		if game.strategic_balance_enabled:used["fortify/"+str(port_id)]=game.turn
	elif CIVIL_PROGRAMS.has(kind):
		var quote := civil_program_quote(game,port_id,kind)
		if quote.has("error"):
			return false
		game.economy.gold -= int(quote["cash"])
		game.economy.consume("food",int(quote["food"]))
		game.economy.consume("parts",int(quote["parts"]))
		port["morale"] = quote["morale"]
		port["order"] = quote["order"]
		if not civil.has(port_id):
			civil.append(port_id)
	elif kind == "civil":
		if game.economy.gold < 50:
			return false
		game.economy.gold -= 50
		port["order"] = mini(100, int(port["order"]) + 10)
		port["morale"] = mini(100, int(port["morale"]) + 5)
		if not civil.has(port_id):
			civil.append(port_id)
	else:
		return false
	used[str(port_id)] = game.turn
	return true

func civil_affinity(game, host: String) -> int:
	var relation: String = game.diplomacy.relation(game.side,host)
	var legacy: bool = game.trade.legacy_opening
	var starting: String = Scenario.opening_relation(game.side,host,game.year,legacy)
	return int({"ally":65,"peace":10,"truce":-20,"war":-75}.get(relation,0)) + (12 if treaties.has(host) else 0) - (30 if starting=="war" and relation=="peace" else 0)

func active_civil_access(game, id: int) -> bool:
	if id<0 or id>=game.ports.size():
		return false
	var agreement: Dictionary = civil_access.get(str(id),{})
	var owner: String = game.ports[id]["owner"]
	return not agreement.is_empty() and agreement["owner"]==owner and int(agreement["until"])>game.turn and game.diplomacy.relation(game.side,owner)=="peace"

func reconcile_civil_access(game) -> void:
	for key: String in civil_access.keys():
		if not active_civil_access(game,int(key)):
			civil_access.erase(key)

func civil_mediator_available(game, host: String, mediator: String) -> bool:
	return mediator != game.side and mediator != host and game.ai.economies.has(mediator) and game.trade.treasury.has(mediator) \
		and game.diplomacy.relation(game.side,mediator) in ["peace","ally"] and civil_affinity(game,mediator)>=CIVIL_AFFINITY_MIN \
		and game.diplomacy.relation(mediator,host) in ["peace","ally"]

func civil_access_quote(game, id: int, supply: bool = false, mediator: String = "") -> Dictionary:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or id<0 or id>=game.ports.size():
		return {"error":"현재 민간 협정을 진행할 수 없습니다."}
	var owner: String = game.ports[id]["owner"]
	if owner==game.side or not game.participants.has(owner) or not game.trade.treasury.has(owner) or game.diplomacy.relation(game.side,owner)!="peace":
		return {"error":"평화 관계인 다른 참가국의 항구만 이용할 수 있습니다."}
	var active := active_civil_access(game,id)
	var affinity := civil_affinity(game,owner)
	if (supply and not active) or (not supply and active):
		return {"error":"유효한 협정이 필요합니다." if supply else "이미 유효한 협정입니다."}
	if not mediator.is_empty() and (supply or not civil_mediator_available(game,owner,mediator)):
		return {"error":"주선국이 양쪽과 협의할 수 없습니다."}
	if not supply and affinity<CIVIL_AFFINITY_MIN and mediator.is_empty():
		return {"error":"우호도 %d: %d 이상이 필요합니다." % [affinity,CIVIL_AFFINITY_MIN]}
	if supply and (civil_supply_turn==game.turn or int(game.economy.resources["food"])>=9999):
		return {"error":"이번 턴 보급을 이미 받았거나 식량 창고가 가득 찼습니다."}
	var fee := CIVIL_SUPPLY_FEE if supply else CIVIL_ACCESS_FEE+(0 if mediator.is_empty() else CIVIL_MEDIATION_FEE)
	var reserve: int = game.trade.cash_reserve
	if int(game.economy.gold)-fee<reserve:
		return {"error":"설정한 예비 자금 %d백만을 남겨야 합니다." % reserve}
	var quote := {"port":id,"side":game.side,"owner":owner,"turn":game.turn,"fee":fee,"supply":supply,
		"food":CIVIL_SUPPLY_FOOD if supply else 0,"affinity":affinity,"reserve":reserve,
		"until":int(civil_access[str(id)]["until"]) if supply else game.turn+CIVIL_ACCESS_TURNS}
	if not mediator.is_empty(): quote["mediator"]=mediator
	return quote

func confirm_civil_access(game, quote: Dictionary) -> bool:
	var id := int(quote.get("port",-1))
	var supply := bool(quote.get("supply",false))
	var mediator := str(quote.get("mediator",""))
	var expected := civil_access_quote(game,id,supply,mediator)
	if expected.has("error") or expected!=quote:
		return false
	game.economy.gold -= int(expected["fee"])
	game.trade.treasury[expected["owner"]] += int(expected["fee"])-(0 if mediator.is_empty() else CIVIL_MEDIATION_FEE)
	if not mediator.is_empty():
		game.trade.treasury[mediator] += CIVIL_MEDIATION_FEE
	if supply:
		civil_supply_turn = game.turn
		game.economy.resources["food"] += CIVIL_SUPPLY_FOOD
	else:
		civil_access[str(id)] = {"owner":expected["owner"],"until":expected["until"]}
	game.neutral_harbor.note_civil_payment(game.turn,supply,int(expected["fee"]),int(expected["food"]))
	return true

func restore_civil_access(game, raw: Variant) -> void:
	civil_access.clear()
	civil_supply_turn = 0
	if not raw is Dictionary:
		return
	var last: Variant = raw.get("last_supply",0)
	if (last is int or last is float) and last==int(last) and last>=0 and last<=game.turn:
		civil_supply_turn = int(last)
	var agreements: Variant = raw.get("agreements",{})
	if not agreements is Dictionary:
		return
	for key: Variant in agreements:
		if not key is String or not key.is_valid_int() or str(int(key))!=key:
			continue
		var id := int(key)
		var item: Variant = agreements[key]
		if id<0 or id>=game.ports.size() or not item is Dictionary:
			continue
		var owner: Variant = item.get("owner","")
		var until: Variant = item.get("until",0)
		if owner!=game.side and game.participants.has(owner) and (until is int or until is float) and until==int(until) and until>game.turn and until<=game.turn+CIVIL_ACCESS_TURNS:
			civil_access[key] = {"owner":owner,"until":int(until)}
	reconcile_civil_access(game)

func treaty_blocker(game, partner: String) -> String:
	if game.battle_active:
		return "battle_active"
	if partner == game.side or not game.participants.has(partner):
		return "trade_partner"
	if not game.diplomacy.relation(game.side,partner) in ["peace","ally","truce"]:
		return "trade_relation"
	if treaties.has(partner):
		return "treaty_exists"
	return "treaty_cash" if game.economy.gold < 30 else ""

func treaty_quote(game, partner: String) -> Dictionary:
	return {"partner":partner,"turn":game.turn,"relation":game.diplomacy.relation(game.side,partner),"cost":30,"balance":int(game.economy.gold)-30,
		"reserve":int(game.trade.cash_reserve),"blocker":treaty_blocker(game,partner)}

func confirm_treaty(game, expected: Dictionary) -> bool:
	var actual := treaty_quote(game,str(expected.get("partner","")))
	return actual==expected and str(actual["blocker"]).is_empty() and treaty(game,str(actual["partner"]))

func treaty(game, partner: String) -> bool:
	if not treaty_blocker(game,partner).is_empty():
		return false
	game.economy.gold -= 30
	treaties.append(partner)
	treaty_turns[partner]=game.turn
	return true

# Historical availability uses the source roster's exclusive end year.
static func person_entry(person: String, side: String, year: int, month: int = 0) -> Dictionary:
	return NationalStaff.entry(person,side,year,month)

# Field assignments are regular-campaign slots, separate from the unsaved trial.
func field_role(game, slot: String) -> String:
	var tokens := slot.split(":")
	if tokens.size() != 3 or not tokens[1].is_valid_int() or str(int(tokens[1]))!=tokens[1]:
		return ""
	var id := int(tokens[1])
	if tokens[0]=="fleet" and tokens[2] in ["admiral","deputy"] and id>=0:
		var fleet: Dictionary = game.naval.find_fleet(id)
		if fleet.get("side","")==game.side and not fleet.get("ships",[]).is_empty():
			return tokens[2]
	if tokens[0]=="port" and tokens[2]=="administrator" and id>=0 and id<game.ports.size() and game.ports[id]["owner"]==game.side:
		return tokens[2]
	return ""

func field_candidate(game, slot: String, person: String) -> bool:
	var role := field_role(game,slot)
	var entry := person_entry(person,game.side,game.current_date()[0],game.current_date()[1])
	return not entry.is_empty() and role!="" and (role=="administrator" or not bool(entry.get("civilian",entry.get("expertise","") in ["finance","administration","diplomacy"])))

func field_person(game, slot: String) -> String:
	var person: String = field_postings.get(slot,"")
	return person if not person.is_empty() and field_candidate(game,slot,person) else ""

func _field_occupied(game, person: String) -> bool:
	for slot: String in field_postings:
		if field_person(game,slot)==person:
			return true
	return false

func post_field(game, slot: String, person: String) -> bool:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or field_role(game,slot).is_empty() or int(posting_turns.get(slot,0))==game.turn:
		return false
	var previous := field_person(game,slot)
	if previous==person:
		return false
	if person.is_empty():
		field_postings.erase(slot)
	else:
		if not field_candidate(game,slot,person) or _field_occupied(game,person) or person in appointments.values():
			return false
		field_postings[slot] = person
	posting_turns[slot] = game.turn
	return true

func begin_education(game, person: String) -> bool:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or not education.is_empty() or graduates.has(person) or game.economy.gold<EDUCATION_COST:
		return false
	if person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0).is_empty():
		return false
	game.economy.gold -= EDUCATION_COST
	education = {"person":person,"ready":game.turn+EDUCATION_TURNS}
	return true

func finish_personnel_turn(game) -> void:
	for slot: String in field_postings.keys():
		if field_person(game,slot).is_empty():
			field_postings.erase(slot)
	posting_turns.clear()
	if not education.is_empty() and int(education["ready"])<=game.turn:
		var person: String = education["person"]
		if not person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0).is_empty():
			graduates[person] = true
		education.clear()

# Optional civilian career information within the existing save. Game months only.
func service_months(game,person: String) -> int:
	return clampi(int(used.get("service/"+person,0)),0,mini(5,game.turn-1))

func record_admin_month(game) -> void:
	for slot: String in field_postings:
		if slot.begins_with("port:"):
			var person := field_person(game,slot)
			if not person.is_empty():
				used["service/"+person] = mini(5,service_months(game,person)+1)

func career_offer(game,person: String,kind: String) -> Dictionary:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0).is_empty():
		return {}
	var months := service_months(game,person)
	var medal := clampi(int(used.get("medal/"+person,0)),0,2)
	if kind=="medal":
		if medal>=2 or months<(2 if medal==0 else 5) or used.get("career_medal",0)==game.turn:
			return {}
	elif kind not in ["civil","finance"] or months<2 or not graduates.has(person) or int(used.get("focus/"+person,0))!=0:
		return {}
	var cost := (25 if medal==0 else 45) if kind=="medal" else 30
	if game.economy.gold-cost<game.trade.cash_reserve:
		return {}
	return {"kind":kind,"person":person,"turn":game.turn,"cost":cost,"medal":medal,"balance":game.economy.gold-cost,"reserve":game.trade.cash_reserve}

func confirm_career(game,q: Dictionary) -> bool:
	if q.is_empty() or q!=career_offer(game,str(q.get("person","")),str(q.get("kind",""))):
		return false
	var person: String = q["person"]
	if q["kind"]=="medal":
		used["medal/"+person] = int(q["medal"])+1
		used["career_medal"] = game.turn
	else:
		used["focus/"+person] = 1 if q["kind"]=="finance" else 2
	game.economy.gold -= int(q["cost"])
	return true

func incoming_offer(game) -> Dictionary:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or game.turn<3 or game.turn%3!=0 or used.get("incoming",0)==game.turn:
		return {}
	var best := {}
	for partner: String in game.participants:
		if partner==game.side or not game.ports.any(func(p):return p["owner"]==partner):
			continue
		var relation: String = game.diplomacy.relation(game.side,partner)
		var offer := {}
		if relation=="truce":
			var terms := settlement_quote(game,partner,"peace")
			if not terms.has("error"):
				offer={"kind":"peace","cost":terms["cost"],"terms":terms,"score":100+int(terms["response"])}
		elif relation in ["ally","peace"] and not treaties.has(partner):
			var affinity:int=civil_affinity(game,partner)
			var diplomatic_bonus:=0
			var adviser:=""
			if game.staff_council_enabled and game.ai.staff_enabled and game.ai.economies.has(partner):
				adviser=str(game.ai.staff_cabinets.get(partner,{}).get("diplomacy",""))
				if game.ai.economies[partner].policy=="trade" and NationalStaff.allowed(adviser,partner,game.current_date(),"diplomacy"):
					diplomatic_bonus=3 # Game policy preference, not a historical affinity claim.
			if affinity+diplomatic_bonus>=10:
				offer={"kind":"trade","cost":30,"score":affinity+diplomatic_bonus}
				if diplomatic_bonus>0:offer["staff_context"]={"person":adviser,"policy":"trade"}
		if offer.is_empty():
			continue
		if best.is_empty() or offer["score"]>best["score"] or (offer["score"]==best["score"] and partner<best["partner"]):
			best=offer
			best["partner"]=partner
			best["turn"]=game.turn
			best["balance"]=game.economy.gold-int(best["cost"])
			best["reserve"]=game.trade.cash_reserve
	return best

func answer_incoming(game,q: Dictionary,accept: bool) -> bool:
	if q.is_empty() or q!=incoming_offer(game):
		return false
	if accept:
		if int(q["balance"])<int(q["reserve"]) or used.get("diplomacy",0)==game.turn:
			return false
		var ok := confirm_settlement(game,q["terms"]) if q["kind"]=="peace" else treaty(game,str(q["partner"]))
		if not ok:
			return false
		used["diplomacy"]=game.turn
	used["incoming"]=game.turn
	return true

func administrator_income(game) -> int:
	var bonus_cash := 0
	for slot: String in field_postings:
		if not slot.begins_with("port:"):
			continue
		var person := field_person(game,slot)
		if not person.is_empty():
			var months := service_months(game,person)
			var medal := clampi(int(used.get("medal/"+person,0)),0,int(months>=2)+int(months>=5))
			bonus_cash += (2 if graduates.has(person) else 1)+medal+int(graduates.has(person) and months>=2 and used.get("focus/"+person,0)==1)
	return bonus_cash

# Optional saved data is never allowed to invalidate or alter an old campaign.
func restore_field_personnel(game, raw: Variant) -> void:
	field_postings.clear()
	posting_turns.clear()
	education.clear()
	graduates.clear()
	if not raw is Dictionary:
		return
	var people: Variant = raw.get("graduates",{})
	if people is Dictionary and people.size()<=ROSTER.data["people"].size():
		for person in people:
			if person is String and people[person]==true and not person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0).is_empty():
				graduates[person] = true
	var seats: Variant = raw.get("postings",{})
	if seats is Dictionary and seats.size()<=game.ports.size()+game.naval.fleets.size()*2:
		for slot in seats:
			if slot is String and seats[slot] is String and field_candidate(game,slot,seats[slot]) and not _field_occupied(game,seats[slot]) and not seats[slot] in appointments.values():
				field_postings[slot] = seats[slot]
	var locks: Variant = raw.get("locks",{})
	if locks is Dictionary and locks.size()<=game.ports.size()+game.naval.fleets.size()*2:
		for slot in locks:
			if slot is String and locks[slot]==game.turn and not field_role(game,slot).is_empty():
				posting_turns[slot] = game.turn
	var course: Variant = raw.get("education",{})
	if course is Dictionary and course.get("person") is String and not graduates.has(course["person"]):
		var ready: Variant = course.get("ready")
		if (ready is int or ready is float) and (ready==game.turn+1 or ready==game.turn+2) and not person_entry(course["person"],game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0).is_empty():
			education = {"person":course["person"],"ready":int(ready)}

func assign(game, person: String, role: String) -> bool:
	if game.battle_active or not (ROLES.has(role) or role in ADVISORY_ROLES) or used.get("appointment",0) == game.turn:
		return false
	if person.is_empty():
		if not appointments.has(role):
			return false
		appointments.erase(role)
	else:
		if not NationalStaff.allowed(person,game.side,game.current_date(),role) or appointments.get(role,"") == person or _field_occupied(game,person):
			return false
		for existing in appointments.keys():
			if appointments[existing] == person:
				appointments.erase(existing)
		appointments[role] = person
	used["appointment"] = game.turn
	return true

func bonus(game, role: String) -> int:
	if not ROLES.has(role):
		return 0
	var person: String = appointments.get(role,"")
	var entry: Dictionary = person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0)
	if entry.is_empty():
		return 0
	return clampi(int(entry.get(ROLES[role],0))/20 + int(staff.get(person,0)) + int(graduates.has(person)),0,8)

func promote(game, person: String) -> bool:
	var eligible: bool = not person_entry(person,game.side,game.current_date()[0],game.current_date()[1] if game.staff_council_enabled else 0).is_empty()
	if game.battle_active or not eligible or game.economy.gold < 80 or int(staff.get(person, 0)) >= 3:
		return false
	game.economy.gold -= 80
	staff[person] = int(staff.get(person, 0)) + 1
	return true

func intelligence_operation(game, partner: String, kind: String, other: String = "") -> bool:
	if game.battle_active or partner == game.side or not game.participants.has(partner) or not kind in ["recon", "counterintelligence", "break_alliance", "provoke", "coup"] or game.economy.gold < 25 or used.get("intel", 0) == game.turn:
		return false
	var covert: bool = kind in ["break_alliance", "provoke", "coup"]
	var cost: int = int({"break_alliance": 80, "provoke": 100, "coup": 120}.get(kind,25))
	if game.economy.gold < cost:
		return false
	if covert and (not game.alternate_history or game.diplomacy.relation(game.side, partner) != "war"):
		return false
	if kind in ["break_alliance", "provoke"]:
		if other == partner or other == game.side or not game.participants.has(other) or game.diplomacy.relation(game.side, other) != "war":
			return false
		var relation: String = game.diplomacy.relation(partner, other)
		if kind == "break_alliance" and relation != "ally":
			return false
		if kind == "provoke" and relation != "peace":
			return false
	elif kind == "coup":
		var home: int = int(preload("res://data/world_registry.json").data["homes"][partner])
		if game.ports[home]["owner"] != partner or int(cabinet.get(partner, 0)) > game.turn:
			return false
	game.economy.gold -= cost
	used["intel"] = game.turn
	var report: Dictionary = {"turn": game.turn, "target": partner, "kind": kind, "other": other}
	if covert:
		var chance: int = int({"break_alliance": 35, "provoke": 30, "coup": 25}[kind])
		chance += int({"easy": 5,"normal":0,"hard":-5,"expert":-10}.get(game.ai.difficulty,0))
		chance += bonus(game,"intelligence")
		report["chance"] = chance
		report["success"] = randi_range(1,100) <= chance
		if report["success"]:
			if kind == "coup":
				cabinet[partner] = game.turn + 4
			else:
				game.diplomacy.change(partner, other, "peace" if kind == "break_alliance" else "war")
	if kind == "recon":
		report["fleet_count"] = 0
		for fleet in game.naval.fleets:
			if fleet["side"] == partner:
				report["fleet_count"] += 1
	intelligence.append(report)
	return true

func snapshot() -> Dictionary:
	var actual_treaty_turns:Dictionary={}
	for peer:String in treaty_turns:
		if treaties.has(peer):actual_treaty_turns[peer]=treaty_turns[peer]
	return {"treaties": treaties, "treaty_turns":actual_treaty_turns, "civil": civil, "staff": staff, "appointments": appointments, "intelligence": intelligence, "used": used, "cabinet": cabinet, "armistices": armistices, "civil_access":{"agreements":civil_access,"last_supply":civil_supply_turn}, "personnel": {"postings":field_postings,"locks":posting_turns,"education":education,"graduates":graduates}}.duplicate(true)

func restore(data: Dictionary) -> void:
	treaties = data.get("treaties", []).duplicate(true)
	treaty_turns.clear()
	var dates:Variant=data.get("treaty_turns",{})
	if dates is Dictionary:
		for peer:Variant in dates:
			var v:Variant=dates[peer]
			if peer is String and treaties.has(peer) and (v is int or v is float) and is_finite(float(v)) and v==int(v) and int(v)>0 and int(v)<=1000000:treaty_turns[peer]=int(v)
	# JSON numeric IDs may restore as floats. Keep the actual recorded port
	# identities canonical so a saved civil investment still counts at victory.
	civil = []
	var saved_civil: Variant=data.get("civil",[])
	if saved_civil is Array:
		for id: Variant in saved_civil:
			if (id is int or id is float) and is_finite(float(id)) and id==int(id) and id>=0 and id<=1000000 and not civil.has(int(id)):
				civil.append(int(id))
	staff = data.get("staff", {}).duplicate(true)
	appointments = data.get("appointments", {}).duplicate(true)
	intelligence = data.get("intelligence", []).duplicate(true)
	used = data.get("used", {}).duplicate(true)
	cabinet = data.get("cabinet", {}).duplicate(true)
	armistices = data.get("armistices", {}).duplicate(true)

# Common offer for staffed regular campaigns. Existing alliances and old
# non-staffed saves are not rewritten. No random rolls or automatic treaty.
func alliance_quote(game,partner:String) -> Dictionary:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or partner==game.side or not game.participants.has(partner) or not game.trade.treasury.has(partner):return {"error":"현재 협상할 상대가 아닙니다."}
	var relation:String=game.diplomacy.relation(game.side,partner)
	if relation not in ["peace","truce"]:return {"error":"평화 또는 휴전 관계에서만 동맹 제안을 검토합니다."}
	if used.get("diplomacy",0)==game.turn:return {"error":"이번 달 외교 명령을 이미 집행했습니다."}
	if int(treaty_turns.get(partner,0))==game.turn:return {"error":"새 통상협정의 성과를 다음 달에 확인한 뒤 동맹을 검토하세요."}
	if not game.ports.any(func(p):return p["owner"]==partner):return {"error":"상대국이 현재 운영하는 항구가 없습니다."}
	var common:Array[String]=[]
	var shared:Array[String]=[]
	var conflict:Array[String]=[]
	for third:String in game.participants:
		if third in [game.side,partner]:continue
		var ours:String=game.diplomacy.relation(game.side,third)
		var theirs:String=game.diplomacy.relation(partner,third)
		if ours=="war" and theirs=="war":common.append(third)
		if ours=="ally" and theirs=="ally":shared.append(third)
		if (ours=="ally" and theirs=="war") or (ours=="war" and theirs=="ally"):conflict.append(third)
	var delivered:int=0
	for i:int in range(mini(game.trade.routes.size(),game.trade.last.size())):
		if game.trade.routes[i].get("partner")==partner:
			delivered+=maxi(0,int(game.trade.last[i].get("amount",0)))
	if game.strategic_balance_enabled:
		for item:Dictionary in game.StrategicBalance.export_report(game,game.last_settlement_record()):
			if item["peer"]==partner:delivered+=int(item["amount"])
	var initial:String=Scenario.opening_relation(game.side,partner,game.year,game.trade.legacy_opening)
	var historical:bool=not game.alternate_history
	var treaty_live:bool=treaties.has(partner)
	var response:int=(10 if relation=="peace" else -20)+(12 if treaty_live else 0)+(15 if delivered>0 else 0)+mini(2,common.size())*16+mini(2,shared.size())*10+(20 if initial=="ally" else (-30 if initial=="war" else 0))+clampi(int(bonus(game,"diplomacy"))*4,0,8)-mini(4,conflict.size())*25
	var minimum:int=44 if historical else 32
	var personality:Dictionary=game.ai.trait_profile(game,partner)
	minimum+=int(personality["alliance_min"])
	var reason:String="accepted"
	if not conflict.is_empty():reason="third_conflict"
	elif historical and initial=="war":reason="historical_adversary"
	elif historical and not treaty_live and initial!="ally":reason="treaty_required"
	elif response<minimum:reason="insufficient_interest"
	var accepted:bool=reason=="accepted"
	var count:int=0
	for port:Dictionary in game.ports:
		if port["owner"]==partner:count+=1
	# Larger diplomatic commitments need a larger payment; refusal costs no money.
	var fee:int=clampi(80-floori(float(response-minimum)/2.0)+count*2,45,150)
	var cost:int=fee if accepted else 0
	var quote:Dictionary={"peer":partner,"turn":game.turn,"relation":relation,"initial":initial,"treaty":treaty_live,"delivered":delivered,
		"common":common,"shared":shared,"conflict":conflict,"response":response,"minimum":minimum,"reason":reason,"accepted":accepted,
		"fee":fee,"cost":cost,"balance":game.economy.gold-cost,"reserve":game.trade.cash_reserve}
	if game.ai.traits_enabled:quote["personality"]=personality["label"]
	if accepted and int(quote["balance"])<int(quote["reserve"]):quote["error"]="수락 조건은 충족하지만 협정비를 지불하면 예비금이 부족합니다."
	return quote

# Success means a proposal was processed; a recorded decline consumes the
# diplomatic opportunity, never funds or fabricated relationship/goal changes.
func confirm_alliance(game,q:Dictionary) -> bool:
	if q.is_empty() or q.has("error") or alliance_quote(game,str(q.get("peer","")))!=q:return false
	var peer:String=q["peer"]
	var before:Dictionary=game.monthly_snapshot()
	var goals:Dictionary=game._council_goal_snapshot()
	if q["accepted"]:
		if not game.diplomacy.change(game.side,peer,"ally"):return false
		game.economy.gold-=int(q["cost"])
		game.trade.treasury[peer]=int(game.trade.treasury[peer])+int(q["cost"])
		armistices.erase(peer)
		reconcile_civil_access(game)
	used["diplomacy"]=game.turn
	var actual:Dictionary=game._council_goal_snapshot()
	var changes:Array[Dictionary]=[]
	for name:String in actual:
		if goals.has(name) and actual[name]["target"]==goals[name]["target"] and actual[name]["actual"]!=goals[name]["actual"]:
			changes.append({"name":name,"before":goals[name]["actual"],"after":actual[name]["actual"],"target":actual[name]["target"]})
	var evidence:Dictionary={"peer":peer,"accepted":q["accepted"],"reason":q["reason"],"response":q["response"],"minimum":q["minimum"],"conflict":q["conflict"].duplicate(),"cost":q["cost"]}
	game.record_council_dispatch("동맹 제안 · "+peer,"동맹 수락 · 실제 관계 변경" if q["accepted"] else "동맹 거절 · 비용 차감 없음",before,{"role":"diplomacy","expected":"상대 수락 및 실제 목표 평가","goal_checked":true,"goals":changes,"alliance":evidence})
	return true

func negotiate(game, partner: String, relation: String) -> bool:
	if game.battle_active or partner == game.side or not game.participants.has(partner) or used.get("diplomacy", 0) == game.turn:
		return false
	if relation=="ally" and game.staff_council_enabled:
		var q:=alliance_quote(game,partner)
		return not q.has("error") and q.get("accepted",false) and confirm_alliance(game,q)
	var current: String = game.diplomacy.relation(game.side, partner)
	if relation == "extend":
		var remaining: int = int(armistices.get(partner,0)) - game.turn
		if current != "truce" or remaining < 1 or remaining > 3 or game.economy.gold < 45:
			return false
		game.economy.gold -= 45
		armistices[partner] = game.turn + 6
		used["diplomacy"] = game.turn
		return true
	if current == relation or not relation in ["war", "peace", "ally", "truce", "neutral"]:
		return false
	if relation == "ally" and not current in ["peace", "truce"]:
		return false
	if relation == "truce" and current != "war":
		return false
	var cost: int = 0 if relation == "war" else 40
	if game.economy.gold < cost or not game.diplomacy.change(game.side, partner, relation):
		return false
	reconcile_civil_access(game)
	game.economy.gold -= cost
	used["diplomacy"] = game.turn
	if relation == "truce":
		armistices[partner] = game.turn + 6
	else:
		armistices.erase(partner)
	return true

# Deterministic opponent decision derived from save-visible game facts. No random re-roll.
func settlement_quote(game, partner: String, command: String) -> Dictionary:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or partner==game.side or not game.participants.has(partner) or not game.trade.treasury.has(partner) or not command in ["extend","peace"]:
		return {"error":"협상 상대와 제안을 선택하세요."}
	var remaining := int(armistices.get(partner,0))-int(game.turn)
	var trust := civil_affinity(game,partner)+12*(1 if treaties.has(partner) else 0)
	var response := trust+int(bonus(game,"diplomacy"))*4
	var cost := clampi(45-ceili(response/4.0),30,60) if command=="extend" else clampi(110-ceili(response/2.0),65,150)
	var q := {"partner":partner,"command":command,"turn":game.turn,"remaining":remaining,"cost":cost,
		"response":response,"minimum":-30 if command=="extend" else -12,"reserve":game.trade.cash_reserve,
		"balance":int(game.economy.gold)-cost,"until":game.turn+6 if command=="extend" else 0}
	if not game.alternate_history and game.goal.get("mode","national")!="world":
		q["error"] = "역사 모드의 진영 유지 규칙으로 이 협상을 진행할 수 없습니다."
	elif not game.ports.any(func(port): return port["owner"]==partner):
		q["error"] = "상대국이 운영하는 항구가 없습니다."
	elif game.diplomacy.relation(game.side,partner)!="truce" or remaining<1:
		q["error"] = "만료일이 기록된 유효한 휴전이 필요합니다."
	elif command=="extend" and remaining>3:
		q["error"] = "휴전이 3턴 이하 남았을 때만 갱신할 수 있습니다."
	elif used.get("diplomacy",0)==game.turn:
		q["error"] = "이번 턴 외교 명령을 이미 집행했습니다."
	elif response<int(q["minimum"]):
		q["error"] = "상대가 현재 제안을 거절합니다. 자금은 차감되지 않습니다."
	elif int(q["balance"])<int(q["reserve"]):
		q["error"] = "협정비를 지불하면 예비 자금이 부족합니다."
	return q

func confirm_settlement(game, quote: Dictionary) -> bool:
	var q := settlement_quote(game,str(quote.get("partner","")),str(quote.get("command","")))
	if q.has("error") or q!=quote:
		return false
	var partner: String = q["partner"]
	if q["command"]=="peace":
		if not game.diplomacy.change(game.side,partner,"peace"):
			return false
		armistices.erase(partner)
	else:
		armistices[partner] = q["until"]
	game.economy.gold -= int(q["cost"])
	# The offer states this as a payment to the other side, not a fee sink.
	game.trade.treasury[partner] = int(game.trade.treasury[partner])+int(q["cost"])
	used["diplomacy"] = game.turn
	reconcile_civil_access(game)
	return true

# Only armistices negotiated in Godot are timed; older saves are not assigned invented dates.
func expire_armistices(game) -> void:
	for partner in armistices.keys():
		if game.diplomacy.relation(game.side,partner) != "truce":
			armistices.erase(partner)
		elif int(armistices[partner]) <= game.turn:
			game.diplomacy.change(game.side,partner,"war")
			armistices.erase(partner)
