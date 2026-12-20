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
		check(leader_popup!=null and labels(leader_popup).contains("1882–1945") and labels(leader_popup).contains("주요 이력") and labels(leader_popup).contains("루스벨트 대통령도서관"),"historical leader biography presents lifetime, context and an authoritative source in the mobile popup")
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
	var candidate: Dictionary = {}
	for f: Dictionary in ui.campaign.naval.fleets:
		if f["side"]!="us":
			continue
		f["supply"]=60
		var offer: Dictionary = ui._first_move_offer(int(f["id"]))
		if not offer.is_empty() and not ui._same_fleet_supply(int(f["id"])).is_empty():
			candidate=offer
			break
	check(not candidate.is_empty(),"existing campaign provides actual competing game orders")
	if not candidate.is_empty():
		ui.game_panel.show()
		ui.active_game_page=-1
		ui.advisor_detail_turn=ui.campaign.turn
		ui.advisor_details_open=true
		ui.advisor_dialog.show()
		ui._open_advisor_role("operations",candidate)
		ui._proceed_advice_scene()
		check(ui.advisor_scene_step==1 and labels(ui.advisor_details).contains("내 의견 발의"),"motion controls are accessible after original proposal")
		var compare := labels(ui.advisor_details)
		check(compare.contains("원안·대안 한눈에 비교") and compare.contains("원안 · 함대 이동") and compare.contains("출항 대신 현 위치에서 먼저 보급"),"320px trial presents same-fleet move and supply before choosing")
		check(compare.contains("보류 대비 다음 정산") and compare.contains("부품") and compare.contains("석유") and compare.contains("지휘"),"comparison shows actual immediate resources and points alongside month-end projection")
		var proposals: Array = ui._motion_alternatives(candidate)
		var alternative: Dictionary = proposals[0]
		check(alternative["role"]=="logistics" and alternative["proposal"]["fleet"]==candidate["fleet"],"disagreeing plan is an actionable supply order for the same fleet")
		var cp: int = ui.strategy_trial.remaining()
		var trust: int = ui.strategy_trial.confidence
		var fuel: int = ui.campaign.economy.resources["oil"]
		var parts: int = ui.campaign.economy.resources["parts"]
		var active_fleet: Dictionary = ui.campaign.naval.find_fleet(int(candidate["fleet"]))
		var base_port: int = active_fleet["port"]
		var nameless: bool = ui._council_speaker("logistics").is_empty()
		ui._choose_motion_alternative(alternative,false)
		check(not nameless or ui.advisor_terms.get("role","")=="operations","vacant office cannot submit a counteroffer")
		if ui.advisor_terms.has("motion_origin"):
			ui._restore_motion_origin()
		if nameless:
			check(ui.strategy_trial.post(ui.campaign,"logistics","Richmond Kelly Turner"),"eligible named staff accepts logistics office")
		ui._refresh_first_turn()
		check(labels(ui.advisor_details).contains("에게 근거 다시 묻기"),"named second speaker exposes a follow-up in narrow council layout")
		ui._ask_council_followup("logistics")
		check(labels(ui.advisor_details).contains("이번 행동 기회") and ui.advisor_scene_step==1,"logistics follow-up compares the opportunity cost of holding")
		ui._proceed_advice_scene()
		check(labels(ui.advisor_details).contains("추가로 들은 근거") and ui.advisor_scene_step==2,"decision carries that advisor's contribution forward")
		ui._go_back_to_council_discussion()
		check(ui.advisor_scene_step==1 and labels(ui.advisor_details).contains("이번 행동 기회") and ui.strategy_trial.remaining()==cp and ui.strategy_trial.confidence==trust and ui.campaign.economy.resources["oil"]==fuel,"decision can reopen discussion without spending or moving")
		ui._ask_council_followup("logistics")
		check(not labels(ui.advisor_details).contains("이번 행동 기회") and ui.advisor_terms.get("followup_officer","")=="","same reply can be closed without affecting the proposal")
		ui._choose_motion_alternative(alternative,false)
		check(ui.advisor_terms.get("motion_author","")=="logistics" and speaker_link(ui.advisor_details,ui.strategy_trial.posting(ui.campaign,"logistics"))!=null,"real staff member speaks and submits a separate selectable motion")
		ui._restore_motion_origin()
		ui._choose_motion_alternative(alternative,true,"보급하고 다음 달 재검토")
		check(ui.advisor_terms.get("motion_author","")=="player" and labels(ui.advisor_details).contains("보급하고 다음 달 재검토") and labels(ui.advisor_details).contains("비교할 원안"),"commander's alternative and rationale enter the debate")
		if ui._council_speaker("operations").is_empty():
			check(ui.strategy_trial.post(ui.campaign,"operations","Ernest King"),"appointed operations officer can be questioned")
		ui._refresh_first_turn()
		check(labels(ui.advisor_details).contains("원안을 미루면 무엇을 놓치나?") and labels(ui.advisor_details).contains("대안으로 얻는 것은?"),"revision shows questions for available offices")
		ui._ask_revision_question("risk")
		check(labels(ui.advisor_details).contains("석유 200톤과 해당 함대의 이동 기회") and int(ui.advisor_scene_step)==1,"original officer explains cost of deferring without advancing the decision")
		ui._ask_revision_question("gain")
		check(labels(ui.advisor_details).contains("부품 200톤을 쓰면") and str(ui.advisor_terms.get("revision_question"))=="gain","second answer gives measured supply benefit and replaces the previous answer")
		ui._ask_revision_question("unrecognized")
		check(str(ui.advisor_terms.get("revision_question"))=="gain","unknown question cannot mutate the motion")
		check(not ui._execute_advice() and active_fleet["port"]==base_port and ui.campaign.economy.resources["parts"]==parts and ui.strategy_trial.confidence==trust and ui.strategy_trial.remaining()==cp,"filing or reviewing makes no changes")
		ui._restore_motion_origin()
		check(ui.advisor_terms.get("proposal",{})==candidate and ui.advisor_scene_step==1,"return restores the original without an implicit hold")
		ui._choose_motion_alternative(alternative,true,"")
		ui._proceed_advice_scene()
		var final_compare: Node = ui.advisor_details.find_child("CouncilFinalMotionComparison",true,false)
		check(final_compare!=null and labels(final_compare).contains("원안과 현재 대안") and labels(final_compare).contains("아직 집행하지 않았습니다."),"final motion choice retains original-versus-alternative comparison without running an order")
		ui.campaign.economy.resources["parts"]=parts-1
		check(not ui._execute_advice() and active_fleet["supply"]==60,"resource drift rejects a reviewed counteroffer")
		ui.campaign.economy.resources["parts"]=parts
		ui._open_advisor_role("operations",candidate)
		ui._proceed_advice_scene()
		ui._choose_motion_alternative(alternative,true,"")
		ui._proceed_advice_scene()
		check(ui._execute_advice() and not ui._execute_advice() and active_fleet["supply"]>60 and active_fleet["port"]==base_port and ui.campaign.economy.resources["oil"]==fuel and ui.campaign.economy.resources["parts"]==parts-2,"only the selected alternative executes, once")
		if ui._council_speaker("finance").is_empty():
			check(ui.strategy_trial.post(ui.campaign,"finance","Henry Morgenthau Jr."),"named finance officer is assigned for the compromise hearing")
		ui.campaign.trade.foreign.clear()
		ui.campaign.trade.cash_reserve=15
		ui.campaign.trade.policy="balanced"
		var initial: Dictionary = ui._first_move_offer(int(candidate["fleet"]))
		ui.advisor_details_open=true
		ui.advisor_dialog.show()
		ui._open_advisor_role("operations",initial)
		ui._proceed_advice_scene()
		var fund: Dictionary = {}
		for motion: Dictionary in ui._motion_alternatives(initial):
			if motion["role"]=="finance":
				fund=motion
		check(not fund.is_empty() and fund["proposal"].has("reserve"),"council presents a real reserve policy when no oil import is available")
		if not fund.is_empty():
			ui._choose_motion_alternative(fund,true,"")
			ui._ask_revision_question("gain")
			var middle: Dictionary = ui._balanced_reserve_plan(fund["proposal"])
			var full: int = fund["proposal"]["reserve"]
			var floor: int = ui.campaign.trade.cash_reserve
			check(not middle.is_empty() and int(middle["reserve"])>floor and int(middle["reserve"])<full and labels(ui.advisor_details).contains("교역에 쓸 돈"),"operations and finance compare the real midpoint with the original figure")
			var directive: Dictionary = ui.strategy_trial.directive.duplicate(true)
			ui.strategy_trial.directive={"kind":"reserve","cash_floor":full}
			check(ui._balanced_reserve_plan(fund["proposal"]).is_empty(),"cannot undercut an active headquarters reserve floor")
			ui.strategy_trial.directive=directive
			if not middle.is_empty():
				ui._select_reserve_compromise()
				check(ui.advisor_terms["proposal"]==middle and ui.campaign.trade.cash_reserve==floor and ui.strategy_trial.confidence==trust,"selecting a compromise only starts its review")
				ui._return_reserve_advice()
				check(ui.advisor_terms["proposal"]==fund["proposal"],"returning restores the exact unamended finance plan")
				ui._ask_revision_question("gain")
				ui._select_reserve_compromise()
				ui._proceed_advice_scene()
				ui.campaign.trade.cash_reserve=floor+1
				check(not ui._execute_advice() and ui.campaign.trade.cash_reserve==floor+1,"a change to the preceding reserve invalidates stale compromise terms")
				ui.campaign.trade.cash_reserve=floor
				ui._open_advisor_role("operations",initial)
				ui._proceed_advice_scene()
				ui._choose_motion_alternative(fund,true,"")
				ui._select_reserve_compromise()
				ui._proceed_advice_scene()
				check(ui._execute_advice() and not ui._execute_advice() and ui.campaign.trade.cash_reserve==middle["reserve"] and ui.campaign.economy.resources["oil"]==fuel,"only selected reserve amendment takes effect once; deployment remains untouched")
	var isolated_log = preload("res://scripts/core/council_choices.gd").new()
	check(isolated_log.pledge_reserve(2,45) and not isolated_log.pledge_reserve(2,60),"one pledge and no overwritten target")
	check(not isolated_log.settle_reserve(2,45,45) and isolated_log.settle_reserve(3,44,39),"settlement target triggers once on correct turn")
	check(not isolated_log.reserve_review["has_cash"] and not isolated_log.reserve_review["kept_policy"] and not isolated_log.settle_reserve(3,100,100),"miss reports both dimensions without rewriting")
	isolated_log.clear()
	check(isolated_log.reserve_pledge.is_empty() and isolated_log.reserve_review.is_empty(),"pledges never persist into a new trial")
	var fresh_budget: Dictionary = ui._finance_offer()
	check(not fresh_budget.is_empty(),"updated financing plan available")
	if not fresh_budget.is_empty():
		ui.advisor_details_open=true
		ui.advisor_dialog.show()
		ui._open_advisor_role("finance",fresh_budget)
		ui._proceed_advice_scene()
		if ui.advisor_scene_step==1:
			ui._proceed_advice_scene()
		var initial_confidence: int = ui.strategy_trial.confidence
		var initial_cash: int = ui.campaign.economy.gold
		ui._toggle_reserve_pledge()
		check(bool(ui.advisor_terms.get("reserve_pledge",false)) and logbook.reserve_pledge.is_empty() and ui.strategy_trial.confidence==initial_confidence and ui.campaign.economy.gold==initial_cash and labels(ui.advisor_details).contains("약속 예정"),"review arms a pledge without registering or altering game state")
		ui._reconsider_advice()
		check(logbook.reserve_pledge.is_empty(),"holding the motion does not create a promise")
		ui._open_advisor_role("finance",fresh_budget)
		ui._proceed_advice_scene()
		if ui.advisor_scene_step==1:
			ui._proceed_advice_scene()
		ui._toggle_reserve_pledge()
		var issued: int = ui.campaign.turn
		check(ui._execute_advice() and logbook.reserve_pledge.get("due",0)==issued+1 and logbook.reserve_pledge.get("target",0)==fresh_budget["reserve"],"explicitly executed financing registers the matching pledge")
		ui._advance_turn()
		check(ui.campaign.turn==issued+1 and logbook.reserve_pledge.is_empty() and logbook.reserve_review.get("cash",-1)==ui.campaign.economy.gold and logbook.reserve_review.get("reserve",-1)==ui.campaign.trade.cash_reserve,"next actual monthly settlement independently evaluates policy and cash")
		ui._render_reserve_pledge_report()
		check(labels(ui.advisor_details).contains("회의 약속과 이행 보고") and labels(ui.advisor_details).contains("다른 명령·수입·정산"),"next council labels real values and avoids implying causality")
	ui.strategy_trial = preload("res://scripts/core/council_strategy.gd").new()
	logbook.clear()
	check(ui.campaign.start("us",2,["us","ca"],"survival"),"legal USA survival campaign opens")
	var targets: Dictionary = ui.campaign.victory.targets.duplicate(true)
	var home: int = ui.campaign.goal["home"]
	var initial_progress: Dictionary = ui.campaign.victory.council_progress(ui.campaign)
	check(initial_progress["remaining"]>0 and not ui.campaign.outcome["win"],"normal evaluator reports initial shortfalls without awarding victory")
	ui.game_panel.show()
	ui.active_game_page = -1
	ui.advisor_detail_turn = ui.campaign.turn
	ui.advisor_details_open = true
	ui.advisor_category = "priority"
	ui.advisor_dialog.show()
	ui._refresh_first_turn()
	check(labels(ui.advisor_details).contains("승리까지 · 남은 조건"),"priority page offers compact entry")
	ui._toggle_victory_progress()
	check(labels(ui.advisor_details).contains("최소 경과 기간") and labels(ui.advisor_details).contains("본토 상업 투자 검토"),"320 px conditions and actionable guidance")
	var offer: Dictionary = ui._victory_home_offer()
	check(offer.get("port",-1)==home,"offer actually targets the home port")
	ui._open_advisor_role("administration",offer)
	while ui.advisor_scene_step<2 and not ui.advisor_terms.is_empty():
		ui._proceed_advice_scene()
	check(ui._execute_advice() and logbook.victory_changes.any(func(row): return row["name"]=="본토 상업" and row["change"]>0),"real approved commerce command changes the home objective")
	var other := -1
	for port: Dictionary in ui.campaign.ports:
		if port["id"]!=home and port["owner"]=="us" and int(port.get("fort",0))<3 and ui.campaign.economy.gold>=60*(int(port.get("fort",0))+1):
			other = port["id"]
			break
	check(other>=0 and ui.campaign.government.invest(ui.campaign,other,"defense"),"defense investment is actually executable at another owned port")
	var advanced := 0
	while advanced<24 and ui.campaign.advance():
		advanced += 1
	check(advanced==24 and ui.campaign.outcome["win"] and ui.campaign.turn==25,"normal campaign reaches real victory after advancing 24 turns")
	check(ui.campaign.victory.targets==targets and ui.campaign.victory.council_progress(ui.campaign)["remaining"]==0,"victory requirements remain unchanged")

	check(ui.campaign.start("us",3,["us","jp","uk"]),"US 1942 war baseline starts with actual objective and graph")
	ui.active_game_page = -1
	ui.advisor_detail_turn = ui.campaign.turn
	ui.advisor_category = "priority"
	ui.advisor_details_open = true
	ui.advisor_dialog.show()
	ui._refresh_fleets()
	ui._refresh_first_turn()
	var proposals: Array[Dictionary] = ui._victory_operations()
	check(not proposals.is_empty() and proposals.size() <= 2,"objective recommendations use the real map and cap the list")
	if not proposals.is_empty():
		var offer_plan: Dictionary = proposals[0]
		var target: int = offer_plan["objective"]
		var owner: String = ui.campaign.ports[target]["owner"]
		check(ui.campaign.diplomacy.relation("us",owner)=="war" and owner!="neutral","target is an already opposing public port, never a neutral or ally")
		check(labels(ui.advisor_details).contains("준비") and labels(ui.advisor_details).contains(ui._port_name(target)),"compact priority points to specific target before expanding")
		ui._toggle_victory_progress()
		if not ui.council_victory_expanded:
			ui._toggle_victory_progress()
		check(labels(ui.advisor_details).contains("승리 우선 안건"),"expanded view includes ranked objectives")
		var points: int = ui.strategy_trial.remaining()
		var remaining_oil: int = ui.campaign.economy.resources["oil"]
		var prior_owned: int = ui.campaign.owned_count()
		var prior_turn: int = ui.campaign.turn
		var prior_isolation: bool = ui.advisor_dialog.visible
		var stale := offer_plan.duplicate()
		stale["turn"] -= 1
		ui._prepare_victory_operation(stale)
		check(prior_isolation and ui.advisor_dialog.visible,"outdated proposal cannot change the screen or arm an order")
		ui._prepare_victory_operation(offer_plan)
		check(ui.active_game_page==0 and not ui.advisor_dialog.visible and ui._selected(ui.fleet_choice)==offer_plan["fleet"] and ui._selected(ui.destination_choice)==offer_plan["port"],"review opens exact matching existing fleet command")
		check(ui.campaign.turn==prior_turn and ui.campaign.owned_count()==prior_owned and ui.campaign.economy.resources["oil"]==remaining_oil and ui.strategy_trial.remaining()==points,"navigation has no battle, spend, capture or writes")
		if not offer_plan["staging"]:
			var blocked: String = ui.campaign.combat.capture_blocker(offer_plan["fleet"],offer_plan["port"],"us",prior_turn,ui.campaign.ports,ui.campaign.naval,ui.campaign.diplomacy,ui.campaign.economy)
			check(not blocked.is_empty() and not ui.campaign.capture_port(offer_plan["fleet"],offer_plan["port"]),"the real starting target cannot bypass its defense")
			check(ui.campaign.owned_count()==prior_owned and ui.campaign.economy.resources["oil"]==remaining_oil,"rejected capture neither consumes oil nor changes ownership")
		if not offer_plan["staging"]:
			ui._explain_capture_blocker(offer_plan["fleet"],offer_plan["port"])
			check(ui.blocked_capture_review.visible and ui.blocked_capture_review.text.contains(ui._port_name(target)),"a confirmed defender block exposes a target-specific review entry")
			ui._open_blocked_capture_review()
			check(ui.active_game_page==3 and ui.battle_choice_note.visible and ui.battle_choice_note.text.contains("직접전투") and ui.battle_choice_note.text.contains("자동전투"),"existing battle tab offers distinct direct and auto controls")
			check(not ui.campaign.battle_active and ui.campaign.economy.resources["oil"]==remaining_oil and not is_instance_valid(ui.headquarters_dialog),"navigation cannot begin combat, spend oil, or reuse the capture approval")
			var enemy: int = ui._selected(ui.enemy_choice,-1)
			var opposing: Dictionary = ui.campaign.naval.find_fleet(enemy) if enemy>=0 else {}
			check((not opposing.is_empty() and opposing["port"]==target) or (enemy<0 and ui.battle_choice_note.text.contains("여럿")),"review uses only the target's defenders and leaves multiple choices to the player")
			ui._open_tab(0)
			ui.blocked_capture["turn"] = prior_turn-1
			ui._open_blocked_capture_review()
			check(ui.active_game_page==0 and not ui.blocked_capture_review.visible,"expired review goes nowhere and removes its control")
		ui.campaign.economy.resources["oil"]=0
		check(ui._victory_operations().is_empty(),"unaffordable options are not advertised")
		ui.playtest_session=false
		check(ui._victory_operations().is_empty(),"legacy campaigns retain their behavior")

	var Game = preload("res://scripts/core/campaign_state.gd")
	var protected = Game.new()
	var pressure = Game.new()
	var normal = Game.new()
	for match_game in [protected,pressure,normal]:
		match_game.start("us",3,["us","jp","uk"])
		match_game.naval.add_trial_detachments(match_game.side,match_game.year,match_game.ports)
	var af: Dictionary = protected.naval.find_fleet(1)
	var df: Dictionary = protected.naval.find_fleet(8)
	check(af["side"]=="us" and df["side"]=="jp" and df["port"] in protected.ai.adjacent_ports(af["port"]),"real Wake scenario has a legal battle with no inferred enemies")
	var oil_before: int = protected.economy.resources["oil"]
	var first_hp: int = protected.naval.ships[af["ships"][0]]["hp"]
	var defence_hp: int = protected.naval.ships[df["ships"][0]]["hp"]
	var ports_before: int = protected.owned_count()
	var withdrawal: Dictionary = protected.combat.engage(1,8,"us",1,protected.naval,protected.diplomacy,protected.economy,10)
	check(withdrawal.get("action")=="delegated_withdrawal" and withdrawal["loss_cap"]==10,"10% cap refuses real hypothetical loss above the agreed limit")
	check(protected.naval.ships[af["ships"][0]]["hp"]==first_hp and protected.naval.ships[df["ships"][0]]["hp"]==defence_hp and protected.owned_count()==ports_before,"withdrawal deals no damage and never captures")
	check(protected.economy.resources["oil"]==oil_before-2 and af["used"]==1 and af["supply"]==95,"a withdrawn sortie still spends fuel, supply and this turn's action")
	check(protected.combat.engage(1,8,"us",1,protected.naval,protected.diplomacy,protected.economy,25).is_empty() and protected.economy.resources["oil"]==oil_before-2,"loss threshold cannot be probed by resubmitting this turn")
	var delegated: Dictionary = pressure.combat.engage(1,8,"us",1,pressure.naval,pressure.diplomacy,pressure.economy,25)
	var standard: Dictionary = normal.combat.engage(1,8,"us",1,normal.naval,normal.diplomacy,normal.economy)
	check(delegated.get("action")=="delegated_engagement" and delegated["loss_cap"]==25 and delegated["damage_attacker"]==standard["damage_attacker"] and delegated["damage_defender"]==standard["damage_defender"],"25% cap authorizes same historical combat and does not alter damage calculation")
	check(pressure.economy.resources["oil"]==normal.economy.resources["oil"] and pressure.owned_count()==normal.owned_count() and not standard.has("loss_cap"),"delegated engagement keeps original resource and victory behavior")

	ui.playtest_session=false
	check(ui.campaign.start("uk",0,["uk","de","ca"]),"Muse fixture opens the normal 1939 UK campaign")
	root.size = Vector2i(1920,959)
	ui._show_game()
	ui._refresh_campaign()
	ui._open_tab(1)
	var costs_ok := true
	for item in ui.tactical_cost_buttons:
		var button: Button = item["button"]
		var required: float = button.get_theme_font("font").get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x
		costs_ok = costs_ok and button.get_combined_minimum_size().x>=required and not button.tooltip_text.is_empty()
	check(costs_ok,"command labels keep an intrinsic width and tooltip at desktop size")
	var uk_port: int = ui.campaign.goal["home"]
	check(ui._select_value(ui.port_choice,uk_port),"normal development port is selectable")
	var demand: Dictionary = ui._spending_quote("commerce")
	var cash_start: int = ui.campaign.economy.gold
	var level_start: int = ui.campaign.ports[uk_port]["commerce"]
	ui._invest("commerce")
	check(is_instance_valid(ui.spending_confirmation) and ui.campaign.economy.gold==cash_start and ui.campaign.ports[uk_port]["commerce"]==level_start,"commercial development opens a quote and spends nothing before confirmation")
	if is_instance_valid(ui.spending_confirmation):
		ui.spending_confirmation.canceled.emit()
	check(ui.campaign.economy.gold==cash_start and ui.campaign.ports[uk_port]["commerce"]==level_start,"cancel preserves money and port level")
	ui._invest("commerce")
	if is_instance_valid(ui.spending_confirmation):
		ui.spending_confirmation.confirmed.emit()
	check(ui.campaign.economy.gold==cash_start-int(demand.get("cash",-99)) and ui.campaign.ports[uk_port]["commerce"]==level_start+1,"accepted commercial development matches the exact quote once")
	ui._open_tab(0)
	ui._select_value(ui.build_port,uk_port)
	ui._build_choices()
	if ui.build_ship.item_count>0:
		ui.build_ship.select(0)
		var hull_price: Dictionary = ui._spending_quote("build")
		var steel_start: int = ui.campaign.economy.resources["steel"]
		cash_start = ui.campaign.economy.gold
		var queue_start: int = ui.campaign.naval.construction.size()
		ui._fleet_command("build")
		check(is_instance_valid(ui.spending_confirmation) and ui.campaign.naval.construction.size()==queue_start and ui.campaign.economy.resources["steel"]==steel_start,"build review consumes neither material nor queue entry")
		if is_instance_valid(ui.spending_confirmation):
			ui.spending_confirmation.confirmed.emit()
		check(ui.campaign.economy.gold==cash_start-int(hull_price.get("cash",-99)) and ui.campaign.economy.resources["steel"]==steel_start-int(hull_price.get("steel",-99)) and ui.campaign.naval.construction.size()==queue_start+1,"accepted build charges quoted costs and queues exactly one hull")
	else:
		check(false,"test must exercise actual available build")
	var tactics = preload("res://scripts/naval/tactical_battle.gd").new()
	var game_fixture = preload("res://scripts/core/campaign_state.gd").new()
	game_fixture.start("us",3,["us","jp","uk"])
	game_fixture.naval.add_trial_detachments(game_fixture.side,game_fixture.year,game_fixture.ports)
	var self_fleet: Dictionary = game_fixture.naval.find_fleet(1)
	var other_fleet: Dictionary = game_fixture.naval.find_fleet(8)
	var one_attacker: Dictionary = self_fleet.duplicate(true)
	var one_defender: Dictionary = other_fleet.duplicate(true)
	one_attacker["ships"] = [self_fleet["ships"][0]]
	one_defender["ships"] = [other_fleet["ships"][0]]
	check(tactics.setup(one_attacker,one_defender,game_fixture.naval.ships,[Vector2i(10,0)]),"tactical battle uses real ships and a controlled navigation obstacle")
	tactics.units[one_attacker["ships"][0]]["cell"] = Vector2i(4,0)
	tactics.end_phase()
	tactics.ai_phase()
	check(tactics.recent_events.size()>0 and tactics.recent_events[0].get("cell")==Vector2i(11,1) and tactics.recent_events[0]["side"]=="jp","enemy takes a real detour even when the first step increases Manhattan distance")
	var shooter: String = self_fleet["ships"][0]
	var target: String = other_fleet["ships"][0]
	tactics.units[shooter]["cell"]=Vector2i(4,4)
	tactics.units[target]["cell"]=Vector2i(6,4)
	var before_hp: int = tactics.units[target]["hp"]
	check(tactics.fire(shooter,target) and tactics.units[target]["hp"]<before_hp and tactics.recent_events[-1].get("damage",0)==before_hp-tactics.units[target]["hp"],"legal shot records the real damage and remaining hull")

	tactics.end_phase()
	tactics.ai_phase()
	check(tactics.recent_events.any(func(e): return e["type"]=="fire" and e["side"]=="jp" and e["damage"]>0),"opposing force fires and records damage once in range")
	ui.campaign = game_fixture
	ui.campaign.tactical = tactics
	ui.campaign.battle_active = true
	ui._open_tab(3)
	ui.selected_unit = shooter
	ui._paint_battle()
	check(ui.battle_status.text.contains("행동력은 함대가 공유") and ui.battle_status.text.contains("적군") and ui.battle_status.text.contains("피해") and ui.battle_status.text.contains("내구도"),"actual tactical panel displays shared action rule, opponent feedback and hull points")

	# Check the public UI functions and the same guards the command uses.
	ui.campaign.battle_active = false
	game_fixture.diplomacy.change(game_fixture.side,other_fleet["side"],"war")
	var launch: int = int(self_fleet["port"])
	var target_port: int = -1
	for port: Dictionary in game_fixture.ports:
		var pid: int = int(port["id"])
		if pid != launch and not pid in game_fixture.ai.adjacent_ports(launch):
			target_port = pid
			break
	check(target_port >= 0,"fixture has distant port")
	var blocker_oil_before: int = game_fixture.economy.resources["oil"]
	other_fleet["port"] = target_port
	ui._apply_battle(self_fleet["id"],other_fleet["id"],"balanced")
	await process_frame
	check(ui.feedback_toast.visible and ui.feedback_text.text.contains("인접 항로") and not game_fixture.battle_active,"direct battle refusal names range in a visible toast")
	check(ui.feedback_toast.global_position.y>=0 and ui.feedback_toast.global_position.y+ui.feedback_toast.size.y<=root.size.y and ui.feedback_toast.mouse_filter==Control.MOUSE_FILTER_IGNORE,"toast fits the mobile viewport without intercepting touch")
	ui._apply_auto_battle(self_fleet["id"],other_fleet["id"])
	check(ui.feedback_text.text.contains("자동전투") and ui.feedback_text.text.contains("인접 항로") and game_fixture.economy.resources["oil"]==blocker_oil_before,"direct and automatic refusals share a read-only rule")
	ui._apply_government("treaty",other_fleet["side"],"")
	check(ui.feedback_text.text.contains("통상협정") and ui.feedback_text.text.contains("평화·휴전·동맹"),"wartime treaty says why it is blocked")
	var route_count: int = game_fixture.trade.routes.size()
	var trade_reason: String = game_fixture.trade.route_blocker(game_fixture.side,other_fleet["side"],"steel",1,"buy",launch,target_port,game_fixture.ports,game_fixture.diplomacy)
	check(trade_reason=="trade_relation" and not game_fixture.trade.add_route(game_fixture.side,other_fleet["side"],"steel",1,"buy",launch,target_port,game_fixture.ports,game_fixture.diplomacy) and game_fixture.trade.routes.size()==route_count,"wartime trade explains the real restriction without creating a route")
	var adjacent: Array = game_fixture.ai.adjacent_ports(launch)
	var own_neighbor: int = int(adjacent[0])
	game_fixture.ports[own_neighbor]["owner"] = game_fixture.side
	self_fleet["used"] = game_fixture.turn
	var move_reason: String = game_fixture.naval.move_blocker(self_fleet["id"],own_neighbor,game_fixture.side,game_fixture.turn,game_fixture.ports,game_fixture.diplomacy,game_fixture.economy)
	check(move_reason=="used" and not game_fixture.naval.move(self_fleet["id"],own_neighbor,game_fixture.side,game_fixture.turn,game_fixture.ports,game_fixture.diplomacy,game_fixture.economy) and game_fixture.economy.resources["oil"]==blocker_oil_before,"repeat movement names the consumed action and cannot spend fuel")
	self_fleet["used"] = -1
	self_fleet["supply"] = 100
	game_fixture.naval.ships[shooter]["fatigue"] = 99
	var predicted: Dictionary = game_fixture.naval.movement_readiness(self_fleet)
	var review: String = ui._review_consequence("operations",{"fleet":self_fleet["id"],"supply":100})
	var moved: bool = game_fixture.naval.move(self_fleet["id"],own_neighbor,game_fixture.side,game_fixture.turn,game_fixture.ports,game_fixture.diplomacy,game_fixture.economy)
	var crew: Dictionary = game_fixture.naval.crew_summary(self_fleet)
	check(moved and review.contains("보급 100% → 90%") and self_fleet["supply"]==predicted["supply"],"actual move spends ten percentage points shown in the council review")
	check(crew["morale"]==predicted["morale"] and crew["fatigue"]==predicted["fatigue_after"] and review.contains("사기 %d 유지" % crew["morale"]),"shared preview matches actual morale and per-ship capped fatigue")
	var parts_before: int = game_fixture.economy.resources["parts"]
	check(game_fixture.naval.resupply(self_fleet["id"],game_fixture.side,game_fixture.ports,game_fixture.economy) and self_fleet["used"]==game_fixture.turn and game_fixture.economy.resources["parts"]==parts_before-2,"supply remains available after movement and does not change the action stamp")
	check(game_fixture.naval.resupply_blocker(self_fleet["id"],game_fixture.side,game_fixture.ports,game_fixture.economy)=="supply_full","full supply has its own reason")
	check(ui._review_consequence("shipyard",{"action":"repair","cost":10,"hp":50,"after":70}).contains("-200톤"),"repair displays subtraction with a supported glyph")
	ui.feedback_timer.timeout.emit()
	check(not ui.feedback_toast.visible,"notice goes away and leaves the underlying control usable")
	# Let the deferred focus callbacks settle before releasing the test scene.
	for frame in range(4):
		await process_frame
	ui.free()
	await process_frame
	var revisit = Scene.instantiate()
	root.add_child(revisit)
	await process_frame
	revisit.playtest_session = true
	check(revisit.campaign.start("us",2,["us","jp","uk"]),"deferred-review fixture uses an actual campaign")
	revisit.game_panel.show()
	revisit.active_game_page = -1
	revisit.advisor_detail_turn = revisit.campaign.turn
	revisit.advisor_details_open = true
	revisit.advisor_dialog.show()
	var fleet_plan: Dictionary = revisit._first_move_offer()
	check(not fleet_plan.is_empty(),"fixture has a legal move to defer")
	if not fleet_plan.is_empty():
		revisit._open_advisor_role("operations",fleet_plan)
		revisit.advisor_scene_step = 2
		revisit._refresh_first_turn()
		check(revisit.advisor_back_button.text=="목록으로" and labels(revisit.advisor_details).contains("다음 회의에 등록"),"leaving and scheduling are distinct buttons")
		var cp_before: int = revisit.strategy_trial.remaining()
		var review_oil: int = revisit.campaign.economy.resources["oil"]
		var port_before: int = revisit.campaign.naval.find_fleet(fleet_plan["fleet"])["port"]
		revisit._defer_current_movement()
		check(revisit._review_deferred_move().is_empty() and revisit.council_choices.deferred_move.get("due")==2 and revisit.campaign.economy.resources["oil"]==review_oil and revisit.strategy_trial.remaining()==cp_before and revisit.campaign.naval.find_fleet(fleet_plan["fleet"])["port"]==port_before,"deferral books only a review and no cost or movement")
		check(revisit.advisor_details.find_child("ScheduledCouncilMove",true,false)!=null,"current turn shows a pending review")
		check(not revisit.council_choices.defer_move(1,revisit.campaign.side,fleet_plan,review_oil),"one pending review cannot be silently replaced")
		revisit.campaign.turn = 2
		revisit.council_choices.roll(2)
		revisit._refresh_first_turn()
		revisit.advisor_details_open = true
		revisit.advisor_dialog.show()
		revisit.campaign.economy.resources["oil"] = 0
		check(revisit._review_deferred_move().has("reason"),"an order that lost its fuel is not reissued")
		revisit._open_deferred_move(fleet_plan)
		check(revisit.advisor_terms.is_empty(),"stale conditions cannot reopen or execute an old order")
		revisit.campaign.economy.resources["oil"] = review_oil+1
		var refreshed: Dictionary = revisit._review_deferred_move()
		check(refreshed.has("plan"),"available fuel permits a new review of the same movement")
		if refreshed.has("plan"):
			revisit._open_deferred_move(refreshed["plan"])
			check(revisit.advisor_terms.get("turn")==2 and revisit.advisor_scene_step==0 and revisit.council_choices.deferred_move.is_empty() and revisit.campaign.economy.resources["oil"]==review_oil+1,"next meeting uses fresh terms and awaits an explicit decision")
	revisit.free()
	var battle_view = Scene.instantiate()
	root.add_child(battle_view)
	await process_frame
	battle_view.playtest_session = true
	check(battle_view.campaign.start("us",2,["us","jp","uk"]),"direct battle results fixture starts")
	var g = battle_view.campaign
	var friend: Dictionary = g.naval.fleets.filter(func(f): return f["side"]=="us")[0]
	var foe: Dictionary = g.naval.fleets.filter(func(f): return f["side"]=="jp")[0]
	foe["port"] = friend["port"]
	g.diplomacy.change("us","jp","war")
	battle_view._show_game()
	battle_view._refresh_campaign()
	battle_view._open_tab(3)
	var before_ports: int = g.owned_count()
	var initial_oil: int = g.economy.resources["oil"]
	battle_view._apply_battle(int(friend["id"]),int(foe["id"]),"balanced")
	check(g.battle_active and battle_view.battle_status.text.contains("대각선 한 칸은 거리 2"),"distance description displays on the real tactical screen")
	var own_unit: String = friend["ships"][0]
	var other_unit: String = foe["ships"][0]
	var distance_limit: int = g.tactical.reach(own_unit)
	g.tactical.units[own_unit]["cell"] = Vector2i(0,0)
	g.tactical.units[other_unit]["cell"] = Vector2i(distance_limit,1)
	check(not g.tactical.can_fire(own_unit,other_unit) and battle_view._tactical_fire_hint(own_unit,other_unit).contains("거리 %d칸, 사거리 %d칸" % [distance_limit+1,distance_limit]),"failure displays exact checked distance and maximum reach")
	g.tactical.units[other_unit]["cell"] = Vector2i(distance_limit-1,1)
	check(g.tactical.can_fire(own_unit,other_unit),"a target exactly at Manhattan reach can be fired on")
	g.tactical.units[own_unit]["hp"] = 0
	battle_view.selected_unit = own_unit
	battle_view._paint_battle()
	check(battle_view.selected_unit.is_empty() and battle_view.battle_status.text.contains("다른 아군 함정"),"lost selection is cleared and explained")
	battle_view._complete_tactical_battle(true)
	check(not g.battle_active and battle_view.battle_result.is_visible_in_tree() and battle_view.battle_result.text.contains("결과 · 후퇴") and battle_view.battle_result.text.contains("전투 불능 1척"),"withdrawal shows actual ships disabled and battle status")
	check(g.economy.resources["oil"]==initial_oil-2 and g.owned_count()==before_ports,"ending battle neither spends extra fuel nor occupies ports")
	friend["used"] = 0
	battle_view._apply_battle(int(friend["id"]),int(foe["id"]),"balanced")
	if g.battle_active:
		for unit: Dictionary in g.tactical.units.values():
			if unit["side"]!=g.side:
				unit["hp"] = 0
		battle_view._paint_battle()
	check(not g.battle_active and battle_view.battle_result.text.contains("결과 · 승리") and g.combat.reports.back()["winner"]==g.side,"confirmed tactical winner generates visible victory and keeps the existing operation record")
	battle_view.free()
	var compact = Scene.instantiate()
	root.add_child(compact)
	await process_frame
	check(compact.campaign.start("us",3,["us","jp","uk"]),"normal compact agenda fixture starts")
	compact.playtest_session = false
	compact.advisor_detail_turn = compact.campaign.turn
	compact.advisor_category = "priority"
	compact.advisor_details_open = true
	compact.council_victory_expanded = false
	compact.advisor_dialog.show()
	compact._render_victory_progress()
	var compact_button := compact.advisor_details.find_child("CouncilVictoryCompactAgenda",true,false) as Button
	check(compact_button!=null and compact_button.custom_minimum_size.y>=44,"closed victory card includes direct 44px agenda")
	check(compact._compact_victory_agenda("본토 상업")["kind"]=="home" and compact._compact_victory_agenda("비교전 상태")["kind"]=="foreign" and compact._compact_victory_agenda("경과 턴").is_empty(),"fast links point to the actual council groups and omit passive turn progression")
	if compact_button!=null:
		var prior: Array = [compact.campaign.turn,compact.campaign.economy.gold,compact.campaign.owned_count(),compact.campaign.economy.resources["oil"]]
		compact_button.pressed.emit()
		check(compact.advisor_category!="priority","compact shortcut actually opens a related agenda")
		check(prior==[compact.campaign.turn,compact.campaign.economy.gold,compact.campaign.owned_count(),compact.campaign.economy.resources["oil"]],"opening an agenda cannot execute or spend")
	compact.free()
	print("COUNCIL_EXPERT_UI_CHECKS ",total," failures ",fails)
	quit(1 if fails else 0)
