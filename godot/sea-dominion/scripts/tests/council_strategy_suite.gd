extends SceneTree
const Game = preload("res://scripts/core/campaign_state.gd")
const Council = preload("res://scripts/core/council_strategy.gd")
const Leader = preload("res://scripts/ui/national_representative.gd")
const People = preload("res://data/naval_roster.json")
var total := 0
var fails := 0

func check(condition:bool, name:String) -> void:
	total+=1
	if not condition:
		fails+=1
		push_error(name)

func _initialize() -> void:
	var game := Game.new()
	check(game.start("jp",2,["jp","us","uk","cn","nl"]),"Japan scenario loads")
	var before: Array = game.naval.fleets.filter(func(f):return f["side"]=="jp")
	check(before.size()==3 and game.naval.lengths("jp").size()==8,"production baseline stays 3 groups / 8 hulls")
	check(game.naval.add_trial_detachments(game.side,game.year,game.ports)==2,"two additional owned station groups")
	var after: Array = game.naval.fleets.filter(func(f):return f["side"]=="jp")
	check(after.size()==5 and game.naval.lengths("jp").size()==12,"trial grouping 5 / 12")
	var unique: Dictionary = {}
	for fleet: Dictionary in after:
		check(game.ports[fleet["port"]]["owner"]=="jp","station owned")
		for ship: String in fleet["ships"]:
			check(not unique.has(ship),"no duplicate hull "+ship)
			unique[ship]=true
	var people: Array = People.data["people"].filter(func(p):
		return p["side"]=="jp" and not game.government.person_entry(p["en"],"jp",1941).is_empty())
	var p1: String = people[0]["en"]
	var p2: String = people[1]["en"]
	var p3: String = people[2]["en"]
	var c := Council.new()
	check(c.remaining()==5,"base command points")
	var fleet: int = int(after[0]["id"])
	var seating: String = "fleet:%d:admiral" % fleet
	check(c.post(game,seating,p1) and c.remaining()==5,"free appointment")
	check(not c.post(game,seating,p2) and not c.post(game,"logistics",p1),"same-turn locks and no duplicate assignments")
	check(c.post(game,"fleet:%d:deputy" % fleet,p2) and c.post(game,"logistics",p3),"different seats available in same month")
	check(c.compatibility(game,fleet).contains("형"),"compatibility comes from active pairing")
	check(c.reward(game,p1,false,1) and c.loyalty[p1]==54,"observed merit permits medal and loyalty change")
	check(not c.reward(game,p2,false,1),"one reward per turn")
	var moves: Array = []
	for f: Dictionary in after:
		for port: int in game.ai.adjacent_ports(f["port"]):
			if game.ports[port]["owner"]=="jp":
				moves.append({"fleet":f["id"],"origin":f["port"],"port":port})
				break
		if moves.size()==2:
			break
	var oil: int = game.economy.resources["oil"]
	var invalid := moves.duplicate(true)
	invalid[1]["port"]=-1
	check(not c.coordinated_move(game,invalid,1) and game.economy.resources["oil"]==oil and c.remaining()==5,"invalid pair never spends or moves first fleet")
	check(c.coordinated_move(game,moves,1) and c.remaining()==3 and game.economy.resources["oil"]==oil-4 and game.turn==1,"confirmed pair moves both and costs exactly two CP")
	check(not c.coordinated_move(game,moves,1) and c.remaining()==3,"cannot dispatch duplicate")
	for m: Dictionary in moves:
		check(game.naval.find_fleet(m["fleet"])["port"]==m["port"],"target fleet exactly moved")
	var home: Dictionary = game.ports[game.goal["home"]]
	home["port"]=5
	game.turn=2
	c.retain(game)
	check(c.remaining()==7,"upgraded home increases cap")
	check(not c.reward(game,p1,false,1),"same merit not repeated across turns")
	check(c.reward(game,p1,true,2) and c.loyalty[p1]==61,"promotion raises rank and separate loyalty")
	check(c.candor(p1).contains("경고") and c.candor(p2).is_empty(),"earned loyalty changes advisory candor, not command cost")
	game.turn=3
	c.offer_directive(game)
	check(c.directive.is_empty(),"no routine order between quarterly report boundaries")
	game.turn=4
	c.retain(game)
	c.offer_directive(game)
	check(not c.directive.is_empty(),"contextual government directive on cadence")
	check(c.answer("extend") and not c.answer("accept") and c.directive["deadline"]==8,"one response and defined extension")
	var jp := Leader.leadership("jp",194112)
	check(jp["head"][1]=="히로히토" and jp["cabinet"][1]=="도조 히데키","correct Japanese dual role")
	check(Leader.leadership("jp",194410)["cabinet"][1]=="고이소 구니아키","dated cabinet change")
	check(Leader.leadership("uk",193909)["cabinet"][1]=="네빌 체임벌린","UK starting cabinet")
	check(Leader.leadership("us",194112)["cabinet"].is_empty(),"US no invented dual role")
	check(c.quality(game,"finance","Okinori Kaya")>0 and c.quality(game,"admiral","Okinori Kaya")==0,"verified specialist eligibility is limited by office")
	_review_suite(game)
	_tradeoff_suite()
	_hearing_suite()
	_guest_suite()
	print("COUNCIL_STRATEGY_CHECKS ",total," failures ",fails)
	quit(1 if fails else 0)

func _review_suite(game) -> void:
	var cp := Council.new()
	game.turn = 1
	var policy1: Dictionary = cp.board_policy(game)
	check(policy1["officer"]=="도조 히데키" and policy1["threshold"]==34, "named wartime policy")
	game.turn = 30
	check(cp.board_policy(game)["threshold"]==37, "same leader increases threshold in later phase")
	game.turn = 36
	check(cp.board_policy(game)["officer"]=="고이소 구니아키" and cp.board_policy(game)["threshold"]==32, "same war phase, different cabinet standard")
	game.turn = 2
	cp.seed_review(game)
	cp.confidence = 34
	check(not cp.evaluate_review(game) and cp.warning_turn==2 and not game.outcome["defeat"], "first low rating warns")
	check(not cp.evaluate_review(game) and cp.warning_turn==2, "duplicate review cannot dismiss")
	game.turn = 3
	cp.confidence = 35
	check(not cp.evaluate_review(game) and cp.warning_turn==0, "recovery clears warning")
	game.turn = 4
	cp.confidence = 34
	check(not cp.evaluate_review(game) and cp.warning_turn==4, "renewed decline requires fresh warning")
	game.turn = 5
	check(cp.evaluate_review(game) and game.outcome["defeat"] and game.outcome["failure_reason"].contains("보직 해임"), "second low evaluation fails mission")
	check(not game.advance(), "failed mission cannot advance")
	game.outcome = game.victory.evaluate(game)
	game.turn = 2
	var improving := Council.new()
	improving.confidence = 20
	improving.seed_review(game)
	check(not improving.evaluate_review(game) and improving.warning_confidence==20,"warning records actual review confidence")
	game.turn=3
	improving.confidence=25
	check(not improving.evaluate_review(game) and improving.warning_turn==3 and improving.warning_confidence==25 and improving.review_reason.contains("실제 회복"),"measured progress below threshold earns a further review")
	game.turn=4
	improving.confidence=25
	check(improving.evaluate_review(game) and game.outcome["defeat"],"no further progress still dismisses")

	game.outcome = game.victory.evaluate(game)
	game.turn=32
	var shift := Council.new()
	shift.seed_review(game)
	shift.confidence=20
	check(not shift.evaluate_review(game) and shift.warning_authority=="도조 히데키", "outgoing leader warns")
	game.turn+=1
	check(not shift.evaluate_review(game) and shift.warning_authority=="고이소 구니아키", "incoming leader recalibrates warning")
	game.turn=2
	var staffed: Array = game.naval.fleets.filter(func(f): return f["side"]=="jp")
	for launch: Dictionary in staffed.slice(0,2):
		for role: String in ["admiral","deputy"]:
			var seat: String = "fleet:%d:%s" % [launch["id"],role]
			for person: Dictionary in People.data["people"]:
				if cp.post(game,seat,person["en"]):
					break
	for seat: String in ["shipyard","finance","diplomacy","intelligence","operations","logistics","administration"]:
		for person: Dictionary in People.data["people"] + cp.people_for(game):
			if cp.quality(game,seat,person["en"]) >= 75 and cp.post(game,seat,person["en"]):
				break
	game.ports[game.goal["home"]]["port"]=5
	cp.confidence=75
	cp.retain(game)
	check(cp.capacity==10 and cp.remaining()==10,"ten points attainable via home facilities, fitting staff, fleet officers and confidence")
	game.turn=3
	cp.confidence=74
	cp.retain(game)
	check(cp.capacity==9,"confidence gate removes its own single point")
	var ignored := Council.new()
	ignored.seed_review(game)
	ignored.directive={"kind":"fortify","deadline":3,"before":int(game.ports[game.goal["home"]].get("fort",0)),"response":""}
	ignored.evaluate_review(game)
	check(ignored.confidence==44 and ignored.review_reason.contains("미이행"),"unanswered unmet directive cannot avoid review")
	var recovered := Council.new()
	recovered.seed_review(game)
	recovered.confidence=34
	recovered.evaluate_review(game)
	game.turn+=1
	var base: Dictionary = game.ports[game.goal["home"]]
	base["fort"]=int(base.get("fort",0))+1
	check(not recovered.evaluate_review(game) and recovered.warning_turn==0 and recovered.confidence==39 and recovered.review_reason.contains("방비 강화"),"fortification can actually recover a warned commission")
	var fresh := Game.new()
	check(fresh.start("jp",2,["jp","us","uk","cn","nl"]) and not fresh.outcome.has("failure_reason"),"fresh regular run has no dismissal state")

func _tradeoff_suite() -> void:
	var g := Game.new()
	check(g.start("us",2,["us","jp","uk","au","nl"]),"US tradeoff fixture loads")
	g.turn=4
	var chief := Council.new()
	chief.seed_review(g)
	chief.offer_directive(g)
	check(chief.directive["kind"]=="fortify" and chief.directive["alternate"]=="ready","US can choose fixed investment or extra home fleet")
	var home: int = int(g.goal["home"])
	var gold: int = g.economy.gold
	check(g.government.invest(g,home,"defense") and gold-g.economy.gold==60,"fixing base trades cash for defense")
	g.turn=5
	chief.evaluate_review(g)
	check(chief.confidence==50,"active order does not also grant generic fortification trust")
	g.turn=7
	chief.evaluate_review(g)
	check(chief.confidence==55 and chief.resolved_approaches.has("fortify"),"timely fulfillment credits only once")
	g.turn=7
	chief.offer_directive(g)
	check(chief.directive.get("kind","")!="fortify","no repetitive credit on the same approach")
	var fleetgame := Game.new()
	fleetgame.start("us",2,["us","jp","uk","au","nl"])
	var c := Council.new()
	fleetgame.turn=4
	c.seed_review(fleetgame)
	c.offer_directive(fleetgame)
	check(c.answer("alternative") and c.directive["kind"]=="ready" and not c.order_is_met(fleetgame),"selecting a fleet plan alone has no score")
	var gid: int = int(fleetgame.goal["home"])
	var fn: int = -1
	for f: Dictionary in fleetgame.naval.fleets:
		if f["side"]=="us" and int(f["port"])!=gid and gid in fleetgame.ai.adjacent_ports(int(f["port"])):
			fn=int(f["id"])
			break
	var oil: int = fleetgame.economy.resources["oil"]
	var cash: int = fleetgame.economy.gold
	check(fn>=0 and fleetgame.naval.move(fn,gid,"us",4,fleetgame.ports,fleetgame.diplomacy,fleetgame.economy),"actual positioning can meet alternative")
	check(c.order_is_met(fleetgame) and fleetgame.economy.resources["oil"]==oil-2 and fleetgame.economy.gold==cash,"fleets instead of cash, no magical payout")
	fleetgame.turn=7
	c.evaluate_review(fleetgame)
	check(c.confidence==55 and c.resolved_approaches.has("ready"),"alternative scores equally when actually met")
	var jp := Game.new()
	jp.start("jp",2,["jp","us","uk","cn","nl"])
	jp.turn=1
	jp.economy.resources["oil"]=42
	var j := Council.new()
	j.seed_review(jp)
	j.offer_directive(jp)
	check(j.directive["kind"]=="fuel" and j.directive["alternate"]=="fortify","fuel-poor Japan has a different strategic choice")
	check(j.answer("extend") and j.directive["deadline"]==5,"extension costs part of award instead of being a free default")
	var floor_amount:int=j.directive["oil_floor"]
	jp.trade.policy="liquidity"
	check(not j.order_is_met(jp),"policy setting alone cannot fulfill a fuel directive")
	jp.trade.cash_reserve=int(j.directive["cash_floor"])
	jp.economy.resources["oil"]=floor_amount-1
	check(not j.order_is_met(jp),"cash cannot substitute for actual fuel")
	jp.economy.resources["oil"]=floor_amount
	check(j.order_is_met(jp),"actual oil threshold is checked")
	jp.turn=5
	j.evaluate_review(jp)
	check(j.confidence==53 and j.resolved_approaches.has("fuel"),"deferred fulfillment credits three")

func _hearing_suite() -> void:
	var g := Game.new()
	g.start("us",2,["us","jp","uk","au","nl"])
	var council := Council.new()
	council.seed_review(g)
	council.offer_directive(g)
	var estimate := {"cash_due":g.economy.gold+30,"resources":{"oil":g.economy.resources["oil"]}}
	var options := council.hearing_options(g,estimate)
	check(options.size()==3,"physical alternative, extension and milestone-backed extension are distinct options")
	if options.size()!=3:
		return
	var initial: Dictionary = g.monthly_snapshot().duplicate(true)
	var requested := options[0]
	check(requested["approved"] and requested["kind"]=="ready","US power policy considers real redeployment")
	var tampered := requested.duplicate(true)
	tampered["deadline"]=18
	check(council.lodge_hearing(g,estimate,tampered).is_empty(),"modified or stale request cannot apply")
	check(council.lodge_hearing(g,estimate,requested).get("approved",false),"records approved grounds once")
	check(council.directive["kind"]=="ready" and council.directive["deadline"]==4 and g.monthly_snapshot()==initial and council.confidence==50,"appeal changes order, not spending, position or confidence")
	check(council.hearing_options(g,estimate).is_empty() and council.lodge_hearing(g,estimate,requested).is_empty(),"same order cannot be appealed twice")
	g.turn=4
	council.offer_directive(g)
	check(council.last_directive_outcome.get("hearing","").contains("대안") and not council.last_directive_outcome.get("met",true) and council.confidence==44,"next superior report scores actual execution not the argument")
	var same_game := Game.new()
	same_game.start("us",2,["us","jp","uk","au","nl"])
	var refusal := Council.new()
	refusal.offer_directive(same_game)
	var plain := refusal.hearing_options(same_game,estimate)[1]
	check(not plain["approved"] and not refusal.lodge_hearing(same_game,estimate,plain).get("approved",true),"extension without actual forecast constraint is refused")
	check(refusal.directive["kind"]=="fortify" and refusal.directive["deadline"]==4 and refusal.confidence==50,"refusal leaves the original conditions in force")
	var relief := Council.new()
	relief.offer_directive(same_game)
	same_game.economy.gold=30
	var bridge: Dictionary = {"cash_due":160,"resources":{"oil":80}}
	var timed := relief.hearing_options(same_game,bridge)[1]
	check(timed["approved"] and relief.lodge_hearing(same_game,bridge,timed).get("approved",false),"projected cash actually clears the shortfall")
	check(relief.directive["deadline"]==5 and relief.directive["response"]=="extend" and relief.confidence==50,"valid case gets another month and existing reduced award")

	var written := Council.new()
	var treasury := Game.new()
	treasury.start("us",2,["us","jp","uk","au","nl"])
	written.offer_directive(treasury)
	var active := written.hearing_options(treasury,estimate)
	var extension: Dictionary = active[1]
	var conditional: Dictionary = active[2]
	var current_cash: int = treasury.economy.gold
	check(extension["id"]=="extend" and not extension["approved"] and conditional["id"]=="conditional" and conditional["approved"],"a documented cash commitment can earn time when an unconditional extension is rejected")
	var tampered_clause := conditional.duplicate(true)
	tampered_clause["checkpoint_cash"] = 1
	check(written.lodge_hearing(treasury,estimate,tampered_clause).is_empty(),"edited condition cannot be presented to HQ")
	check(written.lodge_hearing(treasury,estimate,conditional)["approved"] and written.confidence==50 and treasury.economy.gold==current_cash and written.remaining()==5,"conditional review has no immediate money, trust or command-point effects")
	check(written.directive["kind"]=="fortify" and written.directive["deadline"]==5 and written.conditional_report_line().contains("중간 보고"),"same objective with an enforceable original-deadline checkpoint")
	var threshold: int = conditional["checkpoint_cash"]
	treasury.turn=4
	treasury.economy.gold=threshold
	written.offer_directive(treasury)
	check(written.directive["conditional_report"]["state"]=="kept" and written.confidence==50,"first settlement checks actual money; no early reward")
	treasury.ports[treasury.goal["home"]]["fort"] = int(written.directive["before"])+1
	treasury.turn=5
	written.offer_directive(treasury)
	check(written.last_directive_outcome["met"] and written.last_directive_outcome["trust"]==4 and written.last_directive_outcome["conditional_report"].contains("통과"),"kept promise and final result earn four trust")
	var broken := Council.new()
	treasury.start("us",2,["us","jp","uk","au","nl"])
	broken.offer_directive(treasury)
	var promising: Dictionary = broken.hearing_options(treasury,estimate)[2]
	check(broken.lodge_hearing(treasury,estimate,promising)["approved"],"independent second test conditional accepted")
	treasury.economy.gold = int(promising["checkpoint_cash"])-1
	treasury.turn = 4
	broken.offer_directive(treasury)
	treasury.economy.gold += 999
	broken.offer_directive(treasury)
	check(broken.directive["conditional_report"]["state"]=="missed" and broken.confidence==50,"missed intermediate report cannot be rewritten or penalize twice")
	treasury.ports[treasury.goal["home"]]["fort"] = int(broken.directive["before"])+1
	treasury.turn=5
	broken.offer_directive(treasury)
	check(not broken.last_directive_outcome["met"] and broken.last_directive_outcome["trust"]==-6,"final fort alone cannot erase the failed interim promise")

func _guest_suite() -> void:
	var game := Game.new()
	check(game.start("us",2,["us","jp","uk"]),"US 1941 start for guest appointments")
	var c := Council.new()
	var resource_snapshot: Dictionary = game.economy.resources.duplicate()
	check(c.quality(game,"finance","Daniel W. Bell")>0 and c.quality(game,"operations","Daniel W. Bell")==0,"new reserve finance officer is a real eligible appointment")
	check(c.quality(game,"shipyard","Alexander H. Van Keuren")>0,"new dockyard officer available in 1941")
	check(c.quality(game,"submarine","John Wilkes")>0 and c.quality(game,"submarine","James Fife Jr.")>0,"distinct new submarine candidates eligible")
	check(c.quality(game,"aviation","Arthur W. Radford")>0 and c.quality(game,"aviation","John S. McCain Sr.")>0,"aviation profile supports two dated appointments")
	check(c.quality(game,"submarine","Takeo Takagi")==0 and c.quality(game,"submarine","Charles Lockwood")==0,"exclude wrong side and date")
	check(c.post(game,"aviation","Arthur W. Radford") and c.post(game,"submarine","James Fife Jr."),"appointments stored as agenda advisory roles")
	check(game.government.appointments.is_empty() and c.remaining()==5 and game.economy.resources==resource_snapshot,"guests spend no points and do not occupy standing roles")
	check(not c.can_post(game,"operations","Arthur W. Radford") and not c.can_post(game,"submarine","John Wilkes"),"same person and same-turn seat lock")
	check(c.guest_opinions(game,"finance",{}).is_empty() and c.guest_opinions(game,"diplomacy",{}).is_empty(),"civil agendas exclude guests")
	var fleet: Dictionary = {}
	for f: Dictionary in game.naval.fleets:
		if f["side"]=="us":
			fleet=f
			break
	var id: int = int(fleet["id"])
	var designs: Dictionary = preload("res://data/naval_roster.json").data["ships"]
	var cv := ""
	var sub := ""
	for key: String in designs:
		if designs[key]["side"]!="us":
			continue
		if designs[key]["abbr"]=="CV":
			cv=key
		if designs[key]["abbr"]=="SS":
			sub=key
	check(not cv.is_empty() and not sub.is_empty(),"has exact named ship categories")
	fleet["ships"]=[cv]
	game.naval.ships[cv]={"hp":100}
	var proposal := {"fleet":id,"supply":25}
	var votes := c.guest_opinions(game,"operations",proposal)
	check(votes.size()==1 and votes[0]["person"]=="Arthur W. Radford" and votes[0]["stance"]=="반대","aviation guest only on relevant, low stock fleet")
	fleet["ships"]=[sub]
	game.naval.ships[sub]={"hp":100}
	votes = c.guest_opinions(game,"logistics",proposal)
	check(votes.size()==1 and votes[0]["person"]=="James Fife Jr.","submarine guest only on relevant logistics motion")
	votes = c.guest_opinions(game,"shipyard",{"ship":sub,"action":"repair"})
	check(votes.size()==1 and votes[0]["person"]=="James Fife Jr.","repair hearing only for affected class")
	game.naval.ships[sub]["hp"]=0
	check(c.guest_opinions(game,"operations",proposal).is_empty(),"no guest for non-operational hull")
	check(c.guest_opinions(game,"operations",{"fleet":-1}).is_empty(),"no guest for unknown fleet")
	var other := Game.new()
	check(other.start("us",4,["us","jp"]),"US 1943 start for date exclusion")
	check(c.guest_opinions(other,"shipyard",{"ship":sub}).is_empty(),"expired appointment may not speak")
	check(not c.guest_eligible(other,"submarine","James Fife Jr.") and c.guest_eligible(other,"submarine","Charles Lockwood"),"availability transitions to dated successor")
