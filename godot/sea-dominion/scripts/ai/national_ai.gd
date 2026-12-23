extends RefCounted
const LEVELS = preload("res://data/ai_difficulty.json")
const WORLD = preload("res://data/world_registry.json")
const ROSTER = preload("res://data/naval_roster.json")
const ECONOMY = preload("res://scripts/economy/economy_state.gd")
var economies: Dictionary = {}
var background_economies: Dictionary = {}
const GOALS=preload("res://data/national_goals.json")
const Historic=preload("res://scripts/core/historic_opening.gd")
var difficulty: String = "normal"
var last_actions: Array = []
var adjacency: Dictionary = {}
const OPENING_CAPTURE_CAPS := [3,4,5]
var opening_capture_pacing := false
const NationalStaff = preload("res://scripts/core/national_staff.gd")
const Scenario = preload("res://scripts/core/scenario_state.gd")
const CIVIL_FOOD_TARGET := 135
const CIVIL_FOOD_FLOOR := 150
const CIVIL_CASH_RESERVE := 75
const CIVIL_EXCHANGE_CAP := 12
const CIVIL_PRICE := 2
const CIVIL_AGREEMENT_FEE := 30
var staff_enabled := false
var staff_cabinets: Dictionary = {}
var staff_results: Dictionary = {}

func opening_capture_cap(turn: int) -> int:
	if not opening_capture_pacing or difficulty!="easy" or turn<1 or turn>OPENING_CAPTURE_CAPS.size():
		return -1
	return OPENING_CAPTURE_CAPS[turn-1]

func initialize(nations: Array, player: String, ports: Array) -> void:
	economies.clear()
	background_economies.clear()
	staff_enabled=false
	staff_cabinets.clear()
	staff_results.clear()
	opening_capture_pacing = false
	last_actions.clear()
	adjacency.clear()
	for edge in WORLD.data["edges"]:
		var a: int = int(edge[0])
		var b: int = int(edge[1])
		if not adjacency.has(a): adjacency[a] = []
		if not adjacency.has(b): adjacency[b] = []
		adjacency[a].append(b)
		adjacency[b].append(a)
	for side in nations:
		if side == player:
			continue
		var economy = ECONOMY.new()
		economy.nation = side
		economies[side] = economy

func enable_staff(game) -> void:
	staff_enabled=true
	for side:String in economies:
		staff_cabinets[side]=NationalStaff.opening(side,game.current_date())
		staff_results[side]={"author":"","losses":0}
		var e=economies[side]
		e.policy_tradeoffs=game.economy.policy_tradeoffs and e.material_storage_balance

# Background countries own real abstract civilian wallets and stocks but do
# not add fleets, combat commands, direct mandates or new player charges.
# Only recommended-mode new campaigns opt in; old saves and manual scope stay unchanged.
func enable_background(game) -> void:
	if not staff_enabled or game.turn!=1:return
	background_economies.clear()
	for side:String in GOALS.data:
		if game.participants.has(side):continue
		var e=ECONOMY.new()
		e.initialize([],side) # Do not reset live historical or saved port levels.
		e.oil_sector_rate=Historic.sector_rate(side,game.year)
		e.material_storage_balance=game.economy.material_storage_balance
		e.surplus_balance=game.economy.surplus_balance
		e.policy_tradeoffs=game.economy.policy_tradeoffs
		var opening:Dictionary=Historic._regular_profile(side,game.year,game.start_month,game.ports,e)
		e.gold=int(opening["gold"])
		for resource:String in e.resources:e.resources[resource]=int(opening[resource])
		background_economies[side]=e

func _background_snapshot() -> Dictionary:
	var out:Dictionary={}
	for side:String in background_economies:
		var e=background_economies[side]
		out[side]={"gold":e.gold,"resources":e.resources.duplicate(),"policy":e.policy}
	return out

func _restore_background(game, raw:Variant) -> void:
	background_economies.clear()
	if not raw is Dictionary or raw.is_empty() or raw.size()!=GOALS.data.size()-game.participants.size():return
	var next:Dictionary={}
	for side:Variant in raw:
		if not side is String or not GOALS.data.has(side) or game.participants.has(side):return
		var row:Variant=raw[side]
		if not row is Dictionary or not game._plan_int(row.get("gold"),-1000000000,1000000000) or row.get("policy") not in ECONOMY.POLICY_LABELS:return
		var stocks:Variant=row.get("resources")
		if not stocks is Dictionary or stocks.size()!=4:return
		for key:String in ["steel","food","oil","parts"]:
			if not game._plan_int(stocks.get(key),0,9999):return
		var e=ECONOMY.new()
		e.initialize([],side) # Do not reset live historical or saved port levels.
		e.material_storage_balance=game.economy.material_storage_balance
		e.surplus_balance=game.economy.surplus_balance
		e.policy_tradeoffs=game.economy.policy_tradeoffs
		e.oil_sector_rate=Historic.sector_rate(side,game.year)
		e.gold=int(row["gold"]);e.policy=row["policy"]
		for key:String in e.resources:e.resources[key]=int(stocks[key])
		next[side]=e
	background_economies=next

func _settle_background(game) -> void:
	for side:String in background_economies:
		var e=background_economies[side]
		if (game.turn-1)%3==0:
			e.policy="trade" if e.gold<CIVIL_CASH_RESERVE*2 else ("security" if int(e.resources["food"])<CIVIL_FOOD_TARGET else "balanced")
		e.settle(game.ports,side,[])

func _civil_actors() -> Dictionary:
	var result:Dictionary=economies.duplicate()
	result.merge(background_economies)
	return result

func _civil_relation(game,a:String,b:String) -> String:
	if game.participants.has(a) and game.participants.has(b):return game.diplomacy.relation(a,b)
	# Offstage trade uses the historical opening relationship only.
	# It may establish a continuing commercial partner, not invent new wars.
	return Scenario.opening_relation(a,b,game.year,game.trade.legacy_opening)

func staff_snapshot() -> Dictionary:
	if not staff_enabled:return {}
	var result:Dictionary={"cabinets":staff_cabinets,"results":staff_results}.duplicate(true)
	if not background_economies.is_empty():result["background"]=_background_snapshot()
	return result

func restore_staff(game, raw: Variant) -> void:
	staff_enabled=game.staff_council_enabled
	staff_cabinets.clear();staff_results.clear();background_economies.clear()
	if not staff_enabled:return
	var source:Dictionary=raw if raw is Dictionary else {}
	_restore_background(game,source.get("background",{}))
	var cabinets:Dictionary=source.get("cabinets",{}) if source.get("cabinets",{}) is Dictionary else {}
	var results:Dictionary=source.get("results",{}) if source.get("results",{}) is Dictionary else {}
	for side:String in economies:
		var last_date:Array=game.current_date()
		staff_cabinets[side]=NationalStaff.sanitize(cabinets.get(side,{}),side,last_date)
		var result:Variant=results.get(side,{})
		var author:String=str(result.get("author","")) if result is Dictionary else ""
		var losses:Variant=result.get("losses",0) if result is Dictionary else 0
		if not (losses is int or losses is float) or not is_finite(float(losses)) or losses!=int(losses) or losses<0 or losses>3:losses=0
		staff_results[side]={"author":author if author==staff_cabinets[side].get("finance","") else "","losses":int(losses) if author==staff_cabinets[side].get("finance","") else 0}
		var e=economies[side]
		e.policy_tradeoffs=game.economy.policy_tradeoffs and e.material_storage_balance

func _staff_reconcile(game, side: String, consider_performance: bool) -> void:
	var date:Array=game.current_date()
	var cabinet:Dictionary=staff_cabinets.get(side,{})
	var results:Dictionary=staff_results.get(side,{})
	var quarter:bool=(game.turn-1)%3==0
	# Historical availability is checked monthly; a vacancy or expired person
	# never stays as a named decision maker. A policy defeat can trigger one
	# simulated change at the next quarter, not an invented historical event.
	for role:String in NationalStaff.ROLES:
		var old:String=cabinet.get(role,"")
		var invalid:bool=not old.is_empty() and not NationalStaff.allowed(old,side,date,role)
		var prior_date:Array=game.date_for_turn(game.year,game.start_month,maxi(1,game.turn-1))
		var documented:String=str(NationalStaff.historical(side,date,role).get("person",""))
		var former:String=str(NationalStaff.historical(side,prior_date,role).get("person",""))
		var transition:bool=not documented.is_empty() and documented!=old and former==old and NationalStaff.allowed(documented,side,date,role)
		var performance:bool=consider_performance and quarter and role=="finance" and not old.is_empty() and results.get("author","")==old and int(results.get("losses",0))>=2
		if transition or invalid or performance or (consider_performance and quarter and old.is_empty()):
			if transition:
				for other:String in cabinet.keys():
					if other!=role and cabinet[other]==documented:cabinet.erase(other)
			var candidate:=documented if transition else NationalStaff.pick(side,date,role,cabinet.values(),old)
			if invalid or not candidate.is_empty():
				if candidate.is_empty():cabinet.erase(role)
				else:cabinet[role]=candidate
				if candidate!=old:
					last_actions.append({"side":side,"action":"staff_change","role":role,"from":old,"to":candidate,"date":date.duplicate(),"reason":"historical_transition" if transition else ("availability" if invalid else ("performance" if performance else "vacancy"))})
					if role=="finance":results={"author":candidate,"losses":0}
	# A historical appointment may move the finance incumbent into another
	# office. Never carry that person's loss streak into a vacant/new post.
	if not str(results.get("author","")).is_empty() and results.get("author")!=cabinet.get("finance",""):
		results={"author":"","losses":0}
	staff_cabinets[side]=cabinet;staff_results[side]=results

# Date rollover is a personnel-only reconciliation before the next council.
# It must NOT settle resources, choose a second economic policy, or increment
# performance losses a second time. The ordinary AI phase owns those effects.
func reconcile_staff_next_meeting(game) -> void:
	if not staff_enabled:return
	for side:String in economies:
		_staff_reconcile(game,side,false)

func _staff_plan(game, side: String, economy) -> void:
	_staff_reconcile(game,side,true)
	var cabinet:Dictionary=staff_cabinets.get(side,{})
	var quarter:bool=(game.turn-1)%3==0
	# These are abstract in-game civilian economic decisions. The existing AI
	# naval rules remain unchanged. Policy choices use this country's own state.
	if not quarter:return
	var choice:="balanced"
	var peaceful:bool=game.participants.any(func(peer):return peer!=side and game.diplomacy.relation(side,peer) in ["ally","peace","truce"])
	if economy.gold<maxi(100,int(economy.last_upkeep)*2) and peaceful:choice="trade"
	elif int(economy.resources["food"])<45:choice="security"
	elif mini(int(economy.resources["steel"]),int(economy.resources["parts"]))<40 and economy.gold>=100:choice="industry"
	if economy.policy!=choice:
		last_actions.append({"side":side,"action":"staff_policy","from":economy.policy,"to":choice,"person":cabinet.get("finance","")})
		economy.policy=choice

func _staff_settlement(side:String, economy, before: int, resources: Dictionary) -> void:
	var author:String=staff_cabinets.get(side,{}).get("finance","")
	var prior:Dictionary=staff_results.get(side,{})
	var losses:int=int(prior.get("losses",0)) if author==prior.get("author","") else 0
	var failed:bool=false
	match economy.policy:
		"trade":failed=economy.gold<before
		"security":failed=int(economy.resources["food"])<int(resources["food"])
		"industry":failed=int(economy.resources["steel"])+int(economy.resources["parts"])<int(resources["steel"])+int(resources["parts"])
		_:failed=economy.gold<before and economy.gold<100
	staff_results[side]={"author":author,"losses":mini(3,losses+1) if failed and not author.is_empty() else 0}

# Civil cooperation uses the AI countries' actual stored food and cash.
# It does not debit the player or the separate player-export offer ledger.
# Only a fulfilled exchange can build a relationship; no conflict is initiated.
static func civil_receipts(game, raw: Variant, month:int) -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if not raw is Array or month<1:return result
	var visited:Dictionary={}
	for row:Variant in raw:
		if not row is Dictionary or row.get("action")!="civil_exchange" or not game._plan_int(row.get("month"),month,month):continue
		var buyer:Variant=row.get("side")
		var supplier:Variant=row.get("supplier")
		if not buyer is String or not supplier is String or buyer==supplier or (not game.ai.economies.has(buyer) and not game.ai.background_economies.has(buyer)) or (not game.ai.economies.has(supplier) and not game.ai.background_economies.has(supplier)) or visited.has(buyer) or visited.has(supplier):continue
		if not game._plan_int(row.get("amount"),1,CIVIL_EXCHANGE_CAP) or not game._plan_int(row.get("streak"),1,3):continue
		if not game._plan_int(row.get("paid"),int(row["amount"])*CIVIL_PRICE,int(row["amount"])*CIVIL_PRICE):continue
		if not row.get("decision") in ["delivered","accepted","third_conflict","historical_conflict","no_shared_ally","reserve"]:continue
		var fee:int=CIVIL_AGREEMENT_FEE if row["decision"]=="accepted" else 0
		if not game._plan_int(row.get("fee"),fee,fee):continue
		var third:Variant=row.get("third","")
		if not third is String or (not third.is_empty() and (third in [buyer,supplier] or not game.participants.has(third))):continue
		if row["decision"]=="third_conflict" and third.is_empty():continue
		visited[buyer]=true;visited[supplier]=true
		result.append({"action":"civil_exchange","side":buyer,"supplier":supplier,"month":month,"amount":int(row["amount"]),"paid":int(row["paid"]),"streak":int(row["streak"]),"decision":row["decision"],"fee":fee,"third":third})
	return result

# Recent receipts remain readable after a month without trade. A previous
# partner has priority for up to three months, not a permanent obligation.
static func civil_history(game) -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var seen:Dictionary={}
	var latest:=civil_receipts(game,game.ai.last_actions,game.turn-1)
	for row:Dictionary in latest:
		seen[row["side"]]=true
		result.append(row)
	for index:int in range(game.chronicle.size()-1,-1,-1):
		var record:Variant=game.chronicle[index]
		if not record is Dictionary or not game._plan_int(record.get("turn"),maxi(2,game.turn-2),game.turn):continue
		for row:Dictionary in civil_receipts(game,record.get("civil_exchanges",[]),int(record["turn"])-1):
			if seen.has(row["side"]):continue
			seen[row["side"]]=true
			result.append(row)
	return result

func _civil_agreement(game,buyer:String,supplier:String,streak:int) -> Dictionary:
	var result:Dictionary={"decision":"delivered","fee":0,"third":""}
	if not economies.has(buyer) or not economies.has(supplier) or streak<3 or game.diplomacy.relation(buyer,supplier)!="peace":return result
	# A new alliance requires proven repeat cooperation and compatible existing
	# commitments. Historical adversaries are not automatically reconciled.
	if not game.alternate_history and Scenario.opening_relation(buyer,supplier,game.year,game.trade.legacy_opening)=="war":
		result["decision"]="historical_conflict";return result
	var third_parties:Array=game.participants.duplicate()
	third_parties.sort()
	var shared:=""
	for peer:String in third_parties:
		if peer in [buyer,supplier]:continue
		var a:String=game.diplomacy.relation(buyer,peer)
		var b:String=game.diplomacy.relation(supplier,peer)
		if (a=="ally" and b=="war") or (a=="war" and b=="ally"):
			result["decision"]="third_conflict";result["third"]=peer;return result
		if a=="ally" and b=="ally" and shared.is_empty():shared=peer
	if shared.is_empty():
		result["decision"]="no_shared_ally";return result
	if economies[buyer].gold<CIVIL_CASH_RESERVE+CIVIL_AGREEMENT_FEE or economies[supplier].gold<CIVIL_CASH_RESERVE+CIVIL_AGREEMENT_FEE:
		result["decision"]="reserve";return result
	if game.diplomacy.change(buyer,supplier,"ally"):
		economies[buyer].gold-=CIVIL_AGREEMENT_FEE
		economies[supplier].gold-=CIVIL_AGREEMENT_FEE
		result={"decision":"accepted","fee":CIVIL_AGREEMENT_FEE,"third":shared}
	return result

func _civilian_exchange(game, previous:Array[Dictionary]) -> void:
	var actors:=_civil_actors()
	var active:Dictionary={}
	for p:Dictionary in game.ports:
		if actors.has(p.get("owner")) and int(p.get("damage",100))<40 and int(p.get("order",0))>=60:
			active[p["owner"]]=true
	var buyers:Array=active.keys()
	buyers.sort_custom(func(a,b):
		var x:int=actors[a].resources["food"];var y:int=actors[b].resources["food"]
		return x<y if x!=y else str(a)<str(b))
	var used:Dictionary={}
	for buyer:String in buyers:
		var wallet=actors[buyer]
		if used.has(buyer) or int(wallet.resources["food"])>=CIVIL_FOOD_TARGET or wallet.gold<CIVIL_CASH_RESERVE+CIVIL_PRICE:continue
		var suppliers:Array=active.keys().filter(func(peer):
			return peer!=buyer and not used.has(peer) and _civil_relation(game,buyer,peer) in ["peace","ally","truce"] and int(actors[peer].resources["food"])>CIVIL_FOOD_FLOOR)
		if suppliers.is_empty():continue
		var prior:Dictionary={}
		for row:Dictionary in previous:
			if row["side"]==buyer:prior=row;break
		suppliers.sort_custom(func(a,b):
			if a==b:return false
			if a==prior.get("supplier"):return true
			if b==prior.get("supplier"):return false
			var aa:bool=_civil_relation(game,buyer,a)=="ally";var bb:bool=_civil_relation(game,buyer,b)=="ally"
			if aa!=bb:return aa
			var x:int=actors[a].resources["food"];var y:int=actors[b].resources["food"]
			return x>y if x!=y else str(a)<str(b))
		var supplier:String=suppliers[0]
		var exporter=actors[supplier]
		var amount:int=mini(CIVIL_EXCHANGE_CAP,mini(CIVIL_FOOD_TARGET-int(wallet.resources["food"]),mini(int(exporter.resources["food"])-CIVIL_FOOD_FLOOR,floori(float(wallet.gold-CIVIL_CASH_RESERVE)/CIVIL_PRICE))))
		if amount<=0:continue
		var paid:int=amount*CIVIL_PRICE
		wallet.gold-=paid;exporter.gold+=paid
		wallet.resources["food"]+=amount;exporter.resources["food"]-=amount
		var streak:int=mini(3,int(prior.get("streak",0))+1) if prior.get("supplier")==supplier else 1
		var decision:Dictionary=_civil_agreement(game,buyer,supplier,streak)
		last_actions.append({"action":"civil_exchange","side":buyer,"supplier":supplier,"month":game.turn,"amount":amount,"paid":paid,"streak":streak,"decision":decision["decision"],"fee":decision["fee"],"third":decision["third"]})
		used[buyer]=true;used[supplier]=true

func advance(game) -> void:
	var previous:Array[Dictionary]=[]
	if staff_enabled:previous=civil_history(game)
	last_actions.clear()
	var policy: Dictionary = LEVELS.data.get(difficulty, LEVELS.data["normal"])
	# One budget across AI countries, per month. Only completed captures of
	# the player's ports count. Existing AI attacks and alternate orders still run.
	var player_capture_cap := opening_capture_cap(int(game.turn))
	var player_captures := 0
	for side in economies:
		var economy = economies[side]
		if staff_enabled:_staff_plan(game,side,economy)
		var before_cash:int=economy.gold
		var before_resources:Dictionary=economy.resources.duplicate() if staff_enabled else {}
		economy.settle(game.ports, side, game.naval.lengths(side), 0.8 if int(game.government.cabinet.get(side, 0)) > game.turn else 1.0)
		if staff_enabled:_staff_settlement(side,economy,before_cash,before_resources)
		var acted: int = 0
		for fleet in game.naval.fleets:
			if fleet["side"] != side or acted >= int(policy["actorCap"]) or fleet["used"] == game.turn or game.naval.crew_summary(fleet)["count"] == 0:
				continue
			if fleet["supply"] < 50 and game.naval.resupply(fleet["id"], side, game.ports, economy):
				acted += 1
				last_actions.append({"side": side, "action": "resupply", "fleet": fleet["id"]})
				continue
			var crew: Dictionary = game.naval.crew_summary(fleet)
			if (crew["fatigue"] >= 45 or crew["morale"] < 55) and game.naval.crew_command(fleet["id"],"rest",side,game.turn,game.ports,economy):
				acted += 1
				last_actions.append({"side":side,"action":"rest","fleet":fleet["id"]})
				continue
			var damaged: String = ""
			var lowest: float = 0.8
			for key in fleet["ships"]:
				var ship: Dictionary = game.naval.ships[key]
				var health: float = float(ship["hp"])/maxf(1,float(ship["max_hp"]))
				if health > 0 and health < lowest:
					lowest = health
					damaged = key
			if not damaged.is_empty() and game.naval.repair(fleet["id"],damaged,side,game.ports,economy):
				acted += 1
				last_actions.append({"side":side,"action":"repair","fleet":fleet["id"],"ship":damaged})
				continue
			var own_strength: float = game.combat.strength(fleet, game.naval.ships)
			if own_strength <= 0:
				continue
			var neighbors: Array = adjacent_ports(int(fleet["port"]))
			# Withdraw low-readiness fleets to their own ports instead of attacking.
			if fleet["supply"] < 25 or crew["fatigue"] >= 70 or lowest < 0.35:
				var refuge: int = route_step(int(fleet["port"]), side, game, true)
				if refuge >= 0 and game.naval.move(fleet["id"],refuge,side,game.turn,game.ports,game.diplomacy,economy):
					acted += 1
					last_actions.append({"side":side,"action":"withdraw","fleet":fleet["id"],"port":refuge})
				continue
			var candidates: Array = []
			for enemy in game.naval.fleets:
				if game.diplomacy.relation(side, enemy["side"]) != "war" or (enemy["port"] != fleet["port"] and not neighbors.has(enemy["port"])):
					continue
				var strength: float = game.combat.strength(enemy, game.naval.ships)
				if strength > 0 and own_strength / strength >= float(policy["threshold"]):
					candidates.append({"id": enemy["id"], "score": own_strength / strength})
			candidates.sort_custom(func(a, b): return a["score"] > b["score"])
			for candidate in candidates:
				var report: Dictionary = game.combat.engage(fleet["id"], candidate["id"], side, game.turn, game.naval, game.diplomacy, economy)
				if not report.is_empty():
					acted += 1
					last_actions.append({"side": side, "action": "engage", "fleet": fleet["id"]})
					break

			if fleet["used"] == game.turn or acted >= int(policy["actorCap"]):
				continue
			for destination in neighbors:
				var owner: String = game.ports[destination]["owner"]
				if owner != "neutral" and game.diplomacy.relation(side, owner) != "war":
					continue
				var is_player_port: bool = owner==game.side
				if is_player_port and player_capture_cap>=0 and player_captures>=player_capture_cap:
					continue
				if game.combat.capture(fleet["id"], destination, side, game.turn, game.ports, game.naval, game.diplomacy, economy):
					if is_player_port:
						player_captures += 1
					acted += 1
					last_actions.append({"side": side, "action": "capture", "port": destination})
					break
			if fleet["used"] == game.turn or acted >= int(policy["actorCap"]):
				continue
			var best_port: int = route_step(int(fleet["port"]),side,game,false)
			if best_port >= 0 and game.naval.move(fleet["id"], best_port, side, game.turn, game.ports, game.diplomacy, economy):
				acted += 1
				last_actions.append({"side": side, "action": "move", "port": best_port})

		if acted < int(policy["actorCap"]) and game.turn % 3 == 0:
			if _reinforce(game,side,economy):
				acted += 1
		if acted < int(policy["actorCap"]) and game.turn % 4 == 0:
			_develop(game,side,economy)

	if staff_enabled:
		_settle_background(game)
		_civilian_exchange(game,previous)

func _reinforce(game, side: String, economy) -> bool:
	for order in game.naval.construction:
		if order["side"] == side:
			return false
	var living: int = game.naval.lengths(side).size()
	if living >= 5 or economy.gold < 100:
		return false
	var yards: Array = []
	for port in game.ports:
		if port["owner"] == side and int(port.get("damage",0)) < 40:
			yards.append(port)
	yards.sort_custom(func(a,b): return a["industry"] > b["industry"])
	for key in ROSTER.data["ships"]:
		for yard in yards:
			if game.naval.order_ship(key,side,int(yard["id"]),game.current_date()[0],game.turn,game.ports,economy):
				last_actions.append({"side":side,"action":"build","ship":key,"port":yard["id"]})
				return true
	return false

func _develop(game, side: String, economy) -> void:
	if economy.gold < 100:
		return
	var owned: Array = []
	for port in game.ports:
		if port["owner"] == side:
			owned.append(port)
	owned.sort_custom(func(a,b): return a["damage"] > b["damage"])
	for port in owned:
		if int(port["damage"]) >= 25 and economy.consume("parts",5):
			economy.gold -= 35
			port["damage"] = maxi(0,int(port["damage"])-25)
			last_actions.append({"side":side,"action":"port_repair","port":port["id"]})
			return
	for port in owned:
		var field: String = "industry" if game.naval.lengths(side).size() < 5 else "commerce"
		if int(port["damage"]) < 40 and economy.gold >= 40*int(port[field])+60 and economy.develop(port,field):
			last_actions.append({"side":side,"action":"develop","port":port["id"],"field":field})
			return

func adjacent_ports(origin: int) -> Array:
	if adjacency.has(origin):
		return adjacency[origin]
	var result: Array = []
	for edge in WORLD.data["edges"]:
		if int(edge[0]) == origin: result.append(int(edge[1]))
		elif int(edge[1]) == origin: result.append(int(edge[0]))
	return result

# Search through friendly sea routes, not only the immediate frontier gradient.
func route_step(origin: int, side: String, game, refuge: bool) -> int:
	if refuge and game.ports[origin]["owner"] == side:
		return -1
	if not refuge and frontier_score(origin,side,game) > 0:
		return -1
	var queue: Array = [{"port":origin,"first":-1}]
	var seen: Dictionary = {origin:true}
	var index: int = 0
	while index < queue.size():
		var node: Dictionary = queue[index]
		index += 1
		for id in adjacent_ports(int(node["port"])):
			if seen.has(id):
				continue
			seen[id] = true
			var owner: String = game.ports[id]["owner"]
			if owner != side and game.diplomacy.relation(side,owner) != "ally":
				continue
			var first: int = id if int(node["first"]) < 0 else int(node["first"])
			if (refuge and owner == side) or (not refuge and owner == side and frontier_score(id,side,game) > 0):
				return first
			queue.append({"port":id,"first":first})
	return -1

func frontier_score(port_id: int, side: String, game) -> int:
	var score: int = 0
	for destination in adjacent_ports(port_id):
		var owner: String = game.ports[destination]["owner"]
		if owner == "neutral":
			score += 1
		elif game.diplomacy.relation(side, owner) == "war":
			score += 2
	return score
