extends SceneTree

var failures := 0
var checks := 0
var executions := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL ",label)

func visible_text(node: Node) -> String:
	var parts: PackedStringArray = []
	if (node is Label or node is Button) and node.visible:
		parts.append(node.text)
	for child: Node in node.get_children():
		parts.append(visible_text(child))
	return " ".join(parts)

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
	check(scene._with_cp("실행",0)=="실행 · 지휘력 소모 없음" and scene._with_cp("실행",2)=="실행 · 지휘력 2 소모","Zero and nonzero costs are clearly distinguished")
	check(scene._cp("shipbuilding")==2 and scene.strategy_trial.capacity>=5 and scene.strategy_trial.capacity<=10,"The visible wording does not change command cost or capacity")
	scene._toggle_advisors()
	check(is_instance_valid(scene.headquarters_dialog) and scene.headquarters_dialog.visible and not scene.advisor_dialog.visible,"headquarters opens first")
	var intro: String = visible_text(scene.headquarters_dialog)
	var terms = scene.headquarters_dialog.find_child("HeadquartersDirectiveTerms",true,false)
	var order: Dictionary = scene.strategy_trial.directive
	var literal: String = scene.strategy_trial.order_explanation(order["kind"],scene.campaign)
	check(terms!=null and intro.contains("이행 조건") and intro.contains("다음 정기 보고"),"Briefing separates enforceable game terms from the scene")
	if terms!=null and not scene.strategy_trial.order_is_met(scene.campaign):
		check(visible_text(terms).contains(literal) and not intro.contains("“"+literal),"Initial briefing keeps the real rule text outside quotation marks")
		for part: String in intro.split("“").slice(1):
			var speech := part.get_slice("”",0)
			check(not speech.contains("백만") and not speech.contains("지휘력"),"Leadership speaks about priorities rather than currency or action points")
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
	scene.strategy_trial.last_directive_outcome = {"kind":"fortify","met":false,"trust":-6,
		"hearing":"중간 보고를 약속한 한 달 연장","conditional_report":"중간 보고 미달","checkpoint_state":"missed"}
	scene._open_headquarters(false)
	var report := visible_text(scene.headquarters_dialog)
	check(report.contains("정산 전에 예비금") and report.contains("중간에 무엇을 확인"),"missed checkpoint prompts a distinct exchange at next report")
	scene.headquarters_dialog.confirmed.emit()
	await process_frame
	scene.campaign.turn=7
	scene.strategy_trial.last_directive_outcome = {"kind":"fortify","met":true,"trust":4,
		"hearing":"중간 보고를 약속한 한 달 연장","conditional_report":"중간 보고 통과","checkpoint_state":"kept"}
	scene._open_headquarters(false)
	report = visible_text(scene.headquarters_dialog)
	check(report.contains("기한 안에 달성") and not report.contains("정산 전에 예비금"),"success acknowledges previous decision without repeating failure advice")
	scene.free()
	root.size = Vector2i(320,640)
	var narrow = load("res://scenes/main.tscn").instantiate()
	root.add_child(narrow)
	await process_frame
	narrow.playtest_session = true
	check(narrow.campaign.start("us",2,["us","jp","uk","au","nl"]),"mobile council fixture")
	narrow.strategy_trial.seed_review(narrow.campaign)
	narrow.strategy_trial.offer_directive(narrow.campaign)
	var posting_before: Dictionary = narrow.strategy_trial.directive.duplicate(true)
	narrow._trial_management(true)
	await process_frame
	var posting_box = narrow.find_child("TrialPostingContent",true,false)
	var posting_order = narrow.find_child("PostingDirectiveFirst",true,false)
	var posting_form = narrow.find_child("PostingAssignmentPrompt",true,false)
	check(posting_box!=null and posting_order!=null and posting_form!=null and posting_box.get_child(0)==posting_order.get_parent() and posting_order.get_parent().get_index()<posting_form.get_index(),"mobile opening orders are the first card before appointment controls")
	check(posting_order!=null and visible_text(posting_order).contains("상부 지시") and visible_text(posting_order).contains("이행 조건") and narrow.strategy_trial.directive==posting_before,"rule card remains visible without confirming or changing the order")
	if posting_box!=null:
		var posting_window: Node = posting_box.get_parent().get_parent().get_parent()
		if posting_window is AcceptDialog:
			posting_window.hide()
			posting_window.canceled.emit()
	narrow._render_priorities({})
	var council_order = narrow.advisor_details.find_child("CouncilCurrentDirective",true,false)
	check(council_order!=null and narrow.advisor_details.get_child(0)==council_order.get_parent(),"council priority shows the current directive before strategic options when no warning is active")
	var budget = load("res://scripts/core/council_budget.gd")
	var offers: Array = narrow.strategy_trial.hearing_options(narrow.campaign,budget.forecast(narrow.campaign))
	check(offers.size()==3 and offers[2]["id"]=="conditional" and offers[2]["approved"],"real budget offers another decision route")
	if offers.size()==3:
		narrow.advisor_dialog.popup_centered(Vector2i(268,520))
		var funds: int = narrow.campaign.economy.gold
		narrow._open_directive_hearing(offers[2])
		await process_frame
		var filing: AcceptDialog = narrow.headquarters_dialog
		var wording := visible_text(filing)
		check(filing.visible and filing.size.x<=320 and wording.contains("중간 보고") and wording.contains("대가"),"mobile scene gives context and discloses the binding condition")
		check(narrow.strategy_trial.directive.get("response","")=="" and narrow.campaign.economy.gold==funds,"opening dialogue never pledges resources")
		filing.confirmed.emit()
		await process_frame
		await process_frame
		check(narrow.strategy_trial.directive.get("response")=="conditional" and narrow.campaign.economy.gold==funds,"headquarters reply records only the chosen obligation")
		check(is_instance_valid(narrow.headquarters_dialog) and visible_text(narrow.headquarters_dialog).contains("중간 장부"),"actual reply changes with the player's proposal")
		narrow._render_directive()
		check(visible_text(narrow.advisor_details).contains("충족 +4"),"directive card uses the same reward as the final settlement")
	narrow.free()
	await process_frame
	# Match the player's screenshot: Roosevelt, first turn of August 1942.
	var late = load("res://scenes/main.tscn").instantiate()
	root.add_child(late)
	await process_frame
	check(late.campaign.start("us",3,["us","jp","uk","au","nl"]) and late.campaign.current_date()==[1942,8],"1942 August campaign matches the reported scene")
	var home: Dictionary = late.campaign.ports[late.campaign.goal["home"]]
	var fort: int = int(home.get("fort",0))
	late.strategy_trial.directive = {"kind":"fortify","before":fort,"deadline":4}
	late._open_headquarters(false)
	await process_frame
	var brief: String = visible_text(late.headquarters_dialog)
	var effects = late.headquarters_dialog.find_child("HeadquartersDirectiveTerms",true,false)
	check(brief.contains("루스벨트") and brief.contains("3턴까지") and effects!=null and late.headquarters_dialog.size.x<int(late.get_viewport_rect().size.x),"Mobile Roosevelt scene keeps the actual deadline and a separate rule card")
	if effects!=null:
		check(visible_text(effects).contains("지휘력 1") and visible_text(effects).contains("자금 %d백만" % (60*(fort+1))),"Actual upgrade cost remains visible outside character dialogue")
		home["fort"] = fort+1
		var achieved := VBoxContainer.new()
		late.add_child(achieved)
		late._render_leadership_dialogue(achieved,late.strategy_trial.directive,late.strategy_trial.order_is_met(late.campaign))
		check(visible_text(achieved).contains("현재 충족") and not visible_text(achieved).contains("지휘력"),"Fulfilled condition does not advertise another charge")
		check(not visible_text(achieved).contains("무리하게 비우진 마시오") and visible_text(achieved).contains("이대로 지켜"),"Fulfilled Roosevelt scene no longer repeats the original request")
	var reserve_voice: String = late._directive_staff_voice("reserve")
	check(reserve_voice.contains("예산") and not reserve_voice.contains("석유"),"Treasury order elicits a treasury tradeoff, not the fuel-order fallback")
	check(late._directive_staff_voice("unknown").is_empty(),"Unknown order cannot cause a mismatched spoken warning")
	var proposal := {"origin":int(late.campaign.goal["home"]),"port":int(late.campaign.goal["home"]),"supply":90,"source_risk":0,"focus":"reinforce"}
	var before_dialogue: Dictionary={"turn":late.campaign.turn,"cash":late.campaign.economy.gold}
	var voice: String=late._advisor_voice("operations",proposal)
	check(voice.contains(late._port_name(proposal["port"])) and not voice.contains("→") and not voice.contains("무함대"),"Staff speaks in sentences instead of reading the forecast card")
	var player_line: String=late._player_motion_voice("operations",proposal)
	check(player_line.contains("검토해 주십시오") and not player_line.contains("→") and not player_line.contains("200톤"),"Player's motion is spoken, not a menu title or price")
	check(late.campaign.turn==before_dialogue["turn"] and late.campaign.economy.gold==before_dialogue["cash"],"Rendering alternative dialogue cannot advance the campaign")
	late.free()
	print("HEADQUARTERS_UI_CHECKS ",checks," failures ",failures)
	quit(1 if failures else 0)
