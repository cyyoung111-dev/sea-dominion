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
	var value: String = n.text if (n is Label or n is Button) else ""
	for child in n.get_children():
		value += " " + labels(child)
	return value

func speaker_link(n: Node,key: String) -> Button:
	if n is Button and n.get_meta("council_person_key","")==key:
		return n
	for child: Node in n.get_children():
		var link := speaker_link(child,key)
		if link != null:
			return link
	return null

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
	var link := speaker_link(ui.advisor_details,"James Fife Jr.")
	check(link!=null and link.accessibility_name.contains("제임스"),"guest name is a focusable information button")
	if link != null:
		var owner := link.get_window()
		link.pressed.emit()
		await process_frame
		var detail := owner.get_node_or_null("CouncilPersonDetails") as AcceptDialog
		check(detail!=null and detail.visible and labels(detail).contains("관련 안건에만 참석") and labels(detail).contains("게임 능력치"),"guest information opens with role and game statistics")
		if detail != null:
			detail.confirmed.emit()
			await process_frame
		check(owner.get_node_or_null("CouncilPersonDetails")==null and ui.advisor_scene_step==1 and not ui.advisor_terms.is_empty(),"closing leaves same debate and terms")
	var leader_panel := VBoxContainer.new()
	ui.add_child(leader_panel)
	ui._dialogue_bubble(leader_panel,"대표자","home","“지시입니다.”","국가 방침",{"key":"Franklin D. Roosevelt","name":"프랭클린 루스벨트","civilian":true})
	var leader_link := speaker_link(leader_panel,"Franklin D. Roosevelt")
	check(leader_link!=null,"leader name button available without creating fictional roster stats")
	if leader_link != null:
		var leader_owner := leader_link.get_window()
		leader_link.pressed.emit()
		await process_frame
		var leader_popup := leader_owner.get_node_or_null("CouncilPersonDetails") as AcceptDialog
		check(leader_popup!=null and labels(leader_popup).contains("대표자") and not labels(leader_popup).contains("게임 능력치"),"leader info shows office without fabricated stats")
		if leader_popup != null:
			leader_popup.canceled.emit()
			await process_frame
	leader_panel.queue_free()
	check(ui.campaign.economy.gold==funds and ui.campaign.economy.resources["oil"]==oil and ui.strategy_trial.remaining()==5,"opening and cancelling both profiles remains read-only")
	ui.advisor_terms = {"role":"finance","proposal":{"reserve":45,"policy":"liquidity"}}
	ui.advisor_scene_step = 1
	for child in ui.advisor_details.get_children():
		ui.advisor_details.remove_child(child)
		child.queue_free()
	ui._render_advice()
	check(not labels(ui.advisor_details).contains("이 안건에만 참석"),"no invited expert in finance hearing")
	check(ui.COUNCIL_OFFICES.size()==7,"staff council remains seven standing offices")
	var logbook = ui.council_choices
	logbook.record(1,"r1","보급",false,"부품 변화",{"parts":10},{"parts":0})
	check(logbook.current.size()==1 and logbook.current[0]["actual"]["parts"]==0,"hold writes no fictional actual spend")
	logbook.record(1,"r1","보급",false,"고친 예상",{"parts":10},{"parts":10})
	check(logbook.current.size()==1 and logbook.current[0]["expected"]=="고친 예상","repeat hold deduplicated")
	logbook.record(1,"r2","보급",false,"동명 다른 함대",{}, {})
	check(logbook.current.size()==2,"same title on another fleet remains separate")
	logbook.record(1,"r1","보급",true,"당시 추정",{"parts":10,"cp":5},{"parts":8,"cp":4})
	check(logbook.current.size()==2 and logbook.current[1]["actual"]["parts"]==-2 and logbook.current[1]["actual"]["cp"]==-1,"execution replaces previous hold with measured delta only")
	logbook.roll(2)
	check(logbook.current.is_empty() and logbook.previous.size()==2,"debrief past turn rollover")
	logbook.record(1,"stale","과거",true,"",{},{})
	check(logbook.current.is_empty(),"stale reject")
	ui._render_choice_summary()
	check(labels(ui.advisor_details).contains("지난달 결정") and labels(ui.advisor_details).contains("월말 정산"),"review labels separate order effect from monthly total")
	logbook.clear()
	check(logbook.previous.is_empty() and logbook.current.is_empty(),"new game clears ephemeral records")
	print("COUNCIL_EXPERT_UI_CHECKS ",total," failures ",fails)
	ui.free()
	quit(1 if fails else 0)
