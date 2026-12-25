extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Scenario=preload("res://scripts/core/scenario_state.gd")
const Scene=preload("res://scenes/main.tscn")
var checks:=0
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,note:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(note)
func _run()->void:
	var save:=Save.new()
	save.save_path="user://muse-followup-%d.json"%Time.get_ticks_usec()
	var peers:Array=Game.GOALS.data.keys()
	var old:=Game.new()
	old.start("se",2,peers)
	old.economy.gold=321
	check(save.save(old),"save original")
	var before:=FileAccess.get_file_as_string(save.save_path)
	var digest:=save.current_snapshot_digest()
	check(not save.archive_current_campaign("bad"),"reject stale digest")
	check(save.archive_current_campaign(digest) and FileAccess.get_file_as_string(save.save_path)==before,"archive preserves exact original bytes")
	check(save.archive_current_campaign(digest) and save.list_campaign_archives().size()==1,"duplicate archive idempotent")
	var next:=Game.new()
	next.start("dk",2,peers)
	check(save.save(next) and save.archive_live_campaign(next),"save second and archive")
	check(save.list_campaign_archives().size()==2,"two campaign slots available")
	var restored:=Game.new()
	check(save.restore(restored,save.read_campaign_archive(digest)) and restored.side=="se" and restored.economy.gold==321,"restore original data")
	check(not restored.economy.strategy_balance_v2,"legacy balance unchanged")
	for year:int in [1941,1942,1943]:
		var g:=Game.new()
		g.start("fi",Game.YEARS.find(year),peers)
		check(g.diplomacy.relation("fi","su")=="war" and g.diplomacy.relation("ro","su")=="war","Eastern front "+str(year))
		check(g.diplomacy.relation("dk","de")=="truce","occupation represented separately "+str(year))
		for side:String in ["dk","no","nl","pl","gr","fr","cn"]:
			check(not Scenario.political_status(side,year).is_empty(),"political context "+side+str(year))
	var summary:Dictionary={}
	var balance_peers:Array=["us","uk","de","jp","se","dk"]
	for side:String in ["us","uk","de","jp","se","dk"]:
		var g:=Game.new()
		g.start(side,2,balance_peers)
		Historic.configure_regular(g,false)
		var old_est:=Budget.forecast(g)
		var current:=Game.new()
		current.start(side,2,balance_peers)
		Historic.configure_regular(current,true)
		current.strategic_balance_enabled=true
		var estimate:=Budget.forecast(current)
		check(int(estimate["upkeep"])>int(old_est["upkeep"]),"operating cost added "+side)
		check(int(estimate["income"])==int(old_est["income"]),"gross income preserved "+side)
		var opening_gold:int=current.economy.gold
		var saved:=save.snapshot(current)
		var copy:=Game.new()
		check(save.restore(copy,saved) and copy.economy.strategy_balance_v2 and Budget.forecast(copy)==estimate,"new balance restore "+side)
		var new_suite_epoch:int=0
		for month:int in range(6):
			var pred:=Budget.forecast(current)
			if not current.advance():break
			check(current.economy.last_upkeep==pred["upkeep"] and current.economy.last_income==pred["income"],"preview and settlement "+side+str(month))
			new_suite_epoch+=1
		summary[side]={"old_cash":old_est["cash_delta"],"new_cash":estimate["cash_delta"],"six_month_change":current.economy.gold-opening_gold,"months":new_suite_epoch,"start_gold":opening_gold,"goal":current.victory.targets["gold"],"ports":current.owned_count()}
	print("MUSE_FOLLOWUP_BALANCE ",JSON.stringify(summary))
	root.size=Vector2i(360,740)
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	ui.saver=save
	ui.playtest_session=false
	ui._home()
	ui._show_setup()
	ui._date_card(2)
	ui._theater_card("north")
	ui._country_card("se")
	check(ui.chosen_side=="se","selected country before confirmation")
	ui._open_setup_section("brief")
	await process_frame
	var heading:Label=ui.brief_body.find_child("OpeningNationTitle",true,false)
	check(heading!=null and heading.size.x>100,"mobile nation title has readable width")
	ui._start_campaign()
	check(is_instance_valid(ui.start_save_review),"old save prompts confirmation")
	var unchanged:=FileAccess.get_file_as_string(save.save_path)
	ui.start_save_review.canceled.emit()
	await process_frame
	check(FileAccess.get_file_as_string(save.save_path)==unchanged,"cancel leaves exact current save")
	ui._start_campaign()
	ui.start_save_review.confirmed.emit()
	await process_frame
	check(ui.campaign.side=="se" and save.list_campaign_archives().size()>=2,"confirmed start preserves previous campaign")
	ui._open_fleet_destination_menu()
	await process_frame
	check(is_instance_valid(ui.fleet_destination_menu),"fleet destination menu opens")
	if is_instance_valid(ui.fleet_destination_menu):
		ui.fleet_destination_menu.canceled.emit()
	var trial_suite=preload("res://scripts/tests/trial_economy_suite.gd").new()
	await trial_suite.run(ui,save)
	check(trial_suite.completed,"Trial economy suite reached its final assertion")
	checks+=trial_suite.checks;failures+=trial_suite.failures
	ui.queue_free()
	await process_frame
	print("MUSE_FOLLOWUP_CHECKS ",checks," failures ",failures)
	quit(1 if failures else 0)
