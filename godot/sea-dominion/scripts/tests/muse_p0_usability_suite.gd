extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
var n:=0
var failures:=0
func check(ok:bool,msg:String) -> void:
	n+=1
	if not ok:
		failures+=1;push_error(msg)
func run(ui,saver) -> void:
	var prev=ui.campaign
	var tree:SceneTree=ui.get_tree()
	var root:Window=tree.root
	var original:=root.size
	var g:=Game.new()
	check(g.start("jp",3,["jp","us","uk","nl","se"]),"MUSE P0 campaign starts")
	Historic.configure_regular(g)
	g.enable_staff_council()
	ui.campaign=g;ui.playtest_session=false;ui._close_council();ui._show_game();ui._refresh_campaign()
	var snap:Dictionary=saver.snapshot(g)
	for width:int in [360,412,1280,360]:
		root.size=Vector2i(width,800 if width>700 else 740)
		await tree.process_frame;await tree.process_frame
		ui._responsive_layout();await tree.process_frame
		var dock:Control=ui.compact_game_dock
		var rect:=dock.get_global_rect()
		check(dock.visible and rect.end.y<=ui.get_viewport_rect().end.y and rect.size.y>=44,"Persistent navigation inside viewport "+str(width))
		check(ui.game_dock_wide_buttons.all(func(b):return b.visible==(width>=700)),"Desktop links or compact mobile menu "+str(width))
		if width>=700:
			ui.game_dock_wide_buttons[1].pressed.emit();await tree.process_frame
			check(ui.active_game_page==1,"Desktop domestic navigation opens actual page")
		check(saver.snapshot(g)==snap,"Navigation spends nothing "+str(width))
		ui._return_to_chart()
	var fleet:Dictionary={}
	for f:Dictionary in g.naval.fleets:
		if f["side"]=="jp" and not g.ai.adjacent_ports(int(f["port"])).is_empty():
			fleet=f;break
	check(not fleet.is_empty(),"Fleet destination fixture exists")
	if not fleet.is_empty():
		var dest:int=g.ai.adjacent_ports(int(fleet["port"]))[0]
		ui._open_tab(0)
		ui._select_value(ui.fleet_choice,int(fleet["id"]))
		g.ports[dest]["owner"]="jp";ui._fleet_details();ui._map_port(dest)
		check(ui.fleet_capture_button.disabled and ui.fleet_destination_note.text.contains("이미 자국 항구"),"Own port never offers capture")
		g.ports[dest]["owner"]="uk";g.diplomacy.change("jp","uk","peace");ui._fleet_details();ui._map_port(dest)
		var before:Dictionary=saver.snapshot(g)
		check(ui.fleet_capture_button.disabled and ui.fleet_foreign_button.visible,"Peaceful foreign port capture blocked and diplomacy visible")
		ui.fleet_foreign_button.pressed.emit();await tree.process_frame
		check(ui.active_game_page==2 and ui._selected(ui.partner_choice,"")=="uk" and saver.snapshot(g)==before,"Shortcut opens actual partner without order")
		ui._open_tab(0);g.ports[dest]["owner"]="au";ui._fleet_details();ui._map_port(dest)
		check(not ui.fleet_foreign_button.visible and ui.fleet_destination_note.text.contains("현재 참가국"),"Nonparticipant reason displayed")
		g.ports[dest]["owner"]="uk";g.diplomacy.change("jp","uk","war");ui._fleet_details();ui._map_port(dest)
		var expected:bool=g.combat.capture_blocker(int(fleet["id"]),dest,g.side,g.turn,g.ports,g.naval,g.diplomacy,g.economy).is_empty()
		check(ui.fleet_capture_button.disabled!=expected,"Capture button matches real game eligibility")
		ui._unselect_option(ui.destination_choice)
		check(ui.fleet_capture_button.disabled and not ui.fleet_foreign_button.visible,"No destination cannot arm stale command")
	ui._return_to_chart()
	check(g.advance(),"Real monthly report produced")
	ui._refresh_campaign()
	var frozen:Dictionary=saver.snapshot(g)
	check(ui.settlement_panel.visible and ui.settlement_brief.visible and not ui.settlement_goods.visible and not ui.settlement_details_expanded,"Monthly default brief")
	ui.settlement_detail_button.pressed.emit();await tree.process_frame
	check(ui.settlement_goods.visible and ui.settlement_outlook.visible and ui.settlement_detail_button.text.contains("접기"),"Detailed amounts and forecast remain available")
	ui.settlement_detail_button.pressed.emit()
	check(not ui.settlement_goods.visible and saver.snapshot(g)==frozen,"Collapsing report does not modify state")
	ui._toggle_advisors();await tree.process_frame
	check(ui.advisor_dialog.visible and ui.advisor_note.text.contains("상설 보직 7개") and ui.advisor_note.text.contains("현재 안건"),"Standing personnel and current agenda counts distinct")
	ui._close_council()
	check(g.advance(),"Second real monthly report")
	ui._refresh_campaign()
	check(not ui.settlement_details_expanded and ui.settlement_brief.visible,"New month returns to brief")
	root.size=original;ui.campaign=prev;ui._show_game();ui._refresh_campaign();await tree.process_frame
	print("MUSE_P0_SUBCHECKS ",n," failures ",failures)
