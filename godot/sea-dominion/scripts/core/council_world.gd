extends RefCounted
## International context is observed from the actual campaign, not a second
## diplomacy simulator. Mission choices use the existing policy confirmation.
const Budget = preload("res://scripts/core/council_budget.gd")
const Economy = preload("res://scripts/economy/economy_state.gd")
const Materials := ["steel","food","oil","parts"]
const Relations := ["peace","ally","truce","war","neutral"]

static func capture(game) -> Dictionary:
	var peers: Array = game.participants.duplicate()
	peers.sort()
	var pairs := {}
	for a: String in peers:
		for b: String in peers:
			if a<b:pairs[a+":"+b]=game.diplomacy.relation(a,b)
	var routes := []
	for route: Dictionary in game.trade.routes:
		if not route.get("paused",false) and route["direction"]=="buy":
			routes.append({"peer":route["partner"],"material":route["resource"],"quantity":int(route["quantity"])})
	return {"turn":game.turn,"side":game.side,"pairs":pairs,"cash":game.economy.gold,
		"reserve":game.trade.cash_reserve,"stocks":game.economy.resources.duplicate(),
		"policy":game.economy.policy,"trade_policy":game.trade.policy,"imports":routes}

static func clean(game, raw: Variant, stamp: int) -> Dictionary:
	if not raw is Dictionary or not game._plan_int(raw.get("turn"),stamp,stamp) or raw.get("side")!=game.side:return {}
	var pairs: Variant=raw.get("pairs")
	if not pairs is Dictionary or pairs.size()!=game.participants.size()*(game.participants.size()-1)/2:return {}
	for key: Variant in pairs:
		if not key is String:return {}
		var ends: PackedStringArray=key.split(":")
		if ends.size()!=2 or ends[0]>=ends[1] or not game.participants.has(ends[0]) or not game.participants.has(ends[1]) or pairs[key] not in Relations:return {}
	if not game._plan_int(raw.get("cash"),-1000000000,1000000000) or not game._plan_int(raw.get("reserve"),0,1000000000):return {}
	var stocks: Variant=raw.get("stocks")
	if not stocks is Dictionary or stocks.size()!=Materials.size():return {}
	for k: String in Materials:
		if not game._plan_int(stocks.get(k),0,1000000000):return {}
	if raw.get("policy") not in Economy.POLICY_LABELS or raw.get("trade_policy") not in game.trade.POLICIES:return {}
	var imports: Variant=raw.get("imports")
	if not imports is Array or imports.size()>4:return {}
	for route: Variant in imports:
		if not route is Dictionary or not game.participants.has(route.get("peer")) or route["peer"]==game.side or route.get("material") not in Materials or not game._plan_int(route.get("quantity"),1,9999):return {}
	var stock_values:Dictionary={}
	for k:String in Materials:stock_values[k]=int(stocks[k])
	var imports_clean:Array=[]
	for route:Dictionary in imports:
		imports_clean.append({"peer":str(route["peer"]),"material":str(route["material"]),"quantity":int(route["quantity"])})
	return {"turn":int(raw["turn"]),"side":str(raw["side"]),"pairs":pairs.duplicate(),
		"cash":int(raw["cash"]),"reserve":int(raw["reserve"]),"stocks":stock_values,
		"policy":str(raw["policy"]),"trade_policy":str(raw["trade_policy"]),"imports":imports_clean}

static func relation(snapshot: Dictionary, a: String, b: String) -> String:
	return str(snapshot.get("pairs",{}).get(a+":"+b if a<b else b+":"+a,"neutral"))

static func context(game, snapshot: Dictionary) -> Dictionary:
	if snapshot.is_empty():return {}
	var allies:=[];var enemies:=[];var available:=[];var exposed:=[]
	for peer: String in game.participants:
		if peer==game.side:continue
		var r:=relation(snapshot,game.side,peer)
		if r=="ally":allies.append(peer)
		if r=="war":enemies.append(peer)
		if r in ["ally","peace","truce"]:available.append(peer)
	for route: Dictionary in snapshot["imports"]:
		if route["peer"] not in available and route["peer"] not in exposed:exposed.append(route["peer"])
	var conflicts:Array[Dictionary]=[]
	for peer:String in available:
		for other:String in allies:
			if peer!=other and relation(snapshot,peer,other)=="war":
				var pair:Dictionary={"peer":peer,"other":other}
				if not conflicts.any(func(r):return r["peer"]==other and r["other"]==peer):conflicts.append(pair)
	var floor: Array=game.trade.POLICIES[snapshot["trade_policy"]]["floor"]
	var shortage:=""
	var ratio:=1.0
	for i: int in range(Materials.size()):
		var material: String=Materials[i]
		var fraction:=float(snapshot["stocks"][material])/float(floor[i])
		if fraction<ratio:ratio=fraction;shortage=material
	var priority:="specialty"
	if int(snapshot["cash"])<maxi(45,int(snapshot["reserve"])):priority="cash"
	elif not exposed.is_empty():priority="contract"
	elif not shortage.is_empty():priority=shortage
	elif not enemies.is_empty() or not conflicts.is_empty():priority="tension"
	elif available.is_empty():priority="isolation"
	return {"turn":int(snapshot["turn"]),"allies":allies,"enemies":enemies,"available":available,"exposed":exposed,
		"shortage":shortage,"conflicts":conflicts,"priority":priority,"cash":int(snapshot["cash"]),"reserve":int(snapshot["reserve"]),
		"specialty":str(Economy.SPECIALIZATIONS.data[game.side][1])}

static func opening(game, quarter: int) -> Dictionary:
	var stamp:=1+3*quarter
	if stamp==1:return clean(game,game.international_opening,1)
	var record: Dictionary=game._quarter_goal_record(stamp)
	return recorded(game,record,"after",stamp)

static func recorded(game, record:Dictionary, phase:String, stamp:int) -> Dictionary:
	var result:=clean(game,record.get("international_"+phase),stamp)
	var values:Variant=record.get(phase)
	if result.is_empty() or not values is Dictionary:return {}
	for k: String in Materials:
		if result["stocks"][k]!=values.get(k):return {}
	if result["cash"]!=values.get("gold"):return {}
	return result

# Changes include third-country relations, but only where a party has
# an actual trade/diplomatic relationship with the player's country.
static func changes(game, before: Dictionary, after: Dictionary, include_all:bool=false) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if before.is_empty() or after.is_empty():return result
	for key: String in after["pairs"]:
		if not before["pairs"].has(key) or before["pairs"][key]==after["pairs"][key]:continue
		var ends:=key.split(":")
		var own: bool=game.side in ends
		var relevant:=own
		for peer:String in ends:
			if peer==game.side:continue
			if relation(before,game.side,peer) in ["ally","war"] or relation(after,game.side,peer) in ["ally","war"] or before["imports"].any(func(r):return r["peer"]==peer) or after["imports"].any(func(r):return r["peer"]==peer):
				relevant=true
		if relevant or include_all:result.append({"a":ends[0],"b":ends[1],"before":before["pairs"][key],"after":after["pairs"][key],"own":own})
	result.sort_custom(func(a,b):return a["own"] and not b["own"] if a["own"]!=b["own"] else (a["a"]+a["b"])<(b["a"]+b["b"]))
	return result

static func monthly(game,include_all:bool=false) -> Array[Dictionary]:
	var last: Dictionary=game.last_settlement_record()
	if last.is_empty():return []
	var after:=recorded(game,last,"after",game.turn)
	if after.is_empty():return []
	var before:=recorded(game,last,"before",game.turn-1)
	# Use the previous actual month opening if available, so confirmed
	# player choices made before settlement also appear in the next report.
	var previous: Dictionary=game._quarter_goal_record(game.turn-1)
	var prior:=recorded(game,previous,"after",game.turn-1)
	if game.turn==2:prior=clean(game,game.international_opening,1)
	if not prior.is_empty():before=prior
	return changes(game,before,after,include_all)

static func mission_order(info:Dictionary) -> Array:
	var specialty:String=info.get("specialty","balanced")
	var rank:Array=[]
	match info.get("priority",""):
		"cash":rank=["trade","balanced","industry","security"]
		"food":rank=["security","balanced","trade","industry"]
		"steel","parts":rank=["industry","balanced","trade","security"]
		"oil","contract","isolation":rank=["balanced","trade","industry","security"]
		"tension":rank=["security","balanced","industry","trade"]
		_:rank=[specialty,"balanced","trade","industry","security"]
	var out:Array=[]
	for item:String in rank:
		if item not in out:out.append(item)
	return out

static func options(game, focus:String, info:Dictionary) -> Array[Dictionary]:
	var out:Array[Dictionary]=[]
	if not game.NationalPolicyPlan.enabled(game) or focus=="경과 턴":return out
	var forecasts:=Budget.economic_policy_alternatives(game)
	var held:Dictionary=forecasts.get(game.economy.policy,{})
	if held.is_empty():return out
	for p:String in mission_order(info):
		if not forecasts.has(p):continue
		var f:Dictionary=forecasts[p]
		var active: Dictionary=game.NationalPolicyPlan.active(game)
		var allowed:bool=game.NationalPolicyPlan.can_decide(game) and (p==game.economy.policy or game.government.used.get("economic_policy",0)!=game.turn)
		if active.get("policy")==p and active.get("duration")==3 and active.get("goal")==focus:allowed=false
		out.append({"policy":p,"focus":focus,"allowed":allowed,"before":held,"after":f})
		if out.size()==3:break
	return out
