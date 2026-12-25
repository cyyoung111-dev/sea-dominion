extends RefCounted
## Planning uses actual settlement on isolated copies; it never submits orders.
const TradeLedger = preload("res://scripts/core/monthly_trade_ledger.gd")
const StrategicBalance = preload("res://scripts/core/strategic_balance.gd")
const Economy = preload("res://scripts/economy/economy_state.gd")
const Trade = preload("res://scripts/economy/trade_state.gd")
const Yard = preload("res://scripts/core/yard_readiness.gd")

static func forecast(game, added_route: Dictionary = {}, adjustment: Dictionary = {}, development: Dictionary = {}) -> Dictionary:
	var economy := Economy.new()
	economy.nation = game.economy.nation
	economy.policy = game.economy.policy
	economy.oil_sector_rate = game.economy.oil_sector_rate
	economy.material_storage_balance = game.economy.material_storage_balance
	economy.port_overhead_balance = game.economy.port_overhead_balance
	economy.surplus_balance = game.economy.surplus_balance
	economy.parts_surplus_balance = game.economy.parts_surplus_balance
	economy.policy_tradeoffs = game.economy.policy_tradeoffs
	economy.strategy_balance_v2 = game.economy.strategy_balance_v2
	economy.gold = game.economy.gold
	economy.resources = game.economy.resources.duplicate(true)
	economy.projects_enabled = game.economy.projects_enabled
	economy.facilities = game.economy.facilities.duplicate(true)
	economy.research.completed.assign(game.economy.research.completed)
	var lengths: Array = game.naval.lengths(game.side)
	var ports: Array = game.ports
	for entry: Dictionary in [adjustment,development]:
		match str(entry.get("role","")):
			"economic_policy":
				if not economy.policy_tradeoffs or not Economy.POLICY_LABELS.has(entry.get("policy","")):
					return {}
				economy.policy = str(entry["policy"])
			"administration":
				ports = game.ports.duplicate(true)
				if not economy.develop(ports[int(entry["port"])],"commerce"):
					return {}
			"civil_investment":
				var q: Dictionary = entry["quote"]
				var id: int = int(q["id"])
				if q.has("error") or game.government.civil_investment_quote(game,id,str(q["kind"]))!=q:
					return {}
				ports = game.ports.duplicate()
				ports[id] = ports[id].duplicate(true)
				if not game.government.apply_civil_investment_terms(economy,ports[id],q):
					return {}
			"treaty_preview": economy.gold -= int(entry.get("cost",0))
			"operations": economy.resources["oil"] -= 2
			"logistics": economy.resources["parts"] -= 2
			"shipyard":
				economy.gold -= int(entry.get("cost",0))
				if entry.get("action","")=="build":
					economy.resources["steel"] -= int(entry.get("steel",0))
				else:
					economy.resources["parts"] -= 2
	economy.settle(ports,game.side,lengths,1.0,true,game.government.administrator_income(game))
	var produced: Dictionary = {}
	for key in economy.resources:
		produced[key] = int(economy.resources[key])-int(game.economy.resources[key])
	var usage:Dictionary={}
	if game.strategic_balance_enabled:usage=StrategicBalance.consume(economy,StrategicBalance.demand(ports,game.side,lengths))
	var trade := Trade.new()
	trade.policy = game.trade.policy
	trade.cash_reserve = game.trade.cash_reserve
	trade.opening_year = game.trade.opening_year
	trade.legacy_opening = game.trade.legacy_opening
	if adjustment.get("role","") == "finance" and adjustment.get("action","") != "oil_route":
		trade.policy = adjustment["policy"]
		trade.cash_reserve = int(adjustment["reserve"])
	trade.routes = game.trade.routes.duplicate(true)
	var replace_at := int(adjustment.get("replace_trade_index",adjustment.get("council_oil_index",-1)))
	if replace_at>=0 and replace_at<trade.routes.size():
		if adjustment.has("replace_trade_route"):
			trade.routes[replace_at]=adjustment["replace_trade_route"].duplicate(true)
		elif adjustment.has("council_oil_route"):
			trade.routes[replace_at]=adjustment["council_oil_route"].duplicate(true)
		else:
			trade.routes[replace_at]["paused"]=true
	if not added_route.is_empty():
		trade.routes.append(added_route.duplicate(true))
	trade.foreign = game.trade.foreign.duplicate(true)
	trade.treasury = game.trade.treasury.duplicate(true)
	var oil_market := trade.allocate_rival_oil(game,ports,false)
	trade.allocate_rival_steel(game,ports,economy,false)
	trade.settle(game.side,ports,economy,game.diplomacy,oil_market)
	var trade_flows: Dictionary = {}
	for key in economy.resources:
		trade_flows[key] = {"buy":0,"sell":0}
	for i in range(trade.routes.size()):
		var route: Dictionary = trade.routes[i]
		trade_flows[route["resource"]][route["direction"]] += int(trade.last[i].get("amount",0))
	var changes: Dictionary = {}
	for key in economy.resources:
		changes[key] = int(economy.resources[key])-int(game.economy.resources[key])
	var fleets := 0
	for fleet: Dictionary in game.naval.fleets:
		if fleet["side"] == game.side and game.combat.strength(fleet,game.naval.ships)>0:
			fleets += 1
	var reserve_terms: Dictionary = trade.reserve_breakdown(int(economy.last_upkeep))
	var reserve: int = int(reserve_terms["advisory_floor"])
	var cash_receipts:=TradeLedger.totals(TradeLedger.rows(trade.routes,trade.last))
	return {"contract_paid":cash_receipts["paid"],"contract_received":cash_receipts["received"],"trade_flows":trade_flows,"last_trade":trade.last,"cash_delta":economy.gold-game.economy.gold,"cash_due":economy.gold,"income":economy.last_income,"upkeep":economy.last_upkeep,"resources":economy.resources,"delta":changes,"production_delta":produced,"resource_usage":usage,"policy_effect":economy.last_policy_effect.duplicate(),"fleet_oil":fleets*2,"reserve":reserve,"reserve_terms":reserve_terms,"cash_now":game.economy.gold}

# Test campaigns previously omitted the ordinary policy comparison and kept
# excess passive income. New historical test starts reuse the existing
# administrative-cost model only where its projected surplus can support it.
# These are game tuning thresholds, not historical financial statistics.
static func configure_trial_economy(game) -> Dictionary:
	if game.turn!=1 or game.alternate_history or not game.economy.material_storage_balance:
		return {}
	var economy=game.economy
	economy.policy_tradeoffs=true
	var before:=forecast(game)
	var threshold:=maxi(75,ceili(economy.gold*0.20))
	if int(before["cash_delta"])>=threshold:
		economy.strategy_balance_v2=true
		var adjusted:=forecast(game)
		if int(adjusted["cash_delta"])<maxi(15,ceili(economy.gold*0.05)) or int(adjusted["cash_due"])<int(adjusted["reserve"]):
			economy.strategy_balance_v2=false
	var after:=forecast(game)
	return {"regular_operating_costs":economy.strategy_balance_v2,"baseline":int(before["cash_delta"]),"surplus":int(after["cash_delta"]),"cost":int(after["upkeep"])-int(before["upkeep"])}

# Finance prioritizes the actual forecast reserve and national cash target;
# otherwise the most depleted material relative to its storage target.
# A choice with no measurable direct benefit is never scored as advice.
static func economic_policy_recommendation(game, alternatives: Dictionary) -> Dictionary:
	var held: Dictionary = alternatives.get(game.economy.policy,{})
	if held.is_empty():
		return {}
	var cash_goal := 0
	for condition: Array in game.outcome.get("conditions",[]):
		if condition[0]=="보유 자금":
			cash_goal=int(condition[2])
	var trade: Dictionary = alternatives.get("trade",{})
	var cash_needed: bool = int(held["cash_due"])<maxi(int(held["reserve"]),cash_goal)
	if cash_needed and not trade.is_empty() and int(trade["policy_effect"]["gold"])>0 and int(trade["cash_due"])>=int(held["cash_due"]):
		return {"choice":"trade","metric":"gold","target":int(trade["policy_effect"]["gold"]),"reason":"cash"}
	var best: Dictionary = {}
	var ratio := 1.0
	for metric: String in ["food","steel","parts"]:
		var choice := "security" if metric=="food" else "industry"
		var after: Dictionary = alternatives.get(choice,{})
		if after.is_empty() or int(after["policy_effect"][metric])<=0 or int(after["cash_due"])<int(after["reserve"]):
			continue
		var current := float(held["resources"][metric])/float(Economy.STORAGE_RESERVES[metric])
		if current<ratio and int(after["resources"][metric])>=int(held["resources"][metric]):
			ratio=current
			best={"choice":choice,"metric":metric,"target":int(after["policy_effect"][metric]),"reason":"stock"}
	return best

static func economic_policy_alternatives(game) -> Dictionary:
	var values := {}
	for choice: String in Economy.POLICY_LABELS:
		values[choice]=forecast(game,{},{"role":"economic_policy","policy":choice})
	return values

# Keep the same quotation and confirmation across domestic and council
# screens. Policy is a monthly operating choice, and does not spend up front.
static func economic_policy_quote(game, choice: String) -> Dictionary:
	if not game.economy.policy_tradeoffs or not Economy.POLICY_LABELS.has(choice) or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or choice==game.economy.policy or int(game.government.used.get("economic_policy",0))==game.turn:
		return {}
	var alternatives := economic_policy_alternatives(game)
	var before: Dictionary = alternatives.get(game.economy.policy,{})
	var after: Dictionary = alternatives.get(choice,{})
	if after.is_empty():
		return {}
	var adviser: String = str(game.government.appointments.get("finance",""))
	if game.government.person_entry(adviser,game.side,game.current_date()[0]).is_empty():
		adviser = ""
	return {"turn":game.turn,"from":game.economy.policy,"to":choice,"before":before,"after":after,"adviser":adviser,"recommendation":economic_policy_recommendation(game,alternatives)}

static func confirm_economic_policy(game, quote: Dictionary) -> bool:
	if quote.is_empty() or economic_policy_quote(game,str(quote.get("to","")))!=quote:
		return false
	var current: Dictionary = game.monthly_snapshot()
	game.economy.policy = str(quote["to"])
	game.government.used["economic_policy"] = game.turn
	var review := {"role":"finance","expected":"월말 정책 운영 결과 검토","projected_gold":int(quote["after"]["cash_due"]),
		"economic_policy":{"from":quote["from"],"to":quote["to"],"adviser":quote["adviser"],"forecast":quote["after"]["policy_effect"]}}
	var recommendation: Dictionary = quote["recommendation"]
	if not str(quote["adviser"]).is_empty() and recommendation.get("choice")==quote["to"]:
		review["advice"]={"person":quote["adviser"],"kind":"policy","metric":recommendation["metric"],"target":recommendation["target"]}
	for key: String in ["steel","food","oil","parts"]:
		review["projected_"+key]=int(quote["after"]["resources"][key])
	game.record_council_dispatch("경제 정책 · "+str(Economy.POLICY_LABELS[quote["to"]]),"정책 확정 · 즉시 차감 없음",current,review)
	return true

## Compare recurring domestic cash, excluding the one-time outlay and trade execution.
static func recurring_cash_effect(base: Dictionary, plan: Dictionary, cost: int) -> Dictionary:
	var income: int = int(plan["income"])-int(base["income"])
	var upkeep: int = int(plan["upkeep"])-int(base["upkeep"])
	var net: int = income-upkeep
	return {"income":income,"upkeep":upkeep,"net":net,
		"payback":ceili(cost/float(net)) if net>0 and cost>0 else 0}

## Rank affordable projects by actual next-month benefit before the one-time cost.
## Keep category rankings separate; cash and material units are not interchangeable.
static func civilian_candidates(game, kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var base: Dictionary = forecast(game)
	for port: Dictionary in game.ports:
		if port["owner"]!=game.side:
			continue
		var q: Dictionary = game.government.civil_investment_quote(game,int(port["id"]),kind)
		if q.has("error"):
			continue
		var plan: Dictionary = forecast(game,{},{"role":"civil_investment","quote":q})
		if plan.is_empty():
			continue
		var effect := recurring_cash_effect(base,plan,int(q["cash"]))
		var resources := {}
		for key in plan["resources"]:
			resources[key] = int(plan["production_delta"][key])-int(base["production_delta"][key])+(int(q["parts"]) if key=="parts" else 0)
		var gain: int = effect["net"] if kind=="commerce" else int(resources["steel"])+int(resources["food"])+int(resources["parts"])+int(resources["oil"])
		out.append({"quote":q,"rank":gain,"cash":effect["income"],"cash_effect":effect,"resources":resources,"cash_due":plan["cash_due"]})
	out.sort_custom(func(a,b):
		if a["rank"]!=b["rank"]:
			return a["rank"]>b["rank"]
		if a["quote"]["cash"]!=b["quote"]["cash"]:
			return a["quote"]["cash"]<b["quote"]["cash"]
		return a["quote"]["id"]<b["quote"]["id"])
	return out

## Actual settlement estimates for all resources, not contracted tonnage.
static func resource_supply(game, budget: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for resource: String in ["steel","food","oil","parts"]:
		var limits: Array = game.trade.limits(resource)
		var stock := int(game.economy.resources[resource])
		var projected := int(budget["resources"][resource])
		var target := int(limits[0])
		var floor_stock := int(limits[1])
		var trigger := mini(target,maxi(floor_stock+10,ceili(target*0.5)))
		var balance := projected-stock
		var buy := clampi(maxi(trigger-projected,-balance if projected<ceili(target*0.85) else 0),0,20)
		var sell := clampi(mini(projected-maxi(target,floor_stock),balance),0,20) if buy==0 else 0
		rows.append({"resource":resource,"stock":stock,"projected":projected,
			"domestic":budget["production_delta"][resource],"buy":budget["trade_flows"][resource]["buy"],
			"sell":budget["trade_flows"][resource]["sell"],"request":buy if buy>0 else sell,
			"direction":"buy" if buy>0 else "sell","floor":floor_stock,"target":target})
	return rows

static func supply_offer(game, budget: Dictionary, row: Dictionary, only_partner: String = "", adjustment: Dictionary = {}) -> Dictionary:
	var request := int(row["request"])
	if request<=0 or game.trade.routes.size()>=4:
		return {}
	var home := int(game.goal.get("home",-1))
	var origins: Array[int] = []
	var destinations: Dictionary = {}
	for port: Dictionary in game.ports:
		var id := int(port["id"])
		var owner: String = port["owner"]
		if owner==game.side:
			if id==home:
				origins.push_front(id)
			else:
				origins.append(id)
		elif (only_partner.is_empty() or owner==only_partner) and game.trade.foreign.has(owner) and game.diplomacy.relation(game.side,owner) in ["ally","peace","truce"]:
			if not destinations.has(owner):
				destinations[owner] = []
			destinations[owner].append(id)
	var best: Dictionary = {}
	for partner: String in destinations:
		var route: Dictionary = {}
		for origin: int in origins:
			for destination: int in destinations[partner]:
				if game.trade.route_blocker(game.side,partner,row["resource"],request,row["direction"],origin,destination,game.ports,game.diplomacy).is_empty():
					route = {"partner":partner,"origin":origin,"destination":destination,"resource":row["resource"],"quantity":request,"direction":row["direction"],"paused":false}
					break
			if not route.is_empty():
				break
		if route.is_empty():
			continue
		var estimate := forecast(game,route,adjustment)
		var delivery: Dictionary = estimate["last_trade"].back()
		var amount := int(delivery.get("amount",0))
		var buying: bool = route["direction"]=="buy"
		if not buying:
			amount = mini(amount,maxi(0,int(row["projected"])-int(row["target"])))
		if amount <= 0:
			continue
		var price := int(delivery["price"])
		if best.is_empty() or amount>int(best["delivered"]) or (amount==int(best["delivered"]) and ((buying and price<int(best["price"])) or (not buying and price>int(best["price"])))):
			var detour: bool = not bool(delivery.get("transit",{}).get("open",true))
			route["quantity"] = mini(request,ceili(float(amount)/0.75)) if detour else amount
			best = {"route":route,"delivered":amount,"price":price,"turn":game.turn,"side":game.side,"reserve":int(game.trade.cash_reserve)+int(budget["upkeep"])*(1 if game.trade.policy=="liquidity" else 0)}
	return best

# Preview one possible contract at a time after the actual one-off treaty cost.
# No treaty, order, or delivery is committed by a review.
static func treaty_trade_preview(game, partner: String) -> Dictionary:
	if not game.government.treaty_blocker(game,partner).is_empty() or int(game.government.used.get("diplomacy",0))==game.turn:return {}
	var adjustment:Dictionary={"role":"treaty_preview","cost":30}
	var held:=forecast(game)
	var booked:=forecast(game,{},adjustment)
	var options:Array[Dictionary]=[]
	for row:Dictionary in resource_supply(game,booked):
		var resource:String=row["resource"]
		if resource=="oil" or row["direction"]!="buy":continue
		if game.trade.routes.any(func(route):return route["partner"]==partner and route["resource"]==resource and route["direction"]=="buy"):continue
		var quote:=supply_offer(game,booked,row,partner,adjustment)
		if not quote.is_empty():options.append(quote)
	var oil:=oil_route(game,booked,partner,adjustment)
	if not oil.is_empty():options.append(oil)
	var offers:Array[Dictionary]=[]
	for quote:Dictionary in options:
		var route:Dictionary=quote["route"]
		var plan:=forecast(game,route,adjustment)
		var delivery:Dictionary=plan["last_trade"].back()
		var amount:int=int(delivery.get("amount",0))
		var price:int=int(delivery.get("price",0))
		if amount<=0 or price<=0 or int(plan["cash_due"])<int(plan["reserve"]):continue
		offers.append({"resource":route["resource"],"quantity":route["quantity"],"delivered":amount,"price":price,"paid":amount*price,"cash_due":plan["cash_due"],"reserve":plan["reserve"]})
	return {"cost":30,"held_cash":held["cash_due"],"treaty_cash":booked["cash_due"],"reserve":booked["reserve"],"offers":offers}

## Compare exactly the same occupied route slot. Other contracts retain order and priority.
static func _material_terms(game, index: int, route: Dictionary) -> Dictionary:
	var estimated := forecast(game,{},{"replace_trade_index":index,"replace_trade_route":route})
	var item: Dictionary = estimated["last_trade"][index]
	var amount := int(item.get("amount",0))
	var price := int(item.get("price",0))
	return {"route":route,"delivered":amount,"price":price,"paid":amount*price,"cash":estimated["cash_due"],"stock":estimated["resources"][route["resource"]]}

static func material_review(game, partner: String, resource: String) -> Dictionary:
	if not game.foreign_council_enabled() or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or resource not in ["food","steel","parts"]:
		return {}
	var entry: Dictionary=game.foreign_council_contracts(partner).get(resource,{})
	var i: int=game.foreign_council_route_index(partner,entry)
	if i<0 or game.trade.routes[i].get("paused",false):
		return {}
	var route: Dictionary=game.trade.routes[i].duplicate(true)
	var review := {"index":i,"turn":game.turn,"side":game.side,"keep":_material_terms(game,i,route),"reduce":{},"switch":{}}
	var smaller := maxi(1,ceili(float(route["quantity"])/2.0))
	if smaller<int(route["quantity"]) and game.trade.route_blocker(game.side,partner,resource,smaller,"buy",route["origin"],route["destination"],game.ports,game.diplomacy,i).is_empty():
		var reduced:=route.duplicate(true)
		reduced["quantity"]=smaller
		var terms:=_material_terms(game,i,reduced)
		if int(terms["delivered"])>0:
			review["reduce"]=terms
	if int(review["keep"]["delivered"])>=int(entry.get("expected",route["quantity"])) and int(review["keep"]["delivered"])>0 and int(entry.get("receipt",{}).get("amount",route["quantity"]))>=int(entry.get("expected",route["quantity"])):
		return review
	var seen := {}
	var origin: int=int(route["origin"])
	if game.ports[origin]["owner"]!=game.side:
		origin=int(game.goal.get("home",-1))
	for port: Dictionary in game.ports:
		var nation: String=port["owner"]
		var destination: int=int(port["id"])
		if nation in [game.side,partner] or seen.has(nation) or not game.participants.has(nation) or not game.trade.foreign.has(nation) or int(game.trade.foreign[nation].get(resource,0))<=0:
			continue
		if game.trade.routes.any(func(r): return r["partner"]==nation and r["direction"]=="buy" and r["resource"]==resource):
			continue # Do not overwrite that country's separate council record.
		if not game.trade.route_blocker(game.side,nation,resource,route["quantity"],"buy",origin,destination,game.ports,game.diplomacy,i).is_empty():
			continue
		seen[nation]=true
		var candidate:=route.duplicate(true)
		candidate.merge({"partner":nation,"origin":origin,"destination":destination},true)
		var terms:=_material_terms(game,i,candidate)
		var best: Dictionary=review["switch"]
		if int(terms["delivered"])>0 and (best.is_empty() or terms["delivered"]>best["delivered"] or (terms["delivered"]==best["delivered"] and terms["paid"]<best["paid"])):
			review["switch"]=terms
	return review

static func confirm_material_review(game, action: String, reviewed: Dictionary) -> bool:
	if action not in ["reduce","switch"] or reviewed.get(action,{}).is_empty():
		return false
	var original: Dictionary=reviewed["keep"]["route"]
	var fresh:=material_review(game,original["partner"],original["resource"])
	if fresh!=reviewed:
		return false
	var terms: Dictionary=fresh[action].duplicate(true)
	var replacement: Dictionary=terms["route"]
	game.trade.routes[int(fresh["index"])]=replacement
	game.trade.last.clear()
	terms["previous_partner"]=original["partner"]
	terms["previous_quantity"]=original["quantity"]
	game.record_foreign_council_action(replacement["partner"],"supply",game.diplomacy.relation(game.side,replacement["partner"]),replacement,terms)
	return true

static func confirm_supply_offer(game, quote: Dictionary) -> bool:
	if game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or quote.is_empty():
		return false
	var budget := forecast(game)
	for row: Dictionary in resource_supply(game,budget):
		if row["resource"]==quote.get("route",{}).get("resource","") and supply_offer(game,budget,row)==quote:
			var route: Dictionary = quote["route"]
			return game.trade.add_route(game.side,route["partner"],route["resource"],route["quantity"],route["direction"],route["origin"],route["destination"],game.ports,game.diplomacy)
	return false

static func commerce(game, budget: Dictionary, points: int) -> Dictionary:
	if points < 1:
		return {}
	var best: Dictionary = {}
	for port: Dictionary in game.ports:
		var id: int = int(port["id"])
		if port["owner"]!=game.side or game.government.used.get(str(id),0)==game.turn:
			continue
		var cost: int = game.economy.development_cost(port,"commerce")
		if cost<0 or int(budget["cash_now"])-cost<int(budget["reserve"]):
			continue
		var exposure := 0
		for neighbor: int in game.ai.adjacent_ports(id):
			var holder: String = game.ports[neighbor]["owner"]
			if holder != game.side and game.diplomacy.relation(game.side,holder) == "war":
				exposure += 1
		if best.is_empty() or exposure < int(best["exposure"]) or (exposure == int(best["exposure"]) and (cost < int(best["cost"]) or (cost == int(best["cost"]) and id == int(game.goal["home"])))):
			best = {"port":id,"cost":cost,"exposure":exposure}
	return best

static func support_hint(budget: Dictionary) -> String:
	var resources: Dictionary = budget["resources"]
	if int(budget["fleet_oil"])>0 and int(resources["oil"])<int(budget["fleet_oil"]):
		return "석유 우선 · 기존 교역로와 비축 확인. 모든 함대 이동은 보류하세요."
	if int(resources["parts"])<4:
		return "부품 우선 · 보급과 수리 중 먼저 할 일을 고르세요."
	if int(budget["cash_due"])<int(budget["reserve"]):
		return "예비금 우선 · 큰 지출은 다음 달로 미루세요."
	if int(budget["fleet_oil"])>0 and int(budget["delta"]["oil"])==0:
		return "석유 순유입 0 · 반복 출항 전 수입로와 상대 재고를 확인하세요."
	return "현재 생산·교역 기준으로 정산됩니다. 새 명령과 전황 변화는 미반영입니다."


static func oil_route(game, budget: Dictionary, only_partner: String = "", adjustment: Dictionary = {}) -> Dictionary:
	if game.trade.routes.size() >= 4 or int(budget["fleet_oil"])<=0 or int(budget["delta"]["oil"])>=int(budget["fleet_oil"]):
		return {}
	for route: Dictionary in game.trade.routes:
		if route["resource"]=="oil" and route["direction"]=="buy" and not route.get("paused",false):
			return {} # review the existing route rather than open a competing one
	var origin: int = int(game.goal["home"])
	if game.ports[origin]["owner"] != game.side:
		return {}
	var need: int = maxi(1,int(budget["fleet_oil"])-int(budget["delta"]["oil"]))
	var best: Dictionary = {}
	for partner: String in game.participants:
		if (not only_partner.is_empty() and partner!=only_partner) or partner==game.side or not game.trade.foreign.has(partner) or not game.diplomacy.relation(game.side,partner) in ["ally","peace","truce"]:
			continue
		var price: int = game.trade.quotation("oil",partner)
		var quantity: int = mini(need,mini(int(game.trade.foreign[partner]["oil"]),maxi(0,int((int(budget["cash_due"])-int(budget["reserve"]))/float(price)))))
		if quantity<=0:
			continue
		for port: Dictionary in game.ports:
			if port["owner"]!=partner:
				continue
			var route := {"partner":partner,"origin":origin,"destination":int(port["id"]),"resource":"oil","quantity":quantity,"direction":"buy","paused":false}
			if not game.trade.route_blocker(game.side,partner,"oil",quantity,"buy",origin,int(port["id"]),game.ports,game.diplomacy).is_empty():
				continue
			var adjusted := forecast(game,route,adjustment)
			var delivered: int = int(adjusted["resources"]["oil"])-int(budget["resources"]["oil"])
			if delivered>0 and int(adjusted["cash_due"])>=int(budget["reserve"]) and (best.is_empty() or delivered>int(best["delivered"]) or (delivered==int(best["delivered"]) and price<int(best["price"]))):
				best = {"action":"oil_route","route":route,"delivered":delivered,"price":price,"cost":0}
			break
	return best


static func oil_comparison(game, index: int) -> Dictionary:
	if index<0 or index>=game.trade.routes.size():
		return {}
	var current: Dictionary=game.trade.routes[index]
	if current["resource"]!="oil" or current["direction"]!="buy":
		return {}
	var paused: bool=current.get("paused",false)
	var live: Dictionary=current.duplicate(true)
	live["paused"]=false
	var resume_ok: bool=game.ports[current["origin"]]["owner"]==game.side and game.ports[current["destination"]]["owner"]==current["partner"] and game.diplomacy.relation(game.side,current["partner"]) in ["ally","peace","truce"]
	var base := forecast(game,{},{"council_oil_index":index,"council_oil_route":live}) if paused else forecast(game)
	var keep: Dictionary=base["last_trade"][index]
	var hold := forecast(game,{},{"council_oil_index":index})
	var choices: Array[Dictionary]=[]
	if game.ports[current["origin"]]["owner"]==game.side:
		for nation: String in game.participants:
			if nation in [game.side,current["partner"]] or not game.trade.foreign.has(nation) or not game.diplomacy.relation(game.side,nation) in ["ally","peace","truce"]:
				continue
			var destination: int=game.ports.find_custom(func(p):return p["owner"]==nation)
			if destination<0: continue
			var route: Dictionary=live.duplicate(true)
			route["partner"]=nation
			route["destination"]=destination
			if game.trade.routes.any(func(r):return r["partner"]==nation and r["resource"]=="oil" and r["direction"]=="buy" and int(r["origin"])==int(current["origin"]) and int(r["destination"])==destination): continue
			choices.append({"route":route,"stock":game.trade.foreign[nation]["oil"]})
	choices.sort_custom(func(a,b):return a["stock"]>b["stock"] if a["stock"]!=b["stock"] else str(a["route"]["partner"])<str(b["route"]["partner"]))
	var alt: Dictionary={}
	for row: Dictionary in choices.slice(0,4):
		var trial := forecast(game,{},{"council_oil_index":index,"council_oil_route":row["route"]})
		var actual: Dictionary=trial["last_trade"][index]
		if int(actual["amount"])<=0: continue
		var cost:int=int(actual["amount"])*int(actual.get("price",0))
		if alt.is_empty() or int(actual["amount"])>int(alt["arrival"]) or (int(actual["amount"])==int(alt["arrival"]) and cost<int(alt["paid"])):
			alt={"route":row["route"],"arrival":int(actual["amount"]),"paid":cost,"oil":int(trial["resources"]["oil"]),"cash":int(trial["cash_due"])}
	return {"month":game.turn,"index":index,"route":current.duplicate(true),"resume_ok":resume_ok,
		"keep":{"arrival":int(keep["amount"]),"paid":int(keep["amount"])*int(keep.get("price",0)),"oil":int(base["resources"]["oil"]),"cash":int(base["cash_due"])},
		"hold":{"arrival":0,"paid":0,"oil":int(hold["resources"]["oil"]),"cash":int(hold["cash_due"])},"alternate":alt}

## Includes only settlement of existing plans and the selected order, not the opponent's future moves.
static func alternatives(game, role: String, proposal: Dictionary) -> Dictionary:
	var adjusted := proposal.duplicate(true)
	adjusted["role"] = role
	var route: Dictionary = proposal.get("route",{}) if role=="finance" else {}
	if role in ["diplomacy","intelligence"]:
		return {} # Future diplomacy / intelligence result is not predictable or disclosed.
	return forecast(game,route,adjusted)

static func short_comparison(base: Dictionary, later: Dictionary) -> String:
	if later.is_empty():
		return "다음 달 변화는 확정할 수 없습니다."
	return "보류 대비 다음 달: 자금 %+d백만 · 석유 %+d · 부품 %+d" % [
		int(later["cash_due"])-int(base["cash_due"]),
		int(later["resources"]["oil"])-int(base["resources"]["oil"]),
		int(later["resources"]["parts"])-int(base["resources"]["parts"])]


# Separate a proposal's forecast and the projected reserve. This is advice,
# never a spending gate or a forecast of enemy actions.
# Isolate recurring income and operating cost from one-time investment.
# This is a constant-state comparison, not a prediction of future events.
static func commerce_return(game, id: int) -> Dictionary:
	if id<0 or id>=game.ports.size() or game.ports[id]["owner"]!=game.side:
		return {}
	var cost: int = game.economy.development_cost(game.ports[id],"commerce")
	if cost<0:
		return {}
	var lengths: Array = game.naval.lengths(game.side)
	var base: Dictionary = game.economy.monthly_finances(game.ports,game.side,lengths,true)
	var ports: Array = game.ports.duplicate()
	ports[id]=ports[id].duplicate(true)
	ports[id]["commerce"]=int(ports[id]["commerce"])+1
	var after: Dictionary = game.economy.monthly_finances(ports,game.side,lengths,true)
	var recurring: int=int(after["net"])-int(base["net"])
	return {"cost":cost,"income_delta":int(after["income"])-int(base["income"]),"upkeep_delta":int(after["upkeep"])-int(base["upkeep"]),
		"net_delta":recurring,"six_month_delta":6*recurring-cost,"payback_months":ceili(float(cost)/recurring) if recurring>0 else -1}

static func reserve_comparison(held: Dictionary, adopted: Dictionary) -> Dictionary:
	if not held.has("cash_due") or not held.has("reserve") or not adopted.has("cash_due") or not adopted.has("reserve"):
		return {}
	var without: int = int(held["cash_due"])-int(held["reserve"])
	var with_plan: int = int(adopted["cash_due"])-int(adopted["reserve"])
	return {"held_buffer":without,"adopted_buffer":with_plan,"crosses_floor":without>=0 and with_plan<0}


# Compare only known, currently executable orders; previews cannot queue either action.
static func capital_options(game, held: Dictionary = {}, preferred_hull: String = "") -> Dictionary:
	var home := int(game.goal.get("home",-1))
	if home<0 or home>=game.ports.size() or game.ports[home]["owner"]!=game.side or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false):
		return {}
	var choices := Yard.catalog(game,home,true).filter(func(row):return row["state"]=="ready")
	var yard := Yard.earliest(choices)
	for choice: Dictionary in choices:
		if choice["id"]==preferred_hull and not preferred_hull.is_empty():
			yard = choice
			break
	var quote: int = game.economy.development_cost(game.ports[home],"commerce")
	if game.government.used.get(str(home),0)==game.turn:
		quote = -1
	var opening_cash: int = game.economy.gold
	var opening_steel: int = game.economy.resources["steel"]
	var reserve_now := maxi(45,int(game.trade.cash_reserve))
	var baseline := held if not held.is_empty() else forecast(game)
	var ship_order := {} if yard.is_empty() else {"role":"shipyard","action":"build","cost":yard["cost"],"steel":yard["steel"]}
	var development := {} if quote<0 else {"role":"administration","port":home}
	var rows: Array[Dictionary] = []
	for key: String in ["hold","yard","commerce","both"]:
		var want_yard := key in ["yard","both"]
		var want_development := key in ["commerce","both"]
		if (want_yard and ship_order.is_empty()) or (want_development and development.is_empty()):
			continue
		var spent := (int(yard["cost"]) if want_yard else 0)+(quote if want_development else 0)
		var cash_now := opening_cash-spent
		var steel_now := opening_steel-(int(yard["steel"]) if want_yard else 0)
		var estimate: Dictionary = {}
		if cash_now>=0 and steel_now>=0:
			estimate = baseline if key=="hold" else forecast(game,{},ship_order if want_yard else {},development if want_development else {})
		rows.append({"key":key,"cost":spent,"cash_now":cash_now,"steel_now":steel_now,
			"reserve_gap":maxi(0,reserve_now-cash_now),"month":estimate,
			"month_gap":maxi(0,int(estimate["reserve"])-int(estimate["cash_due"])) if not estimate.is_empty() else 0,
			"extra_income":int(estimate["income"])-int(baseline["income"]) if not estimate.is_empty() else 0,
			"cash_effect":recurring_cash_effect(baseline,estimate,spent) if not estimate.is_empty() else {}})
	var guidance := capital_reserve_guidance(rows)
	var alternate := {}
	if quote>=0 and not yard.is_empty() and guidance["action"]!="both":
		alternate = _reserve_safe_build(game,choices,yard,development,quote,reserve_now)
	return {"yard":yard,"home":home,"commerce_cost":quote,"reserve_now":reserve_now,"rows":rows,"guidance":guidance,"choices":choices,"alternate":alternate}

# Keep original build visible. An alternative is advisory and is evaluated with the same
# actual month-end calculation, including trade, rather than assuming all savings carry over.
static func _reserve_safe_build(game, choices: Array[Dictionary], selected: Dictionary, development: Dictionary, commerce_cost: int, reserve_now: int) -> Dictionary:
	var ordered: Array[Dictionary] = choices.filter(func(row):
		return row["affordable"] and int(row["cost"])<int(selected["cost"]) and int(game.economy.gold)-int(row["cost"])-commerce_cost>=reserve_now)
	ordered.sort_custom(func(a,b):
		return a["due"]<b["due"] if a["due"]!=b["due"] else (a["cost"]<b["cost"] if a["cost"]!=b["cost"] else a["id"]<b["id"]))
	var checked := {}
	for option: Dictionary in ordered:
		var key := "%d:%d" % [option["cost"],option["steel"]]
		if checked.has(key):
			continue
		checked[key] = true
		var order := {"role":"shipyard","action":"build","cost":option["cost"],"steel":option["steel"]}
		var estimate := forecast(game,{},order,development)
		if not estimate.is_empty() and int(estimate["cash_due"])>=int(estimate["reserve"]):
			return {"ship":option,"saved":int(selected["cost"])-int(option["cost"]),"due_delta":int(option["due"])-int(selected["due"]),
				"cash_now":int(game.economy.gold)-int(option["cost"])-commerce_cost,"cash_due":estimate["cash_due"]}
	return {}

# Reserve advice is optional, not a permission check. Cash, immediate reserves, and projected
# month-end reserves are independent: a positive projection may not cover today's decision.
static func capital_reserve_guidance(rows: Array[Dictionary]) -> Dictionary:
	var floors := {}
	for row: Dictionary in rows:
		var blocker := ""
		if int(row.get("steel_now",0))<0:
			blocker = "steel"
		elif row["month"].is_empty() or int(row["cash_now"])<0:
			blocker = "cash"
		elif int(row["reserve_gap"])>0:
			blocker = "reserve_now"
		elif int(row["month_gap"])>0:
			blocker = "reserve_month"
		floors[row["key"]] = blocker
	var hold_reason: String = floors.get("hold","")
	var both_reason: String = floors.get("both","missing")
	var yard: bool = floors.get("yard","missing")==""
	var commerce: bool = floors.get("commerce","missing")==""
	var action := "hold_choice"
	if not hold_reason.is_empty():
		action = "hold_floor"
	elif both_reason.is_empty():
		action = "both"
	elif yard and commerce:
		action = "either"
	elif yard:
		action = "yard"
	elif commerce:
		action = "commerce"
	elif floors.size()<2:
		action = "no_options"
	return {"action":action,"hold_reason":hold_reason,"both_reason":both_reason}


# Advice derives from the same read-only scenarios. Offices weigh different trade-offs;
# a player may use any existing order flow without changing authorization or affordability.
static func capital_staff_positions(options: Dictionary) -> Dictionary:
	if options.is_empty():
		return {}
	var by_key := {}
	for row: Dictionary in options["rows"]:
		by_key[row["key"]] = row
	var safe := func(key: String) -> bool:
		var scenario: Dictionary = by_key.get(key,{})
		return not scenario.is_empty() and not scenario["month"].is_empty() and int(scenario["reserve_gap"])==0 and int(scenario["month_gap"])==0
	var alt: Dictionary = options["alternate"]
	var shipyard := "yard" if safe.call("yard") else ("alternate" if not alt.is_empty() else "hold")
	var home := "both" if safe.call("both") else ("alternate" if not alt.is_empty() else ("commerce" if safe.call("commerce") else "hold"))
	var alternative_row := {} if alt.is_empty() else {"cash_now":alt["cash_now"],"month":{"cash_due":alt["cash_due"]}}
	var positions := {}
	var recommendations := {"shipyard":shipyard,"finance":"hold","administration":home}
	for role: String in recommendations:
		var key: String = recommendations[role]
		var result: Dictionary = alternative_row if key=="alternate" else by_key.get(key,{})
		positions[role] = {"key":key,"cash_now":result.get("cash_now",0),"month":result.get("month",{}).get("cash_due",0)}
	return positions


# Resolve only the concrete orders implied by an office's proposal. A combined
# proposal remains two independent reviews; it is never a two-order command.
static func capital_staff_review(options: Dictionary, role: String, kind: String) -> Dictionary:
	var focus: Dictionary = capital_staff_positions(options).get(role,{})
	var key: String = focus.get("key","")
	if kind=="build" and key in ["yard","both","alternate"]:
		var offer: Dictionary = options["alternate"]["ship"] if key=="alternate" else options["yard"]
		if not offer.is_empty() and offer["affordable"]:
			return {"home":options["home"],"key":key,"hull":offer["id"],"cost":offer["cost"],"due":offer["due"],"steel":offer["steel"],"cash_now":focus["cash_now"],"month":focus["month"]}
	if kind=="commerce" and key in ["commerce","both","alternate"] and int(options["commerce_cost"])>=0:
		return {"home":options["home"],"key":key,"cost":options["commerce_cost"],"cash_now":focus["cash_now"],"month":focus["month"]}
	return {}

# Unified civilian economic/strategic comparison. All options below are
# existing canonical quotes. Forecast and equipment output are distinct:
# a completed facility's rated contribution is not a guaranteed treasury gain.
static func strategy_review(game) -> Dictionary:
	if not game.staff_council_enabled or not game.economy.policy_tradeoffs or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false):return {}
	var held:=forecast(game)
	var goal_rows:Dictionary=game._council_goal_snapshot()
	var cash_goal:int=int(goal_rows.get("보유 자금",{}).get("target",0))
	var plan:Dictionary=game.national_policy_plan.get("current",{})
	var horizon:int=maxi(0,int(plan.get("duration",3))-plan.get("months",[]).size()) if plan.get("status")=="active" else 3
	var reserve:int=maxi(int(held["reserve"]),int(plan.get("committed_reserve",0))) if plan.get("status")=="active" else int(held["reserve"])
	var rows:=resource_supply(game,held)
	var metric:String="gold"
	var reason:String="reserve" if int(held["cash_due"])<reserve else "cash_goal" if cash_goal>int(held["cash_due"]) else "balance"
	var pressure:Dictionary={}
	var lowest:float=INF
	for row:Dictionary in rows:
		var ratio:float=float(row["projected"])/float(maxi(1,int(row["target"])))
		if int(row["request"])>0 and row["direction"]=="buy" and ratio<lowest:
			pressure=row;lowest=ratio
	# An actual falling below the floor is urgent even with a cash target.
	if not pressure.is_empty() and (int(pressure["projected"])<int(pressure["floor"]) or reason=="balance"):
		metric=pressure["resource"];reason="stock"
	var offers:Array[Dictionary]=[]
	# Compare genuine policy changes; a candidate must improve the selected
	# metric and preserve current and committed reserve on the same simulation.
	if int(game.government.used.get("economic_policy",0))!=game.turn:
		var alternatives:=economic_policy_alternatives(game)
		var winner:String=""
		var gain:int=0
		for policy:String in alternatives:
			if policy==game.economy.policy:continue
			var a:Dictionary=alternatives[policy]
			var benefit:int=int(a["cash_due"])-int(held["cash_due"]) if metric=="gold" else int(a["resources"][metric])-int(held["resources"][metric])
			if benefit>gain and int(a["cash_due"])>=reserve:
				gain=benefit;winner=policy
		if not winner.is_empty():
			var q:=economic_policy_quote(game,winner)
			if not q.is_empty():offers.append({"type":"policy","quote":q,"forecast":q["after"]})
	# One real long-term civilian facility, not an invented output increase.
	var kind:String={"gold":"market","food":"food","oil":"refinery","parts":"workshop","steel":"steelworks"}[metric]
	var home:int=int(game.goal["home"])
	var ids:Array[int]=[home]
	for port:Dictionary in game.ports:
		if port["owner"]==game.side and int(port["id"])!=home:ids.append(int(port["id"]))
	for id:int in ids:
		var built:Dictionary=game.economy.facilities.get(str(id),{})
		var upgrade:bool=built.get("kind","")==kind and int(built.get("level",0))==1
		var project:Dictionary=game.economy.project_quote(game,id,kind,upgrade)
		if project.has("error") or int(project["balance"])<reserve:continue
		var spec:Array=game.economy.INFRASTRUCTURE[kind]
		offers.append({"type":"project","quote":project,"rated":int(spec[6]),"first_settlement":int(project["ready"])+1})
		break
	# The market option uses the canonical current supply/offer/confirmation
	# path; projected settlement checks actual partner stock and competition.
	var candidates:Array=rows.filter(func(row):return row["resource"]==metric and row["direction"]=="buy" and int(row["request"])>0)
	if metric=="gold":
		candidates=rows.filter(func(row):return row["direction"]=="sell" and int(row["request"])>0)
		candidates.sort_custom(func(a,b):return int(a["request"])>int(b["request"]))
	for row:Dictionary in candidates:
		var supply:=supply_offer(game,held,row)
		if supply.is_empty():continue
		var scenario:=forecast(game,supply["route"])
		if int(scenario["cash_due"])<reserve:continue
		offers.append({"type":"supply","quote":supply,"forecast":scenario})
		break
	var trade_actual:Array[Dictionary]=[]
	if game.trade.last.size()==game.trade.routes.size():
		for i:int in range(game.trade.routes.size()):
			var route:Dictionary=game.trade.routes[i]
			var receipt:Dictionary=game.trade.last[i]
			if not route.get("paused",false):
				trade_actual.append({"partner":route["partner"],"material":route["resource"],"direction":route["direction"],"amount":int(receipt.get("amount",0)),"price":int(receipt.get("price",0)),"relation":game.diplomacy.relation(game.side,route["partner"])})
	var last:Dictionary=game.last_settlement_record()
	var actual:Dictionary={}
	if not last.is_empty() and last.get("after") is Dictionary and last.get("before") is Dictionary:
		for key:String in ["gold","steel","food","oil","parts"]:
			actual[key]=int(last["after"].get(key,0))-int(last["before"].get(key,0))
	return {"metric":metric,"reason":reason,"held":held,"rows":rows,"pressure":pressure,"reserve":reserve,"cash_goal":cash_goal,"horizon":horizon,"offers":offers,
		"trade_actual":trade_actual,"actual":actual,"project":game.economy.project.duplicate(true),"project_notice":game.economy.project_notice,"turn":game.turn}
