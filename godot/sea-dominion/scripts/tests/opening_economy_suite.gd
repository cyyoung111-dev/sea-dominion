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
		check(g.economy.material_storage_balance and g.economy.gold==270,"Eligible historical start "+side)
		check(d0["cash_due"]==d1["cash_due"] and d0["delta"]["oil"]==d1["delta"]["oil"],"No new oil or cash override "+side)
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
	check(not later.economy.material_storage_balance and later.economy.resources["steel"]==128,"Later profile unchanged")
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
	ui._open_setup_section("brief")
	await process_frame
	var label:Label=ui.brief_body.find_child("OpeningCashForecast",true,false)
	check(label!=null and label.text.contains("첫 월말 예상"),"Opening forecast shown in actual scene")
	ui._start_campaign()
	await process_frame
	check(ui.campaign.economy.material_storage_balance and ui.campaign.economy.resources["food"]==82,"Briefing and actual new campaign use the same profile")
	print("OPENING_BALANCE_REPORT ",JSON.stringify(report))
	print("OPENING_ECONOMY_CHECKS ",count," failures ",failed)
	quit(1 if failed else 0)
