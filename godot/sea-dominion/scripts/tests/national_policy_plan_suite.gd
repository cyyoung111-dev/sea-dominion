extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Plan=preload("res://scripts/core/national_policy_plan.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Scene=preload("res://scenes/main.tscn")
var n:=0
var failures:=0
func check(ok:bool,msg:String) -> void:
	n+=1
	if not ok:
		failures+=1
		push_error(msg)
func focus(g) -> String:
	var rows:Dictionary=g._council_goal_snapshot()
	for name:String in rows:
		if name!="경과 턴" and int(rows[name]["actual"])<int(rows[name]["target"]):return name
	return "본토 유지"
func _new(side:String,index:int):
	var g:=Game.new()
	var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[index])]["defaults"][side]["4"].duplicate()
	if not g.start(side,index,peers):return null
	Historic.configure_regular(g);g.enable_staff_council()
	return g
func _matrix(saver) -> void:
	var count:=0
	var policies:Array=Plan.Economy.POLICY_LABELS.keys()
	var countries:Array=Game.GOALS.data.keys()
	for index:int in range(Game.YEARS.size()):
		for side:String in countries:
			var g=_new(side,index)
			check(g!=null,"actual country start "+side)
			if g==null:continue
			var before:Dictionary=saver.snapshot(g)
			var key:String=focus(g)
			var policy:String=policies[(count+index)%policies.size()]
			var duration:int=3 if count%2==0 else 6
			var q:=Plan.quote(g,policy,duration,key)
			check(not q.is_empty() and saver.snapshot(g)==before,"read-only genuine plan "+side)
			if q.is_empty():continue
			check(Plan.confirm(g,q) and g.economy.policy==policy and g.economy.gold==int(before["economy"]["gold"]) and g.victory.targets==before["targets"],"actual policy applies, no upfront gold or changed victory "+side)
			check(not Plan.confirm(g,q),"same month repeat rejected "+side)
			var start_copy:=Game.new()
			check(saver.restore(start_copy,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and start_copy.national_policy_plan==g.national_policy_plan,"optional plan roundtrip "+side)
			check(g.advance(),"actual first month "+side)
			var current:Dictionary=g.national_policy_plan["current"]
			var row:Dictionary=current["months"][0] if current["months"].size()>0 else {}
			check(not row.is_empty() and row["policy"]==policy and row["cash"]==g.economy.gold and row["goal"]==g._council_goal_snapshot()[key]["actual"],"month actual policy, cash and victory evidence "+side)
			check(row.get("trade",{}).has("partners") and row.get("relations") is Array,"actual trade and relation evidence "+side)
			var copied:=Game.new()
			check(saver.restore(copied,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and copied.national_policy_plan==g.national_policy_plan,"actual settled plan survives save "+side)
			count+=1
	check(count==162,"all 27 × 6 campaigns processed")
	print("NATIONAL_POLICY_STARTS ",count)
func _duration(saver) -> void:
	for spec:Array in [["uk",0,3,"trade"],["ca",1,6,"industry"],["br",2,3,"security"],["ro",3,6,"balanced"],["pt",4,3,"industry"],["cl",5,6,"trade"]]:
		var g=_new(spec[0],spec[1])
		var q:=Plan.quote(g,spec[3],spec[2],focus(g))
		check(Plan.confirm(g,q),"actual multi-month plan "+str(spec))
		for month:int in range(spec[2]):
			check(g.advance(),"real settlement "+str(spec)+str(month))
			var state:Dictionary=g.national_policy_plan.get("current",{})
			check(state.get("months",[]).size()==month+1,"exact and bounded proceeds "+str(spec))
			if state.get("months",[]).is_empty():continue
			var r:Dictionary=state["months"].back()
			check(r["cash"]==g.economy.gold and r["turn"]==g.turn-1,"monthly actual not forecast "+str(spec))
			var saved:=Game.new()
			check(saver.restore(saved,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and saved.national_policy_plan==g.national_policy_plan,"months persist "+str(spec))
		check(g.national_policy_plan["current"].get("status")=="completed" and g.national_policy_plan["current"].has("outcome"),"deadline verified outcome "+str(spec))
	var g=_new("ca",0)
	var original:Dictionary=saver.snapshot(g)
	var key:String=focus(g)
	var q:=Plan.quote(g,"industry",6,key)
	check(Plan.confirm(g,q) and g.advance(),"active alternate fixture")
	var change:=Budget.economic_policy_quote(g,"trade")
	check(Budget.confirm_economic_policy(g,change) and g.advance(),"actual unrelated policy change")
	check(g.national_policy_plan["current"]["months"].back()["policy"]=="trade","plan tracks changed actual policy rather than overwriting")
	var stop:=Plan.stop_quote(g)
	var cash:int=g.economy.gold
	check(Plan.stop(g,stop) and g.economy.policy=="trade" and g.economy.gold==cash,"stop commitment preserves actual policy/cash")
	check(g.advance(),"stopped plan no further months")
	check(g.national_policy_plan["current"]["months"].size()==2 and g.national_policy_plan["current"]["status"]=="stopped","stopped history frozen")
	var new_q:=Plan.quote(g,"security",3,key)
	check(Plan.confirm(g,new_q) and g.national_policy_plan["previous"]["status"]=="stopped","explicit new commitment retains prior history")
	check(g.advance(),"new commitment actual settlement")
	var saved:Dictionary=saver.snapshot(g)
	var loaded:=Game.new()
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saved))) and loaded.national_policy_plan==g.national_policy_plan,"replacement and prior history survive")
	# Invalid optional data must not invent a plan, nor reject legacy saves.
	var tampered:Dictionary=saved.duplicate(true)
	tampered["national_policy_plan"]["current"]["goal_target"]+=999
	check(saver.restore(loaded,tampered) and not loaded.national_policy_plan.has("current"),"malformed plan goal does not restore")
	check(saver.restore(loaded,original) and loaded.national_policy_plan.is_empty(),"old snapshot stays without plan")
func _ui(ui,saver) -> void:
	var tree:SceneTree=ui.get_tree()
	var root:Window=tree.root
	var previous=ui.campaign
	var original_size:=root.size
	await tree.process_frame
	var g=_new("pt",1)
	ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
	var saved:Dictionary=saver.snapshot(g)
	var panel:Control=ui.advisor_details.find_child("NationalPolicyPlan",true,false)
	check(panel!=null,"360px policy plan visible in real council")
	if panel==null:
		_ui_cleanup(ui,previous,original_size);return
	var b:Button=panel.find_child("NationalPolicyToggle",true,false)
	b.pressed.emit();await tree.process_frame
	var choice:Button=ui.advisor_details.find_child("NationalPolicyChoice_trade",true,false)
	check(choice!=null and not choice.disabled and saver.snapshot(g)==saved,"view actual plan alternatives no order")
	if choice==null:
		_ui_cleanup(ui,previous,original_size);return
	choice.pressed.emit();await tree.process_frame
	check(is_instance_valid(ui.civic_review) and saver.snapshot(g)==saved,"review before actual implementation")
	if not is_instance_valid(ui.civic_review):
		_ui_cleanup(ui,previous,original_size);return
	ui.civic_review.confirmed.emit();await tree.process_frame
	check(g.economy.policy=="trade" and Plan.active(g).get("duration")==3,"actual confirmation applies economic policy")
	ui._close_council()
	check(g.advance(),"actual game month in UI")
	ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
	check(ui.advisor_details.find_child("NationalPolicyActual",true,false)!=null and ui.advisor_details.find_child("NationalPolicyTradeActual",true,false)!=null,"actual monthly review visible at next meeting")
	var hold:Button=ui.advisor_details.find_child("NationalPolicyKeep",true,false)
	var held:Dictionary=saver.snapshot(g)
	if hold!=null:hold.pressed.emit()
	check(hold!=null and saver.snapshot(g)==held,"explicit keep choice does not spend or change policy")
	ui._close_council()
	_ui_cleanup(ui,previous,original_size)
func _ui_cleanup(ui, previous, original_size:Vector2i) -> void:
	ui._close_council()
	ui.get_tree().root.size=original_size
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
func run(ui,saver) -> void:
	await _ui(ui,saver)
	_duration(saver)
	_matrix(saver)
	print("NATIONAL_POLICY_SUBCHECKS ",n," failures ",failures)
