extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Yard=preload("res://scripts/core/yard_readiness.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Scene=preload("res://scenes/main.tscn")
var all: Array=Game.GOALS.data.keys()
var count:=0
var failed:=0
func _initialize() -> void:
	call_deferred("_run")
func check(ok:bool,msg:String) -> void:
	count+=1
	if not ok:
		failed+=1
		push_error(msg)
func start_game(side:String,yi:int=0,alt:bool=false):
	var g:=Game.new()
	assert(g.start(side,yi,all))
	g.alternate_history=alt
	return g
func opening(side:String,yi:int=0,alt:bool=false):
	var g=start_game(side,yi,alt)
	Historic.apply_resources(g)
	return g
func _run() -> void:
	var saver:=Save.new()
	var report := {}
	for side: String in all:
		var before=start_game(side)
		var g=opening(side)
		var reserves: Dictionary = g.economy.resources.duplicate(true)
		var d0:=Budget.forecast(before)
		var d1:=Budget.forecast(g)
		check(g.economy.material_storage_balance and g.economy.gold in range(262,285),"Eligible historical start "+side)
		if side in ["uk","jp","us"]:
			check(g.economy.port_overhead_balance and d0["cash_due"]>d1["cash_due"] and d1["cash_delta"]>0,"major opening treasury still grows, but with operating costs "+side)
		else:
			check(not g.economy.port_overhead_balance and d0["cash_delta"]-d1["cash_delta"]==roundi(maxi(0,int(d0["income"])-90)*0.45),"only gross cash above 90 adds new overhead "+side)
		check(d0["delta"]["oil"]==d1["delta"]["oil"],"No oil override "+side)
		var save:=saver.snapshot(g)
		var restored:=Game.new()
		check(saver.restore(restored,save) and restored.economy.material_storage_balance and Budget.forecast(restored)==d1,"New save restores rule and forecast "+side)
		check(restored.ai.economies.values().all(func(peer):return peer.material_storage_balance),"AI follows the new historical campaign rule after restore "+side)
		var old:=saver.snapshot(before)
		check(saver.restore(restored,old) and not restored.economy.material_storage_balance and restored.economy.resources==before.economy.resources,"Prior save unaffected "+side)
		for i in range(3):
			check(before.advance(),"Legacy campaign advances "+side)
			var preview:=Budget.forecast(g)
			check(g.advance() and g.economy.resources==preview["resources"] and g.economy.gold==preview["cash_due"],"Forecast matches actual monthly settlement "+side+" "+str(i+1))
		var turns: Array = []
		var selected := {}
		if side in ["nz","tr"]:
			selected = {"nz":{"port":"오클랜드","ship":"nzMonowai"},"tr":{"port":"이스탄불","ship":"trKocatepe"}}[side]
			var active=opening(side)
			var id: int = active.ports.find_custom(func(p):return p["name"]==selected["port"])
			var option: String=active.naval.repeat_identity(selected["ship"])
			var yard := Yard.catalog(active,id,true)
			var q: Dictionary = yard.filter(func(row):return row["id"]==option)[0]
			var commerce:int=active.economy.development_cost(active.ports[id],"commerce")
			check(active.naval.order_repeat(option,side,id,1939,active.turn,active.ports,active.economy),"First repeat build remains legal "+side)
			check(int(active.economy.gold)==270-int(q["cost"]),"Yard quote matches deduction "+side)
			var build_cash:int=active.economy.gold
			check(active.economy.develop(active.ports[id],"commerce"),"First commercial development remains legal "+side)
			turns=[int(q["cost"]),commerce,build_cash,active.economy.gold]
		report[side]={"start":reserves,"new3":g.economy.resources,"old3":before.economy.resources,"cash3":g.economy.gold,"pilot_orders":turns}
	var alt=opening("uk",0,true)
	var later=opening("us",2)
	check(not alt.economy.material_storage_balance and alt.economy.resources["food"]==100,"Alternate history unchanged")
	check(later.economy.material_storage_balance and later.economy.resources["steel"]==128,"Reviewed later opening adds storage rule without changing its historical stock")
	var comparisons := {}
	for entry: Array in [["jp",2],["uk",2],["us",2],["jp",3],["us",3]]:
		var prior=start_game(entry[0],entry[1])
		Historic.apply_resources(prior)
		prior.economy.material_storage_balance=false
		prior.economy.port_overhead_balance=false
		prior.economy.surplus_balance=false
		var revised=opening(entry[0],entry[1])
		var before:=Budget.forecast(prior)
		var after:=Budget.forecast(revised)
		var key: String = str(entry)
		var restored:=Game.new()
		check(saver.restore(restored,saver.snapshot(prior)) and not restored.economy.material_storage_balance and not restored.economy.port_overhead_balance,"existing saves retain old rule "+key)
		check(saver.restore(restored,saver.snapshot(revised)) and restored.economy.material_storage_balance and restored.economy.port_overhead_balance and Budget.forecast(restored)==after,"new saves retain rule and exact forecast "+key)
		var less := false
		for resource: String in ["steel","food","parts"]:
			check(after["delta"][resource] <= before["delta"][resource],"stock inflow does not increase "+key+" "+resource)
			less = less or after["delta"][resource] < before["delta"][resource]
		check(less and after["delta"]["oil"]==before["delta"]["oil"] and after["cash_delta"]<before["cash_delta"] and after["cash_delta"]>0,"material and cash surpluses lower while oil and operating headroom are preserved "+key)
		check(revised.advance() and revised.economy.resources==after["resources"] and revised.economy.gold==after["cash_due"],"same no-order forecast and actual settlement "+key)
		comparisons[key]={"before":before["delta"],"after":after["delta"],"cash_before":before["cash_delta"],"cash_after":after["cash_delta"],"upkeep":after["upkeep"]}
	print("MUSE_REVIEW_BALANCE ",JSON.stringify(comparisons))
	_matrix(saver)
	var g=opening("uk")
	g.economy.resources["food"]=900
	var p: Array=g.ports.filter(func(port):return port["owner"]==g.side)
	var pp:Dictionary=p[0]
	var quote:=Budget.forecast(g)
	g.economy.facilities[str(int(pp["id"]))]={"kind":"food","level":1,"ready":1}
	var plus:=Budget.forecast(g)
	check(int(plus["resources"]["food"])-int(quote["resources"]["food"])==4,"Facility bonus not cut")
	check(int(quote["resources"]["food"])>=900,"Old stock not taken")
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	root.size=Vector2i(360,740)
	ui._show_setup()
	ui._country_card("uk")
	ui._date_card(0)
	ui._responsive_layout()
	await process_frame
	check(ui.setup_mobile_choices.is_visible_in_tree() and not ui.start_difficulty.visible and not ui.start_goal.visible,"360px settings show inline choices without a clipped popup")
	for option in [ui.start_difficulty,ui.start_goal]:
		var chips: Array = ui.setup_selector_chips[option]
		check(chips.size()==4 and chips.all(func(chip): return chip.size.y>=40 and chip.is_visible_in_tree()),"all four tappable choices are present")
		chips[3].pressed.emit()
		check(option.selected==3 and chips[3].button_pressed and not chips[0].button_pressed,"tap updates the canonical selected value and visible chip")
		ui._select_value(option,option.get_item_metadata(0))
		check(chips[0].button_pressed and not chips[3].button_pressed,"programmatic selection synchronizes the chip")
	root.size=Vector2i(1280,800)
	ui._responsive_layout()
	await process_frame
	check(not ui.setup_mobile_choices.visible and ui.start_difficulty.visible and ui.start_goal.visible,"desktop retains compact selectors")
	root.size=Vector2i(360,740)
	ui._responsive_layout()
	check(ui._device_save_feedback(true,true,true).contains("클라우드에는 보내지 않았습니다") and not ui._device_save_feedback(true,true,true).contains("동기화 중"),"web local save never presents indefinite network progress")
	check(ui._device_save_feedback(true,false,false).contains("진행되지 않았습니다") and ui._device_save_feedback(false,true,false)=="현재 저장할 수 없습니다.","blocked and failed device writes are distinguished")
	ui._open_setup_section("brief")
	await process_frame
	var label:Label=ui.brief_body.find_child("OpeningCashForecast",true,false)
	check(label!=null and label.text.contains("첫 월말 예상") and ["순자금","철강","식량","석유","부품"].all(func(key): return label.text.contains(key)),"Opening forecast shows cash and all materials in actual scene")
	ui._start_campaign()
	if is_instance_valid(ui.start_save_review):ui.start_save_review.confirmed.emit()
	await process_frame
	check(ui.campaign.economy.material_storage_balance and ui.campaign.economy.resources["food"]==82,"Briefing and actual new campaign use the same profile")
	var opening_brief_suite=preload("res://scripts/tests/opening_brief_suite.gd").new()
	await opening_brief_suite.run(ui,saver)
	count+=opening_brief_suite.n;failed+=opening_brief_suite.failures
	print("OPENING_BALANCE_REPORT ",JSON.stringify(report))
	print("OPENING_ECONOMY_CHECKS ",count," failures ",failed)
	quit(1 if failed else 0)


func _matrix(saver) -> void:
	var covered := 0
	var authored := 0
	var month_verified := 0
	var max_cash := 0
	var max_food := 0
	for idx: int in range(Game.YEARS.size()):
		var per_year := {}
		for side: String in all:
			var base=start_game(side,idx)
			var legacy_snapshot: Dictionary=saver.snapshot(base)
			var candidate=start_game(side,idx)
			var profile: Dictionary=Historic.apply_resources(candidate,true)
			check(not profile.is_empty() and candidate.economy.material_storage_balance and candidate.economy.surplus_balance,"Opening coverage: "+side+str(idx))
			var modeled := bool(profile.get("modeled",false))
			covered += 1
			authored += int(not modeled)
			var stocks: Dictionary = candidate.economy.resources.duplicate(true)
			per_year[str(stocks)] = true
			var safe := true
			for key: String in stocks:
				safe = safe and int(stocks[key])>=35 and int(stocks[key])<=160
			check(safe and candidate.economy.gold>0,"Bounded, playable inventory: "+side+str(idx))
			check(candidate.victory.targets["own"]<=candidate.ports.size(),"Own port target fits map: "+side+str(idx))
			if modeled:
				check(stocks!=base.economy.resources and profile["sources"].is_empty(),"Fallback differs from defaults and claims no archival numbers: "+side+str(idx))
			var restored:=Game.new()
			check(saver.restore(restored,legacy_snapshot) and not restored.economy.material_storage_balance and restored.economy.resources==base.economy.resources and not restored.economy.surplus_balance,"Existing save never rebalanced: "+side+str(idx))
			var prior_rule: Dictionary = saver.snapshot(candidate)
			prior_rule["economy"].erase("surplus_balance")
			check(saver.restore(restored,prior_rule) and not restored.economy.surplus_balance and restored.economy.material_storage_balance,
				"Older balanced save does not opt in: "+side+str(idx))
			var expected := Budget.forecast(candidate)
			var previous := Budget.forecast(restored)
			var old_parts_rule: Dictionary = saver.snapshot(candidate)
			old_parts_rule["economy"].erase("parts_surplus_balance")
			check(candidate.economy.parts_surplus_balance and saver.restore(restored,old_parts_rule) and not restored.economy.parts_surplus_balance
				and restored.economy.resources==candidate.economy.resources,"Existing save keeps original parts rules and inventory: "+side+str(idx))
			var unadjusted := Budget.forecast(restored)
			check(expected["cash_due"]==unadjusted["cash_due"] and ["steel","food","oil"].all(func(key):return expected["resources"][key]==unadjusted["resources"][key])
				and expected["resources"]["parts"]<=unadjusted["resources"]["parts"],"Only surplus parts can differ: "+side+str(idx))
			check(restored.ai.economies.values().all(func(peer):return not peer.parts_surplus_balance),"Opponent economy unchanged: "+side+str(idx))
			check(int(expected["delta"]["oil"])==int(previous["delta"]["oil"]) and int(expected["cash_delta"])<=int(previous["cash_delta"])
				and ["steel","food","parts"].all(func(key):return int(expected["delta"][key])<=int(previous["delta"][key])),
				"Only ordinary material surpluses and large port net revenue are reduced: "+side+str(idx))
			check(saver.restore(restored,saver.snapshot(candidate)) and restored.economy.surplus_balance and restored.economy.parts_surplus_balance and Budget.forecast(restored)==expected,"Candidate restoration and forecast: "+side+str(idx))
			var matches: bool = candidate.advance() and candidate.economy.resources==expected["resources"] and candidate.economy.gold==expected["cash_due"]
			check(matches,"First monthly preview matches settlement: "+side+str(idx))
			month_verified += int(matches)
			max_cash = maxi(max_cash,int(expected["cash_delta"]))
			max_food = maxi(max_food,int(expected["delta"]["food"]))
		check(per_year.size()>=15,"Distinct inventory diversity within date "+str(idx))
	check(covered==162 and authored==12,"Campaign matrix: 162 combinations; 12 authored profiles retained")
	for difficulty: String in ["easy","normal","hard","expert"]:
		for alternate: bool in [false,true]:
			var fixture=start_game("jp",2,alternate)
			fixture.ai.difficulty=difficulty
			var baseline:=Budget.forecast(fixture)
			Historic.apply_resources(fixture,true)
			var applies: bool=not alternate and difficulty!="easy"
			check(fixture.economy.parts_surplus_balance==applies,"Difficulty and alternate-history gate "+difficulty+str(alternate))
			var revised:=Budget.forecast(fixture)
			var marked: Dictionary=saver.snapshot(fixture)
			marked["economy"]["parts_surplus_balance"]=true
			var reload:=Game.new()
			check(saver.restore(reload,marked) and reload.economy.parts_surplus_balance==applies,"Save cannot opt an ineligible campaign in "+difficulty+str(alternate))
			marked["economy"]["parts_surplus_balance"]="true"
			check(saver.restore(reload,marked) and not reload.economy.parts_surplus_balance,"Invalid parts marker cannot opt in "+difficulty+str(alternate))
			if alternate:
				check(revised==baseline,"Alternate history keeps the existing forecast "+difficulty)
	var practice=start_game("jp",2)
	Historic.configure(practice)
	check(not practice.economy.parts_surplus_balance,"Council practice keeps older rules")
	for idx: int in range(Game.YEARS.size()):
		var alt=opening("jp",idx,true)
		check(alt.economy.resources=={"steel":90,"food":100,"oil":45,"parts":60} and not alt.economy.material_storage_balance,"Alternate history preserves rules "+str(idx))
	print("MUSE_FULL_MATRIX ",covered," authored ",authored," modeled ",covered-authored," first_month ",month_verified," max_cash ",max_cash," max_food ",max_food)
