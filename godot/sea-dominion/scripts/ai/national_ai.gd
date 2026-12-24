extends RefCounted
const StrategicBalance = preload("res://scripts/core/strategic_balance.gd")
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
const PACT_EXCHANGE_CAP := 18
const PACT_MONTHS := 3
var pact_enabled := false
var traits_enabled := false
var strategy_enabled := false
var national_strategy:Dictionary={}
var competition_enabled:=false
var competition_history:Array[Dictionary]=[]
const STRATEGY_FOCUS := ["cash","food","industry","commerce"]
const STRATEGY_POLICY := {"cash":"trade","food":"security","industry":"industry","commerce":"trade"}
const TRAITS=preload("res://data/diplomatic_personalities.json")
var civil_pacts:Dictionary={}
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
	pact_enabled=false;traits_enabled=false;strategy_enabled=false;civil_pacts.clear();national_strategy.clear();competition_enabled=false;competition_history.clear()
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
			e.policy=str(national_strategy[side]["policy"]) if strategy_enabled and national_strategy.has(side) else ("trade" if e.gold<CIVIL_CASH_RESERVE*2 else ("security" if int(e.resources["food"])<CIVIL_FOOD_TARGET else "balanced"))
		e.settle(game.ports,side,[])
		if game.strategic_balance_enabled:StrategicBalance.consume(e,StrategicBalance.demand(game.ports,side,[]))
		_strategy_policy_terms(game,side,e)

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
	if pact_enabled:result["civil_pacts"]=civil_pacts.duplicate(true)
	if traits_enabled:result["diplomatic_traits"]=true
	if strategy_enabled:result["national_strategy"]=national_strategy.duplicate(true)
	if competition_enabled:result["civil_competition"]=competition_history.duplicate(true)
	return result

func restore_staff(game, raw: Variant) -> void:
	staff_enabled=game.staff_council_enabled
	staff_cabinets.clear();staff_results.clear();background_economies.clear();pact_enabled=false;traits_enabled=false;strategy_enabled=false;civil_pacts.clear();national_strategy.clear();competition_enabled=false;competition_history.clear()
	if not staff_enabled:return
	var source:Dictionary=raw if raw is Dictionary else {}
	_restore_background(game,source.get("background",{}))
	_restore_pacts(game,source.get("civil_pacts"))
	traits_enabled=pact_enabled and source.get("diplomatic_traits",false)==true
	_restore_national_strategy(game,source.get("national_strategy"))
	_restore_competition(game,source.get("civil_competition"))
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
	if strategy_enabled and national_strategy.has(side):choice=str(national_strategy[side]["policy"])
	if economy.policy!=choice:
		last_actions.append({"side":side,"action":"staff_policy","from":economy.policy,"to":choice,"person":cabinet.get("finance","")})
		economy.policy=choice

# Quarter plans are observable civilian objectives, not a separate victory
# score. Country labels use the existing national goal; hard military rules,
# actual player victory and diplomatic consent remain unchanged.
func enable_national_strategy(game) -> void:
	if traits_enabled and game.turn==1:
		strategy_enabled=true
		_strategy_begin(game)

func enable_trade_competition(game) -> void:
	if strategy_enabled and game.turn==1:competition_enabled=true

# Civil offers are not contracts. Only actual settled delivery is recorded.
# Existing binding civilian pacts take precedence; no player money is charged.
func _competition_score(game,supplier:String,buyer:String,actors:Dictionary) -> int:
	var focus:String=national_strategy.get(supplier,{}).get("focus","")
	var stock:int=int(actors[buyer].resources["food"])
	var quantity:int=mini(CIVIL_EXCHANGE_CAP,mini(CIVIL_FOOD_TARGET-stock,floori(float(int(actors[buyer].gold)-_cash_floor(game,buyer))/CIVIL_PRICE)))
	var score:int=_partner_score(game,supplier,buyer,0)
	# A treasury-focused seller prefers a larger payable order. A trade-focused
	# seller prefers cooperative counterparts; otherwise greater need matters.
	if focus=="cash":score+=maxi(0,quantity)*12
	elif focus=="commerce":score+=maxi(0,quantity)*4
	else:score+=maxi(0,CIVIL_FOOD_TARGET-stock)
	return score

func _competition_proposals(game,actors:Dictionary,active:Dictionary,reserved:Dictionary,prior_pacts:Dictionary,previous:Array[Dictionary]) -> Dictionary:
	var bids:Dictionary={}
	for buyer:String in active:
		var e=actors[buyer]
		if prior_pacts.has(buyer) or int(e.resources["food"])>=CIVIL_FOOD_TARGET or int(e.gold)<_cash_floor(game,buyer)+CIVIL_PRICE:continue
		var peers:Array=active.keys().filter(func(peer):
			return peer!=buyer and not reserved.has(peer) and _civil_relation(game,buyer,peer) in ["peace","ally","truce"] and int(actors[peer].resources["food"])>_food_floor(game,peer))
		if peers.is_empty():continue
		var old:Dictionary={}
		for row:Dictionary in previous:
			if row["side"]==buyer:old=row;break
		var old_partner:String=old.get("supplier","")
		peers.sort_custom(func(a,b):
			if a==b:return false
			if a==old_partner and competition_reliability(buyer,a,game.turn)>=0:return true
			if b==old_partner and competition_reliability(buyer,b,game.turn)>=0:return false
			var x:int=_partner_score(game,buyer,a,int(actors[a].resources["food"]))
			var y:int=_partner_score(game,buyer,b,int(actors[b].resources["food"]))
			return x>y if x!=y else str(a)<str(b))
		var supplier:String=peers[0]
		if not bids.has(supplier):bids[supplier]=[]
		bids[supplier].append(buyer)
	var contested:Dictionary={}
	for supplier:String in bids:
		var contenders:Array=bids[supplier]
		if contenders.size()<2:continue
		contenders.sort_custom(func(a,b):
			var x:int=_competition_score(game,supplier,a,actors)
			var y:int=_competition_score(game,supplier,b,actors)
			return x>y if x!=y else str(a)<str(b))
		contested[supplier]=contenders
	return contested

func _competition_record(game,contested:Dictionary,deliveries:Dictionary,offered:Dictionary) -> void:
	if not competition_enabled:return
	competition_history=competition_history.filter(func(row):return int(row["month"])>=game.turn-2 and int(row["month"])<game.turn)
	for supplier:String in contested:
		var contenders:Array=contested[supplier]
		var winner:String=contenders[0]
		var delivery:Dictionary=deliveries.get(winner,{})
		if delivery.get("supplier","")!=supplier or int(delivery.get("amount",0))<=0:continue
		for i:int in range(1,contenders.size()):
			var rival:String=contenders[i]
			var alternative:Dictionary=deliveries.get(rival,{})
			var target:int=int(offered.get(rival,0))
			var obtained:int=int(alternative.get("amount",0))
			competition_history.append({"month":game.turn,"supplier":supplier,"winner":winner,"rival":rival,"won":int(delivery["amount"]),"wanted":target,"received":obtained,"alternative":str(alternative.get("supplier",""))})

func _restore_competition(game,raw:Variant) -> void:
	competition_history.clear()
	if not strategy_enabled or not raw is Array:return
	competition_enabled=true
	var actors:=_civil_actors()
	var seen:Dictionary={}
	for row:Variant in raw:
		if not row is Dictionary or not game._plan_int(row.get("month"),maxi(1,game.turn-3),game.turn-1):continue
		var supplier:Variant=row.get("supplier");var winner:Variant=row.get("winner");var rival:Variant=row.get("rival")
		if not supplier is String or not winner is String or not rival is String or not actors.has(supplier) or not actors.has(winner) or not actors.has(rival) or supplier in [winner,rival] or winner==rival:continue
		var alternative:Variant=row.get("alternative","")
		if not alternative is String or (not alternative.is_empty() and (not actors.has(alternative) or alternative in [supplier,winner,rival])):continue
		if not game._plan_int(row.get("won"),1,CIVIL_EXCHANGE_CAP) or not game._plan_int(row.get("wanted"),1,CIVIL_EXCHANGE_CAP) or not game._plan_int(row.get("received"),0,CIVIL_EXCHANGE_CAP):continue
		if (int(row["received"])>0)!=not alternative.is_empty():continue
		var key:String=str(int(row["month"]))+":"+supplier+":"+rival
		if seen.has(key):continue
		seen[key]=true
		competition_history.append({"month":int(row["month"]),"supplier":supplier,"winner":winner,"rival":rival,"won":int(row["won"]),"wanted":int(row["wanted"]),"received":int(row["received"]),"alternative":alternative})

func _strategy_measure(e,focus:String) -> int:
	match focus:
		"cash":return int(e.gold)
		"food":return int(e.resources["food"])
		"industry":return int(e.resources["steel"])+int(e.resources["parts"])
		_:return 0

func _has_trade_peer(game,side:String,actors:Dictionary) -> bool:
	# Only a legal political relationship and an actual operating port qualify.
	var active:Dictionary={}
	for port:Dictionary in game.ports:
		if actors.has(port.get("owner")) and int(port.get("damage",100))<40 and int(port.get("order",0))>=60:active[port["owner"]]=true
	if not active.has(side):return false
	for peer:String in active:
		if peer!=side and _civil_relation(game,side,peer) in ["peace","ally","truce"]:return true
	return false

# Measured delivery outcomes influence the next purchase and quarter, not
# a hidden diplomatic bonus. Existing pact commitments take precedence.
func competition_reliability(side:String,peer:String,turn:int) -> int:
	if not competition_enabled:return 0
	var score:int=0
	for row:Dictionary in competition_history:
		if int(row["month"])>=turn or int(row["month"])<turn-3:continue
		if row["rival"]==side:
			if row["supplier"]==peer:score-=maxi(0,int(row["wanted"])-int(row["received"]))*3
			elif row["alternative"]==peer:score+=int(row["received"])*2
		elif row["winner"]==side and row["supplier"]==peer:score+=int(row["won"])
	return clampi(score,-36,24)

func _quarter_supply_pressure(game,side:String,begin:int) -> Dictionary:
	var months:Dictionary={}
	for row:Dictionary in competition_history:
		if row["rival"]!=side or int(row["month"])<begin or int(row["month"])>=game.turn:continue
		var month:int=int(row["month"])
		months[month]=maxi(int(months.get(month,0)),maxi(0,int(row["wanted"])-int(row["received"])))
	var unmet:int=0
	var denied:int=0
	for month:int in months:
		unmet+=int(months[month])
		if int(months[month])>0:denied+=1
	return {"unmet":unmet,"months":denied}

func _has_payable_food_supplier(game,side:String,actors:Dictionary) -> bool:
	if not actors.has(side) or int(actors[side].gold)<_cash_floor(game,side)+CIVIL_PRICE*2:return false
	for p:Dictionary in game.ports:
		var peer:String=str(p.get("owner",""))
		if peer==side or not actors.has(peer) or int(p.get("damage",100))>=40 or int(p.get("order",0))<60:continue
		if _civil_relation(game,side,peer) not in ["peace","ally","truce"]:continue
		if int(actors[peer].resources["food"])>_food_floor(game,peer):return true
		# A supplier that actually delivered last quarter is a concrete
		# negotiation prospect, even if today's surplus is already used.
		# This is not a delivery guarantee: the next barter still enforces
		# reserves, political relationships and actual available stock.
		for row:Dictionary in competition_history:
			if int(row["month"])<game.turn-3 or int(row["month"])>=game.turn:continue
			if row["rival"]==side and ((row["supplier"]==peer and int(row["won"])>0) or (row["alternative"]==peer and int(row["received"])>0)):return true
	return false

func _strategy_begin(game) -> void:
	if not strategy_enabled or (game.turn-1)%3!=0:return
	var actors:=_civil_actors()
	for side:String in actors:
		var previous:Dictionary=national_strategy.get(side,{})
		if previous.get("start")==game.turn:continue
		var e=actors[side]
		var role:String=GOALS.data[side][0]
		var profile:=trait_profile(game,side)
		var available:=_has_trade_peer(game,side,actors)
		var focus:="cash"
		var reason:="identity"
		# Urgent actual needs outrank preference. A failed prior plan changes
		# the next choice only where there is a safe alternative.
		if int(e.gold)<_cash_floor(game,side)+35:
			focus="cash";reason="reserve"
		elif int(e.resources["food"])<_food_floor(game,side)-40:
			focus="food";reason="food"
		elif role in ["major","regional"] and mini(int(e.resources["steel"]),int(e.resources["parts"]))<70:
			focus="industry";reason="industry"
		elif previous.get("status")=="missed":
			reason="adaptation"
			match str(previous.get("focus","")):
				"cash":focus="food" if role in ["small","neutral"] else "industry"
				"food":focus="cash"
				"industry":focus="commerce" if available else "cash"
				"commerce":focus="food" if role in ["small","neutral"] and int(e.resources["food"])<250 else ("industry" if int(e.resources["steel"])+int(e.resources["parts"])<1000 else "cash")
		elif role=="neutral":focus="commerce" if available else "cash"
		elif role=="small":focus="food" if int(profile["stock"])>=12 else "cash"
		elif role=="major":focus="industry" if int(profile["region"])>=5 else ("commerce" if available else "cash")
		else:focus="commerce" if available and int(profile["peace"])>=7 else "industry"
		# Repeated real allocation shortfalls matter even when a different
		# quarterly target was met. Preserve immediate treasury/industry needs.
		var pressure:Dictionary={}
		if competition_enabled and previous.get("status") in ["met","missed"] and reason not in ["reserve","industry"]:
			pressure=_quarter_supply_pressure(game,side,int(previous["start"]))
			if int(pressure["unmet"])>=4:
				# A food/security policy facing material actual shortage may
				# shift to income-generating commerce, but only with a payable
				# legal supplier and no acute stock crisis. Otherwise scarcity remains the priority.
				if previous.get("focus")=="food" and (int(pressure["months"])>=2 or int(pressure["unmet"])>=4) and int(e.resources["food"])>=_food_floor(game,side)-40 and available and _has_payable_food_supplier(game,side,actors):
					focus="commerce";reason="competition"
				elif int(e.resources["food"])<_food_floor(game,side)+20:
					focus="food";reason="competition"
				elif previous.get("status")=="missed" and previous.get("focus") in ["food","commerce"]:
					focus="food" if previous["focus"]=="commerce" else "cash"
					reason="competition"
		var baseline:int=_strategy_measure(e,focus)
		var owned:int=game.ports.filter(func(p):return p["owner"]==side).size()
		var target:int=0
		match focus:
			"cash":target=maxi(_cash_floor(game,side)+35,baseline+35+mini(60,owned*5))
			"food":target=mini(9999,maxi(135,baseline+15))
			"industry":target=mini(19998,baseline+20+mini(40,owned*3))
			"commerce":target=12 if role in ["small","neutral"] else 18
		var row:Dictionary={"start":game.turn,"focus":focus,"policy":STRATEGY_POLICY[focus],"baseline":baseline,"target":target,"actual":baseline,"settled":game.turn-1,"months":0,"status":"active","reason":reason}
		if previous.get("status") in ["met","missed"]:
			row["previous"]={"start":previous["start"],"focus":previous["focus"],"target":previous["target"],"actual":previous["actual"],"status":previous["status"]}
		if reason=="competition" and not pressure.is_empty():
			row["supply_pressure"]={"unmet":int(pressure["unmet"]),"months":int(pressure["months"]),"changed":previous.get("focus")!=focus}
		national_strategy[side]=row

func _strategy_policy_terms(game,side:String,e) -> void:
	if not strategy_enabled or not national_strategy.has(side):return
	var terms:Dictionary=e.policy_month_terms(game.ports,side)
	var income:int=int(terms["income"]);var cost:int=int(terms["cost"])
	e.gold+=income-cost
	e.last_income+=income;e.last_upkeep+=cost
	e.last_policy_effect["gold"]=income-cost

func _strategy_settle(game) -> void:
	if not strategy_enabled:return
	var actors:=_civil_actors()
	var trade:Array[Dictionary]=civil_receipts(game,last_actions,game.turn)
	for side:String in national_strategy:
		if not actors.has(side):continue
		var row:Dictionary=national_strategy[side]
		if row["status"]!="active" or int(row["settled"])>=game.turn:continue
		if row["focus"]=="commerce":
			for receipt:Dictionary in trade:
				if side in [receipt["side"],receipt["supplier"]]:row["actual"]+=int(receipt["amount"])
		else:row["actual"]=_strategy_measure(actors[side],row["focus"])
		row["settled"]=game.turn;row["months"]+=1
		if int(row["months"])>=3:row["status"]="met" if int(row["actual"])>=int(row["target"]) else "missed"

func _restore_national_strategy(game,raw:Variant) -> void:
	national_strategy.clear()
	if not traits_enabled or not raw is Dictionary:return
	strategy_enabled=true
	var actors:=_civil_actors()
	for side:Variant in raw:
		if not side is String or not actors.has(side):continue
		var r:Variant=raw[side]
		if not r is Dictionary or r.get("focus") not in STRATEGY_FOCUS:continue
		if r.get("policy")!=STRATEGY_POLICY[r["focus"]] or r.get("status") not in ["active","met","missed"] or r.get("reason") not in ["identity","reserve","food","industry","adaptation","competition"]:continue
		if not game._plan_int(r.get("start"),maxi(1,game.turn-3),game.turn) or (int(r["start"])-1)%3!=0 or not game._plan_int(r.get("months"),0,3):continue
		if not game._plan_int(r.get("settled"),int(r["start"])-1,game.turn-1) or int(r["settled"])!=int(r["start"])+int(r["months"])-1:continue
		if not game._plan_int(r.get("actual"),-1000000000,1000000000) or not game._plan_int(r.get("baseline"),-1000000000,1000000000) or not game._plan_int(r.get("target"),0,1000000000):continue
		var status:String="active" if int(r["months"])<3 else ("met" if int(r["actual"])>=int(r["target"]) else "missed")
		if r["status"]!=status:continue
		var row:Dictionary={"start":int(r["start"]),"focus":r["focus"],"policy":r["policy"],"baseline":int(r["baseline"]),"target":int(r["target"]),"actual":int(r["actual"]),"settled":int(r["settled"]),"months":int(r["months"]),"status":status,"reason":r["reason"]}
		var old:Variant=r.get("previous")
		if old is Dictionary and old.get("focus") in STRATEGY_FOCUS and game._plan_int(old.get("start"),int(r["start"])-3,int(r["start"])-3) and game._plan_int(old.get("target"),0,1000000000) and game._plan_int(old.get("actual"),-1000000000,1000000000):
			var result:String="met" if int(old["actual"])>=int(old["target"]) else "missed"
			if old.get("status")==result:row["previous"]={"start":int(old["start"]),"focus":old["focus"],"target":int(old["target"]),"actual":int(old["actual"]),"status":result}
		var pressure:Variant=r.get("supply_pressure")
		if row["reason"]=="competition" and row.has("previous") and pressure is Dictionary and game._plan_int(pressure.get("unmet"),4,CIVIL_EXCHANGE_CAP*3) and game._plan_int(pressure.get("months"),1,3) and pressure.get("changed") is bool and pressure["changed"]==(row["previous"]["focus"]!=row["focus"]):
			row["supply_pressure"]={"unmet":int(pressure["unmet"]),"months":int(pressure["months"]),"changed":pressure["changed"]}
		national_strategy[side]=row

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
		var cap:int=PACT_EXCHANGE_CAP if game.ai.pact_enabled and row.get("pact")==true else CIVIL_EXCHANGE_CAP
		if not game._plan_int(row.get("amount"),1,cap) or not game._plan_int(row.get("streak"),1,3):continue
		if not game._plan_int(row.get("paid"),int(row["amount"])*CIVIL_PRICE,int(row["amount"])*CIVIL_PRICE):continue
		if not row.get("decision") in ["delivered","accepted","third_conflict","historical_conflict","no_shared_ally","reserve","strategic_restraint"]:continue
		var fee:int=CIVIL_AGREEMENT_FEE if row["decision"]=="accepted" else 0
		if not game._plan_int(row.get("fee"),fee,fee):continue
		var third:Variant=row.get("third","")
		if not third is String or (not third.is_empty() and (third in [buyer,supplier] or not game.participants.has(third))):continue
		if row["decision"]=="third_conflict" and third.is_empty():continue
		visited[buyer]=true;visited[supplier]=true
		result.append({"action":"civil_exchange","side":buyer,"supplier":supplier,"month":month,"amount":int(row["amount"]),"paid":int(row["paid"]),"streak":int(row["streak"]),"decision":row["decision"],"fee":fee,"third":third})
		if cap==PACT_EXCHANGE_CAP:result[-1]["pact"]=true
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

# New normal campaigns opt in. A commercial accord is not a military
# alliance: it only reserves a preferred offer and increases the monthly
# food ceiling while leaving both countries' money/stocks authoritative.
func enable_civil_pacts(game) -> void:
	if staff_enabled and game.turn==1:pact_enabled=true

func enable_diplomatic_traits(game) -> void:
	if pact_enabled and game.turn==1:traits_enabled=true

func trait_profile(game,side:String) -> Dictionary:
	var neutral:Dictionary={"label":"공통 기준","ally":10,"peace":0,"reserve":0,"stock":0,"proof":4,"alliance_min":0,"region":0}
	if not traits_enabled or not TRAITS.data.has(side):return neutral
	var profile:Dictionary=TRAITS.data[side].duplicate(true)
	var date:Array=game.current_date()
	var stamp:int=int(date[0])*100+int(date[1])
	for era:Dictionary in profile.get("eras",[]):
		if int(era["from"])<=stamp:
			for key:String in era:
				if key!="from":profile[key]=era[key]
	profile.erase("eras")
	return profile

func _cash_floor(game,side:String) -> int:
	return CIVIL_CASH_RESERVE+ceili(float(trait_profile(game,side)["reserve"])/2.0)

func _food_floor(game,side:String) -> int:
	return CIVIL_FOOD_FLOOR+ceili(float(trait_profile(game,side)["stock"])/3.0)

func _partner_score(game,side:String,peer:String,stock:int) -> int:
	var p:=trait_profile(game,side)
	var r:=_civil_relation(game,side,peer)
	var local:int=Scenario.recommended_participants(side,game.year).find(peer)
	var region:int=int(p["region"]) if local>=0 else 0
	var relation:int=int(p["ally"]) if r=="ally" else (int(p["peace"]) if r=="peace" else 0)
	# Surplus still matters, but a relevant and trusted counterpart can win.
	return relation*6+region*4+mini(150,maxi(0,stock-_food_floor(game,peer)))+competition_reliability(side,peer,game.turn)


func _restore_pacts(game,raw:Variant) -> void:
	if not raw is Dictionary:return
	pact_enabled=true
	var actors:=_civil_actors()
	var occupied:Dictionary={}
	for buyer:Variant in raw:
		var row:Variant=raw[buyer]
		if not buyer is String or not actors.has(buyer) or not row is Dictionary:continue
		var peer:Variant=row.get("supplier")
		if not peer is String or not actors.has(peer) or peer==buyer or occupied.has(buyer) or occupied.has(peer):continue
		if not game._plan_int(row.get("signed"),maxi(1,game.turn-4),game.turn-1) or not game._plan_int(row.get("until"),game.turn-1,game.turn+2) or int(row["until"])!=int(row["signed"])+PACT_MONTHS:continue
		if not game._plan_int(row.get("delivered"),0,PACT_EXCHANGE_CAP*PACT_MONTHS) or not game._plan_int(row.get("misses"),0,1):continue
		civil_pacts[buyer]={"supplier":peer,"signed":int(row["signed"]),"until":int(row["until"]),"delivered":int(row["delivered"]),"misses":int(row["misses"])}
		occupied[buyer]=true;occupied[peer]=true

func _pact_event(game,buyer:String,supplier:String,state:String,why:String,amount:int=0,until:int=0) -> void:
	last_actions.append({"action":"civil_pact","side":buyer,"supplier":supplier,"month":game.turn,"state":state,"reason":why,"amount":amount,"until":until})

static func _clean_pact_events(game,raw:Variant,month:int) -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if not game.ai.pact_enabled or not raw is Array or month<1:return result
	var actors:Dictionary=game.ai._civil_actors()
	for row:Variant in raw:
		if not row is Dictionary or row.get("action")!="civil_pact" or not game._plan_int(row.get("month"),month,month):continue
		if not actors.has(row.get("side")) or not actors.has(row.get("supplier")) or row["side"]==row["supplier"]:continue
		if row.get("state") not in ["signed","refused","fulfilled","no_need","missed","ended","expired"] or row.get("reason") not in ["trade","reserve","stock","relation","third_conflict","commitment","port","duration","alternative","two_misses","no_need","proof"]:continue
		if not game._plan_int(row.get("amount"),0,PACT_EXCHANGE_CAP) or not game._plan_int(row.get("until"),0,month+PACT_MONTHS):continue
		result.append({"action":"civil_pact","side":row["side"],"supplier":row["supplier"],"month":month,"state":row["state"],"reason":row["reason"],"amount":int(row["amount"]),"until":int(row["until"])})
	return result

static func pact_events(game) -> Array[Dictionary]:
	return _clean_pact_events(game,game.ai.last_actions,game.turn-1)

static func pact_history(game) -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var seen:Dictionary={}
	var events:Array[Dictionary]=pact_events(game)
	for i:int in range(game.chronicle.size()-1,-1,-1):
		var record:Variant=game.chronicle[i]
		if record is Dictionary and game._plan_int(record.get("turn"),maxi(2,game.turn-2),game.turn-1):
			events.append_array(_clean_pact_events(game,record.get("civil_pact_events",[]),int(record["turn"])-1))
	# Latest month, last state of a pair takes priority (ended after missed).
	events.reverse()
	events.sort_custom(func(a,b):
		if a["month"]!=b["month"]:return a["month"]>b["month"]
		var priority:Dictionary={"ended":4,"expired":3,"signed":2,"fulfilled":1,"refused":1,"missed":0,"no_need":0}
		return int(priority[a["state"]])>int(priority[b["state"]]))
	for row:Dictionary in events:
		var key:String=row["side"]+":"+row["supplier"]
		if seen.has(key):continue
		seen[key]=true;result.append(row)
	return result

func _pact_conflict(game,a:String,b:String) -> bool:
	var peers:Array=game.participants.duplicate()
	peers.append_array(background_economies.keys())
	for peer:String in peers:
		if peer in [a,b]:continue
		var x:=_civil_relation(game,a,peer);var y:=_civil_relation(game,b,peer)
		if (x=="ally" and y=="war") or (x=="war" and y=="ally"):return true
	return false

func _pact_begin(game,active:Dictionary) -> void:
	for buyer:String in civil_pacts.keys():
		var pact:Dictionary=civil_pacts[buyer]
		var supplier:String=pact["supplier"]
		var reason:=""
		if int(pact["until"])<game.turn:reason="duration"
		elif not active.has(buyer) or not active.has(supplier):reason="port"
		elif _civil_relation(game,buyer,supplier) not in ["peace","ally"]:reason="relation"
		elif _pact_conflict(game,buyer,supplier):reason="third_conflict"
		if not reason.is_empty():
			_pact_event(game,buyer,supplier,"expired" if reason=="duration" else "ended",reason,0,pact["until"])
			civil_pacts.erase(buyer)

func _pact_offer(game,actors:Dictionary,buyer:String,supplier:String,amount:int,streak:int=1) -> void:
	if civil_pacts.has(buyer) or amount<4:return
	var reason:=""
	if _civil_relation(game,buyer,supplier) not in ["peace","ally"]:reason="relation"
	elif _pact_conflict(game,buyer,supplier):reason="third_conflict"
	elif amount<maxi(4,maxi(int(trait_profile(game,buyer)["proof"]),int(trait_profile(game,supplier)["proof"]))-mini(2,streak-1)):reason="proof"
	elif int(actors[buyer].gold)<CIVIL_CASH_RESERVE+int(trait_profile(game,buyer)["reserve"])+CIVIL_PRICE*6:reason="reserve"
	elif int(actors[supplier].resources["food"])<CIVIL_FOOD_FLOOR+int(trait_profile(game,supplier)["stock"])+6:reason="stock"
	else:
		for other:String in civil_pacts:
			if other==supplier or civil_pacts[other]["supplier"] in [supplier,buyer]:reason="commitment";break
	if not reason.is_empty():
		_pact_event(game,buyer,supplier,"refused",reason,amount)
		return
	civil_pacts[buyer]={"supplier":supplier,"signed":game.turn,"until":game.turn+PACT_MONTHS,"delivered":0,"misses":0}
	_pact_event(game,buyer,supplier,"signed","trade",amount,game.turn+PACT_MONTHS)

func _pact_finish(game,actors:Dictionary,prior:Dictionary,demand:Dictionary,deliveries:Dictionary) -> void:
	for buyer:String in prior:
		if not civil_pacts.has(buyer):continue
		var pact:Dictionary=civil_pacts[buyer]
		var supplier:String=pact["supplier"]
		var row:Dictionary=deliveries.get(buyer,{})
		var amount:int=int(row.get("amount",0)) if row.get("supplier")==supplier else 0
		if amount>0:
			pact["delivered"]+=amount;pact["misses"]=0
			_pact_event(game,buyer,supplier,"fulfilled","trade",amount,pact["until"])
		elif not demand.get(buyer,false):
			pact["misses"]=0
			_pact_event(game,buyer,supplier,"no_need","no_need",0,pact["until"])
		else:
			pact["misses"]+=1
			var why:="alternative" if not row.is_empty() else ("reserve" if actors[buyer].gold<_cash_floor(game,buyer)+CIVIL_PRICE else "stock")
			_pact_event(game,buyer,supplier,"missed",why,0,pact["until"])
			if pact["misses"]>=2:
				_pact_event(game,buyer,supplier,"ended","two_misses",0,pact["until"])
				civil_pacts.erase(buyer)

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
	var shared_count:=0
	for peer:String in third_parties:
		if peer in [buyer,supplier]:continue
		var a:String=game.diplomacy.relation(buyer,peer)
		var b:String=game.diplomacy.relation(supplier,peer)
		if (a=="ally" and b=="war") or (a=="war" and b=="ally"):
			result["decision"]="third_conflict";result["third"]=peer;return result
		if a=="ally" and b=="ally":
			shared_count+=1
			if shared.is_empty():shared=peer
	if shared.is_empty():
		result["decision"]="no_shared_ally";return result
	if traits_enabled and shared_count<2 and maxi(int(trait_profile(game,buyer)["alliance_min"]),int(trait_profile(game,supplier)["alliance_min"]))>=10:
		result["decision"]="strategic_restraint";return result
	if economies[buyer].gold<_cash_floor(game,buyer)+CIVIL_AGREEMENT_FEE or economies[supplier].gold<_cash_floor(game,supplier)+CIVIL_AGREEMENT_FEE:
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
	var demand:Dictionary={}
	for buyer:String in active:demand[buyer]=int(actors[buyer].resources["food"])<CIVIL_FOOD_TARGET
	if pact_enabled:_pact_begin(game,active)
	var prior_pacts:Dictionary=civil_pacts.duplicate(true) if pact_enabled else {}
	var deliveries:Dictionary={}
	var reserved:Dictionary={}
	for buyer:String in prior_pacts:
		if demand.get(buyer,false):reserved[prior_pacts[buyer]["supplier"]]=buyer
	var contested:Dictionary={}
	var preferred:Dictionary={}
	var wanted:Dictionary={}
	if competition_enabled:
		contested=_competition_proposals(game,actors,active,reserved,prior_pacts,previous)
		for supplier:String in contested:
			var contenders:Array=contested[supplier]
			var winner:String=contenders[0]
			reserved[supplier]=winner
			preferred[winner]=supplier
			for buyer:String in contenders:
				wanted[buyer]=mini(CIVIL_EXCHANGE_CAP,CIVIL_FOOD_TARGET-int(actors[buyer].resources["food"]))
	var buyers:Array=active.keys()
	buyers.sort_custom(func(a,b):
		var aa:bool=prior_pacts.has(a);var bb:bool=prior_pacts.has(b)
		if aa!=bb:return aa
		if preferred.has(a)!=preferred.has(b):return preferred.has(a)
		var x:int=actors[a].resources["food"];var y:int=actors[b].resources["food"]
		return x<y if x!=y else str(a)<str(b))
	var used:Dictionary={}
	for buyer:String in buyers:
		var wallet=actors[buyer]
		if used.has(buyer) or int(wallet.resources["food"])>=CIVIL_FOOD_TARGET or wallet.gold<_cash_floor(game,buyer)+CIVIL_PRICE:continue
		var suppliers:Array=active.keys().filter(func(peer):
			return peer!=buyer and not used.has(peer) and reserved.get(peer,buyer)==buyer and _civil_relation(game,buyer,peer) in ["peace","ally","truce"] and int(actors[peer].resources["food"])>_food_floor(game,peer))
		if suppliers.is_empty():continue
		var prior:Dictionary={}
		for row:Dictionary in previous:
			if row["side"]==buyer:prior=row;break
		suppliers.sort_custom(func(a,b):
			if a==b:return false
			var promised:String=prior_pacts.get(buyer,{}).get("supplier","")
			if a==promised:return true
			if b==promised:return false
			if a==preferred.get(buyer,""):return true
			if b==preferred.get(buyer,""):return false
			if a==prior.get("supplier") and competition_reliability(buyer,a,game.turn)>=0:return true
			if b==prior.get("supplier") and competition_reliability(buyer,b,game.turn)>=0:return false
			if traits_enabled:
				var x:int=_partner_score(game,buyer,a,int(actors[a].resources["food"]))
				var y:int=_partner_score(game,buyer,b,int(actors[b].resources["food"]))
				return x>y if x!=y else str(a)<str(b)
			var aa:bool=_civil_relation(game,buyer,a)=="ally";var bb:bool=_civil_relation(game,buyer,b)=="ally"
			if aa!=bb:return aa
			var x:int=actors[a].resources["food"];var y:int=actors[b].resources["food"]
			return x>y if x!=y else str(a)<str(b))
		var supplier:String=suppliers[0]
		var exporter=actors[supplier]
		var under_pact:bool=prior_pacts.get(buyer,{}).get("supplier")==supplier
		var cap:int=PACT_EXCHANGE_CAP if under_pact else CIVIL_EXCHANGE_CAP
		var amount:int=mini(cap,mini(CIVIL_FOOD_TARGET-int(wallet.resources["food"]),mini(int(exporter.resources["food"])-_food_floor(game,supplier),floori(float(wallet.gold-_cash_floor(game,buyer))/CIVIL_PRICE))))
		if amount<=0:continue
		var paid:int=amount*CIVIL_PRICE
		wallet.gold-=paid;exporter.gold+=paid
		wallet.resources["food"]+=amount;exporter.resources["food"]-=amount
		var streak:int=mini(3,int(prior.get("streak",0))+1) if prior.get("supplier")==supplier else 1
		var decision:Dictionary=_civil_agreement(game,buyer,supplier,streak)
		var receipt:Dictionary={"action":"civil_exchange","side":buyer,"supplier":supplier,"month":game.turn,"amount":amount,"paid":paid,"streak":streak,"decision":decision["decision"],"fee":decision["fee"],"third":decision["third"]}
		if under_pact:receipt["pact"]=true
		last_actions.append(receipt)
		deliveries[buyer]=receipt
		if pact_enabled and not under_pact and not prior_pacts.has(buyer):_pact_offer(game,actors,buyer,supplier,amount,streak)
		used[buyer]=true;used[supplier]=true
	if pact_enabled:_pact_finish(game,actors,prior_pacts,demand,deliveries)
	_competition_record(game,contested,deliveries,wanted)

func advance(game) -> void:
	var previous:Array[Dictionary]=[]
	if staff_enabled:previous=civil_history(game)
	last_actions.clear()
	_strategy_begin(game)
	var policy: Dictionary = LEVELS.data.get(difficulty, LEVELS.data["normal"])
	# One budget across AI countries, per month. Only completed captures of
	# the player's ports count. Existing AI attacks and alternate orders still run.
	var player_capture_cap := opening_capture_cap(int(game.turn))
	var exposed:Array=game.current_port_alerts() if game.strategic_balance_enabled else []
	if game.strategic_balance_enabled:player_capture_cap=StrategicBalance.player_port_cap(game)
	var player_captures := 0
	for side in economies:
		var economy = economies[side]
		if staff_enabled:_staff_plan(game,side,economy)
		var before_cash:int=economy.gold
		var before_resources:Dictionary=economy.resources.duplicate() if staff_enabled else {}
		economy.settle(game.ports, side, game.naval.lengths(side), 0.8 if int(game.government.cabinet.get(side, 0)) > game.turn else 1.0)
		if game.strategic_balance_enabled:StrategicBalance.consume(economy,StrategicBalance.demand(game.ports,side,game.naval.lengths(side)))
		_strategy_policy_terms(game,side,economy)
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
				if is_player_port and ((player_capture_cap>=0 and player_captures>=player_capture_cap) or (game.strategic_balance_enabled and destination not in exposed)):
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
		if game.strategic_balance_enabled:game.last_treaty_exports=StrategicBalance.treaty_exports(game)
		_civilian_exchange(game,previous)
		_strategy_settle(game)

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
