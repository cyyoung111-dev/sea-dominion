extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Yard=preload("res://scripts/core/yard_readiness.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Scene=preload("res://scenes/main.tscn")
var n:=0
var failures:=0
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool,msg: String) -> void:
	n+=1
	if not ok:
		failures+=1
		push_error(msg)
func _run() -> void:
	var saver:=Save.new()
	var all: Array=Game.GOALS.data.keys()
	var report := {}
	for side: String in all:
		var g:=Game.new()
		check(g.start(side,0,all),"1939 start "+side)
		Historic.apply_resources(g)
		var before:=saver.snapshot(g)
		var start_cash:int=g.economy.gold
		var start_oil:int=g.economy.resources["oil"]
		var first:=Budget.forecast(g)
		check(before==saver.snapshot(g),"Read-only preview "+side)
		check(g.advance() and int(g.economy.last_income)==int(first["income"]) and int(g.economy.last_upkeep)==int(first["upkeep"]),"Settlement forecast "+side)
		report[side]=[start_cash,start_oil,first["cash_delta"],first["delta"]["oil"]]
	print("MUSE_1939_BASELINE ",JSON.stringify(report))
	for dataset in [["nz","오클랜드",3,4,"nzMonowai"],["tr","이스탄불",5,0,"trKocatepe"]]:
		var g:=Game.new()
		g.start(dataset[0],0,all)
		var yard: int=g.ports.find_custom(func(p):return p["name"]==dataset[1])
		var snap:=saver.snapshot(g)
		var raw := Yard.catalog(g,yard,true)
		check(raw.filter(func(x):return x["state"]=="ready" and x["held"]).size()==dataset[2],"1939 repeat designs are available "+str(dataset[0]))
		check(raw.filter(func(x):return x["state"]=="future").size()==dataset[3],"Historical date locks remain "+str(dataset[0]))
		check(saver.snapshot(g)==snap and not Yard.earliest(raw).is_empty(),"Review is read-only and identifies attainable delivery "+str(dataset[0]))
		check(Yard.catalog(g,yard,false).filter(func(x):return x["state"]=="ready" and x["held"]).is_empty(),"Trial mode cannot accidentally add repeat orders "+str(dataset[0]))
		var base:=str(dataset[4])
		var copy: String=g.naval.repeat_identity(base)
		check(g.naval.order_repeat(copy,g.side,yard,1939,g.turn,g.ports,g.economy),"Existing order accepts shown design "+str(dataset[0]))
		check(Yard.catalog(g,yard,true).any(func(x):return x["design"]==base and x["state"]=="queued" and x["queue"]>1),"Ordered ship shows actual queue date "+str(dataset[0]))
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	root.size=Vector2i(360,740)
	ui._show_setup()
	# Deliberately switch country, then year. Selecting a date alone should not swap nations.
	ui._theater_card("south")
	ui._country_card("pt")
	ui._date_card(1)
	check(ui.chosen_side=="pt" and ui.chosen_year==1,"Selecting date keeps the chosen nation")
	ui._open_setup_section("brief")
	await process_frame
	var setup_forecast = ui.brief_body.find_child("OpeningCashForecast",true,false)
	check(setup_forecast!=null and setup_forecast.text.contains("첫 월말 예상"),"Opening financial estimate displayed in briefing")
	ui._open_setup_section("map")
	await process_frame
	var home:int=Game.WORLD.data["homes"]["pt"]
	check(ui.setup_map_home_key=="pt:1940" and ui.map_view.selected_port==home,"Selected nation is centered at its own home")
	var map_size: Vector2=ui.map_view.size
	for corner in [Vector2(0,0),Vector2(map_size.x-1,map_size.y-1)]:
		var layout: Dictionary=ui.map_view._selected_label_layout(corner,map_size.x+30)
		check(Rect2(Vector2.ZERO,map_size).encloses(layout["rect"]),"Long selected label remains contained at a chart corner")
	var map = ui.map_view
	var edge: Vector2 = map._compass_bounds().get_center()
	var corner_label: Dictionary = map._selected_label_layout(edge,115)
	check(not map._compass_bounds().intersects(corner_label["rect"]),"selected label does not land over the compass")
	var taken: Array[Rect2] = [Rect2(Vector2(32,23),Vector2(84,22))]
	var alternative: Dictionary = map._context_label_layout(Vector2(55,40),51,taken)
	check(not alternative.is_empty() and not taken[0].grow(2).intersects(alternative["rect"]),"a context label searches for a nearby free position")
	var blocked: Array[Rect2] = [Rect2(Vector2.ZERO,map.size)]
	check(map._context_label_layout(Vector2(55,40),51,blocked).is_empty(),"a crowded context label is omitted rather than overlaid")
	map.reset_view()
	var plain: Array[Rect2] = [map._compass_bounds()]
	var chart_context: Array[Dictionary] = map._chart_context_labels(plain)
	check(not chart_context.is_empty(),"ocean names are still visible when there is room")
	for label: Dictionary in chart_context:
		check(Rect2(Vector2.ZERO,map.size).encloses(label["rect"]) and not plain.any(func(rect: Rect2): return rect.intersects(label["rect"])),"ocean name is readable in the viewport and does not overlap another label")
		plain.append(label["rect"])
	ui.campaign=Game.new()
	ui.campaign.start("uk",0,["uk","de","us","jp"])
	ui._show_game()
	ui._refresh_campaign()
	var snap:=saver.snapshot(ui.campaign)
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var panel = ui.advisor_details.find_child("RegularCouncilComparison",true,false)
	check(ui.advisor_dialog.visible and ui.advisor_priority_button.visible and panel!=null,"Priority comparison reachable in ordinary campaign at 360px")
	if panel!=null:
		var operations=panel.find_child("Compare_operations",true,false)
		check(is_instance_valid(operations) and operations.is_visible_in_tree(),"Actual movement proposal can be opened")
		if is_instance_valid(operations):
			operations.pressed.emit()
			await process_frame
			check(ui.advisor_terms.get("role")=="operations" and ui.advisor_scene_step==0,"Comparison opens existing debate flow instead of execution")
	check(snap==saver.snapshot(ui.campaign),"Comparison and review do not alter resources or saves")
	ui._close_council()
	ui._open_tab(0)
	var home_id:int=ui.campaign.goal["home"]
	ui._select_value(ui.build_port,home_id)
	ui._build_choices()
	check(ui.yard_note.visible and ui.yard_note.text.contains("재건조") and ui.yard_status_button.visible,"Mobile yard shows category totals")
	ui.yard_status_button.pressed.emit()
	await process_frame
	check(ui.yard_status_panel.visible and ui.yard_status_panel.get_child_count()>0,"Mobile yard details are expandable")
	check(snap==saver.snapshot(ui.campaign),"Mobile yard expansions do not order or charge")
	print("MUSE_COUNCIL_CHECKS ",n," failures ",failures)
	quit(1 if failures else 0)
