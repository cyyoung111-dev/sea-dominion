extends RefCounted
## Planning uses actual settlement on isolated copies; it never submits orders.
const Economy = preload("res://scripts/economy/economy_state.gd")
const Trade = preload("res://scripts/economy/trade_state.gd")

static func forecast(game, added_route: Dictionary = {}, adjustment: Dictionary = {}) -> Dictionary:
	var economy := Economy.new()
	economy.nation = game.economy.nation
	economy.policy = game.economy.policy
	economy.gold = game.economy.gold
	economy.resources = game.economy.resources.duplicate(true)
	var lengths: Array = game.naval.lengths(game.side)
	var ports: Array = game.ports
	match str(adjustment.get("role","")):
		"administration":
			ports = game.ports.duplicate(true)
			if not economy.develop(ports[int(adjustment["port"])],"commerce"):
				return {}
		"operations": economy.resources["oil"] -= 2
		"logistics": economy.resources["parts"] -= 2
		"shipyard":
			economy.gold -= int(adjustment.get("cost",0))
			if adjustment.get("action","")=="build":
				economy.resources["steel"] -= int(adjustment.get("steel",0))
			else:
				economy.resources["parts"] -= 2
	economy.settle(ports,game.side,lengths,1.0,true,game.government.administrator_income(game))
	var produced: Dictionary = {}
	for key in economy.resources:
		produced[key] = int(economy.resources[key])-int(game.economy.resources[key])
	var trade := Trade.new()
	trade.policy = game.trade.policy
	trade.cash_reserve = game.trade.cash_reserve
	if adjustment.get("role","") == "finance" and adjustment.get("action","") != "oil_route":
		trade.policy = adjustment["policy"]
		trade.cash_reserve = int(adjustment["reserve"])
	trade.routes = game.trade.routes.duplicate(true)
	if not added_route.is_empty():
		trade.routes.append(added_route.duplicate(true))
	trade.foreign = game.trade.foreign.duplicate(true)
	trade.treasury = game.trade.treasury.duplicate(true)
	trade.settle(game.side,ports,economy,game.diplomacy)
	var changes: Dictionary = {}
	for key in economy.resources:
		changes[key] = int(economy.resources[key])-int(game.economy.resources[key])
	var fleets := 0
	for fleet: Dictionary in game.naval.fleets:
		if fleet["side"] == game.side and game.combat.strength(fleet,game.naval.ships)>0:
			fleets += 1
	var reserve: int = maxi(45,int(trade.cash_reserve)+economy.last_upkeep*(1 if trade.policy=="liquidity" else 0))
	return {"cash_delta":economy.gold-game.economy.gold,"cash_due":economy.gold,"income":economy.last_income,"upkeep":economy.last_upkeep,"resources":economy.resources,"delta":changes,"production_delta":produced,"fleet_oil":fleets*2,"reserve":reserve,"cash_now":game.economy.gold}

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


static func oil_route(game, budget: Dictionary) -> Dictionary:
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
		if partner==game.side or not game.trade.foreign.has(partner) or not game.diplomacy.relation(game.side,partner) in ["ally","peace","truce"]:
			continue
		var price: int = game.trade.quotation("oil",partner)
		var quantity: int = mini(need,mini(int(game.trade.foreign[partner]["oil"]),maxi(0,int((int(budget["cash_due"])-int(budget["reserve"]))/float(price)))))
		if quantity<=0:
			continue
		for port: Dictionary in game.ports:
			if port["owner"]!=partner:
				continue
			var route := {"partner":partner,"origin":origin,"destination":int(port["id"]),"resource":"oil","quantity":quantity,"direction":"buy","paused":false}
			var adjusted := forecast(game,route)
			var delivered: int = int(adjusted["resources"]["oil"])-int(budget["resources"]["oil"])
			if delivered>0 and int(adjusted["cash_due"])>=int(budget["reserve"]) and (best.is_empty() or delivered>int(best["delivered"]) or (delivered==int(best["delivered"]) and price<int(best["price"]))):
				best = {"action":"oil_route","route":route,"delivered":delivered,"price":price,"cost":0}
			break
	return best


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
static func reserve_comparison(held: Dictionary, adopted: Dictionary) -> Dictionary:
	if not held.has("cash_due") or not held.has("reserve") or not adopted.has("cash_due") or not adopted.has("reserve"):
		return {}
	var without: int = int(held["cash_due"])-int(held["reserve"])
	var with_plan: int = int(adopted["cash_due"])-int(adopted["reserve"])
	return {"held_buffer":without,"adopted_buffer":with_plan,"crosses_floor":without>=0 and with_plan<0}
