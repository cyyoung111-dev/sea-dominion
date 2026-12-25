extends RefCounted
const POLICIES = {
	"balanced": {"target":[100,100,100,100],"floor":[40,40,40,40],"buffer":0},
	"stockpile": {"target":[160,160,180,160],"floor":[80,80,100,80],"buffer":0},
	"liquidity": {"target":[70,90,90,70],"floor":[45,60,60,45],"buffer":1}
}
const RESOURCES = ["steel","food","oil","parts"]
const Scenario = preload("res://scripts/core/scenario_state.gd")
const CANALS := {"suez":{"label":"수에즈 운하","controller":"uk"},"panama":{"label":"파나마 운하","controller":"us"}}
var opening_year: int = 1939
var legacy_opening: bool = false
var policy: String = "balanced"
var cash_reserve: int = 0
var routes: Array = []
var foreign: Dictionary = {}
var treasury: Dictionary = {}
var last: Array = []
var oil_buyer_links: Dictionary = {}
var oil_reactions: Array[Dictionary] = []
const OIL_EXPORT_FLOOR := 8
const OIL_BUYER_RESERVE := 55
const OIL_SHORTFALL := 30
const OIL_ORDER_CAP := 6
func initialize(nations: Array) -> void:
	routes.clear()
	policy = "balanced"
	cash_reserve = 0
	foreign.clear()
	treasury.clear()
	last.clear()
	oil_buyer_links.clear()
	oil_reactions.clear()
	for side in nations:
		foreign[side] = {"steel": 80, "food": 90, "oil": 60, "parts": 60}
		treasury[side] = 340
func route_blocker(side: String, partner: String, resource: String, quantity: int, direction: String, origin: int, destination: int, ports: Array, diplomacy, replacing: int = -1) -> String:
	if side == partner or not foreign.has(partner):
		return "trade_partner"
	if not diplomacy.relation(side,partner) in ["ally","peace","truce"]:
		return "trade_relation"
	if not foreign[partner].has(resource) or quantity <= 0 or quantity > 9999 or not direction in ["buy","sell"]:
		return "trade_terms"
	if replacing < -1 or replacing >= routes.size() or (replacing == -1 and routes.size() >= 4):
		return "trade_limit"
	if origin < 0 or destination < 0 or origin >= ports.size() or destination >= ports.size():
		return "trade_ports"
	if ports[origin]["owner"] != side or ports[destination]["owner"] != partner:
		return "trade_owner"
	for i in range(routes.size()):
		if i==replacing: continue
		var route: Dictionary=routes[i]
		if route["partner"] == partner and route["resource"] == resource and route["direction"] == direction and route["origin"] == origin and route["destination"] == destination:
			return "trade_duplicate"
	return ""

func add_route(side: String, partner: String, resource: String, quantity: int, direction: String, origin: int, destination: int, ports: Array, diplomacy) -> bool:
	if not route_blocker(side,partner,resource,quantity,direction,origin,destination,ports,diplomacy).is_empty():
		return false
	routes.append({"partner": partner, "resource": resource, "quantity": quantity, "direction": direction, "origin": origin, "destination": destination, "paused": false})
	return true
func toggle_route(index: int) -> bool:
	if index < 0 or index >= routes.size():
		return false
	routes[index]["paused"] = not bool(routes[index].get("paused",false))
	last.clear()
	return true

static func _suez_west(region: int, lon: float) -> bool:
	return region in [1,2,4] and lon>=-35.0 and lon<=50.0

static func _suez_east(region: int, lon: float) -> bool:
	return region==3 or (region==0 and lon>=95.0)

static func _panama_atlantic(region: int, lon: float) -> bool:
	return region==1 and lon< -35.0

static func _panama_pacific(region: int, lon: float) -> bool:
	return region==0 and (lon< -85.0 or lon>=95.0)

static func canal_for(a: Dictionary, b: Dictionary) -> String:
	var geo_a: Array = a.get("geo",[])
	var geo_b: Array = b.get("geo",[])
	if geo_a.is_empty() or geo_b.is_empty():
		return ""
	var ra := int(a.get("region",-1))
	var rb := int(b.get("region",-1))
	var la := float(geo_a[0])
	var lb := float(geo_b[0])
	if (_suez_west(ra,la) and _suez_east(rb,lb)) or (_suez_west(rb,lb) and _suez_east(ra,la)):
		return "suez"
	if (_panama_atlantic(ra,la) and _panama_pacific(rb,lb)) or (_panama_atlantic(rb,lb) and _panama_pacific(ra,la)):
		return "panama"
	return ""

func canal_open(id: String, side: String, diplomacy) -> bool:
	if not CANALS.has(id):
		return true
	var controller := str(CANALS[id]["controller"])
	if controller==side:
		return true
	var relation: String = diplomacy.relation(side,controller) if diplomacy.relations.has(controller) else Scenario.opening_relation(side,controller,opening_year,legacy_opening)
	return relation in ["ally","peace","truce"]

func civilian_transit(route: Dictionary, side: String, ports: Array, diplomacy) -> Dictionary:
	var origin := int(route.get("origin",-1))
	var destination := int(route.get("destination",-1))
	var contracted := int(route.get("quantity",0))
	var id := canal_for(ports[origin],ports[destination]) if origin>=0 and origin<ports.size() and destination>=0 and destination<ports.size() else ""
	var open := canal_open(id,side,diplomacy)
	return {"id":id,"open":open,"contracted":contracted,"ceiling":contracted if open else floori(contracted*0.75)}

func quotation(resource: String, partner: String) -> int:
	var stock: int = int(foreign[partner][resource])
	return maxi(2, ceili({"steel":3,"food":2,"oil":4,"parts":4}[resource] * (1.5 if stock < 25 else (0.8 if stock > 150 else 1.0))))

func limits(resource: String) -> Array:
	var i: int = RESOURCES.find(resource)
	var cfg: Dictionary = POLICIES[policy]
	return [cfg["target"][i],cfg["floor"][i]]

# Keep the actual trade floor and the council's advisory minimum distinct.
func reserve_breakdown(upkeep: int) -> Dictionary:
	var configured := maxi(0,cash_reserve)
	var extra := maxi(0,upkeep)*int(POLICIES[policy]["buffer"])
	var trade_floor := configured+extra
	return {"configured":configured,"upkeep_buffer":extra,"trade_floor":trade_floor,
		"advisory_floor":maxi(45,trade_floor),"advisory_extra":maxi(0,45-trade_floor)}

func projection() -> Dictionary:
	var result := {"buy":0,"sell":0}
	for route in routes:
		if not route.get("paused",false):
			result[route["direction"]] += int(route["quantity"]) * quotation(route["resource"],route["partner"])
	return result

# Rival orders follow their own treasury, shortage and shared sea region, not
# the player's routes. Only the existing export ledger holds the oil offered.
func allocate_rival_oil(game, ports: Array, settle_rivals: bool) -> Dictionary:
	var pools := {}
	if settle_rivals: oil_reactions.clear()
	var buyers: Array=game.ai.economies.keys().filter(func(n):return int(game.ai.economies[n].resources["oil"])<OIL_SHORTFALL and int(game.ai.economies[n].gold)>=OIL_BUYER_RESERVE+4)
	if buyers.is_empty():
		return pools
	buyers.sort_custom(func(a,b):
		var aa: int=game.ai.economies[a].resources["oil"]
		var bb: int=game.ai.economies[b].resources["oil"]
		return aa<bb if aa!=bb else str(a)<str(b))
	var regions := {}
	for port: Dictionary in ports:
		var nation: String=port["owner"]
		if not game.ai.economies.has(nation): continue
		if not regions.has(nation): regions[nation]={}
		regions[nation][int(port["region"])]=true
	var opening := {}
	for supplier: String in regions:
		if foreign.has(supplier): opening[supplier]=int(foreign[supplier]["oil"])
	var orders: Array[Dictionary]=[]
	for buyer: String in buyers:
		var stock: int=game.ai.economies[buyer].resources["oil"]
		var wallet: int=game.ai.economies[buyer].gold
		var own: Dictionary=regions.get(buyer,{})
		var prior: String=game.trade.oil_buyer_links.get(buyer,"")
		var need:=mini(OIL_ORDER_CAP,OIL_SHORTFALL-stock)
		var provider := ""
		var best := OIL_EXPORT_FLOOR
		for supplier: String in opening:
			if supplier==buyer or not game.diplomacy.relation(buyer,supplier) in ["ally","peace","truce"]:
				continue
			var available: int=opening[supplier]
			if available<=OIL_EXPORT_FLOOR: continue
			if not own.keys().any(func(region):return regions[supplier].has(region)): continue
			var price:int=quotation("oil",supplier)
			if wallet-OIL_BUYER_RESERVE<price: continue
			# A usable regular supplier is preferred over speculative switching.
			if supplier==prior and available-OIL_EXPORT_FLOOR>=need and wallet-OIL_BUYER_RESERVE>=need*price:
				provider=supplier
				break
			if available<best or (available==best and not provider.is_empty() and supplier>=provider): continue
			provider=supplier
			best=available
		if not provider.is_empty():
			if not pools.has(provider): pools[provider]={"price":quotation("oil",provider),"rivals":0,"taken":0}
			var pool: Dictionary=pools[provider]
			pool["rivals"]+=1
			orders.append({"buyer":buyer,"supplier":provider,"previous":prior,"quantity":need})
		elif settle_rivals and not prior.is_empty():
			oil_reactions.append({"buyer":buyer,"from":prior,"to":"","amount":0})
	for order: Dictionary in orders:
		var supplier: String=order["supplier"]
		var buyer_wallet=game.ai.economies[order["buyer"]]
		var pool: Dictionary=pools[supplier]
		var price: int=pool["price"]
		var count:=mini(int(order["quantity"]),mini(maxi(0,int(foreign[supplier]["oil"])-OIL_EXPORT_FLOOR),maxi(0,floori(float(int(buyer_wallet.gold)-OIL_BUYER_RESERVE)/price))))
		if count<=0:
			if settle_rivals and not str(order["previous"]).is_empty():
				oil_reactions.append({"buyer":order["buyer"],"from":order["previous"],"to":"","amount":0})
			continue
		pool["taken"]+=count
		foreign[supplier]["oil"]-=count
		treasury[supplier]+=count*price
		if settle_rivals:
			buyer_wallet.resources["oil"]+=count
			buyer_wallet.gold-=count*price
			var buyer: String=order["buyer"]
			oil_buyer_links[buyer]=supplier
			oil_reactions.append({"buyer":buyer,"from":order["previous"],"to":supplier,"amount":count})
	return pools

# A third party may buy from the same exporter only when an open player steel
# order and that party's own shortage compete for limited, reachable stock.
# Forecast uses cloned trade/economy state and never debits a live AI account.
func allocate_rival_steel(game, ports: Array, economy, settle_rivals: bool) -> Array[Dictionary]:
	var results: Array[Dictionary]=[]
	var orders: Array=routes.filter(func(r):return r["resource"]=="steel" and r["direction"]=="buy" and not r.get("paused",false))
	if orders.is_empty(): return results
	var regions: Dictionary={}
	for port: Dictionary in ports:
		var owner: String=port["owner"]
		if not game.ai.economies.has(owner): continue
		if not regions.has(owner): regions[owner]={}
		regions[owner][port["region"]]=true
	var target: int=int(limits("steel")[0])
	var gap: int=maxi(0,target-int(economy.resources["steel"]))
	var available_cash: int=maxi(0,int(economy.gold)-int(reserve_breakdown(int(economy.last_upkeep))["trade_floor"]))
	if gap==0 or available_cash==0: return results
	var buyers: Array=regions.keys().filter(func(n): return n!=game.side and int(game.ai.economies[n].resources["steel"])<40)
	buyers.sort_custom(func(a,b):
		var x: int=game.ai.economies[a].resources["steel"]
		var y: int=game.ai.economies[b].resources["steel"]
		return x<y if x!=y else str(a)<str(b))
	var visited: Dictionary={}
	var used_buyers: Dictionary={}
	for route: Dictionary in orders:
		var supplier: String=route["partner"]
		var own_port: int=route["origin"]
		var export_port: int=route["destination"]
		if visited.has(supplier) or not regions.has(supplier) or not foreign.has(supplier) or not _steel_trade_open(game.diplomacy,game.side,supplier) or own_port<0 or own_port>=ports.size() or export_port<0 or export_port>=ports.size() or ports[own_port]["owner"]!=game.side or ports[export_port]["owner"]!=supplier: continue
		var before: int=foreign[supplier]["steel"]
		if before<=0: continue
		var price: int=quotation("steel",supplier)
		var request: int=mini(int(civilian_transit(route,game.side,ports,game.diplomacy)["ceiling"]),mini(gap,available_cash/price))
		if request<=0: continue
		visited[supplier]=true
		for buyer: String in buyers:
			if buyer==supplier or used_buyers.has(buyer) or not _steel_trade_open(game.diplomacy,buyer,supplier): continue
			if not regions[buyer].has(ports[export_port]["region"]): continue
			var wallet=game.ai.economies[buyer]
			var quantity: int=mini(8,mini(40-int(wallet.resources["steel"]),maxi(0,int(wallet.gold)-45)/price))
			if quantity<=0 or before>=request+quantity: continue
			var delivered: int=mini(before,quantity)
			foreign[supplier]["steel"]-=delivered
			treasury[supplier]+=delivered*price
			if settle_rivals:
				wallet.gold-=delivered*price
				wallet.resources["steel"]+=delivered
			results.append({"buyer":buyer,"supplier":supplier,"amount":delivered,"paid":delivered*price})
			used_buyers[buyer]=true
			break
		var player_potential: int=mini(request,int(foreign[supplier]["steel"]))
		gap-=player_potential
		available_cash=maxi(0,available_cash-player_potential*quotation("steel",supplier))
	return results

func _steel_trade_open(diplomacy,buyer: String,supplier: String) -> bool:
	return diplomacy.relation(buyer,supplier) in ["peace","ally","truce"]

func restore_oil_links(raw: Variant, participants: Array, player: String) -> void:
	oil_buyer_links.clear()
	oil_reactions.clear()
	if not raw is Dictionary or raw.size()>participants.size(): return
	for buyer: Variant in raw:
		var supplier: Variant=raw[buyer]
		if buyer is String and supplier is String and buyer!=supplier and buyer!=player and supplier!=player and participants.has(buyer) and participants.has(supplier):
			oil_buyer_links[buyer]=supplier

func settle(side: String, ports: Array, economy, diplomacy, oil_market: Dictionary = {}) -> void:
	last.clear()
	for route in routes:
		if route.get("paused",false):
			last.append({"status":"paused","amount":0})
			continue
		var partner: String = route["partner"]
		var resource: String = route["resource"]
		if ports[route["origin"]]["owner"] != side or ports[route["destination"]]["owner"] != partner or not diplomacy.relation(side, partner) in ["ally", "peace", "truce"]:
			last.append({"status": "blocked", "amount": 0})
			continue
		var stock: int = foreign[partner][resource]
		var price: int = quotation(resource,partner)
		var buying: bool = route["direction"] == "buy"
		var transit := civilian_transit(route,side,ports,diplomacy)
		if buying and resource=="oil":
			var pool: Dictionary=oil_market.get(partner,{})
			var opening_stock: int=stock+int(pool.get("taken",0))
			var floor_stock := OIL_EXPORT_FLOOR if not pool.is_empty() else 0
			if not pool.is_empty(): price=int(pool["price"])
			var target_gap: int=maxi(0,int(limits(resource)[0])-int(economy.resources[resource]))
			var possible: int=mini(int(transit["ceiling"]),target_gap)
			var spendable: int=int(economy.gold)-int(reserve_breakdown(int(economy.last_upkeep))["trade_floor"])
			var affordable := maxi(0,floori(float(spendable)/price))
			var available := maxi(0,stock-floor_stock)
			var wanted:=mini(possible,affordable)
			var oil_amount:=mini(wanted,available)
			var no_competition:=mini(wanted,maxi(0,opening_stock-floor_stock))
			var oil_status := "delivered" if oil_amount>0 else ("canal_detour" if int(transit["ceiling"])<=0 else ("reserve" if wanted<=0 else "shortage"))
			var report := {"status":oil_status,"amount":oil_amount,"price":price,"transit":transit,
				"oil_rivals":int(pool.get("rivals",0)),"oil_crowding":no_competition-oil_amount,
				"oil_reserve":mini(wanted,opening_stock)-no_competition,
				"oil_cash":maxi(0,mini(possible,available)-oil_amount)}
			if oil_amount>0:
				economy.gold-=oil_amount*price
				treasury[partner]+=oil_amount*price
				economy.resources["oil"]+=oil_amount
				foreign[partner]["oil"]-=oil_amount
			last.append(report)
			continue
		var amount: int = mini(transit["ceiling"], stock if buying else int(economy.resources[resource]))
		if int(transit["ceiling"])<=0:
			last.append({"status":"canal_detour","amount":0,"transit":transit})
			continue
		amount = mini(amount, 9999 - (int(economy.resources[resource]) if buying else stock))
		amount = mini(amount, floori(float(economy.gold if buying else treasury[partner]) / price))
		if amount > 0:
			var boundary: Array = limits(resource)
			var held: int = int(economy.resources[resource])
			if buying:
				var floor_cash: int = int(reserve_breakdown(int(economy.last_upkeep))["trade_floor"])
				amount = mini(amount, mini(int(boundary[0])-held, floori(float(economy.gold-floor_cash)/price)))
			else:
				amount = mini(amount,held-int(boundary[1]))
			if amount <= 0:
				last.append({"status":"reserve","amount":0,"transit":transit})
				continue
		if amount <= 0:
			last.append({"status": "shortage", "amount": 0,"transit":transit})
			continue
		var sign_value: int = 1 if buying else -1
		economy.gold -= sign_value * amount * price
		treasury[partner] += sign_value * amount * price
		economy.resources[resource] += sign_value * amount
		foreign[partner][resource] -= sign_value * amount
		last.append({"status": "delivered", "amount": amount, "price": price,"transit":transit})
