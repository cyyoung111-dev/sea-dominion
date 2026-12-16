extends RefCounted
var routes: Array = []
var foreign: Dictionary = {}
var treasury: Dictionary = {}
var last: Array = []
func initialize(nations: Array) -> void:
	routes.clear()
	foreign.clear()
	treasury.clear()
	last.clear()
	for side in nations:
		foreign[side] = {"steel": 80, "food": 90, "oil": 60, "parts": 60}
		treasury[side] = 340
func add_route(side: String, partner: String, resource: String, quantity: int, direction: String, origin: int, destination: int, ports: Array, diplomacy) -> bool:
	if side == partner or not foreign.has(partner) or not foreign[partner].has(resource) or quantity <= 0 or quantity > 9999 or not direction in ["buy", "sell"] or routes.size() >= 4:
		return false
	if origin < 0 or destination < 0 or origin >= ports.size() or destination >= ports.size():
		return false
	if ports[origin]["owner"] != side or ports[destination]["owner"] != partner or not diplomacy.relation(side, partner) in ["ally", "peace", "truce"]:
		return false
	for route in routes:
		if route["partner"] == partner and route["resource"] == resource and route["direction"] == direction and route["origin"] == origin and route["destination"] == destination:
			return false
	routes.append({"partner": partner, "resource": resource, "quantity": quantity, "direction": direction, "origin": origin, "destination": destination})
	return true
func settle(side: String, ports: Array, economy, diplomacy) -> void:
	last.clear()
	for route in routes:
		var partner: String = route["partner"]
		var resource: String = route["resource"]
		if ports[route["origin"]]["owner"] != side or ports[route["destination"]]["owner"] != partner or not diplomacy.relation(side, partner) in ["ally", "peace", "truce"]:
			last.append({"status": "blocked", "amount": 0})
			continue
		var stock: int = foreign[partner][resource]
		var price: int = maxi(2, ceili({"steel": 3, "food": 2, "oil": 4, "parts": 4}[resource] * (1.5 if stock < 25 else (0.8 if stock > 150 else 1.0))))
		var buying: bool = route["direction"] == "buy"
		var amount: int = mini(route["quantity"], stock if buying else int(economy.resources[resource]))
		amount = mini(amount, 9999 - (int(economy.resources[resource]) if buying else stock))
		amount = mini(amount, floori(float(economy.gold if buying else treasury[partner]) / price))
		if amount <= 0:
			last.append({"status": "shortage", "amount": 0})
			continue
		var sign_value: int = 1 if buying else -1
		economy.gold -= sign_value * amount * price
		treasury[partner] += sign_value * amount * price
		economy.resources[resource] += sign_value * amount
		foreign[partner][resource] -= sign_value * amount
		last.append({"status": "delivered", "amount": amount, "price": price})
