extends RefCounted
const LEVELS = {"easy": [-2,0,0.60,4,8,1,1], "normal": [0,2,0.65,6,12,1,2], "hard": [1,4,0.70,8,16,2,3], "expert": [2,6,0.75,10,20,2,3]}
var targets: Dictionary = {}
var baseline: Array = []
func initialize(game) -> void:
	var g: Dictionary = game.goal
	var d: Array = LEVELS.get(game.ai.difficulty, LEVELS["normal"])
	var small: bool = g["kind"] in ["small", "neutral"]
	var neutral: bool = g["kind"] == "neutral"
	var own: int = game.owned_count()
	var regional: int = 0
	var friendly: int = 0
	var available: int = 0
	baseline.clear()
	for port in game.ports:
		var allied: bool = port["owner"] == game.side or game.diplomacy.relation(game.side, port["owner"]) == "ally"
		if not allied:
			available += 1
		if int(port["region"]) == int(g["region"]):
			regional += 1
			if allied:
				friendly += 1
		if port["owner"] == game.side:
			baseline.append(port.duplicate(true))
	var net: int = game.economy.monthly_finances(game.ports,game.side,game.naval.lengths(game.side),true)["net"]
	var count: int = game.ports.size()
	var span: int = 12 if count <= 24 else (18 if count <= 70 else 24)
	var expansion: int = mini(available, mini(maxi(1, int(g["growth"]) + int(d[0])), maxi(1, floori(count * 0.16))))
	var desire: int = maxi(ceili(regional * (float(d[2]) if g["kind"] == "major" else float(d[2]) - 0.15)), friendly + mini(1, regional - friendly))
	targets = {"own": maxi(1, ceili(own * (1.0 if neutral else 0.75))) if small else own + expansion, "region": 0 if small else mini(regional, mini(desire, friendly + maxi(1, int(g["growth"]) + int(d[1])))), "turns": span if small else maxi(4, floori(span / 2.0)), "gold": game.economy.gold + maxi(150 if neutral else 80, maxi(0, net) * int(d[4] if neutral else d[3])) if small else 0, "commerce": mini(5, int(game.ports[g["home"]]["commerce"]) + int(d[5])) if small else 0, "neutral": neutral, "program": mini(2 if count <= 24 else 3, int(d[6])) if small else 0}
	if small and game.economy.strategy_balance_v2:
		# Keep the same objective dimensions while requiring sustained progress.
		targets["gold"]=maxi(int(targets["gold"]),game.economy.gold+(150 if neutral else 100)+maxi(0,net)*(12 if neutral else 8))
	var mode: String = g.get("mode", "national")
	if mode == "world":
		g["title"] = "세계 해양패권"
		targets = {"own": count, "region": 0, "turns": span, "gold": 0, "commerce": 0, "neutral": false, "program": 0}
	elif mode == "sea":
		g["title"] = "지역 해양패권"
		targets = {"own": own + expansion, "region": regional, "turns": span, "gold": 0, "commerce": 0, "neutral": false, "program": 0}
	elif mode == "survival":
		g["title"] = "국가 생존 및 발전"
		targets = {"own": maxi(1, own), "region": 0, "turns": span, "gold": game.economy.gold + 150, "commerce": mini(5,int(game.ports[g["home"]]["commerce"]) + 1), "neutral": false, "program": 2}

# The five categories are the original victory rule, not a new score.
# Show the evidence backing each flag; only the opening baseline's retained
# ports count for the first three. The staff flag is promotion, not appointment.
const PROGRAM_LABELS := {"development":"항구 개발","defense":"항만 방어 시설","civil":"민생 사업","trade":"유효한 통상협정","staff":"인물 승진"}

func program_evidence(game) -> Dictionary:
	var hits := {"development":[],"defense":[],"civil":[],"trade":[],"staff":[]}
	for old: Dictionary in baseline:
		var id := int(old["id"])
		var port: Dictionary = game.ports[id]
		if port["owner"]!=game.side:
			continue
		if port["commerce"]>old["commerce"] or port["industry"]>old["industry"] or port["port"]>old["port"]:
			hits["development"].append(id)
		if int(port.get("fort",0))>int(old.get("fort",0)):
			hits["defense"].append(id)
		if game.government.civil.has(id):
			hits["civil"].append(id)
	for partner in game.government.treaties:
		if game.diplomacy.relation(game.side,partner) in ["peace","ally","truce"]:
			hits["trade"].append(partner)
	hits["staff"]=game.government.staff.keys()
	return hits

func program_status(game) -> Dictionary:
	var hits := program_evidence(game)
	var flags := {}
	for category: String in PROGRAM_LABELS:
		flags[category]=not hits[category].is_empty()
	return flags

# Reuse existing legal game rules. An advisory choice must not count a newly
# acquired port or duplicate category as new program progress.
func program_quote(game, category: String, subject: Variant, action: String) -> Dictionary:
	if int(targets.get("program",0))<=0 or not PROGRAM_LABELS.has(category) or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or program_status(game)[category]:
		return {}
	return _program_quote_unmet(game,category,subject,action)

func _program_quote_unmet(game, category: String, subject: Variant, action: String) -> Dictionary:
	var q := {"category":category,"subject":subject,"action":action,"turn":game.turn,"side":game.side,"gold":game.economy.gold,"reserve":game.trade.cash_reserve,"cash":0,"food":0,"parts":0}
	if category in ["development","defense","civil"]:
		if not (subject is int) or subject<0 or subject>=game.ports.size():return {}
		var old: Dictionary={}
		for item: Dictionary in baseline:
			if int(item["id"])==subject:
				old=item
				break
		if old.is_empty():return {}
		var port: Dictionary=game.ports[subject]
		if port["owner"]!=game.side or int(game.government.used.get(str(subject),0))==game.turn:return {}
		if category=="development":
			if not action in ["commerce","industry","port"] or int(port[action])+1<=int(old[action]):return {}
			q["cash"]=game.economy.development_cost(port,action)
			q["was"]=int(port[action]); q["next"]=int(port[action])+1
		elif category=="defense":
			if action!="defense" or int(port.get("fort",0))>=3 or int(port.get("fort",0))+1<=int(old.get("fort",0)):return {}
			q["cash"]=game.government.defense_cost(game,port)
			q["was"]=int(port.get("fort",0)); q["next"]=int(port.get("fort",0))+1
		else:
			if not game.government.CIVIL_PROGRAMS.has(action):return {}
			var civil: Dictionary=game.government.civil_program_quote(game,subject,action)
			if civil.has("error"):return {}
			for key: String in ["cash","food","parts","morale_was","morale","order_was","order"]:q[key]=civil[key]
	elif category=="trade":
		if not subject is String or action!="treaty" or not game.government.treaty_blocker(game,subject).is_empty():return {}
		q["cash"]=30
		q["relation"]=game.diplomacy.relation(game.side,subject)
	elif category=="staff":
		if not subject is String or action!="promote" or game.government.person_entry(subject,game.side,game.current_date()[0]).is_empty() or int(game.government.staff.get(subject,0))>=3:return {}
		q["cash"]=80
		q["was"]=int(game.government.staff.get(subject,0));q["next"]=int(q["was"])+1
	if int(q["cash"])<0 or int(q["gold"])-int(q["cash"])<int(q["reserve"]):return {}
	return q

func program_options(game, category: String) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if int(targets.get("program",0))<=0 or not PROGRAM_LABELS.has(category) or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or program_status(game)[category]:return result
	# Candidate construction uses the same quote as final confirmation.
	if category in ["development","defense","civil"]:
		var actions: Array = {"development":["commerce","industry","port"],"defense":["defense"],"civil":["relief","services","recovery"]}[category]
		for old: Dictionary in baseline:
			for action: String in actions:
				var q:=_program_quote_unmet(game,category,int(old["id"]),action)
				if not q.is_empty():result.append(q)
	elif category=="trade":
		for partner: String in game.participants:
			var q:=_program_quote_unmet(game,category,partner,"treaty")
			if not q.is_empty():result.append(q)
	elif category=="staff":
		for row: Dictionary in game.government.ROSTER.data["people"]:
			if row["side"]!=game.side:continue
			var q:=_program_quote_unmet(game,category,str(row["en"]),"promote")
			if not q.is_empty():result.append(q)
	result.sort_custom(func(a: Dictionary,b: Dictionary):
		if int(a["cash"])!=int(b["cash"]):return int(a["cash"])<int(b["cash"])
		var home: int=int(game.goal["home"])
		var a_home: bool=a["subject"] is int and int(a["subject"])==home
		var b_home: bool=b["subject"] is int and int(b["subject"])==home
		if a_home!=b_home:return a_home
		if str(a["subject"])!=str(b["subject"]):return str(a["subject"])<str(b["subject"])
		return str(a["action"])<str(b["action"]))
	return result

func confirm_program(game, quote: Dictionary) -> bool:
	if quote.is_empty() or program_quote(game,str(quote.get("category","")),quote.get("subject"),str(quote.get("action","")))!=quote:return false
	match str(quote["category"]):
		"development","defense","civil":return game.government.invest(game,int(quote["subject"]),str(quote["action"]))
		"trade":
			var partner:=str(quote["subject"])
			if not game.government.treaty(game,partner):return false
			game.record_foreign_council_action(partner,"treaty",str(quote["relation"]))
			game.record_economic_council_choice("treaty",partner)
			return true
		"staff":return game.government.promote(game,str(quote["subject"]))
	return false

func evaluate(game) -> Dictionary:
	var rows: Array = []
	var g: Dictionary = game.goal
	var friendly: int = 0
	var wars: int = 0
	for port in game.ports:
		if int(port["region"]) == int(g["region"]) and (port["owner"] == game.side or game.diplomacy.relation(game.side, port["owner"]) == "ally"):
			friendly += 1
	for side in game.participants:
		if game.diplomacy.relation(game.side, side) == "war":
			wars += 1
	var program: int = int(program_status(game).values().count(true)) if int(targets.get("program",0))>0 else 0
	rows = [["본토 유지", int(game.ports[g["home"]]["owner"] == game.side), 1], ["자국 항구", game.owned_count(), targets["own"]], ["경과 턴", game.turn - 1, targets["turns"]]]
	for row in [["해역 확보", friendly, targets["region"]], ["보유 자금", game.economy.gold, targets["gold"]], ["본토 상업", game.ports[g["home"]]["commerce"], targets["commerce"]], ["국가 발전 과제", program, targets["program"]]]:
		if row[2] > 0:
			rows.append([row[0],int(row[1]),int(row[2])])
	if targets["neutral"]:
		rows.append(["비교전 상태", int(wars == 0), 1])
	var win: bool = true
	for row in rows:
		if row[1] < row[2]:
			win = false
	return {"title": g["title"], "conditions": rows, "win": win, "defeat": game.owned_count() == 0}

# Presentation only. The evaluator remains the sole source of targets and outcomes.
func council_progress(game) -> Dictionary:
	var present: Dictionary = evaluate(game)
	var rows: Array[Dictionary] = []
	var left := 0
	for values: Array in present["conditions"]:
		var missing := maxi(0,int(values[2])-int(values[1]))
		left += int(missing>0)
		rows.append({"name":values[0],"actual":values[1],"target":values[2],"missing":missing})
	return {"rows":rows,"remaining":left,"title":present["title"]}
