extends RefCounted
## Long-term civilian policy commitment. Actual economic policy and existing
## victory evaluator are authoritative; no new score or automatic expenditure.
const Budget = preload("res://scripts/core/council_budget.gd")
const Economy = preload("res://scripts/economy/economy_state.gd")
const KEY := "national_policy_plan"
const DURATIONS := [3,6]
const STATUSES := ["active","completed","stopped","replaced"]
const RELATIONS := ["peace","ally","truce","war","neutral"]
const MATERIALS := ["steel","food","oil","parts"]

static func enabled(game) -> bool:
	return game.staff_council_enabled and game.economy.policy_tradeoffs and not game.alternate_history

static func can_decide(game) -> bool:
	return enabled(game) and not game.battle_active and not game.outcome.get("win",false) and not game.outcome.get("defeat",false) and int(game.government.used.get(KEY,0))!=game.turn

static func active(game) -> Dictionary:
	var p: Dictionary = game.national_policy_plan.get("current",{})
	return p if p.get("status")=="active" else {}

static func quote(game, policy: String, duration: int, focus: String) -> Dictionary:
	if not can_decide(game) or not Economy.POLICY_LABELS.has(policy) or duration not in DURATIONS or focus=="경과 턴":
		return {}
	var goal: Dictionary = game._council_goal_snapshot().get(focus,{})
	if goal.is_empty():
		return {}
	var prior: Dictionary = active(game)
	if not prior.is_empty() and prior["policy"]==policy and prior["duration"]==duration and prior["goal"]==focus:
		return {} # no restarting the same commitment to reset its deadline
	var change: Dictionary = {}
	if policy!=game.economy.policy:
		change=Budget.economic_policy_quote(game,policy)
		if change.is_empty():return {}
	var before: Dictionary = Budget.forecast(game) if change.is_empty() else change["before"]
	var after: Dictionary = before if change.is_empty() else change["after"]
	var now: int = int(goal["actual"])
	var target: int = int(goal["target"])
	var milestone: int = target if now>=target else mini(target,now+maxi(1,ceili(float(target-now)*float(duration)/6.0)))
	return {"side":game.side,"turn":game.turn,"policy":policy,"duration":duration,"goal":focus,"baseline":now,"goal_target":target,"milestone":milestone,
		"reserve":int(game.trade.cash_reserve),"before":before,"after":after,"policy_quote":change,"previous":prior.duplicate(true)}

static func confirm(game, q: Dictionary) -> bool:
	if q.is_empty() or quote(game,str(q.get("policy","")),int(q.get("duration",0)),str(q.get("goal","")))!=q:
		return false
	var change: Dictionary = q["policy_quote"]
	if not change.is_empty() and not Budget.confirm_economic_policy(game,change):
		return false
	var old: Dictionary = game.national_policy_plan.get("current",{}).duplicate(true)
	if not old.is_empty():
		if old["status"]=="active":
			old["status"]="replaced"
			old["closed"]=game.turn
		game.national_policy_plan["previous"]=old
	game.national_policy_plan["current"]={"started":game.turn,"duration":q["duration"],"policy":q["policy"],"goal":q["goal"],"baseline":q["baseline"],"goal_target":q["goal_target"],"milestone":q["milestone"],"committed_reserve":q["reserve"],"status":"active","months":[]}
	game.government.used[KEY]=game.turn
	return true

static func stop_quote(game) -> Dictionary:
	var p:=active(game)
	if p.is_empty() or not can_decide(game):return {}
	return {"turn":game.turn,"side":game.side,"policy":game.economy.policy,"plan":p.duplicate(true)}

static func stop(game,q: Dictionary) -> bool:
	if q.is_empty() or stop_quote(game)!=q:return false
	var p:=active(game)
	p["status"]="stopped"
	p["closed"]=game.turn
	# Ending a commitment does not silently change the already confirmed policy.
	game.government.used[KEY]=game.turn
	return true

static func relations(game) -> Dictionary:
	var r:={}
	if active(game).is_empty():return r
	for peer: String in game.participants:
		if peer!=game.side:r[peer]=game.diplomacy.relation(game.side,peer)
	return r

# Capture matched receipts immediately after trade settles, before other AI
# actions may change routes or diplomatic state. Report volumes, not quotes.
static func trade_receipts(game) -> Dictionary:
	var result:={"imports":0,"exports":0,"failed":0,"partners":{},"by_resource":{}}
	if active(game).is_empty():return result
	for material:String in MATERIALS:
		result["by_resource"][material]={"imports":0,"exports":0,"failed":0,"unfilled_import":0,"unfilled_export":0}
	for i:int in range(mini(game.trade.routes.size(),game.trade.last.size())):
		var route:Dictionary=game.trade.routes[i]
		var receipt:Dictionary=game.trade.last[i]
		var amount:int=clampi(int(receipt.get("amount",0)),0,int(route["quantity"]))
		if route.get("paused",false):continue
		var material:String=route["resource"]
		var row:Dictionary=result["by_resource"][material]
		var buying:bool=route["direction"]=="buy"
		row["unfilled_import" if buying else "unfilled_export"]+=maxi(0,int(route["quantity"])-amount)
		if amount<=0:
			result["failed"]+=1
			row["failed"]+=1
			continue
		var key:String="imports" if buying else "exports"
		result[key]+=amount
		row[key]+=amount
		var peer:String=route["partner"]
		result["partners"][peer]=int(result["partners"].get(peer,0))+amount
	return result

# Read-only follow-up; decisions still use the canonical quote/confirmation.
static func review_followup(game) -> Dictionary:
	var p:Dictionary=game.national_policy_plan.get("current",{})
	var months:Array=p.get("months",[])
	if months.is_empty():return {}
	var m:Dictionary=months.back()
	var reserve:int=maxi(int(m["reserve"]),int(p.get("committed_reserve",m["reserve"])))
	var detail:Dictionary=m.get("trade",{}).get("by_resource",{})
	var material_risks:Array=[]
	for material:String in MATERIALS:
		var settled:int=int(m.get(material,-1))
		var now:int=int(game.economy.resources[material])
		var floor:int=int(game.trade.limits(material)[1])
		var unfilled:int=int(detail.get(material,{}).get("unfilled_import",-1))
		if now<floor or unfilled>0:
			material_risks.append({"material":material,"settled":settled,"current":now,"floor":floor,"unfilled":unfilled})
	material_risks.sort_custom(func(a,b):
		var left:int=maxi(0,a["floor"]-a["current"])+maxi(0,a["unfilled"])
		var right:int=maxi(0,b["floor"]-b["current"])+maxi(0,b["unfilled"])
		return left>right if left!=right else MATERIALS.find(a["material"])<MATERIALS.find(b["material"]))
	var flow:Dictionary={}
	for rec:Dictionary in game.chronicle:
		if int(rec.get("turn",0))-1==int(m["turn"]):
			flow=game.oil_month_report(rec);break
	return {"turn":game.turn,"settled_turn":m["turn"],"oil_flow":flow,"reserve_gap":maxi(0,reserve-int(m["cash"])),"reserve_target":reserve,
		"policy_changed":m["policy"]!=p["policy"],"goal_gap":maxi(0,int(p["milestone"])-int(m["goal"])),"material_risks":material_risks}

# Derive an actionable implementation checkpoint from current evaluator rows and
# authenticated monthly receipts. No new save fields or victory score.
static func implementation_review(game) -> Dictionary:
	var p:Dictionary=game.national_policy_plan.get("current",{})
	if p.is_empty() or not enabled(game):return {}
	var goals:Dictionary=game._council_goal_snapshot()
	var row:Dictionary=goals.get(p["goal"],{})
	if row.is_empty() or int(row["target"])!=int(p["goal_target"]):return {}
	var months:Array=p["months"]
	var elapsed:int=months.size()
	var remaining:int=maxi(0,int(p["duration"])-elapsed)
	var checkpoint:int=int(p["baseline"])+ceili(float(int(p["milestone"])-int(p["baseline"]))*elapsed/float(p["duration"]))
	var actual:int=int(row["actual"])
	var last:int=int(p["baseline"]) if elapsed==0 else int(months.back()["goal"])
	var prior:int=int(p["baseline"]) if elapsed<2 else int(months[elapsed-2]["goal"])
	var history:Dictionary=game.program_month_followup()
	return {"turn":game.turn,"started":p["started"],"policy":p["policy"],"goal":p["goal"],"status":p["status"],"actual":actual,
		"checkpoint":checkpoint,"gap":maxi(0,int(p["milestone"])-actual),"behind":maxi(0,checkpoint-actual),"remaining":remaining,
		"settled_change":last-prior,"has_month":elapsed>0,"settled_goal":last,"program_changes":history.get("changes",[]),
		"program_actual":int(goals.get("국가 발전 과제",{}).get("actual",0)),"program_target":int(goals.get("국가 발전 과제",{}).get("target",0)),
		"program_gap":maxi(0,int(goals.get("국가 발전 과제",{}).get("target",0))-int(goals.get("국가 발전 과제",{}).get("actual",0))),
		"cash_goal":int(goals.get("보유 자금",{}).get("target",0)),"reserve":maxi(int(game.trade.cash_reserve),int(p.get("committed_reserve",0)))}

# The existing diplomatic command supports a negotiated alliance with a
# currently peaceful/truce participant for 40. Only count ports the evaluator
# actually counts; never infer territorial ownership or future AI actions.
static func regional_alliance_quote(game,peer:String) -> Dictionary:
	var info:=implementation_review(game)
	if info.get("status")!="active" or info.get("goal")!="해역 확보" or int(info.get("gap",0))<=0 or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false):return {}
	if peer==game.side or not game.participants.has(peer) or not game.diplomacy.relations.has(peer) or not game.diplomacy.relations.has(game.side) or game.government.used.get("diplomacy",0)==game.turn:return {}
	var relation:String=game.diplomacy.relation(game.side,peer)
	if relation not in ["peace","truce"]:return {}
	# Require a real signed trade treaty before suggesting an alliance. This is
	# a conservative advisory pathway, not a restriction on the existing UI.
	var action:String="ally" if game.government.treaties.has(peer) else "treaty"
	var agreement:Dictionary=game.government.alliance_quote(game,peer) if action=="ally" else {}
	if action=="ally" and agreement.has("error"):return {}
	var cost:int=int(agreement.get("cost",0)) if action=="ally" else 30
	if game.economy.gold-cost<int(info["reserve"]):return {}
	if action=="treaty" and not game.government.treaty_blocker(game,peer).is_empty():return {}
	var count:int=0
	for port:Dictionary in game.ports:
		if port["owner"]==peer and int(port["region"])==int(game.goal["region"]):count+=1
	if count==0:return {}
	return {"peer":peer,"relation":relation,"turn":game.turn,"started":info["started"],"action":action,"cost":cost,
		"balance":game.economy.gold-cost,"reserve":info["reserve"],"goal_before":info["actual"],"goal_add":count if action=="ally" and agreement.get("accepted",false) else 0,"potential":count,"agreement":agreement}

# Requote before the original game command. Do not create a second relation
# engine or modify victory evaluation; returns true only after actual execution.
static func confirm_regional_alliance(game,q:Dictionary) -> bool:
	if q.is_empty() or regional_alliance_quote(game,str(q.get("peer","")))!=q:return false
	if q["action"]=="treaty":
		if not game.government.treaty(game,q["peer"]):return false
		game.record_foreign_council_action(q["peer"],"treaty",q["relation"])
		game.record_economic_council_choice("treaty",q["peer"])
		return true
	return game.government.confirm_alliance(game,q["agreement"])

# An unchanged refused proposal is evidence, not a useful recommended command.
# A player may still review an actual proposal in the ordinary diplomacy UI.
static func repeat_refusal(game, agreement:Dictionary) -> bool:
	if agreement.has("error") or agreement.get("accepted",false):return false
	var prior:Dictionary=game.alliance_followup(str(agreement.get("peer",""))).get("receipt",{})
	return not prior.is_empty() and not prior["accepted"] and prior["reason"]==agreement["reason"] and prior["response"]==agreement["response"] and prior["minimum"]==agreement["minimum"] and prior["conflict"]==agreement["conflict"]

# A real, useful import is a way to build evidence for later cooperation.
# No artificial trust, alliance or goal increment; current settlement remains authoritative.
static func regional_cooperation_quote(game,peer:String,held:Dictionary={}) -> Dictionary:
	var q:=regional_alliance_quote(game,peer)
	if q.get("action")!="ally":return {}
	var agreement:Dictionary=q["agreement"]
	if agreement["accepted"] or agreement["reason"]!="insufficient_interest" or int(agreement["delivered"])>0 or int(agreement["response"])+15<int(agreement["minimum"]):return {}
	if game.trade.routes.any(func(r):return r["partner"]==peer and not r.get("paused",false)):return {} # await actual delivery
	var plan:=active(game)
	var budget:=held if not held.is_empty() else Budget.forecast(game)
	if budget.is_empty():return {}
	var candidates:Array[Dictionary]=[]
	for row:Dictionary in Budget.resource_supply(game,budget):
		if row["direction"]!="buy" or row["resource"]=="oil":continue
		if game.trade.routes.any(func(r):return r["partner"]==peer and r["resource"]==row["resource"] and r["direction"]=="buy"):continue
		var terms:=Budget.supply_offer(game,budget,row,peer)
		if not terms.is_empty():candidates.append(terms)
	var oil:=Budget.oil_route(game,budget,peer) if not game.trade.routes.any(func(r):return r["partner"]==peer and r["resource"]=="oil" and r["direction"]=="buy") else {}
	if not oil.is_empty():candidates.append(oil)
	var best:Dictionary={}
	var reserve:int=maxi(int(plan.get("committed_reserve",0)),int(game.trade.cash_reserve))
	for terms:Dictionary in candidates:
		var estimate:=Budget.forecast(game,terms["route"])
		if estimate.is_empty() or int(estimate["cash_due"])<reserve:continue
		var paid:int=int(terms["delivered"])*int(terms["price"])
		if best.is_empty() or paid<int(best["paid"]):
			best={"peer":peer,"turn":game.turn,"started":plan["started"],"terms":terms,"paid":paid,"cash_due":int(estimate["cash_due"]),"reserve":reserve,"balance":int(game.economy.gold),"response":agreement["response"],"minimum":agreement["minimum"],"potential":q["potential"],"goal_before":q["goal_before"],"held_cash":budget["cash_due"]}
	return best

static func confirm_regional_cooperation(game,q:Dictionary) -> bool:
	if q.is_empty() or regional_cooperation_quote(game,str(q.get("peer","")))!=q:return false
	var t:Dictionary=q["terms"];var r:Dictionary=t["route"]
	var before:Dictionary=game.monthly_snapshot()
	if not game.trade.add_route(game.side,q["peer"],r["resource"],r["quantity"],"buy",r["origin"],r["destination"],game.ports,game.diplomacy):return false
	game.record_foreign_council_action(q["peer"],"oil" if r["resource"]=="oil" else "supply",game.diplomacy.relation(game.side,q["peer"]),r,t)
	game.record_council_dispatch("목표 해역 · 실물 교역 "+q["peer"],"계약 등록 · 월말 입고 확인 후 동맹 검토",before,{"role":"diplomacy","expected":"실제 교역으로 협상 조건 재검토","goal_checked":true,"goals":[]})
	return true

# Read-only, live refusal / third-country evidence. No invented relationship changes.
static func regional_followups(game) -> Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for peer:String in game.participants:
		var q:=regional_alliance_quote(game,peer)
		if q.get("action")!="ally" or q["agreement"]["accepted"]:continue
		var a:Dictionary=q["agreement"]
		var last:Dictionary=game.alliance_followup(peer)
		out.append({"peer":peer,"agreement":a,"last":last,"repeat":repeat_refusal(game,a),"pending_trade":game.trade.routes.any(func(r):return r["partner"]==peer and not r.get("paused",false)),"potential":q["potential"]})
	out.sort_custom(func(a,b):return int(a["potential"])>int(b["potential"]) if a["potential"]!=b["potential"] else a["peer"]<b["peer"])
	return out

# Separate immediate evaluator relevance, exact cost, and estimated recurring
# benefit. Forecast uses existing isolated monthly settlement, not new rewards.
static func implementation_comparison(game,offer:Dictionary,held:Dictionary={}) -> Dictionary:
	var info:=implementation_review(game)
	if info.is_empty() or not implementation_offers(game).has(offer):return {}
	var q:Dictionary=offer["quote"]
	var goal:String=info["goal"]
	var cost:int=int(q.get("cash",q.get("cost",0)))
	var result:Dictionary={"goal":goal,"cost":cost,"direct_gain":0,"program_gain":0,"cash_change":-cost,"remaining":info["remaining"],"forecast":{}}
	if goal=="보유 자금":result["direct_gain"]=-cost
	if offer["type"]=="diplomacy":
		result["direct_gain"]=int(q["goal_add"])
		return result
	if offer["type"]=="cooperation":
		result["cash_change"]=0
		result["forecast"]={"held_cash":q["held_cash"],"cash_due":q["cash_due"],"net":int(q["cash_due"])-int(q["held_cash"]),"payback":0,"material_delta":{}}
		return result
	if offer["type"]=="program":
		result["program_gain"]=1
		if goal=="국가 발전 과제":result["direct_gain"]=1
		if goal=="본토 상업" and q["category"]=="development" and q["action"]=="commerce" and int(q["subject"])==int(game.goal["home"]):result["direct_gain"]=1
	var civil:Dictionary={}
	if offer["type"]=="civil":
		civil=q
		if goal=="본토 상업" and q["kind"]=="commerce" and int(q["id"])==int(game.goal["home"]):result["direct_gain"]=int(q["next"])-int(q["was"])
	elif q.get("category")=="development" and q.get("action") in ["commerce","industry"]:
		var possible:Dictionary=game.government.civil_investment_quote(game,int(q["subject"]),str(q["action"]))
		if not possible.has("error") and int(possible["cash"])==cost:civil=possible
	if not civil.is_empty():
		var base:Dictionary=held if not held.is_empty() else Budget.forecast(game)
		var adjusted:Dictionary=Budget.forecast(game,{},{"role":"civil_investment","quote":civil})
		if not adjusted.is_empty():
			var recurring:Dictionary=Budget.recurring_cash_effect(base,adjusted,cost)
			var changes:Dictionary={}
			for material:String in MATERIALS:changes[material]=int(adjusted["resources"][material])-int(base["resources"][material])
			result["forecast"]={"held_cash":base["cash_due"],"cash_due":adjusted["cash_due"],"net":recurring["net"],"payback":recurring["payback"],"material_delta":changes}
	return result

# A limited set of real, presently executable civilian actions is offered.
# The existing command's quote, reserve and turn restrictions stay authoritative.
static func implementation_offers(game) -> Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var info:=implementation_review(game)
	if info.is_empty() or info["status"]!="active" or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false):return out
	var policy:String=info["policy"]
	if info["goal"]=="해역 확보":
		var allies:Array[Dictionary]=[]
		var treaties:Array[Dictionary]=[]
		var pending:Array[String]=[]
		for peer:String in game.participants:
			var alliance:=regional_alliance_quote(game,peer)
			if alliance.is_empty():continue
			if alliance["action"]=="treaty":treaties.append(alliance)
			elif alliance["agreement"]["accepted"]:allies.append(alliance)
			elif alliance["agreement"]["reason"]=="insufficient_interest":pending.append(peer)
		allies.sort_custom(func(a,b):return int(a["goal_add"])>int(b["goal_add"]) if a["goal_add"]!=b["goal_add"] else a["peer"]<b["peer"])
		treaties.sort_custom(func(a,b):return int(a["potential"])>int(b["potential"]) if a["potential"]!=b["potential"] else a["peer"]<b["peer"])
		if not allies.is_empty():out.append({"type":"diplomacy","quote":allies[0]})
		else:
			var budget:=Budget.forecast(game) if not pending.is_empty() else {}
			var cooperation:Array[Dictionary]=[]
			for peer:String in pending:
				var q:=regional_cooperation_quote(game,peer,budget)
				if not q.is_empty():cooperation.append(q)
			cooperation.sort_custom(func(a,b):return int(a["potential"])>int(b["potential"]) if a["potential"]!=b["potential"] else (int(a["paid"])<int(b["paid"]) if a["paid"]!=b["paid"] else a["peer"]<b["peer"]))
			if not cooperation.is_empty():out.append({"type":"cooperation","quote":cooperation[0]})
			elif not treaties.is_empty():out.append({"type":"diplomacy","quote":treaties[0]})

	if info["goal"]=="본토 상업" and int(info["gap"])>0:
		var home:=int(game.goal["home"])
		var direct:Dictionary=game.government.civil_investment_quote(game,home,"commerce")
		if not direct.has("error") and int(direct["balance"])>=int(info["reserve"]):
			out.append({"type":"civil","quote":direct})
	var order:Array={"industry":["development","civil","trade"],"security":["civil","development","trade"],"trade":["trade","development","civil"],"balanced":["development","trade","civil"]}.get(policy,[])
	if int(info["program_gap"])>0 and out.size()<2:
		for category:String in order:
			var quotes:Array=game.victory.program_options(game,category)
			for q:Dictionary in quotes:
				if int(q["gold"])-int(q["cash"])<int(info["reserve"]):continue
				# When possible, match industrial policy to a real industrial investment.
				if category=="development" and policy=="industry" and q["action"]!="industry":continue
				if out.any(func(o):return o["type"]=="civil" and category=="development" and int(o["quote"]["id"])==int(q["subject"]) and o["quote"]["kind"]==q["action"]):continue
				out.append({"type":"program","quote":q.duplicate(true)})
				break
			if out.size()==2:break
	if out.size()<2:
		var kinds:Array=["industry","commerce"] if policy=="industry" else (["repair","commerce"] if policy=="security" else ["commerce","industry"])
		var home:int=int(game.goal["home"])
		var candidates:Array=[home]
		for port:Dictionary in game.ports:
			if port["owner"]==game.side and int(port["id"])!=home:candidates.append(int(port["id"]))
		for kind:String in kinds:
			for id:int in candidates:
				var q:Dictionary=game.government.civil_investment_quote(game,id,kind)
				if q.has("error") or int(q["balance"])<int(info["reserve"]) or out.has({"type":"civil","quote":q}):continue
				out.append({"type":"civil","quote":q.duplicate(true)})
				break
			if out.size()==2:break
	return out

static func settle(game, record: Dictionary, trade: Dictionary, before_relations: Dictionary) -> void:
	var p:=active(game)
	if p.is_empty():return
	var settled_turn:int=game.turn-1
	if settled_turn<int(p["started"]) or settled_turn>=int(p["started"])+int(p["duration"]):return
	var goals:Dictionary=record.get("goals_after",{})
	var row:Dictionary=goals.get(p["goal"],{})
	if row.is_empty() or int(row["target"])!=int(p["goal_target"]):return
	var reports: Array = p["months"]
	if not reports.is_empty() and int(reports.back()["turn"])>=settled_turn:return
	var rel_changes:Array=[]
	for peer:String in before_relations:
		var after:String=game.diplomacy.relation(game.side,peer)
		if after!=before_relations[peer]:
			rel_changes.append({"peer":peer,"before":before_relations[peer],"after":after})
	var policy:Dictionary=record.get("economic_policy",{})
	var direct:Dictionary=policy.get("direct",{})
	var month:Dictionary={"turn":settled_turn,"policy":str(policy.get("policy","")),"goal":int(row["actual"]),"cash":int(record["after"]["gold"]),"reserve":int(game.trade.cash_reserve),
		"steel":int(record["after"]["steel"]),"food":int(record["after"]["food"]),"oil":int(record["after"]["oil"]),"parts":int(record["after"]["parts"]),"direct":{"gold":int(direct.get("gold",0)),"steel":int(direct.get("steel",0)),"food":int(direct.get("food",0)),"parts":int(direct.get("parts",0))},
		"trade":trade.duplicate(true),"relations":rel_changes}
	reports.append(month)
	record["national_policy_month"]={"started":p["started"],"policy":p["policy"],"goal":p["goal"],"duration":p["duration"],"actual":month.duplicate(true)}
	if settled_turn+1>=int(p["started"])+int(p["duration"]):
		p["status"]="completed"
		p["closed"]=game.turn
		p["outcome"]=outcome(p)

static func outcome(p: Dictionary) -> String:
	var months:Array=p.get("months",[])
	if months.is_empty():return "미확인"
	var last:Dictionary=months.back()
	var policy_months:int=months.filter(func(m):return m["policy"]==p["policy"]).size()
	var reserve_months:int=months.filter(func(m):return int(m["cash"])>=maxi(int(m["reserve"]),int(p.get("committed_reserve",m["reserve"])))).size()
	if int(last["goal"])>=int(p["milestone"]) and policy_months==months.size() and reserve_months==months.size():
		return "달성"
	if int(last["goal"])>int(p["baseline"]) or (int(last["goal"])>=int(p["milestone"]) and policy_months>0):return "부분 달성"
	return "미달"

static func _whole(v:Variant,low:int,high:int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and floorf(float(v))==float(v) and v>=low and v<=high

# Rebuild the authoritative monthly evidence from stored settlements; do not
# manufacture policy results for legacy or inconsistent snapshots.
static func _clean(game, raw: Variant) -> Dictionary:
	if not raw is Dictionary or not enabled(game):return {}
	var policy:String=str(raw.get("policy",""));var goal:String=str(raw.get("goal",""))
	var current:Dictionary=game._council_goal_snapshot().get(goal,{})
	var status:String=str(raw.get("status",""))
	if current.is_empty() or goal=="경과 턴" or not Economy.POLICY_LABELS.has(policy) or status not in STATUSES:
		return {}
	for key:String in ["started","duration","baseline","goal_target","milestone"]:
		if not _whole(raw.get(key),0,100000000):return {}
	var start:=int(raw["started"]);var duration:=int(raw["duration"])
	var baseline:=int(raw["baseline"]);var target:=int(raw["goal_target"]);var milestone:=int(raw["milestone"])
	if raw.has("committed_reserve") and not _whole(raw["committed_reserve"],0,100000000):return {}
	if start<1 or start>game.turn or duration not in DURATIONS or target!=int(current["target"]) or milestone!=(target if baseline>=target else mini(target,baseline+maxi(1,ceili(float(target-baseline)*float(duration)/6.0)))):
		return {}
	var closed:int=game.turn
	if status=="active":
		if game.turn>=start+duration:return {}
	else:
		if not _whole(raw.get("closed"),start,game.turn):return {}
		closed=int(raw["closed"])
		if status=="completed" and closed!=start+duration:return {}
		if status in ["stopped","replaced"] and closed>=start+duration:return {}
	# Keep only commitments whose original journal is still present.
	if game.turn-start>12:return {}
	var rows:Array=[]
	for rec:Variant in game.chronicle:
		if not rec is Dictionary:continue
		var t:int=int(rec.get("turn",0))-1
		if t<start or t>=closed or t>=start+duration:continue
		var tag:Variant=rec.get("national_policy_month")
		if not tag is Dictionary or tag.get("started")!=start or tag.get("goal")!=goal or tag.get("policy")!=policy or tag.get("duration")!=duration:continue
		var m:Variant=tag.get("actual")
		var goals:Variant=rec.get("goals_after",{})
		var observed:Variant=rec.get("after",{})
		var ep:Variant=rec.get("economic_policy",{})
		if not m is Dictionary or not goals is Dictionary or not observed is Dictionary or not ep is Dictionary:return {}
		var g:Variant=goals.get(goal,{})
		if not g is Dictionary or g.get("target")!=target or m.get("goal")!=g.get("actual") or m.get("turn")!=t or m.get("policy")!=ep.get("policy") or m.get("cash")!=observed.get("gold"):return {}
		if t!=start+rows.size():return {}
		for key:String in ["steel","food","parts"]:
			if m.get(key)!=observed.get(key):return {}
		if m.has("oil") and (not _whole(m["oil"],0,9999) or m["oil"]!=observed.get("oil")):return {}
		if not _whole(m.get("reserve"),0,100000000):return {}
		var direct:Variant=m.get("direct");var effect:Variant=ep.get("direct")
		if not direct is Dictionary or not effect is Dictionary:return {}
		for key:String in ["gold","steel","food","parts"]:
			if not _whole(direct.get(key),-100000000,100000000) or direct[key]!=effect.get(key):return {}
		var trade:Variant=m.get("trade");var rel:Variant=m.get("relations")
		if not trade is Dictionary or not rel is Array or not trade.get("partners") is Dictionary:return {}
		for key:String in ["imports","exports","failed"]:
			if not _whole(trade.get(key),0,100000000):return {}
		var volume:=0
		for peer:Variant in trade["partners"]:
			if peer==game.side or not game.participants.has(peer) or not _whole(trade["partners"][peer],1,100000000):return {}
			volume+=int(trade["partners"][peer])
		if volume!=int(trade["imports"])+int(trade["exports"]):return {}
		var names:Array=[]
		for change:Variant in rel:
			if not change is Dictionary or change.get("peer")==game.side or not game.participants.has(change.get("peer")) or change.get("peer") in names or not change.get("before") in RELATIONS or not change.get("after") in RELATIONS or change["before"]==change["after"]:return {}
			names.append(change["peer"])
		var normalized_trade:Dictionary={"imports":int(trade["imports"]),"exports":int(trade["exports"]),"failed":int(trade["failed"]),"partners":{}}
		for peer:String in trade["partners"]:normalized_trade["partners"][peer]=int(trade["partners"][peer])
		if trade.has("by_resource"):
			var detail:Variant=trade["by_resource"]
			if not detail is Dictionary or detail.size()!=MATERIALS.size():return {}
			var sums:Dictionary={"imports":0,"exports":0,"failed":0}
			var normalized_detail:Dictionary={}
			for material:String in MATERIALS:
				var item:Variant=detail.get(material)
				if not item is Dictionary:return {}
				var cleaned:Dictionary={}
				for key:String in ["imports","exports","failed","unfilled_import","unfilled_export"]:
					if not _whole(item.get(key),0,100000000):return {}
					cleaned[key]=int(item[key])
					if sums.has(key):sums[key]+=cleaned[key]
				normalized_detail[material]=cleaned
			for key:String in sums:
				if sums[key]!=normalized_trade[key]:return {}
			# Oil trade is independently measured in the monthly record.
			var oil_flow:Dictionary=game.oil_month_report(rec)
			if not oil_flow.is_empty() and (normalized_detail["oil"]["imports"]!=oil_flow["buy"] or normalized_detail["oil"]["exports"]!=oil_flow["sell"]):return {}
			normalized_trade["by_resource"]=normalized_detail
		var normalized:Dictionary={"turn":t,"policy":str(m["policy"]),"goal":int(m["goal"]),"cash":int(m["cash"]),"reserve":int(m["reserve"]),"steel":int(m["steel"]),"food":int(m["food"]),"parts":int(m["parts"]),
			"direct":{"gold":int(direct["gold"]),"steel":int(direct["steel"]),"food":int(direct["food"]),"parts":int(direct["parts"])},"trade":normalized_trade,"relations":rel.duplicate(true)}
		if m.has("oil"):normalized["oil"]=int(m["oil"])
		rows.append(normalized)
	if rows.size()!=closed-start:return {}
	var p:Dictionary={"started":start,"duration":duration,"policy":policy,"goal":goal,"baseline":baseline,"goal_target":target,"milestone":milestone,"status":status,"months":rows}
	if raw.has("committed_reserve"):p["committed_reserve"]=int(raw["committed_reserve"])
	if status!="active":p["closed"]=closed
	if status=="completed":p["outcome"]=outcome(p)
	return p

static func restore(game, raw:Variant) -> void:
	game.national_policy_plan.clear()
	if not raw is Dictionary:return
	var current:=_clean(game,raw.get("current"))
	var prior:=_clean(game,raw.get("previous"))
	if not current.is_empty():game.national_policy_plan["current"]=current
	if not prior.is_empty() and prior["status"]!="active" and (current.is_empty() or int(prior["closed"])<=int(current["started"])):
		game.national_policy_plan["previous"]=prior
