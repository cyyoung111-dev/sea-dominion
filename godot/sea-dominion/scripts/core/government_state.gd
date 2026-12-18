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

func reset() -> void:
	treaties.clear()
	civil.clear()
	staff.clear()
	appointments.clear()
	intelligence.clear()
	used.clear()
	cabinet.clear()
	armistices.clear()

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

func assign(game, person: String, role: String) -> bool:
	if game.battle_active or not ROLES.has(role) or used.get("appointment",0) == game.turn:
		return false
	if person.is_empty():
		if not appointments.has(role):
			return false
		appointments.erase(role)
	else:
		if person_entry(person,game.side,game.current_date()[0]).is_empty() or appointments.get(role,"") == person:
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
	return clampi(int(entry.get(ROLES[role],0))/20 + int(staff.get(person,0)),0,8)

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
	return {"treaties": treaties, "civil": civil, "staff": staff, "appointments": appointments, "intelligence": intelligence, "used": used, "cabinet": cabinet, "armistices": armistices}.duplicate(true)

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
