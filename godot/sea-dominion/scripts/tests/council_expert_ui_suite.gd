extends SceneTree
const Scene = preload("res://scenes/main.tscn")
var total := 0
var fails := 0

func _initialize() -> void:
	call_deferred("_exercise")

func check(ok: bool, description: String) -> void:
	total += 1
	if not ok:
		fails += 1
		push_error(description)

func labels(n: Node) -> String:
	var value: String = n.text if n is Label else ""
	for child in n.get_children():
		value += " " + labels(child)
	return value

func _exercise() -> void:
	root.size = Vector2i(320,640)
	var ui = Scene.instantiate()
	root.add_child(ui)
	await process_frame
	ui.playtest_session = true
	check(ui.campaign.start("us",2,["us","jp","uk"]),"trial campaign loaded in real scene")
	check(ui.strategy_trial.post(ui.campaign,"submarine","James Fife Jr."),"appoint new actual candidate")
	check(ui.strategy_trial.post(ui.campaign,"aviation","Arthur W. Radford"),"appoint air guest")
	var funds: int = int(ui.campaign.economy.gold)
	var oil: int = int(ui.campaign.economy.resources["oil"])
	ui.advisor_terms = {"role":"shipyard","proposal":{"action":"repair","ship":"usNautilus","port":0,"hp":50,"after":100,"cost":10}}
	var specs: Dictionary = preload("res://data/naval_roster.json").data["ships"]
	for k: String in specs:
		if specs[k]["side"]=="us" and specs[k]["abbr"]=="SS":
			ui.advisor_terms["proposal"]["ship"]=k
			break
	ui.advisor_scene_step = 0
	ui._render_advice()
	check(ui.advisor_has_debaters and not labels(ui.advisor_details).contains("제임스 파이프"),"no guest speech before discussion")
	ui.advisor_scene_step = 1
	ui._render_advice()
	var transcript := labels(ui.advisor_details)
	check(transcript.contains("제임스 파이프") and transcript.contains("이 안건에만 참석") and not transcript.contains("Arthur W. Radford"),"only relevant guest and caption rendered")
	check(ui.campaign.economy.gold==funds and ui.campaign.economy.resources["oil"]==oil and ui.strategy_trial.remaining()==5,"rendering does not execute any command")
	ui.advisor_terms = {"role":"finance","proposal":{"reserve":45,"policy":"liquidity"}}
	ui.advisor_scene_step = 1
	for child in ui.advisor_details.get_children():
		ui.advisor_details.remove_child(child)
		child.queue_free()
	ui._render_advice()
	check(not labels(ui.advisor_details).contains("이 안건에만 참석"),"no invited expert in finance hearing")
	check(ui.COUNCIL_OFFICES.size()==7,"staff council remains seven standing offices")
	print("COUNCIL_EXPERT_UI_CHECKS ",total," failures ",fails)
	ui.free()
	quit(1 if fails else 0)
