extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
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
func dialogs(ui)->Array:
	return ui.get_children().filter(func(n):return n is ConfirmationDialog and str(n.name).begins_with("TurnEndConfirmation"))
func _run()->void:
	root.size=Vector2i(390,844)
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	ui.saver=Save.new()
	ui.saver.save_path="user://turn-integrity-%d.json"%Time.get_ticks_usec()
	ui.playtest_session=false
	ui.campaign=Game.new()
	ui.campaign.start("uk",0,["uk","de","jp","us"])
	ui._show_game()
	ui._refresh_campaign()
	await process_frame
	var before:int=ui.campaign.turn
	ui._confirm_turn()
	ui._confirm_turn()
	await process_frame
	var prompt:Array=dialogs(ui)
	# Godot renames the second sibling automatically so count all confirmation windows.
	prompt=ui.get_children().filter(func(n):return n is ConfirmationDialog and n.title=="턴 종료")
	check(prompt.size()==1,"Rapid repeated turn action opens exactly one confirmation")
	for dialog in prompt:
		dialog.confirmed.emit()
		dialog.confirmed.emit()
	await process_frame
	check(ui.campaign.turn==before+1,"Repeated confirm signal settles exactly one month")
	var saved:Dictionary=ui.saver.read_snapshot()
	check(int(saved.get("turn",-1))==before+1,"Saved month equals exactly one settlement")
	ui._confirm_turn()
	await process_frame
	prompt=dialogs(ui)
	check(prompt.size()==1,"Next month's confirmation opens normally")
	if prompt.size()==1:
		var previous:int=ui.campaign.turn
		var bytes:String=FileAccess.get_file_as_string(ui.saver.save_path)
		prompt[0].canceled.emit()
		await process_frame
		check(ui.campaign.turn==previous and FileAccess.get_file_as_string(ui.saver.save_path)==bytes,"Cancel changes neither month nor stored bytes")
	ui._confirm_turn()
	await process_frame
	prompt=dialogs(ui)
	if prompt.size()==1:
		var stale=prompt[0]
		var replacement=Game.new()
		replacement.start("se",0,["se","de","jp","us"])
		ui.campaign=replacement
		ui._show_game()
		ui._refresh_campaign()
		var count:int=replacement.turn
		if is_instance_valid(stale) and not stale.is_queued_for_deletion():
			stale.confirmed.emit()
		await process_frame
		check(replacement.turn==count,"Old confirmation cannot advance a replacement campaign")
	# A neutral start with all available actions used exercises the existing
	# no-confirmation path, not the normal prompted path above.
	var peaceful=Game.new()
	peaceful.start("se",0,["se","no","dk","fi"])
	ui.campaign=peaceful
	ui._show_game()
	ui._refresh_campaign()
	for fleet in peaceful.naval.fleets:
		if fleet["side"]==peaceful.side:fleet["used"]=peaceful.turn
	ui._refresh_campaign()
	await process_frame
	var peaceful_turn:int=peaceful.turn
	ui._confirm_turn()
	ui._confirm_turn()
	await process_frame
	check(peaceful.turn==peaceful_turn+1 and dialogs(ui).is_empty(),"direct no-action path ignores a rapid second tap")
	# Multiple UI transitions can draw a chart before a new campaign's
	# ports are supplied. No stale edge, fleet, or selection may be read.
	var map=ui.map_view
	map.set_state(peaceful.side,peaceful.ports,peaceful.diplomacy)
	map.select_port(0)
	map.set_fleets([{"side":peaceful.side,"port":0,"ships":["fixture"]}],{"fixture":{"hp":1}},0,[0,9999])
	map.zoom=2.5
	await process_frame
	check(map.selected_port==0 and map.route_ports==[0] and map.fleet_ports.has(0),"valid map state retained; invalid route excluded")
	map.set_state("",[],null)
	await process_frame
	await process_frame
	check(map.selected_port==-1 and map.active_fleet_port==-1 and map.route_ports.is_empty() and map.fleet_ports.is_empty(),"empty transition clears stale chart state")
	check(map._ports_at(Vector2(50,50)).is_empty(),"empty map pick cannot invent a port")
	map.set_state(peaceful.side,peaceful.ports,peaceful.diplomacy)
	map.select_port(0)
	await process_frame
	check(map.selected_port==0 and not map.current_ports.is_empty(),"new map restored normally")
	ui.queue_free()
	await process_frame
	print("TURN_ACTION_INTEGRITY ",checks," checks ",failures," failures")
	quit(1 if failures else 0)
