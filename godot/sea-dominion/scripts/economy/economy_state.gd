extends RefCounted
const COMMAND_COMMERCE_BONUS := 6
const SPECIALIZATIONS = preload("res://data/economic_specializations.json")
const WORLD = preload("res://data/world_registry.json")
const Research = preload("res://scripts/economy/civil_research.gd")
var research = Research.new()
var nation: String = ""
var gold: int = 340
var resources: Dictionary = {"steel": 90, "food": 100, "oil": 45, "parts": 60}
var policy: String = "balanced"
const INFRASTRUCTURE := {
	"market":["상업 유통센터",55,6,4,3,"gold",3],
	"food":["지역 식량 저장시설",45,4,2,3,"food",4],
	"workshop":["민간 부품 공방",65,10,6,4,"parts",3],
	"refinery":["지역 정유시설",70,10,6,4,"oil",4],
	"steelworks":["지역 제철 공방",65,8,6,4,"steel",4],
}
var projects_enabled := true
var project: Dictionary = {}
var facilities: Dictionary = {}
var project_notice := ""
var last_income: int = 0
var last_upkeep: int = 0
# Transient, measured direct policy contribution at the production/storage step.
var last_policy_effect: Dictionary = {"gold":0,"steel":0,"food":0,"oil":0,"parts":0}
# New historical starts opt in. Save files without the flag retain prior rules.
var material_storage_balance := false
var port_overhead_balance := false
var surplus_balance := false
var parts_surplus_balance := false
# Only new opted-in campaigns use these policy tradeoffs. Legacy saved
# economies keep their existing formulas and policy selection behavior.
var policy_tradeoffs := false
# Opt-in for new regular historical campaigns only; legacy saves retain their budget.
var strategy_balance_v2 := false
# New historical openings only. Abstract domestic market contribution; no archival volume claim.
var oil_sector_rate := 0
const POLICY_LABELS := {"balanced":"균형","industry":"산업 집중","security":"민생 안정","trade":"상업·무역"}
const POLICY_NOTES := {
	"balanced":"추가 정책 비용이나 자원 전환 없음",
	"industry":"일반 철강·부품 생산 증가, 추가 월 운영비",
	"security":"일반 식량 생산 증가, 철강 생산 일부 감소 및 월 운영비",
	"trade":"자국 상업항 세입 증가, 일반 철강·부품 생산 일부 감소; 기존 교역 계약은 그대로"
}
const SURPLUS_RULE_NOTE := "비축 목표 초과 일반 생산분은 첫 3,000톤의 45%, 이후의 25%가 입고됩니다. 운영비가 아직 없는 대형 항구망은 일반 세입 90백만 초과분의 45%를 운영비로 냅니다. 나머지 재고·석유·교역·시설·연구에는 적용되지 않습니다."
const PARTS_SURPLUS_RULE_NOTE := "부품은 7,500톤까지 일반 생산분이 전량 입고됩니다. 초과분은 첫 3,000톤의 30%, 이후 12%가 입고됩니다. 기존 재고·교역·시설·연구 보너스는 그대로입니다."
const PORT_OVERHEAD_RULE_NOTE := "일반 항구 세입 중 50백만 초과분의 60%는 항만 운영비로 정산됩니다. 시설·연구 추가 세입과 교역은 별도입니다."
const STORAGE_RESERVES := {"steel":113,"food":125,"parts":75}
const STORAGE_RULE_NOTE := "철강·식량·부품은 비축 기준(11,300·12,500·7,500톤)을 넘는 일반 항구 생산분의 60%만 입고됩니다. 기존 재고·석유·교역·시설·연구 보너스는 그대로입니다."

func material_storage_note() -> String:
	if not material_storage_balance:
		return ""
	if surplus_balance and parts_surplus_balance:
		return SURPLUS_RULE_NOTE.replace("비축 목표 초과 일반 생산분은","철강·식량의 비축 목표 초과 일반 생산분은")+"\n"+PARTS_SURPLUS_RULE_NOTE
	return SURPLUS_RULE_NOTE if surplus_balance else STORAGE_RULE_NOTE

func initialize(ports: Array, side: String) -> void:
	research = Research.new()
	project.clear()
	facilities.clear()
	project_notice = ""
	nation = side
	material_storage_balance = false
	port_overhead_balance = false
	surplus_balance = false
	parts_surplus_balance = false
	policy_tradeoffs = false
	strategy_balance_v2 = false
	policy = "balanced"
	oil_sector_rate = 0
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

func production(port: Dictionary, policy_override: String = "") -> Dictionary:
	var applied_policy := policy if policy_override.is_empty() else policy_override
	var kind: String = port["kind"]
	var industry: int = port["industry"]
	var factor: float = (1.0 - float(port["damage"]) / 100.0) * (0.5 + float(port["order"]) / 200.0)
	var food_site: bool = not kind in ["유전", "조선소", "무역항", "전초기지"]
	var r: Dictionary = {"steel": floori(industry * 2 * factor), "food": floori((clampf(log(float(port["pop"])) / log(10.0) - 2.0, 1.0, 8.0) * 2.0 + (5 if food_site else 0)) * factor), "oil": floori((20 if kind == "유전" else 1) * factor), "parts": floori((industry + (8 if kind == "조선소" else 0)) * factor)}
	if oil_sector_rate>0 and int(port["id"])==int(WORLD.data["homes"].get(nation,-1)) and port["owner"]==nation:
		r["oil"] += floori(oil_sector_rate*factor)
	if applied_policy == "industry":
		r["steel"] = floori(r["steel"] * 1.2)
		r["parts"] = floori(r["parts"] * 1.2)
	var profile: Array = SPECIALIZATIONS.data[nation]
	var resource: String = profile[2]
	if applied_policy == profile[1] and applied_policy != "trade" and int(r.get(resource, 0)) >= 4 and int(port["damage"]) < 40:
		var eligible: bool = (resource == "food" and food_site and int(port["order"]) >= 70 and int(port["morale"]) >= 60) or (resource == "parts" and kind == "조선소") or (resource == "oil" and kind == "유전")
		if eligible:
			r[resource] += maxi(1, floori(r[resource] * float(profile[3])))
	var facility := effective_facility(port)
	if not facility.is_empty():
		var spec: Array = INFRASTRUCTURE[facility["kind"]]
		if spec[5]!="gold":
			r[spec[5]] += int(spec[6])*int(facility["level"])
	return r

# Game-balance terms, not historical measurements. They apply only to ordinary
# production and operating cash; facilities, research and existing contracts
# retain their current terms.
func policy_month_terms(ports: Array, side: String) -> Dictionary:
	var owned := 0
	var commercial := 0
	for port: Dictionary in ports:
		if port["owner"]!=side:
			continue
		owned += 1
		if port["kind"]=="무역항" or int(port["commerce"])>=3:
			commercial += 1
	var cost := 0
	var income := 0
	if policy_tradeoffs and owned>0:
		match policy:
			"industry":
				cost = clampi(ceili(owned*0.7),2,12)
			"security":
				cost = clampi(ceili(owned*0.3),1,6)
			"trade":
				income = mini(15,commercial+int(commercial>0 and str(SPECIALIZATIONS.data[side][1])=="trade")*2)
	return {"cost":cost,"income":income}

func _policy_ordinary_input(key: String, amount: int) -> int:
	if not policy_tradeoffs or amount<=0:
		return amount
	match policy:
		"industry":
			if key in ["steel","parts"]:
				return amount+maxi(1,roundi(amount*0.08))
		"security":
			if key=="food":
				return amount+maxi(1,roundi(amount*0.12))
			if key=="steel":
				return maxi(0,amount-maxi(1,roundi(amount*0.12)))
		"trade":
			if key in ["steel","parts"]:
				return maxi(0,amount-maxi(1,roundi(amount*0.10)))
	return amount

# The same storage rule is used for the executed intake and its balanced
# reference. The reference uses identical current ports, facilities and stocks.
func _stored_ordinary(key: String, stock: int, intake: int, bonus: int) -> int:
	var full := clampi(int(STORAGE_RESERVES[key])-stock,0,intake)
	var extra := intake-full
	var received := ceili(extra*0.6)
	if surplus_balance:
		var limited_parts: bool = key=="parts" and parts_surplus_balance
		received = ceili(mini(extra,30)*(0.30 if limited_parts else 0.45)+maxi(0,extra-30)*(0.12 if limited_parts else 0.25))
	return mini(9999,stock+full+received+bonus)

func monthly_finances(ports: Array, side: String, fleet_lengths: Array, command_budget: bool) -> Dictionary:
	var civilian_base := 0
	var commerce_delta := 0
	var facility_income := 0
	var owned_ports := 0
	for port in ports:
		if port["owner"] != side:
			continue
		owned_ports += 1
		var level: int = int(port["size"])
		civilian_base += [0, 22, 35, 55][level] + (10 if port["kind"] == "무역항" else 0)
		commerce_delta += int(port["commerce"]) - level
		var facility := effective_facility(port)
		if facility.get("kind","")=="market":
			facility_income += 3*int(facility["level"])
	var income: int = maxi(0, (roundi(civilian_base * 0.25) + COMMAND_COMMERCE_BONUS * commerce_delta) if command_budget else (civilian_base + 8 * commerce_delta))
	var total: float = 0.0
	for length in fleet_lengths:
		total += float(length) * 0.55
	var upkeep: int = ceili(total)
	if command_budget and port_overhead_balance:
		upkeep += roundi(maxi(0,income-50)*0.60)
	elif command_budget and surplus_balance:
		upkeep += roundi(maxi(0,income-90)*0.45)
	# Base administrative costs scale with the inherited network, not marginal
	# commerce or research gains. Thus investment keeps its return.
	if command_budget and strategy_balance_v2:
		upkeep += roundi(civilian_base*0.05)+owned_ports+ceili(total*0.20)
	if side==nation and research.completed.has("market"):
		income += int(Research.PROGRAMS["market"][3])
	var terms := policy_month_terms(ports,side) if command_budget else {"cost":0,"income":0}
	income += int(terms["income"])
	upkeep += int(terms["cost"])
	return {"income":income+facility_income,"upkeep":upkeep,"net":income+facility_income-upkeep}

func settle(ports: Array, side: String, fleet_lengths: Array, production_multiplier: float = 1.0, command_budget: bool = false, administrator_income: int = 0) -> void:
	var budget := monthly_finances(ports,side,fleet_lengths,command_budget)
	var terms := policy_month_terms(ports,side) if command_budget else {"cost":0,"income":0}
	last_policy_effect = {"gold":int(terms["income"])-int(terms["cost"]),"steel":0,"food":0,"oil":0,"parts":0}
	last_income = int(budget["income"]) + maxi(0,administrator_income)
	last_upkeep = budget["upkeep"]
	var ordinary := {"steel":0,"food":0,"parts":0}
	var facility_bonus := ordinary.duplicate()
	var balanced_ordinary := ordinary.duplicate()
	var balanced_bonus := ordinary.duplicate()
	var balanced_oil := int(resources["oil"])
	for port in ports:
		if port["owner"] != side:
			continue
		var r := production(port)
		var balanced := production(port,"balanced") if policy_tradeoffs and policy!="balanced" else r
		var facility := effective_facility(port) if material_storage_balance else {}
		for key in resources:
			var amount := floori(int(r[key])*production_multiplier)
			var base_amount := floori(int(balanced[key])*production_multiplier)
			if material_storage_balance and ordinary.has(key):
				var extra := 0
				var base_extra := 0
				if not facility.is_empty():
					var spec: Array = INFRASTRUCTURE[facility["kind"]]
					if spec[5]==key:
						var facility_amount := floori(int(spec[6])*int(facility["level"])*production_multiplier)
						extra = mini(amount,facility_amount)
						base_extra = mini(base_amount,facility_amount)
				ordinary[key] += amount-extra
				facility_bonus[key] += extra
				balanced_ordinary[key] += base_amount-base_extra
				balanced_bonus[key] += base_extra
				continue
			resources[key] = mini(9999,int(resources[key])+amount)
			if key=="oil":
				balanced_oil=mini(9999,balanced_oil+base_amount)
	if policy_tradeoffs:
		last_policy_effect["oil"]=int(resources["oil"])-balanced_oil
	if material_storage_balance:
		for key in ordinary:
			var intake := _policy_ordinary_input(key,int(ordinary[key]))
			var stock := int(resources[key])
			var bonus := int(facility_bonus[key])
			var actual := _stored_ordinary(key,stock,intake,bonus)
			if policy_tradeoffs:
				last_policy_effect[key] = actual-_stored_ordinary(key,stock,int(balanced_ordinary[key]),int(balanced_bonus[key]))
			resources[key] = actual
	if side==nation:
		for id in ["food","industry"]:
			if research.completed.has(id):
				var spec: Array = Research.PROGRAMS[id]
				resources[spec[2]] = mini(9999,int(resources[spec[2]])+int(spec[3]))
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

func effective_facility(port: Dictionary) -> Dictionary:
	if not projects_enabled or port.get("owner","")!=nation or int(port.get("damage",100))>=40 or int(port.get("order",0))<60:
		return {}
	return facilities.get(str(int(port.get("id",-1))),{})

func project_quote(game, id: int, kind: String, upgrade: bool) -> Dictionary:
	if not projects_enabled or game.battle_active or game.outcome.get("win",false) or game.outcome.get("defeat",false) or id<0 or id>=game.ports.size() or not INFRASTRUCTURE.has(kind) or game.ports[id]["owner"]!=nation:
		return {"error":"자국의 개발 항구를 선택하세요."}
	var port: Dictionary = game.ports[id]
	var built: Dictionary = facilities.get(str(id),{})
	var spec: Array = INFRASTRUCTURE[kind]
	var cost := ceili(int(spec[1])*1.6) if upgrade else int(spec[1])
	var steel := int(spec[2])*(2 if upgrade else 1)
	var parts := int(spec[3])*(2 if upgrade else 1)
	var duration := int(spec[4])+int(upgrade)
	var reserve: int = game.trade.cash_reserve
	var q := {"id":id,"kind":kind,"upgrade":upgrade,"turn":game.turn,"ready":game.turn+duration,"cash":cost,"steel":steel,"parts":parts,"reserve":reserve,"balance":gold-cost}
	if not project.is_empty():
		q["error"] = "이미 전국 사업 1건을 진행 중입니다."
	elif upgrade and (built.get("kind","")!=kind or int(built.get("level",0))!=1):
		q["error"] = "확장 가능한 1단계 시설이 없습니다."
	elif not upgrade and (not built.is_empty() or facilities.size()>=4):
		q["error"] = "항구당 1곳·전국 최대 4곳입니다."
	elif int(port["damage"])>=40 or int(port["order"])<60:
		q["error"] = "피해 40% 미만·치안 60 이상이 필요합니다."
	elif int(game.government.used.get(str(id),0))==game.turn:
		q["error"] = "이번 턴 이 항구의 개발·민생 작업을 이미 실행했습니다."
	elif gold-cost<reserve:
		q["error"] = "집행 뒤 예비 자금이 부족합니다."
	elif int(resources["steel"])<steel or int(resources["parts"])<parts:
		q["error"] = "철강 또는 부품이 부족합니다."
	return q

func confirm_project(game, quote: Dictionary) -> bool:
	var q := project_quote(game,int(quote.get("id",-1)),str(quote.get("kind","")),bool(quote.get("upgrade",false)))
	if q.has("error") or q!=quote:
		return false
	gold -= int(q["cash"])
	resources["steel"] -= int(q["steel"])
	resources["parts"] -= int(q["parts"])
	game.government.used[str(q["id"])] = game.turn
	project = {"id":q["id"],"kind":q["kind"],"upgrade":q["upgrade"],"started":q["turn"],"ready":q["ready"]}
	project_notice = "%s 착공" % INFRASTRUCTURE[q["kind"]][0]
	return true

func finish_project(game) -> void:
	if project.is_empty() or not projects_enabled:
		return
	var id := int(project["id"])
	var port: Dictionary = game.ports[id]
	var label: String = INFRASTRUCTURE[project["kind"]][0]
	var lost: bool = port["owner"]!=nation
	if not lost and game.turn<int(project["ready"]):
		return
	if lost or int(port["damage"])>=40 or int(port["order"])<60:
		project_notice = "%s · %s 공사 중단 (환급 없음)" % [port["name"],label]
	else:
		facilities[str(id)] = {"kind":project["kind"],"level":2 if project["upgrade"] else 1,"ready":game.turn}
		project_notice = "%s · %s %s · 다음 월말부터 반영" % [port["name"],label,"확장 완료" if project["upgrade"] else "완공"]
	project.clear()

func infrastructure_snapshot() -> Dictionary:
	return {"project":project,"facilities":facilities,"notice":project_notice}.duplicate(true)

func restore_infrastructure(raw: Variant, ports: Array, turn: int) -> void:
	project.clear()
	facilities.clear()
	project_notice = ""
	if not raw is Dictionary or not raw.get("facilities") is Dictionary or raw["facilities"].size()>4:
		return
	for key in raw["facilities"]:
		var rec: Variant = raw["facilities"][key]
		if not key is String or not key.is_valid_int() or int(key)<0 or int(key)>=ports.size() or str(int(key))!=key or not rec is Dictionary or not INFRASTRUCTURE.has(str(rec.get("kind",""))) or not _whole(rec.get("level"),1,2) or not _whole(rec.get("ready"),1,turn):
			continue
		facilities[key] = {"kind":str(rec["kind"]),"level":int(rec["level"]),"ready":int(rec["ready"])}
	var p: Variant = raw.get("project")
	if p is Dictionary and _whole(p.get("id"),0,ports.size()-1) and INFRASTRUCTURE.has(str(p.get("kind",""))) and p.get("upgrade") is bool and _whole(p.get("started"),1,turn):
		var id := int(p["id"])
		var kind := str(p["kind"])
		var ready := int(p["started"])+int(INFRASTRUCTURE[kind][4])+int(p["upgrade"])
		var built: Dictionary = facilities.get(str(id),{})
		if ports[id]["owner"]==nation and _whole(p.get("ready"),ready,ready) and ready>turn and ((p["upgrade"] and built.get("kind","")==kind and int(built.get("level",0))==1) or (not p["upgrade"] and built.is_empty() and facilities.size()<4)):
			project = {"id":id,"kind":kind,"upgrade":p["upgrade"],"started":int(p["started"]),"ready":ready}
	if raw.get("notice") is String:
		project_notice = raw["notice"].left(140)

func _whole(raw: Variant, low: int, high: int) -> bool:
	return (raw is int or raw is float) and raw>=low and raw<=high and raw==int(raw)
