extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Yard=preload("res://scripts/core/yard_readiness.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const WebBrief=preload("res://scripts/ui/web_campaign_brief.gd")
const Art=preload("res://scripts/ui/fleet_art.gd")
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
	await process_frame
	var panel = ui.advisor_details.find_child("RegularCouncilComparison",true,false)
	var top = ui.advisor_details.find_child("CouncilTurnPriority",true,false)
	var headquarters = ui.advisor_details.find_child("RegularCouncilHeadquartersBrief",true,false)
	check(headquarters!=null and headquarters.get_parent().get_index()==0,"Saved campaign puts the upper directive before the agenda")
	check(top!=null and top.get_parent().get_index()==1,"Regular council priority summary follows the upper directive")
	if headquarters!=null:
		check(headquarters.find_child("RegularCouncilHeadquartersProgress",true,false)!=null and headquarters.find_child("RegularCouncilHeadquartersAgenda",true,false)!=null,"360px upper directive has real progress and a direct agenda")
	var first_brief: Dictionary = ui._regular_headquarters_brief()
	check(first_brief["start"]==1 and first_brief["end"]==3,"Opening upper directive spans turns 1–3")
	ui.campaign.turn=3
	check(ui._regular_headquarters_brief()["row"]["name"]==first_brief["row"]["name"],"Ordinary brief holds its focus during the quarter")
	ui.campaign.turn=4
	var second_brief: Dictionary=ui._regular_headquarters_brief()
	check(second_brief["start"]==4 and second_brief["end"]==6 and second_brief["row"]["name"]!=first_brief["row"]["name"],"Next quarter updates focus without new save fields")
	ui.campaign.turn=1
	check(ui.advisor_dialog.visible and ui.advisor_priority_button.visible and panel!=null,"Priority comparison reachable in ordinary campaign at 360px")
	if panel!=null:
		var folded:Button=ui.advisor_details.find_child("PriorityGroupToggle_compare",true,false)
		if folded!=null and not panel.is_visible_in_tree():folded.pressed.emit();await process_frame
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
	var armistice := Game.new()
	armistice.start("fi",5,all)
	for partner: String in ["su","uk","ca","au","nz","za"]:
		check(armistice.diplomacy.relation("fi",partner)=="truce" and armistice.scenario.opening_relation(partner,"fi",1944)=="truce","Historical armistice "+partner)
	check(armistice.diplomacy.relation("fi","de")=="war" and armistice.diplomacy.relation("fi","us")!="truce","Germany still belligerent; US was not a party")
	check(ui._opening_relations(armistice,1944).contains("휴전 ·") and saver.restore(armistice,saver.snapshot(armistice)) and armistice.diplomacy.relation("fi","uk")=="truce","Armistice appears in briefing and survives restore")
	check(armistice.scenario.opening_relation("fi","uk",1944,true)=="war","Legacy relations unchanged")
	var france := Game.new()
	france.start("fr",0,all)
	check(france.diplomacy.relation("fr","pl")=="ally" and france.diplomacy.relation("au","de")=="war","1939 France–Poland and Australia–Germany match the opening date")

	var families := {"uk":["ca","au","nz"],"de":["no"],"su":["ar"]}
	for year: int in Game.YEARS:
		var month: int = france.scenario.month(year)
		for side: String in all:
			check(WebBrief.flag(side,year,month)!=null,"A naval ensign asset loads for each country/date "+side+str(year))
		var identities: Array = []
		for side: String in ["uk","au","ca","nz","za"]:
			var icon := WebBrief.identity(side,year,month)
			check(icon!=null and icon!=WebBrief.flag(side,year,month) and not WebBrief.identity_note(side).is_empty(),"National identity separate from ensign "+side+str(year))
			if icon!=null:identities.append(icon.resource_path)
		check(identities.size()==5 and identities.duplicate().all(func(x):return identities.count(x)==1),"Five visually separate national identity assets "+str(year))
		for family: String in families:
			for peer: String in families[family]:
				var common := WebBrief.flag(family,year,month)==WebBrief.flag(peer,year,month)
				check(common==(family=="uk"),"Expected flag asset identity "+family+"/"+peer+str(year))
	var battle_game = ui.campaign
	ui._show_setup()
	ui._country_card("uk")
	ui._open_setup_section("brief")
	await process_frame
	var ensign: Label = ui.brief_body.find_child("HistoricalEnsignCaption",true,false)
	check(ensign!=null and ensign.text.contains("White Ensign"),"Shared artwork explicitly identified as a naval ensign in the briefing")
	ui.campaign = battle_game
	ui._show_game()
	ui._refresh_campaign()

	await _opening_peace_groups_and_detail_art(ui,saver)
	await _warning_response_choices(ui,saver)
	await _council_quiet_and_supply(ui,saver)
	await _opening_combination(ui,saver)
	await _later_port_warning_and_report(ui,saver)
	await _regular_victory_progress(ui,saver)
	await _ordinary_counteroffer(ui,saver)
	await _defer_and_art(ui,saver)
	await _deferred_expiry_flow(ui,saver)
	await _regular_acting_debate_and_departure(ui,saver)
	await _integrated_management(ui,saver)
	await _scenario_victory_integration(ui,saver)
	await _long_council_paths(ui,saver)
	await _major_country_agendas(ui,saver)
	await _foreign_council_paths(ui,saver)
	await _civil_foreign_country_paths(ui,saver)
	await _neutral_harbor_council_paths(ui,saver)
	await _civil_followup_paths(ui,saver)
	await _oil_competition_paths(ui,saver)
	_oil_shortfall_history(ui,saver)
	_foreign_story_resource_paths(ui,saver)
	await _multi_headquarters_paths(ui,saver)
	await _same_country_agreement_outcomes(ui,saver)
	await _quarter_headquarters_paths(ui,saver)
	_dynamic_quarter_paths(saver)
	await _staff_narrative_all_campaigns(ui,saver)
	var national_policy_suite=preload("res://scripts/tests/national_policy_plan_suite.gd").new()
	await national_policy_suite.run(ui,saver)
	n+=national_policy_suite.n;failures+=national_policy_suite.failures
	var economic_strategy_suite=preload("res://scripts/tests/economic_strategy_suite.gd").new()
	await economic_strategy_suite.run(ui,saver)
	n+=economic_strategy_suite.n;failures+=economic_strategy_suite.failures
	var muse_p0p1_suite=preload("res://scripts/tests/muse_p0p1_suite.gd").new()
	await muse_p0p1_suite.run(ui,saver)
	n+=muse_p0p1_suite.n;failures+=muse_p0p1_suite.failures
	var month_suite=preload("res://scripts/tests/muse_month_review_suite.gd").new()
	await month_suite.run(ui,saver)
	n+=month_suite.n;failures+=month_suite.failures
	var international_suite=preload("res://scripts/tests/international_council_suite.gd").new()
	await international_suite.run(ui,saver)
	n+=international_suite.n;failures+=international_suite.failures
	await _staff_rollover_and_results(ui,saver)
	await _many_council_receipts(ui,saver)
	await _government_personnel_paths(ui,saver)
	await _review_opening_economy_and_dock(ui,saver)
	await _national_goal_focus_paths(ui,saver)
	await _focused_goal_receipt_paths(ui,saver)
	_steel_two_meetings(ui,saver)
	await _multiturn_economic_council(ui,saver)
	await _trade_scene_followup(ui,saver)
	await _fleet_destination_labels(ui,saver)

	await _battle_readiness_interface(ui,saver)
	await _fleet_touch_scroll(ui,saver)
	await _monthly_report_touch_scroll(ui,saver)
	await _fixed_council_jump(ui,saver)
	await _workspace_and_foreign_input(ui,saver)
	_council_adviser_evidence(ui,saver)
	_ordinary_reserve_commitment(ui,saver)
	_council_adviser_offices(ui,saver)
	_advice_limits()
	await _battle_board(ui)
	var cloud := preload("res://scripts/save/cloud_dialog.gd").new()
	check(cloud._server_save_time("2026-12-18T22:05:31.24134+00:00")=="2026-12-19 07:05:31 KST","Supabase timestamp shows KST across midnight")
	check(cloud._server_save_time("2026-12-19 07:05:31+09:00")=="2026-12-19 07:05:31 KST","Positive offset converted as server time")
	check(cloud._server_save_time("2026-12-18T17:05:31-05:00")=="2026-12-19 07:05:31 KST","Negative offset converted as server time")
	check(cloud._server_save_time("2026-12-18T22:05:31Z")=="2026-12-19 07:05:31 KST","UTC Z timestamp handled")
	check(cloud._server_save_time("bad").is_empty() and cloud._server_status(2,"").contains("시각 미확인"),"Unknown server save time is not synthesized")
	cloud.free()
	await _month_port_change_followup(ui,saver)
	var risk_trade_suite=preload("res://scripts/tests/risk_trade_handoff_suite.gd").new()
	await risk_trade_suite.run(ui,saver)
	n+=risk_trade_suite.n;failures+=risk_trade_suite.failures
	await _fleet_battle_review_and_receipt(ui,saver)
	var p0_suite=preload("res://scripts/tests/muse_p0_usability_suite.gd").new()
	await p0_suite.run(ui,saver)
	n+=p0_suite.n;failures+=p0_suite.failures

	var priority_brief_suite=preload("res://scripts/tests/priority_brief_suite.gd").new()
	await priority_brief_suite.run(ui,saver)
	n+=priority_brief_suite.n;failures+=priority_brief_suite.failures
	print("MUSE_COUNCIL_CHECKS ",n," failures ",failures)
	quit(1 if failures else 0)

func _fleet_destination_labels(ui,saver) -> void:
	var previous=ui.campaign
	for width: int in [320,390]:
		var g:=Game.new()
		check(g.start("jp",4,["jp","us","uk","nl","se"]),"Spawn an ordinary campaign for destination review")
		ui.campaign=g
		ui.playtest_session=false
		ui._close_council()
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		ui._open_tab(0)
		await process_frame
		await process_frame
		var origin: int=g.WORLD.data["homes"]["jp"]
		var fleet: Dictionary={}
		for f: Dictionary in g.naval.fleets:
			if f["side"]=="jp" and f["port"]==origin:
				fleet=f
				break
		check(not fleet.is_empty(),"A playable fleet begins at the home port")
		if fleet.is_empty(): continue
		var near: Array=g.ai.adjacent_ports(origin)
		if near.is_empty():
			check(false,"One adjacent port is available")
			continue
		var target: int=near[0]
		var far: int=-1
		for i: int in range(g.ports.size()):
			if i!=origin and i not in near:
				far=i
				break
		ui._select_value(ui.fleet_choice,int(fleet["id"]))
		for condition: String in ["peace","war","friendly"]:
			g.ports[target]["owner"]="jp" if condition=="friendly" else "uk"
			if condition!="friendly": g.diplomacy.change("jp","uk",condition)
			ui._fleet_details()
			var before: Dictionary=saver.snapshot(g)
			ui._map_port(target)
			check(saver.snapshot(g)==before,"Destination preview alone neither moves the fleet nor spends resources")
			check(ui.destination_choice.selected>=0,"The route remains selectable for inspection")
			var full: String=ui.destination_choice.get_item_text(ui.destination_choice.selected)
			if condition=="peace":
				check(full.begins_with("이동 불가") and ui.fleet_movement_button.disabled and ui.fleet_destination_note.text.contains("자국·동맹"),"Neutral relation is clearly not a movement destination")
				ui._fleet_command("move")
				check(saver.snapshot(g)==before and not ui.action_feedback.text.contains("완료"),"Rejected peacetime move costs nothing")
			elif condition=="war":
				check((full.begins_with("점령") or full.begins_with("전투")) and ui.fleet_movement_button.disabled,"Enemy route is visibly distinct from movement")
				ui._fleet_command("move")
				check(saver.snapshot(g)==before,"Reviewing combat or capture is not an ordinary move")
			else:
				check(full.begins_with("이동 가능") and not ui.fleet_movement_button.disabled and ui.fleet_destination_note.text.contains("200톤"),"Legal movement shows its real cost before any action")
		ui._map_port(origin)
		check(ui.destination_choice.selected<0 and ui.quick_status.text.contains("정박지") and ui.fleet_movement_button.disabled,"Current port cannot arm a stale move")
		ui._map_port(far)
		check(ui.destination_choice.selected<0 and ui.quick_status.text.contains("인접") and ui.fleet_movement_button.disabled,"Nonadjacent port clears the previous target")
		ui._map_port(target)
		var old_oil: int=g.economy.resources["oil"]
		ui._fleet_command("move")
		check(fleet["port"]==target and fleet["used"]==g.turn and g.economy.resources["oil"]==old_oil-2,"Only executed legal move consumes 200 tonnes and the action")
		check(ui.fleet_movement_button.disabled and ui.destination_choice.selected<0,"Movement to the new berth does not keep a stale target")
		await process_frame
		await process_frame
		var visible_right: float=ui.get_viewport().get_visible_rect().end.x
		var scroll_right: float=ui.get_node("Center").get_global_rect().end.x
		check(ui.fleet_destination_note.is_visible_in_tree() and ui.fleet_destination_note.get_global_rect().end.x<=minf(visible_right,scroll_right)+1.0,"Visible destination advice fits scaled viewport at "+str(width)+"px")
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _trade_scene_followup(ui,saver) -> void:
	var seed:=Game.new()
	check(seed.start("uk",0,["uk","no","nl","pt"]),"Start the oil result scene fixture")
	var port: int=seed.WORLD.data["homes"]["no"]
	seed.diplomacy.change("uk","no","peace")
	seed.diplomacy.change("uk","pt","peace")
	seed.diplomacy.change("nl","no","peace")
	seed.economy.resources["oil"]=22
	seed.trade.foreign["no"]["oil"]=17
	seed.trade.foreign["pt"]["oil"]=16
	seed.trade.foreign["nl"]["oil"]=10
	seed.ai.economies["nl"].resources["oil"]=24
	check(seed.trade.add_route("uk","no","oil",18,"buy",seed.goal["home"],port,seed.ports,seed.diplomacy),"Existing oil contract")
	seed.record_foreign_council_action("no","oil","peace",seed.trade.routes[0])
	check(seed.advance() and seed.trade.last[0].get("oil_crowding",0)>0,"Actual player receipt and rival order precede the follow-up")
	var snap: Dictionary=saver.snapshot(seed)
	var previous=ui.campaign
	for width: int in [320,390]:
		var g:=Game.new()
		check(saver.restore(g,snap),"Same actual result restored for both viewports")
		ui._close_council()
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner("no",g.turn)
		await process_frame
		var before: Dictionary=saver.snapshot(g)
		var chain: Control=ui.advisor_details.find_child("EconomicCouncilChain",true,false)
		var pier: TextureRect=ui.advisor_details.find_child("OilPierOutcomeArt",true,false)
		var row: Control=chain.find_child("OilCompetitionCouncil",true,false) if chain!=null else null
		check(ui.advisor_banner.texture!=null and ui.advisor_banner.texture.resource_path.ends_with("trade-council-seven.webp"),"New seven-person art opens automatically on the foreign council")
		check(pier!=null and pier.texture!=null and pier.texture.resource_path.ends_with("trade-oil-civilian-pier.webp") and pier.custom_minimum_size.y<=76 and pier.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Actual outcome automatically shows non-blocking scaled pier art")
		check(row!=null and row.find_child("OilCouncilActual",true,false)!=null and saver.snapshot(g)==before,"Actual result and available follow-up are on one read-only card")
		if row==null: continue
		var keep: Button=row.find_child("OilCouncilKeepConfirm",true,false)
		var hold: Button=row.find_child("OilCouncilHold",true,false)
		check(keep!=null and hold!=null and hold.get_global_rect().end.x<=width+1,"Available action controls fit narrow view")
		if hold==null: continue
		hold.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(g)==before,"Following result into confirmation does not execute")
		if ui.civic_review==null: continue
		ui.civic_review.confirmed.emit()
		await process_frame
		var frozen: Dictionary=saver.snapshot(g)
		check(g.trade.routes[0]["paused"] and g.economy.gold==int(before["economy"]["gold"]),"Hold only pauses existing contract")
		var go: Button=ui.advisor_details.find_child("OilCouncilKeepConfirm",true,false)
		check(go!=null and not go.disabled and go.text.contains("재개"),"Paused contract offers a lawful explicit resumption")
		if go==null: continue
		if width==320:
			var fresh: Dictionary=Budget.oil_comparison(g,0)
			g.diplomacy.change("uk","no","war")
			check(not ui._apply_oil_council_decision("keep",fresh) and g.trade.routes[0]["paused"],"Cannot resume a stale quote after war closes the route")
			ui._choose_advisor_category("foreign")
			ui._choose_foreign_council_partner("no",g.turn)
			go=ui.advisor_details.find_child("OilCouncilKeepConfirm",true,false)
			check(go!=null and go.disabled,"Unavailable resumption is disabled in the live follow-up")
		else:
			go.pressed.emit()
			check(ui.civic_review!=null and saver.snapshot(g)==frozen,"Resume preview has no asset or route mutation")
			if ui.civic_review!=null:
				ui.civic_review.confirmed.emit()
				await process_frame
				check(not g.trade.routes[0]["paused"] and g.economy.gold==int(before["economy"]["gold"]) and g.economic_council_choices.any(func(note):return note["action"]=="resume"),"Only explicit legal confirmation resumes and records the action")
		ui._choose_advisor_category("priority")
		check(ui.advisor_banner.texture!=null and ui.advisor_banner.texture.resource_path.ends_with("staff-council-seven-v2.webp"),"General council keeps its original image")
	ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _multiturn_economic_council(ui,saver) -> void:
	var initial:=Game.new()
	check(initial.start("nl",0,["nl","pt","no"],"survival"),"Three participants with the existing survival victory mode")
	initial.diplomacy.change("nl","pt","peace")
	initial.diplomacy.change("nl","no","peace")
	initial.diplomacy.change("no","pt","peace")
	var home: int=initial.goal["home"]
	var port: int=initial.WORLD.data["homes"]["pt"]
	check(initial.ports[home]["owner"]=="nl" and initial.ports[port]["owner"]=="pt","Own port and actual partner port")
	if initial.ports[home]["owner"]!="nl" or initial.ports[port]["owner"]!="pt": return
	check(initial.economy.develop(initial.ports[home],"commerce"),"Both paths pay for the same real home investment")
	initial.trade.foreign["pt"]["oil"]=20
	initial.ai.economies["no"].resources["oil"]=2
	initial.economy.resources["oil"]=25
	check(initial.trade.add_route("nl","pt","oil",12,"buy",home,port,initial.ports,initial.diplomacy),"Both paths start with the same oil route")
	initial.record_foreign_council_action("pt","oil","peace",initial.trade.routes[0])
	var before: Dictionary=saver.snapshot(initial)
	var previous=ui.campaign
	var paths: Array[Dictionary]=[]
	for keep: bool in [true,false]:
		var g:=Game.new()
		check(saver.restore(g,before),"Same starting economy, participants and victory targets")
		ui._close_council()
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(320 if keep else 390,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner("pt",g.turn)
		var chosen: Button=ui.advisor_details.find_child("OilCouncilKeepConfirm" if keep else "OilCouncilHold",true,false)
		check(chosen!=null and chosen.get_global_rect().end.x<=root.size.x+1,"Player can explicitly choose continuity or redirection on a narrow screen")
		if chosen==null: continue
		var unchanged: Dictionary=saver.snapshot(g)
		chosen.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(g)==unchanged,"Decision review is read-only until confirmation")
		if ui.civic_review==null: continue
		ui.civic_review.confirmed.emit()
		await process_frame
		if not keep:
			var treaty: Button=ui.advisor_details.find_child("ForeignCouncil_treaty",true,false)
			check(treaty!=null and not treaty.disabled,"Real Portuguese treaty is a lawful response")
			if treaty==null or treaty.disabled: continue
			treaty.pressed.emit()
			check(ui.civic_review!=null,"Treaty has its own confirmation")
			if ui.civic_review==null: continue
			ui.civic_review.confirmed.emit()
			await process_frame
		check(g.economic_council_choices.size()==(1 if keep else 2) and bool(g.trade.routes[0]["paused"])==not keep,"Only confirmed choices enter the current council record")
		check(g.advance(),"First actual calendar settlement")
		var first: Dictionary=g.chronicle.back()["economic_council"]
		check(first["bought"]==(6 if keep else 0) and first["paid"]==(36 if keep else 0) and g.trade.foreign["pt"]["oil"]==(8 if keep else 14),"The first council changes actual receipts and Portuguese export stock")
		check(g.trade.oil_buyer_links.get("no")=="pt","Norway independently becomes an established buyer in both paths")
		var reopen:=Game.new()
		check(saver.restore(reopen,saver.snapshot(g)) and reopen.trade.oil_buyer_links==g.trade.oil_buyer_links,"Trade relationship survives save and restores without purchase")
		var old_gold: int=g.economy.gold
		check(g.advance(),"Second actual calendar settlement")
		var second: Dictionary=g.chronicle.back()["economic_council"]
		check(second["reaction"].any(func(row):return row["buyer"]=="no" and row["from"]=="pt" and row["to"]==("" if keep else "pt") and row["amount"]==(0 if keep else 6)),"Next month's Norwegian result diverges because Portugal has less export stock")
		var follow: Dictionary=g.headquarters_foreign_followup()
		check(follow.get("partner")=="pt" and follow.get("month")==g.turn-1 and follow.get("reaction",{}).get("buyer")=="no" and follow.get("reaction",{}).get("amount")== (0 if keep else 6),"Upper directive follows a verified Portugal/Norway result, not predicted trade")
		var reopened = Game.new()
		check(saver.restore(reopened,saver.snapshot(g)) and reopened.headquarters_foreign_followup()==follow,"The same real next-turn response survives a round trip through saves")
		ui._close_council()
		ui._show_game()
		ui._refresh_campaign()
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		var linked_button: Button=ui.advisor_details.find_child("HeadquartersFollowupAction",true,false)
		check(linked_button!=null and linked_button.get_global_rect().end.x<=root.size.x+1,"Narrow upper directive exposes a direct next action")
		if linked_button!=null:
			var before_review: Dictionary=saver.snapshot(g)
			linked_button.pressed.emit()
			check(ui.advisor_category=="foreign" and ui.foreign_council_partner=="pt" and saver.snapshot(g)==before_review,"Action opens the right existing desk without executing or spending")
			check(ui.advisor_details.find_child("ForeignAgendaHandoff",true,false)!=null,"Foreign desk keeps the exact headquarters question, settlement and actual victory target")
			var chosen_index: int=ui._followup_oil_route("pt",follow)
			if follow.has("contract") or follow.has("shortfall"):
				check(chosen_index>=0 and chosen_index==g.foreign_council_route_index("pt",follow.get("contract",follow.get("shortfall",{}))),"Comparison attaches to the exact reported route")
			check(ui._followup_oil_route("no",follow)==-1,"Switching to another country does not inherit a foreign agenda")
			check(ui._followup_oil_route("pt",follow.duplicate(true))==chosen_index,"Read-only canonical route remains stable")

		check(g.advance(),"Third actual calendar settlement")
		ui._close_council()
		ui._show_game()
		ui._refresh_campaign()
		await process_frame
		var stable: Dictionary=saver.snapshot(g)
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner("pt",g.turn)
		check(ui.advisor_details.find_child("EconomicCouncilChain",true,false)!=null,"Next-council history and live victory progress appear")
		check(saver.snapshot(g)==stable,"Reading the economic chain issues no order and changes no assets")
		var missed:=0
		var won:=0
		for step: int in range(38):
			if g.outcome.get("win",false):
				won=g.turn
				break
			if keep and g.turn==int(g.victory.targets["turns"])+3:
				var goals: Dictionary=g.victory.council_progress(g)
				missed=int(goals["rows"].any(func(row):return row["name"]=="국가 발전 과제" and int(row["missing"])>0))
				check(g.government.treaty(g,"pt"),"Late real treaty resolves the same existing condition")
				g.record_economic_council_choice("treaty","pt")
			if not g.advance(): break
		paths.append({"keep":keep,"won":won,"missed":missed,"second":second["reaction"],"targets":g.victory.targets,"gold_before":old_gold})
		check(won>0 and g.victory.evaluate(g)["win"],"Campaign actually ends under the official evaluator")
	check(paths.size()==2 and paths[0]["targets"]==paths[1]["targets"] and paths[0]["won"]>paths[1]["won"] and paths[0]["missed"]==1,"First policy changes real victory timing while both share the exact original thresholds")
	print("COUNCIL_NETWORK_RESULT ",JSON.stringify(paths))
	var four:=Game.new()
	check(four.start("nl",0,["nl","pt","no","dk"],"survival"),"Fourth participant may provide a lawful alternative")
	for one: String in ["nl","pt","no","dk"]:
		for other: String in ["nl","pt","no","dk"]:
			if one!=other: four.diplomacy.change(one,other,"peace")
	four.trade.foreign["pt"]["oil"]=20
	four.trade.foreign["dk"]["oil"]=16
	four.trade.foreign["no"]["oil"]=4
	four.economy.resources["oil"]=25
	four.ai.economies["no"].resources["oil"]=2
	check(four.trade.add_route("nl","pt","oil",12,"buy",home,port,four.ports,four.diplomacy) and four.advance() and four.advance(),"Two real settlement passes with alternate supplier")
	var shifted: Dictionary=four.chronicle.back()["economic_council"]
	check(shifted["reaction"].any(func(row):return row["buyer"]=="no" and row["from"]=="pt" and row["to"]=="dk" and row["amount"]==6) and four.trade.oil_buyer_links.get("no")=="dk" and four.trade.foreign["dk"]["oil"]==10,"If Denmark is eligible, Norway actually moves its purchase and reduces Danish export stock")
	var paired:=Game.new()
	check(paired.start("nl",0,["nl","pt","no"],"survival"),"Two-route follow-up uses the ordinary campaign")
	paired.diplomacy.change("nl","pt","peace")
	var second_port: int=paired.ports.find_custom(func(p):return p["name"]=="포르투" and p["owner"]=="pt")
	check(second_port>=0 and paired.trade.add_route("nl","pt","oil",1,"buy",home,port,paired.ports,paired.diplomacy)
		and paired.trade.add_route("nl","pt","oil",12,"buy",home,second_port,paired.ports,paired.diplomacy),"Two legitimate routes to the same country")
	if paired.trade.routes.size()==2:
		paired.record_foreign_council_action("pt","oil","peace",paired.trade.routes[1])
		check(paired.advance(),"Both routes reach a real settlement")
		ui._close_council()
		ui.campaign=paired
		ui._show_game()
		ui._refresh_campaign()
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		var jump: Button=ui.advisor_details.find_child("HeadquartersFollowupAction",true,false)
		check(jump!=null,"Exact same-country route has a next action")
		if jump!=null:
			jump.pressed.emit()
			var route_label: Label=ui.advisor_details.find_child("OilCouncilExactRoute",true,false)
			var hold_button: Button=ui.advisor_details.find_child("OilCouncilHold",true,false)
			check(route_label!=null and route_label.text.contains("포르투") and route_label.text.contains("1,200"),"Council shows Porto at 1,200 tonnes, not the first Lisbon route")
			if hold_button!=null:
				var initial_review: Dictionary=saver.snapshot(paired)
				hold_button.pressed.emit()
				check(ui.civic_review!=null and saver.snapshot(paired)==initial_review,"Reviewing Porto changes neither route")
				if ui.civic_review!=null:
					ui.civic_review.confirmed.emit()
					await process_frame
					check(not paired.trade.routes[0]["paused"] and paired.trade.routes[1]["paused"],"Confirmed Porto hold preserves the separate Lisbon route")
	ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _oil_competition_paths(ui,saver) -> void:
	var original:=Game.new()
	check(original.start("uk",0,["uk","no","nl","pt"]),"Open a four-country trade fixture")
	var start: int=original.goal["home"]
	var port: int=original.WORLD.data["homes"]["no"]
	var alternative: int=original.WORLD.data["homes"]["pt"]
	original.diplomacy.change("uk","no","peace")
	original.diplomacy.change("uk","pt","peace")
	original.diplomacy.change("nl","no","peace")
	original.diplomacy.change("nl","pt","peace")
	original.economy.resources["oil"]=22
	original.trade.foreign["no"]["oil"]=17
	original.trade.foreign["pt"]["oil"]=16
	original.trade.foreign["nl"]["oil"]=10
	original.ai.economies["nl"].resources["oil"]=24
	original.ai.economies["nl"].gold=340
	check(original.trade.add_route("uk","no","oil",18,"buy",start,port,original.ports,original.diplomacy),"Open the existing legal oil route")
	original.record_foreign_council_action("no","oil","peace",original.trade.routes[0])
	var before: Dictionary=saver.snapshot(original)
	var read:=Budget.oil_comparison(original,0)
	check(read["keep"]["arrival"]==3 and read["hold"]["arrival"]==0 and read["alternate"]["route"]["destination"]==alternative and read["alternate"]["arrival"]==16 and saver.snapshot(original)==before,"Comparison is read-only and models same-cargo alternative versus no purchase")
	for involved: bool in [true,false]:
		var g:=Game.new()
		check(saver.restore(g,before),"Load same producer and buyer state")
		if not involved: g.ai.economies["nl"].resources["oil"]=40
		var host_cash: int=g.trade.treasury["no"]
		var buyer_cash: int=g.ai.economies["nl"].gold
		var player_cash: int=g.economy.gold
		var player_oil: int=g.economy.resources["oil"]
		var market: Dictionary=g.trade.allocate_rival_oil(g,g.ports,true)
		g.trade.settle(g.side,g.ports,g.economy,g.diplomacy,market)
		var receipt: Dictionary=g.trade.last[0]
		check(int(receipt["amount"])==(3 if involved else 17) and int(receipt["oil_crowding"])==(6 if involved else 0) and int(receipt["oil_reserve"])==(8 if involved else 0),"Competitor demand and producer reserve are reported separately")
		check(int(g.trade.foreign["no"]["oil"])==(8 if involved else 0) and int(g.ai.economies["nl"].resources["oil"])==(30 if involved else 40) and g.economy.resources["oil"]==player_oil+int(receipt["amount"]),"All actual deliveries reconcile to the same export pool")
		check(int(g.trade.treasury["no"])==host_cash+(54 if involved else 102) and g.ai.economies["nl"].gold==buyer_cash-(36 if involved else 0) and g.economy.gold==player_cash-int(receipt["amount"])*6,"Exact payments reconcile across buyer and seller")
	var held:=Game.new()
	check(saver.restore(held,before) and held.trade.toggle_route(0),"Pause without deleting the route")
	var held_market: Dictionary=held.trade.allocate_rival_oil(held,held.ports,true)
	held.trade.settle(held.side,held.ports,held.economy,held.diplomacy,held_market)
	check(held.ai.economies["nl"].resources["oil"]==30 and held.trade.last[0]["status"]=="paused","Rival orders independently while the player holds")
	var constrained:=Game.new()
	check(saver.restore(constrained,before),"Load cash-constrained lane")
	constrained.economy.gold=60
	constrained.trade.cash_reserve=55
	var cash_market: Dictionary=constrained.trade.allocate_rival_oil(constrained,constrained.ports,true)
	constrained.trade.settle(constrained.side,constrained.ports,constrained.economy,constrained.diplomacy,cash_market)
	check(constrained.trade.last[0]["amount"]==0 and constrained.trade.last[0]["oil_cash"]==3 and constrained.trade.last[0]["oil_crowding"]==0 and constrained.economy.gold==60,"Own reserve not competitor blame when it alone blocks purchase")
	var previous=ui.campaign
	for width: int in [320,390]:
		var g:=Game.new()
		check(saver.restore(g,before),"Restore prior to comparing mobile choices")
		ui._close_council()
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner("no",g.turn)
		var panel: Control=ui.advisor_details.find_child("OilCompetitionCouncil",true,false)
		var shift: Button=ui.advisor_details.find_child("OilCouncilSwitch",true,false)
		var stop: Button=ui.advisor_details.find_child("OilCouncilHold",true,false)
		check(panel!=null and shift!=null and stop!=null and shift.get_global_rect().end.x<=width+1 and stop.get_global_rect().end.x<=width+1,"All practical oil options fit a narrow screen")
		if shift==null or stop==null: continue
		var stable: Dictionary=saver.snapshot(g)
		if width==320: shift.pressed.emit()
		else: stop.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(g)==stable,"Opening a decision changes no routes or spending")
		if ui.civic_review==null: continue
		ui.civic_review.confirmed.emit()
		await process_frame
		check(g.trade.routes.size()==1 and g.economy.gold==original.economy.gold and g.trade.routes[0]["partner"]==("pt" if width==320 else "no") and bool(g.trade.routes[0]["paused"])==(width==390),"Only the confirmed contract changes and no upfront payment")
		var reread_before := Game.new()
		check(saver.restore(reread_before,saver.snapshot(g)),"Oil choice can be saved before settlement")
		if width==320:
			check(reread_before.economic_council_choices.back().get("from")=="no" and reread_before._economic_council_markets().has("no") and reread_before._economic_council_markets().has("pt"),"Switch retains both monitored suppliers through save/load")
		check(g.advance(),"Actual campaign reaches next meeting")
		var party: String="pt" if width==320 else "no"
		var record: Dictionary=g.foreign_council_cases[party].get("receipt",{})
		check(record.get("amount")== (16 if width==320 else 0) and record.get("status")==("delivered" if width==320 else "paused"),"Next meeting uses exact route and calendar receipt")
		var restored:=Game.new()
		check(saver.restore(restored,saver.snapshot(g)) and restored.foreign_council_cases[party].get("receipt")==record,"Route and attributed receipt save/restore")
		var outcome_card := VBoxContainer.new()
		var pre_view: Dictionary =saver.snapshot(g)
		ui._render_economic_council_chain(outcome_card,party)
		var picture := outcome_card.find_child("OilPierOutcomeArt",true,false) as TextureRect
		var expected_art := "trade-supplier-change.webp" if width==320 else "trade-suspended-berth.webp"
		check(picture!=null and picture.texture!=null and picture.texture.resource_path.ends_with(expected_art) and picture.mouse_filter==Control.MOUSE_FILTER_IGNORE,"The confirmed choice has its own touch-safe scene")
		check(saver.snapshot(g)==pre_view,"Opening the outcome report never changes campaign state")
		outcome_card.free()
		if width==320:
			check(restored._economic_council_markets().has("no"),"Previous market stays in the second settlement after save/load")
		check(g.advance(),"Run the second calendar month")
		if width==320:
			check(g._economic_council_markets().has("no"),"Previous market stays in the third settlement")
		check(g.advance(),"Run the third calendar month without repeating the decision")
		if width==320:
			check(not g._economic_council_markets().has("no"),"Previous market does not become a permanent watch")
		var three := VBoxContainer.new()
		ui._render_economic_council_chain(three,party)
		for day: int in range(1,4):
			check(three.find_child("EconomicCouncilSettlement_%d" % day,true,false)!=null,"Three separate verified trade months are visible")
		var three_art := three.find_child("OilPierOutcomeArt",true,false) as TextureRect
		check(three_art!=null and three_art.texture!=null and three_art.texture.resource_path.ends_with(expected_art),"The decision scene stays visible through the third settlement")
		three.free()
		print("OIL_THREE_MONTH_PATH ", "switch" if width==320 else "hold", " ", JSON.stringify(g.chronicle.slice(-3).map(func(x): return x.get("economic_council",{}))))
	var defended:=Game.new()
	check(saver.restore(defended,before),"Load exact matched contract")
	var contract: Dictionary = defended.trade.routes[0].duplicate()
	contract["kind"]="oil"
	contract["person"]="Reporting Adviser"
	defended.record_council_dispatch("유류 수입","발주",defended.monthly_snapshot(),{"expected":"다음 달 입고","role":"finance","advice":contract})
	var mismatched: Dictionary = contract.duplicate()
	mismatched["person"]="Other Adviser"
	mismatched["quantity"]=1
	defended.record_council_dispatch("별도 안건","미확인",defended.monthly_snapshot(),{"expected":"다음 달 입고","role":"finance","advice":mismatched})
	check(defended.advance(),"Original route settles on real calendar")
	check(defended.previous_office_dispatch("finance")["review"]["advice"].get("outcome")=="untracked","A different contract does not inherit another route's result")
	check(defended.council_advice_record("Reporting Adviser","finance")["last"]=="partial" and defended.council_dispatches[0]["review"]["advice"]["actual"]==int(defended.trade.last[0]["amount"]),"Adviser history uses the actual partially fulfilled contract")
	check(defended.trade.last[0].get("oil_crowding")==6 and defended.trade.last[0].get("oil_reserve")==8 and defended.foreign_council_cases["no"]["receipt"]["oil_crowding"]==6,"Real receipt preserves crowding and supplier reserve")
	ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _civil_followup_paths(ui,saver) -> void:
	var previous=ui.campaign
	var original:=Game.new()
	check(original.start("uk",0,["uk","nl","no","de"]),"Civil follow-up campaign")
	var prior: int=original.ports.find_custom(func(p):return p["owner"]=="no")
	var target: int=original.ports.find_custom(func(p):return p["owner"]=="de")
	var alternate: int=original.ports.find_custom(func(p):return p["owner"]=="nl")
	check(prior>=0 and target>=0 and alternate>=0,"Three foreign partners have identifiable ports")
	if prior<0 or target<0 or alternate<0: return
	for link: Array in [["uk","no"],["uk","nl"],["nl","no"]]:
		original.diplomacy.change(link[0],link[1],"peace")
	var permit: Dictionary=original.government.civil_access_quote(original,prior)
	check(original.government.confirm_civil_access(original,permit),"Original Norwegian permit")
	original.ai.economies["no"].resources["food"]=101
	original.ai.economies["de"].resources["food"]=100
	original.ai.economies["nl"].resources["food"]=20
	original.economy.resources["food"]=80
	var applications: Dictionary=original.neutral_harbor._ai_applications(original)
	# Two low-stock buyers are deliberately assigned the same port in this fixture.
	for id: int in applications:
		if original.ports[id]["owner"]=="no" and applications[id].any(func(a):return a["buyer"]=="nl"):
			prior=id
			break
	if not original.government.active_civil_access(original,prior):
		check(original.government.confirm_civil_access(original,original.government.civil_access_quote(original,prior)),"Permit at shared port")
	check(original.neutral_harbor.request(original,original.neutral_harbor.terms(original,prior)),"Original request filed")
	original.neutral_harbor.settle(original)
	original.turn+=1
	check(original.neutral_harbor.latest_failure(original),"Real food refusal opens next meeting")
	original.diplomacy.change("uk","de","peace")
	original.diplomacy.change("no","de","peace")
	original.diplomacy.change("nl","de","neutral")
	check(original.government.civil_access_quote(original,target).has("error"),"Low direct affinity blocks initial German access")
	var original_save: Dictionary=saver.snapshot(original)
	var held:=Game.new()
	check(saver.restore(held,original_save) and held.neutral_harbor.hold(held,held.turn) and not held.neutral_harbor.hold(held,held.turn),"Hold is recorded exactly once")
	check(held.neutral_harbor.pending.is_empty() and held.economy.gold==original.economy.gold and held.economy.resources["food"]==original.economy.resources["food"],"Hold neither spends nor applies")
	held.neutral_harbor.settle(held)
	held.turn+=1
	var held_restored:=Game.new()
	check(saver.restore(held_restored,saver.snapshot(held)) and held_restored.neutral_harbor.follow.get("action")=="hold","Next meeting retains reviewed hold")
	var retry:=Game.new()
	check(saver.restore(retry,original_save) and retry.neutral_harbor.request(retry,retry.neutral_harbor.terms(retry,prior)) and retry.neutral_harbor.follow.get("action")=="retry","Retry uses the original port and existing rules")
	var shifted:=Game.new()
	check(saver.restore(shifted,original_save) and shifted.government.confirm_civil_access(shifted,shifted.government.civil_access_quote(shifted,alternate)),"Alternate uses the real Dutch permit")
	check(shifted.neutral_harbor.request(shifted,shifted.neutral_harbor.terms(shifted,alternate)) and shifted.neutral_harbor.follow.get("action")=="switch","Request is actually moved to a different country")
	for width: int in [320,390]:
		var g:=Game.new()
		check(saver.restore(g,original_save),"Prior report survives before follow-up")
		ui._close_council()
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner("de",g.turn)
		ui._choose_foreign_civil_port("de",target,g.turn)
		var compare: Control=ui.advisor_details.find_child("NeutralFollowChoices",true,false)
		var button: Button=ui.advisor_details.find_child("NeutralMediation",true,false)
		check(compare!=null and button!=null and not button.disabled,"Mobile council offers executable follow-up and brokerage")
		if button==null or button.disabled: continue
		if compare!=null:
			for id: String in ["NeutralFollowRetry","NeutralFollowSwitch","NeutralFollowHold","NeutralFollowMediate"]:
				var control: Control=compare.find_child(id,true,false)
				check(control!=null and control.get_global_rect().end.x<=width+1,"Follow-up action fits viewport: "+id)
		var before: Dictionary=saver.snapshot(g)
		button.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(g)==before,"Preview neither promises nor spends")
		if ui.civic_review==null: continue
		ui.civic_review.confirmed.emit()
		await process_frame
		var pending: Dictionary=g.neutral_harbor.mediation_pending
		check(pending.get("mediator")=="no" and g.economy.gold==int(before["economy"]["gold"]) and not g.government.active_civil_access(g,target),"Confirmed promise neither spends nor grants instant access")
		var resumed:=Game.new()
		check(saver.restore(resumed,saver.snapshot(g)) and resumed.neutral_harbor.mediation_pending==pending,"Pending agreement survives without executing")
		var cancelled:=Game.new()
		check(saver.restore(cancelled,saver.snapshot(g)) and cancelled.neutral_harbor.cancel_mediation(cancelled,pending) and cancelled.neutral_harbor.mediation_pending.is_empty(),"Cancel removes only pending promise")
		check(resumed.neutral_harbor.terms(resumed,prior).has("error"),"No concurrent month-end food request")
		var g_gold: int=resumed.economy.gold
		var food: int=resumed.economy.resources["food"]
		var host_gold: int=resumed.trade.treasury["de"]
		var broker_gold: int=resumed.trade.treasury["no"]
		if width==390:
			resumed.diplomacy.change("no","de","war")
		resumed.neutral_harbor.settle(resumed)
		resumed.turn+=1
		var outcome: Dictionary=resumed.neutral_harbor.mediation_result
		check(outcome.get("status")==("approved" if width==320 else "mediator"),"Third party relation changes actual answer")
		check(resumed.economy.gold==g_gold-(45 if width==320 else 0) and int(resumed.economy.resources["food"])==food,"No automatic food and no fee on rejection")
		check(int(resumed.trade.treasury["de"])==host_gold+(40 if width==320 else 0) and int(resumed.trade.treasury["no"])==broker_gold+(5 if width==320 else 0),"Exact settlement goes to host and sponsor only upon approval")
		var last:=Game.new()
		check(saver.restore(last,saver.snapshot(resumed)) and last.neutral_harbor.mediation_result==outcome and last.government.active_civil_access(last,target)==(width==320),"Next council preserves reply and permit, not a food receipt")
		if width==320:
			check(last.neutral_harbor.request(last,last.neutral_harbor.terms(last,target)),"Accepted permit enables a separate next-month application")
	var calendar:=Game.new()
	check(saver.restore(calendar,original_save),"Calendar copy starts at the same reply point")
	check(calendar.neutral_harbor.request_mediation(calendar,calendar.neutral_harbor.mediation_terms(calendar,target,"no")) and calendar.advance() and calendar.neutral_harbor.mediation_result.get("status")=="approved","Normal advance processes the three-country follow-up")
	await _civil_reply_paths(ui,saver,original_save,target,prior)
	ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _civil_reply_paths(ui,saver,initial: Dictionary,target: int,prior: int) -> void:
	var failed:=Game.new()
	check(saver.restore(failed,initial),"Retry test restores original shortfall")
	var first: Dictionary=failed.neutral_harbor.mediation_terms(failed,target,"no")
	check(failed.neutral_harbor.request_mediation(failed,first),"Norway accepts original request for review")
	failed.diplomacy.change("no","de","war")
	var gold: int=failed.economy.gold
	failed.neutral_harbor.settle(failed)
	failed.turn+=1
	check(failed.neutral_harbor.reply_failed(failed) and failed.neutral_harbor.mediation_result["status"]=="mediator" and failed.economy.gold==gold,"Rejection in the current meeting opens response without payment")
	failed.diplomacy.change("no","de","peace")
	failed.diplomacy.change("nl","de","peace")
	check(failed.neutral_harbor.mediation_terms(failed,target,"no").has("error"),"The same broker cannot duplicate its just-failed request this month")
	var saved: Dictionary=saver.snapshot(failed)
	var held:=Game.new()
	check(saver.restore(held,saved) and held.neutral_harbor.hold(held,held.turn),"Stock-only response is allowed after failed brokerage")
	held.neutral_harbor.settle(held)
	held.turn+=1
	var hold_rows: Array[Dictionary]=held.neutral_harbor.recent_history(held.turn)
	check(hold_rows.any(func(row):return row["action"]=="hold" and row["access"]==0 and row["supply"]==0 and row["food"]==0),"Ledger distinguishes hold from a delivery")
	var fallback:=Game.new()
	check(saver.restore(fallback,saved),"Fallback starts from the same rejection")
	fallback.ai.economies["no"].resources["food"]=170
	fallback.ai.economies["nl"].resources["food"]=170
	fallback.ai.economies["de"].resources["food"]=170
	var food_before: int=fallback.economy.resources["food"]
	var fallback_quote: Dictionary=fallback.neutral_harbor.terms(fallback,prior)
	check(fallback.neutral_harbor.request(fallback,fallback_quote),"Norwegian fallback uses an existing civil permit")
	check(not fallback.neutral_harbor.request_mediation(fallback,fallback.neutral_harbor.mediation_terms(fallback,target,"nl")),"Fallback cannot be queued with a concurrent brokerage")
	fallback.neutral_harbor.settle(fallback)
	fallback.neutral_harbor.settle(fallback) # Rechecking the closed plan may not duplicate the accounting.
	fallback.turn+=1
	var fallback_rows: Array[Dictionary]=fallback.neutral_harbor.recent_history(fallback.turn)
	check(fallback.economy.gold==gold-12 and fallback.economy.resources["food"]==food_before+1 and fallback_rows.any(func(row):return row["action"]=="switch" and row["food"]==1 and row["supply"]==12 and row["access"]==0),"Fallback settles actual stock exactly once, with no new access fee")
	var absent:=Game.new()
	check(saver.restore(absent,saved),"Inactive alternative fixture")
	absent.government.civil_access.clear()
	check(not absent.government.active_civil_access(absent,prior) and absent.neutral_harbor.terms(absent,prior).has("error"),"Former broker cannot act as a supplier without an active permit")
	for width: int in [320,390]:
		var g:=Game.new()
		check(saver.restore(g,saved),"Rejected mediation and ledger survive before reopening")
		ui._close_council()
		ui.campaign=g
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		var card: Control=ui.advisor_details.find_child("NeutralMediationFollow",true,false)
		var review: Button=ui.advisor_details.find_child("NeutralReplyRetry",true,false)
		var substitute: Button=ui.advisor_details.find_child("NeutralReplyFallback",true,false)
		check(card!=null and review!=null and not review.disabled and substitute!=null and not substitute.disabled and review.get_global_rect().end.x<=width+1,"Mobile council shows enabled retry and substitute without horizontal overflow")
		if review==null or review.disabled: continue
		var normalized: Dictionary=saver.snapshot(g)
		review.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(g)==normalized,"Reviewing new broker makes no financial or calendar changes")
		if ui.civic_review==null: continue
		ui.civic_review.confirmed.emit()
		await process_frame
		check(g.neutral_harbor.mediation_pending.get("mediator")=="nl" and g.neutral_harbor.follow.get("action")=="renegotiate","The reviewed retry is bound to the actual new country")
		check(g.advance() and g.neutral_harbor.mediation_result.get("status")=="approved","Actual month-end processes the changed diplomatic triangle")
		# Isolate the supply portion, so a later receipt can be checked separately from access.
		for host: String in ["no","nl","de"]: g.ai.economies[host].resources["food"]=170
		var quote: Dictionary=g.neutral_harbor.terms(g,target)
		check(g.neutral_harbor.request(g,quote),"Granted lease can be used but does not auto-request")
		g.neutral_harbor.settle(g)
		g.turn+=1
		var rows: Array[Dictionary]=g.neutral_harbor.recent_history(g.turn)
		check(rows.size()==3 and rows[0]["broker"]=="mediator" and rows[1]["broker"]=="approved" and rows[1]["access"]==45 and rows[1]["food"]==0 and rows[2]["supply"]==12 and rows[2]["food"]==1,"Three-turn ledger reports failed original, successful renegotiation, separate food receipt")
		var restored:=Game.new()
		check(saver.restore(restored,saver.snapshot(g)) and restored.neutral_harbor.recent_history(g.turn)==rows,"Itemized ledger persists without replaying payments")
		ui._close_council()
		ui.campaign=restored
		ui._show_game()
		ui._refresh_campaign()
		await process_frame
		var pre: Dictionary=saver.snapshot(restored)
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		var total: Label=ui.advisor_details.find_child("NeutralThreeTurnTotal",true,false)
		check(total!=null and total.text.contains("57백만") and total.text.contains("100톤"),"3-turn totals are visible in the report")
		check(saver.snapshot(restored)==pre,"Opening the ledger does not change the campaign")
		g.neutral_harbor.settle(g)
		g.turn+=1
		check(g.neutral_harbor.recent_history(g.turn).size()==2,"Fourth settled turn expels the earliest turn")
	var legacy_save:=saved.duplicate(true)
	legacy_save["neutral_harbor"].erase("history")
	var legacy:=Game.new()
	check(saver.restore(legacy,legacy_save) and legacy.neutral_harbor.recent_history(legacy.turn).any(func(row):return row["broker"]=="mediator") and legacy.economy.gold==gold,"Existing saves retain known receipts without a charge")

func _neutral_harbor_council_paths(ui,saver) -> void:
	var previous=ui.campaign
	for player_first: bool in [false,true]:
		var g:=Game.new()
		check(g.start("uk",0,["uk","nl","no"]),"UK, Netherlands and Norway start normally")
		g.ai.economies["no"].resources["food"]=101
		g.ai.economies["nl"].resources["food"]=40
		g.economy.resources["food"]=20 if player_first else 80
		var ports: Dictionary=g.neutral_harbor._ai_applications(g)
		var port: int=-1
		for id: int in ports:
			if g.ports[id]["owner"]=="no" and ports[id].any(func(r):return r["buyer"]=="nl"):
				port=id
				break
		check(port>=0,"Dutch government independently applies to the Norwegian port")
		if port<0:
			continue
		var access: Dictionary=g.government.civil_access_quote(g,port)
		check(not access.has("error") and g.government.confirm_civil_access(g,access),"UK uses existing civil lease, not military access")
		var before: Dictionary=saver.snapshot(g)
		var held:=Game.new()
		check(saver.restore(held,before),"Hold lane copies the same ship, funds, host and demand state")
		ui._close_council()
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(320 if player_first else 390,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner("no",g.turn)
		ui._choose_foreign_civil_port("no",port,g.turn)
		var btn: Button=ui.advisor_details.find_child("NeutralHarborRequest",true,false)
		check(btn!=null and not btn.disabled,"Council offers a lawful monthly request")
		if btn==null or btn.disabled:
			continue
		btn.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(g)==before,"Reading request does not change game")
		if ui.civic_review==null:
			continue
		ui.civic_review.confirmed.emit()
		await process_frame
		check(not g.neutral_harbor.pending.is_empty() and g.economy.gold==int(before["economy"]["gold"]) and int(g.economy.resources["food"])==int(before["economy"]["resources"]["food"]),"Confirmed application has no upfront cost or food")
		var reloaded:=Game.new()
		check(saver.restore(reloaded,saver.snapshot(g)) and reloaded.neutral_harbor.pending==g.neutral_harbor.pending,"Pending quote round-trips without executing")
		# Isolate the distribution phase and keep the same prior settlement stocks
		# in both lanes. The aircraft/fleet/territory and victory evaluators are untouched.
		var dutch_before: int=g.ai.economies["nl"].resources["food"]
		var uk_before: int=g.economy.resources["food"]
		var host_cash: int=g.ai.economies["no"].gold
		var uk_cash: int=g.economy.gold
		check(held.neutral_harbor.pending.is_empty(),"Held lane does not submit a request")
		g.neutral_harbor.settle(g)
		held.neutral_harbor.settle(held)
		var r: Dictionary=g.neutral_harbor.report
		check(int(r.get("others",-1))==1 and g.neutral_harbor.pending.is_empty(),"Actual rival demand at the same harbor is reported once")
		check(int(held.ai.economies["nl"].resources["food"])==dutch_before+1,"Without UK, stock goes to the Netherlands")
		check(int(g.economy.resources["food"])==uk_before+int(player_first) and int(g.ai.economies["nl"].resources["food"])==dutch_before+int(not player_first),"Priority affects two participating countries' actual food")
		check(g.ai.economies["no"].resources["food"]==100 and g.ai.economies["no"].gold==host_cash+12 and g.economy.gold==uk_cash-(12 if player_first else 0),"Norway preserves its stock floor; only recipient pays")
		check(r.get("status")==("filled" if player_first else "host_reserve") and int(r["food"])==int(player_first),"Public outcome reports allocation or reserve refusal")
		g.turn+=1 # next meeting of the isolated distribution fixture
		check(saver.restore(reloaded,saver.snapshot(g)) and reloaded.neutral_harbor.report==r,"Public outcome survives restoration")
		ui._refresh_campaign()
		if not ui.advisor_dialog.visible:
			ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		check(ui.advisor_details.find_child("NeutralHarborActual",true,false)!=null,"Next meeting shows the real same-harbor competition result")
		check(g.ports[port]["owner"]=="no" and g.diplomacy.relation("uk","no")=="peace","Civilian supply does not change ownership or relations")
		if not player_first:
			var enough := Game.new()
			check(saver.restore(enough,before),"Twin lane for two available consignments")
			enough.ai.economies["no"].resources["food"]=102
			check(enough.neutral_harbor.request(enough,enough.neutral_harbor.terms(enough,port)),"Second fixture confirms identical port")
			enough.neutral_harbor.settle(enough)
			check(enough.neutral_harbor.report.get("status")=="filled" and enough.ai.economies["nl"].resources["food"]==dutch_before+1 and enough.ai.economies["no"].resources["food"]==100,"If both places and stock are available both countries receive supplies")
		print("NEUTRAL_COMPETITION ",player_first," ",JSON.stringify(r))
		ui._close_council()
	var monthly:=Game.new()
	monthly.start("uk",0,["uk","nl","no"])
	var anchor: int=monthly.ports.find_custom(func(p):return p["owner"]=="no")
	check(monthly.government.confirm_civil_access(monthly,monthly.government.civil_access_quote(monthly,anchor)),"Monthly fixture receives civilian permit")
	var draft: Dictionary=monthly.neutral_harbor.terms(monthly,anchor)
	check(monthly.neutral_harbor.request(monthly,draft) and monthly.neutral_harbor.cancel(monthly,draft) and monthly.neutral_harbor.request(monthly,draft),"Cancel and review can switch plans without charges")
	check(monthly.government.negotiate(monthly,"no","war") and monthly.advance(),"Real calendar settles an invalidated application")
	check(monthly.neutral_harbor.pending.is_empty() and monthly.neutral_harbor.report.get("status")=="relation" and int(monthly.neutral_harbor.report.get("paid",-1))==0,"War cancels civil supply without a charge")
	print("NEUTRAL_CALENDAR ",JSON.stringify(monthly.neutral_harbor.report))
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _civil_foreign_country_paths(ui,saver) -> void:
	var previous=ui.campaign
	for minor: String in ["pt","no","nl"]:
		for flip: int in [0,1]:
			var g:=Game.new()
			var host_or_guest := "uk"
			var side: String=minor if flip==0 else host_or_guest
			var host: String=host_or_guest if flip==0 else minor
			g.start(side,0,[side,host])
			if g.diplomacy.relation(side,host)!="peace":
				host_or_guest="us"
				side=minor if flip==0 else host_or_guest
				host=host_or_guest if flip==0 else minor
				g.start(side,0,[side,host])
			check(g.foreign_council_enabled() and g.diplomacy.relation(side,host)=="peace","Civil path starts with playable and counterpart minor "+side+":"+host)
			ui._close_council()
			ui.campaign=g
			ui.playtest_session=false
			ui._show_game()
			ui._refresh_campaign()
			root.size=Vector2i(320 if flip==0 else 390,740)
			await process_frame
			ui._toggle_advisors()
			ui._choose_advisor_category("foreign")
			ui._choose_foreign_council_partner(host,g.turn)
			var starter: Dictionary=saver.snapshot(g)
			var held:=Game.new()
			check(saver.restore(held,starter),"Paired civil alternative starts from same state")
			var quote: Dictionary=ui._foreign_council_choice(host,"civil_access")
			var button: Button=ui.advisor_details.find_child("ForeignCouncil_civil_access",true,false)
			check(button!=null and not button.disabled and quote.has("civil"),"Peaceful host offers real civilian access "+side+":"+host)
			if button==null or button.disabled or not quote.has("civil"):
				continue
			button.pressed.emit()
			check(ui.civic_review!=null and saver.snapshot(g)==starter,"Review does not buy port access")
			if ui.civic_review==null:
				continue
			ui.civic_review.confirmed.emit()
			await process_frame
			var port: int=quote["civil"]["port"]
			check(g.government.active_civil_access(g,port) and not held.government.active_civil_access(held,port),"Only confirmed choice grants actual access")
			check(g.ports[port]["owner"]==host and g.diplomacy.relation(side,host)=="peace","Access does not capture port or create alliance")
			check(g.advance() and held.advance(),"Advance both civilian choice lanes")
			ui._refresh_campaign()
			if not ui.advisor_dialog.visible:
				ui._toggle_advisors()
			ui._choose_advisor_category("foreign")
			ui._choose_foreign_council_partner(host,g.turn)
			var supply: Dictionary=ui._foreign_council_choice(host,"civil_supply")
			var money: int=g.economy.gold
			var food: int=g.economy.resources["food"]
			check(supply.has("civil") and ui._apply_foreign_council_choice(supply),"Following month permits separately confirmed food")
			check(g.economy.gold==money-g.government.CIVIL_SUPPLY_FEE and g.economy.resources["food"]==food+g.government.CIVIL_SUPPLY_FOOD and held.foreign_civil_cases.is_empty(),"Exact cost and food differ from hold")
			var actual: Dictionary=g.foreign_civil_cases.get(host,{})
			check(int(actual.get("food",0))==g.government.CIVIL_SUPPLY_FOOD and actual.get("action")=="supply","History records actual supplied food")
			var reload:=Game.new()
			check(saver.restore(reload,saver.snapshot(g)) and reload.foreign_civil_cases==g.foreign_civil_cases,"Civil record survives save")
			if flip==0:
				while g.turn<int(quote["civil"]["until"]) and g.advance():
					pass
				check(not g.government.active_civil_access(g,port),"Port rights expire on original engine rule")
			else:
				check(g.government.negotiate(g,host,"war") and not g.government.active_civil_access(g,port),"Actual relation change terminates civilian right")
			check(not g.ports[port]["owner"]==side,"Civilian rights never add an owned port")
			print("CIVIL_COUNTERPART ",side," ",host," ",JSON.stringify(actual))
			ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _foreign_council_paths(ui,saver) -> void:
	var previous=ui.campaign
	for item: Array in [["uk",0,"us","fr"],["jp",2,"pt","su"],["us",2,"au","nz"]]:
		var nation:String=item[0]
		var partner:String=item[2]
		var other:String=item[3]
		var game:=Game.new()
		var peers: Array=Game.GOALS.data.keys()
		if nation=="jp":
			peers=["jp","cn","pt","su"]
		check(game.start(nation,int(item[1]),peers),"Foreign council opening "+nation)
		Historic.apply_resources(game)
		if nation=="jp":
			var port: int=game.ports.find_custom(func(p):return p["owner"]==partner)
			check(game.trade.add_route(nation,partner,"food",1,"buy",game.goal["home"],port,game.ports,game.diplomacy) and game.trade.toggle_route(0),"Unrelated paused route comes first")
		var snapshot: Dictionary=saver.snapshot(game)
		var held:=Game.new()
		check(saver.restore(held,snapshot),"Foreign paths start from same save")
		ui._close_council()
		ui.campaign=game
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(320 if nation=="jp" else 390,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner(partner,game.turn)
		var frame: Control=ui.advisor_details.find_child("ForeignCouncilLink",true,false)
		check(frame!=null,"Foreign link appears for "+nation)
		if frame==null:
			continue
		var hold: Button=frame.find_child("ForeignCouncilHold",true,false)
		hold.pressed.emit()
		check(saver.snapshot(game)==snapshot and game.foreign_council_cases.is_empty(),"Holding does not sign or spend")
		var action: String="oil" if nation=="jp" else "treaty"
		var quote: Dictionary=ui._foreign_council_choice(partner,action)
		check(not quote.is_empty() and not quote.has("error"),"Partner has a genuinely legal offer "+nation)
		frame=ui.advisor_details.find_child("ForeignCouncilLink",true,false)
		var button: Button=frame.find_child("ForeignCouncil_"+action,true,false)
		if button==null or button.disabled:
			continue
		button.pressed.emit()
		check(ui.civic_review!=null and saver.snapshot(game)==snapshot,"Opening confirm dialogue doesn't take action")
		if ui.civic_review==null:
			continue
		ui.civic_review.confirmed.emit()
		await process_frame
		check(game.foreign_council_cases.has(partner) and not held.foreign_council_cases.has(partner),"Only confirmed lane records partner")
		check(game.advance() and held.advance(),"Actual month ends in both lanes")
		ui._refresh_campaign()
		if not ui.advisor_dialog.visible:
			ui._toggle_advisors()
		ui._choose_advisor_category("foreign")
		ui._choose_foreign_council_partner(partner,game.turn)
		if nation=="jp":
			var receipt: Dictionary=game.foreign_council_cases.get(partner,{}).get("receipt",{})
			check(not receipt.is_empty() and receipt["status"]=="delivered" and int(receipt["amount"])==int(game.trade.last[1]["amount"]) and int(receipt["amount"])>0,"Exactly the second route's oil receipt, not the paused food route")
			check(ui.advisor_details.find_child("ForeignCouncilReceipt",true,false)!=null,"Following council shows actual oil received")
			var prev_receipt := receipt.duplicate(true)
			check(game.government.negotiate(game,partner,"war"),"Fixture uses legal government state change")
			ui._refresh_campaign()
			ui._choose_advisor_category("foreign")
			var blocked: Dictionary=ui._foreign_council_choice(partner,"oil")
			check(blocked.has("error") and not ui._apply_foreign_council_choice(blocked),"Wartime oil option cannot execute")
			check(game.foreign_council_cases[partner]["receipt"]==prev_receipt,"New war does not rewrite last month's delivery")
			check(game.advance(),"Next settlement observes wartime block")
			check(game.foreign_council_cases[partner]["receipt"]["status"]=="blocked" and game.foreign_council_cases[partner]["receipt"]["amount"]==0,"Later actual blocked route records zero")
		else:
			check(partner in game.government.treaties and partner not in held.government.treaties,"Actual treaty differs from the hold lane")
			check(game.government.negotiate(game,partner,"war"),"Confirmed relation change "+nation)
			check(game.advance(),"Foreign action slot resets at the next meeting")
			ui._refresh_campaign()
			if not ui.advisor_dialog.visible:
				ui._toggle_advisors()
			ui._choose_advisor_category("foreign")
			ui._choose_foreign_council_partner(partner,game.turn)
			check(ui.advisor_details.find_child("ForeignCouncilRelationChanged",true,false)!=null and ui.advisor_details.find_child("ForeignCouncilTreatyBlocked",true,false)!=null,"Next meeting labels changed relation and treaty block")
			ui._choose_foreign_council_partner(other,game.turn)
			var alternate: Dictionary=ui._foreign_council_choice(other,"treaty")
			check(not alternate.is_empty() and not alternate.has("error"),"Other partner remains a lawful alternative "+nation)
			check(game.government.invest(game,game.goal["home"],"defense"),"Another legal order changes the quoted balance")
			var updated: Dictionary=ui._foreign_council_choice(other,"treaty")
			check(alternate!=updated and not ui._apply_foreign_council_choice(alternate),"Stale terms fail before spending")

		if nation=="uk":
			game.alternate_history=true
			check(game.government.negotiate(game,"de","truce"),"Valid ceasefire fixture via existing negotiation")
			for tick in range(3):
				check(game.advance(),"Ceasefire nears its actual expiry")
			ui._refresh_campaign()
			if not ui.advisor_dialog.visible:
				ui._toggle_advisors()
			ui._choose_advisor_category("foreign")
			ui._choose_foreign_council_partner("de",game.turn)
			var refusal: Dictionary=ui._foreign_council_choice("de","peace")
			var cash: int=game.economy.gold
			check(str(refusal.get("error","")).contains("거절") and not ui._apply_foreign_council_choice(refusal) and game.economy.gold==cash,"Actual counterpart peace refusal preserves cash")
			var extension: Dictionary=ui._foreign_council_choice("de","extend")
			check(extension.has("settlement") and ui._apply_foreign_council_choice(extension) and game.economy.gold==cash-int(extension["cost"]),"Counterpart accepts real ceasefire extension and payment")
		var restored:=Game.new()
		check(saver.restore(restored,saver.snapshot(game)) and restored.foreign_council_cases==game.foreign_council_cases,"Counterparty and month-end result survive save")
		var old: Dictionary=saver.snapshot(game)
		old.erase("foreign_council_cases")
		check(saver.restore(restored,old) and restored.foreign_council_cases.is_empty(),"Older saves don't invent a reaction")
		print("FOREIGN_LINK ",nation," ",JSON.stringify(game.foreign_council_cases))
		ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _major_country_agendas(ui,saver) -> void:
	var previous = ui.campaign
	var peers := Game.GOALS.data.keys()
	var titles := {}
	for fixture: Array in [["uk",0],["jp",2],["de",0],["us",2],["fr",1],["it",1],["su",2]]:
		var nation: String = fixture[0]
		var game := Game.new()
		check(game.start(nation,int(fixture[1]),peers),"Major campaign opens "+nation)
		ui._close_council()
		ui.playtest_session=false
		ui.campaign=game
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(320 if titles.size()%2==0 else 390,740)
		await process_frame
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		var page: Control=ui.advisor_details.find_child("MajorCouncilDirection",true,false)
		var live: Dictionary=ui._staff_proposals()
		var agenda: Dictionary=ui._major_council_profile(live)
		check(page!=null and not agenda.is_empty(),"Focused major agenda is visible "+nation)
		if page==null or agenda.is_empty():
			continue
		check(not titles.has(agenda["title"]),"Country has its own question "+nation)
		titles[agenda["title"]]=true
		var snapshot: Dictionary=saver.snapshot(game)
		var hold: Button=page.find_child("MajorCouncilHold",true,false)
		hold.pressed.emit()
		check(saver.snapshot(game)==snapshot,"Holding cannot spend resources "+nation)
		page=ui.advisor_details.find_child("MajorCouncilDirection",true,false)
		var candidate: Button
		for role: String in agenda["roles"]:
			var btn: Button=page.find_child("MajorCouncilChoice_"+role,true,false)
			check((btn!=null)==not live.get(role,{}).is_empty(),"Offers match current actions "+nation+":"+role)
			if candidate==null and btn!=null:
				candidate=btn
		check(candidate!=null,"At least one actual command is available "+nation)
		if candidate==null:
			continue
		candidate.pressed.emit()
		check(saver.snapshot(game)==snapshot and game.major_council_order.is_empty(),"Debate opens without taking the order "+nation)
		while ui.advisor_scene_step<2:
			ui.advisor_execute_button.pressed.emit()
		check(ui._execute_advice() and game.major_council_order.get("turn")==1,"Exact confirmation records actual command "+nation)
		ui._close_council()
		check(game.advance() and game.major_council_order.get("turn")==1,"First decision persists past settlement "+nation)
		var held := Game.new()
		check(saver.restore(held,snapshot) and held.advance() and held.major_council_order.is_empty(),"Identical start held through next month has no executed order "+nation)
		var decision_changes: bool = held.economy.gold!=game.economy.gold or held.economy.resources!=game.economy.resources or held.naval.fleets!=game.naval.fleets or held.naval.construction!=game.naval.construction or held.trade.policy!=game.trade.policy or held.government.treaties!=game.government.treaties
		check(decision_changes,"Independent next-month state differs after the confirmed order "+nation)
		var saved:=Game.new()
		check(saver.restore(saved,saver.snapshot(game)) and saved.major_council_order==game.major_council_order,"Major order reloads "+nation)
		check(saved.victory.evaluate(saved)==game.victory.evaluate(game),"Saving doesn't alter national ending "+nation)
		var legacy: Dictionary=saver.snapshot(game)
		legacy.erase("major_council_order")
		check(saver.restore(saved,legacy) and saved.major_council_order.is_empty(),"Legacy save opens without invented orders "+nation)
		ui._refresh_campaign()
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		var new_profile: Dictionary=ui._major_council_profile(ui._staff_proposals())
		check(new_profile.get("title")==agenda["title"] and ui.advisor_details.find_child("MajorCouncilNextReason",true,false)!=null,"Next meeting is tied to current state "+nation)
		ui._close_council()
		print("MAJOR_COUNCIL ",nation," ",JSON.stringify(game.major_council_order))
	var other:=Game.new()
	other.start("ca",0,peers)
	ui.campaign=other
	check(ui._major_council_profile({}).is_empty(),"Other playable countries retain normal meetings")
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _long_council_paths(ui,saver) -> void:
	var previous = ui.campaign
	for country: String in ["pl","us"]:
		var fixture := Game.new()
		fixture.ai.difficulty = "normal" if country=="pl" else "easy"
		var peers: Array = ["pl","us","uk"] if country=="pl" else Game.GOALS.data.keys()
		check(fixture.start(country,0 if country=="pl" else 2,peers),"Long agenda campaign starts")
		var variant := Game.new()
		check(saver.restore(variant,saver.snapshot(fixture)),"Both long agenda lanes start from the same save")
		for lane: int in [0,1]:
			var game := fixture if lane==0 else variant
			ui._close_council()
			ui.playtest_session=false
			ui.campaign=game
			ui._show_game()
			ui._refresh_campaign()
			root.size=Vector2i(320 if lane==0 else 390,740)
			await process_frame
			ui._toggle_advisors()
			ui._choose_advisor_category("priority")
			var snapshot: Dictionary = saver.snapshot(game)
			var block: Control = ui.advisor_details.find_child("LongCouncilPlan",true,false)
			check(block!=null,"Long plan renders on narrow screen")
			if block==null:
				continue
			var button: Button = block.find_child("LongCouncil_"+("administration" if country=="pl" else "shipyard") if lane==0 else "LongCouncilHold",true,false)
			check(button!=null,"Opening offers real investment/order, or hold")
			if button==null:
				continue
			button.pressed.emit()
			check(saver.snapshot(game)==snapshot,"Opening approval or hold does not issue an order")
			if lane==0:
				check(ui._execute_advice(),"Explicit opening command succeeds "+country)
			check(game.council_plan.is_empty()==(lane==1),"Only confirmed command creates a plan")
			var checkpoint := Game.new()
			check(saver.restore(checkpoint,saver.snapshot(game)) and checkpoint.council_plan==game.council_plan,"Long plan survives save and restore")
			var legacy: Dictionary = saver.snapshot(game)
			legacy.erase("council_plan")
			check(saver.restore(checkpoint,legacy) and checkpoint.council_plan.is_empty(),"Old saves do not invent a plan")
			if lane==1:
				check(game.advance() and game.council_plan.is_empty(),"Holding does not create a next-turn commitment")
				if country=="pl":
					for month: int in range(32):
						if not game.advance():
							break
					check(not game.outcome.get("win",false),"Same Polish start without the decisions fails actual victory")
					print("LONG_POLAND_HELD ",game.turn," ",JSON.stringify(game.outcome))
				continue
			ui._close_council()
			if country=="pl":
				check(game.advance() and game.council_plan["started"]==1,"Actual settlement preserves Polish opening investment")
				ui._refresh_campaign()
				ui._toggle_advisors()
				ui._choose_advisor_category("priority")
				var second: Button = ui.advisor_details.find_child("LongCouncil_diplomacy",true,false)
				check(second!=null,"Polish second turn offers lawful development follow-up")
				if second!=null:
					second.pressed.emit()
					check(ui._execute_advice(),"Polish follow-up executes existing treaty")
				ui._close_council()
				for month: int in range(32):
					if not game.advance():
						break
				check(game.outcome.get("win",false) and game.victory.evaluate(game).get("win",false),"Polish legal opening and follow-up reach actual, unchanged victory")
				print("LONG_POLAND ",game.turn," ",JSON.stringify(game.outcome))
			else:
				var deadline: int = game.council_plan["due"]
				var lost := Game.new()
				check(saver.restore(lost,saver.snapshot(game)),"Independent lost-yard fixture restores pending plan")
				lost.ports[int(lost.council_plan["port"])]["owner"]="jp"
				check(lost.advance() and lost.council_plan.get("stage")=="lost","Loss of the yard blocks the planned commissioning")
				check(game.council_plan["stage"]=="ordered" and ui._long_council_move_offer().is_empty(),"New fleet cannot act before actual delivery")
				while game.turn<deadline and game.advance():
					pass
				check(game.council_plan["stage"]=="delivered","Actual completion event unlocks commissioned fleet")
				check(saver.restore(checkpoint,saver.snapshot(game)) and checkpoint.council_plan==game.council_plan,"Commissioned stage round-trips")
				ui._refresh_campaign()
				ui._toggle_advisors()
				ui._choose_advisor_category("priority")
				var deployment: Button = ui.advisor_details.find_child("LongCouncilCommissionMove",true,false)
				check(deployment!=null,"Only ordered-then-delivered lane offers the commissioned fleet")
				if deployment!=null:
					var current: Dictionary = saver.snapshot(game)
					var expected: Dictionary = ui._long_council_move_offer()
					deployment.pressed.emit()
					check(saver.snapshot(game)==current and ui.advisor_terms["proposal"]==expected,"Commission review preserves exact valid fleet")
					check(ui._execute_advice() and game.council_plan["stage"]=="assigned","Commissioned deployment uses normal legal movement")
				print("LONG_US ",game.turn," ",JSON.stringify(game.council_plan))
			ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _scenario_victory_integration(ui,saver) -> void:
	var previous = ui.campaign
	var peers := Game.GOALS.data.keys()
	var headlines := {}
	var paths := {}
	for item: Array in [["uk",0,"operations"],["jp",2,"finance"],["us",2,"shipyard"],["pl",0,"operations"]]:
		var nation: String = item[0]
		var witnessed: Array = []
		for lane: int in [0,1]:
			var game := Game.new()
			check(game.start(nation,int(item[1]),peers),"Scenario start "+nation)
			ui._close_council()
			ui.playtest_session=false
			ui.campaign=game
			ui._show_game()
			ui._refresh_campaign()
			for step: int in range(1,4):
				root.size=Vector2i(320 if step%2 else 390,740)
				await process_frame
				ui._close_council()
				ui._toggle_advisors()
				ui._choose_advisor_category("priority")
				await process_frame
				var brief: Dictionary = ui._scenario_council_brief()
				var title: String = str(brief.get("title",""))
				if lane==0:
					check(not title.is_empty() and not headlines.has(title),"Distinct scripted question "+nation+":"+str(step))
					headlines[title]=true
				var pane: Control = ui.advisor_details.find_child("ScenarioCouncilBrief",true,false)
				check(pane!=null and ui.advisor_dialog.size.x<=ui.get_viewport_rect().size.x,"Scenario opening fits mobile viewport")
				var roles: Array[String] = ui._scenario_choice_roles(brief.get("roles",[]),ui._staff_proposals())
				check(roles.size()>=2,"Two live decisions plus hold "+nation+":"+str(step))
				if roles.size()>=2 and pane!=null:
					var gold_before: int = game.economy.gold
					var snapshot: Dictionary = saver.snapshot(game)
					var hold: Button = pane.find_child("ScenarioHold",true,false)
					hold.pressed.emit()
					check(saver.snapshot(game)==snapshot,"Holding a scenario choice spends nothing")
					pane=ui.advisor_details.find_child("ScenarioCouncilBrief",true,false)
					var role: String = roles[lane]
					if step>1:
						check(ui.advisor_details.find_child("OpeningDebateReunion",true,false)!=null,"Next meeting recalls an actual command and settlement")
					if lane==1:
						var launch: Button = pane.find_child("ScenarioDebate_"+roles[0],true,false)
						launch.pressed.emit()
						ui.advisor_execute_button.pressed.emit()
						var clash: Control = ui.advisor_details.find_child("OpeningDebateExchange",true,false)
						check(clash!=null and ui.advisor_scene_step==1,"Authored exchange precedes decision "+nation)
						if clash!=null:
							var question: Button = clash.find_child("OpeningDebateEvidence",true,false)
							question.pressed.emit()
							var answer: Control = ui.advisor_details.find_child("OpeningDebateAnswer",true,false)
							check(answer!=null and answer.find_child("OpeningDebateAlternative_"+role,true,false)==null,"Evidence intervention is distinct from revision")
							var request: Button = ui.advisor_details.find_child("OpeningDebateRevise",true,false)
							request.pressed.emit()
							var alternate: Button = ui.advisor_details.find_child("OpeningDebateAlternative_"+role,true,false)
							check(alternate!=null and saver.snapshot(game)==snapshot,"Asking for alternatives does not issue orders")
							if alternate!=null:
								alternate.pressed.emit()
					var decision: Button = pane.find_child("ScenarioDecision_"+role,true,false) if lane==0 else null
					var plan: Dictionary = ui._staff_proposals()[role]
					var before: Array = game.victory.council_progress(game)["rows"]
					if decision!=null:
						decision.pressed.emit()
					check(ui.advisor_scene_step==2 and ui.advisor_terms["proposal"]==plan and saver.snapshot(game)==snapshot,"Exact reviewed proposal opens final confirmation without reselecting or spending")
					check(ui.advisor_details.find_child("CouncilGoalDecisionLink",true,false)!=null,"Goal link is visible before confirmation")
					ui.advisor_execute_button.pressed.emit()
					var entry: Dictionary = game.council_dispatches.back() if not game.council_dispatches.is_empty() else {}
					var review: Dictionary = entry.get("review",{})
					check(not review.is_empty() and review.get("goal_checked",false) and int(entry["turn"])==step,"One confirmation records a real scenario command")
					var after: Array = game.victory.council_progress(game)["rows"]
					var actual: Array = ui._council_goal_changes(before,after)
					check(actual==review.get("goals",[]),"Saved victory impact matches the authoritative evaluator")
					if role=="operations":
						check(actual.is_empty(),"Movement alone does not count as a victory gain")
					if nation=="pl" and role=="administration":
						check(actual.any(func(row):return row["name"]=="본토 상업" or row["name"]=="국가 발전 과제"),"Polish development contributes to actual victory goals")
					if int(entry.get("delta",{}).get("gold",0))<0:
						check(game.economy.gold<gold_before,"Recorded cost was actually applied")
					var reloaded := Game.new()
					check(saver.restore(reloaded,saver.snapshot(game)) and reloaded.council_dispatches==game.council_dispatches,"New victory receipt survives legacy-compatible save round trip")
					witnessed.append([lane,step,role,game.economy.gold,game.owned_count()])
				check(game.advance(),"Advance through each opening briefing")
				ui._refresh_campaign()
			check(ui._scenario_council_brief().is_empty(),"Opening guidance ends after turn three")
			ui._close_council()
		paths[nation]=witnessed
	var other := Game.new()
	other.start("ca",0,peers)
	ui.campaign=other
	check(ui._scenario_council_brief().is_empty() and ui._opening_debate_script().is_empty(),"Unaffected country keeps the regular council")
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	print("SCENARIO_BRANCHES ",JSON.stringify(paths))

func _integrated_management(ui,saver) -> void:
	var previous = ui.campaign
	var g := Game.new()
	g.start("uk",0,Game.GOALS.data.keys())
	ui.playtest_session=false
	ui.campaign=g
	ui._show_game()
	ui._refresh_campaign()
	var home: int = g.goal["home"]
	check(ui._management_port_focus().has(home) and ui._management_port_focus().size()<=3,"Management starts with home and at most two other hubs")
	var untouched: Dictionary = saver.snapshot(g)
	var developed := false
	for port: Dictionary in g.ports:
		if port["owner"]==g.side and not ui._management_port_focus().has(int(port["id"])):
			var choice: OptionButton = ui.development_region
			choice.select(1 + (int(port["region"])+1)%5)
			ui._refresh_development_ports(-1)
			developed = ui._select_managed_development(int(port["id"]))
			break
	check(developed and saver.snapshot(g)==untouched,"Secondary port remains reachable across region filters without spending")
	for width in [320,390]:
		root.size=Vector2i(width,740)
		await process_frame
		ui._open_regular_personnel()
		await process_frame
		var dialog: AcceptDialog = ui.regular_personnel_dialog
		check(is_instance_valid(dialog) and dialog.size.x<=width,"Personnel fits mobile width "+str(width))
		if is_instance_valid(dialog):
			var advisory: Control = dialog.find_child("CouncilPersonnel",true,false)
			check(advisory!=null and advisory.size.x<=width,"Finance and diplomacy appointment controls fit "+str(width)+"px")
			for rotated in [Vector2i(740,width),Vector2i(width,740)]:
				root.size = rotated
				await process_frame
				await process_frame
				var bounds := Rect2i(Vector2i.ZERO,Vector2i(ui.get_viewport_rect().size))
				check(dialog.visible and bounds.encloses(Rect2i(dialog.position,dialog.size)) and dialog.get_ok_button().is_visible_in_tree(),"Personnel window fits after rotation "+str(rotated))
			var shortlist: Control = dialog.find_child("FieldShortlist",true,false)
			check(shortlist!=null and shortlist.get_child_count()<=4 and dialog.find_child("FieldRegion",true,false)!=null,"Personnel has regional navigation and up to three candidate buttons")
			if shortlist!=null:
				for control in shortlist.get_children():
					if control is Button and not control.disabled:
						control.pressed.emit()
						break
			check(saver.snapshot(g)==untouched,"Selecting a candidate is not a posting")
			dialog.confirmed.emit()
			await process_frame
	ui._close_council()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	ui._open_advisor_role("operations")
	var plan: Dictionary = ui.advisor_terms.get("proposal",{})
	check(not plan.is_empty(),"First ordinary agenda is available")
	if not plan.is_empty():
		var projected := Budget.alternatives(g,"operations",plan)
		var alternatives: Array = ui._motion_alternatives(plan)
		for entry: Dictionary in alternatives:
			if entry["role"]=="operations":
				var alt: Dictionary = entry["proposal"]
				check(alt["fleet"]==plan["fleet"] and alt["port"]!=plan["port"] and alt==ui._first_move_offer(int(alt["fleet"]),int(alt["port"])),"Alternative destination is a legal distinct review")
		ui._proceed_advice_scene()
		if ui.advisor_scene_step==1:
			var hold: Button = ui.advisor_details.find_child("CouncilMotionHold",true,false)
			if hold!=null:
				hold.pressed.emit()
			else:
				ui._proceed_advice_scene()
		check(ui.advisor_scene_step==2 and saver.snapshot(g)==untouched,"Comparison retains a separate final confirmation")
		ui._proceed_advice_scene()
		var record: Dictionary = g.council_dispatches.back() if not g.council_dispatches.is_empty() else {}
		var review: Dictionary = record.get("review",{})
		check(not review.is_empty() and review.get("port")==plan["port"] and review.get("projected_gold")==projected["cash_due"] and record["delta"]["oil"]==-g.naval.MOVE_OIL,"Same agenda retains forecast and verified immediate movement cost")
		for resource: String in ["steel","food","oil","parts"]:
			check(review.get("projected_"+resource)==projected["resources"][resource],"Executed decision preserves original forecast for "+resource)
		var comparison: String=ui._forecast_delta(Budget.forecast(g),projected)
		check(comparison.contains("철강") and comparison.contains("식량"),"Comparisons also reveal steel and food")
		var next := Game.new()
		var snapshot: Dictionary = saver.snapshot(g)
		check(saver.restore(next,snapshot) and next.council_dispatches==g.council_dispatches,"Decision receipt round-trips in local save")
		if not g.council_dispatches.is_empty():
			snapshot["council_dispatches"][0].erase("review")
			check(saver.restore(next,snapshot) and next.council_dispatches.size()==1 and not next.council_dispatches[0].has("review"),"Old receipt without forecast remains valid")
		check(g.advance() and not g.last_council_dispatches().is_empty(),"Next meeting can join the receipt to actual settlement")
		if not g.last_council_dispatches().is_empty():
			var panel := VBoxContainer.new()
			ui.add_child(panel)
			ui._render_dispatch_comparison(panel,g.last_council_dispatches()[0],true)
			check(panel.get_children().any(func(node):return node is Label and node.text.contains("월말 자금 · 당시 예상")),"Next meeting shows forecast and actual on the same receipt")
			var materials := panel.find_child("CouncilSettledMaterials",true,false) as Label
			check(materials!=null and materials.text.contains("철강") and materials.text.contains("식량") and materials.text.contains("석유") and materials.text.contains("부품"),"Settlement displays all four recorded material forecasts")
			var actual := g.council_dispatch_settlement(int(record["turn"]))
			if materials!=null:
				for resource: String in ["steel","food","oil","parts"]:
					check(materials.text.contains(ui._tonnes(int(review["projected_"+resource]))+" → "+ui._tonnes(int(actual["after"][resource]))),"Receipt comparison uses exact dated result for "+resource)
			var legacy: Dictionary=record.duplicate(true)
			legacy["review"].erase("projected_steel")
			legacy["review"].erase("projected_food")
			var old_panel:=VBoxContainer.new()
			ui._render_dispatch_comparison(old_panel,legacy,true)
			var old_materials:=old_panel.find_child("CouncilSettledMaterials",true,false) as Label
			check(old_materials!=null and not old_materials.text.contains("철강") and not old_materials.text.contains("식량"),"Older receipts do not invent forecasts")
			old_panel.free()
			panel.queue_free()
	ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _regular_acting_debate_and_departure(ui,saver) -> void:
	var previous=ui.campaign
	var game:=Game.new()
	game.start("uk",0,["uk","de","us","jp"])
	ui.playtest_session=false
	ui.campaign=game
	ui._show_game()
	ui._refresh_campaign()
	root.size=Vector2i(390,740)
	ui._close_council()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var review: Button=ui.advisor_details.find_child("Compare_operations",true,false)
	check(review!=null,"Regular UK opens first operation")
	if review!=null:
		var original: Dictionary=saver.snapshot(game)
		review.pressed.emit()
		await process_frame
		var danger: Control=ui.advisor_details.find_child("CouncilDepartureRisk",true,false)
		var reason: Label=ui.advisor_details.find_child("CouncilDepartureExposureReason",true,false)
		var count: Label=ui.advisor_details.find_child("CouncilDepartureFleetCount",true,false)
		check(danger!=null and reason!=null and count!=null and reason.text.contains("점령이 확정되는 것은 아닙니다") and count.text.contains("1개 → 0개"),"Portsmouth departure shows exposure with accurate count before choosing")
		ui.advisor_execute_button.pressed.emit()
		await process_frame
		for staff: String in ["logistics","finance"]:
			var card: Control=ui.advisor_details.find_child("CouncilResponse_"+staff,true,false)
			var ask: Button=ui.advisor_details.find_child("AskCouncil_"+staff,true,false)
			check(card!=null and ask!=null and ask.text.contains("대행"),"Acting staff offers real review without filling a seat: "+staff)
			if ask!=null:
				ask.pressed.emit()
				await process_frame
				check(ui.advisor_details.find_child("CouncilFollowupAnswer",true,false)!=null,"Acting staff answers a follow-up: "+staff)
		ui.advisor_execute_button.pressed.emit()
		await process_frame
		var risk_at_commit: Control=ui.advisor_details.find_child("CouncilDepartureRisk",true,false)
		var immediate: Label=ui.advisor_details.find_child("CouncilOutcomeImmediate",true,false)
		var alternative: Button=ui.advisor_details.find_child("CouncilDepartureReviewAlternatives",true,false)
		check(ui.advisor_scene_step==2 and risk_at_commit!=null and immediate!=null and risk_at_commit.get_index()<immediate.get_index(),"The decision shows exposure before resource costs")
		check(alternative!=null and ui.advisor_details.find_child("CouncilOutcomeHold",true,false)!=null,"Hold and alternative review available in final decision")
		if alternative!=null:
			alternative.pressed.emit()
			await process_frame
			check(ui.advisor_scene_step==1,"Alternative button is review-only")
		check(saver.snapshot(game)==original and game.government.appointments.is_empty(),"Acting debate, follow-up and comparison do not change appointments or saves")
		game.government.appointments["logistics"]="Max Horton"
		var real: Dictionary=ui._council_review_speaker("logistics")
		check(real.get("key")=="Max Horton" and not real.get("acting",false),"Active named appointee replaces the acting staff")
	ui._close_council()
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()

func _council_quiet_and_supply(ui,saver) -> void:
	var original=ui.campaign
	var game:=Game.new()
	game.start("uk",0,["uk","de","us","jp"])
	game.turn=4
	ui.campaign=game
	ui._close_council()
	ui._show_game()
	ui._refresh_campaign()
	for w in [320,390]:
		root.size=Vector2i(w,740)
		ui._close_council()
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		await process_frame
		var reason: Label=ui.advisor_details.find_child("CouncilPriorityReason",true,false)
		check(reason!=null and reason.text.contains("이번 턴은 보류해도 됩니다") and ui.advisor_details.find_child("CouncilPriorityReview",true,false)==null,"Quiet turn does not present an optional proposal as urgent")
	var fleet: Dictionary=game.naval.fleets.filter(func(row): return row["side"]=="uk" and game.ports[int(row["port"])]["owner"]=="uk")[0]
	fleet["supply"]=45
	game.economy.resources["parts"]=20
	ui._refresh_first_turn()
	await process_frame
	var before: Dictionary=saver.snapshot(game)
	var review: Button=ui.advisor_details.find_child("CouncilPriorityReview",true,false)
	check(review!=null and review.text=="함대 보급 검토","Legal critically low supply receives one review shortcut")
	if review!=null:
		review.pressed.emit()
		check(ui.advisor_terms.get("role")=="logistics" and ui.advisor_scene_step==0 and saver.snapshot(game)==before,"Priority shortcut opens review with no spend")
	ui._close_council()
	ui.campaign=original
	ui._show_game()
	ui._refresh_campaign()
	root.size=Vector2i(360,740)

func _warning_response_choices(ui,saver) -> void:
	var original = ui.campaign
	var game:=Game.new()
	game.ai.difficulty = "easy"
	var members := ["jp","us","uk","cn","au","nl","nz","de"]
	check(game.start("jp",3,members),"Opening warning test uses a real multi-country campaign")
	Historic.apply_resources(game)
	ui.campaign = game
	ui._show_game()
	ui._refresh_campaign()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var before: Dictionary = saver.snapshot(game)
	var warnings: Array = ui._council_opening_port_warnings()
	var panel: Control = ui.advisor_details.find_child("CouncilOpeningPortWarnings",true,false)
	check(panel!=null and panel.is_visible_in_tree() and warnings.size()>3,"Opening notice lists real warnings at 360 px")
	var priority: Button=ui.advisor_details.find_child("CouncilPriorityReview",true,false)
	check(priority!=null and not warnings.is_empty(),"Opening warning has one priority review shortcut")
	if priority!=null and not warnings.is_empty():
		priority.pressed.emit()
		await process_frame
		check(ui.warning_comparison_port==int(warnings[0]["port"]) and ui.advisor_terms.is_empty() and saver.snapshot(game)==before,"Priority opens the live comparison without commanding an action")
		ui._toggle_council_warning_comparison(int(warnings[0]["port"]),game.turn)
		await process_frame
	var next: Button = ui.advisor_details.find_child("CouncilWarningNext",true,false)
	if next!=null:
		next.pressed.emit()
	check(next!=null and ui.warning_port_page==1 and saver.snapshot(game)==before,"Next warning page does not write or spend")
	ui._set_warning_port_page(-1)
	var selection: Dictionary = {}
	var index := -1
	for j in range(warnings.size()):
		var candidate: Dictionary = ui._warning_move_quote(int(warnings[j]["port"]))
		if not candidate.is_empty():
			selection = candidate
			index = j
			break
	check(not selection.is_empty(),"Fixture offers a legal transfer to a reported port")
	if not selection.is_empty():
		var id: int = selection["plan"]["port"]
		var page := floori(float(index)/3)
		ui._set_warning_port_page(page)
		var compare: Button = ui.advisor_details.find_child("CouncilWarningCompare_%d" % id,true,false)
		if compare!=null:
			compare.pressed.emit()
		check(compare!=null and ui.warning_comparison_port==id and saver.snapshot(game)==before,"Reading warning choices spends nothing")
		var oil: int = game.economy.resources["oil"]
		var gold: int = game.economy.gold
		var movement_cost: Label = ui.advisor_details.find_child("CouncilWarningMoveCost",true,false)
		var from_label: Label = ui.advisor_details.find_child("CouncilWarningOrigin",true,false)
		var defense_cost: Label = ui.advisor_details.find_child("CouncilWarningDefenseCost",true,false)
		check(movement_cost!=null and movement_cost.text.contains("200톤") and from_label!=null and from_label.text.contains(ui._port_name(selection["plan"]["origin"])) and defense_cost!=null and defense_cost.text.contains("60백만"),"Comparison names fuel, departing-port consequence, and exact fort cost")
		var hold: Button = ui.advisor_details.find_child("CouncilWarningHold_%d" % id,true,false)
		if hold!=null:
			hold.pressed.emit()
		check(hold!=null and ui.warning_comparison_port==-1 and saver.snapshot(game)==before,"Holding closes the comparison without applying a command")
		ui._toggle_council_warning_comparison(id,game.turn)
		var defend: Button = ui.advisor_details.find_child("CouncilWarningDefense_%d" % id,true,false)
		if defend!=null:
			defend.pressed.emit()
		var confirm: ConfirmationDialog = ui.spending_confirmation
		check(defend!=null and is_instance_valid(confirm) and confirm.dialog_text.contains(ui._port_name(id)) and saver.snapshot(game)==before,"Fort choice launches the normal confirmation without changing resources")
		if is_instance_valid(confirm):
			confirm.canceled.emit()
		check(saver.snapshot(game)==before,"Canceling a fort quote leaves state unchanged")
		ui._set_game_page(-1)
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		ui._set_warning_port_page(page)
		ui._toggle_council_warning_comparison(id,game.turn)
		var pick: Button = ui.advisor_details.find_child("CouncilWarningMove_%d" % id,true,false)
		if pick!=null:
			pick.pressed.emit()
		check(pick!=null and ui.advisor_scene_step==2 and ui.advisor_terms.has("warning_move") and saver.snapshot(game)==before,"Transfer opens the existing decision screen before moving or spending")
		var f: Dictionary = game.naval.find_fleet(int(selection["plan"]["fleet"]))
		var used: int = f["used"]
		f["used"] = game.turn
		var changed: Dictionary = saver.snapshot(game)
		check(not ui._execute_advice() and saver.snapshot(game)==changed,"Changed readiness rejects the pending transfer without side effects")
		f["used"] = used
		ui._choose_advisor_category("priority")
		ui._open_warning_move(selection,id,game.turn)
		check(ui._execute_advice() and f["port"]==id and game.economy.resources["oil"]==oil-2 and game.economy.gold==gold,"Explicit final transfer confirmation charges original oil cost once")
		check(not ui._execute_advice() and game.economy.resources["oil"]==oil-2,"Duplicate confirmation cannot charge twice")
	var unmodified:=Game.new()
	unmodified.ai.difficulty="easy"
	unmodified.start("jp",3,members)
	Historic.apply_resources(unmodified)
	check(unmodified.advance() and unmodified.port_month_review(unmodified.last_settlement_record())["events"].filter(func(e):return e["own"] and e["from"]=="jp").size()>2,"Independent replay confirms this UI release has no opening AI cap")
	ui._close_council()
	ui.campaign = original
	ui._show_game()
	ui._refresh_campaign()

func _opening_combination(ui,saver) -> void:
	var original = ui.campaign
	var game:=Game.new()
	game.ai.difficulty="easy"
	check(game.start("jp",2,["jp","us","uk","cn","au","nl","nz","de"]),"Combination uses a historical Japanese setup")
	Historic.apply_resources(game)
	ui.campaign=game
	ui._show_game()
	ui._refresh_campaign()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var warnings: Array = ui._council_opening_port_warnings()
	var id := -1
	var page := 0
	for ix in range(warnings.size()):
		var candidate: int = warnings[ix]["port"]
		if not ui._warning_move_quote(candidate).is_empty():
			id = candidate
			page = floori(ix/3.0)
			break
	check(id>=0,"Combination has a legal relocation leg")
	if id>=0:
		var saved: Dictionary = saver.snapshot(game)
		ui._set_warning_port_page(page)
		ui._toggle_council_warning_comparison(id,game.turn)
		var picker: OptionButton = ui.advisor_details.find_child("CouncilOpeningPartner",true,false)
		var spend: Button = ui.advisor_details.find_child("CouncilOpeningPairDefense",true,false)
		check(picker!=null and picker.item_count>1 and spend!=null and spend.disabled,"Optional second leg initially has no selected port")
		if picker!=null and picker.item_count>1 and spend!=null:
			picker.select(1)
			picker.item_selected.emit(1)
			var fort_port := int(picker.get_item_metadata(1))
			var totals: Label = ui.advisor_details.find_child("CouncilOpeningPairCost",true,false)
			check(fort_port!=id and not spend.disabled and totals!=null and totals.text.contains("60백만") and totals.text.contains("200톤") and saver.snapshot(game)==saved,"Comparison excludes the relocation destination, shows both prices and changes no state")
			spend.pressed.emit()
			var dialog: ConfirmationDialog = ui.spending_confirmation
			check(is_instance_valid(dialog) and dialog.visible and dialog.get_parent()==ui.advisor_dialog and dialog.dialog_text.contains(ui._port_name(fort_port)) and saver.snapshot(game)==saved,"Visible nested fort review names the selected distinct port and spends nothing")
			if is_instance_valid(dialog):
				dialog.canceled.emit()
			check(saver.snapshot(game)==saved,"Canceling the second leg issues neither order")
			check(ui.advisor_dialog.visible and ui.warning_comparison_port==id,"Cancel keeps the player in the same decision")
			spend.pressed.emit()
			dialog = ui.spending_confirmation
			if is_instance_valid(dialog):
				dialog.confirmed.emit()
			check(game.economy.gold==int(saved["economy"]["gold"])-60 and game.economy.resources["oil"]==saved["economy"]["resources"]["oil"] and int(game.ports[fort_port]["fort"])==1 and game.council_dispatches.size()==1,"Only the explicitly approved fort leg spends and records actual cost")
			check(ui.advisor_dialog.visible and ui.warning_comparison_port==id,"Fort execution keeps independent relocation available without changing screens")
			var move: Dictionary = ui._warning_move_quote(id)
			check(not move.is_empty(),"Second leg leaves independently legal relocation intact")
			if not move.is_empty():
				ui._open_warning_move(move,id,game.turn)
				check(ui._execute_advice() and game.economy.gold==int(saved["economy"]["gold"])-60 and game.economy.resources["oil"]==int(saved["economy"]["resources"]["oil"])-2 and game.council_dispatches.size()==2,"Separate relocation approval spends only oil and adds its own dispatch")
				check(not ui._execute_advice() and game.council_dispatches.size()==2,"Duplicated relocation confirmation does not spend or record twice")
			check(game.advance() and game.last_council_dispatches().size()==2,"Both actual orders carry into next council")
			var restored:=Game.new()
			check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(game)))),"Report round-trip uses the existing save schema")
			ui.campaign=restored
			var outcomes: PackedStringArray = ui._opening_response_results(restored.last_council_dispatches())
			check(outcomes.size()==2 and "\n".join(outcomes).contains(ui._port_name(fort_port)) and "\n".join(outcomes).contains(ui._port_name(id)),"The next council lists both actual ports and their verified monthly status")
	ui._close_council()
	ui.campaign=original
	ui._show_game()
	ui._refresh_campaign()

func _later_port_warning_and_report(ui,saver) -> void:
	var original = ui.campaign
	var game:=Game.new()
	game.ai.difficulty="easy"
	check(game.start("jp",3,["jp","us","uk","cn","au","nl","nz","de"]),"Late warning starts from historical 1942 Japan")
	game.ai.opening_capture_pacing=true
	Historic.apply_resources(game,true)
	for i in range(3):
		check(game.advance(),"Advance normally to turn four")
	check(game.turn==4 and game.ai.opening_capture_cap(game.turn)<0,"Late advice does not extend the first-three-turn AI cap")
	ui.campaign=game
	ui._show_game()
	ui._refresh_campaign()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var warnings: Array = ui._council_opening_port_warnings()
	var priority: Button = ui.advisor_details.find_child("CouncilPriorityReview",true,false)
	check(priority!=null and not warnings.is_empty(),"Uncovered ports still have a priority shortcut on turn four")
	if priority!=null and not warnings.is_empty():
		var id: int = warnings[0]["port"]
		var name: String = ui._port_name(id)
		var opening: Dictionary = saver.snapshot(game)
		priority.pressed.emit()
		await process_frame
		var panel: Control = ui.advisor_details.find_child("CouncilOpeningPortWarnings",true,false)
		var cost: Label = ui.advisor_details.find_child("CouncilWarningDefenseCost",true,false)
		var reason: Label = ui.advisor_details.find_child("CouncilPriorityReason",true,false)
		check(panel!=null and reason!=null and reason.text.contains(name) and reason.text.contains("점령 예측은 아닙니다."),"Late warning identifies the port but does not promise a result")
		check(cost!=null and cost.text.contains("60백만") and ui.warning_comparison_port==id and saver.snapshot(game)==opening,"Late comparison displays real cost without spending")
		var defense: Button = ui.advisor_details.find_child("CouncilWarningDefense_%d" % id,true,false)
		check(defense!=null and not defense.disabled,"Eligible late defense offers the existing spending confirmation")
		if defense!=null and not defense.disabled:
			defense.pressed.emit()
			var modal: ConfirmationDialog = ui.spending_confirmation
			check(is_instance_valid(modal) and modal.visible and modal.dialog_text.contains(name) and saver.snapshot(game)==opening,"Only confirmation may spend")
			if is_instance_valid(modal):
				modal.confirmed.emit()
			check(game.economy.gold==int(opening["economy"]["gold"])-60 and int(game.ports[id]["fort"])==1 and game.council_dispatches.size()==1,"Confirmed late defense charges once and writes one dispatch")
			var after_warning:Array=ui._council_opening_port_warnings().filter(func(w):return w["port"]==id)
			var still_actual:bool=id in game.current_port_alerts()
			check(after_warning.size()==(1 if still_actual else 0) and (after_warning.is_empty() or after_warning[0].get("observed",false)),"Fortified port leaves general uncovered list; actual game alert remains only if independently confirmed")
			check(game.advance(),"Late response advances to the next meeting")
			var restored:=Game.new()
			check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(game)))),"Late response round-trips through the existing save schema")
			ui.campaign=restored
			ui._show_game()
			ui._refresh_campaign()
			ui._toggle_advisors()
			ui._choose_advisor_category("priority")
			await process_frame
			var result: Label = ui.advisor_details.find_child("CouncilOpeningResponseResults",true,false)
			var warning_panel: Control = ui.advisor_details.find_child("CouncilOpeningPortWarnings",true,false)
			var changes: Array = restored.port_month_review(restored.last_settlement_record())["events"]
			var lost: bool = changes.any(func(e):return e["port"]==id and e["own"] and e["from"]==restored.side)
			var status: String = "지난 월말 상실" if lost else "현재 보유"
			check(result!=null and result.text.contains(name) and result.text.contains(status),"Next meeting shows the actual saved monthly port outcome")
			check(result!=null and (warning_panel==null or result.get_index()<warning_panel.get_parent().get_index()),"Response result sits above the full warning list")
	ui._close_council()
	ui.campaign=original
	ui._show_game()
	ui._refresh_campaign()

func _regular_victory_progress(ui,saver) -> void:
	var original = ui.campaign
	for f in [["jp",3,["jp","us","au"],"national"],["us",2,["jp","us","au"],"sea"],["uk",0,["uk","de","fr"],"survival"]]:
		var g:=Game.new()
		check(g.start(f[0],f[1],f[2],f[3]),"Ordinary campaign goal fixture "+f[3])
		ui.campaign=g
		ui._show_game()
		ui._refresh_campaign()
		ui.council_victory_expanded=false
		var before: Dictionary = saver.snapshot(g)
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		await process_frame
		var folded: Button = ui.advisor_details.find_child("CouncilVictoryToggle",true,false)
		var summary: Label = ui.advisor_details.find_child("CouncilVictorySummary",true,false)
		var progress: Dictionary = g.victory.council_progress(g)
		check(folded!=null and folded.text.contains("남은 조건 %d개" % progress["remaining"]) and summary!=null and summary.text.contains("부족"),"Initial regular overview displays remaining conditions plus a real unmet indicator")
		if folded!=null:
			folded.pressed.emit()
			await process_frame
			var panel: Control = ui.advisor_details.find_child("CouncilVictoryProgress",true,false)
			for row: Dictionary in progress["rows"]:
				var visible := panel!=null and panel.get_children().any(func(child):return child is Label and child.text==ui._regular_goal_progress_line(row))
				check(visible,"Expanded regular goal includes authoritative condition "+row["name"])
			var link: Button
			var category: String
			for key: String in ["fleets","home","foreign"]:
				link=ui.advisor_details.find_child("CouncilVictoryAgenda_"+key,true,false)
				if link!=null:
					category=key
					break
			check(link!=null,"Unmet regular goal has a relevant agenda shortcut")
			if link!=null:
				link.pressed.emit()
				check(ui.advisor_category==category and ui.advisor_terms.is_empty(),"Goal shortcut navigates without opening or executing any order")
		check(saver.snapshot(g)==before,"Opening goal and related agendas does not change the campaign")
		ui._close_council()
	ui.council_victory_expanded=false
	ui.campaign=original
	ui._show_game()
	ui._refresh_campaign()

func _opening_peace_groups_and_detail_art(ui,saver) -> void:
	var usa := Game.new()
	check(usa.start("us",0,["us","uk","pt","jp"]),"1939 USA opening contains comparable relations")
	var snapshot: Dictionary = saver.snapshot(usa)
	var first: String = ui._opening_relations(usa,1939)
	check(first.contains("평화(비교전) · 영국") and first.contains("중립 · 없음") and not first.contains("그 외 ·") and saver.snapshot(usa)==snapshot,"Peace is a distinct, read-only presentation group rather than Other")
	usa.diplomacy.change("us","pt","neutral")
	var independent: String = ui._opening_relations(usa,1939)
	check(independent.contains("중립 · 포르투갈") and independent.contains("평화(비교전) · 영국") and usa.diplomacy.relation("us","uk")=="peace","Neutral remains an independent actual relation")
	for asset: Array in [["grKountouriotis","항공 장면 삽화",true],["grPapanikolis","갑판 삽화",false]]:
		ui.ship_choice.clear()
		ui._item(ui.ship_choice,str(asset[0]),str(asset[0]))
		ui._select_value(ui.ship_choice,str(asset[0]))
		ui._refresh_ship_art()
		check(ui.ship_archive_button.visible and ui.ship_archive_button.text.contains(asset[1]),"Selected hull advertises the proper local detail")
		ui.ship_archive_button.pressed.emit()
		await process_frame
		check(ui.archive_dialog.visible and ui.archive_dialog.title.contains(asset[1]) and ui.archive_image.visible and ui.archive_image.texture.get_size()==Vector2(650,406) and ui.photo_pending.is_empty(),"The selected detail displays an actual local image without a network fetch")
		check(ui.archive_license.visible==asset[2] and not str(ui.archive_record.get("source","")).is_empty(),"Only the appropriate source and photo license are shown")
		ui.archive_dialog.hide()
	ui._refresh_campaign()

func _battle_readiness_interface(ui,saver) -> void:
	var original = ui.campaign
	var game:=Game.new()
	check(game.start("jp",2,["jp","us","uk","cn"]),"Readiness fixture opens actual 1941 campaign")
	ui.campaign = game
	ui._show_game()
	ui._refresh_campaign()
	var friendly: Array = game.naval.fleets.filter(func(f):return f["side"]=="jp")
	var enemies: Array = game.naval.fleets.filter(func(f):return f["side"]=="us")
	if friendly.size()<2 or enemies.is_empty():
		check(false,"Need two friendly fleets and an opponent")
		return
	var first: Dictionary = friendly[0]
	var alternative: Dictionary = friendly[1]
	var enemy: Dictionary = enemies[0]
	enemy["port"] = first["port"]
	ui._open_tab(0)
	ui._select_value(ui.fleet_choice,first["id"])
	ui.fleet_choice.item_selected.emit(ui.fleet_choice.selected)
	ui._open_tab(3)
	await process_frame
	check(ui.battle_fleet_choice.is_visible_in_tree() and ui._selected(ui.battle_fleet_choice,-1)==first["id"],"The battle tab displays and preserves the fleet selected from the fleet tab")
	var state: Dictionary = saver.snapshot(game)
	check(ui._selected(ui.enemy_choice,-1)==-1 and ui.battle_direct_button.disabled and ui.battle_auto_button.disabled,"Opponent selection remains explicit before action is enabled")
	if ui._select_value(ui.enemy_choice,enemy["id"]):
		ui.enemy_choice.item_selected.emit(ui.enemy_choice.selected)
	check(not ui.battle_direct_button.disabled and not ui.battle_auto_button.disabled and saver.snapshot(game)==state,"Selecting the opposing fleet enables both choices without starting combat")
	first["used"] = game.turn
	ui._refresh_campaign()
	check(ui.battle_readiness_notice.text.contains("행동 완료") and ui.battle_direct_button.disabled and ui.battle_auto_button.disabled,"Used action is explained before an attempt and the buttons are disabled")
	var changed: Dictionary = saver.snapshot(game)
	ui._start_battle()
	ui._auto_battle()
	check(saver.snapshot(game)==changed,"Legacy execution guards still block stale UI signals without fuel or state changes")
	first["used"] = 0
	var actual_supply: int = first["supply"]
	first["supply"] = 9
	ui._refresh_campaign()
	check(ui.battle_readiness_notice.text.contains("보급 부족") and ui.battle_direct_button.disabled,"Supply reason comes from the existing rule")
	first["supply"] = actual_supply
	var fuel: int = game.economy.resources["oil"]
	game.economy.resources["oil"] = 1
	ui._refresh_campaign()
	check(ui.battle_readiness_notice.text.contains("석유 부족") and ui.battle_auto_button.disabled,"Fuel reason is visible before confirmation")
	game.economy.resources["oil"] = fuel
	ui._refresh_campaign()
	ui._select_value(ui.battle_fleet_choice,alternative["id"])
	ui.battle_fleet_choice.item_selected.emit(ui.battle_fleet_choice.selected)
	check(ui._selected(ui.fleet_choice,-1)==alternative["id"] and ui._selected(ui.enemy_choice,-1)==-1,"Changing the attacker from the battle tab syncs both selectors and clears stale opponents")
	ui._open_tab(0)
	check(ui._selected(ui.fleet_choice,-1)==alternative["id"],"Going back to fleet retains the new attacker")
	ui._select_value(ui.fleet_choice,first["id"])
	ui.fleet_choice.item_selected.emit(ui.fleet_choice.selected)
	for f: Dictionary in enemies:
		var far := 0
		while game.combat.in_battle_range(first["port"],far):
			far += 1
		f["port"] = far
	ui._open_tab(3)
	check(ui.enemy_choice.disabled and ui.battle_readiness_notice.text.contains("사거리 내 교전 상대가 없습니다") and ui.battle_direct_button.disabled,"No nearby opponents produces a range message, not a misleading enabled button")
	ui.campaign = original
	ui._show_game()
	ui._refresh_campaign()

func _fleet_touch_event(point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.position = point
	event.pressed = pressed
	root.push_input(event,true)

func _fleet_swipe(point: Vector2, delta: Vector2) -> void:
	_fleet_touch_event(point,true)
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = point+delta
	event.relative = delta
	root.push_input(event,true)
	_fleet_touch_event(point+delta,false)

func _fleet_touch_scroll(ui,saver) -> void:
	var old_width := root.size
	var previous = ui.campaign
	var g:=Game.new()
	check(g.start("us",3,["us","jp","uk","au","cn","nl"]),"Fleet touch reproduces 1942 US")
	ui.campaign = g
	ui._show_game()
	ui._refresh_campaign()
	ui._open_tab(0)
	var scroller: ScrollContainer = ui.get_node("Center")
	for width: int in [320,390,430]:
		root.size=Vector2i(width,773)
		for i in range(5):
			await process_frame
		scroller.scroll_vertical=0
		await process_frame
		var before: Dictionary = saver.snapshot(g)
		var option: OptionButton = ui.fleet_choice
		var center := option.get_global_rect().get_center()
		var origin := scroller.scroll_vertical
		_fleet_swipe(center,Vector2(0,-135))
		await process_frame
		check(scroller.scroll_vertical>origin and not option.get_popup().visible,"Selector swipe scrolls without opening list "+str(width))
		scroller.scroll_vertical=0
		await process_frame
		center = option.get_global_rect().get_center()
		_fleet_touch_event(center,true)
		_fleet_touch_event(center,false)
		await process_frame
		check(option.get_popup().visible,"Fleet selector tap still opens list "+str(width))
		option.get_popup().hide()
		await process_frame
		var commands: Array[Node] = ui.fleet_touch_panel.find_children("*","Button",true,false).filter(func(node):return node.text.begins_with("이동 ·") or node.text.begins_with("점령 (") or node.text.begins_with("보급 ("))
		check(commands.size()==3,"All primary fleet actions present "+str(width))
		var hits := [0]
		var observe := func(): hits[0]+=1
		for node in commands:
			var control := node as Button
			scroller.scroll_vertical = 0
			await process_frame
			scroller.ensure_control_visible(control)
			await process_frame
			var at := control.get_global_rect().get_center()
			var former := scroller.scroll_vertical
			control.pressed.connect(observe)
			_fleet_swipe(at,Vector2(0,-120))
			await process_frame
			control.pressed.disconnect(observe)
			check(scroller.scroll_vertical>former,"Command swipe scrolls "+str(width)+control.text)
		check(hits[0]==0 and saver.snapshot(g)==before,"No command or resource mutation from any swipe "+str(width))
	root.size=old_width
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _fixed_council_jump(ui,saver) -> void:
	var previous = ui.campaign
	var original_size := root.size
	var game:=Game.new()
	check(game.start("ca",2,["ca","uk","us","de"]),"Fixed council shortcuts fixture")
	Historic.configure_regular(game)
	game.enable_staff_council()
	ui.campaign=game;ui.playtest_session=false
	ui._close_council();ui._show_game();ui._refresh_campaign()
	ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	var results:Button=ui.advisor_dialog.find_child("CouncilJumpResults",true,false)
	check(results!=null and results.disabled,"First-turn result shortcut disabled until there is a report")
	ui._close_council()
	check(game.advance(),"Actual monthly settlement available for shortcut test")
	ui._refresh_campaign()
	for width:int in [320,360,412,1280]:
		root.size=Vector2i(width,800 if width==1280 else 740)
		ui._toggle_advisors();ui._choose_advisor_category("priority")
		await process_frame
		await process_frame
		var snap:Dictionary=saver.snapshot(game)
		var quick:Control=ui.advisor_dialog.find_child("CouncilQuickSections",true,false)
		check(quick!=null and quick.is_visible_in_tree() and not ui.advisor_scroll.is_ancestor_of(quick),"Fixed accessible row outside scrolling body "+str(width))
		if quick==null:continue
		var bounds:Rect2=quick.get_global_rect()
		check(bounds.size.x>0 and bounds.position.x>=0 and bounds.end.x<=ui.advisor_dialog.size.x+2 and ui.advisor_scroll.size.y>50,"Shortcut bar fits and preserves scroll space "+str(width))
		var top:Button=quick.find_child("CouncilJumpUpper",true,false)
		var discussion:Button=quick.find_child("CouncilJumpDiscussion",true,false)
		var compare:Button=quick.find_child("CouncilJumpCompare",true,false)
		results=quick.find_child("CouncilJumpResults",true,false)
		var button_widths:=true
		for button:Button in quick.get_children():
			button_widths=button_widths and button.size.x>=44 and button.size.y>=44
		check(button_widths and not results.disabled,"Every shortcut has touch-sized target and real report "+str(width))
		var panel:Control=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
		var choices:Control=panel.find_child("NationalStoryChoices",true,false) if panel!=null else null
		var report:Control=panel.find_child("NationalStoryActual",true,false) if panel!=null else null
		check(choices!=null and (report==null or choices.get_index()<report.get_index()),"Choices above last results "+str(width))
		discussion.pressed.emit();await process_frame;await process_frame
		check(ui.advisor_scroll.scroll_vertical>0 and quick.get_global_rect().position==bounds.position,"Discussion jumps without moving fixed bar "+str(width))
		compare.pressed.emit();await process_frame;await process_frame
		var sheet:Control=ui.advisor_details.find_child("RegularCouncilComparison",true,false)
		check(sheet!=null and sheet.get_global_rect().intersects(ui.advisor_scroll.get_global_rect()) and quick.get_global_rect().position==bounds.position,"Comparison jumps to visible section "+str(width))
		results.pressed.emit();await process_frame;await process_frame
		var previous_report:Control=ui.advisor_details.find_child("CouncilLastDispatch",true,false)
		check(previous_report!=null and previous_report.get_global_rect().intersects(ui.advisor_scroll.get_global_rect()),"Last results directly visible "+str(width))
		top.pressed.emit();await process_frame;await process_frame
		var upper:Control=ui.advisor_details.find_child("RegularCouncilHeadquartersBrief",true,false)
		check(upper!=null and upper.get_global_rect().intersects(ui.advisor_scroll.get_global_rect()) and saver.snapshot(game)==snap,"Returning to upper directive spends nothing "+str(width))
		var story:Dictionary=ui._national_story_context(ui._staff_proposals())
		if not story.get("roles",[]).is_empty():
			var role:String=story["roles"][0]
			var choice:Button=panel.find_child("NationalStoryChoice_"+role,true,false)
			if choice!=null:
				choice.pressed.emit()
				check(not quick.visible and saver.snapshot(game)==snap,"Shortcuts hidden during decision and no accidental order "+str(width))
		ui._close_council()
	root.size=original_size;ui.campaign=previous;ui._show_game();ui._refresh_campaign();await process_frame

func _monthly_report_touch_scroll(ui,saver) -> void:
	var previous = ui.campaign
	var original_size := root.size
	var game := Game.new()
	check(game.start("jp",3,["us","jp","uk","au","cn","nl"]) and game.advance(),"1942 Japan month report exists")
	ui.campaign = game
	ui._show_game()
	ui._refresh_campaign()
	var scroller: ScrollContainer = ui.get_node("Center")
	var before: Dictionary = saver.snapshot(game)
	check(not ui.settlement_goods.visible and ui.settlement_brief.visible,"Short monthly summary keeps navigation nearby")
	ui.settlement_detail_button.pressed.emit()
	for width: int in [320,390,430]:
		root.size=Vector2i(width,700)
		await process_frame
		await process_frame
		scroller.scroll_vertical=0
		await process_frame
		var visible: Rect2 = ui.settlement_panel.get_global_rect().intersection(scroller.get_global_rect())
		check(visible.size.y>100,"Monthly report starts on screen "+str(width))
		var origin := scroller.scroll_vertical
		var point := Vector2(visible.get_center().x,visible.position.y+minf(170,visible.size.y*0.7))
		_fleet_swipe(point,Vector2(0,-120))
		await process_frame
		check(scroller.scroll_vertical>origin,"Monthly report text drags the campaign at "+str(width))
		check(saver.snapshot(game)==before,"Monthly report gesture issues no order "+str(width))
	root.size=original_size
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _tap_or_drag(handler: Control, at: Vector2, end: Vector2, cancel: bool, with_drag: bool=false) -> void:
	var press := InputEventScreenTouch.new()
	press.index=0
	press.position=at
	press.pressed=true
	handler._input(press)
	if with_drag:
		var drag := InputEventScreenDrag.new()
		drag.index=0
		drag.position=end
		drag.relative=end-at
		handler._input(drag)
	var release := InputEventScreenTouch.new()
	release.index=0
	release.position=end
	release.pressed=false
	release.canceled=cancel
	handler._input(release)

func _workspace_and_foreign_input(ui,saver) -> void:
	var restore = ui.campaign
	var original_size := root.size
	var game := Game.new()
	check(game.start("jp",3,["us","jp","uk","au","cn","nl"]),"Opponent-case and touch fixture starts")
	ui.campaign=game
	ui._show_game()
	ui._refresh_campaign()
	var outer: ScrollContainer=ui.get_node("Center")
	for width: int in [320,390,430]:
		root.size=Vector2i(width,740)
		for page: int in [1,2]:
			ui._open_tab(page)
			await process_frame
			await process_frame
			outer.scroll_vertical=0
			var body: Control=ui.tabs.get_tab_control(page)
			var area: Rect2=body.get_global_rect().intersection(outer.get_global_rect())
			var at:=Vector2(area.get_center().x,area.position.y+clampf(area.size.y*0.4,15,200))
			var before: Dictionary=saver.snapshot(game)
			_tap_or_drag(ui,at,at+Vector2(0,-130),false,true)
			check(outer.scroll_vertical>0 and saver.snapshot(game)==before,"Mobile workspace drags without orders "+str([width,page]))
	ui._open_tab(1)
	await process_frame
	outer.ensure_control_visible(ui.trade_quantity)
	await process_frame
	var spin := InputEventScreenTouch.new()
	spin.index=1
	spin.pressed=true
	spin.position=ui.trade_quantity.get_global_rect().get_center()
	check(not ui._handle_fleet_touch(spin),"Trade quantity retains native mobile input")
	ui._return_to_chart()
	await process_frame
	ui._toggle_advisors()
	ui._choose_advisor_category("foreign")
	await process_frame
	await process_frame
	var inner: ScrollContainer=ui.advisor_scroll
	var at: Vector2=inner.get_global_rect().get_center()
	inner.scroll_vertical=0
	_tap_or_drag(inner,at,at+Vector2(0,-120),true)
	check(inner.scroll_vertical==0,"Cancelled council touch neither scrolls nor commits")
	_tap_or_drag(inner,at,at+Vector2(0,-120),false,true)
	check(inner.scroll_vertical>0,"Normal council drag still scrolls")
	var selector: OptionButton=ui.advisor_details.find_child("ForeignCouncilPartner",true,false)
	check(selector!=null,"Foreign partner filter remains available")
	if selector!=null:
		inner.ensure_control_visible(selector)
		await process_frame
		var select_at:=selector.get_global_rect().get_center()
		_tap_or_drag(inner,select_at,select_at,false)
		await process_frame
		check(selector.get_popup().visible,"Touch opens OptionButton's real popup")
		selector.get_popup().hide()
		await process_frame
	var before_navigation: Dictionary=saver.snapshot(game)
	var peer: String=ui.foreign_council_partner
	var saved_scroll: int=inner.scroll_vertical
	ui._open_council_workspace("diplomacy",{"target":peer})
	check(ui.active_game_page==2 and ui.council_resume_button.visible and ui._selected(ui.partner_choice,"")==peer and not ui.advisor_dialog.visible,"Council opens selected partner in foreign affairs")
	ui._resume_council_workspace()
	await process_frame
	await process_frame
	check(ui.advisor_dialog.visible and ui.advisor_category=="foreign" and ui.foreign_council_partner==peer and absi(inner.scroll_vertical-saved_scroll)<=2,"Returning restores foreign agenda, partner and scroll")
	check(saver.snapshot(game)==before_navigation,"Opening screens and returning executes no commands")
	ui._close_council()
	ui._toggle_advisors()
	ui._choose_advisor_category("home")
	ui._open_advisor_role("finance",ui._finance_offer())
	ui.advisor_scene_step=2
	ui._refresh_first_turn()
	await process_frame
	check(ui.advisor_details.find_child("CouncilWorkContext",true,false)!=null,"Decision exposes related workspace")
	var proposal: Dictionary=ui.advisor_terms["proposal"].duplicate(true)
	ui._open_council_workspace("finance",proposal)
	ui._resume_council_workspace()
	await process_frame
	check(ui.advisor_terms.get("proposal",{})==proposal and ui.advisor_scene_step==1,"Unchanged decision returns to review, not directly to execute")
	ui._open_council_workspace("finance",proposal)
	game.economy.gold-=1
	ui._resume_council_workspace()
	await process_frame
	check(ui.advisor_terms.is_empty(),"Changed resources never restore stale ready-to-execute terms")
	var report_game := Game.new()
	check(report_game.start("us",3,["us","jp","uk","au","cn","nl"]),"Diplomatic follow-up fixture starts")
	ui.campaign=report_game
	var origin: int=int(report_game.goal["home"])
	var dest: int=report_game.ports.find_custom(func(x):return x["owner"]=="au")
	var relation: String=report_game.diplomacy.relation("us","au")
	check(report_game.trade.add_route("us","au","oil",4,"buy",origin,dest,report_game.ports,report_game.diplomacy),"Adviser fixture uses an actual eligible contract")
	report_game.record_foreign_council_action("au","oil",relation,{"origin":origin,"destination":dest,"quantity":4})
	check(report_game.trade.toggle_route(0) and report_game.advance(),"Paused contract produces a real next-month shortfall")
	if report_game.foreign_council_cases.get("au",{}).get("receipt",{}).get("amount",-1)==0:
		var review: Dictionary=ui._council_diplomatic_followup("diplomacy",{"target":"au","action":"treaty"},{"skill":"economy"})
		check(review.get("line","").contains("대체 공급처") and review.get("stance","")=="조건부","Real prior supply shortfall changes diplomatic advice")
		check(ui._council_diplomatic_followup("diplomacy",{"target":"nl","action":"treaty"},{"skill":"economy"}).is_empty(),"Other country does not inherit an unrelated diplomatic result")
	else:
		check(false,"Expected a dated foreign case")
	ui._close_council()
	root.size=original_size
	ui.campaign=restore
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _council_adviser_evidence(ui,saver) -> void:
	var previous = ui.campaign
	var g := Game.new()
	check(g.start("us",3,["us","jp","uk","au","cn","nl"]),"1942 US advice fixture")
	ui.campaign = g
	var cash := int(g.economy.gold)
	var plan := {"action":"reserve","reserve":450}
	var nimitz := {"key":"Chester Nimitz"}
	var first: Dictionary = ui._council_personal_judgment("finance",plan,nimitz)
	check(not first.is_empty() and int(g.economy.gold)==cash,"An opinion is not an order")
	var other: Dictionary = ui._council_personal_judgment("finance",plan,{"key":"Ernest King"})
	check(not other.is_empty() and first.get("stance")!=other.get("stance"),"Two named advisers give different advice in the same conditions")
	var reserved := {"expected":"실제 목표","role":"finance","advice":{"person":nimitz["key"],"kind":"reserve","target":50000}}
	g.trade.cash_reserve = 50000
	g.record_council_dispatch("예비금","설정 완료",g.monthly_snapshot(),reserved)
	check(g.advance(),"First decision reaches settlement")
	var result: Dictionary = g.council_advice_record(nimitz["key"],"finance")
	check(result["last"]=="missed" and result["score"]==-1,"Unmet reserve enters only the proposing adviser’s record")
	var renewed: Dictionary = ui._council_personal_judgment("finance",plan,nimitz)
	check(str(renewed.get("line","")).contains("목표에 못 미쳤습니다"),"Subsequent dialogue uses the resolved outcome")
	check(g.council_advice_record("Ernest King","finance")["last"]=="","A successor does not inherit the previous holder’s record")
	var restored = Game.new()
	check(saver.restore(restored,saver.snapshot(g)) and restored.council_advice_record(nimitz["key"],"finance")==result,"Optional evidence survives save/restore")
	var report: Array = g.council_dispatches.duplicate(true)
	for row: Dictionary in report:
		row["review"].erase("advice")
	restored.restore_council_dispatches(report)
	check(restored.council_advice_record(nimitz["key"],"finance")["last"]=="","Legacy reports do not make up performance")
	var response := {"role":"finance","stance":"찬성","line":"조건은 충족합니다."}
	var revised: Dictionary = ui._council_recorded_reaction(response,nimitz)
	check(revised["stance"]=="조건부" and revised["line"].contains("목표에 못 미쳤습니다"),"Actual prior failure changes the same adviser's later endorsement")
	check(ui._council_recorded_reaction(response,{"key":"Ernest King"})==response and ui._council_recorded_reaction(response,{"acting":true})==response,"New adviser and acting office do not inherit individual evidence")
	check(response["stance"]=="찬성","Review does not modify original response")
	var opposition:=response.duplicate()
	opposition["stance"]="반대"
	check(ui._council_recorded_reaction(opposition,nimitz)["stance"]=="반대","Past outcome never overrides a current material objection")
	g.record_council_dispatch("두 번째 예비금","설정 완료",g.monthly_snapshot(),reserved)
	check(g.previous_office_dispatches("finance").size()==1,"Current decision cannot become prior performance prematurely")
	check(g.advance(),"Second real settlement")
	var records:=g.previous_office_dispatches("finance")
	check(records.size()==2 and records[0]["turn"]==2 and records[1]["turn"]==1,"Office retains two distinct settled decisions in order")
	records[0]["title"]="변조"
	check(g.previous_office_dispatch("finance")["title"]=="두 번째 예비금","History view cannot modify campaign records")
	var unchanged: Dictionary=saver.snapshot(g)
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(unchanged))) and restored.previous_office_dispatches("finance")==g.previous_office_dispatches("finance"),"Multiple reports survive save/load")
	ui._render_council_office_memory("finance",{"key":"Chester Nimitz","name":"니미츠","civilian":false})
	var memory:=ui.advisor_details.find_child("CouncilOfficeMemory",true,false) as Control
	check(memory!=null and memory.find_child("CouncilOfficeTrust",true,false)!=null and memory.find_child("CouncilOfficePreviousResults",true,false)!=null,"Current trust and older verified decisions appear together")
	if memory!=null:
		check(not memory.find_children("*","TextureRect",true,false).is_empty(),"Named adviser portrait renders without runtime errors")
		memory.free()
	ui._render_council_office_memory("finance",{"key":"Ernest King","name":"킹","civilian":false})
	var successor:=ui.advisor_details.find_child("CouncilOfficeMemory",true,false) as Control
	check(successor!=null and successor.find_child("CouncilOfficeTrust",true,false)==null and successor.find_child("CouncilOfficePreviousResults",true,false)!=null,"Successor sees office history without inheriting trust")
	if successor!=null:
		check(not successor.find_children("*","TextureRect",true,false).is_empty(),"Successor portrait renders without runtime errors")
		successor.free()
	check(saver.snapshot(g)==unchanged,"Reading office history and changing speaker does not spend or change trust")
	ui.campaign=previous

func _ordinary_reserve_commitment(ui,saver) -> void:
	var previous = ui.campaign
	for case: String in ["met","setting_short","cash_short"]:
		var expected := "met" if case=="met" else "missed"
		var target := 99999 if case=="cash_short" else 110
		var g := Game.new()
		check(g.start("us",3,["us","jp","uk","au","cn","nl"]),"Ordinary reserve pledge fixture starts")
		ui.campaign = g
		var author := "Chester Nimitz"
		var pledge := {"expected":"월말 검증","role":"finance","advice":{"person":author,"kind":"reserve","target":target,"pledged":true}}
		g.record_council_dispatch("예비금 약속","설정 완료",g.monthly_snapshot(),pledge)
		g.record_council_dispatch("중복 주문","같은 달",g.monthly_snapshot(),pledge)
		check(g.council_dispatches.filter(func(row):return row.get("review",{}).get("advice",{}).get("pledged",false)).size()==1,"A second reserve order cannot duplicate the explicit promise")
		for i in range(9):
			g.record_council_dispatch("일반 명령 "+str(i),"확인",g.monthly_snapshot())
		check(g.council_dispatches.size()==11 and g.has_council_reserve_commitment(),"All receipts and the one live promise survive beyond the compact view")
		var pending = Game.new()
		check(saver.restore(pending,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and pending.has_council_reserve_commitment(),"Unsettled promise survives a save/reload")
		pending.trade.cash_reserve = target if case!="setting_short" else 90
		check(pending.advance(),"Saved pledge gets actual monthly settlement")
		ui.campaign = pending
		var saved: Dictionary = {}
		for row: Dictionary in pending.last_council_dispatches():
			if row.get("review",{}).get("advice",{}).get("pledged",false):
				saved = row
				break
		var evidence: Dictionary = saved.get("review",{}).get("advice",{})
		check(evidence.get("outcome")==expected and evidence.has("settled_reserve") and evidence.has("settled_cash"),"Actual reserve and funds yield "+expected)
		check(pending.council_advice_record(author,"finance")["last"]==expected and pending.council_advice_record("Ernest King","finance")["last"]=="","Only the original adviser receives the promise result")
		var panel := VBoxContainer.new()
		ui._render_dispatch_comparison(panel,saved,true)
		var expected_label := "예비금 약속 이행" if expected=="met" else "예비금 약속 미이행"
		check(panel.get_children().any(func(c):return c is Label and c.text.contains(expected_label)),"Next meeting explicitly reports fulfillment")
		panel.free()
		var followup := VBoxContainer.new()
		var before_review := JSON.stringify(saver.snapshot(pending))
		ui._render_reserve_followup(followup,ui._staff_proposals())
		var recovery := followup.find_child("CouncilReserveFollowup",true,false)
		check((recovery!=null)==(expected=="missed"),"Only a missed ordinary commitment has a follow-up")
		if recovery!=null:
			var shortage := "실제 자금은" if case=="cash_short" else "예비금 설정이"
			check(recovery.get_children().any(func(c):return c is Label and c.text.contains(shortage)),"Follow-up explains the measured cause: "+case)
			var art := recovery.find_child("CouncilReserveFollowupArt",true,false) as TextureRect
			var illustration := "reserve-review-treasury.webp" if case=="cash_short" else "reserve-review-harbor.webp"
			check(art!=null and art.texture!=null and art.texture.resource_path.ends_with(illustration) and art.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Measured shortage chooses its own illustration without intercepting touch scroll")
			check(recovery.get_children().any(func(c):return c is Label and c.text.contains("추가 집행 없이")),"Follow-up compares real decisions against holding")
		check(before_review==JSON.stringify(saver.snapshot(pending)),"Viewing follow-up never changes the campaign")
		followup.free()
		var restored := Game.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(pending)))) and restored.council_dispatches==pending.council_dispatches,"Settled promise evidence stays compatible on reload")
	ui.campaign=previous

func _council_adviser_offices(ui,saver) -> void:
	var old = ui.campaign
	var g := Game.new()
	check(g.start("us",3,["us","jp","uk","au","cn","nl"]),"Named policy campaign starts")
	ui.campaign = g
	var original: Dictionary = saver.snapshot(g)
	check(saver.restore(Game.new(),original),"Legacy save with no added seats or performance history still restores")
	check(g.government.assign(g,"Chester Nimitz","diplomacy"),"An ordinary campaign can appoint a named diplomacy adviser")
	check(not g.government.assign(g,"Ernest King","finance"),"Advisory offices respect the central appointment limit")
	check(g.government.bonus(g,"diplomacy")==0 and g.government.bonus(g,"finance")==0,"Adding advisory seats does not change operational bonuses")
	var offer := {"target":"au","action":"treaty"}
	check(ui._council_speaker("diplomacy",offer)["key"]=="Chester Nimitz","Appointed historical person appears as the speaker")
	var cash: int = g.economy.gold
	check(not ui._council_personal_judgment("diplomacy",offer,ui._council_speaker("diplomacy",offer)).is_empty() and g.economy.gold==cash,"First diplomatic advice is not silent and does not execute a policy")
	check(g.government.treaty(g,"au") and g.economy.gold==cash-30,"Executed treaty still charges exactly the existing cost")
	g.record_council_dispatch("통상협정","체결",g.monthly_snapshot(),{"expected":"합의 유지 확인","role":"diplomacy","advice":{"person":"Chester Nimitz","kind":"treaty","partner":"au"}})
	check(g.advance() and g.council_advice_record("Chester Nimitz","diplomacy")["last"]=="met","Actual first monthly result is credited to its proposer")
	check(g.government.assign(g,"Ernest King","diplomacy"),"A new turn permits a successor")
	check(g.council_advice_record("Ernest King","diplomacy")["last"]=="","A successor does not inherit the original adviser's result")
	g.record_council_dispatch("합의 점검","기존 협정 점검",g.monthly_snapshot(),{"expected":"유지 확인","role":"diplomacy","advice":{"person":"Ernest King","kind":"treaty","partner":"au"}})
	g.government.treaties.erase("au")
	check(g.advance() and g.council_advice_record("Ernest King","diplomacy")["last"]=="missed","A lost agreement has a negative recorded outcome")
	check(g.government.assign(g,"Chester Nimitz","finance"),"Finance seat can be filled without giving both people one record")
	for month in range(3):
		check(g.advance(),"Council follow-up crosses report retention window")
	check(g.council_reputation["diplomacy"]["Chester Nimitz"]["score"]==1 and g.council_advice_record("Ernest King","diplomacy")["score"]==-1,"Settled results persist with their own author and are not double-counted")
	var saved: Dictionary = saver.snapshot(g)
	var loaded := Game.new()
	check(saver.restore(loaded,saved) and loaded.government.appointments==g.government.appointments and loaded.council_reputation==g.council_reputation,"New seats and archived reputation round-trip in the same save format")
	ui.campaign=old

func _advice_limits() -> void:
	for positive in [true,false]:
		var game := Game.new()
		check(game.start("us",3,["us","jp","uk","au","cn","nl"]),"Reputation limit fixture")
		for month in range(7):
			if month<4:
				var target := 50 if (month<3)==positive else 50000
				game.trade.cash_reserve = target
				game.record_council_dispatch("예비금","설정",game.monthly_snapshot(),{"expected":"목표","role":"finance","advice":{"person":"Ernest King","kind":"reserve","target":target}})
			check(game.advance(),"Advance across reputation archive boundary")
			if month>=3:
				check(game.council_advice_record("Ernest King","finance")["score"]==(1 if positive else -1),"Reversal applies immediately and does not drift as reports expire")

func _battle_board(ui) -> void:
	ui._open_tab(3)
	var own: Dictionary = ui.campaign.naval.fleets.filter(func(f):return f["side"]=="uk")[0]
	var enemy: Dictionary = ui.campaign.naval.fleets.filter(func(f):return f["side"]=="de")[0]
	enemy["port"] = own["port"]
	ui._apply_battle(int(own["id"]),int(enemy["id"]),"balanced")
	await process_frame
	check(ui.campaign.battle_active and ui.battle_grid.get_child_count()==144,"Actual battle UI opens all 144 board cells")
	if not ui.campaign.battle_active:
		return
	var tactical = ui.campaign.tactical
	var live: Array = tactical.units.values().filter(func(u):return int(u["hp"])>0)
	check(ui.battle_grid.find_children("HullMeter","ColorRect",true,false).size()==live.size(),"Every live allied and enemy unit has a hull meter")
	var own_id: String = own["ships"][0]
	var unit: Dictionary = tactical.units[own_id]
	var cell: Vector2i = unit["cell"]
	ui.battle_grid.get_child(cell.y*12+cell.x).pressed.emit()
	await process_frame
	check(ui.selected_unit==own_id,"Player can select the allied board tile")
	var next := cell + Vector2i.RIGHT
	var button: Button = ui.battle_grid.get_child(next.y*12+next.x)
	check(button.text=="+","Reachable tile is indicated before spending a movement")
	button.pressed.emit()
	await process_frame
	check(unit["cell"]==next and tactical.points==2,"Clicking highlighted cell moves the selected unit once")
	check((ui.battle_log_dialog==null or not ui.battle_log_dialog.visible) and ui.battle_status.text.contains("최근 기록"),"Current event shown without forcing log open")
	ui.battle_log_toggle.pressed.emit()
	ui._end_phase()
	await process_frame
	check(ui.battle_log.is_visible_in_tree() and ui.battle_log.text.contains("1라운드") and ui.battle_log.text.contains("이동"),"Expanded history survives event updates")
	for width: int in [320,390,1280]:
		root.size=Vector2i(width,800)
		ui._responsive_layout()
		await process_frame
		await process_frame
		var tile: Button = ui.battle_grid.get_child(next.y*12+next.x)
		var meter: ColorRect = tile.get_node("HullMeter")
		check(meter.size.y>=4 and Rect2(Vector2.ZERO,tile.size).encloses(meter.get_rect()),"Hull meter remains within tile "+str(width))
	check(ui.battle_log_toggle.text.contains("접기"),"Full history can be folded")
	ui.battle_log_toggle.pressed.emit()
	check(not ui.battle_log_dialog.visible,"Closing history restores compact board")
	for i in range(126):
		tactical.round_number=40+i
		tactical._remember({"type":"hold"})
	check(tactical.history_events.size()==120 and tactical.history_events[0]["round"]==46 and tactical.recent_events.size()==12 and tactical.history_omitted>0,"Long encounters retain a bounded 120 records while quick HUD stays compact")
	ui._paint_battle()
	ui.battle_log_toggle.pressed.emit()
	for i in range(3):
		await process_frame
	check(ui.battle_log_summary.text.contains("생략") and ui.battle_log.text.contains("46라운드") and ui.battle_log.text.contains("165라운드"),"Full history displays oldest retained, newest and omitted count")
	var bar: VScrollBar = ui.battle_log_scroll.get_v_scroll_bar()
	check(bar.max_value>bar.page and ui.battle_log_scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED,"Long battle history scrolls vertically without clipping sideways")
	var log_button: Button = ui.battle_log_close_button
	check(log_button.is_visible_in_tree() and log_button.size.y>=44 and log_button.get_global_rect().position.y>=ui.battle_log_scroll.get_global_rect().end.y-1,"Always reachable touch-size close outside the scroll")
	check(Vector2(ui.battle_log_dialog.size).x>=200 and ui.battle_log_dialog.size.y<=ui.get_viewport_rect().size.y-24,"History dialog keeps readable width and stays within viewport")
	log_button.pressed.emit()
	ui._complete_tactical_battle(true)
	check(ui.battle_result.visible and ui.battle_result.text.contains("후퇴"),"Published retreat result is unchanged")
	check(ui.battle_result.text.contains("마지막 기록") and ui.battle_result.text.contains("165라운드"),"Retreat exposes actual retained game log without requiring a separate popup")
	check(ui.battle_result.text.contains(ui._port_name(int(own["port"]))) and ui.battle_result.text.contains("현재 소유"),"Actual tactical retreat names the engagement port and current ownership")
	check(ui.battle_log_result_button.visible,"Result links back to completed battle history")
	ui.battle_log_result_button.pressed.emit()
	check(ui.battle_log_dialog.visible and ui.battle_log.text.contains("46라운드"),"Post-battle reopening keeps current engagement's initial retained records")
	ui._close_battle_log()
	var blank = tactical.get_script().new()
	check(blank.setup(own,enemy,ui.campaign.naval.ships) and blank.history_events.is_empty() and blank.recent_events.is_empty() and blank.history_omitted==0,"A new tactical engagement has no earlier history")

func _press_council_enter(window: Window, code: Key = KEY_ENTER, echo_only: bool = false) -> void:
	var press := InputEventKey.new()
	press.keycode = code
	press.pressed = true
	press.echo = echo_only
	window.push_input(press)
	if not echo_only:
		var release := InputEventKey.new()
		release.keycode = code
		window.push_input(release)

func _ordinary_counteroffer(ui,saver) -> void:
	var battle_fixture = ui.campaign
	var game:=Game.new()
	game.start("uk",0,["uk","de","us","jp"])
	ui.campaign = game
	ui._show_game()
	ui._refresh_campaign()
	game.government.appointments["logistics"] = "Dudley Pound"
	for fleet: Dictionary in game.naval.fleets:
		if fleet["side"]=="uk":
			fleet["supply"] = 70
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var origin: Dictionary = ui._staff_proposals().get("operations",{})
	if not origin.is_empty():
		var initial_order: Dictionary = saver.snapshot(game)
		ui._open_advisor_role("operations")
		check(not ui.advisor_repeat_button.is_visible_in_tree(),"First review must not offer a shortcut")
		_press_council_enter(ui.advisor_dialog)
		check(ui.advisor_scene_step==1 and saver.snapshot(game)==initial_order,"Enter opens the first discussion without spending")
		_press_council_enter(ui.advisor_dialog,KEY_ENTER,true)
		check(ui.advisor_scene_step==1 and saver.snapshot(game)==initial_order,"Holding Enter does not advance a second stage")
		_press_council_enter(ui.advisor_dialog,KEY_KP_ENTER)
		check(ui.advisor_scene_step==2 and saver.snapshot(game)==initial_order,"Keypad Enter reaches decision with no execution")
		ui.advisor_execute_button.grab_focus()
		_press_council_enter(ui.advisor_dialog)
		check(ui.advisor_scene_step==2 and saver.snapshot(game)==initial_order,"Enter on the focused execute button does not execute")
		ui.advisor_execute_button.release_focus()
		ui._choose_advisor_category("priority")
		ui._open_advisor_role("operations")
		var reread: Button = ui.advisor_repeat_button
		check(reread.is_visible_in_tree() and ui.advisor_rehear_button.is_visible_in_tree() and not ui.advisor_scroll.is_ancestor_of(reread),"Same offer has two choices in the fixed footer, outside the scrolling body")
		check(not ui.advisor_execute_button.is_visible_in_tree(),"The duplicated primary action is hidden while the fixed pair is visible")
		await process_frame
		var footer := reread.get_parent() as Control
		check(footer.get_rect().end.x<=ui.advisor_dialog.size.x and reread.size.x>48 and ui.advisor_rehear_button.size.x>48,"Both footer buttons fit in narrow layout")
		if reread.is_visible_in_tree():
			var guarded: Dictionary = ui._council_repeat_terms()
			var epoch: int = ui.advisor_review_epoch
			var old_oil: int = game.economy.resources["oil"]
			game.economy.resources["oil"] = old_oil+2
			var changed_oil: Dictionary = saver.snapshot(game)
			ui._reopen_read_council_decision(guarded,epoch)
			check(ui.advisor_scene_step==0 and saver.snapshot(game)==changed_oil,"A changed balance invalidates the previously offered shortcut")
			game.economy.resources["oil"] = old_oil
			ui._choose_advisor_category("priority")
			ui._open_advisor_role("operations")
			ui._reopen_read_council_decision(guarded,epoch)
			check(ui.advisor_scene_step==0,"An old button cannot advance a reopened review")
			check(reread.is_visible_in_tree(),"Unchanged restored quote offers the current footer")
			if reread.is_visible_in_tree():
				_press_council_enter(ui.advisor_dialog)
				check(ui.advisor_scene_step==2 and saver.snapshot(game)==initial_order and ui.advisor_execute_button.text=="확정하고 집행","Revisit Enter opens final decision without applying an order")
				ui._go_back_to_council_discussion()
				check(ui.advisor_scene_step==1 and saver.snapshot(game)==initial_order,"Returning to debate from the shortcut is free")
				ui._choose_advisor_category("priority")
				ui._open_advisor_role("operations")
				ui.advisor_rehear_button.pressed.emit()
				check(ui.advisor_scene_step==1 and saver.snapshot(game)==initial_order,"The adjacent button retains full discussion replay")
				ui._choose_advisor_category("priority")
				ui._open_advisor_role("operations")
				reread.pressed.emit()
				check(ui.advisor_scene_step==2 and saver.snapshot(game)==initial_order,"Tapping the separate footer shortcut also does not spend")
		ui._choose_advisor_category("priority")

	check(not origin.is_empty() and not ui.playtest_session,"Ordinary campaign has a legal proposal")
	if origin.is_empty():
		return
	var fleet: Dictionary = game.naval.find_fleet(int(origin["fleet"]))
	var mooring: int = fleet["port"]
	var before: Dictionary = saver.snapshot(game)
	ui._open_advisor_role("operations")
	ui._proceed_advice_scene()
	await process_frame
	check(ui.advisor_scene_step==1 and ui.advisor_details.find_child("CouncilMotion_logistics",true,false)!=null,"Ordinary debate exposes player counteroffer on the same fleet")
	var question: Button = ui.advisor_details.find_child("AskCouncil_logistics",true,false)
	check(question!=null,"An appointed staff member offers follow-up")
	var original_width:Vector2i = root.size
	root.size = Vector2i(740,320)
	for i in range(3):
		await process_frame
	var heard := ""
	if question!=null:
		check(question.custom_minimum_size.y>=44 and question.get_parent()!=ui.advisor_details,"Follow-up sits in the speaker card and has a touch-sized target")
		ui.advisor_scroll.ensure_control_visible(question)
		await process_frame
		question.pressed.emit()
		for i in range(5):
			await process_frame
		heard = str(ui.advisor_terms.get("followup_reason",""))
		var answer: Control = ui.advisor_details.find_child("CouncilFollowupAnswer",true,false)
		check(ui.advisor_terms["followup_officer"]=="logistics" and not heard.is_empty(),"Follow-up opens without changing the proposal")
		check(answer!=null and ui.advisor_scroll.get_global_rect().intersects(answer.get_global_rect()),"Short landscape view brings the answer into view")
		check(saver.snapshot(game)==before,"Reading the answer never spends or changes the game")
	ui._proceed_advice_scene()
	await process_frame
	var shown_reason: Label = ui.advisor_details.find_child("CouncilDecisionHeardReason",true,false)
	check(shown_reason!=null and not heard.is_empty() and shown_reason.text==heard,"Decision repeats the actual heard reason")
	root.size=original_width
	await process_frame
	var back: Button = ui.advisor_details.find_child("CouncilReturnToDebate",true,false)
	var compare: Label = ui.advisor_details.find_child("CouncilDecisionBalances",true,false)
	check(back!=null and compare!=null and compare.text.contains("→"),"Decision compares remaining resources and offers a route back")
	var outcome: Control=ui.advisor_details.find_child("CouncilOutcomeSummary",true,false)
	var immediate: Label=ui.advisor_details.find_child("CouncilOutcomeImmediate",true,false)
	var hold: Label=ui.advisor_details.find_child("CouncilOutcomeHold",true,false)
	check(outcome!=null and outcome.get_parent().get_index()==0 and immediate!=null and immediate.text.contains("석유") and hold!=null and hold.text.contains("현재 항구") and compare.get_parent()==outcome,"Opening decision separates immediate result, hold, and forecast above the replay controls")
	check(saver.snapshot(game)==before,"Reading split decision outcomes changes no campaign state")
	if back!=null:
		back.pressed.emit()
		await process_frame
	var offers: Array = ui._motion_alternatives(origin)
	var supply: Array = offers.filter(func(plan):return plan["role"]=="logistics")
	check(supply.size()==1 and ui.advisor_scene_step==1,"A same-fleet supply counteroffer is legal")
	if supply.size()==1 and ui.advisor_scene_step==1:
		ui._choose_motion_alternative(supply[0],true,"본거지에 남겨 보급부터")
		await process_frame
		check(ui.advisor_terms["proposal"]==supply[0]["proposal"] and ui.advisor_terms["motion_origin"]["proposal"]==origin and ui.advisor_terms["motion_note"].contains("본거지"),"Alternative is not replaced with the generic supply order")
		check(saver.snapshot(game)==before,"Viewing evidence or proposing a counteroffer changes no campaign state")
		ui._proceed_advice_scene()
		check(ui._execute_advice() and int(fleet["port"])==mooring and int(fleet["supply"])>70 and game.economy.resources["oil"]==before["economy"]["resources"]["oil"] and game.economy.resources["parts"]==before["economy"]["resources"]["parts"]-2,"Only explicitly chosen supply order runs; movement and oil remain untouched")
		check(game.council_dispatches.size()==1 and game.council_dispatches[0]["delta"].get("parts",0)==-2,"Ordinary council execution leaves one actual dispatch")
		var latest: Control=ui.advisor_details.find_child("CouncilLatestReceipt",true,false)
		var effect: Label=ui.advisor_details.find_child("CouncilLatestReceiptEffect",true,false)
		check(latest!=null and latest.get_parent().get_index()==0 and effect!=null and effect.text.contains("부품 -200톤") and not effect.text.contains("예상"),"After explicit execution the same top area shows actual spending, not a forecast")
		ui._choose_advisor_category("priority")
		await process_frame
		var current_dispatch = ui.advisor_details.find_child("CurrentCouncilDispatch",true,false)
		var display_text := ""
		if current_dispatch!=null:
			display_text = "\n".join(Array(current_dispatch.find_children("*","Label",true,false)).map(func(label):return label.text))
		check(current_dispatch!=null and current_dispatch.is_visible_in_tree() and display_text.contains("부품 -200톤"),"Same-turn committed cost is visible on mobile immediately")
		var saved_execution: Dictionary = saver.snapshot(game)
		var reloaded := Game.new()
		check(saver.restore(reloaded,JSON.parse_string(JSON.stringify(saved_execution))) and reloaded.council_dispatches==game.council_dispatches,
			"Receipt follows existing save data, without a schema change")
		check(game.advance(),"Ordinary game reaches next monthly close")
		ui._refresh_campaign()
		ui._toggle_advisors() if not ui.advisor_dialog.visible else ui._choose_advisor_category("priority")
		ui._choose_advisor_category("priority")
		await process_frame
		check(ui.advisor_details.find_child("CurrentCouncilDispatch",true,false)==null and game.last_council_dispatches().size()==1,
			"The same dispatch has moved to last-month reporting, not duplicated")
	# Retry from frozen state, then change the original operation after review.
	check(saver.restore(game,before),"Counteroffer stale-state fixture resets without a new schema")
	ui._close_council()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	ui._open_advisor_role("operations")
	ui._proceed_advice_scene()
	if supply.size()==1:
		ui._choose_motion_alternative(supply[0],true)
		ui._proceed_advice_scene()
		game.naval.find_fleet(int(origin["fleet"]))["used"] = game.turn
		var stale: Dictionary = saver.snapshot(game)
		check(not ui._execute_advice() and saver.snapshot(game)==stale,"Changed original motion rejects the stale alternative without a charge")
	# Ordinary saved campaigns can re-open a deferred route; the note is never a command.
	ui._close_council()
	check(saver.restore(game,before),"Deferred movement starts from the ordinary campaign fixture")
	ui.campaign = game
	ui._refresh_campaign()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	ui._open_advisor_role("operations")
	ui.advisor_scene_step = 2
	var no_order: Dictionary = saver.snapshot(game)
	ui._defer_current_movement()
	var note: Dictionary = game.council_deferred_move.duplicate()
	var with_note: Dictionary = saver.snapshot(game)
	var no_order_fields: Dictionary = with_note.duplicate()
	no_order_fields["council_deferred_move"] = {}
	check(not note.is_empty() and note.get("due")==game.turn+1 and no_order_fields==no_order,"Deferring an ordinary movement saves a note and never executes or charges it")
	check(ui._review_deferred_move().is_empty(),"Deferred agenda does not reopen in the same month")
	var resumed := Game.new()
	check(saver.restore(resumed,JSON.parse_string(JSON.stringify(with_note))) and resumed.council_deferred_move==note,
		"Deferred agenda survives a JSON save round-trip")
	var corrupted: Dictionary = with_note.duplicate(true)
	corrupted["council_deferred_move"]["port"] = "0"
	check(saver.restore(resumed,corrupted) and resumed.council_deferred_move.is_empty(),"Malformed optional note is ignored")
	check(saver.restore(resumed,with_note) and resumed.advance(),"Next month activates the saved note")
	ui.campaign = resumed
	ui._refresh_campaign()
	if not ui.advisor_dialog.visible:
		ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var deferred_panel = ui.advisor_details.find_child("DeferredCouncilMove",true,false)
	check(deferred_panel!=null and deferred_panel.is_visible_in_tree(),"The ordinary council shows the due note at mobile width")
	var review: Dictionary = ui._review_deferred_move()
	if review.has("plan"):
		var snapshot: Dictionary = saver.snapshot(resumed)
		ui._open_deferred_move(review["plan"])
		check(ui.advisor_terms.get("proposal")==review["plan"] and saver.snapshot(resumed)==snapshot,"Reopening fresh debate spends nothing")
		ui.advisor_scene_step = 2
		var target: int = int(note["port"])
		var current_owner: String = resumed.ports[target]["owner"]
		resumed.ports[target]["owner"] = "neutral"
		var changed: Dictionary = saver.snapshot(resumed)
		check(not ui._execute_advice() and saver.snapshot(resumed)==changed and not ui._review_deferred_move().get("reason","").is_empty(),
			"An ownership change blocks an old decision, identifies why, and keeps the note")
		resumed.ports[target]["owner"] = current_owner
		ui._choose_advisor_category("priority")
		ui._open_deferred_move(review["plan"])
		ui.advisor_scene_step = 2
		var oil_before: int = resumed.economy.resources["oil"]
		check(ui._execute_advice() and resumed.council_deferred_move.is_empty() and resumed.economy.resources["oil"]==oil_before-2 and
			int(resumed.naval.find_fleet(int(note["fleet"]))["port"])==target,"A confirmed fresh decision moves once, charges once, and removes the note")
	else:
		check(false,"The due note is still feasible in the ordinary campaign fixture")
	check(saver.restore(resumed,with_note) and resumed.advance() and resumed.council_deferred_move.get("due")==resumed.turn,
		"A saved note can seed the ordinary counteroffer fixture")
	# Use legal test-only destinations to ensure the reopened route is not the global top offer.
	for candidate_fleet: Dictionary in resumed.naval.fleets:
		if candidate_fleet["side"]!=resumed.side:
			continue
		candidate_fleet["supply"] = 70
		for port_id: int in resumed.ai.adjacent_ports(int(candidate_fleet["port"])):
			resumed.ports[port_id]["owner"] = resumed.side
	var primary: Dictionary = ui._staff_proposals()["operations"]
	var lower: Dictionary = {}
	for candidate_fleet: Dictionary in resumed.naval.fleets:
		for port_id: int in resumed.ai.adjacent_ports(int(candidate_fleet["port"])):
			var option: Dictionary = ui._first_move_offer(candidate_fleet["id"],port_id)
			if not option.is_empty() and option!=primary:
				lower = option
				break
		if not lower.is_empty():
			break
	check(not primary.is_empty() and not lower.is_empty() and primary!=lower,"Ordinary fixture has a legal route that is not the current top recommendation")
	if not lower.is_empty():
		resumed.restore_council_deferred_move({"side":resumed.side,"due":resumed.turn,"fleet":lower["fleet"],
			"origin":lower["origin"],"port":lower["port"],"supply":lower["supply"],"oil":resumed.economy.resources["oil"]})
		ui._choose_advisor_category("priority")
		ui._open_deferred_move(lower)
		ui._proceed_advice_scene()
		await process_frame
		var alternatives: Array = ui._motion_alternatives(lower).filter(func(option):return option["role"]=="logistics")
		check(alternatives.size()==1 and ui.advisor_scene_step==1,"The lower-ranked reopened route offers its own same-fleet resupply")
		if alternatives.size()==1:
			var note_before: Dictionary = resumed.council_deferred_move.duplicate(true)
			var before_choice: Dictionary = saver.snapshot(resumed)
			ui._choose_motion_alternative(alternatives[0],true)
			ui._restore_motion_origin()
			check(ui.advisor_terms.get("deferred_note")==note_before and saver.snapshot(resumed)==before_choice,
				"Going back from the counteroffer retains the exact note without a charge")
			ui._choose_motion_alternative(alternatives[0],true)
			ui._proceed_advice_scene()
			var target: int = int(lower["port"])
			var owner: String = resumed.ports[target]["owner"]
			resumed.ports[target]["owner"] = "neutral"
			var after_external_change: Dictionary = saver.snapshot(resumed)
			check(not ui._execute_advice() and saver.snapshot(resumed)==after_external_change and resumed.council_deferred_move==note_before,
				"A stale reopened counteroffer neither charges nor removes the saved agenda")
			resumed.ports[target]["owner"] = owner
			ui._choose_advisor_category("priority")
			ui._open_deferred_move(lower)
			ui._proceed_advice_scene()
			ui._choose_motion_alternative(alternatives[0],true)
			ui._proceed_advice_scene()
			var fleet_before: Dictionary = resumed.naval.find_fleet(int(lower["fleet"]))
			var parts_before: int = resumed.economy.resources["parts"]
			var oil_before: int = resumed.economy.resources["oil"]
			check(ui._execute_advice() and resumed.council_deferred_move.is_empty() and fleet_before["port"]==lower["origin"] and
				fleet_before["supply"]>70 and resumed.economy.resources["parts"]==parts_before-2 and resumed.economy.resources["oil"]==oil_before,
				"An explicitly confirmed alternative to an outranked route executes once, resupplies without moving and closes the note")
			check(not ui._execute_advice() and resumed.economy.resources["parts"]==parts_before-2,"A second click cannot spend from the closed counteroffer")
	check(saver.restore(resumed,with_note) and resumed.advance(),"Pre-supply fixture reaches the original review month")
	ui._choose_advisor_category("priority")
	var supply_note: Dictionary = resumed.council_deferred_move.duplicate(true)
	var supply_fleet: Dictionary = resumed.naval.find_fleet(int(supply_note["fleet"]))
	supply_fleet["supply"] = 8
	var parts_start: int = resumed.economy.resources["parts"]
	var oil_start: int = resumed.economy.resources["oil"]
	var used_start: int = supply_fleet["used"]
	var supply_origin: int = supply_fleet["port"]
	var supply_target: int = supply_note["port"]
	ui._choose_advisor_category("priority")
	await process_frame
	var prep: Button = ui.advisor_details.find_child("DeferredCouncilSupply",true,false)
	check(prep!=null and prep.is_visible_in_tree() and not ui._review_deferred_move().has("plan"),"Due agenda blocked only by low supply offers a distinct mobile pre-supply review")
	if prep!=null:
		var pre_quote: Dictionary = saver.snapshot(resumed)
		prep.pressed.emit()
		check(ui.advisor_scene_step==2 and ui.advisor_terms.get("deferred_supply_note")==supply_note and saver.snapshot(resumed)==pre_quote,"Opening the confirmation does not spend, move, or rewrite the note")
		resumed.ports[supply_target]["owner"] = "neutral"
		var stale_prep: Dictionary = saver.snapshot(resumed)
		check(not ui._execute_advice() and saver.snapshot(resumed)==stale_prep and not ui._review_deferred_move().has("supply_plan"),"A stale pre-supply approval cannot spend after the route loses ownership")
		resumed.ports[supply_target]["owner"] = resumed.side
		supply_fleet["used"] = resumed.turn
		check(not ui._review_deferred_move().has("supply_plan"),"No pre-supply when the held movement is also blocked by a spent action")
		supply_fleet["used"] = used_start
		resumed.economy.resources["parts"] = 1
		check(not ui._review_deferred_move().has("supply_plan"),"No pre-supply without the full parts cost")
		resumed.economy.resources["parts"] = parts_start
		ui._choose_advisor_category("priority")
		var quote: Dictionary = ui._review_deferred_move().get("supply_plan",{})
		ui._open_deferred_supply(supply_note,quote)
		var expected_supply: int = 38+clampi(resumed.government.bonus(resumed,"logistics"),0,8)
		check(ui._execute_advice() and supply_fleet["supply"]==expected_supply and supply_fleet["port"]==supply_origin and supply_fleet["used"]==used_start and resumed.economy.resources["parts"]==parts_start-2 and resumed.economy.resources["oil"]==oil_start,"Confirmation supplies exactly once without movement, fuel, or movement action")
		check(resumed.council_deferred_move==supply_note and not ui._execute_advice() and resumed.economy.resources["parts"]==parts_start-2,"Pre-supply retains the exact original agenda and cannot double-charge")
		var prepared_save: Dictionary = JSON.parse_string(JSON.stringify(saver.snapshot(resumed)))
		check(saver.restore(resumed,prepared_save) and resumed.council_deferred_move==supply_note,"Saving after pre-supply preserves the original agenda and its deadline")
		ui._choose_advisor_category("priority")
		var fresh_move: Dictionary = ui._review_deferred_move().get("plan",{})
		ui._open_deferred_move(fresh_move)
		ui.advisor_scene_step = 2
		check(not fresh_move.is_empty() and ui._execute_advice() and resumed.council_deferred_move.is_empty() and resumed.economy.resources["parts"]==parts_start-2 and resumed.economy.resources["oil"]==oil_start-2 and resumed.naval.find_fleet(int(supply_note["fleet"]))["port"]==supply_target,"The freshly quoted movement is an independent choice with its original cost")
	check(saver.restore(resumed,with_note) and resumed.advance() and resumed.advance() and resumed.council_deferred_move.is_empty(),
		"An unused note expires after its one review month")
	ui._close_council()
	ui.campaign = battle_fixture
	ui._show_game()
	ui._refresh_campaign()


func _deferred_expiry_flow(ui,saver) -> void:
	var old_game=ui.campaign
	for used in [false,true]:
		var g:=Game.new()
		check(g.start("uk",0,["uk","de","us","jp"]),"Expiry review uses an ordinary British campaign")
		ui.campaign=g
		ui._show_game()
		ui._refresh_campaign()
		var plan: Dictionary = ui._staff_proposals().get("operations",{})
		check(not plan.is_empty(),"Expiry scenario has a legal starting movement")
		if plan.is_empty(): continue
		g.restore_council_deferred_move({"side":g.side,"due":2,"fleet":plan["fleet"],"origin":plan["origin"],"port":plan["port"],"supply":plan["supply"],"oil":g.economy.resources["oil"]})
		check(g.advance() and not g.council_deferred_move.is_empty() and g.deferred_move_expiry(g.last_settlement_record()).is_empty(),"Registration survives until the due month")
		if used:
			for fleet: Dictionary in g.naval.fleets:
				if fleet["side"]==g.side: fleet["used"]=g.turn
		ui._refresh_campaign()
		var before: Dictionary = saver.snapshot(g)
		var control:=Game.new()
		check(saver.restore(control,before),"Expiry control snapshot restores")
		control.council_deferred_move.clear()
		check(control.advance(),"Without a note the control reaches the same following month")
		var modal: ConfirmationDialog
		for attempt in range(2):
			ui._confirm_turn()
			await process_frame
			modal=null
			for node in ui.get_children():
				if node is ConfirmationDialog and node.visible and node.title=="턴 종료":
					modal=node
					break
			check(modal!=null and modal.dialog_text.contains("미집행 보류 안건") and modal.dialog_text.contains(ui._port_name(plan["port"])),"Both spent and unspent fleets get a dated expiry warning")
			if modal==null: break
			if attempt==0:
				modal.custom_action.emit("deferred_review")
				await process_frame
				check(ui.advisor_dialog.visible and ui.advisor_details.find_child("DeferredCouncilMove",true,false)!=null and saver.snapshot(g)==before,"Returning to review does not advance or change the campaign")
				ui._close_council()
			else:
				modal.confirmed.emit()
		if g.turn!=3: continue
		check(g.council_deferred_move.is_empty() and g.council_dispatches.is_empty(),"Expiry does not appear as an executed order")
		check(g.economy.resources==control.economy.resources and g.economy.gold==control.economy.gold and g.naval.fleets==control.naval.fleets,"Expiry never spends or moves beyond ordinary turn settlement")
		var restored:=Game.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))),"Information-only expiry report survives an old-schema round-trip")
		var expiry: Dictionary = restored.deferred_move_expiry(restored.last_settlement_record())
		check(expiry=={"origin":plan["origin"],"port":plan["port"]} and restored.deferred_move_expiry({"deferred_move_expiry":{"origin":-1,"port":0}}).is_empty(),"Validated expiry stores only the route and ignores malformed history")
		ui.campaign=restored
		ui._show_game()
		ui._refresh_campaign()
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		await process_frame
		var notice: Label = ui.advisor_details.find_child("DeferredCouncilMoveExpiryReason",true,false)
		check(notice!=null and notice.text.contains(ui._port_name(plan["port"])) and notice.text.contains("이동·자원 차감 없음"),"Next meeting shows why the actual deferred move disappeared")
		ui._close_council()
	ui.campaign=old_game
	ui._show_game()
	ui._refresh_campaign()

func _defer_and_art(ui,saver) -> void:
	var old_game = ui.campaign
	var g := Game.new()
	check(g.start("uk",0,["uk","de","us","jp"]),"deferral uses ordinary UK opening")
	ui.campaign=g
	ui._show_game()
	ui._refresh_campaign()
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	var before: Dictionary=saver.snapshot(g)
	for do_register in [false,true]:
		var choice: Button=ui.advisor_details.find_child("Compare_operations",true,false)
		check(choice!=null,"priority has a valid movement")
		if choice==null:
			break
		choice.pressed.emit()
		for step in range(2):
			if ui.advisor_scene_step<2:
				ui._proceed_advice_scene()
		var button: Button=ui.advisor_details.find_child("RegisterDeferredCouncilMove",true,false)
		check(ui.advisor_back_button.text=="목록으로" and button!=null,"decision distinguishes going back from registration")
		if not do_register:
			ui.advisor_dialog.custom_action.emit("back")
			await process_frame
			await process_frame
			check(saver.snapshot(g)==before,"return to list changes no part of the save")
		elif button!=null:
			button.pressed.emit()
			var after: Dictionary=saver.snapshot(g)
			check(int(after.get("council_deferred_move",{}).get("due",-1))==g.turn+1,"registration is for next turn")
			after.erase("council_deferred_move")
			before.erase("council_deferred_move")
			check(after==before,"registering does not spend, move, or write another gameplay field")
			ui._choose_advisor_category("fleets")
			check(ui.advisor_details.find_child("ScheduledCouncilMove",true,false)!=null,"pending review stays visible even after tab change")
			var restored:=Game.new()
			check(saver.restore(restored,saver.snapshot(g)) and restored.advance(),"registered review round trips and advances")
			ui._close_council()
			ui.campaign=restored
			var saved: Dictionary=restored.council_deferred_move.duplicate(true)
			var fleet: Dictionary=restored.naval.find_fleet(int(saved["fleet"]))
			fleet["supply"]=68
			restored.economy.resources["oil"]=42
			ui._refresh_campaign()
			ui._refresh_first_turn()
			ui._toggle_advisors()
			ui._choose_advisor_category("priority")
			check(ui.advisor_details.find_child("DeferredCouncilMove",true,false)!=null and ui.advisor_details.find_child("ScheduledCouncilMove",true,false)==null,"next turn actual review replaces scheduling notice")
			var actual_before: Dictionary=saver.snapshot(restored)
			var booked: Label=ui.advisor_details.find_child("DeferredMoveAtRegistration",true,false)
			var now: Label=ui.advisor_details.find_child("DeferredMoveNow",true,false)
			var forecast: Label=ui.advisor_details.find_child("DeferredMoveForecast",true,false)
			check(booked!=null and booked.text.contains("등록 때") and booked.text.contains("%d%%" % saved["supply"]) and now!=null and now.text.contains("68%") and now.text.contains("4,200톤"),"stored and current conditions are separately labelled")
			check(forecast!=null and forecast.text.contains("58%") and forecast.text.contains("4,000톤") and saver.snapshot(restored)==actual_before,"pre-decision forecast uses current readiness and no writes")
			var moved_game:=Game.new()
			var copied: bool=saver.restore(moved_game,actual_before)
			var moved: bool=copied and moved_game.naval.move(saved["fleet"],saved["port"],moved_game.side,moved_game.turn,moved_game.ports,moved_game.diplomacy,moved_game.economy)
			check(moved and moved_game.naval.find_fleet(saved["fleet"])["supply"]==58 and moved_game.economy.resources["oil"]==40,"pre-decision forecast matches actual move cost and readiness")
			restored.economy.resources["oil"]=1
			ui._choose_advisor_category("priority")
			var blocked: Label=ui.advisor_details.find_child("DeferredMoveBlocked",true,false)
			check(blocked!=null and blocked.text.contains("석유") and ui.advisor_details.find_child("DeferredMoveForecast",true,false)==null,"low fuel shows a reason and no forecast")
			restored.economy.resources["oil"]=42
			fleet["supply"]=5
			ui._choose_advisor_category("priority")
			blocked=ui.advisor_details.find_child("DeferredMoveBlocked",true,false)
			check(blocked!=null and blocked.text.contains("보급") and ui.advisor_details.find_child("DeferredMoveForecast",true,false)==null and ui.advisor_details.find_child("DeferredCouncilSupply",true,false)!=null,"low readiness keeps only the permitted pre-supply option")
			fleet["supply"]=68
			restored.ports[int(saved["port"])]["owner"]="de"
			ui._choose_advisor_category("priority")
			blocked=ui.advisor_details.find_child("DeferredMoveBlocked",true,false)
			check(blocked!=null and blocked.text.contains("자국 항구") and ui.advisor_details.find_child("DeferredMoveForecast",true,false)==null,"lost port hides forecast and does not spend")
	ui._close_council()
	ui.campaign=old_game
	ui._show_game()
	ui._refresh_campaign()
	var lisbon := Art.record_detail_texture("port","리스본")
	var toumbas := Art.record_detail_texture("person","Ioannis Toumbas")
	var dragen := Art.named_ship_illustration("dkDragen")
	var moore := Art.portrait("Henry R. Moore",false,0,"","uk",false)
	var mac := Art.portrait("Donald Macintyre",false,0,"","uk",false)
	check(lisbon!=null and lisbon.get_size()==Vector2(700,438) and Art.harbor_scene({"name":"리스본","commerce":0})=="lisbon","Lisbon detail does not replace basic port artwork")
	var toumbas_card := Art.portrait("Ioannis Toumbas",false,0,"","gr",false)
	check(toumbas!=null and toumbas.get_size()==Vector2(500,625) and toumbas_card!=null and toumbas_card.get_size()==Vector2(500,625) and not Art.documented_portrait_path("Ioannis Toumbas",false).is_empty() and toumbas.get_image().get_data()!=toumbas_card.get_image().get_data() and Art.record_detail_entry("person","Ioannis Toumbas").get("license_url","")=="https://creativecommons.org/licenses/by/4.0/","Toumbas licensed later-life detail remains distinct from the dedicated period portrait")
	check(dragen!=null and dragen.get_size()==Vector2(650,406) and dragen!=Art.named_ship_illustration("dkHvalen"),"Dragen is distinct from Hvalen")
	check(moore!=null and mac!=null and moore!=mac and moore.get_size()==Vector2(500,625) and mac.get_size()==Vector2(500,625),"two distinct named serving officer illustrations")
	var marseille := Art.record_detail_texture("port","마르세유")
	var wells := Art.portrait("Lionel Wells",false,0,"","uk",false)
	var abbey := Art.named_ship_illustration("ukRFA Abbeydale")
	var hav := Art.named_ship_illustration("dkHavmanden")
	check(marseille!=null and marseille.get_size()==Vector2(700,438) and Art.harbor_scene({"name":"마르세유","commerce":0})=="marseille","Marseille period detail does not override inherited harbor illustration")
	check(wells!=null and wells.get_size()==Vector2(500,625) and wells!=moore and not Art.documented_portrait_path("Lionel Wells",false).is_empty(),"new Wells portrait is not reused art")
	check(abbey!=null and hav!=null and abbey.get_size()==Vector2(650,406) and hav.get_size()==Vector2(650,406) and Art.named_ship_has_reference("dkHavmanden") and Art.named_ship_has_reference("ukRFA Abbeydale"),"named ship plates and exact archive provenance are available")
	for w: int in [320,360,390,1280]:
		root.size=Vector2i(w,740)
		await process_frame
		check(ui._open_record_detail("port","리스본") and ui.archive_image.texture!=null and ui.archive_dialog.size.x<=w,"Lisbon record display fits "+str(w))
		ui.archive_dialog.hide()
		check(ui._open_record_detail("person","Ioannis Toumbas") and ui.archive_note.text.contains("전시 초상이 아닙니다") and ui.archive_license.visible,"Toumbas label and attribution fit "+str(w))
		ui.archive_dialog.hide()
		check(ui._open_record_detail("ship","dkDragen") and ui.archive_note.text.contains("창작 삽화"),"Dragen archival attribution loaded "+str(w))
		ui.archive_dialog.hide()
		check(ui._open_record_detail("port","마르세유") and ui.archive_dialog.title.contains("1927년") and ui.archive_dialog.size.x<=w,"1927 Marseille illustration is explicit and fits "+str(w))
		ui.archive_dialog.hide()
		check(ui._open_record_detail("ship","ukRFA Abbeydale") and ui.archive_note.text.contains("촬영일 미상"),"Abbeydale source description is reachable "+str(w))
		ui.archive_dialog.hide()
		check(ui._open_record_detail("ship","dkHavmanden") and ui.archive_note.text.contains("창작 삽화"),"Havmanden is identified as art rather than a photo "+str(w))
		ui.archive_dialog.hide()
	root.size=Vector2i(360,740)
	await process_frame

func _oil_shortfall_history(ui,saver) -> void:
	var g:=Game.new()
	check(g.start("uk",0,["uk","no","pt","nl"],"survival"),"Begin real campaign for repeatable settlement")
	for country: String in g.ai.economies:
		g.ai.economies[country].resources["oil"]=70
	var home: int=g.goal["home"]
	var port: int=g.WORLD.data["homes"]["no"]
	g.diplomacy.change("uk","no","peace")
	g.trade.foreign["no"]["oil"]=35
	g.economy.resources["oil"]=10
	g.trade.cash_reserve=850
	check(g.trade.add_route("uk","no","oil",16,"buy",home,port,g.ports,g.diplomacy),"Create ordinary verified oil route")
	if g.trade.routes.is_empty(): return
	check(g.advance(),"Settle first month with actual route logic and own reserve constraint")
	var chronicle: Dictionary=g.chronicle.back()["economic_council"]
	var rows:=g.oil_council_shortfalls(chronicle)
	check(rows.size()==1 and rows[0]["amount"]==0 and rows[0]["oil_cash"]>0 and rows[0]["oil_crowding"]==0 and rows[0]["partner"]=="no","Archive individual zero arrival, actual cash constraint and supplier without guessing")
	if rows.is_empty(): return
	var old:=Game.new()
	check(saver.restore(old,saver.snapshot(g)) and old.oil_council_shortfalls(old.chronicle.back()["economic_council"])==rows,"Save/load preserves the settled route evidence")
	var legacy: Dictionary=saver.snapshot(g)
	legacy["chronicle"].back()["economic_council"].erase("shortfalls")
	check(saver.restore(old,legacy) and old.oil_council_shortfalls(old.chronicle.back()["economic_council"]).is_empty(),"Older snapshots restore without fabricated reasons")
	var malformed: Dictionary=chronicle.duplicate(true)
	malformed["shortfalls"][0]["origin"]=-1
	check(g.oil_council_shortfalls(malformed).is_empty(),"Malformed route does not render")
	var prev=ui.campaign
	ui.campaign=g
	var box:=VBoxContainer.new()
	var stable: Dictionary=saver.snapshot(g)
	ui._render_economic_council_chain(box,"no")
	var hint:=box.find_child("OilCouncilNextCheck",true,false) as Label
	var details:=box.find_child("OilCouncilShortfall_1_0",true,false) as Label
	var picture:=box.find_child("OilReserveOutcomeArt",true,false) as TextureRect
	check(hint!=null and hint.text.contains("우리 예비금과 구매 여력"),"Meeting recommends checking the verified cause")
	check(details!=null and details.text.contains("우리 예비금 기준") and details.text.contains("0톤"),"Monthly route evidence shown without replacing actual totals")
	check(picture!=null and picture.texture!=null and picture.texture.resource_path.ends_with("trade-warehouse-reserve.webp") and picture.mouse_filter==Control.MOUSE_FILTER_IGNORE,"The reserve scene renders without catching touch")
	check(saver.snapshot(g)==stable,"Reading recommendations never changes decisions, funds or routes")
	box.free()
	check(g.trade.toggle_route(0) and g.advance(),"Deliberately pause and settle the following month")
	var held:=g.oil_council_shortfalls(g.chronicle.back()["economic_council"])
	check(held.size()==1 and held[0]["status"]=="paused" and held[0]["oil_cash"]==0 and ui._oil_followup_next_line(held).contains("보류 유지 또는 재개"),"Deliberate pause differs from cash refusal")
	box=VBoxContainer.new()
	ui._render_economic_council_chain(box,"no")
	check(box.find_child("OilReserveOutcomeArt",true,false)==null and box.find_child("OilCouncilShortfall_1_0",true,false)!=null and box.find_child("OilCouncilShortfall_2_0",true,false)!=null,"Archive keeps both outcomes without carrying the wrong scene forward")
	box.free()
	g.trade.cash_reserve=0
	g.economy.gold=340
	g.economy.resources["oil"]=10
	for country: String in g.trade.foreign:
		g.trade.foreign[country]["oil"]=17 if country=="no" else 0
	for country: String in g.ai.economies:
		g.ai.economies[country].resources["oil"]=0 if country=="nl" else 70
		g.ai.economies[country].gold=340
	g.diplomacy.change("nl","no","peace")
	check(g.trade.toggle_route(0) and g.advance(),"Resume the exact oil route into actual outside competition")
	var shared:=g.oil_council_shortfalls(g.chronicle.back()["economic_council"])
	check(shared.size()==1 and shared[0]["oil_crowding"]==6 and shared[0]["oil_reserve"]==7 and shared[0]["oil_cash"]==0,"Distinguish 600 tonnes of competing orders from 700 tonnes retained by the supplier")
	box=VBoxContainer.new()
	ui._render_economic_council_chain(box,"no")
	var quay:=box.find_child("OilCompetitionOutcomeArt",true,false) as TextureRect
	check(quay!=null and quay.texture!=null and quay.texture.resource_path.ends_with("trade-shared-quay.webp") and quay.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Third-party supply pressure has its own scene")
	print("OIL_FOLLOWUP_VERIFIED ",JSON.stringify({"cash":rows,"paused":held,"shared":shared}))
	box.free()
	ui.campaign=prev


func _quarter_headquarters_paths(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var game:=Game.new()
	check(game.start("nl",0,["nl","pt","no"],"survival"),"Quarter result starts from ordinary national campaign")
	game.diplomacy.change("nl","pt","peace")
	game.diplomacy.change("nl","no","peace")
	check(game.regular_quarter_review().is_empty(),"No previous quarter on initial meeting")
	var expected:=game.regular_quarter_focus(0)
	check(expected=="보유 자금","Survival regular directive selects actual treasury target")
	for month: int in range(3):
		check(game.advance(),"Actual quarterly month's settlement")
	check(game.turn==4,"Completed three months")
	var review:=game.regular_quarter_review()
	check(review.get("verified",false) and review.get("focus")==expected and review.get("start")==1 and review.get("end")==3,"Turn four displays previous actual directive")
	var final_row: Dictionary=game.victory.council_progress(game)["rows"].filter(func(row):return row["name"]==expected)[0]
	check(review.get("closed",{})==final_row and review.get("baseline_phase")=="before","Closing state uses the evaluator, first-quarter baseline is explicitly pre-settlement")
	var saved: Dictionary=saver.snapshot(game)
	var restored:=Game.new()
	check(saver.restore(restored,saved) and restored.regular_quarter_review()==review,"Quarter evidence survives existing saves")
	var invalid: Dictionary=saved.duplicate(true)
	invalid["chronicle"].back()["goals_after"]["보유 자금"]["actual"]+=999
	var invalid_game:=Game.new()
	check(saver.restore(invalid_game,invalid) and not invalid_game.regular_quarter_review().get("verified",false),"Contradictory optional history cannot be reported as actual")
	var legacy: Dictionary=saved.duplicate(true)
	for record: Dictionary in legacy["chronicle"]:
		record.erase("goals_before")
		record.erase("goals_after")
	var old:=Game.new()
	check(saver.restore(old,legacy) and not old.regular_quarter_review().get("verified",false),"Old saves remain valid; unavailable historical result not inferred")
	ui._close_council()
	ui.campaign=game
	ui.playtest_session=false
	ui._show_game()
	ui._refresh_campaign()
	await process_frame
	root.size=Vector2i(360,740)
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	var card: Control=ui.advisor_details.find_child("QuarterDirectiveReview",true,false)
	var action: Button=ui.advisor_details.find_child("QuarterDirectiveFollowup",true,false)
	check(card!=null and card.find_child("QuarterDirectiveActual",true,false)!=null and card.find_child("QuarterDirectiveDelta",true,false)!=null,"Quarter result and delta appear at 360px")
	check(ui.advisor_details.find_child("QuarterDirectiveReason",true,false)!=null and ui.advisor_details.find_child("QuarterDirectiveOpening",true,false)!=null,"Actual next directive reason and opening state appear at 360px")
	if action!=null:
		root.size=Vector2i(412,820)
		await process_frame
		check(action.get_global_rect().end.x<=root.size.x+1,"Quarter direct action remains in 412px viewport")
		var snap: Dictionary=saver.snapshot(game)
		action.pressed.emit()
		check(ui.advisor_category=="home" and snap==saver.snapshot(game),"Past directive navigates to its real current agenda with no spend")
	else:
		check(false,"Quarter follow-up action exists")
	check(game.advance() and game.advance() and game.regular_quarter_review()==review,"Previous quarter stays intact on turns five and six")
	check(game.advance() and game.regular_quarter_review().get("start")==4 and game.regular_quarter_review().get("verified",false) and game.regular_quarter_review().get("baseline_phase")=="after","Next completed quarter moves to actual prior opening settlement")
	for dataset: Array in [["uk",["uk","no","pt"]],["pt",["pt","uk","no"]]]:
		var other:=Game.new()
		check(other.start(dataset[0],0,dataset[1],"national"),"Quarter fixture "+str(dataset[0]))
		var initial_focus:=other.regular_quarter_focus(0)
		for month: int in range(3):
			check(other.advance(),"Actual national quarter month "+str(dataset[0]))
		var out:=other.regular_quarter_review()
		check(out.get("verified",false) and out.get("focus")==initial_focus and out.get("closed",{})==other.victory.council_progress(other)["rows"].filter(func(row):return row["name"]==initial_focus)[0],"National quarter result uses its distinct evaluator data "+str(dataset[0]))

	ui._close_council()
	ui.campaign=previous
	root.size=previous_size
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _dynamic_quarter_paths(saver) -> void:
	var all: Array=Game.GOALS.data.keys()
	for nation: String in all:
		var game:=Game.new()
		var peers:Array=[nation,"uk" if nation!="uk" else "pt"]
		check(game.start(nation,2,peers),"Dynamic quarter national opening "+nation)
		game.diplomacy.change(nation,peers[1],"peace")
		for month in range(3):
			check(game.advance(),"Dynamic quarter actual month "+nation)
		var d:=game.regular_quarter_directive(1)
		var goal_row:Dictionary=d.get("opening",{})
		check(d.get("valid",false) and d.get("reason","") in ["declined","unmet","home_risk","maintenance"] and str(d.get("focus",""))!="경과 턴" and not goal_row.is_empty(),"New national directive is selected from actual victory opening "+nation)
		check(goal_row.get("actual")==game.chronicle.back().get("goals_after",{}).get(d.get("focus",""),{}).get("actual"),"Opening evidence matches settlement "+nation)
		check(d.get("reason","")=="maintenance" or int(goal_row.get("missing",0))>0,"Completed goals are not redundant assignments "+nation)
		var prior:=game.regular_quarter_review()
		var snap:Dictionary=saver.snapshot(game)
		var restored:=Game.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(snap))) and restored.regular_quarter_directive(1)==d and restored.regular_quarter_review()==prior,"Dynamic quarter directive and old result survive JSON save "+nation)
		game.economy.gold+=100000
		check(game.regular_quarter_directive(1)==d and game.regular_quarter_review()==prior,"Current state cannot rewrite quarter history "+nation)
	var g:=Game.new()
	check(g.start("nl",0,["nl","pt","no"],"survival"),"Prior shortfall fixture")
	g.diplomacy.change("nl","pt","peace")
	g.diplomacy.change("nl","no","peace")
	g.economy.gold=100000
	check(g.advance() and g.advance(),"Actual two monthly treasury settlements")
	g.economy.gold=-100000
	check(g.advance(),"Actual third month shortfall")
	var next:=g.regular_quarter_directive(1)
	check(next.get("focus")=="보유 자금" and next.get("reason")=="declined","Deteriorated treasury takes precedence over unchanged shortfalls")
	var first:=g.regular_quarter_review()
	g.economy.gold=100000
	check(g.regular_quarter_directive(1)==next and g.regular_quarter_review()==first,"Mid-quarter achieved target does not reseat leadership directive")
	var backup:Dictionary=saver.snapshot(g)
	var corrupted:=backup.duplicate(true)
	corrupted["chronicle"].back()["goals_after"]["보유 자금"]["actual"]+=1
	var invalid:=Game.new()
	check(saver.restore(invalid,corrupted) and not invalid.regular_quarter_directive(1).get("valid",true),"Contradictory opening record is not reported as verified")
	backup["chronicle"].back().erase("quarter_focus_version")
	var legacy:=Game.new()
	check(saver.restore(legacy,backup) and legacy.regular_quarter_directive(1).get("reason")=="legacy","Old saved fixed sequence is preserved until next real opening")

func _staff_narrative_all_campaigns(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var nationals:Array=Game.GOALS.data.keys()
	var years:Array=Game.YEARS
	var scene_count:=0
	var seeded_count:=0
	var coverage:Dictionary={"named":0,"historical":0,"acting":0}
	var regional:Dictionary={}
	for sample:Array in [["us",1939,true],["fi",1944,true],["us",1941,false],["jp",1944,false],["cn",1943,true]]:
		check((not ui._dated_history_entry(sample[0],sample[1]).is_empty())==sample[2],"Only date-compatible archival notes are shown "+str(sample))
	for index:int in range(years.size()):
		for nation:String in nationals:
			var g:=Game.new()
			var peers:Array=g.scenario.ANCHORS.data[str(years[index])]["defaults"][nation]["4"].duplicate()
			check(g.start(nation,index,peers),"Staff matrix actual country start "+nation)
			Historic.apply_resources(g,true)
			var gold:int=g.economy.gold
			var targets:Dictionary=g.victory.targets.duplicate(true)
			var before_resources:Dictionary=g.economy.resources.duplicate()
			var old:Dictionary=saver.snapshot(g)
			g.enable_staff_council()
			var assigned:Array=g.government.appointments.values()
			check(assigned.size()>0 and assigned.size()<=7 and g.staff_offices().size()==7,"Real staff or transparent acting office "+nation)
			seeded_count+=int(not assigned.is_empty())
			var historical:int=g.staff_offices().filter(func(x):return x["basis"]=="historical").size()
			coverage["named"]+=assigned.size();coverage["historical"]+=historical;coverage["acting"]+=7-assigned.size()
			if nation in ["ar","br","cl","pt"]:
				if not regional.has(nation):regional[nation]={"named":0,"historical":0,"acting":0}
				regional[nation]["named"]+=assigned.size();regional[nation]["historical"]+=historical;regional[nation]["acting"]+=7-assigned.size()
			check(g.economy.gold==gold and g.economy.resources==before_resources and g.victory.targets==targets and g.government.used.is_empty(),"Initial posts consume no order or cash "+nation)
			var unique:Dictionary={}
			for role:String in g.government.appointments:
				var person:String=g.government.appointments[role]
				check(not unique.has(person) and g.NationalStaff.allowed(person,nation,g.current_date(),role),"Historically available unique appointee "+nation+role)
				unique[person]=true
			for side:String in g.ai.staff_cabinets:
				var c:Dictionary=g.ai.staff_cabinets[side]
				check(side!=nation and g.NationalStaff.sanitize(c,side,g.current_date())==c and not c.is_empty(),"AI has its own sourced cabinet "+side)
			ui.campaign=g;ui.playtest_session=false
			var snap:Dictionary=saver.snapshot(g)
			var proposals:Dictionary=ui._staff_proposals()
			var story:Dictionary=ui._national_story_context(proposals)
			var held_forecast:Dictionary=Budget.forecast(g)
			var chapter:String=ui._campaign_chapter(g,held_forecast)
			check(chapter.contains("%d년 %d월" % g.current_date()) and chapter.contains("현재 자금 %d백만" % g.economy.gold) and chapter.contains("월말 예상 %d백만" % int(held_forecast["cash_due"])),"Every country/date has measured opening chapter "+nation)
			for office:String in story.get("roles",[]):
				var debate:Array=ui._dynamic_council_debate(office,proposals[office],held_forecast,Budget.alternatives(g,office,proposals[office]))
				check(debate.size()==6 and str(debate[1]).contains("%d년 %d월" % g.current_date()),"State-driven debate available on actual proposed order "+nation+office)
			check(saver.snapshot(g)==snap,"Chapter and dynamic debate are read-only "+nation)
			check(not story.is_empty() and not story.get("goal",{}).is_empty() and (not story.get("roles",[]).is_empty() or story.get("maintenance",false)) and snap==saver.snapshot(g),"Real national narrative choices and no mutation "+nation)
			var goal_rows:Array=g.victory.council_progress(g)["rows"]
			check(story["all_goals"].map(func(x):return x["goal"])==goal_rows and story["upper"]==g.regular_quarter_focus(0),"Every actual victory condition and fixed directive visible "+nation)
			# Six representative actual scene paths at desktop/mobile logical widths.
			if nation==["uk","it","jp","us","br","no"][index]:
				ui._close_council();ui._show_game();ui._refresh_campaign();root.size=Vector2i(360 if index%2==0 else 1280,800);await process_frame
				ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
				var panel:Control=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
				var role:String=story["roles"][0] if not story["roles"].is_empty() else ""
				var choice:Button=panel.find_child("NationalStoryChoice_"+role,true,false) if panel!=null else null
				check(panel!=null and panel.find_child("NationalStoryGoalLink",true,false)!=null and panel.find_child("NationalStaff_operations",true,false)!=null and (choice!=null or story["maintenance"]),"New connected council and role display "+nation)
				if choice!=null:
					var list:Control=panel.find_child("NationalStaffDetails",true,false)
					var toggle:Button=panel.find_child("NationalStaffToggle",true,false)
					var held:Dictionary=saver.snapshot(g)
					check(list!=null and toggle!=null and not list.visible and choice.get_index()<list.get_index() and panel.find_child("NationalStaffPersonnel",true,false)!=null,"Meeting options precede collapsed staff roster "+nation)
					if list!=null and toggle!=null:
						toggle.pressed.emit();check(list.visible and held==saver.snapshot(g),"Reveal actual seven staff without spending "+nation)
						toggle.pressed.emit();check(not list.visible and held==saver.snapshot(g),"Collapse staff without spending "+nation)
					choice.pressed.emit()
					check(not ui.advisor_terms.is_empty() and held==saver.snapshot(g),"Actual review opens without consuming command "+nation)
					var selected_goal:Dictionary=ui.advisor_terms.get("goal_focus",{}).duplicate(true)
					ui.advisor_execute_button.pressed.emit()
					var debate_panel:Control=ui.advisor_details.find_child("OpeningDebateExchange",true,false)
					check(debate_panel!=null and ui.advisor_scene_step==1,"Real council dialogue offers evidence and another decision "+nation)
					if debate_panel!=null:
						var evidence:Button=debate_panel.find_child("OpeningDebateEvidence",true,false)
						evidence.pressed.emit()
						check(ui.advisor_details.find_child("OpeningDebateAnswer",true,false)!=null and held==saver.snapshot(g),"Asking evidence spends nothing "+nation)
						var revise:Button=ui.advisor_details.find_child("OpeningDebateRevise",true,false)
						revise.pressed.emit()
						var answer:Control=ui.advisor_details.find_child("OpeningDebateAnswer",true,false)
						if answer!=null:
							for node:Node in answer.get_children():
								if node is Button and str(node.name).begins_with("OpeningDebateAlternative_"):
									node.pressed.emit()
									check(ui.advisor_terms.get("goal_focus",{})==selected_goal and held==saver.snapshot(g),"Alternative keeps selected victory goal and spends nothing "+nation)
									break
				ui._close_council();scene_count+=1
			for month:int in range(3):
				check(g.advance(),"Actual 3-month staff campaign settlement "+nation)
				var state_snapshot:Dictionary=saver.snapshot(g)
				var actual_forecast:Dictionary=Budget.forecast(g)
				var current_chapter:String=ui._campaign_chapter(g,actual_forecast)
				check(current_chapter!=chapter and current_chapter.contains("%d년 %d월" % g.current_date()),"Story follows actual month rather than repeating opening "+nation)
				var next_proposals:Dictionary=ui._staff_proposals()
				for office:String in ["finance","administration","diplomacy"]:
					if next_proposals.get(office,{}).is_empty():continue
					var exchange:Array=ui._dynamic_council_debate(office,next_proposals[office],actual_forecast,Budget.alternatives(g,office,next_proposals[office]))
					var record:Dictionary=g.last_settlement_record()
					check(exchange.size()==6 and (not record.get("after",{}).has("gold") or str(exchange[1]).contains("지난 월말 실제 자금은 %d백만" % int(record["after"]["gold"]))),"Subsequent council uses actual prior settlement "+nation+office)
				check(saver.snapshot(g)==state_snapshot,"Multiturn council review is read only "+nation)
				for peer:String in g.ai.staff_cabinets:
					var current:Dictionary=g.ai.staff_cabinets[peer]
					check(g.NationalStaff.sanitize(current,peer,g.current_date())==current,"Next-meeting AI appointments use actual month "+nation+"/"+peer)
			var restored:=Game.new()
			check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.staff_council_enabled and restored.government.appointments==g.government.appointments and restored.ai.staff_snapshot()==g.ai.staff_snapshot() and restored.regular_quarter_review()==g.regular_quarter_review(),"Real staff state and quarter outcome survive save "+nation)
			ui.campaign=g
			var follow:Dictionary=ui._national_story_context(ui._staff_proposals())
			check(not follow.is_empty() and not follow.get("goal",{}).is_empty() and not follow.get("change",{}).is_empty(),"Next quarter story has actual history "+nation)
			if index==0 and nation=="uk":
				var legacy:=Game.new()
				check(saver.restore(legacy,old) and not legacy.staff_council_enabled and legacy.government.appointments.is_empty() and legacy.ai.staff_cabinets.is_empty(),"Old save does not invent appointments")
	check(seeded_count==162 and scene_count==6,"All 162 campaign combinations and six UI samples")
	print("REGIONAL_STAFF_COVERAGE ",JSON.stringify({"all":coverage,"regional":regional}))
	for n:String in ["ar","br","cl","pt"]:check(int(regional[n]["historical"])>=6,"Four regional national campaigns have sourced office appointments "+n)
	for row:Array in [["ar",[1939,1],"finance","Pedro Groppo"],["ar",[1941,2],"diplomacy","Guillermo Rothe"],
		["ar",[1943,1],"finance","Carlos Alberto Acevedo"],["ar",[1944,6],"diplomacy","Orlando L. Peluffo"],
		["cl",[1939,1],"finance","Roberto Wachholtz Araya"],["cl",[1940,12],"finance","Marcial Mora Miranda"],
		["cl",[1941,10],"finance","Guillermo del Pedregal Herrera"],["cl",[1942,6],"finance","Benjamín Matte Larraín"],
		["cl",[1943,3],"finance","Guillermo del Pedregal Herrera"],["br",[1944,9],"diplomacy","Pedro Leão Veloso"],
		["br",[1939,1],"operations","Henrique Aristides Guilhem"],["pt",[1939,1],"operations","Manuel Ortins de Bettencourt"],
		["pt",[1941,1],"finance","João Pinto da Costa Leite"],["pt",[1944,10],"operations","Américo Tomás"]]:
		var named:Dictionary=Game.NationalStaff.historical(row[0],row[1],row[2])
		check(named.get("person","")==row[3] and Game.NationalStaff.allowed(row[3],row[0],row[1],row[2]),"Exact sourced regional incumbent at month opening "+str(row))
	check(not Game.NationalStaff.allowed("Henrique Aristides Guilhem","br",[1942,1],"finance"),"Naval minister cannot fill unrelated finance role")
	check(Game.NationalStaff.entry("Guillermo del Pedregal Herrera","cl",1942,6).is_empty(),"Same-year term gap is not averaged away")
	check(Game.NationalStaff.entry("João Pinto da Costa Leite","pt",1940,7).get("expertise")=="administration" and Game.NationalStaff.entry("João Pinto da Costa Leite","pt",1940,10).get("expertise")=="finance","Midyear real office transition retains correct current role")
	var fixture:=Game.new()
	check(fixture.start("jp",2,["jp","us","uk","pt"]),"Exact historical roster fixture")
	Historic.apply_resources(fixture,true);fixture.enable_staff_council()
	check(fixture.government.appointments.get("operations")=="Osami Nagano" and fixture.government.appointments.get("finance")=="Okinori Kaya","Japanese documented 1941 office incumbents")
	check(fixture.ai.staff_cabinets["us"].get("operations")=="Harold Stark" and fixture.ai.staff_cabinets["us"].get("finance")=="Henry Morgenthau Jr.","AI American documented 1941 office incumbents")
	fixture.diplomacy.change("jp","us","peace")
	fixture.ai.economies["us"].gold=50
	check(fixture.advance() and fixture.ai.economies["us"].policy=="trade" and fixture.ai.last_actions.any(func(x):return x.get("side")=="us" and x.get("action")=="staff_policy"),"AI civilian policy uses its own budget and diplomatic relation")
	check(fixture.advance(),"Second month actually settles")
	var offered:Dictionary=fixture.government.incoming_offer(fixture)
	if not offered.is_empty() and offered.get("partner")=="us":
		check(offered.get("staff_context",{}).get("policy")=="trade","AI staffed trade policy changes actual invitation context")
	check(fixture.advance(),"First quarter actually settles")
	var former:String=fixture.ai.staff_cabinets["us"].get("finance","")
	fixture.ai.staff_results["us"]={"author":former,"losses":2}
	check(fixture.advance() and fixture.ai.staff_cabinets["us"].get("finance","")!=former and fixture.ai.last_actions.any(func(x):return x.get("side")=="us" and x.get("action")=="staff_change" and x.get("reason")=="performance"),"Repeated negative simulated results trigger actual AI quarterly appointment")
	var dialogue:=Game.new()
	check(dialogue.start("uk",0,["uk","us"]),"Staffed foreign negotiation fixture")
	Historic.apply_resources(dialogue,true);dialogue.enable_staff_council()
	dialogue.diplomacy.change("uk","us","peace");dialogue.ai.economies["us"].gold=50
	check(dialogue.advance() and dialogue.advance(),"Actual AI economic decision precedes third-turn diplomacy")
	var inquiry:Dictionary=dialogue.government.incoming_offer(dialogue)
	check(inquiry.get("partner")=="us" and inquiry.get("staff_context",{}).get("policy")=="trade","Staffed AI trade policy modifies a real incoming negotiation")
	var funds:int=dialogue.economy.gold
	dialogue.ai.economies["us"].policy="balanced"
	check(not dialogue.government.answer_incoming(dialogue,inquiry,true) and dialogue.economy.gold==funds,"Changed opponent policy rejects stale consent without spending")
	dialogue.ai.economies["us"].policy="trade"
	check(dialogue.government.answer_incoming(dialogue,inquiry,true) and dialogue.government.treaties.has("us") and dialogue.economy.gold==funds-int(inquiry.get("cost",0)),"Exact accepted negotiation changes existing treaty and finances once")
	var historic_uk:=Game.new()
	check(historic_uk.start("uk",5,["uk","us","de"]),"1944 documented office fixture")
	Historic.apply_resources(historic_uk,true);historic_uk.enable_staff_council()
	check(historic_uk.government.appointments.get("operations")=="Andrew Cunningham" and historic_uk.ai.staff_cabinets["us"].get("operations")=="Ernest King" and historic_uk.ai.staff_cabinets["de"].get("operations")=="Karl Dönitz","1944 verified national appointments reflect actual offices")
	check(historic_uk.NationalStaff.entry("Dudley Pound","uk",1944,1).is_empty(),"Documented deceased incumbent does not reappear")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame

func _staff_rollover_and_results(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var g:=Game.new()
	check(g.start("uk",0,["uk","us","pt","de"]),"Council follow-up fixture starts")
	Historic.apply_resources(g,true);g.enable_staff_council()
	# Generous isolated fixture budget; each receipt still comes from the
	# actual development method and cash delta, not a fabricated receipt.
	g.economy.gold=10000
	var index:=0
	for port:Dictionary in g.ports:
		if port["owner"]!="uk" or index>=4:continue
		for field:String in ["commerce","industry","port"]:
			if index>=4:break
			var before:Dictionary=g.monthly_snapshot()
			if g.economy.develop(port,field):
				g.record_council_dispatch("경제 안건 %d" % index,"집행 완료",before,{"expected":"다음 월말 성과 확인","projected_gold":int(g.economy.gold)})
				index+=1
	check(g.last_council_dispatches().is_empty() and g.council_dispatches.size()==4,"Four actual game development decisions are recorded")
	check(g.advance(),"Actual monthly settlement before review")
	# Simulated vacancy only, so opening the nomination must never spend a command.
	g.government.appointments.erase("finance")
	for incident_index:int in range(4):g.ai.last_actions.append({"side":"us","action":"staff_policy","from":"balanced","to":"trade","person":""})
	ui._close_council();ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740);await process_frame
	ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	var panel:Control=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	var held:Dictionary=saver.snapshot(g)
	var results:Control=panel.find_child("NationalStoryExtraResults",true,false)
	var show_results:Button=panel.find_child("NationalStoryResultsToggle",true,false)
	check(results!=null and show_results!=null and not results.visible and panel.find_child("NationalStoryResult_3",true,false)!=null,"All four prior decisions exist in compact expand/collapse summary")
	if show_results!=null and results!=null:
		show_results.pressed.emit();check(results.visible,"Fourth prior decision shown without a new order")
		var compare:Button=panel.find_child("NationalStoryResultCompare_3",true,false)
		var detail:Control=panel.find_child("NationalStoryResultDetails_3",true,false)
		if compare!=null:compare.pressed.emit()
		check(detail!=null and detail.visible,"Actual historic settlement comparison reachable")
	var foreign:Control=panel.find_child("NationalStoryForeignExtra",true,false)
	var foreign_toggle:Button=panel.find_child("NationalStoryForeignToggle",true,false)
	if foreign_toggle!=null:foreign_toggle.pressed.emit()
	check(foreign!=null and foreign.visible and panel.find_child("NationalStoryForeign_3",true,false)!=null,"Additional foreign changes are not silently omitted")
	var vacancy:Button=panel.find_child("NationalStaffVacanciesToggle",true,false)
	if vacancy!=null:vacancy.pressed.emit()
	var shortcut:Button=panel.find_child("NationalStaffVacancy_finance",true,false)
	check(shortcut!=null,"Vacant finance office directly links appointment")
	if shortcut!=null:
		shortcut.pressed.emit();await process_frame
		var dialog:Window=ui.regular_personnel_dialog
		var selected:OptionButton=dialog.find_child("CouncilPersonnelOffice",true,false) if is_instance_valid(dialog) else null
		check(selected!=null and selected.get_item_metadata(selected.selected)=="finance","Vacancy shortcut selects exact office without appointment")
		if is_instance_valid(dialog):dialog.canceled.emit();await process_frame
	check(held==saver.snapshot(g),"Read-only follow-up disclosure and nomination change no cash, resource or appointment")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame

func _national_goal_focus_paths(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var g:=Game.new()
	check(g.start("uk",0,["uk","us","de","pt"]),"Goal comparison fixture starts")
	Historic.apply_resources(g,true);g.enable_staff_council()
	ui._close_council();ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740);await process_frame
	ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	var story:Dictionary=ui._national_story_context(ui._staff_proposals())
	var panel:Control=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	var snap:Dictionary=saver.snapshot(g)
	var goals_toggle:Button=panel.find_child("NationalStoryGoalsToggle",true,false)
	check(goals_toggle!=null and panel.find_child("NationalStoryUpperDirective",true,false)!=null,"Fixed directive distinct from player focus")
	goals_toggle.pressed.emit();await process_frame
	panel=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	var list:Control=panel.find_child("NationalStoryGoals",true,false)
	check(list!=null and list.visible,"Full actual goal list is accessible")
	var alternate:String=""
	for row:Dictionary in story["all_goals"]:
		var title:String=row["goal"]["name"]
		if title!=story["focus"] and row["selectable"]:alternate=title;break
	var button:Button=panel.find_child("NationalStoryGoalSelect_"+alternate,true,false)
	check(button!=null,"Another real victory goal has a comparison action")
	if button!=null:button.pressed.emit();await process_frame
	var chosen:Dictionary=ui._national_story_context(ui._staff_proposals())
	check(chosen["focus"]==alternate and chosen["upper"]==story["upper"] and snap==saver.snapshot(g),"Alternative goal changes review only, not upper directive or cost")
	ui._close_council()
	# Deliberately normalize test-only targets to the actual achieved values.
	# This exercises elapsed-turn-only victory without changing production rules.
	var home:int=g.goal["home"]
	var actual:Dictionary={}
	for row:Dictionary in g.victory.council_progress(g)["rows"]:actual[row["name"]]=int(row["actual"])
	g.economy.gold=maxi(100,g.economy.gold)
	g.victory.targets["own"]=g.owned_count()
	g.victory.targets["region"]=actual.get("해역 확보",0)
	g.victory.targets["gold"]=g.economy.gold
	g.victory.targets["commerce"]=int(g.ports[home]["commerce"])
	g.victory.targets["program"]=actual.get("국가 발전 과제",0)
	g.victory.targets["neutral"]=false
	g.victory.targets["turns"]=g.turn+3
	ui.national_story_focus=""
	var hold:Dictionary=ui._national_story_context(ui._staff_proposals())
	check(hold["maintenance"] and hold["focus"]=="경과 턴" and hold["roles"].is_empty() and hold["time_remaining"]>0,"Only elapsed turns remaining yields real no-spend maintenance")
	ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	panel=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	var no_spend:Button=panel.find_child("NationalStoryHold",true,false)
	var before_hold:Dictionary=saver.snapshot(g)
	check(panel.find_child("NationalStoryMaintenance",true,false)!=null and no_spend!=null,"Maintenance explanation and hold action visible")
	if no_spend!=null:no_spend.pressed.emit();await process_frame
	check(before_hold==saver.snapshot(g),"Maintenance hold uses no resource or command")
	# A deteriorated previously met goal immediately becomes actionable again.
	g.economy.gold-=1
	ui.national_story_focus="경과 턴"
	var reopened:Dictionary=ui._national_story_context(ui._staff_proposals())
	check(not reopened["maintenance"] and reopened["focus"]=="보유 자금" and not reopened["roles"].is_empty(),"Lost achieved goal reopens meaningful choices")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame

func _focused_goal_receipt_paths(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var g:=Game.new()
	check(g.start("uk",0,["uk","us","pt","de"],"survival"),"Selected goal receipt fixture starts")
	Historic.apply_resources(g,true);g.enable_staff_council()
	ui._close_council();ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740);await process_frame
	ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	var story:Dictionary=ui._national_story_context(ui._staff_proposals())
	ui._choose_national_story_focus("보유 자금",story["scope"])
	await process_frame
	story=ui._national_story_context(ui._staff_proposals())
	check(story["focus"]=="보유 자금" and "finance" in story["roles"],"Actual finance proposal belongs to selected goal")
	var panel:Control=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	var choice:Button=panel.find_child("NationalStoryChoice_finance",true,false)
	check(choice!=null,"Actual national goal choice opens normal debate")
	if choice==null:
		ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();return
	choice.pressed.emit();await process_frame
	var before:Dictionary=saver.snapshot(g)
	check(ui.advisor_terms.get("goal_focus",{}).get("name")=="보유 자금" and ui.advisor_scene_step==0,"Focus travels into dialogue, not an execution bypass")
	# A changed target alone is enough to invalidate the old review even when
	# proposal, cash, turn and side are unchanged.
	var old_target:int=int(g.victory.targets["gold"])
	g.victory.targets["gold"]=old_target+1
	ui.advisor_scene_step=2
	check(not ui._execute_advice() and g.economy.gold==int(before["economy"]["gold"]) and g.council_dispatches.is_empty(),"Changed goal target rejects stale confirmed action")
	g.victory.targets["gold"]=old_target
	ui._choose_national_story_focus("보유 자금",story["scope"])
	ui._open_national_goal_role("finance","보유 자금",story["scope"])
	ui.advisor_scene_step=2
	check(ui._execute_advice(),"Actual confirmed finance command executes")
	var receipt:Dictionary=g.council_dispatches.back() if not g.council_dispatches.is_empty() else {}
	var focus:Dictionary=g.council_focused_goal_receipt(receipt)
	check(focus.get("name")=="보유 자금" and focus.get("before")==int(before["economy"]["gold"]) and focus.get("after")==g.economy.gold and focus.get("target")==old_target,"Actual selected goal receipt retains unchanged or changed numeric outcome")
	var saved:=Game.new()
	check(saver.restore(saved,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and saved.council_focused_goal_receipt(saved.council_dispatches.back())==focus,"Goal evidence survives save and reload")
	check(saved.advance(),"Real monthly settlement after confirmed order")
	var month:Dictionary=saved.council_focused_goal_followup(saved.last_council_dispatches().back())
	check(month.get("name")=="보유 자금" and month.get("monthly")==saved.economy.gold and month.get("immediate")==focus.get("after"),"Verified next-month total uses saved settlement, not expected result")
	ui._close_council();ui.campaign=saved;ui._show_game();ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	panel=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	check(panel!=null and panel.find_child("NationalStoryFocusedGoal_0",true,false)!=null and panel.find_child("NationalStoryFocusedMonth_0",true,false)!=null,"Goal-specific immediate and month-end evidence visible in next meeting")
	var corrupt:Dictionary=receipt.duplicate(true)
	if corrupt.get("review",{}).has("goal_focus"):
		corrupt["review"]["goal_focus"]["after"]=int(focus["before"])+12345
		check(not saved._council_dispatch_review(corrupt["review"]).has("goal_focus"),"Inconsistent focused receipt is not presented as trusted evidence")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame

func _multi_headquarters_paths(ui,saver) -> void:
	var multiple:=Game.new()
	check(multiple.start("uk",0,["uk","no","pt"],"survival"),"Multi-country follow-up campaign")
	multiple.diplomacy.change("uk","no","peace")
	multiple.diplomacy.change("uk","pt","peace")
	var multi_home: int=multiple.goal["home"]
	for peer: String in ["no","pt"]:
		var multi_port: int=multiple.WORLD.data["homes"][peer]
		multiple.trade.foreign[peer]["food"]=30
		check(multiple.trade.add_route("uk",peer,"food",1,"buy",multi_home,multi_port,multiple.ports,multiple.diplomacy),"Add lawful separate food contract "+peer)
		multiple.record_foreign_council_action(peer,"supply","peace",multiple.trade.routes.back())
	check(multiple.advance(),"Separate countries reach actual monthly settlement")
	var multi_rows: Array[Dictionary]=multiple.headquarters_foreign_followups()
	check(multi_rows.size()>=2 and multi_rows.any(func(row):return row["partner"]=="no" and row.get("material")=="food") and multi_rows.any(func(row):return row["partner"]=="pt" and row.get("material")=="food"),"Both countries appear in follow-up")
	var old_campaign=ui.campaign
	ui._close_council()
	ui.campaign=multiple
	ui._show_game()
	ui._refresh_campaign()
	await process_frame
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	var second_follow: Button=ui.advisor_details.find_child("HeadquartersFollowupAction_1",true,false)
	check(second_follow!=null,"Second exact country has a visible review button")
	if second_follow!=null and multi_rows.size()>=2:
		var before_multiple: Dictionary=saver.snapshot(multiple)
		second_follow.pressed.emit()
		check(ui.advisor_category=="foreign" and ui.foreign_council_partner==multi_rows[1]["partner"] and ui._selected_headquarters_followup(multi_rows[1]["partner"])==multi_rows[1] and saver.snapshot(multiple)==before_multiple,"Second review opens its own country and material without writing")
	ui._close_council()
	ui.campaign=old_campaign
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _foreign_story_resource_paths(ui,saver) -> void:
	var g:=Game.new()
	check(g.start("uk",0,["uk","no","pt"],"survival"),"Ordinary multi-country campaign")
	g.diplomacy.change("uk","no","peace")
	g.diplomacy.change("uk","pt","peace")
	g.economy.resources["food"]=0
	g.economy.resources["steel"]=0
	g.economy.resources["parts"]=0
	g.economy.gold=480
	for port: Dictionary in g.ports:
		if port["owner"]=="uk" and int(port["id"])!=int(g.goal["home"]): port["owner"]="pt"
	g.trade.foreign["no"]["food"]=30
	g.trade.foreign["no"]["steel"]=0
	g.trade.foreign["no"]["parts"]=0
	g.trade.foreign["pt"]["food"]=0
	g.trade.foreign["pt"]["steel"]=30
	g.trade.foreign["pt"]["parts"]=30
	var prev=ui.campaign
	ui.campaign=g
	ui.playtest_session=false
	ui.advisor_category="foreign"
	ui.advisor_details_open=true
	ui.foreign_council_partner="no"
	ui.advisor_dialog.show()
	var before: Dictionary=saver.snapshot(g)
	var box:=VBoxContainer.new()
	ui._render_foreign_story_chapter(box,"no","peace",{})
	check(box.find_child("ForeignStoryImport_food",true,false)!=null and box.find_child("ForeignStoryImport_steel",true,false)==null,"Norway offers food only due to verified inventory")
	check(saver.snapshot(g)==before,"A chapter and all previews are read-only")
	check(box.find_child("ForeignContractLedgerArt",true,false)==null and box.find_child("ForeignContractAlternateArt",true,false)==null,"No story scene before verified receipts or follow-up offer")
	box.free()
	box=VBoxContainer.new()
	ui._render_foreign_story_chapter(box,"pt","peace",{})
	check(box.find_child("ForeignStoryImport_food",true,false)==null and box.find_child("ForeignStoryImport_steel",true,false)!=null and box.find_child("ForeignStoryImport_parts",true,false)!=null,"Portugal has different available choices")
	box.free()
	var choice: Dictionary=ui._foreign_council_choice("no","food_import")
	check(not choice.has("error") and choice.get("terms",{}).get("route",{}).get("partner")=="no","Exact confirmed resource quote belongs to the open country")
	if not choice.has("terms"):
		ui.campaign=prev
		return
	g.diplomacy.change("uk","no","war")
	box=VBoxContainer.new()
	ui._render_foreign_story_chapter(box,"no","war",{})
	var war_reply:=box.find_child("ForeignStoryReply",true,false) as Label
	check(war_reply!=null and war_reply.text.contains("응하지 않겠습니다") and box.find_child("ForeignStoryImport_food",true,false)==null,"Cross-country refusal reflects actual relation without offering illegal action")
	box.free()
	check(not ui._apply_foreign_council_choice(choice) and g.trade.routes.is_empty(),"Stale peace offer refuses after diplomatic terms change")
	g.diplomacy.change("uk","no","peace")
	var starting_cash: int=g.economy.gold
	var other_stock: int=g.trade.foreign["pt"]["food"]
	var supplier_stock: int=g.trade.foreign["no"]["food"]
	var supplier_cash: int=g.trade.treasury["no"]
	check(ui._apply_foreign_council_choice(choice) and g.trade.routes.size()==1 and g.economy.gold==starting_cash,"Confirmation consumes one route but no cash until settlement")
	check(not ui._apply_foreign_council_choice(choice) and g.trade.routes.size()==1,"Do not execute the same offer twice")
	g.trade.foreign["no"]["steel"]=30
	var steel: Dictionary=ui._foreign_council_choice("no","steel_import")
	check(steel.has("terms") and ui._apply_foreign_council_choice(steel) and g.trade.routes.size()==2,"One country can sign two material contracts")
	g.trade.foreign["no"]["steel"]=0
	check(g.advance(),"Settle a real turn")
	var case_data: Dictionary=g.foreign_council_cases.get("no",{})
	var shared: Dictionary=g.foreign_council_contracts("no")
	var receipt: Dictionary=shared.get("food",{}).get("receipt",{})
	check(shared.size()==2 and shared.get("steel",{}).get("receipt",{}).get("amount",-1)==0,"Only the affected material falls short")
	var follow_snapshot: Dictionary=saver.snapshot(g)
	var follow_rows: Array[Dictionary]=g.headquarters_foreign_followups()
	check(follow_rows.size()>=2 and follow_rows[0]==g.headquarters_foreign_followup() and follow_rows.any(func(row):return row.get("partner")=="no" and row.get("material")=="food") and follow_rows.any(func(row):return row.get("partner")=="no" and row.get("material")=="steel"),"Both dated contracts appear in priority follow-up without replacing the primary")
	check(follow_snapshot==saver.snapshot(g),"Reading all follow-ups is read-only")
	var saved_follow:=Game.new()
	check(saver.restore(saved_follow,follow_snapshot) and saved_follow.headquarters_foreign_followups()==follow_rows,"All follow-up evidence remains stable through save/load")
	var qty: int=int(receipt.get("amount",0))
	check(shared.get("food",{}).get("resource")=="food" and qty>0 and qty==choice["terms"]["delivered"],"‘Next chapter’ reads exact dated food receipt")
	check(g.trade.foreign["no"]["food"]==supplier_stock-qty and g.trade.foreign["pt"]["food"]==other_stock and g.trade.treasury["no"]==supplier_cash+qty*int(receipt.get("price",0)),"Only the affected supplier loses inventory and earns exact proceeds")
	var restored:=Game.new()
	check(saver.restore(restored,saver.snapshot(g)) and restored.foreign_council_cases["no"]==case_data,"Chapter consequence persists through save/load")
	box=VBoxContainer.new()
	ui._render_foreign_story_chapter(box,"no","peace",case_data)
	var outcome:=box.find_child("ForeignStoryResult",true,false) as Label
	check(outcome!=null and outcome.text.contains("식량") and outcome.text.contains("실제 입고") and outcome.text.contains("실제 지급 40백만"),"Later chapter states exact material, delivery and supplier proceeds")
	check(box.find_child("ForeignContract_steel",true,false)!=null and box.find_child("ForeignContractAlternative_steel",true,false)!=null,"Failed steel delivery proposes an available third country")
	check(box.find_child("ForeignContractAlternative_food",true,false)==null,"Delivered food proposes maintenance rather than a needless switch")
	var ledgers:=box.find_child("ForeignContractLedgerArt",true,false) as TextureRect
	var alternate_art:=box.find_child("ForeignContractAlternateArt",true,false) as TextureRect
	check(ledgers!=null and ledgers.texture!=null and ledgers.texture.get_size()==Vector2(700,438),"Two actual settlements display the original receipt scene")
	check(alternate_art!=null and alternate_art.texture!=null and alternate_art.texture.get_size()==Vector2(700,438),"Verified counterparty offer displays alternate port scene")
	check(ledgers!=null and alternate_art!=null and ledgers.mouse_filter==Control.MOUSE_FILTER_IGNORE and alternate_art.mouse_filter==Control.MOUSE_FILTER_IGNORE and alternate_art.custom_minimum_size.y<=76.0,"Optional art does not capture gestures or crowd out mobile decisions")
	var revision:=Game.new()
	check(saver.restore(revision,saver.snapshot(g)),"Copy actual two-contract state for negotiation")
	var steel_slot:=revision.foreign_council_route_index("no",revision.foreign_council_contracts("no")["steel"])
	var food_slot:=revision.foreign_council_route_index("no",revision.foreign_council_contracts("no")["food"])
	var no_port:=int(revision.trade.routes[steel_slot]["destination"])
	var home:=int(revision.trade.routes[steel_slot]["origin"])
	check(revision.trade.add_route("uk","no","oil",1,"buy",home,no_port,revision.ports,revision.diplomacy) and revision.trade.add_route("uk","no","parts",1,"buy",home,no_port,revision.ports,revision.diplomacy),"Test all four route slots occupied")
	var stable: Array=revision.trade.routes.duplicate(true)
	var reduced:=Budget.material_review(revision,"no","food")
	check(not reduced.get("reduce",{}).is_empty(),"Delivering route supports a reduced contract")
	if not reduced.get("reduce",{}).is_empty():
		var cash: int=revision.economy.gold
		check(Budget.confirm_material_review(revision,"reduce",reduced) and revision.trade.routes[food_slot]["quantity"]<stable[food_slot]["quantity"] and revision.economy.gold==cash,"Renegotiate only quoted route without paying in advance")
		check(not Budget.confirm_material_review(revision,"reduce",reduced),"Reject a reused term sheet")
	var revised:=Budget.material_review(revision,"no","steel")
	check(not revised.get("switch",{}).is_empty() and revised.get("switch",{}).get("route",{}).get("partner")=="pt","Alternative supplier can reuse a full slot")
	if not revised.get("switch",{}).is_empty():
		revision.diplomacy.change("uk","pt","war")
		check(not Budget.confirm_material_review(revision,"switch",revised) and revision.trade.routes[steel_slot]["partner"]=="no","Invalidated diplomatic conditions leave the original route untouched")
		revision.diplomacy.change("uk","pt","peace")
		var before_switch: Array=revision.trade.routes.duplicate(true)
		check(Budget.confirm_material_review(revision,"switch",revised) and revision.trade.routes.size()==4 and revision.trade.routes[steel_slot]["partner"]=="pt","Switch exactly the selected route even with all slots filled")
		for slot in range(before_switch.size()):
			if slot!=steel_slot: check(revision.trade.routes[slot]==before_switch[slot],"Other contracts untouched")
		check(revision.foreign_council_contracts("no")["steel"]["receipt"]["amount"]==0,"Preserve the previous supplier's dated outcome")
		var restarted:=Game.new()
		check(saver.restore(restarted,saver.snapshot(revision)) and restarted.foreign_council_contracts("pt")["steel"]["previous_partner"]=="no","Save and restore the negotiation across countries")
		var wallet: int=restarted.trade.treasury["pt"]
		check(restarted.advance(),"Settle switched contract in the campaign")
		var actual_steel: Dictionary=restarted.foreign_council_contracts("pt")["steel"].get("receipt",{})
		check(int(actual_steel.get("amount",0))>0 and restarted.trade.treasury["pt"]-wallet==int(actual_steel.get("amount",0))*int(actual_steel.get("price",0)),"New partner receives exactly the proceeds reported by actual settlement")
	var pause: Dictionary=ui._foreign_council_choice("no","pause_steel")
	var steel_index:=g.foreign_council_route_index("no",shared.get("steel",{}))
	var food_index:=g.foreign_council_route_index("no",shared.get("food",{}))
	check(not pause.is_empty() and ui._apply_foreign_council_choice(pause) and g.trade.routes[steel_index].get("paused",false) and not g.trade.routes[food_index].get("paused",false),"Pause changes only the quoted material route")
	check(not ui._apply_foreign_council_choice(pause),"Stale pause does not toggle a second time")
	check(g.advance() and g.foreign_council_contracts("no")["steel"]["receipt"]["status"]=="paused","The next turn reports the actual pause rather than invented stock movement")
	print("FOREIGN_STORY_CASE ",JSON.stringify({"no":case_data,"pt_choices":["steel","parts"],"supplier_gain":g.trade.treasury["no"]-supplier_cash}))
	box.free()
	ui._close_council()
	ui.campaign=prev

func _steel_two_meetings(ui,saver) -> void:
	var seed:=Game.new()
	check(seed.start("uk",0,["uk","no","pt","nl"],"survival"),"Steel market campaign fixture")
	for nation: String in ["no","pt","nl"]: seed.diplomacy.change("uk",nation,"peace")
	seed.diplomacy.change("nl","no","peace")
	seed.diplomacy.change("nl","pt","peace")
	var home: int=seed.goal["home"]
	var no_port:=seed.ports.find_custom(func(p):return p["owner"]=="no")
	var nl_port:=seed.ports.find_custom(func(p):return p["owner"]=="nl")
	if no_port<0 or nl_port<0:
		check(false,"Fixture retains both suppliers and buyer ports")
		return
	for port in seed.ports:
		if port["owner"]=="uk" and port["id"]!=home: port["owner"]="pt"
	seed.ports[nl_port]["region"]=seed.ports[no_port]["region"]
	seed.economy.resources["steel"]=0
	seed.economy.gold=420
	seed.trade.foreign["no"]["steel"]=18
	seed.trade.foreign["pt"]["steel"]=60
	seed.trade.foreign["nl"]["steel"]=0
	seed.ai.economies["nl"].resources["steel"]=5
	seed.ai.economies["nl"].gold=240
	seed.ai.economies["pt"].resources["steel"]=100
	for resource in ["steel","parts","oil","food"]:
		check(seed.trade.add_route("uk","no",resource,20,"buy",home,no_port,seed.ports,seed.diplomacy),"Four occupied route slots "+resource)
		if resource!="steel": seed.trade.routes.back()["paused"]=true
	seed.record_foreign_council_action("no","supply","peace",seed.trade.routes[0],{"delivered":20,"price":3})
	var snapshot: Dictionary=saver.snapshot(seed)
	var baseline:=Budget.forecast(seed)
	check(snapshot==saver.snapshot(seed),"Steel forecast leaves every live wallet and stock unchanged")
	check(int(baseline["last_trade"][0].get("amount",0))==10,"Eight rival units compete with a twenty-unit order for eighteen units")
	var ledger:=Game.new()
	check(saver.restore(ledger,snapshot),"Restore exact pre-negotiation fixture")
	var buyer_cash: int=ledger.ai.economies["nl"].gold
	var buyer_steel: int=ledger.ai.economies["nl"].resources["steel"]
	var supplier_cash: int=ledger.trade.treasury["no"]
	var bids:=ledger.trade.allocate_rival_steel(ledger,ledger.ports,ledger.economy,true)
	check(bids.size()==1 and bids[0]["buyer"]=="nl" and bids[0]["supplier"]=="no","Identify the actual third country and supplier")
	check(not bids.is_empty() and ledger.trade.foreign["no"]["steel"]==10 and ledger.trade.treasury["no"]==supplier_cash+bids[0]["paid"] and ledger.ai.economies["nl"].gold==buyer_cash-bids[0]["paid"] and ledger.ai.economies["nl"].resources["steel"]==buyer_steel+bids[0]["amount"],"Rival purchase conserves cash and stock")
	check(saver.restore(ledger,snapshot),"Reset from the same save before non-competition checks")
	ledger.trade.foreign["no"]["steel"]=45
	check(ledger.trade.allocate_rival_steel(ledger,ledger.ports,ledger.economy,true).is_empty(),"Sufficient stock for both orders triggers no artificial competition")
	ledger.trade.foreign["no"]["steel"]=18
	ledger.diplomacy.change("nl","no","war")
	check(ledger.trade.allocate_rival_steel(ledger,ledger.ports,ledger.economy,true).is_empty(),"War blocks a rival order")
	var previous=ui.campaign
	var runs: Dictionary={}
	for action in ["keep","switch"]:
		var g:=Game.new()
		check(saver.restore(g,snapshot),"Restore matching campaign for "+action)
		var review:=Budget.material_review(g,"no","steel")
		if action=="switch":
			check(not review.get("switch",{}).is_empty(),"Offer reachable alternative from the occupied slot")
			if review.get("switch",{}).is_empty(): continue
			check(Budget.confirm_material_review(g,"switch",review),"Confirm one negotiated switch")
		check(g.advance() and g.advance(),"Settle two future meetings in "+action)
		var report:=g.steel_meeting_followups()
		check(report.size()==2,"Two actual meetings, not a forecast "+action)
		if report.size()!=2: continue
		var restored:=Game.new()
		check(saver.restore(restored,saver.snapshot(g)) and restored.steel_meeting_followups()==report,"Save/load preserves both actual reports "+action)
		var cash_row: Dictionary=g.victory.council_progress(g)["rows"].filter(func(r):return r["name"]=="보유 자금")[0]
		check(report[-1]["cash"]==cash_row["actual"] and report[-1]["cash_goal"]==cash_row["target"],"Report uses the existing victory evaluator without changing the goal")
		ui.campaign=g
		var page:=VBoxContainer.new()
		ui._render_steel_meeting_followup(page,g.trade.routes[0]["partner"])
		var panel:=page.find_child("SteelCouncilFollowup",true,false)
		check(panel!=null,"Active country's meeting renders recent outcomes")
		if action=="keep": check(report[0]["rivals"].size()==1 and report[0]["arrivals"][0]["amount"]==10 and report[1]["arrivals"][0]["amount"]==0,"First actual competing purchase consumes eight units; next month records exhausted stock")
		if action=="switch": check(report[0]["rivals"].is_empty() and report[0]["arrivals"][0]["amount"]==20 and report[1]["arrivals"][0]["amount"]==20,"Plentiful alternate honors both months without invented competition")
		runs[action]=report
		page.free()
	check(runs.size()==2 and runs.get("keep",[{},{}])[-1].get("cash",0)>runs.get("switch",[{},{}])[-1].get("cash",0),"More steel has a real cash tradeoff, not a free reward")
	ui.campaign=previous

func _month_port_change_followup(ui,saver) -> void:
	var previous=ui.campaign
	var original_size:=root.size
	for width: int in [360,412]:
		var g:=Game.new()
		check(g.start("uk",0,["uk","de","us","jp"]) and g.advance(),"Start a playable ordinary campaign and settle its first month")
		var loss: int=g.ports.find_custom(func(p):return p["owner"]=="uk" and p["id"]!=g.goal["home"])
		var gain: int=g.ports.find_custom(func(p):return p["owner"]=="de")
		check(loss>=0 and gain>=0,"Both sides have ports in the month-end exchange fixture")
		if loss<0 or gain<0: continue
		var before:=g._port_watch()
		var owned:=g.owned_count()
		g.ports[loss]["owner"]="de"
		g.ports[gain]["owner"]="uk"
		g.chronicle.back()["port_report"]=g._port_turn_report(before)
		check(g.owned_count()==owned,"One lost and one gained leave the total unchanged")
		var restored:=Game.new()
		var checkpoint: Dictionary=saver.snapshot(g)
		check(saver.restore(restored,checkpoint),"Existing save retains both validated changes")
		ui.campaign=restored
		ui.playtest_session=false
		ui.headquarters_emergency.clear()
		ui._close_council()
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		ui._toggle_advisors()
		await process_frame
		await process_frame
		var changes: Dictionary=ui._council_month_ports()
		check(changes.get("lost",[])==[loss] and changes.get("gained",[])==[gain],"The next meeting keeps loss and gain separate")
		var opponents: Array[String]=ui._enemy_roster()
		ui._detect_emergency(opponents,owned)
		ui._detect_emergency(opponents,owned)
		check(ui.headquarters_emergency.count("아군 항구 상실 · 1곳")==1,"An equal exchange still has exactly one loss warning")
		ui.headquarters_emergency.clear()
		ui._detect_emergency(opponents,-1)
		check(ui.headquarters_emergency.is_empty(),"A same-turn diplomatic review doesn't replay the monthly port emergency")
		var upper: Control=ui.advisor_details.find_child("RegularCouncilHeadquartersBrief",true,false)
		var panel: Control=upper.find_child("HeadquartersPortFollowup",true,false) if upper!=null else null
		check(panel!=null,"Actual events appear inside the next upper directive")
		if panel==null: continue
		var both: Label=panel.find_child("HeadquartersPortCounts",true,false)
		var loss_label: Label=panel.find_child("HeadquartersPortLosses",true,false)
		var gain_label: Label=panel.find_child("HeadquartersPortGains",true,false)
		check(both!=null and both.text.contains("상실 1곳") and both.text.contains("획득 1곳"),"The summary shows both counts")
		check(loss_label!=null and gain_label!=null and loss_label.text.contains(ui._port_name(loss)) and gain_label.text.contains(ui._port_name(gain)),"Both actual port names are visible")
		var answer: Button=panel.find_child("HeadquartersPortResponse",true,false)
		var goals: Button=panel.find_child("HeadquartersPortGoals",true,false)
		check(answer!=null and goals!=null and answer.size.y>=44 and goals.get_global_rect().end.x<=ui.get_viewport().get_visible_rect().end.x+1,"Both next actions fit the scaled mobile view")
		var unchanged: Dictionary=saver.snapshot(restored)
		ui._open_month_port_followup(restored.turn-1,"response")
		check(ui.advisor_category=="priority" and saver.snapshot(restored)==unchanged,"A stale turn link neither navigates nor issues an order")
		if goals!=null: goals.pressed.emit()
		await process_frame
		check(ui.council_victory_expanded and ui.advisor_details.find_child("CouncilVictoryProgress",true,false)!=null and saver.snapshot(restored)==unchanged,"Victory details open without spending or dispatching")
		var next: Button=ui.advisor_details.find_child("HeadquartersPortResponse",true,false)
		if next!=null: next.pressed.emit()
		await process_frame
		check((ui.advisor_category=="fleets" or ui.warning_comparison_port>=0) and saver.snapshot(restored)==unchanged,"Response opens the relevant agenda without issuing an order")
		restored.turn+=1
		check(ui._council_month_ports().is_empty(),"A stale settlement is not replayed in later meetings")
		ui.headquarters_emergency.clear()
		ui._close_council()
	ui.campaign=previous
	root.size=original_size
	ui._show_game()
	ui._refresh_campaign()
	await process_frame

func _fleet_battle_review_and_receipt(ui,saver) -> void:
	var original=ui.campaign
	var old_size:=root.size
	for width: int in [360,412]:
		var g:=Game.new()
		check(g.start("jp",2,["jp","us","uk","cn"]),"Ordinary 1941 campaign supports the fleet-to-battle flow")
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		root.size=Vector2i(width,740)
		var own: Array=g.naval.fleets.filter(func(f):return f["side"]=="jp")
		var enemy: Array=g.naval.fleets.filter(func(f):return f["side"]=="us")
		check(not own.is_empty() and enemy.size()>=2,"Fixture has two enemy fleets")
		if own.is_empty() or enemy.size()<2: continue
		var fleet: Dictionary=own[0]
		var origin: int=fleet["port"]
		var near: Array=g.ai.adjacent_ports(origin)
		check(not near.is_empty(),"Fixture has a distinct adjacent destination")
		if near.is_empty(): continue
		var port: int=near[0]
		var far: int=g.ports.find_custom(func(p):return not g.combat.in_battle_range(origin,int(p["id"])))
		check(far>=0,"Fixture also has a route outside battle range")
		if far<0: continue
		g.diplomacy.change("jp","us","war")
		g.ports[port]["owner"]="us"
		for f: Dictionary in enemy: f["port"]=far
		enemy[0]["port"]=port
		enemy[1]["port"]=origin
		ui._open_tab(0)
		ui._select_value(ui.fleet_choice,int(fleet["id"]))
		ui.fleet_choice.item_selected.emit(ui.fleet_choice.selected)
		ui._map_port(port)
		await process_frame
		await process_frame
		var review: Button=ui.fleet_battle_review_button
		check(review.is_visible_in_tree() and review.text.contains(ui._port_name(port)) and review.size.y>=44 and review.get_global_rect().end.x<=ui.get_viewport().get_visible_rect().end.x+1,"Destination offers a visible touch-size battle review")
		var before: Dictionary=saver.snapshot(g)
		review.pressed.emit()
		await process_frame
		check(ui.tabs.current_tab==3 and ui.battle_review_port==port and ui.battle_review_notice.text.contains(ui._port_name(port)),"Shortcut opens the exact port in the battle tab")
		check(ui.enemy_choice.item_count==1 and ui.enemy_choice.get_item_metadata(0)==enemy[0]["id"],"Only the selected port's hostile fleet is offered")
		check(ui.enemy_choice.selected==-1 and ui.battle_direct_button.disabled and ui.battle_auto_button.disabled and saver.snapshot(g)==before,"No target is armed and preview doesn't spend fuel, action or change ownership")
		ui.battle_review_clear.pressed.emit()
		check(ui.battle_review_port==-1 and ui.enemy_choice.item_count>=2 and saver.snapshot(g)==before,"All nearby opponents can be viewed without acting")
		ui._open_tab(0)
		g.diplomacy.change("jp","us","peace")
		var peaceful: Dictionary=saver.snapshot(g)
		ui._open_fleet_battle_review()
		check(ui.tabs.current_tab==0 and saver.snapshot(g)==peaceful,"A stale shortcut does not cross a changed diplomatic relation")
		g.diplomacy.change("jp","us","war")
		ui._map_port(port)
		ui._open_fleet_battle_review()
		check(ui._select_value(ui.enemy_choice,enemy[0]["id"]),"Player can explicitly select the one defender")
		ui.enemy_choice.item_selected.emit(ui.enemy_choice.selected)
		var current_oil: int=g.economy.resources["oil"]
		ui._apply_auto_battle(fleet["id"],enemy[0]["id"])
		check(g.economy.resources["oil"]==current_oil-2 and fleet["used"]==g.turn,"Only actual battle consumes 200 tonnes and the action")
		check(ui.battle_result.text.contains("자동전투 결과") and ui.battle_result.text.contains("현재 소유 · "+ui._nation_name("us")) and ui.battle_result.text.contains(ui._port_name(port)) and g.ports[port]["owner"]=="us","Actual result identifies the battlefield and unchanged ownership")
		var post_battle:Dictionary=saver.snapshot(g)
		check(ui.battle_map_result_button.visible,"Actual result exposes map navigation")
		ui.battle_map_result_button.pressed.emit();await process_frame
		check(ui.active_game_page==-1 and ui.selected_port==port and ui.quick_status.text.contains("자동전투 결과") and saver.snapshot(g)==post_battle,"Map displays actual receipt location without issuing an order")
		ui._open_tab(0)
	ui.campaign=original
	root.size=old_size
	ui._show_game()
	ui._refresh_campaign()
	await process_frame


func _many_council_receipts(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var g:=Game.new()
	var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[0])]["defaults"]["uk"]["4"].duplicate()
	check(g.start("uk",0,peers),"Large council fixture starts")
	Historic.apply_resources(g,true)
	g.enable_staff_council()
	g.economy.gold=100000
	ui._close_council();ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740);await process_frame
	ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	ui.council_civil_open=true;ui.council_civil_kind="commerce"
	var executed:int=0
	var expected_cost:int=0
	var starting_cash:int=g.economy.gold
	var first:String=""
	for id:int in range(g.ports.size()):
		if g.ports[id]["owner"]!="uk":continue
		var q:Dictionary=g.government.civil_investment_quote(g,id,"commerce")
		if q.has("error"):continue
		var held:=Budget.forecast(g)
		var plan:=Budget.forecast(g,{},{"role":"civil_investment","quote":q})
		var authors:Dictionary={"person":str(ui._council_speaker("administration",{"port":id}).get("key","")),"finance":str(ui._council_speaker("finance").get("key",""))}
		if ui._execute_council_civil(q,held,plan,g.turn,authors):
			executed+=1;expected_cost+=int(q["cash"])
			if executed==1:first=g.council_dispatches.back()["title"]
		if executed==10:break
	check(executed==10 and g.council_dispatches.size()==10 and g.council_dispatches[0]["title"]==first,"Ten confirmed investments keep the first through tenth receipts")
	check(g.economy.gold==starting_cash-expected_cost,"Actual cash charges remain exact")
	var before:Dictionary=saver.snapshot(g)
	ui._refresh_first_turn();await process_frame
	var current:Control=ui.advisor_details.find_child("CurrentCouncilDispatch",true,false)
	var toggle:Button=current.find_child("CurrentCouncilDispatchToggle",true,false) if current!=null else null
	check(toggle!=null and current.find_child("CurrentCouncilResult_9",true,false)==null,"Current council starts compact, exposes full history")
	if toggle!=null:
		toggle.pressed.emit();await process_frame
		current=ui.advisor_details.find_child("CurrentCouncilDispatch",true,false)
		var oldest:Label=current.find_child("CurrentCouncilResult_9",true,false) if current!=null else null
		check(oldest!=null and oldest.text==first,"Earliest executed decision visible before advancing")
	check(before==saver.snapshot(g),"Expanding receipts spends nothing")
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(before))) and restored.council_dispatches==g.council_dispatches,"Ten unsettled records retain order through reload")
	check(restored.advance() and restored.last_council_dispatches().size()==10,"All ten decisions enter the actual next-month report")
	var evaluated:Array=restored.last_council_dispatches().filter(func(row):return row.get("review",{}).get("advice",{}).has("outcome"))
	check(evaluated.size()==10,"All ten original advisers' investment outcomes settle")
	if not evaluated.is_empty():
		var old:Dictionary=evaluated[0]
		var person:String=old["review"]["advice"]["person"]
		check(not person.is_empty() and Game.NationalStaff.known(person,"uk"),"Historical named specialist is recognized in evidence")
		check(not restored.council_advice_record(person,"administration")["last"].is_empty(),"Specialist retains actual performance in council")
		var archive:=Game.new()
		check(saver.restore(archive,saver.snapshot(restored)),"Specialist archival fixture restores")
		for row:Dictionary in archive.last_council_dispatches():archive._archive_council_advice(row)
		var prior:Dictionary=archive.council_reputation.duplicate(true)
		archive.restore_council_reputation(prior)
		check(archive.council_reputation==prior and archive.council_reputation.get("administration",{}).has(person),"Historical specialists' settled trust survives archive readback")

	var settled_copy:=Game.new()
	check(saver.restore(settled_copy,JSON.parse_string(JSON.stringify(saver.snapshot(restored)))) and settled_copy.last_council_dispatches()==restored.last_council_dispatches(),"All ten settled records survive reload")
	ui._close_council();ui.campaign=settled_copy;ui._show_game();ui._refresh_campaign();await process_frame
	ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
	var story:Control=ui.advisor_details.find_child("NationalStoryCouncil",true,false)
	var more:Button=story.find_child("NationalStoryResultsToggle",true,false) if story!=null else null
	check(more!=null and story.find_child("NationalStoryResult_9",true,false)!=null,"Next council includes every confirmed order")
	if more!=null:
		more.pressed.emit()
		var compare:Button=story.find_child("NationalStoryResultCompare_9",true,false)
		if compare!=null:compare.pressed.emit()
		var detail:Control=story.find_child("NationalStoryResultDetails_9",true,false)
		check(detail!=null and detail.visible and detail.find_child("CouncilCivilActualOutcome",true,false)!=null,"Earliest order has an actual month-end comparison")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame

func _government_personnel_paths(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var campaigns:=0
	var covered:=0
	var expected_covered:=0
	for index:int in range(Game.YEARS.size()):
		for side:String in Game.GOALS.data.keys():
			var g:=Game.new()
			var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[index])]["defaults"][side]["4"].duplicate()
			check(g.start(side,index,peers),"Personnel roster starts "+side)
			Historic.apply_resources(g,true);g.enable_staff_council()
			ui.campaign=g;ui.playtest_session=false
			var snap:Dictionary=saver.snapshot(g)
			var listed:Array=ui._government_personnel_candidates().map(func(p):return p["en"])
			var roles:Array=ui._government_staff_roles()
			check(roles.size()==7 and listed.size()==Game.NationalStaff.candidates(side,g.current_date()).size(),"Dated candidate list and seven roles "+side)
			var expected:Dictionary=Game.NationalStaff.opening(side,g.current_date())
			check(g.government.appointments==expected,"Every dated opening appointment is reachable "+side+str(g.current_date()))
			expected_covered+=expected.size()
			for role:String in g.government.appointments:
				var person:String=g.government.appointments[role]
				check(listed.count(person)==1 and role in ui._government_eligible_roles(person),"Appointed historical specialist selectable in general roster "+side+"/"+role)
				covered+=1
			check(saver.snapshot(g)==snap,"Roster listing and eligibility do not issue orders "+side)
			campaigns+=1
	# The historical Nordic additions add 21 named seats across the 162 starts.
	# Keep the explicit coverage guard as well as the per-start roster comparison.
	check(campaigns==162 and covered==861 and expected_covered==861,"162 starts and all 861 appointed roles covered")
	var uk:=Game.new()
	check(uk.start("uk",0,["uk","de","us","pt"]),"British specialist UI fixture")
	Historic.apply_resources(uk,true);uk.enable_staff_council()
	ui._close_council();ui.campaign=uk;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740);await process_frame
	var held:Dictionary=saver.snapshot(uk)
	check(ui._select_value(ui.person_choice,"John Simon"),"Actual general personnel dropdown selects historical Chancellor")
	ui._refresh_person_art()
	check(ui.person_art_note.text.contains("민간 복장") and ui.person_art_note.text.contains("재정담당관") and ui.person_art.texture!=null,"Correct civilian dress and actual eligible role")
	check(ui._select_value(ui.staff_role,"operations"),"Seven role selector includes operations")
	ui._refresh_government_staff_actions()
	check(ui.government_appoint_button.disabled,"Ineligible specialist cannot be appointed from general screen")
	check(ui._select_value(ui.staff_role,"finance"),"Finance role available")
	ui._refresh_government_staff_actions()
	check(ui.government_appoint_button.disabled and not ui.government_remove_button.disabled,"Current office shows remove but not duplicate appointment")
	ui.government_person_info.pressed.emit();await process_frame
	var detail:Window=root.find_child("CouncilPersonDetails",true,false)
	check(detail!=null and detail.find_child("GovernmentEligibleRoles",true,false)!=null,"Actual mobile-sized personnel detail shows eligible offices")
	if detail!=null:
		check(detail.find_child("GovernmentEligibleRoles",true,false).text.contains("재정담당관"),"Detail displays correct specialist authority")
		detail.confirmed.emit();await process_frame
	check(saver.snapshot(uk)==held,"Opening detail and changing role selector consumes no resources")
	# The current-month pool must drop an expired specialist, not retain a ghost.
	uk.turn+=12;ui._refresh_government()
	check(not ui._government_personnel_candidates().any(func(p):return p["en"]=="John Simon"),"Expired official not retained in current personnel candidates")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame

func _same_country_agreement_outcomes(ui,saver) -> void:
	var prior=ui.campaign
	var prior_size:=root.size
	for reverse:bool in [false,true]:
		var g:=Game.new()
		check(g.start("uk",0,["uk","no","pt"],"survival"),"Same-country agreement fixture starts")
		g.diplomacy.change("uk","no","peace");g.diplomacy.change("uk","pt","peace")
		g.economy.gold=480
		for material:String in ["food","steel","parts"]:g.economy.resources[material]=0
		for port:Dictionary in g.ports:
			if port["owner"]=="uk" and int(port["id"])!=int(g.goal["home"]):port["owner"]="pt"
		g.trade.foreign["no"]["food"]=30
		ui._close_council();ui.campaign=g;ui.playtest_session=false
		ui._show_game();ui._refresh_campaign();await process_frame
		ui.advisor_category="foreign";ui.advisor_details_open=true;ui.foreign_council_partner="no";ui.advisor_dialog.show()
		var cash:int=g.economy.gold
		var orders:Array=["food_import","treaty"] if reverse else ["treaty","food_import"]
		for action:String in orders:
			var quote:Dictionary=ui._foreign_council_choice("no",action)
			check(not quote.has("error") and ui._apply_foreign_council_choice(quote),"Real confirmation for "+action)
			check(not ui._apply_foreign_council_choice(quote),"No duplicate charge or route "+action)
		check(g.government.treaties.has("no") and g.trade.routes.size()==1 and g.economy.gold==cash-30,"Real bilateral agreement and supply separate costs")
		check(g.foreign_council_agreements("no").has("treaty") and g.foreign_council_contracts("no").has("food"),"Both decisions retained before settlement")
		var restored:=Game.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.foreign_council_cases==g.foreign_council_cases,"Both decisions persist in save before settlement")
		check(restored.advance(),"Actual monthly settlement")
		var rows:Array=restored.headquarters_foreign_followups()
		var agreements:Array=rows.filter(func(row):return row["partner"]=="no" and row["action"]=="treaty")
		var trade:Array=rows.filter(func(row):return row["partner"]=="no" and row.get("material","")=="food")
		check(agreements.size()==1 and trade.size()==1,"Both distinct results reach next council regardless of order")
		if agreements.size()!=1 or trade.size()!=1:continue
		check(agreements[0]["agreement_held"]==restored.government.treaties.has("no"),"Actual treaty status not inferred from contract")
		check(trade[0]["contract"]["receipt"]["amount"]==restored.trade.last[0]["amount"],"Actual food receipt remains linked")
		var outcome:=Game.new()
		check(saver.restore(outcome,JSON.parse_string(JSON.stringify(saver.snapshot(restored)))) and outcome.headquarters_foreign_followups()==rows,"Both actual month results survive reload")
		# A legacy save has no invented separate agreement; a malformed agreement key is ignored.
		var malformed:Dictionary=saver.snapshot(restored)
		malformed["foreign_council_cases"]["no"]["agreements"]["extend"]={"turn":1,"action":"treaty","before":"peace","after":"peace"}
		var clean:=Game.new()
		check(saver.restore(clean,malformed) and not clean.foreign_council_agreements("no").has("extend"),"Malformed agreement record cannot fabricate an outcome")
		ui._close_council();ui.campaign=outcome;ui._show_game();ui._refresh_campaign();root.size=Vector2i(360,740);await process_frame
		ui._toggle_advisors();ui._choose_advisor_category("priority");await process_frame
		var held:Dictionary=saver.snapshot(outcome)
		var index:int=rows.find(agreements[0])
		var button:Button=ui.advisor_details.find_child("HeadquartersFollowupAction" if index==0 else "HeadquartersFollowupAction_%d" % index,true,false)
		check(button!=null,"Agreement has its own priority follow-up control")
		if button!=null:
			button.pressed.emit();await process_frame
			check(ui.foreign_council_partner=="no" and ui.advisor_details.find_child("ForeignAgreementActual",true,false)!=null and saver.snapshot(outcome)==held,"Agreement review opens actual status without changing economy")
		# After a later relationship change, do not present a cancelled treaty as maintained.
		outcome.government.treaties.erase("no")
		var lost:Array=outcome.headquarters_foreign_followups().filter(func(row):return row["partner"]=="no" and row["action"]=="treaty")
		check(lost.size()==1 and not lost[0]["agreement_held"],"Lost agreement displayed even with unchanged peace relation")
	ui._close_council();ui.campaign=prior;root.size=prior_size;ui._show_game();ui._refresh_campaign();await process_frame

func _review_opening_economy_and_dock(ui,saver) -> void:
	var previous=ui.campaign
	var previous_size:=root.size
	var results:Dictionary={}
	var positive:Array[String]=[]
	var date_profiles:Dictionary={}
	for side:String in Game.GOALS.data.keys():
		var unique:Array=[]
		for index:int in range(Game.YEARS.size()):
			var g:=Game.new()
			var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[index])]["defaults"][side]["4"].duplicate()
			check(g.start(side,index,peers),"Regular MUSE opening "+side)
			var profile:Dictionary=Historic.configure_regular(g);g.enable_staff_council()
			check(not profile.is_empty() and g.economy.resources["oil"]==profile["oil"],"Actual dated resources "+side)
			check(not str(profile.get("national_focus","")).is_empty() and not str(profile.get("national_priority","")).is_empty(),"All opening scenarios have country-specific economic guidance "+side)
			check(g.economy.gold==profile["gold"] and g.economy.resources.keys().all(func(key):return g.economy.resources[key]==profile[key]),"Actual starting assets match national profile "+side)
			if not date_profiles.has(index):date_profiles[index]=[]
			var signature:=str([g.economy.gold,g.economy.resources])
			date_profiles[index].append(signature)
			var opening_restore:=Game.new()
			check(saver.restore(opening_restore,saver.snapshot(g)) and opening_restore.economy.gold==g.economy.gold and opening_restore.economy.resources==g.economy.resources,"Opening save retains differentiated assets "+side)
			var opening:Array=[g.economy.gold,g.economy.resources.duplicate(true),g.owned_count()]
			if opening not in unique:unique.append(opening)
			var own_fleets:Array=g.naval.fleets.filter(func(f):return f["side"]==side)
			var clean:=true
			for f:Dictionary in own_fleets:
				clean=clean and g.ports[int(f["port"])]["owner"]==side
				for key:String in f["ships"]:clean=clean and Game.Hull.spec(key)["side"]==side
			check(clean and not own_fleets.is_empty(),"No foreign ship or base in opening "+side)
			check(WebBrief.flag(side,g.year,g.start_month)!=null,"Dated naval flag "+side)
			var held:Dictionary=saver.snapshot(g)
			var estimate:Dictionary=Budget.forecast(g)
			var alert:Array=g.current_port_alerts()
			check(saver.snapshot(g)==held,"Forecast and port warning read only "+side)
			if not g.advance():check(false,"Actual month advances "+side);continue
			var record:Dictionary=g.last_settlement_record()
			var oil:Dictionary=g.oil_month_report(record)
			check(not oil.is_empty() and oil["domestic"]==estimate["production_delta"]["oil"],"Actual domestic oil matches forecast "+side)
			if g.economy.oil_sector_rate>0 and oil.get("domestic",0)>0 and side not in positive:positive.append(side)
			var later:=Game.new()
			check(saver.restore(later,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and later.economy.oil_sector_rate==g.economy.oil_sector_rate and later.oil_month_report(later.last_settlement_record())==oil,"Oil flow and rate survive reload "+side)
			var changes:Dictionary=g.port_month_review(record)
			var valid:=true
			for event:Dictionary in changes.get("events",[]):
				valid=valid and not (event["captured"] and event["from"]==event["to"])
			check(valid,"No self capture claim "+side)
		results[side]=unique.size()
		check(unique.size()>1,"Country varies across opening dates "+side)
	for index:int in date_profiles:
		var distinct:Array=[]
		for signature:String in date_profiles[index]:
			if signature not in distinct:distinct.append(signature)
		check(distinct.size()>=24,"At least 24 distinct national asset profiles at each date "+str(index))
	check(results.size()==27 and positive.has("us") and positive.has("su") and positive.has("ro"),"162 openings and three major modeled domestic oil producers")
	print("MUSE_REGULAR_OPENINGS ",JSON.stringify(results)," POSITIVE ",positive)
	var fixture:=Game.new()
	check(fixture.start("jp",0,["jp","cn","us","uk"]),"Phone campaign fixture")
	Historic.configure_regular(fixture);fixture.enable_staff_council()
	ui.campaign=fixture;ui.playtest_session=false
	ui._show_game();ui._refresh_campaign();root.size=Vector2i(360,740)
	await process_frame;ui._setup_columns();await process_frame
	check(ui.compact_game_dock.is_visible_in_tree() and ui.compact_game_dock.get_global_rect().end.y<=ui.get_viewport_rect().size.y,"Fixed 360px commands inside viewport")
	var frozen:Dictionary=saver.snapshot(fixture)
	ui._compact_open_menu()
	check(ui.secondary_navigation.visible and saver.snapshot(fixture)==frozen,"Dock menu is navigation only")
	# Switching campaigns via the real UI rebuilds all selected ship/yard data.
	for pair:Array in [["us",5],["ro",4],["jp",0]]:
		var next:=Game.new()
		var peers:Array=next.scenario.ANCHORS.data[str(Game.YEARS[pair[1]])]["defaults"][pair[0]]["4"].duplicate()
		check(next.start(pair[0],pair[1],peers),"Actual campaign switch")
		Historic.configure_regular(next);next.enable_staff_council()
		ui._close_council();ui.campaign=next;ui._show_game();ui._refresh_campaign()
		await process_frame
		var valid:=true
		for i:int in range(ui.fleet_choice.item_count):
			var f:Dictionary=next.naval.find_fleet(int(ui.fleet_choice.get_item_metadata(i)))
			valid=valid and f["side"]==pair[0]
		for i:int in range(ui.build_port.item_count):
			valid=valid and next.ports[int(ui.build_port.get_item_metadata(i))]["owner"]==pair[0]
		check(valid and ui.finance_label.text.contains(str(next.year)),"Real UI fleet, yard and resource date remain country-bound")
	ui._close_council();ui.campaign=fixture;ui._show_game();ui._refresh_campaign()
	if not fixture.current_port_alerts().is_empty() or not ui._council_opening_port_warnings().is_empty():
		var before_warning:Dictionary=saver.snapshot(fixture)
		ui._confirm_turn();await process_frame
		var warning_dialog:ConfirmationDialog=root.find_child("TurnEndConfirmation",true,false)
		check(warning_dialog!=null and warning_dialog.dialog_text.contains("항구 경보") and saver.snapshot(fixture)==before_warning,"Warning seen before time advances")
		if warning_dialog!=null:warning_dialog.canceled.emit();await process_frame
	var malformed:Dictionary=frozen.duplicate(true)
	malformed["economy"]["oil_sector_rate"]=999
	var read:=Game.new()
	check(saver.restore(read,malformed) and read.economy.oil_sector_rate==0,"Malformed rate cannot fabricate supply")
	ui._close_council();ui.campaign=previous;root.size=previous_size;ui._show_game();ui._refresh_campaign();await process_frame
