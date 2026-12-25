extends RefCounted
const WORLD = preload("res://data/world_registry.json")
const GOALS = preload("res://data/national_goals.json")
const Hull = preload("res://scripts/naval/hull_identity.gd")
const NationalStaff = preload("res://scripts/core/national_staff.gd")
var staff_council_enabled := false
const TradeLedger = preload("res://scripts/core/monthly_trade_ledger.gd")
const StrategicBalance = preload("res://scripts/core/strategic_balance.gd")
var strategic_balance_enabled := false
var last_treaty_exports:Array[Dictionary]=[]
const YEARS = [1939, 1940, 1941, 1942, 1943, 1944]
var scenario = preload("res://scripts/core/scenario_state.gd").new()
var start_month: int = 1
var side: String = ""
var year: int = 1939
var turn: int = 1
var ports: Array = []
var participants: Array = []
var goal: Dictionary = {}
var government = preload("res://scripts/core/government_state.gd").new()
var tactical = preload("res://scripts/naval/tactical_battle.gd").new()
var victory = preload("res://scripts/core/victory_state.gd").new()
var outcome: Dictionary = {}
var chronicle: Array = []
const CouncilWorld = preload("res://scripts/core/council_world.gd")
var international_opening: Dictionary = {}
const COUNCIL_HISTORY_MONTHS := 3
const COUNCIL_RESOURCE_KEYS := ["gold","steel","food","oil","parts"]
var council_dispatches: Array[Dictionary] = []
var council_reputation: Dictionary = {}
var council_deferred_move: Dictionary = {}
var council_plan: Dictionary = {}
const NationalPolicyPlan = preload("res://scripts/core/national_policy_plan.gd")
var national_policy_plan: Dictionary = {}
var major_council_order: Dictionary = {}
var foreign_council_cases: Dictionary = {}
var foreign_civil_cases: Dictionary = {}
var economic_council_choices: Array[Dictionary] = []
var neutral_harbor = preload("res://scripts/core/neutral_harbor_supply.gd").new()
var alternate_history: bool = false
var battle_active: bool = false
var battle_attacker: int = -1
var battle_defender: int = -1
var repair_used := false
var ai = preload("res://scripts/ai/national_ai.gd").new()
var combat = preload("res://scripts/naval/combat_state.gd").new()
var naval = preload("res://scripts/naval/fleet_state.gd").new()
var diplomacy = preload("res://scripts/diplomacy/diplomacy_state.gd").new()
var trade = preload("res://scripts/economy/trade_state.gd").new()
var economy = preload("res://scripts/economy/economy_state.gd").new()

func start(nation: String, year_index: int, active: Array, goal_mode: String = "national", legacy: bool = false) -> bool:
	if not GOALS.data.has(nation) or year_index < 0 or year_index >= YEARS.size() or not active.has(nation) or not goal_mode in ["national","sea","world","survival"]:
		return false
	if active.size() < 2:
		return false
	for participant in active:
		if not GOALS.data.has(participant) or active.count(participant) != 1:
			return false
	battle_active = false
	side = nation
	year = YEARS[year_index]
	start_month = scenario.legacy_month(year) if legacy else scenario.month(year)
	turn = 1
	participants = active.duplicate()
	ports = WORLD.data["ports"].duplicate(true)
	scenario.owners(ports, year, legacy)
	economy.initialize(ports, side)
	government.reset()
	staff_council_enabled=false
	strategic_balance_enabled=false
	last_treaty_exports.clear()
	chronicle.clear()
	international_opening.clear()
	council_dispatches.clear()
	council_reputation.clear()
	council_deferred_move.clear()
	council_plan.clear()
	national_policy_plan.clear()
	major_council_order.clear()
	foreign_council_cases.clear()
	foreign_civil_cases.clear()
	economic_council_choices.clear()
	neutral_harbor.reset()
	diplomacy.initialize(participants)
	scenario.relations(diplomacy, participants, year, legacy)
	if year == 1939:
		economy.gold = 270
	elif year == 1944:
		economy.gold = 480
	trade.initialize(participants)
	trade.opening_year = year
	trade.legacy_opening = legacy
	naval.initialize(participants, year, side, ports, legacy)
	combat.reports.clear()
	ai.initialize(participants, side, ports)
	var profile: Array = GOALS.data[side]
	goal = {"kind": profile[0], "title": profile[1], "region": profile[2], "growth": profile[3], "home": int(WORLD.data["homes"][side]), "mode": goal_mode}
	victory.initialize(self)
	outcome = victory.evaluate(self)
	return true

# Invoked only for a newly started regular campaign. Restore never re-seeds.
func enable_staff_council() -> void:
	if turn!=1 or staff_council_enabled:return
	staff_council_enabled=true
	government.appointments=NationalStaff.opening(side,current_date())
	ai.enable_staff(self)
	international_opening=CouncilWorld.capture(self)

func staff_offices() -> Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for role:String in NationalStaff.ROLES:
		rows.append(NationalStaff.office_row(side,current_date(),role,str(government.appointments.get(role,""))))
	return rows

func current_date() -> Array:
	return date_for_turn(year,start_month,turn)

static func date_for_turn(year: int, start_month: int, turn: int) -> Array:
	var elapsed: int = start_month - 1 + turn - 1
	return [year + floori(elapsed / 12.0), elapsed % 12 + 1]

func advance(alert_snapshot: Variant = null) -> bool:
	if battle_active or side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	var warning_record := _capture_port_warning_snapshot(alert_snapshot)
	var before: Dictionary = monthly_snapshot()
	var world_before: Dictionary=CouncilWorld.capture(self) if staff_council_enabled else {}
	var plan_relations: Dictionary = NationalPolicyPlan.relations(self)
	var active_economic_policy: String = economy.policy if economy.policy_tradeoffs else ""
	var active_policy_terms: Dictionary = economy.policy_month_terms(ports,side) if economy.policy_tradeoffs else {}
	var goals_before: Dictionary = _council_goal_snapshot()
	var program_before: Dictionary = victory.program_status(self) if int(victory.targets.get("program",0))>0 else {}
	var program_evidence_before: Dictionary = victory.program_evidence(self) if not program_before.is_empty() else {}
	var due := council_deferred_move.duplicate() if council_deferred_move.get("due",-1)==turn else {}
	var watch := _port_watch()
	var protected_ports:Array[int]=[]
	if strategic_balance_enabled:
		for port:Dictionary in ports:
			if government.has_monthly_defense(self,int(port["id"])):protected_ports.append(int(port["id"]))
	var observed := _economic_council_markets()
	government.record_admin_month(self)
	economy.settle(ports, side, naval.lengths(side), 1.0, true, government.administrator_income(self))
	var oil_domestic:int=int(economy.resources["oil"])-int(before["oil"])
	var usage:Dictionary={}
	last_treaty_exports.clear()
	if strategic_balance_enabled:usage=StrategicBalance.consume(economy,StrategicBalance.demand(ports,side,naval.lengths(side)))
	var policy_effect: Dictionary = economy.last_policy_effect.duplicate()
	_settle_council_policy(active_economic_policy,policy_effect)
	var oil_market: Dictionary=trade.allocate_rival_oil(self,ports,true)
	var steel_bids: Array[Dictionary]=trade.allocate_rival_steel(self,ports,economy,true)
	var trade_cash_before:int=economy.gold
	trade.settle(side, ports, economy, diplomacy,oil_market)
	var trade_ledger:=TradeLedger.capture(trade.routes,trade.last,trade_cash_before,economy.gold)
	var plan_trade: Dictionary = NationalPolicyPlan.trade_receipts(self)
	var oil_buy:int=0
	var oil_sell:int=0
	for i:int in range(trade.routes.size()):
		if trade.routes[i]["resource"]!="oil":continue
		var delivered:int=int(trade.last[i].get("amount",0))
		if trade.routes[i]["direction"]=="buy":oil_buy+=delivered
		else:oil_sell+=delivered
	_bind_foreign_council_settlement()
	_settle_council_advice()
	ai.advance(self)
	for item:Dictionary in last_treaty_exports:
		var key:String=item["resource"]
		var amount:int=item["amount"]
		if key=="oil":oil_sell+=amount
		if not plan_trade["by_resource"].is_empty():
			plan_trade["exports"]+=amount
			plan_trade["by_resource"][key]["exports"]+=amount
			plan_trade["partners"][item["peer"]]=int(plan_trade["partners"].get(item["peer"],0))+amount
	_settle_council_diplomacy()
	neutral_harbor.settle(self)
	_settle_council_civil()
	turn += 1
	if staff_council_enabled:ai.reconcile_staff_next_meeting(self)
	var staff_departures:Array[Dictionary]=[]
	if staff_council_enabled:
		for role:String in government.appointments.keys():
			var person:String=government.appointments[role]
			if not NationalStaff.allowed(person,side,current_date(),role):
				staff_departures.append({"role":role,"person":person})
				government.appointments.erase(role)
	if not council_deferred_move.is_empty() and int(council_deferred_move["due"])<turn:
		council_deferred_move.clear()
	for row in council_dispatches:
		if int(row["turn"])<turn-COUNCIL_HISTORY_MONTHS:
			_archive_council_advice(row)
	council_dispatches = council_dispatches.filter(func(row): return int(row["turn"])>=turn-COUNCIL_HISTORY_MONTHS)
	government.expire_armistices(self)
	government.reconcile_civil_access(self)
	government.finish_personnel_turn(self)
	economy.finish_project(self)
	economy.research.finish(turn)
	naval.recover_crews()
	var finished: Array[Dictionary] = naval.finish_orders(turn,ports)
	var record := {"turn":turn,"before":before,"after":monthly_snapshot(),"income":economy.last_income,"upkeep":economy.last_upkeep,"port_report":_port_turn_report(watch)}
	# Evidence taken from the settled month; an older record without this key
	# has no reconstructed reserve history.
	var reserve_terms: Dictionary = trade.reserve_breakdown(int(record["upkeep"]))
	reserve_terms["buffer_after"] = int(record["after"]["gold"])-int(reserve_terms["trade_floor"])
	record["reserve_terms"] = reserve_terms
	if not trade_ledger.is_empty():record["trade_ledger"]=trade_ledger
	if not warning_record.is_empty():record["warnings_before"]=warning_record
	if strategic_balance_enabled:
		record["resource_usage"]=usage
		record["protected_ports"]=protected_ports
		record["treaty_exports"]=last_treaty_exports.duplicate(true)
	if staff_council_enabled:
		var delivered:Array[Dictionary]=ai.civil_receipts(self,ai.last_actions,turn-1)
		if not delivered.is_empty():record["civil_exchanges"]=delivered
		var pacts:Array[Dictionary]=ai.pact_events(self)
		if not pacts.is_empty():record["civil_pact_events"]=pacts
	if not world_before.is_empty():
		record["international_before"]=world_before
		record["international_after"]=CouncilWorld.capture(self)
	var oil_net:int=int(record["after"]["oil"])-int(before["oil"])
	record["oil_flow"]={"domestic":oil_domestic,"buy":oil_buy,"sell":oil_sell,"other":oil_net-oil_domestic-oil_buy+oil_sell,"net":oil_net}
	record["goals_before"]=goals_before
	if not staff_departures.is_empty():record["staff_departures"]=staff_departures
	if not active_economic_policy.is_empty():
		record["economic_policy"]={"policy":active_economic_policy,"cost":int(active_policy_terms["cost"]),"income":int(active_policy_terms["income"]),"direct":policy_effect}
	if not due.is_empty():
		record["deferred_move_expiry"] = {"origin":due["origin"],"port":due["port"]}
	_record_council_plan_yard_events(finished)
	var own_order_events := finished.filter(func(event):return event["side"]==side)
	if not own_order_events.is_empty():
		record["yard_events"] = own_order_events
	outcome = victory.evaluate(self)
	record["goals_after"]=_council_goal_snapshot(outcome)
	# A new quarter uses the actual opening settlement. Marker distinguishes
	# pre-upgrade saves from dynamically selected directives.
	if (turn-1)%3==0:
		record["quarter_focus_version"]=1
	if not program_before.is_empty():
		record["program_before"]=program_before
		record["program_after"]=victory.program_status(self)
		record["program_evidence_before"]=program_evidence_before
		record["program_evidence_after"]=victory.program_evidence(self)
	var steel_report:=_steel_month_report(steel_bids)
	if not steel_report.is_empty():
		record["steel_council"]=steel_report
	if not observed.is_empty():
		record["economic_council"]=_economic_council_result(observed)
	economic_council_choices.clear()
	NationalPolicyPlan.settle(self,record,plan_trade,plan_relations)
	chronicle.append(record)
	if chronicle.size() > 12:
		chronicle.pop_front()
	return true

func _steel_month_report(bids: Array[Dictionary]) -> Dictionary:
	var arrivals: Array[Dictionary]=[]
	for i in range(mini(trade.last.size(),trade.routes.size())):
		var r: Dictionary=trade.routes[i]
		if r["resource"]!="steel" or r["direction"]!="buy" or r.get("paused",false): continue
		var receipt: Dictionary=trade.last[i]
		var amount: int=receipt.get("amount",0)
		arrivals.append({"supplier":r["partner"],"amount":amount,"paid":amount*int(receipt.get("price",0))})
	if arrivals.is_empty(): return {}
	var cash_goal: int=0
	for row: Array in outcome["conditions"]:
		if row[0]=="보유 자금": cash_goal=int(row[2])
	return {"arrivals":arrivals,"rivals":bids,"cash":economy.gold,"cash_goal":cash_goal}

# Only real monthly observations; old saves have no report and never fabricate one.
func steel_meeting_followups() -> Array[Dictionary]:
	var reports: Array[Dictionary]=[]
	for round: Variant in chronicle:
		if not round is Dictionary or not _plan_int(round.get("turn"),maxi(2,turn-1),turn): continue
		var detail: Variant=round.get("steel_council")
		if not detail is Dictionary or not _plan_int(detail.get("cash"),0,2147483647) or not _plan_int(detail.get("cash_goal"),0,2147483647): continue
		var monthly: Dictionary={"month":int(round["turn"])-1,"cash":int(detail["cash"]),"cash_goal":int(detail["cash_goal"])}
		for kind in ["arrivals","rivals"]:
			var rows: Variant=detail.get(kind)
			var good: Array[Dictionary]=[]
			if rows is Array and rows.size()<=4:
				for row: Variant in rows:
					if not row is Dictionary or not participants.has(row.get("supplier")) or row["supplier"]==side or not _plan_int(row.get("amount"),1 if kind=="rivals" else 0,9999) or not _plan_int(row.get("paid"),0,99999): continue
					if kind=="rivals" and (not participants.has(row.get("buyer")) or row["buyer"] in [side,row["supplier"]]): continue
					good.append(row)
			monthly[kind]=good
		if not monthly["arrivals"].is_empty(): reports.append(monthly)
	return reports.slice(-2)

# Optional display fields: legacy and damaged report data do not affect orders or restoration.
# Optional council continuity. The state never awards victory progress or authorizes an order.
# Actual orders remain authoritative; this optional note only guides later meetings.
func major_council_enabled() -> bool:
	return "%s:%d:%d" % [side,year,start_month] in ["uk:1939:9","jp:1941:12","de:1939:9","us:1941:12","fr:1940:6","it:1940:6","su:1941:12"]

# At most one completed decision per partner. Trade receipts are matched by
# the actual executed route, not by total imports or another partner's goods.
# The common foreign desk is independent of the seven authored opening stories.
func foreign_council_enabled() -> bool:
	return GOALS.data.has(side) and participants.has(side) and participants.size()>=2

func record_economic_council_choice(action: String, partner: String, previous_supplier: String = "") -> void:
	if not action in ["keep","resume","hold","alternate","treaty"] or partner==side or not participants.has(partner):
		return
	var note := {"turn":turn,"action":action,"partner":partner}
	if action=="alternate" and previous_supplier not in [side,partner] and participants.has(previous_supplier):
		note["from"] = previous_supplier
	if economic_council_choices.has(note): return
	economic_council_choices.append(note)
	if economic_council_choices.size()>4: economic_council_choices.pop_front()

func restore_economic_council_choices(raw: Variant) -> void:
	economic_council_choices.clear()
	if not raw is Array or raw.size()>4: return
	for entry: Variant in raw:
		if entry is Dictionary and _plan_int(entry.get("turn"),turn,turn) and entry.get("action") is String and entry.get("partner") is String:
			var supplier: Variant = entry.get("from","")
			record_economic_council_choice(entry["action"],entry["partner"],supplier if supplier is String else "")

# The next meeting consumes the existing settlement and authenticated game
# state. It cannot manufacture a reaction or change a victory counter.
func headquarters_foreign_followup() -> Dictionary:
	if turn <= 1 or not foreign_council_enabled():
		return {}
	var settlement := council_dispatch_settlement(turn-1)
	if settlement.is_empty():
		return {}
	var seen: Dictionary = {}
	var best: Dictionary = {}
	for peer: String in participants:
		if peer==side:
			continue
		for agreement:Dictionary in foreign_council_agreements(peer).values():
			if int(agreement["turn"])!=turn-1:continue
			var candidate:=_foreign_agreement_followup(peer,agreement)
			if int(candidate["priority"])>int(best.get("priority",-1)):
				best=candidate
		for material: String in ["oil","steel","food","parts"]:
			var contract: Dictionary = foreign_council_contracts(peer).get(material,{})
			var receipt: Dictionary = contract.get("receipt",{})
			if int(receipt.get("month",0))!=turn-1 or foreign_council_route_index(peer,contract)<0:
				continue
			var gap := int(contract["quantity"])-int(receipt["amount"])
			var points := 92 if receipt["status"] in ["blocked","canal_detour"] else (85 if gap>0 else 20)
			seen[peer+":"+material]=true
			if points>int(best.get("priority",-1)):
				best={"priority":points,"partner":peer,"action":"supply","material":material,"contract":contract}
	var oil: Dictionary = settlement.get("economic_council",{})
	for row: Dictionary in oil_council_shortfalls(oil):
		var peer: String = row["partner"]
		if seen.has(peer+":oil") or 84<=int(best.get("priority",-1)):
			continue
		best={"priority":84,"partner":peer,"action":"supply","material":"oil","shortfall":row}
	var steel: Array[Dictionary] = steel_meeting_followups()
	for report: Dictionary in steel:
		if report["month"]!=turn-1 or best.get("material")!="steel":
			continue
		for bid: Dictionary in report["rivals"]:
			if bid["supplier"]==best["partner"]:
				best["reaction"]={"buyer":bid["buyer"],"to":bid["supplier"],"amount":bid["amount"]}
				break
	var candidates: Variant = oil.get("reaction",[])
	var previous_choices: Variant = oil.get("choices",[])
	# A rival's confirmed fill matters even if our route is switched away.
	# Only use a market the player already chose or one in the current case.
	if candidates is Array and candidates.size()<=4:
		for item: Variant in candidates:
			if not item is Dictionary or item.get("buyer")==side or not participants.has(item.get("buyer")) or not _plan_int(item.get("amount"),0,6):
				continue
			var src: String = str(item.get("from",""))
			var dst: String = str(item.get("to",""))
			if (src.is_empty() and dst.is_empty()) or (not src.is_empty() and (src==side or not participants.has(src))) or (not dst.is_empty() and (dst==side or not participants.has(dst))):
				continue
			if best.get("material")=="oil" and best.get("partner") in [src,dst]:
				best["reaction"]=item
				break
			var tied_choice := false
			if previous_choices is Array and previous_choices.size()<=4:
				for decision: Variant in previous_choices:
					if decision is Dictionary and (decision.get("partner") in [src,dst] or (not str(decision.get("from","")).is_empty() and decision.get("from") in [src,dst])):
						tied_choice=true
						break
			if tied_choice and int(best.get("priority",-1))<74:
				best={"priority":74,"partner":src if not src.is_empty() else dst,"action":"market","material":"oil","reaction":item}
				break
	if not best.is_empty():
		best["month"]=turn-1
	return best.duplicate(true)

# Preserve the highest-priority existing follow-up and show other actual
# contracts/diplomatic decisions from the same settlement, not new orders.
func headquarters_foreign_followups() -> Array[Dictionary]:
	var primary := headquarters_foreign_followup()
	var rows: Array[Dictionary] = []
	if primary.is_empty():
		return rows
	rows.append(primary)
	var seen := {}
	var key := "%s:%s:%s" % [primary["partner"],primary["action"],primary.get("material","")]
	seen[key]=true
	for peer: String in participants:
		if peer==side:
			continue
		for agreement:Dictionary in foreign_council_agreements(peer).values():
			if int(agreement["turn"])!=turn-1:continue
			key="%s:%s:" % [peer,agreement["action"]]
			if not seen.has(key):
				rows.append(_foreign_agreement_followup(peer,agreement))
				seen[key]=true
		for material: String in ["oil","steel","food","parts"]:
			var contract: Dictionary=foreign_council_contracts(peer).get(material,{})
			var receipt: Dictionary=contract.get("receipt",{})
			key="%s:supply:%s" % [peer,material]
			if seen.has(key) or int(receipt.get("month",0))!=turn-1 or foreign_council_route_index(peer,contract)<0:
				continue
			var gap:=int(contract["quantity"])-int(receipt["amount"])
			var points:=92 if receipt["status"] in ["blocked","canal_detour"] else (85 if gap>0 else 20)
			rows.append({"priority":points,"partner":peer,"action":"supply","material":material,"contract":contract,"month":turn-1})
			seen[key]=true
	var settlement:=council_dispatch_settlement(turn-1)
	for shortfall: Dictionary in oil_council_shortfalls(settlement.get("economic_council",{})):
		var peer: String=shortfall["partner"]
		key="%s:supply:oil" % peer
		if not seen.has(key):
			rows.append({"priority":84,"partner":peer,"action":"supply","material":"oil","shortfall":shortfall,"month":turn-1})
			seen[key]=true
	# Attach only measured reactions relevant to each remaining material/peer.
	var oil: Dictionary=settlement.get("economic_council",{})
	var reactions: Variant=oil.get("reaction",[])
	for row: Dictionary in rows:
		if row.has("reaction"): continue
		if row.get("material")=="steel":
			for report: Dictionary in steel_meeting_followups():
				if report["month"]!=turn-1: continue
				for bid: Dictionary in report["rivals"]:
					if bid["supplier"]==row["partner"]:
						row["reaction"]={"buyer":bid["buyer"],"to":bid["supplier"],"amount":bid["amount"]}
						break
		elif row.get("material")=="oil" and reactions is Array and reactions.size()<=4:
			for item: Variant in reactions:
				if not item is Dictionary or item.get("buyer")==side or not participants.has(item.get("buyer")) or not _plan_int(item.get("amount"),0,6): continue
				var src:=str(item.get("from",""))
				var dst:=str(item.get("to",""))
				if (not src.is_empty() and (src==side or not participants.has(src))) or (not dst.is_empty() and (dst==side or not participants.has(dst))): continue
				if row["partner"] in [src,dst]:
					row["reaction"]=item.duplicate(true)
					break
	# Keep primary first. Other authenticated results use urgency then stable identity.
	var rest: Array[Dictionary]=rows.slice(1)
	rest.sort_custom(func(a,b):
		if a["priority"]!=b["priority"]: return a["priority"]>b["priority"]
		return "%s:%s:%s" % [a["partner"],a["action"],a.get("material","")] < "%s:%s:%s" % [b["partner"],b["action"],b.get("material","")])
	rows.resize(1)
	rows.append_array(rest)
	return rows.duplicate(true)

func _economic_council_markets() -> Dictionary:
	var seen := {}
	for route: Dictionary in trade.routes:
		if route["resource"]=="oil" and route["direction"]=="buy": seen[route["partner"]]=true
	for note: Dictionary in economic_council_choices:
		seen[note["partner"]]=true
		if note.has("from"): seen[note["from"]]=true
	# A switch affects two markets. Keep observing both for two more settlements.
	for round: Variant in chronicle.slice(-2):
		if not round is Dictionary or not _plan_int(round.get("turn"),maxi(1,turn-1),turn): continue
		var result: Variant = round.get("economic_council")
		if not result is Dictionary or not result.get("choices") is Array: continue
		for choice: Variant in result["choices"].slice(-4):
			if not choice is Dictionary or choice.get("action")!="alternate": continue
			for market: Variant in [choice.get("from"),choice.get("partner")]:
				if market is String and market!=side and participants.has(market): seen[market]=true
	return seen

func _economic_council_result(observed: Dictionary) -> Dictionary:
	var reaction: Array[Dictionary]=[]
	for report: Dictionary in trade.oil_reactions:
		if observed.has(report["from"]) or observed.has(report["to"]):
			reaction.append(report.duplicate(true))
			if reaction.size()>=4: break
	var bought: int=0
	var paid: int=0
	var shortfalls: Array[Dictionary]=[]
	for i: int in range(mini(trade.routes.size(),trade.last.size())):
		var r: Dictionary=trade.routes[i]
		if r["resource"]=="oil" and r["direction"]=="buy":
			var receipt: Dictionary=trade.last[i]
			bought+=int(receipt.get("amount",0))
			paid+=int(receipt.get("amount",0))*int(receipt.get("price",0))
			if int(receipt.get("amount",0))<int(r["quantity"]):
				var detail := {"partner":r["partner"],"origin":r["origin"],"destination":r["destination"],
					"quantity":r["quantity"],"amount":receipt.get("amount",0),"status":receipt.get("status","")}
				for limit: String in ["oil_crowding","oil_reserve","oil_cash"]:
					detail[limit]=receipt.get(limit,0)
				shortfalls.append(detail)
	# Use the existing authoritative evaluator; no strategic score is added here.
	var remaining: Array[Dictionary]=[]
	for row: Array in outcome["conditions"]:
		if row[1]<row[2] and row[0]!="경과 턴":
			remaining.append({"label":row[0],"actual":int(row[1]),"target":int(row[2])})
	return {"choices":economic_council_choices.duplicate(true),"reaction":reaction,"bought":bought,"paid":paid,
		"remaining":remaining,"win":outcome["win"],"shortfalls":shortfalls.slice(0,8),"shortfall_count":shortfalls.size()}

func oil_council_shortfalls(result: Dictionary) -> Array[Dictionary]:
	var list: Variant = result.get("shortfalls")
	var verified: Array[Dictionary] = []
	if not list is Array or list.size()>8: return verified
	for raw: Variant in list:
		if not raw is Dictionary or not participants.has(raw.get("partner")) or raw.get("partner")==side: continue
		if not raw.get("status") in ["delivered","paused","blocked","canal_detour","reserve","shortage"]: continue
		if not _plan_int(raw.get("origin"),0,ports.size()-1) or not _plan_int(raw.get("destination"),0,ports.size()-1): continue
		if not _plan_int(raw.get("quantity"),1,9999) or not _plan_int(raw.get("amount"),0,int(raw["quantity"])-1): continue
		var row: Dictionary=raw.duplicate()
		for factor: String in ["oil_crowding","oil_reserve","oil_cash"]:
			if not _plan_int(raw.get(factor),0,int(raw["quantity"])):
				row[factor]=0
		verified.append(row)
	return verified

func record_foreign_civil_case(quote: Dictionary, actual_food: int) -> void:
	if not foreign_council_enabled():
		return
	var host: String=quote["owner"]
	if host==side or not participants.has(host):
		return
	var previous: Dictionary=foreign_civil_cases.get(host,{})
	var supply: bool=quote["supply"]
	var same: bool=int(previous.get("port",-1))==int(quote["port"]) and int(previous.get("until",-1))==int(quote["until"])
	foreign_civil_cases[host]={"port":int(quote["port"]),"opened":int(previous.get("opened",turn)) if same else turn,"until":int(quote["until"]),
		"last":turn,"action":"supply" if supply else "access","fee":int(quote["fee"]),"food":maxi(0,actual_food) if supply else 0}

func restore_foreign_civil_cases(raw: Variant) -> void:
	foreign_civil_cases.clear()
	if not foreign_council_enabled() or not raw is Dictionary or raw.size()>participants.size():
		return
	for host: Variant in raw:
		var entry: Variant=raw[host]
		if not host is String or host==side or not participants.has(host) or not entry is Dictionary or not entry.get("action") in ["access","supply"]:
			continue
		if not _plan_int(entry.get("port"),0,ports.size()-1) or not _plan_int(entry.get("opened"),1,turn) or not _plan_int(entry.get("last"),int(entry["opened"]),turn) or not _plan_int(entry.get("until"),int(entry["last"])+1,int(entry["opened"])+government.CIVIL_ACCESS_TURNS):
			continue
		var supply: bool=entry["action"]=="supply"
		if not _plan_int(entry.get("fee"),0,500) or not _plan_int(entry.get("food"),0,government.CIVIL_SUPPLY_FOOD) or (int(entry["food"])>0)!=supply:
			continue
		foreign_civil_cases[host]={"port":int(entry["port"]),"opened":int(entry["opened"]),"until":int(entry["until"]),"last":int(entry["last"]),
			"action":entry["action"],"fee":int(entry["fee"]),"food":int(entry["food"])}

func record_foreign_council_action(partner: String, action: String, before: String, route: Dictionary = {}, terms: Dictionary = {}) -> void:
	if not foreign_council_enabled() or partner==side or not participants.has(partner):
		return
	var contracts := foreign_council_contracts(partner).duplicate(true)
	var agreements := foreign_council_agreements(partner).duplicate(true)
	var entry := {"turn":turn,"action":action,"before":before,"after":diplomacy.relation(side,partner)}
	if action in ["treaty","peace","extend"]:
		agreements[action]=entry.duplicate(true)
	if action in ["oil","supply"]:
		if action=="supply":
			if route.get("resource") not in ["food","steel","parts"] or route.get("direction")!="buy": return
			entry["resource"] = route["resource"]
		entry["origin"] = int(route["origin"])
		entry["destination"] = int(route["destination"])
		entry["quantity"] = int(route["quantity"])
		if not terms.is_empty():
			entry["expected"] = int(terms.get("delivered",0))
			entry["expected_price"] = int(terms.get("price",0))
		if terms.has("previous_partner") and terms.has("previous_quantity"):
			entry["previous_partner"]=terms["previous_partner"]
			entry["previous_quantity"]=terms["previous_quantity"]
		var resource: String = entry.get("resource","oil")
		var previous: Dictionary = contracts.get(resource,{})
		if previous.get("receipt") is Dictionary and foreign_council_route_index(partner,previous)==foreign_council_route_index(partner,entry) and int(previous.get("turn",0))<turn:
			entry = previous.duplicate(true)
		contracts[resource]=entry.duplicate(true)
	if not contracts.is_empty(): entry["contracts"]=contracts
	if not agreements.is_empty(): entry["agreements"]=agreements
	foreign_council_cases[partner] = entry

# A same-partner supply decision must not erase a signed diplomatic decision.
# Older valid saves still expose their last agreement without inventing history.
func foreign_council_agreements(partner:String) -> Dictionary:
	var previous:Dictionary=foreign_council_cases.get(partner,{})
	if previous.get("agreements") is Dictionary:return previous["agreements"]
	if previous.get("action") in ["treaty","peace","extend"]:
		return {previous["action"]:{"turn":previous["turn"],"action":previous["action"],"before":previous["before"],"after":previous["after"]}}
	return {}

func _foreign_agreement_followup(peer:String,agreement:Dictionary) -> Dictionary:
	var relation:String=diplomacy.relation(side,peer)
	var action:String=agreement["action"]
	var remaining:int=maxi(0,int(government.armistices.get(peer,0))-turn)
	var held:bool=false
	match action:
		"treaty":held=government.treaties.has(peer) and relation in ["peace","ally","truce"]
		"peace":held=relation in ["peace","ally"]
		"extend":held=relation=="truce" and remaining>0
	var row:Dictionary={"priority":75 if not held else (70 if agreement["after"]!=relation else 15),"partner":peer,"action":action,
		"relation":relation,"prior_relation":agreement["after"],"month":int(agreement["turn"]),"agreement_held":held}
	if action=="extend":row["armistice_remaining"]=remaining
	return row

func foreign_council_contracts(partner: String) -> Dictionary:
	var previous: Dictionary = foreign_council_cases.get(partner,{})
	if previous.get("contracts") is Dictionary: return previous["contracts"]
	if previous.get("action") in ["oil","supply"]: return {previous.get("resource","oil"):previous}
	return {}

func foreign_council_route_index(partner: String, entry: Dictionary) -> int:
	return trade.routes.find_custom(func(r):return r["partner"]==partner and r["resource"]==entry.get("resource","oil") and r["direction"]=="buy" and int(r["origin"])==int(entry.get("origin",-1)) and int(r["destination"])==int(entry.get("destination",-1)) and int(r["quantity"])==int(entry.get("quantity",-1)))

func _bind_foreign_council_contract(partner: String, entry: Dictionary) -> void:
	var i := foreign_council_route_index(partner,entry)
	if i<0 or i>=trade.last.size(): return
	var actual: Dictionary = trade.last[i]
	entry["receipt"] = {"month":turn,"status":str(actual["status"]),"amount":int(actual["amount"]),"relation":diplomacy.relation(side,partner),"origin_ok":ports[int(entry["origin"])]["owner"]==side,"destination_ok":ports[int(entry["destination"])]["owner"]==partner}
	for key: String in ["price","oil_rivals","oil_crowding","oil_reserve","oil_cash"]:
		if actual.has(key): entry["receipt"][key]=int(actual[key])

func _bind_foreign_council_settlement() -> void:
	for partner: String in foreign_council_cases:
		var entry: Dictionary = foreign_council_cases[partner]
		if entry.get("action") in ["oil","supply"]:
			_bind_foreign_council_contract(partner,entry)
		if entry.get("contracts") is Dictionary:
			for contract: Dictionary in entry["contracts"].values():
				_bind_foreign_council_contract(partner,contract)

func _clean_foreign_council_case(source: Variant) -> Dictionary:
	if not source is Dictionary: return {}
	var relations := ["ally","peace","truce","war","neutral"]
	if not _plan_int(source.get("turn"),1,turn) or source.get("action") not in ["treaty","oil","supply","extend","peace"] or source.get("before") not in relations or source.get("after") not in relations:
		return {}
	var clean := {"turn":int(source["turn"]),"action":source["action"],"before":source["before"],"after":source["after"]}
	if source["action"] in ["oil","supply"]:
		if source["action"]=="supply":
			if source.get("resource") not in ["food","steel","parts"]: return {}
			clean["resource"]=source["resource"]
		if not _plan_int(source.get("origin"),0,ports.size()-1) or not _plan_int(source.get("destination"),0,ports.size()-1) or source["origin"]==source["destination"] or not _plan_int(source.get("quantity"),1,9999):
			return {}
		for k: String in ["origin","destination","quantity"]:
			clean[k]=int(source[k])
		if _plan_int(source.get("expected"),0,int(clean["quantity"])) and _plan_int(source.get("expected_price"),0,9999):
			clean["expected"]=int(source["expected"])
			clean["expected_price"]=int(source["expected_price"])
		if source.get("previous_partner") is String and source["previous_partner"]!=side and participants.has(source["previous_partner"]) and _plan_int(source.get("previous_quantity"),1,9999):
			clean["previous_partner"]=source["previous_partner"]
			clean["previous_quantity"]=int(source["previous_quantity"])
		var receipt: Variant=source.get("receipt")
		if receipt is Dictionary and _plan_int(receipt.get("month"),int(source["turn"]),turn-1) and receipt.get("status") in ["delivered","paused","blocked","canal_detour","reserve","shortage"] and _plan_int(receipt.get("amount"),0,int(source["quantity"])) and (int(receipt["amount"])>0)==(receipt["status"]=="delivered") and receipt.get("relation") in relations and receipt.get("origin_ok") is bool and receipt.get("destination_ok") is bool:
			clean["receipt"]={"month":int(receipt["month"]),"status":receipt["status"],"amount":int(receipt["amount"]),"relation":receipt["relation"],"origin_ok":receipt["origin_ok"],"destination_ok":receipt["destination_ok"]}
			for key: String in ["price","oil_rivals","oil_crowding","oil_reserve","oil_cash"]:
				var limit: int=9999 if key=="price" else (participants.size()-2 if key=="oil_rivals" else int(clean["quantity"]))
				if _plan_int(receipt.get(key),0,limit): clean["receipt"][key]=int(receipt[key])
	return clean

func restore_foreign_council_cases(raw: Variant) -> void:
	foreign_council_cases.clear()
	if not foreign_council_enabled() or not raw is Dictionary or raw.size()>participants.size():
		return
	for partner: Variant in raw:
		if not partner is String or partner==side or not participants.has(partner): continue
		var source: Variant=raw[partner]
		var clean := _clean_foreign_council_case(source)
		if clean.is_empty(): continue
		if source.get("contracts") is Dictionary:
			var contracts := {}
			for resource: String in ["oil","food","steel","parts"]:
				var row := _clean_foreign_council_case(source["contracts"].get(resource))
				if row.get("action") in ["oil","supply"] and row.get("resource","oil")==resource:
					contracts[resource]=row
			if not contracts.is_empty(): clean["contracts"]=contracts
		var agreements:Dictionary={}
		if source.get("agreements") is Dictionary:
			for action:String in ["treaty","peace","extend"]:
				var row:=_clean_foreign_council_case(source["agreements"].get(action))
				if row.get("action")==action:
					agreements[action]=row
		if clean["action"] in ["treaty","peace","extend"] and not agreements.has(clean["action"]):
			agreements[clean["action"]] = {"turn":clean["turn"],"action":clean["action"],"before":clean["before"],"after":clean["after"]}
		# Legacy records keep their old shape unless a separate agreement record exists.
		if source.get("agreements") is Dictionary and not agreements.is_empty():clean["agreements"]=agreements
		foreign_council_cases[partner]=clean

func record_major_council_order(role: String, title: String, result: String, proposal: Dictionary, prior: Dictionary) -> void:
	if not major_council_enabled() or not role in ["operations","logistics","shipyard","administration","finance","diplomacy"]:
		return
	major_council_order = {"turn":turn,"role":role,"title":title.left(180),"result":result.left(240),
		"port":int(proposal.get("port",-1)),"origin":int(proposal.get("origin",-1)),"gold":int(prior["gold"]),"oil":int(prior["oil"]),
		"own":owned_count(),"region":int(_major_council_region_count())}

func _major_council_region_count() -> int:
	var region: int = int(goal["region"])
	var count := 0
	for port: Dictionary in ports:
		if int(port["region"])==region and (port["owner"]==side or diplomacy.relation(side,port["owner"])=="ally"):
			count += 1
	return count

func restore_major_council_order(raw: Variant) -> void:
	major_council_order.clear()
	if not major_council_enabled() or not raw is Dictionary or not _plan_int(raw.get("turn"),1,turn) or raw.get("role") not in ["operations","logistics","shipyard","administration","finance","diplomacy"]:
		return
	if not raw.get("title") is String or not raw.get("result") is String:
		return
	for k: String in ["port","origin","gold","oil","own","region"]:
		var low := -1 if k in ["port","origin"] else 0
		var high := ports.size()-1 if k in ["port","origin"] else (ports.size() if k in ["own","region"] else 100000000)
		if not _plan_int(raw.get(k),low,high):
			return
	major_council_order = {"turn":int(raw["turn"]),"role":raw["role"],"title":raw["title"].left(180),"result":raw["result"].left(240),
		"port":int(raw["port"]),"origin":int(raw["origin"]),"gold":int(raw["gold"]),"oil":int(raw["oil"]),"own":int(raw["own"]),"region":int(raw["region"])}

func council_plan_kind() -> String:
	if side=="pl" and year==1939 and start_month==9:
		return "rebuild"
	if side=="us" and year==1941 and start_month==12:
		return "commission"
	return ""

func record_council_plan_command(role: String, proposal: Dictionary) -> void:
	var kind := council_plan_kind()
	if kind=="rebuild" and role=="administration" and int(proposal.get("port",-1))==int(goal["home"]):
		if council_plan.is_empty():
			council_plan = {"kind":kind,"started":turn,"port":int(goal["home"]),"last":turn}
		council_plan["last"] = turn
	elif kind=="commission" and role=="shipyard" and proposal.get("action","")=="build":
		if not council_plan.is_empty() and council_plan.get("stage") in ["ordered","delivered"]:
			return
		for order: Dictionary in naval.construction:
			if order["key"]==proposal.get("ship") and order["side"]==side:
				council_plan = {"kind":kind,"started":turn,"port":int(order["port"]),"ship":str(order["key"]),"due":int(order["ready"]),"stage":"ordered"}
				return
	elif kind=="commission" and role=="operations" and council_plan.get("stage")=="delivered":
		var fleet: Dictionary = naval.find_fleet(int(proposal.get("fleet",-1)))
		if fleet.get("side","")==side and str(council_plan["ship"]) in fleet.get("ships",[]):
			council_plan["stage"] = "assigned"
			council_plan["assigned"] = turn

func _record_council_plan_yard_events(events: Array) -> void:
	if council_plan.get("stage")!="ordered":
		return
	for event: Dictionary in events:
		if event["side"]==side and event["key"]==council_plan["ship"] and int(event["port"])==int(council_plan["port"]):
			council_plan["stage"] = "delivered" if event["state"]=="delivered" else "lost"
			return

func _plan_int(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floorf(float(value))==float(value) and value>=low and value<=high

func restore_council_plan(raw: Variant) -> void:
	council_plan.clear()
	var kind := council_plan_kind()
	if not raw is Dictionary or kind.is_empty() or raw.get("kind")!=kind or not _plan_int(raw.get("started"),1,turn) or not _plan_int(raw.get("port"),0,ports.size()-1):
		return
	var born := int(raw["started"])
	var port := int(raw["port"])
	if kind=="rebuild":
		if port==int(goal["home"]) and _plan_int(raw.get("last"),born,turn):
			council_plan = {"kind":kind,"started":born,"port":port,"last":int(raw["last"])}
		return
	var key: Variant = raw.get("ship")
	var phase: Variant = raw.get("stage")
	if not key is String or Hull.spec(key).get("side")!=side or phase not in ["ordered","delivered","assigned","lost"] or not _plan_int(raw.get("due"),born+1,born+15):
		return
	var due := int(raw["due"])
	if phase=="ordered" and not naval.construction.any(func(order): return order["key"]==key and order["side"]==side and int(order["port"])==port and int(order["ready"])==due):
		return
	if phase in ["delivered","assigned"] and turn<due:
		return
	if phase=="assigned" and not _plan_int(raw.get("assigned"),due,turn):
		return
	council_plan = {"kind":kind,"started":born,"port":port,"ship":key,"due":due,"stage":phase}
	if phase=="assigned":
		council_plan["assigned"] = int(raw["assigned"])

# Only the existing victory evaluator supplies these goals. History is
# optional presentation evidence, retained in the existing 12-month journal.
func _council_goal_snapshot(evaluated: Dictionary = {}) -> Dictionary:
	var result := {}
	if evaluated.is_empty(): evaluated=victory.evaluate(self)
	for row: Array in evaluated["conditions"]:
		result[row[0]]={"actual":int(row[1]),"target":int(row[2])}
	return result

# Accept recorded category flags only when their count agrees with that
# month's real victory row. Never manufacture history on older saves.
func _program_record_flags(record: Dictionary, phase: String) -> Dictionary:
	var raw: Variant=record.get("program_"+phase,{})
	var goals: Variant=record.get("goals_"+phase,{})
	if not goals is Dictionary:return {}
	var goal: Variant=goals.get("국가 발전 과제",{})
	if not raw is Dictionary or raw.size()!=victory.PROGRAM_LABELS.size() or not goal is Dictionary:return {}
	var flags := {};var count := 0
	for key: String in victory.PROGRAM_LABELS:
		if not raw.get(key) is bool:return {}
		flags[key]=raw[key];count+=int(raw[key])
	if goal.get("actual")!=count or goal.get("target")!=int(victory.targets.get("program",0)):return {}
	return flags

func _program_record_evidence(record: Dictionary, phase: String, flags: Dictionary) -> Dictionary:
	var raw: Variant=record.get("program_evidence_"+phase,{})
	if flags.is_empty() or not raw is Dictionary or raw.size()!=flags.size():return {}
	var result := {}
	for key: String in flags:
		var list: Variant=raw.get(key)
		if not list is Array or list.size()>512 or flags[key]!=not list.is_empty():return {}
		var items := []
		for item in list:
			if key in ["development","defense","civil"]:
				if not _plan_int(item,0,ports.size()-1) or not victory.baseline.any(func(p):return int(p["id"])==int(item)):return {}
				item=int(item)
			elif key=="trade":
				if not item is String or item==side or not participants.has(item):return {}
			elif not item is String or item.length()>100:return {}
			if item in items:return {}
			items.append(item)
		result[key]=items
	return result

func program_month_followup() -> Dictionary:
	if int(victory.targets.get("program",0))<=0 or turn<=1:return {}
	var last:=last_settlement_record()
	var after:=_program_record_flags(last,"after")
	if after.is_empty():return {}
	var before: Dictionary={}
	var earlier: Dictionary=last
	if chronicle.size()>=2 and int(chronicle[-2].get("turn",0))==turn-1:
		earlier=chronicle[-2]
		before=_program_record_flags(earlier,"after")
	var full_month:=not before.is_empty()
	if not full_month:
		earlier=last
		before=_program_record_flags(last,"before")
	if before.is_empty():return {}
	var start_evidence:=_program_record_evidence(earlier,"after" if full_month else "before",before)
	var end_evidence:=_program_record_evidence(last,"after",after)
	var changes: Array[Dictionary]=[]
	for key: String in victory.PROGRAM_LABELS:
		if before[key]!=after[key]:
			var subjects: Array=end_evidence.get(key,[]) if after[key] else start_evidence.get(key,[])
			changes.append({"category":key,"met":after[key],"subjects":subjects.duplicate()})
	return {"turn":turn-1,"full_month":full_month,"changes":changes,"before":before,"after":after}

func _quarter_sequence(rows: Dictionary) -> Array:
	var sequence := ["해역 확보","자국 항구","본토 유지"]
	if goal.get("mode","national")=="survival" or (rows.has("보유 자금") and not rows.has("해역 확보")):
		sequence=["보유 자금","국가 발전 과제","본토 상업","본토 유지"]
		if rows.has("비교전 상태"):
			sequence.insert(1,"비교전 상태")
	return sequence.filter(func(name):return rows.has(name))

# Derive the directive only from a saved opening record, never from mutable
# mid-quarter values. Old journals retain their original fixed rotation.
func regular_quarter_directive(quarter: int, rows: Dictionary = {}) -> Dictionary:
	if rows.is_empty(): rows=_council_goal_snapshot()
	var sequence:=_quarter_sequence(rows)
	if quarter<0 or sequence.is_empty():return {}
	var old_focus:String=str(sequence[quarter%sequence.size()])
	var start:=1+quarter*3
	var opening:=_quarter_goal_record(start)
	if quarter==0 or not opening.has("quarter_focus_version"):
		return {"focus":old_focus,"reason":"initial" if quarter==0 else "legacy","valid":true}
	if not _plan_int(opening.get("quarter_focus_version"),1,1):
		return {"focus":old_focus,"reason":"unverified","valid":false}
	var measured:=_read_council_goal_snapshot(opening,"after",start,rows)
	if measured.is_empty():
		return {"focus":old_focus,"reason":"unverified","valid":false}
	var previous:=_read_council_goal_snapshot(_quarter_goal_record(start-3),"after",start-3,rows)
	if previous.is_empty() and start==4:
		previous=_read_council_goal_snapshot(_quarter_goal_record(2),"before",2,rows)
	# Include all actionable evaluator rows, including national programs that
	# were not part of the old national rotation. Time itself is not an order.
	for name: String in ["비교전 상태","국가 발전 과제","보유 자금","본토 상업","해역 확보","자국 항구","본토 유지"]:
		if measured.has(name) and not sequence.has(name):sequence.append(name)
	var focus:="본토 유지"
	var reason:="maintenance"
	var gap:=-1.0
	var deteriorated:=false
	if int(measured["본토 유지"]["missing"])>0:
		return {"focus":focus,"reason":"home_risk","valid":true,"opening":measured[focus]}
	for name: String in sequence:
		var item:Dictionary=measured[name]
		if int(item["missing"])<=0:continue
		var decline:bool=previous.has(name) and int(item["actual"])<int(previous[name]["actual"])
		var ratio:=float(item["missing"])/maxf(1.0,float(item["target"]))
		if gap<0 or (decline and not deteriorated) or (decline==deteriorated and ratio>gap):
			focus=name
			gap=ratio
			deteriorated=decline
			reason="declined" if decline else "unmet"
	return {"focus":focus,"reason":reason,"valid":true,"opening":measured[focus]}

func regular_quarter_focus(quarter: int, rows: Dictionary = {}) -> String:
	return str(regular_quarter_directive(quarter,rows).get("focus",""))

func _read_council_goal_snapshot(record: Dictionary, phase: String, expected_turn: int, current: Dictionary) -> Dictionary:
	if int(record.get("turn",0))!=expected_turn or phase not in ["before","after"]:
		return {}
	var raw: Variant = record.get("goals_"+phase)
	var measured: Variant = record.get(phase)
	if not raw is Dictionary or not measured is Dictionary or raw.size()!=current.size():
		return {}
	var result := {}
	for name: String in current:
		var value: Variant=raw.get(name)
		if not value is Dictionary:
			return {}
		var actual: Variant=value.get("actual")
		var target: Variant=value.get("target")
		if not (actual is int or actual is float) or not is_finite(float(actual)) or actual!=floorf(float(actual)) or absf(float(actual))>1000000000.0:
			return {}
		if not (target is int or target is float) or target!=int(current[name]["target"]) or (name!="보유 자금" and actual<0):
			return {}
		if name=="보유 자금" and actual!=measured.get("gold"): return {}
		if name=="자국 항구" and actual!=measured.get("ports"): return {}
		if name=="경과 턴" and actual!=expected_turn-(1 if phase=="after" else 2): return {}
		if name in ["본토 유지","비교전 상태"] and int(actual) not in [0,1]: return {}
		if name in ["해역 확보","자국 항구"] and actual>ports.size(): return {}
		result[name]={"name":name,"actual":int(actual),"target":int(target),"missing":maxi(0,int(target)-int(actual))}
	return result

# Quarter summaries use the 12-month chronicle, not the three-month
# dispatch window; the previous quarter stays accessible all three months.
func _quarter_goal_record(expected_turn: int) -> Dictionary:
	for record: Dictionary in chronicle:
		if int(record.get("turn",0))==expected_turn:
			return record
	return {}

# The most recently completed scheduled quarter remains visible for three
# turns. Old saves can have a missing history; never infer past progress from
# current values. Opening-quarter history starts at first settlement check.
func regular_quarter_review() -> Dictionary:
	var next_start: int=turn-((turn-1)%3)
	if next_start<=1:
		return {}
	var start:=next_start-3
	var current:=_council_goal_snapshot()
	var directive:=regular_quarter_directive(int((start-1)/3.0),current)
	var focus:=str(directive.get("focus",""))
	if focus.is_empty(): return {}
	if not directive.get("valid",false):
		return {"start":start,"end":next_start-1,"focus":focus,"verified":false}
	var close:=_read_council_goal_snapshot(_quarter_goal_record(next_start),"after",next_start,current)
	if close.is_empty():
		return {"start":start,"end":next_start-1,"focus":focus,"verified":false}
	var baseline: Dictionary={}
	var baseline_turn:=start
	var baseline_phase:="after"
	if start>1:
		baseline=_read_council_goal_snapshot(_quarter_goal_record(start),"after",start,current)
	if baseline.is_empty():
		baseline=_read_council_goal_snapshot(_quarter_goal_record(start+1),"before",start+1,current)
		baseline_phase="before"
	var changes: Array[Dictionary]=[]
	if not baseline.is_empty():
		for name: String in close:
			if name=="경과 턴" or name==focus or int(close[name]["actual"])==int(baseline[name]["actual"]): continue
			changes.append({"before":baseline[name],"after":close[name]})
	return {"start":start,"end":next_start-1,"focus":focus,"verified":true,"closed":close[focus],
		"baseline":baseline.get(focus,{}),"baseline_turn":baseline_turn,"baseline_phase":baseline_phase,
		"changes":changes}

# Validated optional evidence, without guessing missing old save flows.
func oil_month_report(record: Dictionary) -> Dictionary:
	var raw: Variant=record.get("oil_flow")
	if not raw is Dictionary or not record.get("after") is Dictionary or not record.get("before") is Dictionary:return {}
	var values:Dictionary={}
	for key:String in ["domestic","buy","sell","other","net"]:
		var val:Variant=raw.get(key)
		if not (val is int or val is float) or not is_finite(float(val)) or val!=floorf(float(val)) or absf(float(val))>9999:return {}
		values[key]=int(val)
	if mini(values["domestic"],mini(values["buy"],values["sell"]))<0 or values["domestic"]+values["buy"]-values["sell"]+values["other"]!=values["net"]:return {}
	if values["net"]!=int(record["after"].get("oil",-1))-int(record["before"].get("oil",-1)):return {}
	return values

# Read-only warning using actual current board legality, with no order issued.
func current_port_alerts() -> Array[int]:
	var result:Array[int]=[]
	if side.is_empty() or battle_active:return result
	for fleet:Dictionary in naval.fleets:
		var peer:String=fleet["side"]
		if peer==side or not ai.economies.has(peer) or diplomacy.relation(side,peer)!="war":continue
		for id:int in ai.adjacent_ports(int(fleet["port"])):
			if ports[id]["owner"]!=side or id in result or government.has_monthly_defense(self,id):continue
			if combat.capture_blocker(int(fleet["id"]),id,peer,turn,ports,naval,diplomacy,ai.economies[peer]).is_empty():result.append(id)
	result.sort()
	return result

func last_settlement_record() -> Dictionary:
	if chronicle.is_empty() or int(chronicle.back().get("turn",0))!=turn:
		return {}
	return chronicle.back()

# Keep only the month's actual changes to our ports and to coverage in the
# campaign's target region. Unrelated AI moves never become a capture report.
func _port_watch() -> Array[Dictionary]:
	var watch: Array[Dictionary] = []
	var region: int = int(goal.get("region",-1))
	for port: Dictionary in ports:
		var owner: String = port["owner"]
		var counts: bool = int(port["region"])==region and (owner==side or diplomacy.relation(side,owner)=="ally")
		watch.append({"owner":owner,"covered":counts,"relation":diplomacy.relation(side,owner)})
	return watch

func _port_turn_report(before: Array[Dictionary]) -> Dictionary:
	var after := _port_watch()
	var events: Array[Dictionary] = []
	var old_region := 0
	var new_region := 0
	for i in range(after.size()):
		var a: Dictionary = before[i]
		var b: Dictionary = after[i]
		old_region += int(a["covered"])
		new_region += int(b["covered"])
		var own_change: bool = (a["owner"]==side)!=(b["owner"]==side)
		var region_change: bool = a["covered"]!=b["covered"]
		if not own_change and not region_change:
			continue
		var captured: bool = a["owner"]!=b["owner"] and combat.reports.any(func(action):
			return action.get("action","")=="capture" and int(action.get("turn",-1))==turn-1 and int(action.get("port",-1))==i and action.get("side","")==b["owner"] and action.get("previous_owner","")==a["owner"])
		var event := {"port":i,"from":a["owner"],"to":b["owner"],"own":own_change,"region":int(b["covered"])-int(a["covered"]),"captured":captured}
		if a.has("relation") and b.has("relation"):
			event["relation_before"]=a["relation"]
			event["relation_after"]=b["relation"]
		events.append(event)
	return {"region_before":old_region,"region_after":new_region,"events":events}

# This report is optional in old saves. Malformed data cannot affect play
# and is not presented as confirmed history.
func port_month_review(record: Dictionary) -> Dictionary:
	var raw: Variant = record.get("port_report")
	if not raw is Dictionary or not raw.get("events") is Array or raw["events"].size()>ports.size():
		return {}
	for k: String in ["region_before","region_after"]:
		var n: Variant = raw.get(k)
		if not (n is int or n is float) or not is_finite(float(n)) or n!=floorf(float(n)) or n<0 or n>ports.size():
			return {}
	var seen := {}
	var valid: Array[Dictionary] = []
	for event in raw["events"]:
		if not event is Dictionary:
			continue
		var id: Variant = event.get("port")
		var region: Variant = event.get("region")
		if not (id is int or id is float) or not is_finite(float(id)) or id!=floorf(float(id)) or id<0 or id>=ports.size() or seen.has(int(id)):
			continue
		if not (region is int or region is float) or not is_finite(float(region)) or region!=floorf(float(region)) or not int(region) in [-1,0,1] or not event.get("own") is bool or not event.get("captured") is bool:
			continue
		var a: Variant = event.get("from")
		var b: Variant = event.get("to")
		if not a is String or not b is String or (a!="neutral" and not GOALS.data.has(a)) or (b!="neutral" and not GOALS.data.has(b)):
			continue
		if event["own"]!=((a==side)!=(b==side)) or (not event["own"] and int(region)==0) or (event["captured"] and a==b):
			continue
		seen[int(id)] = true
		var row := {"port":int(id),"from":a,"to":b,"own":event["own"],"region":int(region),"captured":event["captured"]}
		var r1: Variant=event.get("relation_before")
		var r2: Variant=event.get("relation_after")
		var relations: Array=["ally","war","peace","truce","neutral"]
		# Old or malformed optional evidence does not get reconstructed.
		if r1 is String and r2 is String and r1 in relations and r2 in relations:
			row["relation_before"]=r1
			row["relation_after"]=r2
		valid.append(row)
	return {"region_before":int(raw["region_before"]),"region_after":int(raw["region_after"]),"events":valid}

# Presentation-only receipt of the warning list displayed immediately before
# the month is settled. Old callers/saves have no receipt rather than a
# fabricated empty warning list. No simulation state or decision uses it.
func _capture_port_warning_snapshot(rows: Variant) -> Dictionary:
	if not rows is Array or rows.size()>ports.size():
		return {}
	var seen: Dictionary = {}
	var confirmed: Array[int] = []
	var general: Array[int] = []
	for row in rows:
		if not row is Dictionary or not row.get("observed") is bool:
			return {}
		var id: Variant = row.get("port")
		if not id is int or id<0 or id>=ports.size() or seen.has(id) or ports[id]["owner"]!=side:
			return {}
		seen[id]=true
		if row["observed"]:confirmed.append(id)
		else:general.append(id)
	confirmed.sort()
	general.sort()
	return {"turn":turn,"confirmed":confirmed,"general":general}

func port_warning_month_review(record: Dictionary) -> Dictionary:
	var raw: Variant = record.get("warnings_before")
	if not raw is Dictionary or not raw.get("confirmed") is Array or not raw.get("general") is Array:
		return {}
	var before_turn: Variant=raw.get("turn")
	var result_turn: Variant=record.get("turn")
	for value in [before_turn,result_turn]:
		if not (value is int or value is float) or not is_finite(float(value)) or value!=floorf(float(value)) or value<1:
			return {}
	if int(before_turn)+1!=int(result_turn) or int(result_turn)>turn:
		return {}
	var report := port_month_review(record)
	if report.is_empty() or report["events"].size()!=record["port_report"]["events"].size():
		return {}
	var seen: Dictionary={}
	var confirmed: Array[int]=[]
	var general: Array[int]=[]
	for key:String in ["confirmed","general"]:
		for id in raw[key]:
			if not (id is int or id is float) or not is_finite(float(id)) or id!=floorf(float(id)) or id<0 or id>=ports.size() or seen.has(int(id)):
				return {}
			seen[int(id)]=true
			if key=="confirmed":confirmed.append(int(id))
			else:general.append(int(id))
	var lost: Array[int]=[]
	for event:Dictionary in report["events"]:
		if event["own"] and event["from"]==side:
			lost.append(int(event["port"]))
	var confirmed_lost: Array[int]=[]
	var general_lost: Array[int]=[]
	var outside: Array[int]=[]
	for id:int in lost:
		if id in confirmed:confirmed_lost.append(id)
		elif id in general:general_lost.append(id)
		else:outside.append(id)
	return {"confirmed":confirmed,"general":general,"confirmed_lost":confirmed_lost,"general_lost":general_lost,"outside_lost":outside}

# Optional history only. It never restores a pending order or reads arbitrary text.
func deferred_move_expiry(record: Dictionary) -> Dictionary:
	var raw: Variant = record.get("deferred_move_expiry")
	if not raw is Dictionary:
		return {}
	var route := {}
	for key: String in ["origin","port"]:
		var v: Variant = raw.get(key)
		if not (v is int or v is float) or not is_finite(float(v)) or v!=floorf(float(v)) or v<0 or v>=ports.size():
			return {}
		route[key] = int(v)
	return route if route["origin"]!=route["port"] else {}

func yard_review() -> Dictionary:
	var pending: Array[Dictionary] = []
	for order: Dictionary in naval.construction:
		if order["side"]==side:
			pending.append({"key":order["key"],"port":int(order["port"]),"ready":int(order["ready"])})
	pending.sort_custom(func(a,b):return a["ready"]<b["ready"] if a["ready"]!=b["ready"] else a["key"]<b["key"])
	var events: Array[Dictionary] = []
	var raw: Variant = last_settlement_record().get("yard_events",[])
	if raw is Array and raw.size()<=512:
		var seen := {}
		for event in raw:
			if not event is Dictionary or not event.get("key") is String or event.get("side")!=side or not event.get("state") in ["delivered","lost_yard"]:
				continue
			var id: Variant = event.get("port")
			var key: String = event["key"]
			if not (id is int or id is float) or not is_finite(float(id)) or id!=floorf(float(id)) or id<0 or id>=ports.size() or seen.has(key) or Hull.spec(key).get("side")!=side:
				continue
			seen[key] = true
			events.append({"key":key,"port":int(id),"state":event["state"]})
	return {"pending":pending,"events":events}

# A saved council note never authorizes a command. The current move is revalidated on review and execution.
func restore_council_deferred_move(raw: Variant) -> void:
	council_deferred_move = {}
	if not raw is Dictionary or raw.get("side")!=side:
		return
	var entry := {"side":side}
	for key: String in ["due","fleet","origin","port","supply","oil"]:
		var v: Variant = raw.get(key)
		if not (v is int or v is float) or not is_finite(float(v)) or v!=floorf(float(v)) or v<0 or v>1000000000:
			return
		entry[key] = int(v)
	if entry["due"]<=1 or (entry["due"]!=turn and entry["due"]!=turn+1) or entry["origin"]>=ports.size() or entry["port"]>=ports.size() or entry["origin"]==entry["port"] or entry["supply"]>100:
		return
	council_deferred_move = entry

func _council_dispatch_review(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not raw.get("expected") is String or raw["expected"].is_empty() or raw["expected"].length()>240:
		return {}
	var clean := {"expected":raw["expected"].replace("\n"," ").replace("\r"," ")}
	if raw.get("role") in ["operations","logistics","administration","shipyard","finance","diplomacy","intelligence"]:
		clean["role"] = raw["role"]
	for key: String in ["port","origin","projected_gold","projected_oil","projected_parts","projected_steel","projected_food"]:
		var value: Variant = raw.get(key)
		if (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and absf(float(value))<=1000000000:
			if key not in ["port","origin"] or (int(value)>=0 and int(value)<ports.size()):
				clean[key] = int(value)
	if raw.get("goal_checked") is bool and raw["goal_checked"]:
		clean["goal_checked"] = true
	var changes: Variant = raw.get("goals")
	if changes is Array and changes.size()<=8:
		var rows: Array[Dictionary] = []
		var seen := {}
		for row in changes:
			if not row is Dictionary or not row.get("name") in ["본토 유지","자국 항구","해역 확보","경과 턴","보유 자금","본토 상업","국가 발전 과제","비교전 상태"] or seen.has(row["name"]):
				continue
			var numbers := {}
			for key: String in ["before","after","target"]:
				var v: Variant = row.get(key)
				if (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and absf(float(v))<=1000000000:
					numbers[key] = int(v)
			if numbers.size()!=3 or numbers["target"]<=0 or numbers["before"]==numbers["after"]:
				continue
			numbers["name"] = row["name"]
			rows.append(numbers)
			seen[row["name"]] = true
		if not rows.is_empty():
			clean["goals"] = rows
	# A chosen goal is presentation evidence only, never an input to victory.
	# Keep the immediate comparison even when there was no numeric change.
	var focused:Variant=raw.get("goal_focus")
	if focused is Dictionary and focused.get("name") in ["본토 유지","자국 항구","해역 확보","보유 자금","본토 상업","국가 발전 과제","비교전 상태"]:
		var name:String=focused["name"]
		var low:int=-1000000000 if name=="보유 자금" else 0
		if _plan_int(focused.get("before"),low,1000000000) and _plan_int(focused.get("after"),low,1000000000) and _plan_int(focused.get("target"),1,1000000000):
			var row:Dictionary={"name":name,"before":int(focused["before"]),"after":int(focused["after"]),"target":int(focused["target"])}
			var matching:Array=clean.get("goals",[]).filter(func(x):return x.get("name")==name)
			if (row["before"]==row["after"] and matching.is_empty()) or (matching.size()==1 and matching[0]==row):
				if clean.get("goal_checked",false):clean["goal_focus"]=row
	var alliance:Variant=raw.get("alliance")
	if alliance is Dictionary and clean.get("role")=="diplomacy" and alliance.get("peer") is String and alliance["peer"]!=side and participants.has(alliance["peer"]) and alliance.get("accepted") is bool and alliance.get("reason") in ["accepted","third_conflict","historical_adversary","treaty_required","insufficient_interest"] and alliance["accepted"]==(alliance["reason"]=="accepted") and _plan_int(alliance.get("response"),-200,200) and _plan_int(alliance.get("minimum"),32,44) and _plan_int(alliance.get("cost"),0,150) and (int(alliance["cost"])>=45 if alliance["accepted"] else int(alliance["cost"])==0) and alliance.get("conflict") is Array:
		var conflicts:Array=[]
		for peer:Variant in alliance["conflict"]:
			if peer is String and peer not in [side,alliance["peer"]] and participants.has(peer) and peer not in conflicts:conflicts.append(peer)
		if conflicts.size()==alliance["conflict"].size() and (not conflicts.is_empty())==(alliance["reason"]=="third_conflict"):
			clean["alliance"]={"peer":alliance["peer"],"accepted":alliance["accepted"],"reason":alliance["reason"],"response":int(alliance["response"]),"minimum":int(alliance["minimum"]),"cost":int(alliance["cost"]),"conflict":conflicts}
	var policy_change: Variant = raw.get("economic_policy")
	if policy_change is Dictionary and clean.get("role")=="finance" and economy.POLICY_LABELS.has(policy_change.get("from","")) and economy.POLICY_LABELS.has(policy_change.get("to","")) and policy_change["from"]!=policy_change["to"] and policy_change.get("adviser") is String and _civil_review_person(policy_change["adviser"]):
		clean["economic_policy"]={"from":policy_change["from"],"to":policy_change["to"],"adviser":policy_change["adviser"]}
		var projected: Dictionary = _policy_effect_record(policy_change.get("forecast",{}))
		if not projected.is_empty():
			clean["economic_policy"]["forecast"]=projected
	var advice: Variant = raw.get("advice")
	if advice is Dictionary and advice.get("kind")=="policy" and clean.get("role")=="finance" and clean.has("economic_policy"):
		var change: Dictionary = clean["economic_policy"]
		var metric: String = str(advice.get("metric",""))
		var allowed: Array = {"industry":["steel","parts"],"security":["food"],"trade":["gold"]}.get(change["to"],[])
		if metric in allowed and not str(change["adviser"]).is_empty() and advice.get("person")==change["adviser"] and _plan_int(advice.get("target"),1,9999) and change.get("forecast",{}).get(metric)==int(advice["target"]):
			var target := int(advice["target"])
			var evidence := {"person":change["adviser"],"kind":"policy","metric":metric,"target":target}
			if _plan_int(advice.get("actual"),0,9999) and advice.get("outcome")==_policy_advice_outcome(int(advice["actual"]),target):
				evidence.merge({"actual":int(advice["actual"]),"outcome":advice["outcome"]})
			clean["advice"]=evidence
		return clean
	# Civil investment is a distinct dated commitment, not a forecast of total
	# national income. A vacant office still records the outcome, but earns no trust.
	if advice is Dictionary and clean.get("role")=="administration" and advice.get("kind")=="investment":
		var person: Variant = advice.get("person")
		var finance: Variant = advice.get("finance","")
		var kind: Variant = advice.get("investment")
		var id: Variant = advice.get("port")
		if person is String and finance is String and _civil_review_person(person) and _civil_review_person(finance) and kind in ["commerce","industry","repair"] and _plan_int(id,0,ports.size()-1) and clean.get("port",-1)==int(id):
			var maximum := 100 if kind=="repair" else 5
			if _plan_int(advice.get("was"),0,maximum) and _plan_int(advice.get("target"),0,maximum):
				var was := int(advice["was"])
				var target := int(advice["target"])
				if (kind=="repair" and was>0 and target==maxi(0,was-25)) or (kind!="repair" and target==was+1):
					var evidence := {"person":person,"finance":finance,"kind":"investment","investment":kind,"port":int(id),"was":was,"target":target}
					if advice.get("retained") is bool and _plan_int(advice.get("actual"),0,maximum) and advice.get("outcome") in ["met","partial","missed"]:
						var actual := int(advice["actual"])
						var retained: bool = advice["retained"]
						if advice["outcome"]==_civil_review_outcome(str(kind),was,target,actual,retained):
							evidence.merge({"actual":actual,"retained":retained,"outcome":advice["outcome"]})
					clean["advice"] = evidence
		return clean
	if advice is Dictionary and clean.get("role") in ["finance","logistics","diplomacy"]:
		var person: Variant = advice.get("person")
		var kind: Variant = advice.get("kind")
		if person is String and not person.is_empty() and person.length()<=100 and kind in ["oil","reserve","resupply","treaty","extend"] and kind in {"finance":["oil","reserve"],"logistics":["resupply"],"diplomacy":["treaty","extend"]}[clean["role"]]:
			var evidence := {"person":person,"kind":kind}
			if kind=="oil" and advice.get("partner") is String and advice["partner"]!=side and participants.has(advice["partner"]) and _plan_int(advice.get("origin"),0,ports.size()-1) and _plan_int(advice.get("destination"),0,ports.size()-1) and _plan_int(advice.get("quantity"),1,100000):
				for key in ["partner","origin","destination","quantity"]:
					evidence[key] = advice[key] if key=="partner" else int(advice[key])
			elif kind=="reserve" and _plan_int(advice.get("target"),0,100000):
				evidence["target"] = int(advice["target"])
				if evidence["target"]>0 and advice.get("pledged") is bool and advice["pledged"]:
					evidence["pledged"] = true
					for measure: String in ["settled_reserve","settled_cash"]:
						if _plan_int(advice.get(measure),-1000000000,1000000000):
							evidence[measure] = int(advice[measure])
			elif kind=="resupply" and _plan_int(advice.get("actual"),1,100):
				evidence["actual"] = int(advice["actual"])
			elif kind in ["treaty","extend"] and advice.get("partner") is String and advice["partner"]!=side and participants.has(advice["partner"]):
				if kind=="treaty" or _plan_int(advice.get("until"),1,turn+6):
					evidence["partner"] = advice["partner"]
					if kind=="extend":
						evidence["until"] = int(advice["until"])
			if evidence.size()>2:
				if advice.get("outcome") in ["met","partial","missed","untracked"]:
					evidence["outcome"] = advice["outcome"]
				if kind=="oil" and _plan_int(advice.get("actual"),0,int(evidence["quantity"])):
					evidence["actual"] = int(advice["actual"])
				clean["advice"] = evidence
	return clean

# Accept only existing same-country roster identities or an explicitly vacant office.
func _civil_review_person(person: String) -> bool:
	return person.is_empty() or (person.length()<=100 and NationalStaff.known(person,side))

func _civil_review_outcome(kind: String, was: int, target: int, actual: int, retained: bool) -> String:
	if not retained:
		return "missed"
	if kind=="repair":
		return "met" if actual<=target else ("partial" if actual<was else "missed")
	return "met" if actual>=target else ("partial" if actual>was else "missed")

func _policy_effect_record(raw: Variant) -> Dictionary:
	if not raw is Dictionary:
		return {}
	var clean := {}
	for key: String in ["gold","steel","food","oil","parts"]:
		if not _plan_int(raw.get(key),-9999,9999):
			return {}
		clean[key]=int(raw[key])
	return clean

func _policy_advice_outcome(actual: int, target: int) -> String:
	return "met" if actual>=target else ("partial" if actual>0 else "missed")

# Credit only the named original adviser who recommended the selected policy.
# Score its direct measured contribution, not unrelated trade or country events.
func _settle_council_policy(active: String, effect: Dictionary) -> void:
	for dispatch: Dictionary in council_dispatches:
		var review: Dictionary = dispatch.get("review",{})
		var advice: Dictionary = review.get("advice",{})
		if dispatch["turn"]!=turn or advice.get("kind")!="policy" or advice.has("outcome") or review.get("economic_policy",{}).get("to")!=active:
			continue
		var actual := maxi(0,int(effect.get(advice["metric"],0)))
		advice.merge({"actual":actual,"outcome":_policy_advice_outcome(actual,int(advice["target"]))})

func economic_policy_followup() -> Dictionary:
	if not economy.policy_tradeoffs or turn<=1:
		return {}
	var last := last_settlement_record()
	var policy: Variant = last.get("economic_policy",{})
	if not policy is Dictionary or not economy.POLICY_LABELS.has(policy.get("policy","")):
		return {}
	var actual := _policy_effect_record(policy.get("direct",{}))
	if actual.is_empty():
		return {} # older saved reports did not measure the direct contribution
	var result := {"policy":policy["policy"],"actual":actual,"turn":turn-1}
	for entry: Dictionary in last_council_dispatches():
		var review: Dictionary = entry.get("review",{})
		var p: Dictionary = review.get("economic_policy",{})
		if p.get("to")==result["policy"] and not _policy_effect_record(p.get("forecast",{})).is_empty():
			result["decision"]=p.duplicate(true)
			result["advice"]=review.get("advice",{}).duplicate(true)
			break
	return result

# Evaluate after the complete month's other actors and events, once, against
# the actual retained investment. The original adviser stays bound to this record.
func _settle_council_civil() -> void:
	for dispatch: Dictionary in council_dispatches:
		var advice: Dictionary = dispatch.get("review",{}).get("advice",{})
		if int(dispatch["turn"])!=turn or advice.get("kind","")!="investment" or advice.has("outcome"):
			continue
		var port: Dictionary = ports[int(advice["port"])]
		var kind := str(advice["investment"])
		var actual := int(port["damage" if kind=="repair" else kind])
		var retained: bool = port["owner"]==side
		advice.merge({"actual":actual,"retained":retained,"outcome":_civil_review_outcome(kind,int(advice["was"]),int(advice["target"]),actual,retained)})

# Resolve only the contract or reserve this person recommended, never total monthly gains.
func _settle_council_advice() -> void:
	for dispatch: Dictionary in council_dispatches:
		var advice: Dictionary = dispatch.get("review",{}).get("advice",{})
		if dispatch["turn"]!=turn or advice.is_empty() or advice.has("outcome"):
			continue
		match str(advice["kind"]):
			"oil":
				var index := foreign_council_route_index(str(advice["partner"]),advice)
				if index<0 or index>=trade.last.size():
					advice["outcome"] = "untracked"
					continue
				var quantity := int(advice["quantity"])
				var amount := clampi(int(trade.last[index].get("amount",0)),0,quantity)
				advice["actual"] = amount
				advice["outcome"] = "met" if amount==quantity else ("partial" if amount>0 else "missed")
			"reserve":
				advice["outcome"] = "untracked"
				var target := int(advice["target"])
				if advice.get("pledged",false):
					advice["settled_reserve"] = int(trade.cash_reserve)
					advice["settled_cash"] = int(economy.gold)
					advice["outcome"] = "met" if trade.cash_reserve>=target and economy.gold>=target else "missed"
				elif int(trade.cash_reserve)==target:
					advice["outcome"] = "met" if economy.gold>=target else "missed"

# Score the executed agreement, not the country's general standing or other actions.
func _settle_council_diplomacy() -> void:
	for dispatch in council_dispatches:
		var advice: Dictionary = dispatch.get("review",{}).get("advice",{})
		if dispatch["turn"]!=turn or advice.has("outcome") or advice.get("kind","") not in ["treaty","extend"]:
			continue
		var partner := str(advice["partner"])
		var relation: String = diplomacy.relation(side,partner)
		var honored: bool = government.treaties.has(partner) and relation in ["ally","peace","truce"] if advice["kind"]=="treaty" else relation=="truce" and int(government.armistices.get(partner,0))==int(advice["until"])
		advice["outcome"] = "met" if honored else "missed"

# Save compact evidence when its detailed report leaves the visible history.
func _archive_council_advice(row: Dictionary) -> void:
	var review: Dictionary = row.get("review",{})
	var advice: Dictionary = review.get("advice",{})
	var result := str(advice.get("outcome",""))
	var person := str(advice.get("person",""))
	var role := str(review.get("role",""))
	var date := date_for_turn(year,start_month,int(row["turn"]))
	if result not in ["met","partial","missed"] or government.person_entry(person,side,int(date[0]),int(date[1])).is_empty():
		return
	var office: Dictionary = council_reputation.get(role,{})
	var record: Dictionary = office.get(person,{})
	office[person] = {"last":result,"score":clampi(int(record.get("score",0))+_council_advice_points(result),-2,2)}
	council_reputation[role] = office

func restore_council_reputation(raw: Variant) -> void:
	council_reputation.clear()
	if not raw is Dictionary:
		return
	for role in ["finance","logistics","diplomacy","administration"]:
		var office: Variant = raw.get(role,{})
		if not office is Dictionary or office.size()>512:
			continue
		for person in office:
			var entry: Variant = office[person]
			if not person is String or not entry is Dictionary or entry.get("last") not in ["met","partial","missed"] or not _plan_int(entry.get("score"),-2,2):
				continue
			if not NationalStaff.known(person,side):
				continue
			if not council_reputation.has(role):
				council_reputation[role] = {}
			council_reputation[role][person] = {"last":entry["last"],"score":int(entry["score"])}

func _council_advice_points(result: String) -> int:
	return 1 if result=="met" else (-1 if result=="missed" else 0)

func council_advice_record(person: String, role: String) -> Dictionary:
	if person.is_empty():
		return {"last":"","score":0}
	var archived: Dictionary = council_reputation.get(role,{}).get(person,{})
	var previous := ""
	var score := int(archived.get("score",0))
	# Apply the same bounds in execution order before and after archival.
	for row in council_dispatches:
		var review: Dictionary = row.get("review",{})
		var advice: Dictionary = review.get("advice",{})
		if int(row["turn"])>=turn or review.get("role","")!=role or advice.get("person","")!=person:
			continue
		var result := str(advice.get("outcome",""))
		if result not in ["met","partial","missed"]:
			continue
		previous = result
		score = clampi(score + _council_advice_points(result),-2,2)
	return {"last":str(archived.get("last","")) if previous.is_empty() else previous,"score":score}

func has_council_reserve_commitment() -> bool:
	for row: Dictionary in council_dispatches:
		if int(row["turn"])==turn and row.get("review",{}).get("advice",{}).get("pledged",false):
			return true
	return false

func record_council_dispatch(title: String, result: String, before: Dictionary, review: Dictionary = {}) -> void:
	var after := monthly_snapshot()
	var delta := {}
	for key: String in COUNCIL_RESOURCE_KEYS:
		var change: int = int(after[key])-int(before[key])
		if change != 0:
			delta[key] = change
	# The display may be compact, but unsettled orders are evidence for month-end
	# and adviser reputation. Retain every dispatch until the existing history horizon.
	var row := {"turn":turn,"title":title,"result":result,"delta":delta}
	var clean := _council_dispatch_review(review)
	if has_council_reserve_commitment() and clean.has("advice"):
		clean["advice"].erase("pledged")
	if not clean.is_empty():
		row["review"] = clean
	council_dispatches.append(row)

# A dispatch belongs to the settlement immediately after its order month,
# not to whichever settlement happens to be newest.
func council_dispatch_settlement(order_turn: int) -> Dictionary:
	if order_turn>=turn or order_turn<maxi(1,turn-COUNCIL_HISTORY_MONTHS):
		return {}
	for record: Dictionary in chronicle:
		if int(record.get("turn",0))==order_turn+1:
			return record
	return {}

# Only resolved prior decisions, newest first; this is a read-only view of the bounded history.
# A monthly comparison is computed from the actual saved settlement journal.
# Do not fall back to current values or attribute other events to this action.
func council_focused_goal_receipt(entry:Dictionary) -> Dictionary:
	var focus:Dictionary=entry.get("review",{}).get("goal_focus",{})
	if focus.is_empty():return {}
	var current:Dictionary=_council_goal_snapshot().get(str(focus.get("name","")),{})
	return focus if current.get("target")==focus.get("target") else {}

func council_focused_goal_followup(entry:Dictionary) -> Dictionary:
	var focus:=council_focused_goal_receipt(entry)
	if focus.is_empty():return {}
	var order_turn:int=int(entry.get("turn",0))
	var record:=council_dispatch_settlement(order_turn)
	if record.is_empty():return {}
	var current:=_council_goal_snapshot()
	var end:=_read_council_goal_snapshot(record,"after",order_turn+1,current)
	var name:String=str(focus.get("name",""))
	if not end.has(name) or end[name]["target"]!=focus.get("target"):return {}
	return {"name":name,"immediate":int(focus["after"]),"monthly":int(end[name]["actual"]),"target":int(focus["target"])}

# Most recent actual proposal receipt, including refusal. Display-only evidence
# is bounded by the existing dispatch journal and never modifies relations.
func alliance_followup(peer:String="") -> Dictionary:
	for i:int in range(council_dispatches.size()-1,-1,-1):
		var entry:Dictionary=council_dispatches[i]
		var receipt:Dictionary=entry.get("review",{}).get("alliance",{})
		if not receipt.is_empty() and (peer.is_empty() or receipt["peer"]==peer):
			return {"turn":int(entry["turn"]),"receipt":receipt.duplicate(true),"relation":diplomacy.relation(side,receipt["peer"])}
	return {}

func previous_office_dispatches(role: String) -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	for i in range(council_dispatches.size()-1,-1,-1):
		var row := council_dispatches[i]
		if int(row["turn"])<turn and row.get("review",{}).get("role","")==role:
			records.append(row.duplicate(true))
	return records

func previous_office_dispatch(role: String) -> Dictionary:
	var records := previous_office_dispatches(role)
	return {} if records.is_empty() else records[0]

func last_council_dispatches() -> Array[Dictionary]:
	return council_dispatches.filter(func(row): return row["turn"]==turn-1)

# The report is optional display data. A legacy or invalid report cannot affect the campaign.
func restore_council_dispatches(raw: Variant) -> void:
	council_dispatches.clear()
	if not raw is Array:
		return
	for row in raw:
		if not row is Dictionary or not row.get("title") is String or not row.get("result") is String or not row.get("delta") is Dictionary:
			continue
		var stamp = row.get("turn")
		if not (stamp is int or stamp is float) or not is_finite(float(stamp)) or stamp!=floorf(float(stamp)) or stamp<maxi(1,turn-COUNCIL_HISTORY_MONTHS) or stamp>turn:
			continue
		if row["title"].is_empty() or row["title"].length()>180 or row["result"].length()>180:
			continue
		var delta := {}
		for key: String in COUNCIL_RESOURCE_KEYS:
			var value = row["delta"].get(key,0)
			if (value is int or value is float) and is_finite(float(value)) and absf(float(value))<=1000000000 and float(value)==floorf(float(value)) and value!=0:
				delta[key] = int(value)
		council_dispatches.append({"turn":int(stamp),"title":row["title"].replace("\n"," ").replace("\r"," "),"result":row["result"].replace("\n"," ").replace("\r"," "),"delta":delta})
		var clean := _council_dispatch_review(row.get("review"))
		var civil: Dictionary = clean.get("advice",{})
		if civil.get("kind","")=="investment" and int(stamp)==turn:
			for key: String in ["actual","retained","outcome"]:
				civil.erase(key)
		if civil.get("kind","")=="policy":
			if int(stamp)==turn:
				civil.erase("actual")
				civil.erase("outcome")
			else:
				var settlement := council_dispatch_settlement(int(stamp))
				var monthly: Variant = settlement.get("economic_policy",{})
				var measured := _policy_effect_record(monthly.get("direct",{})) if monthly is Dictionary else {}
				if measured.is_empty() or monthly.get("policy")!=clean.get("economic_policy",{}).get("to") or not civil.has("actual") or civil["actual"]!=maxi(0,int(measured.get(civil["metric"],0))):
					civil.erase("actual")
					civil.erase("outcome")
		if not clean.is_empty():
			council_dispatches.back()["review"] = clean

func owned_count() -> int:
	var count := 0
	for port in ports:
		if port["owner"] == side:
			count += 1
	return count

func capture_port(fleet_id: int, destination: int) -> bool:
	if battle_active or side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	if not combat.capture(fleet_id, destination, side, turn, ports, naval, diplomacy, economy):
		return false
	government.reconcile_civil_access(self)
	economy.finish_project(self)
	outcome = victory.evaluate(self)
	return true

func begin_battle(attacker_id: int, defender_id: int, obstacles: Array = []) -> bool:
	if battle_active or side.is_empty() or outcome.get("win", false) or outcome.get("defeat", false):
		return false
	if not combat.battle_blocker(attacker_id,defender_id,side,turn,naval,diplomacy,economy).is_empty():
		return false
	var a: Dictionary = naval.find_fleet(attacker_id)
	var b: Dictionary = naval.find_fleet(defender_id)
	if not tactical.setup(a, b, naval.ships, obstacles) or not economy.consume("oil", 2):
		return false
	battle_active = true
	battle_attacker = attacker_id
	battle_defender = defender_id
	repair_used = false
	a["used"] = turn
	a["supply"] -= 10
	naval.crew_activity(a, 20, 5)
	naval.crew_activity(b, 20, 5)
	b["supply"] = maxi(0, int(b["supply"]) - 5)
	return true

func emergency_repair_amount(key: String) -> int:
	if not battle_active or repair_used or tactical.active_side!=side or int(economy.resources["parts"])<2:
		return 0
	var unit: Dictionary = tactical.units.get(key,{})
	if unit.get("side","")!=side or int(unit.get("hp",0))<=0:
		return 0
	return clampi(int(unit["max_hp"])-int(unit["hp"]),0,20)

func emergency_repair(key: String) -> bool:
	var amount := emergency_repair_amount(key)
	if amount<=0 or not economy.consume("parts",2):
		return false
	tactical.units[key]["hp"] += amount
	repair_used = true
	return true

func finish_battle(retreat: bool = false) -> bool:
	if not battle_active or (not retreat and tactical.winner().is_empty()):
		return false
	var sunk:Array[String]=[]
	for key in tactical.units:
		if int(naval.ships[key]["hp"])>0 and int(tactical.units[key]["hp"])<=0:sunk.append(str(key))
		naval.ships[key]["hp"] = tactical.units[key]["hp"]
	var report:Dictionary={"turn": turn, "action": "tactical", "attacker": battle_attacker, "defender": battle_defender, "winner": tactical.sides[1] if retreat else tactical.winner(), "retreat": retreat}
	if not sunk.is_empty():report["sunk"]=sunk
	combat.reports.append(report)
	battle_active = false
	outcome = victory.evaluate(self)
	return true

func monthly_snapshot() -> Dictionary:
	return {"gold":economy.gold,"steel":int(economy.resources["steel"]),"food":int(economy.resources["food"]),"oil":int(economy.resources["oil"]),"parts":int(economy.resources["parts"]),"ports":owned_count(),"ships":naval.lengths(side).size()}
