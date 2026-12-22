extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const H=preload("res://scripts/core/historic_opening.gd")
var n:=0
var failures:=0
func check(ok:bool,msg:String) -> void:
	n+=1
	if not ok:failures+=1;push_error(msg)
func _start(side:String,index:int):
	var g:=Game.new()
	if not g.start(side,index,Game.GOALS.data.keys()):return null
	H.configure_regular(g);g.enable_staff_council();return g
func run(ui,saver) -> void:
	var prev=ui.campaign;var root:Window=ui.get_tree().root;var original:=root.size;var tree:SceneTree=ui.get_tree()
	for side:String in Game.GOALS.data:
		var g=_start(side,2);check(g!=null,"27-country risk fixture "+side)
		if g==null:continue
		ui.campaign=g;ui.playtest_session=false
		var before:Dictionary=saver.snapshot(g)
		var exact:Array[int]=g.current_port_alerts()
		var rows:Array=ui._council_opening_port_warnings(exact)
		var actual:Array=rows.filter(func(w):return w.get("observed",false)).map(func(w):return int(w["port"]))
		check(actual.size()==exact.size() and exact.all(func(id):return id in actual),"Same exact risk set in council and turn end "+side)
		check(rows.slice(0,actual.size()).all(func(w):return w.get("observed",false)) and rows.all(func(w):return rows.filter(func(x):return x["port"]==w["port"]).size()==1) and saver.snapshot(g)==before,"Real risk is sorted before general caution, read-only "+side)
	for spec:Array in [["jp",2,360],["us",3,1280],["pt",1,412]]:
		var g=_start(spec[0],spec[1]);ui.campaign=g;ui._close_council();ui._show_game();ui._refresh_campaign()
		root.size=Vector2i(spec[2],740 if spec[2]<600 else 800)
		var risks:Array=ui._council_opening_port_warnings()
		var snap:Dictionary=saver.snapshot(g)
		if not risks.is_empty():
			ui._confirm_turn();await tree.process_frame
			var dialog:ConfirmationDialog=root.find_child("TurnEndConfirmation",true,false)
			check(dialog!=null and dialog.dialog_text.contains("실제 조건 확인") and dialog.dialog_text.contains("일반 주의"),"Turn end distinguishes risk "+spec[0])
			if dialog!=null:
				dialog.custom_action.emit("port_alert_review")
				await tree.process_frame
				check(ui.warning_comparison_port==int(risks[0]["port"]) and ui.advisor_details.find_child("CouncilWarningRiskCounts",true,false)!=null and saver.snapshot(g)==snap,"Review opens exactly the first risk without order "+spec[0])
		ui._close_council()
		check(g.advance(),"Actual month "+spec[0])
		ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
		var changes:Dictionary=ui._council_month_ports()
		if not changes.is_empty() and changes["lost"].size()+changes["gained"].size()>0:
			var button:Button=ui.advisor_details.find_child("HeadquartersPortDetailsToggle",true,false)
			var frozen:Dictionary=saver.snapshot(g)
			check(button!=null,"Measured changes expandable "+spec[0])
			if button!=null:
				button.pressed.emit();await tree.process_frame
				var panel:Control=ui.advisor_details.find_child("HeadquartersPortDetails",true,false)
				check(panel!=null and panel.visible and panel.get_child_count()==changes["lost"].size()+changes["gained"].size() and saver.snapshot(g)==frozen,"All measured ownership changes available read-only "+spec[0])
		ui._close_council()
	var game=_start("pt",1)
	var q:Dictionary=game.NationalPolicyPlan.quote(game,"trade",3,"보유 자금")
	check(game.NationalPolicyPlan.confirm(game,q),"Actual long trade policy selected")
	ui.campaign=game;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
	var before:Dictionary=saver.snapshot(game)
	var bridge:Button=ui.advisor_details.find_child("CouncilTradePolicyOpen",true,false)
	var plan_link:Button=ui.advisor_details.find_child("NationalPolicyTradeLink",true,false)
	check(bridge!=null and plan_link!=null,"Both priority and active long plan show trade conditions")
	if plan_link!=null:
		plan_link.pressed.emit();await tree.process_frame
		var back:Button=ui.advisor_details.find_child("CouncilTradePolicyReturn",true,false)
		check(ui.advisor_category=="foreign" and not ui.foreign_council_partner.is_empty() and game.diplomacy.relation(game.side,ui.foreign_council_partner) in ["ally","peace","truce"] and saver.snapshot(game)==before,"Real partner desk opens without modifying contracts")
		if back!=null:
			back.pressed.emit();await tree.process_frame
			check(ui.advisor_category=="priority" and ui.advisor_details.find_child("NationalPolicyTradeLink",true,false)!=null and saver.snapshot(game)==before,"One tap restores actual plan, no financial changes")
		else:check(false,"Return button exists")
	ui._close_council();root.size=original;ui.campaign=prev;ui._show_game();ui._refresh_campaign();await tree.process_frame
	print("RISK_TRADE_SUBCHECKS ",n," failures ",failures)
