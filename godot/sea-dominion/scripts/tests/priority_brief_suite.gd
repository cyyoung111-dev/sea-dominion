extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
var n:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	n+=1
	if not ok:failures+=1;push_error(msg)
func _new(side:String,index:int):
	var g:=Game.new()
	var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[index])]["defaults"][side]["4"].duplicate()
	if not g.start(side,index,peers):return null
	Historic.configure_regular(g);g.enable_staff_council();return g
func _brief_cards(panel:Control)->Array:
	return panel.get_children().filter(func(c):return str(c.name).begins_with("PriorityBriefChoice_"))
func _clear(ui)->void:
	for node in ui.advisor_details.get_children():
		ui.advisor_details.remove_child(node);node.queue_free()
func run(ui,saver)->void:
	var tree:SceneTree=ui.get_tree();var original:Vector2i=tree.root.size;var previous=ui.campaign
	ui._close_council()
	var cases:=0
	for index:int in range(Game.YEARS.size()):
		for side:String in Game.GOALS.data:
			var g=_new(side,index)
			check(g!=null,"Actual national opening "+side)
			if g==null:continue
			ui.campaign=g;ui.playtest_session=false
			var held:Dictionary=saver.snapshot(g)
			_clear(ui)
			ui._render_priority_brief(ui._staff_proposals())
			var brief:Control=ui.advisor_details.find_child("PriorityBrief",true,false)
			check(brief!=null and _brief_cards(brief).size()<=3,"At most three actual prioritized discussions "+side)
			check(brief.find_child("PriorityBriefDirective",true,false)!=null and brief.find_child("PriorityBriefHoldForecast",true,false)!=null and saver.snapshot(g)==held,"Real directive and hold forecast read only "+side)
			cases+=1
	check(cases==162,"All 27 × six campaign openings reviewed")
	_clear(ui)
	for spec:Array in [["jp",0,360],["us",2,1280],["uk",0,412],["ro",4,360],["nz",5,1280]]:
		var g=_new(spec[0],spec[1])
		ui.campaign=g;ui._show_game();ui._refresh_campaign()
		tree.root.size=Vector2i(spec[2],740 if spec[2]<600 else 800)
		await tree.process_frame
		ui._toggle_advisors();ui._choose_advisor_category("priority")
		await tree.process_frame;await tree.process_frame
		var opening:Dictionary=saver.snapshot(g)
		var panel:Control=ui.advisor_details.find_child("PriorityBrief",true,false)
		check(panel!=null and panel.is_visible_in_tree() and ui.advisor_scroll.get_v_scroll_bar().max_value/maxf(1.0,ui.advisor_scroll.size.y)<7.0,"Compact default reduces scroll pages "+str(spec))
		for key:String in ["strategy","followups","risk","compare"]:
			var body:Control=ui.advisor_details.find_child("PriorityGroupBody_"+key,true,false)
			check((body==null and key=="followups") or (body!=null and not body.visible),"Available detail group initially collapsed "+key+str(spec))
		var plan:Button=panel.find_child("PriorityBriefPlan",true,false)
		plan.pressed.emit();await tree.process_frame;await tree.process_frame
		var plan_panel:Control=ui.advisor_details.find_child("NationalPolicyPlan",true,false)
		check(plan_panel!=null and plan_panel.is_visible_in_tree() and saver.snapshot(g)==opening,"Actual long policy remains accessible without spending "+str(spec))
		var compare:Button=ui.advisor_quick_sections.find_child("CouncilJumpCompare",true,false)
		compare.pressed.emit();await tree.process_frame;await tree.process_frame
		var sheet:Control=ui.advisor_details.find_child("RegularCouncilComparison",true,false)
		check(sheet!=null and sheet.is_visible_in_tree() and sheet.get_global_rect().intersects(ui.advisor_scroll.get_global_rect()) and saver.snapshot(g)==opening,"Fixed comparison reveals real detail "+str(spec))
		ui._close_council()
		check(g.advance(),"Actual monthly settlement "+str(spec))
		ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority")
		await tree.process_frame;await tree.process_frame
		var panel2:Control=ui.advisor_details.find_child("PriorityBrief",true,false)
		check(panel2!=null and panel2.find_child("PriorityBriefActual",true,false)!=null,"Next month displays actual result "+str(spec))
		var body2:Control=ui.advisor_details.find_child("PriorityGroupBody_compare",true,false)
		check(body2!=null and not body2.visible,"New month resets compact view "+str(spec))
		ui._close_council()
	tree.root.size=original;ui.campaign=previous;ui._show_game();ui._refresh_campaign();await tree.process_frame
	print("PRIORITY_BRIEF_SUBCHECKS ",n," failures ",failures)
