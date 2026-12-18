extends SceneTree

var failures := 0
var checks := 0
var executions := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL ",label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.playtest_session = true
	scene._show_playtest_setup()
	scene.chosen_side = "us"
	scene.history_choice.button_pressed = true
	scene._start_campaign()
	await process_frame
	check(scene.campaign.turn==1 and scene._headquarters_due(),"briefing is due before the first council")
	check(not scene.strategy_trial.directive.is_empty(),"initial order exists")
	scene._toggle_advisors()
	check(is_instance_valid(scene.headquarters_dialog) and scene.headquarters_dialog.visible and not scene.advisor_dialog.visible,"headquarters opens first")
	scene.headquarters_dialog.get_ok_button().pressed.emit()
	await process_frame
	await process_frame
	check(not scene._headquarters_due(),"confirmed initial report")
	for child: Node in scene.get_children():
		if child is AcceptDialog and child.visible:
			child.hide()
	scene._request_headquarters("test motion","diplomacy",-1,func(): executions += 1)
	check(executions==0,"no execution when opening dialog")
	var confirm: AcceptDialog = scene.headquarters_dialog
	confirm.confirmed.emit()
	confirm.confirmed.emit()
	check(executions==1,"one exact authorization can only execute once")
	await process_frame
	scene._request_headquarters("test attack","attack",-1,func(): executions += 1)
	scene.headquarters_dialog.confirmed.emit()
	check(executions==1,"unready fleet is denied; no action")
	await process_frame
	scene.campaign.turn = 2
	check(not scene._headquarters_due(),"no periodic report at turn 2")
	var previous: Array[String] = scene._enemy_roster()
	var opponent := ""
	for nation: String in scene.campaign.participants:
		if nation!=scene.campaign.side and not previous.has(nation):
			opponent = nation
			break
	check(not opponent.is_empty(),"fixture contains nonbelligerent country")
	if not opponent.is_empty():
		scene.campaign.diplomacy.change(scene.campaign.side,opponent,"war")
		scene._detect_emergency(previous,scene.campaign.owned_count())
		check(scene._headquarters_due() and scene.headquarters_emergency.size()==1,"new conflict triggers emergency on turn 2")
		scene._open_headquarters(false)
		scene.headquarters_dialog.confirmed.emit()
		await process_frame
		check(not scene._headquarters_due(),"emergency does not change quarterly cycle")
	scene.campaign.turn=4
	check(scene._headquarters_due(),"another regular report on turn 4")
	print("HEADQUARTERS_UI_CHECKS ",checks," failures ",failures)
	quit(1 if failures else 0)
