extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Hull=preload("res://scripts/naval/hull_identity.gd")
const Recovery=preload("res://scripts/core/recovery_review.gd")
const Scene=preload("res://scenes/main.tscn")
var checks:=0
var failed:=0
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, msg: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)
func _run() -> void:
	var g:=Game.new()
	var saver:=Save.new()
	g.start("uk",0,["uk","de","us","jp"])
	var home:int=g.goal["home"]
	var own:Dictionary={}
	var foe:Dictionary={}
	for fleet: Dictionary in g.naval.fleets:
		if fleet["side"]=="uk" and own.is_empty():
			own=fleet
		if fleet["side"]=="de" and foe.is_empty():
			foe=fleet
	var design: String = ""
	for key: String in g.naval.ships:
		var info:=Hull.spec(key)
		var date: Array = Hull.ROSTER.data["ship_dates"].get(key,[1939,9999])
		if info["side"]=="uk" and int(g.ports[home]["industry"])>=int(info["req"]) and date[0]<=1939 and date[1]>=1939:
			design=key
			break
	var id: String = g.naval.repeat_identity(design)
	var gold:int=g.economy.gold
	check(not id.is_empty() and g.naval.order_repeat(id,g.side,home,1939,1,g.ports,g.economy),"Numbered vessel queued at valid port")
	check(g.economy.gold==gold-g.naval.construction_cost(design)["cash"] and not g.naval.order_repeat(id,g.side,home,1939,1,g.ports,g.economy),"Exact cost and no repeated pending order")
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.naval.construction[0]["key"]==id,"Pending hull survives save")
	g.naval.finish_orders(99,g.ports)
	check(g.naval.ships.has(id) and g.naval.ships.has(design) and g.naval.repeat_identity(design).ends_with("|2"),"Commissioned hull distinct from real original")
	check(saver.restore(restored,saver.snapshot(g)) and restored.naval.ships.has(id),"Commissioned hull survives save")
	check(g.tactical.setup(own,foe,g.naval.ships),"Battle fixture")
	g.battle_active=true
	var ship:=str(own["ships"][0])
	var original:=int(g.tactical.units[ship]["hp"])
	g.tactical.units[ship]["hp"]-=30
	g.economy.resources["parts"]=5
	check(g.emergency_repair_amount(ship)==20 and g.emergency_repair(ship),"Damaged friendly unit can spend one support")
	check(g.tactical.units[ship]["hp"]==original-10 and g.economy.resources["parts"]==3 and not g.emergency_repair(ship),"Support capped and not repeatable")
	g.battle_active=false
	var fleet_id:=int(own["id"])
	check(Recovery.routes(g,fleet_id).is_empty(),"Does not show recovery while home held")
	g.ports[home]["owner"]="de"
	var adjacent: Array=g.ai.adjacent_ports(home)
	own["port"]=adjacent[0]
	var shot:=saver.snapshot(g)
	var routes:=Recovery.routes(g,fleet_id)
	check(routes.any(func(row): return row["first"]==home) and shot==saver.snapshot(g),"Home route uses board without spending")
	g.ports[home]["owner"]="uk"
	var person:=""
	for row:Dictionary in Hull.ROSTER.data["people"]:
		if not g.government.person_entry(row["en"],g.side,1939).is_empty():
			person=row["en"]
			break
	var slot:="port:%d:administrator" % home
	check(g.government.post_field(g,slot,person) and g.government.begin_education(g,person),"Career starts via regular posting and education")
	for i in range(2):
		g.government.record_admin_month(g)
		g.turn+=1
		g.government.finish_personnel_turn(g)
	check(g.government.service_months(g,person)==2 and g.government.confirm_career(g,g.government.career_offer(g,person,"medal")) and g.government.confirm_career(g,g.government.career_offer(g,person,"civil")),"Actual service and graduation gates honored")
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.government.service_months(restored,person)==2,"Career survives reload")
	g.diplomacy.change(g.side,"us","ally")
	g.economy.gold=500
	var offer:Dictionary=g.government.incoming_offer(g)
	check(offer.get("partner")=="us" and g.government.answer_incoming(g,offer,false) and g.economy.gold==500,"Counterpart trade offer declines without charge")
	check(saver.restore(restored,saver.snapshot(g)) and restored.government.incoming_offer(restored).is_empty(),"Declined offer stays resolved")
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	root.size=Vector2i(360,740)
	check(saver.restore(ui.campaign,saver.snapshot(g)),"Saved game loads in actual scene")
	ui._show_game()
	ui._refresh_campaign()
	ui._open_tab(0)
	ui._select_value(ui.fleet_choice,fleet_id)
	ui._fleet_details()
	ui._open_recovery_review()
	await process_frame
	check(ui.get_children().any(func(node):return node is AcceptDialog and node.title.contains("경로와 재편")),"360px opens recovery review on actual fleet screen")
	print("RESTORED_CONVERSION_CHECKS ",checks," failures ",failed)
	quit(1 if failed else 0)
