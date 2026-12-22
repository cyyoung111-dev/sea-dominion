extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
var n:=0
var failures:=0
func check(ok:bool,msg:String):
	n+=1
	if not ok:failures+=1;push_error(msg)
func frames(tree:SceneTree):
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame
func run(ui,saver):
	var original=ui.campaign
	var tree:SceneTree=ui.get_tree()
	var size:=tree.root.size
	var game:=Game.new()
	check(game.start("pt",1,["pt","uk","de","fr","es"]),"PT opening")
	Historic.configure_regular(game);game.enable_staff_council()
	check(game.advance(),"real first settlement")
	var first:Dictionary=game.last_settlement_record()
	var original_gold:int=game.economy.gold
	# Real settlement and a deliberate synthetic inter-settlement cash change
	# verify the two independent time intervals; not a player command test.
	game.economy.gold-=10
	check(game.advance(),"real second settlement")
	ui.campaign=game;ui.playtest_session=false
	ui._close_council();ui._show_game();ui._refresh_campaign();await frames(tree)
	var rows:Array=ui._month_goal_evidence()
	var idx:int=rows.find_custom(func(r):return r["name"]=="보유 자금")
	check(idx>=0,"cash goal present")
	if idx>=0:
		var row:Dictionary=rows[idx]
		check(row["opening_verified"] and row["opening"]==original_gold and row["before"]==original_gold-10 and row["after"]==game.economy.gold and row["context"].contains("월말 정산"),"separate between-settlement change and actual settlement")
	var snapshot:Dictionary=saver.snapshot(game)
	var upper:Dictionary=ui._regular_headquarters_brief()
	check(ui.settlement_council_button.visible,"one-step report-to-council")
	for width:int in [360,412,1440]:
		tree.root.size=Vector2i(width,740 if width<500 else 900)
		ui.settlement_council_button.pressed.emit()
		await frames(tree)
		var card:Control=ui.advisor_details.find_child("MonthlyGoalReview",true,false)
		check(ui.advisor_dialog.visible and ui.advisor_category=="priority" and card!=null and card.is_visible_in_tree(),"actual report opens priority month card "+str(width))
		if idx>=0 and idx<2:
			var b:Button=card.find_child("MonthlyGoalReview_"+str(idx),true,false)
			check(b!=null and b.size.y>=44 and b.get_global_rect().end.x<=float(ui.advisor_dialog.size.x)+1,"touch-sized goal review "+str(width))
			if b!=null:b.pressed.emit();await frames(tree)
			check(ui.national_story_focus=="보유 자금" and saver.snapshot(game)==snapshot and ui._regular_headquarters_brief()==upper,"select review without rewriting directive or game "+str(width))
		ui._choose_advisor_category("foreign")
		ui._open_month_review_from_report();await frames(tree)
		check(ui.advisor_category=="priority" and saver.snapshot(game)==snapshot,"shortcut returns directly from other lane "+str(width))
		ui._close_council()
	ui._toggle_advisors();await frames(tree)
	ui._review_month_goal("보유 자금",game.turn-1,game.get_instance_id())
	check(saver.snapshot(game)==snapshot,"stale month link cannot spend")
	var saved=game.chronicle.back().duplicate(true)
	game.chronicle.back().erase("goals_after")
	check(ui._month_goal_evidence().is_empty(),"legacy incomplete evidence never guessed")
	game.chronicle[-1]=saved
	var loaded:=Game.new()
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saver.snapshot(game)))),"load existing save schema")
	ui.campaign=loaded
	check(ui._month_goal_evidence()==rows,"retained goal evidence across save restore")
	# Synthetic recorded port-loss scenario checks exact source matching and
	# corruption rejection, without relying on a particular AI move.
	var uk:=Game.new()
	check(uk.start("uk",0,["uk","de","fr","it","us"]),"UK event fixture")
	Historic.configure_regular(uk);uk.enable_staff_council()
	check(uk.advance(),"UK first settlement")
	var port:int=uk.ports.find_custom(func(p):return p["owner"]=="uk" and p["id"]!=uk.goal["home"])
	if port>=0:
		var rec:Dictionary=uk.chronicle.back()
		var watch:=uk._port_watch()
		rec["before"]=uk.monthly_snapshot()
		rec["goals_before"]=uk._council_goal_snapshot()
		rec["goals_before"]["경과 턴"]["actual"]=uk.turn-2
		uk.ports[port]["owner"]="de"
		rec["after"]=uk.monthly_snapshot()
		rec["goals_after"]=uk._council_goal_snapshot()
		rec["port_report"]=uk._port_turn_report(watch)
		ui._close_council();ui.campaign=uk;ui._show_game();ui._refresh_campaign()
		var event_rows:Array=ui._month_goal_evidence()
		var own:int=event_rows.find_custom(func(r):return r["name"]=="자국 항구")
		check(own>=0 and event_rows[own]["after"]==event_rows[own]["before"]-1 and event_rows[own]["events"].size()==1 and event_rows[own]["events"][0]["port"]==port,"recorded goal change matches exact port and country")
		ui._toggle_advisors();await frames(tree)
		var port_label:Label=ui.advisor_details.find_child("MonthlyGoalPortEvents",true,false)
		check(port_label!=null and port_label.text.contains("상실 1곳"),"actual loss visible before next decisions")
		var events:Array=rec["port_report"]["events"].duplicate(true)
		rec["port_report"]["events"].clear()
		event_rows=ui._month_goal_evidence()
		own=event_rows.find_custom(func(r):return r["name"]=="자국 항구")
		check(own>=0 and event_rows[own]["events"].is_empty(),"incomplete event evidence never attributes loss")
		rec["port_report"]["events"]=events
	else:check(false,"UK fixture contains a non-home port")
	ui._close_council();ui.campaign=original;tree.root.size=size
	if original.side.is_empty():ui._show_setup()
	else:ui._show_game();ui._refresh_campaign()
	await frames(tree)
	print("MUSE_MONTH_REVIEW_SUBCHECKS ",n," failures ",failures)
