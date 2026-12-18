extends RefCounted
var treaties: Array = []
var civil: Array = []
const ROSTER = preload("res://data/naval_roster.json")
const ROLES = {"operations":"command", "logistics":"logistics", "intelligence":"intel"}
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

func reset() -> void:
	treaties.clear()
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
	var entry := person_entry(person,game.side,game.current_date()[0]) if not person.is_empty() else {}
	var bonus := clampi(floori(float(entry.get("politics",0))/25.0),0,3)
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

func invest(game, port_id: int, kind: String) -> bool:
	if game.battle_active or port_id < 0 or port_id >= game.ports.size() or used.get(str(port_id), 0) == game.turn:
		return false
	var port: Dictionary = game.ports[port_id]
	if port["owner"] != game.side:
		return false
	if kind in ["commerce", "industry", "port"]:
		if not game.economy.develop(port, kind):
			return false
	elif kind == "defense":
		var fort: int = int(port.get("fort", 0))
		if fort >= 3 or game.economy.gold < 60 * (fort + 1):
			return false
		game.economy.gold -= 60 * (fort + 1)
		port["fort"] = fort + 1
	elif kind == "repair":
		if int(port["damage"]) <= 0 or game.economy.gold < 35 or int(game.economy.resources["parts"]) < 5:
			return false
		game.economy.gold -= 35
		game.economy.consume("parts",5)
		port["damage"] = maxi(0,int(port["damage"])-25)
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

func treaty(game, partner: String) -> bool:
	if not treaty_blocker(game,partner).is_empty():
		return false
	game.economy.gold -= 30
	treaties.append(partner)
	return true

# Historical availability uses the source roster's exclusive end year.
static func person_entry(person: String, side: String, year: int) -> Dictionary:
	for entry in ROSTER.data["people"]:
		if entry["en"] != person or entry["side"] != side:
			continue
		var born: int = int(ROSTER.data["birth_years"].get(person, 0))
		var dates: Array = ROSTER.data["person_dates"].get(person,[born,9999])
		if year >= maxi(int(dates[0]), born + 18) and year < int(dates[1]):
			return entry
	return {}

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
	var entry := person_entry(person,game.side,game.current_date()[0])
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
	if person_entry(person,game.side,game.current_date()[0]).is_empty():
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
		if not person_entry(person,game.side,game.current_date()[0]).is_empty():
			graduates[person] = true
		education.clear()

func administrator_income(game) -> int:
	var bonus_cash := 0
	for slot: String in field_postings:
		if not slot.begins_with("port:"):
			continue
		var person := field_person(game,slot)
		if not person.is_empty():
			bonus_cash += 2 if graduates.has(person) else 1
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
			if person is String and people[person]==true and not person_entry(person,game.side,game.current_date()[0]).is_empty():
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
		if (ready is int or ready is float) and (ready==game.turn+1 or ready==game.turn+2) and not person_entry(course["person"],game.side,game.current_date()[0]).is_empty():
			education = {"person":course["person"],"ready":int(ready)}

func assign(game, person: String, role: String) -> bool:
	if game.battle_active or not ROLES.has(role) or used.get("appointment",0) == game.turn:
		return false
	if person.is_empty():
		if not appointments.has(role):
			return false
		appointments.erase(role)
	else:
		if person_entry(person,game.side,game.current_date()[0]).is_empty() or appointments.get(role,"") == person or _field_occupied(game,person):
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
	var entry: Dictionary = person_entry(person,game.side,game.current_date()[0])
	if entry.is_empty():
		return 0
	return clampi(int(entry.get(ROLES[role],0))/20 + int(staff.get(person,0)) + int(graduates.has(person)),0,8)

func promote(game, person: String) -> bool:
	var eligible: bool = not person_entry(person,game.side,game.current_date()[0]).is_empty()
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
	return {"treaties": treaties, "civil": civil, "staff": staff, "appointments": appointments, "intelligence": intelligence, "used": used, "cabinet": cabinet, "armistices": armistices, "personnel": {"postings":field_postings,"locks":posting_turns,"education":education,"graduates":graduates}}.duplicate(true)

func restore(data: Dictionary) -> void:
	treaties = data.get("treaties", []).duplicate(true)
	civil = data.get("civil", []).duplicate(true)
	staff = data.get("staff", {}).duplicate(true)
	appointments = data.get("appointments", {}).duplicate(true)
	intelligence = data.get("intelligence", []).duplicate(true)
	used = data.get("used", {}).duplicate(true)
	cabinet = data.get("cabinet", {}).duplicate(true)
	armistices = data.get("armistices", {}).duplicate(true)

func negotiate(game, partner: String, relation: String) -> bool:
	if game.battle_active or partner == game.side or not game.participants.has(partner) or used.get("diplomacy", 0) == game.turn:
		return false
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
	game.economy.gold -= cost
	used["diplomacy"] = game.turn
	if relation == "truce":
		armistices[partner] = game.turn + 6
	else:
		armistices.erase(partner)
	return true

# Only armistices negotiated in Godot are timed; older saves are not assigned invented dates.
func expire_armistices(game) -> void:
	for partner in armistices.keys():
		if game.diplomacy.relation(game.side,partner) != "truce":
			armistices.erase(partner)
		elif int(armistices[partner]) <= game.turn:
			game.diplomacy.change(game.side,partner,"war")
			armistices.erase(partner)
