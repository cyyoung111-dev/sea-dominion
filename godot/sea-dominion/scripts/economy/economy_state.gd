extends RefCounted
const COMMAND_COMMERCE_BONUS := 6
const SPECIALIZATIONS = preload("res://data/economic_specializations.json")
var nation: String = ""
var gold: int = 340
var resources: Dictionary = {"steel": 90, "food": 100, "oil": 45, "parts": 60}
var policy: String = "balanced"
var last_income: int = 0
var last_upkeep: int = 0

func initialize(ports: Array, side: String) -> void:
	nation = side
	policy = "balanced"
	gold = 340
	resources = {"steel": 90, "food": 100, "oil": 45, "parts": 60}
	for port in ports:
		var level: int = int(port["size"])
		port["commerce"] = level
		port["industry"] = level
		port["port"] = level
		port["order"] = 85
		port["morale"] = 80
		port["damage"] = 0
		port["pop"] = [0, 12000, 40000, 100000][level]

func production(port: Dictionary) -> Dictionary:
	var kind: String = port["kind"]
	var industry: int = port["industry"]
	var factor: float = (1.0 - float(port["damage"]) / 100.0) * (0.5 + float(port["order"]) / 200.0)
	var food_site: bool = not kind in ["유전", "조선소", "무역항", "전초기지"]
	var r: Dictionary = {"steel": floori(industry * 2 * factor), "food": floori((clampf(log(float(port["pop"])) / log(10.0) - 2.0, 1.0, 8.0) * 2.0 + (5 if food_site else 0)) * factor), "oil": floori((20 if kind == "유전" else 1) * factor), "parts": floori((industry + (8 if kind == "조선소" else 0)) * factor)}
	if policy == "industry":
		r["steel"] = floori(r["steel"] * 1.2)
		r["parts"] = floori(r["parts"] * 1.2)
	var profile: Array = SPECIALIZATIONS.data[nation]
	var resource: String = profile[2]
	if policy == profile[1] and policy != "trade" and int(r.get(resource, 0)) >= 4 and int(port["damage"]) < 40:
		var eligible: bool = (resource == "food" and food_site and int(port["order"]) >= 70 and int(port["morale"]) >= 60) or (resource == "parts" and kind == "조선소") or (resource == "oil" and kind == "유전")
		if eligible:
			r[resource] += maxi(1, floori(r[resource] * float(profile[3])))
	return r

func monthly_finances(ports: Array, side: String, fleet_lengths: Array, command_budget: bool) -> Dictionary:
	var civilian_base := 0
	var commerce_delta := 0
	for port in ports:
		if port["owner"] != side:
			continue
		var level: int = int(port["size"])
		civilian_base += [0, 22, 35, 55][level] + (10 if port["kind"] == "무역항" else 0)
		commerce_delta += int(port["commerce"]) - level
	var income: int = maxi(0, (roundi(civilian_base * 0.25) + COMMAND_COMMERCE_BONUS * commerce_delta) if command_budget else (civilian_base + 8 * commerce_delta))
	var total: float = 0.0
	for length in fleet_lengths:
		total += float(length) * 0.55
	var upkeep: int = ceili(total)
	return {"income":income,"upkeep":upkeep,"net":income-upkeep}

func settle(ports: Array, side: String, fleet_lengths: Array, production_multiplier: float = 1.0, command_budget: bool = false, administrator_income: int = 0) -> void:
	var budget := monthly_finances(ports,side,fleet_lengths,command_budget)
	last_income = int(budget["income"]) + maxi(0,administrator_income)
	last_upkeep = budget["upkeep"]
	for port in ports:
		if port["owner"] != side:
			continue
		var r := production(port)
		for key in resources:
			resources[key] = mini(9999, int(resources[key]) + floori(int(r[key]) * production_multiplier))
	gold += last_income-last_upkeep

func development_cost(port: Dictionary, field: String) -> int:
	if not field in ["commerce", "industry", "port"]:
		return -1
	var level: int = int(port[field])
	return 40 * level if level < 5 else -1

func develop(port: Dictionary, field: String) -> bool:
	if port["owner"] != nation or not field in ["commerce", "industry", "port"]:
		return false
	var level: int = int(port[field])
	var cost: int = development_cost(port,field)
	if cost < 0 or gold < cost:
		return false
	gold -= cost
	port[field] = level + 1
	return true

func consume(resource: String, amount: int) -> bool:
	if not resources.has(resource) or amount < 0 or int(resources[resource]) < amount:
		return false
	resources[resource] -= amount
	return true
