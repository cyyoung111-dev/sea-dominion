extends RefCounted
const Hull = preload("res://scripts/naval/hull_identity.gd")
const Roster = preload("res://data/naval_roster.json")

static func catalog(game, port: int, copies: bool) -> Array[Dictionary]:
	var rows: Array[Dictionary]=[]
	if port<0 or port>=game.ports.size() or game.ports[port]["owner"]!=game.side:
		return rows
	var year: int = game.current_date()[0]
	var industry: int = game.ports[port]["industry"]
	for design: String in Roster.data["ships"]:
		var spec: Dictionary=Roster.data["ships"][design]
		if spec["side"]!=game.side:
			continue
		var years: Array=Roster.data["ship_dates"].get(design,[1939,9999])
		var held: bool=game.naval.ships.has(design)
		var id: String=(game.naval.repeat_identity(design) if copies else "") if held else design
		var state:="ready"
		var ready_turn:=0
		for pending: Dictionary in game.naval.construction:
			if Hull.family(pending["key"])==design:
				ready_turn=int(pending["ready"])
				break
		if year<int(years[0]):
			state="future"
		elif year>int(years[1]):
			state="past"
		elif ready_turn>0:
			state="queued"
		elif industry<int(spec["req"]):
			state="industry"
		elif id.is_empty():
			state="limit" if copies else "owned"
		var cost: Dictionary=game.naval.construction_cost(design)
		rows.append({"design":design,"id":id,"name":spec["name"],"state":state,"held":held,"available_year":int(years[0]),"industry":int(spec["req"]),"queue":ready_turn,
			"due":int(game.turn)+int(spec["len"]),"cost":int(cost["cash"]),"steel":int(cost["steel"]),
			"affordable":game.economy.gold>=int(cost["cash"]) and int(game.economy.resources["steel"])>=int(cost["steel"])})
	return rows

static func earliest(rows: Array[Dictionary]) -> Dictionary:
	var chosen := {}
	for row: Dictionary in rows:
		if row["state"]!="ready" or not row["affordable"]:
			continue
		if chosen.is_empty() or row["due"]<chosen["due"] or (row["due"]==chosen["due"] and row["cost"]<chosen["cost"]):
			chosen=row
	return chosen
