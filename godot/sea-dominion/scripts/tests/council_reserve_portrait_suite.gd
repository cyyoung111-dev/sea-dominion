extends SceneTree
const Scene = preload("res://scenes/main.tscn")
const Art = preload("res://scripts/ui/fleet_art.gd")
const Budget = preload("res://scripts/core/council_budget.gd")
var errors:=0
var tests:=0

func check(ok:bool,note:String) -> void:
	tests+=1
	if not ok:
		errors+=1
		push_error(note)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(320,640)
	var ui = Scene.instantiate()
	root.add_child(ui)
	await process_frame
	check(ui.campaign.start("fi",0,["fi","su","uk","de"]),"small campaign start")
	var g=ui.campaign
	var cash: int = g.economy.gold
	var expected: Dictionary = g.economy.monthly_finances(g.ports,g.side,g.naval.lengths(g.side),true)
	var civ: Dictionary = g.economy.monthly_finances(g.ports,g.side,g.naval.lengths(g.side),false)
	check(g.victory.targets["gold"]>cash and expected["net"]<civ["net"],"new small-campaign target sees command budget")
	var port: int = g.goal["home"]
	var investment: int = g.economy.development_cost(g.ports[port],"commerce")
	if not g.economy.develop(g.ports[port],"commerce"):
		push_error("fixture requires an affordable development")
		quit(2)
		return
	var changed: Dictionary = g.economy.monthly_finances(g.ports,g.side,g.naval.lengths(g.side),true)
	check(changed["income"]-expected["income"]==6,"commerce gain follows the same economy math")
	var before: Dictionary = {"cash_due":160,"reserve":90}
	var after: Dictionary = {"cash_due":75,"reserve":90}
	check(Budget.reserve_comparison(before,after)=={"held_buffer":70,"adopted_buffer":-15,"crosses_floor":true},"hold versus enact crosses reserve")
	check(not Budget.reserve_comparison(after,after)["crosses_floor"],"already below floor not marked as a new breach")
	check(Budget.reserve_comparison({},after).is_empty(),"does not invent missing projections")
	var text: String = ui._council_followup("administration",{},{"role":"finance"},before,after)
	check(text.contains("15백만") and g.economy.gold==cash-investment,"debate displays cost without spending from dialogue")
	for who: String in ["René Godfroy","Georges Robert","Pierre Barjot"]:
		check(not Art.documented_portrait_path(who,false).is_empty(),"active gallery record: "+who)
		var img: Texture2D = Art.portrait(who,false,0,"","fr",false)
		check(img!=null and img.get_width()==500 and img.get_height()==625,"portrait in standard frame: "+who)
	print("COUNCIL_RESERVE_PORTRAIT_CHECKS ",tests," failures ",errors)
	quit(1 if errors else 0)
