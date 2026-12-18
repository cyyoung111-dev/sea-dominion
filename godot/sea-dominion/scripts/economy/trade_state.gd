extends RefCounted
const POLICIES = {
	"balanced": {"target":[100,100,100,100],"floor":[40,40,40,40],"buffer":0},
	"stockpile": {"target":[160,160,180,160],"floor":[80,80,100,80],"buffer":0},
	"liquidity": {"target":[70,90,90,70],"floor":[45,60,60,45],"buffer":1}
}
const RESOURCES = ["steel","food","oil","parts"]
var policy: String = "balanced"
var cash_reserve: int = 0
var routes: Array = []
var foreign: Dictionary = {}
var treasury: Dictionary = {}
var last: Array = []
func initialize(nations: Array) -> void:
	routes.clear()
	policy = "balanced"
	cash_reserve = 0
	foreign.clear()
	treasury.clear()
	last.clear()
	for side in nations:
		foreign[side] = {"steel": 80, "food": 90, "oil": 60, "parts": 60}
		treasury[side] = 340
func route_blocker(side: String, partner: String, resource: String, quantity: int, direction: String, origin: int, destination: int, ports: Array, diplomacy) -> String:
	if side == partner or not foreign.has(partner):
		return "trade_partner"
	if not diplomacy.relation(side,partner) in ["ally","peace","truce"]:
		return "trade_relation"
	if not foreign[partner].has(resource) or quantity <= 0 or quantity > 9999 or not direction in ["buy","sell"]:
		return "trade_terms"
	if routes.size() >= 4:
		return "trade_limit"
	if origin < 0 or destination < 0 or origin >= ports.size() or destination >= ports.size():
		return "trade_ports"
	if ports[origin]["owner"] != side or ports[destination]["owner"] != partner:
		return "trade_owner"
	for route in routes:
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

func quotation(resource: String, partner: String) -> int:
	var stock: int = int(foreign[partner][resource])
	return maxi(2, ceili({"steel":3,"food":2,"oil":4,"parts":4}[resource] * (1.5 if stock < 25 else (0.8 if stock > 150 else 1.0))))

func limits(resource: String) -> Array:
	var i: int = RESOURCES.find(resource)
	var cfg: Dictionary = POLICIES[policy]
	return [cfg["target"][i],cfg["floor"][i]]

func projection() -> Dictionary:
	var result := {"buy":0,"sell":0}
	for route in routes:
		if not route.get("paused",false):
			result[route["direction"]] += int(route["quantity"]) * quotation(route["resource"],route["partner"])
	return result

func settle(side: String, ports: Array, economy, diplomacy) -> void:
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
		var amount: int = mini(route["quantity"], stock if buying else int(economy.resources[resource]))
		amount = mini(amount, 9999 - (int(economy.resources[resource]) if buying else stock))
		amount = mini(amount, floori(float(economy.gold if buying else treasury[partner]) / price))
		if amount > 0:
			var boundary: Array = limits(resource)
			var held: int = int(economy.resources[resource])
			if buying:
				var floor_cash: int = cash_reserve + int(economy.last_upkeep) * int(POLICIES[policy]["buffer"])
				amount = mini(amount, mini(int(boundary[0])-held, floori(float(economy.gold-floor_cash)/price)))
			else:
				amount = mini(amount,held-int(boundary[1]))
			if amount <= 0:
				last.append({"status":"reserve","amount":0})
				continue
		if amount <= 0:
			last.append({"status": "shortage", "amount": 0})
			continue
		var sign_value: int = 1 if buying else -1
		economy.gold -= sign_value * amount * price
		treasury[partner] += sign_value * amount * price
		economy.resources[resource] += sign_value * amount
		foreign[partner][resource] -= sign_value * amount
		last.append({"status": "delivered", "amount": amount, "price": price})
