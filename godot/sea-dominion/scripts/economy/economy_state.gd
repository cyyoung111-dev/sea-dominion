extends RefCounted
var gold: int = 340
var resources: Dictionary = {"steel": 90, "food": 100, "oil": 45, "parts": 60}
var policy: String = "balanced"
var last_income: int = 0
var last_upkeep: int = 0

func initialize(ports: Array) -> void:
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
	return r

func settle(ports: Array, side: String, fleet_lengths: Array) -> void:
	last_income = 0
	last_upkeep = 0
	for port in ports:
		if port["owner"] != side:
			continue
		var level: int = int(port["size"])
		last_income += [0, 22, 35, 55][level] + 8 * (int(port["commerce"]) - level) + (10 if port["kind"] == "무역항" else 0)
		var r := production(port)
		for key in resources:
			resources[key] = mini(9999, int(resources[key]) + int(r[key]))
	var total: float = 0.0
	for length in fleet_lengths:
		total += float(length) * 0.55
	last_upkeep = ceili(total)
	gold += last_income - last_upkeep
