extends RefCounted
const ROSTER = preload("res://data/naval_roster.json")
const WORLD = preload("res://data/world_registry.json")
var reports: Array = []

func strength(fleet: Dictionary, ships: Dictionary) -> float:
	var total: float = 0.0
	for key in fleet["ships"]:
		var ship: Dictionary = ships[key]
		if ship["hp"] <= 0:
			continue
		var spec: Dictionary = ROSTER.data["ships"][key]
		var readiness: float = 1.0 + (float(ship.get("xp",20))-20.0)*0.002 + (float(ship.get("morale",75))-75.0)*0.002 - float(ship.get("fatigue",0))*0.002
		total += (float(spec["len"]) + float(spec["armor"])) * float(ship["hp"]) / float(ship["max_hp"]) * clampf(readiness,0.65,1.25)
	return total * (0.5 + float(fleet["supply"]) / 200.0)

func engage(attacker_id: int, defender_id: int, side: String, turn: int, naval, diplomacy, economy, loss_cap: int = 0) -> Dictionary:
	# Only the two explicit trial command packages are accepted. Old callers
	# keep the original resolver and the original logging format.
	if loss_cap not in [0,10,25]:
		return {}
	var attacker: Dictionary = naval.find_fleet(attacker_id)
	var defender: Dictionary = naval.find_fleet(defender_id)
	if attacker.is_empty() or defender.is_empty() or attacker_id == defender_id or attacker["side"] != side or attacker["used"] == turn or attacker["supply"] < 10 or diplomacy.relation(side, defender["side"]) != "war":
		return {}
	var adjacent: bool = attacker["port"] == defender["port"]
	for edge in WORLD.data["edges"]:
		if (int(edge[0]) == attacker["port"] and int(edge[1]) == defender["port"]) or (int(edge[1]) == attacker["port"] and int(edge[0]) == defender["port"]):
			adjacent = true
			break
	var a: float = strength(attacker, naval.ships)
	var b: float = strength(defender, naval.ships)
	if not adjacent or a <= 0 or b <= 0 or not economy.consume("oil", 2):
		return {}
	var damage_a: int = maxi(1, roundi(120.0 * b / (a + b)))
	var damage_b: int = maxi(1, roundi(120.0 * a / (a + b)))
	if loss_cap>0:
		var total_hp := 0
		var loss := 0
		for key in attacker["ships"]:
			var hp: int = maxi(0,int(naval.ships[key]["hp"]))
			total_hp += hp
			loss += mini(hp,damage_a)
		if loss*100>total_hp*loss_cap:
			# The fleet has already sortied and paid normal fuel. Make withdrawal
			# consume its action too, without exposing the opponent's total strength.
			attacker["supply"] = maxi(0,int(attacker["supply"])-5)
			attacker["used"] = turn
			var limited := {"turn":turn,"action":"delegated_withdrawal","attacker":attacker_id,
				"defender":defender_id,"damage_attacker":0,"damage_defender":0,"loss_cap":loss_cap}
			reports.append(limited)
			return limited
	for key in attacker["ships"]:
		naval.ships[key]["hp"] = maxi(0, int(naval.ships[key]["hp"]) - damage_a)
	for key in defender["ships"]:
		naval.ships[key]["hp"] = maxi(0, int(naval.ships[key]["hp"]) - damage_b)
	attacker["supply"] = maxi(0, int(attacker["supply"]) - 10)
	defender["supply"] = maxi(0, int(defender["supply"]) - 5)
	attacker["used"] = turn
	naval.crew_activity(attacker,20,5)
	naval.crew_activity(defender,20,5)
	var report: Dictionary = {"turn": turn, "attacker": attacker_id, "defender": defender_id, "damage_attacker": damage_a, "damage_defender": damage_b, "attacker_remaining": strength(attacker, naval.ships), "defender_remaining": strength(defender, naval.ships)}
	if loss_cap>0:
		report["action"] = "delegated_engagement"
		report["loss_cap"] = loss_cap
	reports.append(report)
	return report

# Shared check for actual capture and its post-attempt explanation. Do not
# call this from adviser ranking; it inspects defenders hidden on the map.
func capture_blocker(fleet_id: int, destination: int, side: String, turn: int, ports: Array, naval, diplomacy, economy) -> String:
	var fleet: Dictionary = naval.find_fleet(fleet_id)
	if fleet.is_empty() or fleet["side"] != side or destination < 0 or destination >= ports.size() or strength(fleet,naval.ships)<=0:
		return "invalid"
	if fleet["used"] == turn:
		return "used"
	if fleet["supply"] < 25:
		return "supply"
	var port: Dictionary = ports[destination]
	var owner: String = port["owner"]
	if owner == side or (owner != "neutral" and diplomacy.relation(side,owner)!="war"):
		return "relation"
	var adjacent := false
	for edge in WORLD.data["edges"]:
		if (int(edge[0])==fleet["port"] and int(edge[1])==destination) or (int(edge[1])==fleet["port"] and int(edge[0])==destination):
			adjacent = true
			break
	if not adjacent:
		return "range"
	for defender: Dictionary in naval.fleets:
		if defender["port"]==destination and defender["side"]!=side and strength(defender,naval.ships)>0:
			return "defender"
	if strength(fleet,naval.ships)<float(port["size"])*2.0+float(port.get("fort",0))*2.0:
		return "strength"
	if int(economy.resources.get("oil",0))<3:
		return "oil"
	return ""

func capture(fleet_id: int, destination: int, side: String, turn: int, ports: Array, naval, diplomacy, economy) -> bool:
	if not capture_blocker(fleet_id,destination,side,turn,ports,naval,diplomacy,economy).is_empty() or not economy.consume("oil",3):
		return false
	var fleet: Dictionary = naval.find_fleet(fleet_id)
	var port: Dictionary = ports[destination]
	var owner: String = port["owner"]
	port["owner"] = side
	port["damage"] = mini(100, int(port["damage"]) + 15)
	port["order"] = maxi(0, int(port["order"]) - 20)
	fleet["port"] = destination
	fleet["supply"] -= 25
	fleet["used"] = turn
	naval.crew_activity(fleet,15,3)
	reports.append({"turn": turn, "action": "capture", "port": destination, "previous_owner": owner, "side": side})
	return true
