extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Hull=preload("res://scripts/naval/hull_identity.gd")
const Recovery=preload("res://scripts/core/recovery_review.gd")
const Scene=preload("res://scenes/main.tscn")
var checks:=0
var failed:=0
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, msg: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)
func _run() -> void:
	var g:=Game.new()
	var saver:=Save.new()
	g.start("uk",0,["uk","de","us","jp"])
	var home:int=g.goal["home"]
	var own:Dictionary={}
	var foe:Dictionary={}
	for fleet: Dictionary in g.naval.fleets:
		if fleet["side"]=="uk" and own.is_empty():
			own=fleet
		if fleet["side"]=="de" and foe.is_empty():
			foe=fleet
	var design: String = ""
	for key: String in g.naval.ships:
		var info:=Hull.spec(key)
		var date: Array = Hull.ROSTER.data["ship_dates"].get(key,[1939,9999])
		if info["side"]=="uk" and int(g.ports[home]["industry"])>=int(info["req"]) and date[0]<=1939 and date[1]>=1939:
			design=key
			break
	var id: String = g.naval.repeat_identity(design)
	var gold:int=g.economy.gold
	check(not id.is_empty() and g.naval.order_repeat(id,g.side,home,1939,1,g.ports,g.economy),"Numbered vessel queued at valid port")
	check(g.economy.gold==gold-g.naval.construction_cost(design)["cash"] and not g.naval.order_repeat(id,g.side,home,1939,1,g.ports,g.economy),"Exact cost and no repeated pending order")
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.naval.construction[0]["key"]==id,"Pending hull survives save")
	g.naval.finish_orders(99,g.ports)
	check(g.naval.ships.has(id) and g.naval.ships.has(design) and g.naval.repeat_identity(design).ends_with("|2"),"Commissioned hull distinct from real original")
	check(saver.restore(restored,saver.snapshot(g)) and restored.naval.ships.has(id),"Commissioned hull survives save")
	check(g.tactical.setup(own,foe,g.naval.ships),"Battle fixture")
	g.battle_active=true
	var ship:=str(own["ships"][0])
	var original:=int(g.tactical.units[ship]["hp"])
	g.tactical.units[ship]["hp"]-=30
	g.economy.resources["parts"]=5
	check(g.emergency_repair_amount(ship)==20 and g.emergency_repair(ship),"Damaged friendly unit can spend one support")
	check(g.tactical.units[ship]["hp"]==original-10 and g.economy.resources["parts"]==3 and not g.emergency_repair(ship),"Support capped and not repeatable")
	g.battle_active=false
	var fleet_id:=int(own["id"])
	check(Recovery.routes(g,fleet_id).is_empty(),"Does not show recovery while home held")
	g.ports[home]["owner"]="de"
	var adjacent: Array=g.ai.adjacent_ports(home)
	own["port"]=adjacent[0]
	var shot:=saver.snapshot(g)
	var routes:=Recovery.routes(g,fleet_id)
	check(routes.any(func(row): return row["first"]==home) and shot==saver.snapshot(g),"Home route uses board without spending")
	g.ports[home]["owner"]="uk"
	var person:=""
	for row:Dictionary in Hull.ROSTER.data["people"]:
		if not g.government.person_entry(row["en"],g.side,1939).is_empty():
			person=row["en"]
			break
	var slot:="port:%d:administrator" % home
	check(g.government.post_field(g,slot,person) and g.government.begin_education(g,person),"Career starts via regular posting and education")
	for i in range(2):
		g.government.record_admin_month(g)
		g.turn+=1
		g.government.finish_personnel_turn(g)
	check(g.government.service_months(g,person)==2 and g.government.confirm_career(g,g.government.career_offer(g,person,"medal")) and g.government.confirm_career(g,g.government.career_offer(g,person,"civil")),"Actual service and graduation gates honored")
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.government.service_months(restored,person)==2,"Career survives reload")
	g.diplomacy.change(g.side,"us","ally")
	g.economy.gold=500
	var offer:Dictionary=g.government.incoming_offer(g)
	check(offer.get("partner")=="us" and g.government.answer_incoming(g,offer,false) and g.economy.gold==500,"Counterpart trade offer declines without charge")
	check(saver.restore(restored,saver.snapshot(g)) and restored.government.incoming_offer(restored).is_empty(),"Declined offer stays resolved")
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	root.size=Vector2i(360,740)
	check(saver.restore(ui.campaign,saver.snapshot(g)),"Saved game loads in actual scene")
	ui._show_game()
	ui._refresh_campaign()
	ui._open_tab(0)
	ui._select_value(ui.fleet_choice,fleet_id)
	ui._fleet_details()
	ui._open_recovery_review()
	await process_frame
	var recovery := ui.get_children().filter(func(node): return node is AcceptDialog and node.title.contains("경로와 재편"))
	check(not recovery.is_empty(),"360px opens recovery review on actual fleet screen")
	for dialog in recovery:
		dialog.hide()
	await process_frame
	await _cloud_dialog_layout(ui)
	await _cloud_restore_undo(ui)
	ui.queue_free()
	await process_frame
	await _tactical_entry_layout()
	await _academy_entry_points()
	print("RESTORED_CONVERSION_CHECKS ",checks," failures ",failed)
	quit(1 if failed else 0)


func _cloud_dialog_layout(ui: Control) -> void:
	# Exercise the same entry point as the live UI, without logging in.
	root.size = Vector2i(320,740)
	await process_frame
	ui._open_cloud()
	await process_frame
	await process_frame
	var cloud: AcceptDialog = null
	for child in ui.get_children():
		if child is AcceptDialog and child.title == "Godot 클라우드 저장":
			cloud = child
			break
	check(is_instance_valid(cloud),"Cloud dialog opens from the actual scene")
	if not is_instance_valid(cloud):
		return
	var body: ScrollContainer=cloud.get("body_scroll")
	var notice: Label=cloud.get("notice")
	var login: Button=cloud.get("login")
	var upload: Button=cloud.get("upload")
	var download: Button=cloud.get("download")
	var close: Button=cloud.get("close_button")
	check(login.is_visible_in_tree() and upload.disabled and download.disabled,"No unauthenticated cloud writes or reads")
	notice.text = ("저장 상태를 확인하는 안내입니다. ").repeat(96)
	for viewport_size in [Vector2i(320,740),Vector2i(360,740),Vector2i(390,740),Vector2i(740,320),Vector2i(1280,800)]:
		root.size = viewport_size
		await process_frame
		await process_frame
		await process_frame
		var visible_area := Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
		var footer := Rect2(Vector2(cloud.position)+close.position,close.size)
		check(visible_area.encloses(Rect2(Vector2(cloud.position),Vector2(cloud.size))) and visible_area.encloses(footer) and cloud.size.x >= mini(320,int(visible_area.size.x)-28),"Cloud footer fits %s" % viewport_size)
		check(close.size.y>=44 and body.get_global_rect().end.y<=close.get_global_rect().position.y,"Close stays below scroll body at %s" % viewport_size)
		var limit:=body.get_v_scroll_bar()
		body.set_deferred("scroll_vertical",roundi(limit.max_value-limit.page))
		await process_frame
		check(body.scroll_vertical>0 and body.scroll_horizontal==0 and Rect2(Vector2(cloud.position)+close.position,close.size)==footer,"Long notice scrolls while close stays fixed at %s" % viewport_size)
	close.pressed.emit()
	await process_frame
	check(not is_instance_valid(cloud),"Close dismisses the cloud dialog")

func _cloud_restore_undo(ui: Control) -> void:
	var device:=Game.new()
	device.start("uk",0,["uk","de","us","jp"])
	device.turn = 7
	var remote:=Game.new()
	remote.start("us",0,["uk","de","us","jp"])
	remote.turn = 2
	var fresh:=Game.new()
	var saver:=Save.new()
	saver.save_path = "user://muse-cloud-test-%d.json" % Time.get_ticks_usec()
	ui.saver = saver
	check(saver.read_before_cloud().is_empty() and saver.save(device),"No backup before the first cloud replacement")
	check(saver.save_before_cloud_replace(fresh) and saver.save(remote),"Title screen protects the prior device save")
	remote.turn = 3
	check(saver.save(remote) and int(saver.read_before_cloud().get("turn",0))==7,"Ordinary saves do not rotate the dedicated backup")
	check(saver.read_snapshot().get("side")=="us" and saver.read_before_cloud().get("side")=="uk","Both campaign saves are distinct")
	ui.campaign = remote
	ui._show_game()
	ui._refresh_campaign()
	root.size = Vector2i(320,740)
	ui._open_cloud()
	await process_frame
	await process_frame
	var cloud: AcceptDialog = null
	for child in ui.get_children():
		if child is AcceptDialog and child.title == "Godot 클라우드 저장":
			cloud = child
			break
	check(is_instance_valid(cloud),"Undo test opens the actual cloud window")
	if is_instance_valid(cloud):
		var undo: Button=cloud.get("undo_button")
		check(not undo.disabled and str(cloud.get("token")).is_empty(),"Undo is available without authentication")
		undo.pressed.emit()
		await process_frame
		await process_frame
		var confirm: AcceptDialog=cloud.get("undo_confirmation")
		var prompt: Label=cloud.get("undo_prompt")
		check(is_instance_valid(confirm) and prompt.text.contains("7턴") and prompt.text.contains("영국"),"Confirm shows the country and turn")
		if is_instance_valid(confirm):
			var bounds:=Rect2(Vector2.ZERO,ui.get_viewport_rect().size)
			var frame:=Rect2(Vector2(confirm.position),Vector2(confirm.size))
			check(bounds.encloses(frame) and cloud.get("undo_ok").size.y>=44,"Mobile confirmation fits viewport %s: %s, button %s" % [bounds,frame,cloud.get("undo_ok").size])
			cloud.get("undo_cancel").pressed.emit()
		await process_frame
		check(ui.campaign.side=="us" and saver.read_snapshot().get("side")=="us","Cancel keeps both active and device saves")
		undo.pressed.emit()
		await process_frame
		confirm=cloud.get("undo_confirmation")
		if is_instance_valid(confirm):
			cloud.get("undo_ok").pressed.emit()
		await process_frame
		check(ui.campaign.side=="uk" and ui.campaign.turn==7 and saver.read_snapshot().get("side")=="uk","Explicit undo restores device save and actual campaign")
		check(str(cloud.get("token")).is_empty() and saver.read_before_cloud().get("side")=="uk","Undo uses no server connection and preserves backup")
		cloud.queue_free()
	for suffix in ["",".tmp",".bak",".before-cloud",".before-cloud.tmp"]:
		if FileAccess.file_exists(saver.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(saver.save_path+suffix))

func _tactical_entry_layout() -> void:
	for dimensions: Vector2i in [Vector2i(320,740),Vector2i(390,740),Vector2i(740,320),Vector2i(1280,800)]:
		root.size = dimensions
		var ui=Scene.instantiate()
		root.add_child(ui)
		ui.saver.save_path = "user://tactical_layout_%d.json" % Time.get_ticks_usec()
		await process_frame
		var state: Game = ui.campaign
		check(state.start("jp",2,["jp","us","uk","au","cn","nl","nz"]),"historical tactical viewport fixture "+str(dimensions))
		check(state.advance(),"natural second-turn opponent fixture "+str(dimensions))
		ui._show_game()
		ui._refresh_campaign()
		ui._open_tab(3)
		for i in range(3):
			await process_frame
		var selected := false
		for attacker: Dictionary in state.naval.fleets:
			if selected or attacker["side"]!=state.side:
				continue
			for defender: Dictionary in state.naval.fleets:
				if defender["side"]==state.side or not ui._battle_blocker(attacker["id"],defender["id"]).is_empty():
					continue
				selected = ui._select_value(ui.fleet_choice,attacker["id"])
				ui._refresh_battle_opponents(attacker)
				selected = selected and ui._select_value(ui.enemy_choice,defender["id"])
				break
		check(selected,"normal selectors establish a legal battle "+str(dimensions))
		ui.battle_direct_button.pressed.emit()
		for i in range(6):
			await process_frame
		var center := ui.get_node("Center") as ScrollContainer
		var bounds: Rect2 = center.get_global_rect()
		var board: Rect2 = ui.battle_grid.get_global_rect()
		check(state.battle_active and ui.battle_panel.is_visible_in_tree() and not ui.battle_preparation.visible,"battle replaces preceding preparation "+str(dimensions))
		check(ui.battle_grid.get_child_count()==144,"first paint populates the complete board "+str(dimensions))
		var tile: Control = ui.battle_grid.get_child(0)
		check(tile.size.x>=20.0 and tile.size.x==ui._tactical_tile_edge(),"first paint uses final readable width "+str(dimensions))
		check(bounds.intersection(board).size.x>=board.size.x-3.0 and bounds.intersection(board).size.y>=2.0*tile.size.y,"board already visible without an extra scroll "+str(dimensions))
		var edge: float = tile.size.x
		var points: int = state.tactical.points
		var round_number: int = state.tactical.round_number
		for ship: String in state.tactical.units:
			if state.tactical.units[ship]["side"]!=state.side:
				continue
			var at: Vector2i = state.tactical.units[ship]["cell"]
			ui.battle_grid.get_child(at.y*12+at.x).pressed.emit()
			break
		await process_frame
		check(not ui.selected_unit.is_empty() and state.tactical.points==points and state.tactical.round_number==round_number and ui.battle_grid.get_child(0).size.x==edge,"selecting a ship neither resizes the board nor spends action points "+str(dimensions))
		var ally: String = ui.selected_unit
		var opponent := ""
		for unit: String in state.tactical.units:
			if state.tactical.units[unit]["side"]!=state.side:
				opponent = unit
				break
		state.tactical.units[ally]["cell"] = Vector2i(0,8)
		state.tactical.units[opponent]["cell"] = Vector2i(3,8)
		state.tactical.terrain = [Vector2i(2,7)]
		state.tactical.points = 3
		ui._paint_battle()
		var blocked: Button = ui.battle_grid.get_child(7*12+2)
		var destination: Button = ui.battle_grid.get_child(8*12+2)
		check(destination.text=="2" and blocked.text=="▧","Board marks an exact-cost destination and omits terrain "+str(dimensions))
		destination.pressed.emit()
		check(state.tactical.points==1 and state.tactical.units[ally]["cell"]==Vector2i(2,8),"One tap spends exactly one point per existing grid step "+str(dimensions))
		var hp: int = state.tactical.units[opponent]["hp"]
		var enemy_tile: Button = ui.battle_grid.get_child(8*12+3)
		enemy_tile.pressed.emit()
		check(state.tactical.points==1 and state.tactical.units[opponent]["hp"]==hp and ui.battle_target_note.text.contains("표적:") and ui.battle_target_note.text.contains("거리 1"),"Inspecting enemy discloses range without firing "+str(dimensions))
		for update_frame in range(4):
			await process_frame
		check(center.get_global_rect().encloses(ui.battle_target_note.get_global_rect()) and
			center.get_global_rect().encloses(ui.battle_fire_button.get_global_rect()) and ui.battle_fire_button.size.y<=56,
			"Target details and a compact confirmation are visible together "+str(dimensions))
		check(not ui.battle_fire_button.disabled,"Explicit fire is available after valid inspection "+str(dimensions))
		ui.battle_fire_button.pressed.emit()
		check(state.tactical.points==0 and state.tactical.units[opponent]["hp"]<hp,"Only the explicit shot consumes its point "+str(dimensions))
		ui._complete_tactical_battle(true)
		for i in range(4):
			await process_frame
		check(not state.battle_active and ui.battle_preparation.visible and ui.battle_result.is_visible_in_tree() and ui.battle_result.text.contains("후퇴"),"retreat restores preparation and result "+str(dimensions))
		check(center.get_global_rect().intersects(ui.battle_result.get_global_rect()),"retreat result is brought into view "+str(dimensions))
		ui.queue_free()
		await process_frame


func _academy_button(container: Node, caption: String) -> Button:
	if container is Button and container.text.contains(caption):
		return container
	for child: Node in container.get_children():
		var found := _academy_button(child,caption)
		if found != null:
			return found
	return null

func _academy_entry_points() -> void:
	root.size = Vector2i(320,640)
	var ui = Scene.instantiate()
	root.add_child(ui)
	await process_frame
	var path: String = Save.new().save_path
	var prior := FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
	var entry := _academy_button(ui.home_screen,"해군사관학교")
	entry.pressed.emit()
	await process_frame
	var school = ui.academy
	check(school.explanation.text.contains(ui.playtest_entry.text),"Academy instructions use the actual home button name")
	var voyage := _academy_button(school,"출항·턴 넘기기")
	var range_drill := _academy_button(school,"소나·사격")
	check(voyage!=null and range_drill!=null and voyage.is_visible_in_tree() and range_drill.is_visible_in_tree(),"Both practice shortcuts are visible on first opening")
	if voyage!=null and range_drill!=null:
		voyage.pressed.emit()
		await process_frame
		check(school.first_turn.is_visible_in_tree() and school.topics.selected==school.course,"Voyage shortcut opens the matching course")
		var oil: int = school.training.economy.resources["oil"]
		_academy_button(school.first_turn,"첫 이동 준비").pressed.emit()
		school.first_move.pressed.emit()
		check(school.first_move.text.contains(ui._tonnes(oil-int(school.training.economy.resources["oil"]))) and school.training_step==2,"Training oil label matches the actual deduction")
		school.first_next.pressed.emit()
		range_drill.pressed.emit()
		await process_frame
		_academy_button(school.practice,"소나").pressed.emit()
		school.cells[8].pressed.emit()
		_academy_button(school.practice,"주포").pressed.emit()
		school.cells[8].pressed.emit()
		check(school.training.turn==2 and school.practice.is_visible_in_tree() and school.shots.get(8,false),"Both training actions remain playable")
	check((FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "")==prior,"Academy practice leaves the campaign save file untouched")
	ui.queue_free()
	await process_frame
