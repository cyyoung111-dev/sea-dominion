extends SceneTree

const Campaign = preload("res://scripts/core/campaign_state.gd")
const Historic = preload("res://scripts/core/historic_opening.gd")
const Budget = preload("res://scripts/core/council_budget.gd")
const Scene = preload("res://scenes/main.tscn")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(note)

func _run() -> void:
	var peers := ["uk","de","jp","us","fi","su"]
	for side: String in ["uk","jp","fi","us","de"]:
		var game = Campaign.new()
		check(game.start(side,0,peers),"campaign starts: "+side)
		var old_recipe = preload("res://scripts/economy/economy_state.gd").new()
		old_recipe.nation = side
		old_recipe.settle(game.ports,side,game.naval.lengths(side))
		var forecast: Dictionary = Budget.forecast(game)
		var original: int = game.economy.gold
		check(game.advance(),"first month settles: "+side)
		var actual: int = game.economy.gold-original
		check(forecast["cash_delta"]==actual and forecast["income"]==game.economy.last_income,"live settlement matches forecast: "+side)
		check(game.economy.last_income==roundi(old_recipe.last_income*0.25) and game.economy.last_upkeep==old_recipe.last_upkeep,"command allocation, not fleet cost, adjusted: "+side)
		print("MONTH ",side," old=",old_recipe.last_income-old_recipe.last_upkeep," current=",actual)
	root.size = Vector2i(430,740)
	var ui = Scene.instantiate()
	root.add_child(ui)
	await process_frame
	ui.campaign.start("uk",0,peers)
	ui._refresh_campaign()
	var found := false
	for port in range(ui.build_port.item_count):
		ui.build_port.select(port)
		ui._build_choices()
		for i in range(ui.build_ship.item_count):
			if ui.build_ship.get_item_metadata(i)!="ukSheffield":
				continue
			ui.build_ship.select(i)
			var quote: Dictionary = ui._spending_quote("build")
			var label: String = ui.build_ship.get_item_text(i)
			var port_id: int = ui.build_port.get_item_metadata(port)
			var funds: int = ui.campaign.economy.gold
			var steel: int = ui.campaign.economy.resources["steel"]
			check(label.begins_with("70백만") and label.contains("HMS Sheffield"),"selected hull and price share a row")
			check(quote.get("cash")==70 and quote.get("steel")==15,"confirmation quote derived from the selected hull")
			check(ui.campaign.naval.order_ship("ukSheffield","uk",port_id,1939,1,ui.campaign.ports,ui.campaign.economy),"exact hull ordered")
			check(funds-ui.campaign.economy.gold==quote.get("cash") and steel-ui.campaign.economy.resources["steel"]==quote.get("steel"),"actual charge equals quote")
			found = true
			break
		if found:
			break
	check(found,"Sheffield is present in at least one eligible shipyard")
	var summary: String = ui._settlement_cash_summary({"before":{"gold":80},"after":{"gold":241},"income":210,"upkeep":9})
	check(summary.contains("교역 등 -40") and summary.contains("자금 +161백만"),"monthly cash breakdown balances")
	_test_trade_and_campaign_resume(ui)
	await _test_mobile_battle_and_council(ui)
	await _test_regular_opening_and_settlement(ui)
	await _test_regular_council_dispatch(ui)
	await _test_finance_reserve_comparison(ui)
	await _test_direct_treaty_and_settled_reserve(ui)
	_test_commerce_payback(ui)
	await _test_mobile_resources(ui)
	await _test_regular_personnel(ui)
	await _test_civil_and_supply(ui)
	await _test_civil_access_and_canals(ui)
	await _test_glyphs_and_safe_dropdowns(ui)
	await _test_meeting_scene_art(ui)
	await _civic_parity(ui)
	print("MONTHLY_COMMAND_BUDGET_CHECKS ",checks," failures ",failures)
	quit(1 if failures else 0)

func _test_trade_and_campaign_resume(ui) -> void:
	var peers := ["jp","us","au","nz","uk","cn"]
	ui.saver.save_path = "user://trade_resume_%d.json" % Time.get_ticks_usec()
	for side: String in ["us","jp"]:
		var game = Campaign.new()
		game.ai.difficulty = "normal"
		check(game.start(side,2,peers),"1941 December opening: "+side)
		ui.campaign = game
		ui._show_game()
		ui._refresh_campaign()
		if side == "us":
			check(ui._select_value(ui.trade_partner,"au"),"choose Australia")
			ui._trade_ports()
			check(ui._select_value(ui.trade_origin,6) and ui._select_value(ui.trade_destination,59),"select Pearl Harbor and Sydney")
			ui._refresh_economy()
			check(ui._selected(ui.trade_origin) == 6 and ui._selected(ui.trade_destination) == 59,"both port choices survive refresh")
			var initial_cash: int = game.economy.gold
			for invalid: String in ["250","0","-100","100.5","1000000","abc",""]:
				ui.trade_quantity.text = invalid
				ui._trade_add()
				check(game.trade.routes.is_empty() and not is_instance_valid(ui.trade_confirmation),"Invalid quantity never rounded or committed: "+invalid)
			ui.trade_quantity.text = "200"
			ui._trade_add()
			check(game.trade.routes.is_empty() and is_instance_valid(ui.trade_confirmation) and ui.trade_confirmation.dialog_text.contains("200"),"Physical tonnes quoted before mutation")
			ui.trade_confirmation.canceled.emit()
			check(game.trade.routes.is_empty() and game.economy.gold==initial_cash,"Cancel preserves funds and contracts")
			ui.trade_quantity.text = "100"
			ui._trade_add()
			var stale = ui.trade_confirmation
			ui.trade_quantity.text = "300"
			stale.confirmed.emit()
			check(game.trade.routes.is_empty(),"Changed input cannot confirm stale terms")
			ui.trade_quantity.text = "100"
			ui._trade_add()
			var confirm = ui.trade_confirmation
			confirm.confirmed.emit()
			confirm.confirmed.emit()
			check(game.trade.routes.size()==1 and game.economy.gold==initial_cash,"One registration, no immediate cash charge")

			var route: Dictionary = game.trade.routes[0] if game.trade.routes.size() == 1 else {}
			check(route.get("quantity") == 1 and route.get("origin") == 6 and route.get("destination") == 59,"unsubmitted 100 t input and selected route are saved exactly")
			check(ui._selected(ui.trade_origin) == 6 and ui._selected(ui.trade_destination) == 59,"both choices survive order execution refresh")
			check(ui._select_value(ui.trade_partner,"nz"),"choose another partner")
			ui._trade_ports()
			var next = ui._selected(ui.trade_destination,-1)
			check(next != 59 and (next == -1 or game.ports[int(next)]["owner"] == "nz"),"switching partners cannot retain the previous country's destination")
		check(game.advance() and game.current_date() == [1942,1],"turn two rolls to January: "+side)
		check(ui.saver.save(game),"write local fixture: "+side)
		var restored = Campaign.new()
		check(ui.saver.load_campaign(restored) and restored.current_date() == game.current_date() and restored.economy.gold == game.economy.gold,"restore turn, cash and route: "+side)
		var saved_routes: Array = restored.trade.routes
		check(saved_routes.size() == game.trade.routes.size(),"route count survives restore: "+side)
		for i in range(mini(saved_routes.size(),game.trade.routes.size())):
			var route: Dictionary = saved_routes[i]
			var original: Dictionary = game.trade.routes[i]
			check(int(route["quantity"]) == int(original["quantity"]) and int(route["origin"]) == int(original["origin"]) and int(route["destination"]) == int(original["destination"]) and route["partner"] == original["partner"],"route terms survive JSON numeric conversion")
		ui._home()
		check(ui.home_note.text.contains("1942년 1월 · 2턴"),"title uses playable date, not starting year: "+side)
	for suffix in ["",".bak",".tmp"]:
		var path: String = ui.saver.save_path+suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _text_under(node: Node) -> String:
	var result: String = node.text+"\n" if node is Label else ""
	for child in node.get_children():
		result += _text_under(child)
	return result

func _test_mobile_battle_and_council(ui) -> void:
	root.size = Vector2i(360,740)
	var peers := ["jp","us","au","nz","uk","cn"]
	var game = Campaign.new()
	check(game.start("jp",2,peers),"regular Japan fixture")
	game.ai.difficulty = "normal"
	ui.campaign = game
	ui.saver.save_path = "user://board_council_%d.json" % Time.get_ticks_usec()
	ui._show_game()
	ui._refresh_campaign()
	await process_frame
	ui._toggle_advisors()
	ui._choose_advisor_category("foreign")
	ui._open_advisor_role("intelligence")
	var cash: int = game.economy.gold
	var prior_intel: int = game.government.intelligence.size()
	ui._proceed_advice_scene()
	var text := _text_under(ui.advisor_details)
	check(ui.advisor_scene_step == 2 and text.contains("지금 실행하면") and text.contains("보류하면") and text.contains("월말 예상 · 보류 → 집행") and text.contains("25백만") and text.contains("함대 수") and text.contains("이번 턴 정보작전 기회"),"regular recon has factual decision stakes")
	check(game.economy.gold == cash and game.government.intelligence.size() == prior_intel,"preview reveals no opponent count and consumes neither cash nor the operation")
	ui._proceed_advice_scene()
	check(game.economy.gold == cash-25 and game.government.intelligence.size() == prior_intel+1 and game.government.intelligence[-1].has("fleet_count"),"confirmed game order alone creates the record")
	ui._close_council()
	var allies: Array = game.naval.fleets.filter(func(f): return f["side"]=="jp")
	var enemies: Array = game.naval.fleets.filter(func(f): return f["side"]=="us")
	var a: Dictionary = allies[0]
	var b: Dictionary = enemies[0]
	b["port"] = a["port"]
	check(game.tactical.setup(a,b,game.naval.ships),"mobile board uses actual campaign units")
	game.battle_active = true
	ui._open_tab(3)
	ui.battle_panel.show()
	ui._paint_battle()
	await process_frame
	await process_frame
	var buttons: Array = ui.battle_grid.get_children()
	var meters := 0
	for button in buttons:
		var bar = button.get_node_or_null("HullMeter")
		if bar != null and bar.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			meters += 1
	check(buttons.size()==144 and meters==game.tactical.units.size(),"all fielded units have a visible non-click-blocking meter")
	var board: Rect2 = ui.battle_grid.get_global_rect()
	check(board.position.x >= 0 and board.end.x <= ui.get_viewport_rect().size.x and board.size.y <= ui.battle_board_scroll.size.y,"full mobile grid fits horizontally without inner vertical scrolling")
	var ship: String = a["ships"][0]
	var origin: Vector2i = game.tactical.units[ship]["cell"]
	var dst := origin+Vector2i(1,0)
	buttons[origin.y*12+origin.x].pressed.emit()
	var option = ui.battle_grid.get_child(dst.y*12+dst.x)
	check(option.text=="+","selection highlights a legal adjacent tile")
	option.pressed.emit()
	check(game.tactical.units[ship]["cell"]==dst and game.tactical.points==2,"actual tile button moves and consumes one existing action point")
	for format in [Vector2i(320,640),Vector2i(430,820),Vector2i(960,540)]:
		root.size = format
		await process_frame
		await process_frame
		board = ui.battle_grid.get_global_rect()
		check(board.position.x>=0 and board.end.x<=ui.get_viewport_rect().size.x and board.size.y<=ui.battle_board_scroll.size.y,"grid fits resized viewport "+str(format))
	check(game.tactical.points==2 and game.tactical.units[ship]["cell"]==dst,"resize preserves selection and game state")
	game.battle_active = false
	ui.battle_panel.hide()
	var a_before: int = ui._battle_fleet_totals(a["id"])["hp"]
	var b_before: int = ui._battle_fleet_totals(b["id"])["hp"]
	var oil: int = game.economy.resources["oil"]
	ui._apply_auto_battle(a["id"],b["id"])
	var actual_a: int = a_before-ui._battle_fleet_totals(a["id"])["hp"]
	var actual_b: int = b_before-ui._battle_fleet_totals(b["id"])["hp"]
	check(ui.battle_result.visible and actual_a>0 and actual_b>0 and ui.battle_result.text.contains("피해: 아군 %d · 상대 %d" % [actual_a,actual_b]),"immediate report matches inflicted hull damage, not nominal per-ship damage")
	check(game.economy.resources["oil"]==oil-2 and game.combat.reports.size()==1,"result does not add another order or consume extra fuel")
	var reserve_game = Campaign.new()
	check(reserve_game.start("jp",2,peers),"delegation fixture")
	ui.campaign = reserve_game
	var own: Array = reserve_game.naval.fleets.filter(func(f): return f["side"]=="jp")
	var foe: Array = reserve_game.naval.fleets.filter(func(f): return f["side"]=="us")
	foe[0]["port"]=own[0]["port"]
	for key in own[0]["ships"]:
		reserve_game.naval.ships[key]["hp"]=1
	ui.playtest_session=true
	ui._apply_auto_battle(own[0]["id"],foe[0]["id"],10)
	check(ui.battle_result.visible and ui.battle_result.text.contains("교전 없이 철수") and not ui.battle_result.text.contains("전투 가능 함정"),"delegated withdrawal does not reveal opponent remaining strength")
	ui.playtest_session=false
	for suffix in ["",".bak",".tmp"]:
		var path: String = ui.saver.save_path+suffix
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _contains_label(node: Node, fragment: String) -> bool:
	if node is Label and node.text.contains(fragment):
		return true
	for child in node.get_children():
		if _contains_label(child,fragment):
			return true
	return false

func _test_regular_opening_and_settlement(ui) -> void:
	ui.playtest_session = false
	ui.history_choice.set_pressed_no_signal(false)
	ui._home()
	for row in [["jp",2,"pacific",320,42],["us",2,"pacific",390,82],["uk",2,"atlantic",335,60],["us",3,"pacific",440,104],["jp",3,"pacific",300,56]]:
		ui._show_setup()
		ui._date_card(row[1])
		ui._theater_card(row[2])
		ui._country_card(row[0])
		ui._open_setup_section("brief")
		var plain = Campaign.new()
		plain.ai.difficulty = str(ui._selected(ui.start_difficulty,"normal"))
		var active: Array = ui._active_participants()
		check(plain.start(row[0],row[1],active,str(ui._selected(ui.start_goal,"national"))),"control starts for "+str(row))
		var preview := "시작 자금 %d백만" % row[3]
		check(_contains_label(ui.brief_body,preview) and _contains_label(ui.brief_body,"석유 "+ui._tonnes(row[4])),"briefing matches stock for "+str(row))
		ui._start_campaign()
		if is_instance_valid(ui.start_save_review):ui.start_save_review.confirmed.emit()
		check(ui.campaign.economy.gold==row[3] and ui.campaign.economy.resources["oil"]==row[4],"historical starting values for "+str(row))
		# The regular mode now opts into the already authored historical opening
		# port and station adjustments, rather than leaving the unconfigured base.
		# Independent legacy configure remains the reference for those authored cases.
		Historic.configure(plain)
		check(ui.campaign.ports==plain.ports and ui.campaign.naval.fleets==plain.naval.fleets and ui.campaign.naval.ships==plain.naval.ships,"normal ports and fleets match authored opening for "+str(row))
		check(ui.campaign.economy.resources==plain.economy.resources,"stock matches the existing historical profile for "+str(row))
		check(not ui.settlement_panel.visible,"no old settlement shown on a new campaign")
		var predicted: Dictionary = Budget.forecast(ui.campaign)
		ui._advance_turn()
		var record: Dictionary = ui.campaign.chronicle.back()
		check(ui.settlement_panel.visible and ui.settlement_cash.text.contains("월말 정산"),"settlement is rendered for "+str(row))
		check(ui.settlement_cash.text.contains("%d년 %02d월" % [Campaign.YEARS[row[1]],12 if row[1]==2 else 8]),"settlement names the elapsed month")
		check(record["income"]==predicted["income"] and record["upkeep"]==predicted["upkeep"],"settlement cash formula unchanged")
		for pair in [["steel","철강"],["food","식량"],["oil","석유"],["parts","부품"]]:
			check(ui.settlement_goods.text.contains(pair[1]+" "+ui._tonnes(record["after"][pair[0]]-record["before"][pair[0]],true)),"visible resource delta matches the ledger: "+pair[0])
		check(Historic.apply_resources(ui.campaign).is_empty(),"opening preset cannot rerun after turn one")
		ui._home()
	var old = Campaign.new()
	check(old.start("jp",2,["jp","us","uk"]),"old baseline campaign starts")
	old.economy.gold = 317
	ui.saver.save_path = "user://historic_opening_legacy_%d.json" % Time.get_ticks_usec()
	check(ui.saver.save(old),"old fixture saves")
	ui._load_campaign()
	check(ui.campaign.economy.gold==317 and ui.campaign.economy.resources["oil"]==45 and ui.campaign.victory.targets==old.victory.targets,"pre-existing first turn save is not rebalanced")
	ui._show_setup()
	ui._date_card(2)
	ui._theater_card("pacific")
	ui._country_card("jp")
	ui._open_setup_section("brief")
	ui.history_choice.button_pressed = true
	check(_contains_label(ui.brief_body,"대체역사 모드 · 기본 시작 자원") and _contains_label(ui.brief_body,"석유 4,500톤"),"alternate-history briefing updates on toggle")
	ui._start_campaign()
	if is_instance_valid(ui.start_save_review):ui.start_save_review.confirmed.emit()
	check(ui.campaign.economy.gold==340 and ui.campaign.economy.resources["oil"]==45,"alternate history keeps baseline")
	ui._show_setup()
	ui.history_choice.set_pressed_no_signal(false)
	ui._date_card(0)
	ui._theater_card("atlantic")
	ui._country_card("uk")
	ui._start_campaign()
	if is_instance_valid(ui.start_save_review):ui.start_save_review.confirmed.emit()
	check(ui.campaign.economy.gold==270 and ui.campaign.economy.resources["oil"]==45,"unsupported opening keeps baseline")
	for width in [320,360,430]:
		root.size = Vector2i(width,720)
		ui._advance_turn()
		await process_frame
		await process_frame
		check(ui.settlement_panel.visible and ui.settlement_cash.get_global_rect().end.x <= ui.get_viewport_rect().size.x and ui.settlement_goods.get_global_rect().end.x <= ui.get_viewport_rect().size.x,"settlement stays within mobile width %d" % width)

func _test_regular_council_dispatch(ui) -> void:
	ui.playtest_session = false
	var game = Campaign.new()
	check(game.start("uk",0,["uk","de","fr"]),"dispatch campaign starts")
	ui.campaign = game
	ui.saver.save_path = "user://council_dispatch_%d.json" % Time.get_ticks_usec()
	ui._show_game()
	ui._refresh_campaign()
	await process_frame
	ui._toggle_advisors()
	ui._choose_advisor_category("home")
	ui._open_advisor_role("administration")
	var p: Dictionary = ui.advisor_terms.get("proposal",{})
	check(not p.is_empty(),"regular commerce proposal is actionable")
	if p.is_empty():
		return
	var port: int = p["port"]
	var before: int = game.ports[port]["commerce"]
	var initial: int = game.economy.gold
	ui.advisor_scene_step = 2
	ui._reconsider_advice()
	check(game.council_dispatches.is_empty() and game.economy.gold==initial,"unexecuted proposal is not saved")
	ui._open_advisor_role("administration")
	ui.advisor_scene_step = 2
	ui.advisor_terms["gold"] = initial+1
	check(not ui._execute_advice() and game.council_dispatches.is_empty(),"stale proposal does not create a dispatch")
	ui._open_advisor_role("administration")
	ui.advisor_scene_step = 2
	check(ui._execute_advice(),"regular commerce order executes")
	check(game.council_dispatches.size()==1 and game.council_dispatches[0]["delta"]=={"gold":-int(p["cost"])},"records only actual charged resources")
	check(game.ports[port]["commerce"]==before+1 and game.council_dispatches[0]["result"]=="상업 %d → %d단계" % [before,before+1],"reports observed development, not preview")
	check(game.last_council_dispatches().is_empty(),"same turn is not labeled last month")
	ui._close_council()
	ui._advance_turn()
	check(game.last_council_dispatches().size()==1 and game.chronicle.size()==1,"previous dispatch and monthly settlement stay independent")
	var gold: int = game.economy.gold
	var record: Dictionary = game.last_council_dispatches()[0].duplicate(true)
	check(ui.saver.save(game),"dispatch slot saved")
	ui._load_campaign()
	check(ui.campaign.last_council_dispatches()==[record] and ui.campaign.economy.gold==gold,"local save restore preserves report and actual balance")
	var snapshot: Dictionary = ui.saver.snapshot(ui.campaign)
	var cloud_roundtrip = Campaign.new()
	check(ui.saver.restore(cloud_roundtrip,JSON.parse_string(JSON.stringify(snapshot))) and cloud_roundtrip.last_council_dispatches()==[record],"shared JSON serializer roundtrip, no live cloud access")
	var invalid: Dictionary = snapshot.duplicate(true)
	invalid["council_dispatches"] = [{"turn":99999,"title":"invalid","result":"invalid","delta":{}},null]
	var old = Campaign.new()
	check(ui.saver.restore(old,invalid) and old.council_dispatches.is_empty() and old.economy.gold==gold,"invalid optional reports never block the campaign")
	snapshot.erase("council_dispatches")
	check(ui.saver.restore(old,snapshot) and old.council_dispatches.is_empty() and old.economy.gold==gold,"older save has no required report field")
	for width in [320,360,430]:
		root.size = Vector2i(width,740)
		await process_frame
		ui._toggle_advisors()
		await process_frame
		await process_frame
		var txt := _text_under(ui.advisor_details)
		check(txt.contains("1939년 09월 · 지난 회의 집행 보고") and txt.contains(record["result"]) and txt.contains("월말 세입·유지비·교역 정산은 별도"),"council opens with saved report at %dpx" % width)
		check(ui.advisor_scroll.get_global_rect().end.x<=ui.get_viewport_rect().size.x and ui.advisor_scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED,"council report stays inside mobile scroll at %dpx" % width)
		ui._close_council()
	var restored = ui.campaign
	check(restored.advance() and restored.last_council_dispatches().is_empty() and restored.council_dispatches==[record],"older dispatch remains separate from last month")
	check(restored.previous_office_dispatch("administration")==record and restored.previous_office_dispatch("finance").is_empty(),"office remembers only its actual orders")
	var original_month: Dictionary = restored.council_dispatch_settlement(int(record["turn"]))
	check(original_month.get("turn")==2 and original_month!=restored.last_settlement_record(),"historical review uses exact order month rather than newest settlement")
	var history_copy = Campaign.new()
	check(ui.saver.restore(history_copy,JSON.parse_string(JSON.stringify(ui.saver.snapshot(restored)))) and history_copy.council_dispatches==[record] and history_copy.council_dispatch_settlement(1)==original_month,"older dispatch and matched settlement survive reload")
	ui._refresh_campaign()
	ui._toggle_advisors()
	await process_frame
	await process_frame
	var history: Button = ui.advisor_details.find_child("CouncilOlderHistoryToggle",true,false)
	var jump: Button = ui.advisor_dialog.find_child("CouncilJumpResults",true,false)
	var unchanged: Dictionary = ui.saver.snapshot(restored)
	check(history!=null and jump!=null and not ui.advisor_scroll.is_ancestor_of(jump),"older reports and fixed quick results navigation are available")
	if jump!=null:
		jump.pressed.emit()
		await process_frame
		check(ui.advisor_scroll.scroll_vertical>0,"quick result button navigates within the meeting")
	if history!=null:
		history.pressed.emit()
		await process_frame
		check(ui.advisor_details.find_child("CouncilOlderHistory",true,false)!=null,"older report expands")
	check(ui.saver.snapshot(restored)==unchanged,"navigation and history are read-only")
	ui._open_advisor_role("administration")
	await process_frame
	var memory: Control = ui.advisor_details.find_child("CouncilOfficeMemory",true,false)
	check(memory!=null and _text_under(memory).contains(record["result"]),"next office proposal recalls actual prior decision")
	check(ui.saver.snapshot(restored)==unchanged,"office dialogue does not execute another decision")
	ui._close_council()
	check(restored.advance() and restored.council_dispatches==[record],"third settled month is retained")
	check(restored.advance() and restored.council_dispatches.is_empty(),"older dispatch expires at bounded history horizon")

func _test_finance_reserve_comparison(ui) -> void:
	ui.playtest_session = false
	var game = Campaign.new()
	check(game.start("us",3,["us","jp","au","uk"]),"finance comparison campaign starts")
	Historic.configure_regular(game,true)
	game.strategic_balance_enabled=true
	ui.campaign = game
	ui.saver.save_path = "user://finance_comparison_%d.json" % Time.get_ticks_usec()
	ui._show_game()
	ui._refresh_campaign()
	var original: Dictionary = ui.saver.snapshot(game)
	var proposal: Dictionary = ui._finance_offer()
	var held: Dictionary = Budget.forecast(game)
	var adopted: Dictionary = Budget.alternatives(game,"finance",proposal)
	var buffer: Dictionary = Budget.reserve_comparison(held,adopted)
	check(not proposal.is_empty() and held["cash_due"]==adopted["cash_due"] and held["reserve"]!=adopted["reserve"],"reserve-only policy: unchanged cash but different reserve")
	for width: int in [1280,390]:
		root.size=Vector2i(width,740)
		ui._toggle_advisors()
		ui._choose_advisor_category("home")
		ui._open_advisor_role("finance",proposal,true)
		if ui.advisor_scene_step<2:
			ui._proceed_advice_scene()
		if ui.advisor_scene_step<2:
			ui._proceed_advice_scene()
		await process_frame
		var target: Label = ui.advisor_details.find_child("CouncilDecisionReserveTarget",true,false)
		var margin: Label = ui.advisor_details.find_child("CouncilDecisionReserveComparison",true,false)
		var components: Label = ui.advisor_details.find_child("CouncilDecisionReserveComponents",true,false)
		var floor: Label = ui.advisor_details.find_child("CouncilDecisionReserveFloor",true,false)
		check(components!=null and components.text.contains("설정 예비금 %d → %d" % [held["reserve_terms"]["configured"],adopted["reserve_terms"]["configured"]]),"Configured reserve separated "+str(width))
		check(floor!=null and floor.text.contains("실제 교역 하한 %d → %d" % [held["reserve_terms"]["trade_floor"],adopted["reserve_terms"]["trade_floor"]]),"Trade floor separated "+str(width))

		check(target!=null and target.text=="월말 참모 권고 예비 기준 %d → %d백만" % [held["reserve"],adopted["reserve"]],"decision reserve target matches forecast at %dpx" % width)
		check(margin!=null and margin.text.contains("%d백만 → %d백만" % [buffer["held_buffer"],buffer["adopted_buffer"]]) and margin.text.contains("차이 %+d백만" % (int(buffer["adopted_buffer"])-int(buffer["held_buffer"]))),"decision buffer delta matches forecast at %dpx" % width)
		if margin!=null:
			ui.advisor_scroll.ensure_control_visible(margin)
			await process_frame
			check(margin.get_global_rect().intersects(ui.advisor_scroll.get_global_rect()) and margin.get_global_rect().end.x<=ui.get_viewport_rect().size.x+1,"reserve line scrolls into viewport at %dpx" % width)
		check(ui.saver.snapshot(game)==original,"reading finance decision does not alter campaign")
		ui._close_council()
	var panel := VBoxContainer.new()
	root.add_child(panel)
	var shortfall: Dictionary = adopted.duplicate(true)
	shortfall["reserve"] = int(shortfall["cash_due"])+15
	ui._render_council_outcome_summary(panel,"finance",proposal,held,shortfall)
	var deficit: Label = panel.find_child("CouncilDecisionReserveComparison",true,false)
	check(deficit!=null and deficit.text.contains("15백만 부족"),"reserve deficit explicitly labeled, no false available cash")
	panel.queue_free()
	check(ui.saver.snapshot(game)==original,"shortfall preview also leaves original unchanged")
	print("FINANCE_RESERVE_PROOF ",JSON.stringify({"cash":held["cash_due"],"adopted_cash":adopted["cash_due"],"reserve":held["reserve"],"adopted_reserve":adopted["reserve"],"buffer":buffer}))

func _test_direct_treaty_and_settled_reserve(ui) -> void:
	var game = Campaign.new()
	check(game.start("us",2,["us","au","jp","uk"]),"Direct treaty fixture starts")
	Historic.configure_regular(game,true)
	game.strategic_balance_enabled = true
	ui.playtest_session=false
	ui.campaign=game
	ui.saver.save_path="user://direct_treaty_%d.json" % Time.get_ticks_usec()
	ui._show_game()
	ui._refresh_campaign()
	ui._open_tab(2)
	for width: int in [360,1280]:
		root.size=Vector2i(width,740)
		await process_frame
		ui._select_value(ui.command_choice,"treaty")
		ui._select_value(ui.partner_choice,"jp")
		ui._refresh_government_command_quote()
		check(ui.government_command_quote.text.contains("현재 불가") and ui.government_command_quote.text.contains("30백만"),"Blocked treaty shows reason and cost "+str(width))
		var original: Dictionary=ui.saver.snapshot(game)
		ui._government_command()
		check(not is_instance_valid(ui.civic_review) and ui.saver.snapshot(game)==original,"Blocked treaty does not spend "+str(width))
		ui._select_value(ui.partner_choice,"au")
		ui._refresh_government_command_quote()
		check(ui.government_command_quote.text.contains("30백만") and ui.government_command_quote.text.contains("확정 후 잔액"),"Eligible treaty shows preview "+str(width))
		ui._government_command()
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("일회 협정비 30백만"),"Review matches cost "+str(width))
		ui.civic_review.canceled.emit()
		check(ui.saver.snapshot(game)==original,"Cancel preserves full state "+str(width))
	ui._government_command()
	var stale=ui.civic_review
	ui._select_value(ui.partner_choice,"uk")
	stale.confirmed.emit()
	check(game.government.treaties.is_empty(),"Changing target invalidates quote")
	ui._select_value(ui.partner_choice,"au")
	var cash: int=game.economy.gold
	ui._government_command()
	var submitted=ui.civic_review
	submitted.confirmed.emit()
	submitted.confirmed.emit()
	check(game.government.treaties==["au"] and game.economy.gold==cash-30,"Confirmation executes exactly once, exact charge")
	game.trade.cash_reserve=45
	game.trade.policy="liquidity"
	var forecast: Dictionary=Budget.forecast(game)
	check(forecast["reserve_terms"]["configured"]==45 and forecast["reserve_terms"]["upkeep_buffer"]==forecast["upkeep"] and forecast["reserve_terms"]["trade_floor"]==45+forecast["upkeep"],"Forecast decomposes exact same actual floor")
	check(game.advance(),"Actual monthly settlement")
	var receipt: Dictionary=game.last_settlement_record()["reserve_terms"]
	check(receipt["configured"]==45 and receipt["trade_floor"]==45+game.economy.last_upkeep and receipt["buffer_after"]==game.economy.gold-receipt["trade_floor"],"Actual receipt separates floor and balance")
	ui._refresh_campaign()
	check(ui.settlement_cash.text.contains("실제 교역 예비금") and ui.settlement_cash.text.contains("별도 차감 없음"),"Actual receipt renders")
	var saved: Dictionary=ui.saver.snapshot(game)
	var restored=Campaign.new()
	check(ui.saver.restore(restored,saved) and restored.last_settlement_record()["reserve_terms"]==receipt,"Receipt survives save restore")
	saved["chronicle"].back().erase("reserve_terms")
	check(ui.saver.restore(restored,saved) and not restored.last_settlement_record().has("reserve_terms"),"Legacy receipt remains unknown, no fabrication")
	for suffix in ["",".bak",".tmp"]:
		var path:String=ui.saver.save_path+suffix
		if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _test_commerce_payback(ui) -> void:
	for side: String in ["us","uk","se","dk","jp","de"]:
		for trial: bool in [false,true]:
			var game=Campaign.new()
			game.ai.difficulty="normal"
			check(game.start(side,2,["us","uk","se","dk","jp","de"]),"Payback fixture "+side)
			if trial:Historic.configure(game)
			else:Historic.configure_regular(game,true)
			var options:Array=game.ports.filter(func(port):return port["owner"]==side and int(port["commerce"])<5)
			if options.is_empty():continue
			var port:Dictionary=options[0]
			var id:int=int(port["id"])
			var before:Dictionary=ui.saver.snapshot(game)
			var terms:Dictionary=Budget.commerce_return(game,id)
			check(not terms.is_empty() and ui.saver.snapshot(game)==before,"Commerce preview never spends "+str([side,trial]))
			var baseline:Dictionary=game.economy.monthly_finances(game.ports,game.side,game.naval.lengths(game.side),true)
			var cash:int=game.economy.gold
			check(game.economy.develop(port,"commerce"),"Actual commerce investment "+str([side,trial]))
			var after:Dictionary=game.economy.monthly_finances(game.ports,game.side,game.naval.lengths(game.side),true)
			check(cash-game.economy.gold==terms["cost"] and after["net"]-baseline["net"]==terms["net_delta"] and terms["six_month_delta"]==6*terms["net_delta"]-terms["cost"],"Actual charge and recurring return agree "+str([side,trial]))
			print("COMMERCE_PAYBACK ",side," trial=",trial," ",JSON.stringify(terms))

func _test_mobile_resources(ui) -> void:
	ui.playtest_session = false
	var game = Campaign.new()
	check(game.start("jp",2,["jp","us","uk"]),"resource display scenario starts")
	ui.campaign = game
	game.economy.resources["oil"] = 42
	ui._show_game()
	ui._refresh_campaign()
	for width in [320,360,430]:
		root.size = Vector2i(width,740)
		await process_frame
		await process_frame
		ui._toggle_advisors()
		await process_frame
		await process_frame
		for values: Dictionary in [ui.resource_values,ui.council_resource_values]:
			var row: HBoxContainer = values["mobile"]
			var buttons: Array[Node] = row.get_children()
			check(row.is_visible_in_tree() and not values["desktop"].is_visible_in_tree() and buttons.size()==5,"main and council show five compact resources at %dpx" % width)
			var line_y: float = buttons[0].get_global_rect().position.y
			check(buttons.all(func(b): return b.icon!=null and b.text!="" and b.get_global_rect().position.y==line_y and b.get_global_rect().end.x<=ui.get_viewport_rect().size.x and b.size.y>=44),"every resource is in one visible tappable row at %dpx" % width)
			check(values["oil"]["touch"].text=="4,200" and values["oil"]["touch"].tooltip_text=="석유 4,200톤","ordinary stock uses the exact number without duplicate unit")
		ui._close_council()
	# Counts, display format and the tap target are independent of the ledger.
	game.economy.resources["oil"] = 1234567
	ui._refresh_campaign()
	await process_frame
	var oil: Button = ui.resource_values["oil"]["touch"]
	check(oil.text!="123,456,700" and oil.accessibility_name=="석유 123,456,700톤","only large stock is abbreviated, accessible number stays exact")
	oil.pressed.emit()
	await process_frame
	var details: AcceptDialog = ui.mobile_resource_detail
	check(is_instance_valid(details) and details.visible and details.dialog_text=="석유 123,456,700톤","main icon tap reveals exact name, amount and unit")
	if is_instance_valid(details):
		details.confirmed.emit()
	await process_frame
	ui._toggle_advisors()
	await process_frame
	ui.council_resource_values["oil"]["touch"].pressed.emit()
	await process_frame
	details = ui.mobile_resource_detail
	check(is_instance_valid(details) and details.visible and details.dialog_text=="석유 123,456,700톤","council icon tap reveals exact amount over the council")
	if is_instance_valid(details):
		details.confirmed.emit()
	await process_frame
	ui._close_council()
	root.size = Vector2i(1280,740)
	await process_frame
	await process_frame
	check(ui.resource_values["desktop"].is_visible_in_tree() and not ui.resource_values["mobile"].visible and ui.resource_values["oil"]["label"].text=="석유 123,456,700톤","desktop names and units remain unchanged")
	check(game.economy.resources["oil"]==1234567,"abbreviation and detail taps never change stock")

func _test_regular_personnel(ui) -> void:
	ui.playtest_session = false
	var game = Campaign.new()
	check(game.start("uk",0,["uk","de","fr"]),"personnel campaign starts")
	ui.campaign = game
	ui._show_game()
	ui._refresh_campaign()
	var gov = game.government
	var fleets: Array = game.naval.fleets.filter(func(f): return f["side"]==game.side)
	check(not fleets.is_empty(),"personnel has a player fleet")
	if fleets.is_empty():
		return
	var id: int = fleets[0]["id"]
	var home: int = game.goal["home"]
	var a := "fleet:%d:admiral" % id
	var d := "fleet:%d:deputy" % id
	var p := "port:%d:administrator" % home
	var roster: Array = gov.ROSTER.data["people"].filter(func(row): return gov.field_candidate(game,a,row["en"]))
	check(roster.size()>3,"personnel candidates exist")
	if roster.size()<4:
		return
	var admiral: String = roster[0]["en"]
	var deputy: String = roster[1]["en"]
	var administrator: String = roster[2]["en"]
	var free: String = roster[3]["en"]
	var normal: int = Budget.forecast(game)["income"]
	check(gov.post_field(game,a,admiral) and not gov.post_field(game,d,admiral),"cannot assign same officer to two seats")
	check(gov.post_field(game,d,deputy) and gov.post_field(game,p,administrator),"fleet deputy and port administrator assigned")
	check(not gov.post_field(game,a,free) and not gov.assign(game,admiral,"operations"),"same-turn change and parallel headquarters duty blocked")
	check(not gov.post_field(game,"port:9999:administrator",free),"cannot assign a missing port")
	check(ui._council_speaker("operations",{"fleet":id}).get("key")==admiral and ui._council_speaker("logistics",{"fleet":id}).get("key")==deputy and ui._council_speaker("administration",{"port":home}).get("key")==administrator,"assigned officers speak on their own agenda")
	var before: int = game.economy.gold
	check(gov.begin_education(game,administrator) and game.economy.gold==before-30 and int(gov.education["ready"])==3,"education charge and two-turn deadline")
	check(not gov.begin_education(game,free) and game.economy.gold==before-30,"no duplicate paid education")
	var snapshot: Dictionary = ui.saver.snapshot(game)
	var resumed = Campaign.new()
	check(ui.saver.restore(resumed,JSON.parse_string(JSON.stringify(snapshot))),"personnel save restores from serialized JSON")
	check(resumed.government.field_person(resumed,a)==admiral and resumed.government.field_person(resumed,d)==deputy and resumed.government.field_person(resumed,p)==administrator and resumed.government.education.get("person")==administrator,"postings and education restore together")
	check(not resumed.government.post_field(resumed,a,free),"same-turn posting lock survives save")
	var legacy: Dictionary = snapshot.duplicate(true)
	legacy["government"].erase("personnel")
	var old = Campaign.new()
	check(ui.saver.restore(old,legacy) and old.government.field_postings.is_empty() and old.government.education.is_empty() and Budget.forecast(old)["income"]==normal,"old format stays valid without personnel")
	legacy["government"]["personnel"] = {"postings":{p:"unknown","port:9999:administrator":free},"education":{"person":free,"ready":900},"graduates":"invalid"}
	check(ui.saver.restore(old,legacy) and old.government.field_postings.is_empty() and old.government.education.is_empty(),"invalid optional personnel is ignored")
	check(Budget.forecast(resumed)["income"]==normal+1 and resumed.advance() and resumed.economy.last_income==normal+1,"administrator income forecast matches actual settlement")
	check(resumed.government.education.has("person") and resumed.advance() and resumed.government.graduates.has(administrator) and resumed.government.education.is_empty(),"education completes once after two turns")
	check(resumed.government.administrator_income(resumed)==2 and resumed.government.post_field(resumed,a,free),"graduate raises next-month income; posting unlocks next turn")
	var previous_owner: String = resumed.ports[home]["owner"]
	resumed.ports[home]["owner"]="de"
	check(resumed.government.administrator_income(resumed)==0,"lost port pays no administrator income")
	resumed.ports[home]["owner"]=previous_owner
	for width in [320,360,430]:
		root.size = Vector2i(width,740)
		await process_frame
		await process_frame
		ui._open_regular_personnel()
		await process_frame
		var dialog: AcceptDialog = ui.regular_personnel_dialog
		if not is_instance_valid(dialog):
			check(false,"personnel dialog available")
			return
		check(dialog.visible and dialog.size.x<=ui.get_viewport_rect().size.x and dialog.find_child("FieldSeat",true,false).item_count>0,"personnel controls fit and show at %dpx" % width)
		check(dialog.find_child("EducationConfirm",true,false).disabled and dialog.find_child("EducationStatus",true,false).text.contains("2턴"),"active training visible at %dpx" % width)
		dialog.confirmed.emit()
		await process_frame
	ui.playtest_session = true
	ui._open_regular_personnel()
	check(not is_instance_valid(ui.regular_personnel_dialog),"unsaved trial personnel interface unchanged")
	ui.playtest_session = false

func _test_civil_and_supply(ui) -> void:
	var save = preload("res://scripts/save/campaign_save.gd").new()
	var game = Campaign.new()
	var peers := ["uk","de","jp","us","fi","su"]
	check(game.start("uk",0,peers),"civil/supply campaign starts")
	var home: int = game.goal["home"]
	var port: Dictionary = game.ports[home]
	var starting_gold: int = game.economy.gold
	game.trade.cash_reserve = starting_gold
	check(not game.government.invest(game,home,"relief") and game.economy.gold==starting_gold,"civil program protects reserve")
	game.trade.cash_reserve = 0
	var orders := [ ["relief",25,8,0,12,0], ["services",30,0,4,0,14], ["recovery",40,4,6,7,8] ]
	for terms: Array in orders:
		port["morale"] = 70
		port["order"] = 75
		var before_gold: int = game.economy.gold
		var resources: Dictionary = game.economy.resources.duplicate()
		check(game.government.invest(game,home,terms[0]),"civil program commits: "+str(terms[0]))
		check(port["morale"]==70+terms[4] and port["order"]==75+terms[5],"civil program has its own consequences")
		check(game.economy.gold==before_gold-terms[1] and game.economy.resources["food"]==resources["food"]-terms[2] and game.economy.resources["parts"]==resources["parts"]-terms[3],"civil program has its own costs")
		check(not game.government.invest(game,home,"commerce"),"civil program consumes the same port turn slot")
		var snapshot: Dictionary = save.snapshot(game)
		var resumed = Campaign.new()
		check(save.restore(resumed,JSON.parse_string(JSON.stringify(snapshot))) and resumed.ports[home]["morale"]==port["morale"] and not resumed.government.invest(resumed,home,"recovery"),"civil values and turn lock resume")
		game.turn += 1
	game.economy.resources["oil"] = 0
	var no_deals: int = game.trade.routes.size()
	var budget := Budget.forecast(game)
	var rows := Budget.resource_supply(game,budget)
	check(rows.size()==4 and game.trade.routes.size()==no_deals and game.economy.resources["oil"]==0,"four-resource forecast is read only")
	var offer := Budget.supply_offer(game,budget,rows[2])
	check(not offer.is_empty(),"oil shortfall yields a legal route")
	if not offer.is_empty():
		var stale := offer.duplicate(true)
		stale["route"]["quantity"] += 1
		check(not Budget.confirm_supply_offer(game,stale) and game.trade.routes.size()==no_deals,"stale or edited quote cannot register")
		var route: Dictionary = offer["route"]
		var funds: int = game.economy.gold
		check(Budget.confirm_supply_offer(game,offer) and game.trade.routes.back()==route and game.economy.gold==funds,"exact reviewed quantity registers without immediate settlement")
		check(not Budget.confirm_supply_offer(game,offer),"same quote does not register twice")
		var resumed = Campaign.new()
		var restored: bool = save.restore(resumed,JSON.parse_string(JSON.stringify(save.snapshot(game))))
		var saved_route: Dictionary = resumed.trade.routes.back() if restored and not resumed.trade.routes.is_empty() else {}
		check(restored and str(saved_route.get("partner",""))==route["partner"] and str(saved_route.get("resource",""))==route["resource"] and str(saved_route.get("direction",""))==route["direction"] and int(saved_route.get("origin",-1))==route["origin"] and int(saved_route.get("destination",-1))==route["destination"] and int(saved_route.get("quantity",0))==route["quantity"],"confirmed route persists")
		var revised := Budget.forecast(game)
		check(game.advance() and game.economy.resources==revised["resources"] and game.trade.last.back()["amount"]==route["quantity"],"stated quantity settles exactly in unchanged conditions")
	ui.playtest_session = false
	ui.campaign.start("uk",0,peers)
	ui.game_panel.show()
	ui._refresh_campaign()
	ui._set_game_page(1)
	for width: int in [320,360,430]:
		root.size = Vector2i(width,740)
		await process_frame
		await process_frame
		check(ui.civil_programs.visible and ui.civil_programs.get_child_count()>=6,"civil options available at "+str(width))
		check(ui.supply_planner.visible and ui.supply_planner.get_child_count()==6,"all four resource rows at "+str(width))
	var initial_cash: int = ui.campaign.economy.gold
	ui._invest("relief")
	check(is_instance_valid(ui.spending_confirmation) and ui.campaign.economy.gold==initial_cash,"civil action opens approval without spending")
	if is_instance_valid(ui.spending_confirmation):
		ui.spending_confirmation.canceled.emit()
		check(ui.campaign.economy.gold==initial_cash,"cancel leaves cash unchanged")
		ui._invest("relief")
		ui.spending_confirmation.confirmed.emit()
		check(ui.campaign.economy.gold==initial_cash-25,"confirmation alone commits civil spend")
	ui.campaign.economy.resources["oil"] = 0
	ui._refresh_supply_planner()
	var oil_row := ui.supply_planner.get_node("SupplyRow_oil") as VBoxContainer
	var review := oil_row.get_child(oil_row.get_child_count()-1) as Button
	check(review!=null and review.text.contains("매입 추천"),"oil recommendation appears as review control")
	if review != null:
		var route_count: int = ui.campaign.trade.routes.size()
		review.pressed.emit()
		check(is_instance_valid(ui.supply_confirmation) and ui.campaign.trade.routes.size()==route_count,"trade review dialog opens without registering")
		if is_instance_valid(ui.supply_confirmation):
			ui.supply_confirmation.canceled.emit()
		check(ui.campaign.trade.routes.size()==route_count,"cancel leaves contracts unchanged")
		review.pressed.emit()
		if is_instance_valid(ui.supply_confirmation):
			ui.supply_confirmation.confirmed.emit()
		check(ui.campaign.trade.routes.size()==route_count+1,"explicit confirmation registers one contract")
	var excess = Campaign.new()
	check(excess.start("uk",0,peers),"export scenario starts")
	excess.economy.resources["steel"] = 150
	var surplus := Budget.forecast(excess)
	var sale := Budget.supply_offer(excess,surplus,Budget.resource_supply(excess,surplus)[0])
	check(not sale.is_empty() and sale["route"]["direction"]=="sell" and int(surplus["resources"]["steel"])-int(sale["route"]["quantity"])>=100,"export advice keeps target stock")
	ui.playtest_session = true
	ui._refresh_supply_planner()
	ui._refresh_development_note()
	check(not ui.supply_planner.visible and not ui.civil_programs.visible,"trial does not adopt regular-only features")
	ui.playtest_session = false

func _test_civil_access_and_canals(ui) -> void:
	var peers := ["uk","de","jp","us","fi","su"]
	var game = Campaign.new()
	check(game.start("uk",0,peers),"civil access starts")
	var foreign_port := -1
	var german_port := -1
	for port: Dictionary in game.ports:
		if port["owner"]=="us":
			foreign_port = int(port["id"])
		if port["owner"]=="de":
			german_port = int(port["id"])
	game.diplomacy.change("uk","de","peace")
	check(game.government.civil_access_quote(game,german_port).get("error","").contains("우호도"),"opening hostility can block peacetime approval until trade ties exist")
	game.economy.gold = 180
	game.trade.cash_reserve = 150
	check(game.government.civil_access_quote(game,foreign_port).get("error","").contains("예비"),"access fee cannot spend configured reserve")
	game.trade.cash_reserve = 0
	var deal: Dictionary = game.government.civil_access_quote(game,foreign_port)
	var balances: Dictionary = game.diplomacy.relations.duplicate(true)
	check(game.government.confirm_civil_access(game,deal) and game.economy.gold==140 and deal["until"]==game.turn+6,"six-turn contract commits one fee")
	check(not game.government.confirm_civil_access(game,deal) and game.economy.gold==140,"repeat confirm cannot collect the access fee twice")
	var food: int = game.economy.resources["food"]
	var delivery: Dictionary = game.government.civil_access_quote(game,foreign_port,true)
	check(game.government.confirm_civil_access(game,delivery) and game.economy.gold==128 and game.economy.resources["food"]==food+1,"single civilian food delivery charges stated rate")
	check(not game.government.confirm_civil_access(game,delivery) and game.diplomacy.relations==balances and game.ports[foreign_port]["owner"]=="us","one monthly delivery; relationship and ownership unchanged")
	var resumed = Campaign.new()
	var snapshot: Dictionary = ui.saver.snapshot(game)
	check(ui.saver.restore(resumed,JSON.parse_string(JSON.stringify(snapshot))) and resumed.government.active_civil_access(resumed,foreign_port) and resumed.government.civil_access_quote(resumed,foreign_port,true).has("error"),"save and resume retains active agreement and monthly limit")
	var old = Campaign.new()
	snapshot["government"].erase("civil_access")
	check(ui.saver.restore(old,snapshot) and old.government.civil_access.is_empty(),"legacy save need not have civil agreements")
	game.ports[foreign_port]["owner"] = "jp"
	game.government.reconcile_civil_access(game)
	check(not game.government.civil_access.has(str(foreign_port)),"owner change revokes prior contract")
	resumed.diplomacy.change("uk","us","war")
	resumed.government.reconcile_civil_access(resumed)
	resumed.diplomacy.change("uk","us","peace")
	check(not resumed.government.active_civil_access(resumed,foreign_port),"renewed peace does not revive revoked access")
	game.ports[foreign_port]["owner"] = "us"
	check(game.government.confirm_civil_access(game,game.government.civil_access_quote(game,foreign_port)),"civil access renewed after owner returns only with new approval")
	game.turn += 6
	check(not game.government.active_civil_access(game,foreign_port),"six-month deadline expires exactly")

	var west_med := -1
	var asian := -1
	var american_east := -1
	var pacific := -1
	var trade_game = Campaign.new()
	check(trade_game.start("de",0,peers),"canal trade fixture starts")
	for port: Dictionary in trade_game.ports:
		match port["name"]:
			"알렉산드리아": west_med = int(port["id"])
			"싱가포르": asian = int(port["id"])
			"뉴욕": american_east = int(port["id"])
			"샌디에이고": pacific = int(port["id"])
	check(mini(mini(west_med,asian),mini(american_east,pacific))>=0,"ports exist in persisted world registry")
	check(trade_game.trade.canal_for(trade_game.ports[west_med],trade_game.ports[asian])=="suez" and trade_game.trade.canal_for(trade_game.ports[pacific],trade_game.ports[american_east])=="panama","both civilian canal geographies recognized")
	trade_game.ports[west_med]["owner"] = "de"
	trade_game.ports[asian]["owner"] = "jp"
	trade_game.diplomacy.change("de","jp","peace")
	trade_game.diplomacy.change("de","uk","war")
	trade_game.economy.resources["oil"] = 0
	trade_game.economy.gold = 400
	check(trade_game.trade.add_route("de","jp","oil",20,"buy",west_med,asian,trade_game.ports,trade_game.diplomacy),"canal restriction reroutes but does not change contracted quantity")
	var route: Dictionary = trade_game.trade.routes[0]
	var transit: Dictionary = trade_game.trade.civilian_transit(route,"de",trade_game.ports,trade_game.diplomacy)
	var forecast := Budget.forecast(trade_game)
	check(transit["ceiling"]==15 and forecast["last_trade"][0]["amount"]==15 and route["quantity"]==20,"restricted forecast exact at 75% and read-only")
	check(trade_game.advance() and trade_game.trade.last[0]["amount"]==15 and route["quantity"]==20,"restricted settlement matches forecast and preserves contract")
	var trade_save = Campaign.new()
	check(ui.saver.restore(trade_save,JSON.parse_string(JSON.stringify(ui.saver.snapshot(trade_game)))) and int(trade_save.trade.routes[0]["quantity"])==20 and int(trade_save.trade.last[0]["amount"])==15,"contracted and actual remain distinct on resume")
	trade_game.diplomacy.change("de","uk","peace")
	check(trade_game.trade.civilian_transit(route,"de",trade_game.ports,trade_game.diplomacy)["ceiling"]==20,"open civilian canal restores full contract ceiling")
	trade_game.diplomacy.change("de","us","war")
	check(not trade_game.trade.canal_open("panama","de",trade_game.diplomacy),"Panama restriction follows the controller relation")

	ui.playtest_session = false
	ui.campaign.start("uk",0,peers)
	ui.game_panel.show()
	ui._refresh_campaign()
	ui._set_game_page(1)
	for width: int in [320,360,430]:
		root.size = Vector2i(width,740)
		await process_frame
		await process_frame
		check(ui.civil_access_box.visible and ui.civil_access_port.item_count>0 and ui.canal_trade_note.text.contains("수에즈") and ui.canal_trade_note.text.contains("파나마"),"civil controls and both canal states available at "+str(width))
	var cash: int = ui.campaign.economy.gold
	ui._open_civil_access_review()
	check(is_instance_valid(ui.civil_confirmation) and ui.campaign.economy.gold==cash,"civil access review cannot charge by opening")
	if is_instance_valid(ui.civil_confirmation):
		ui.civil_confirmation.canceled.emit()
		check(ui.campaign.economy.gold==cash,"cancel leaves treasury intact")
		ui._open_civil_access_review()
		ui.civil_confirmation.confirmed.emit()
		check(ui.campaign.economy.gold==cash-40 and ui.civil_access_action.text.contains("식량"),"confirmation commits once and reveals civilian resupply")

func _test_glyphs_and_safe_dropdowns(ui) -> void:
	var samples := ["Şükür Okan","Tınaztepe","ORP Błyskawica","Mărăști","ş"]
	var fallback: Font = preload("res://assets/ui/sd-latin-fallback.ttf")
	check(fallback.get_font_name()=="Sea Dominion Latin","modified Latin subset cannot use reserved upstream name")
	for sample: String in samples:
		for character: String in sample:
			check(fallback.has_char(character.unicode_at(0)),"bundled Latin glyph "+character)
	var previous: int = ui.type_choice
	for style: int in range(3):
		ui._set_type_choice(style)
		for font: Font in [ui.theme.default_font,ui.DisplayFont if style!=0 else ui.theme.default_font]:
			for sample: String in samples:
				var line := TextLine.new()
				line.add_string(sample,font,16)
				var glyphs := TextServerManager.get_primary_interface().shaped_text_get_glyphs(line.get_rid())
				var complete := not glyphs.is_empty()
				for glyph: Dictionary in glyphs:
					complete = complete and int(glyph["index"])>0 and glyph["font_rid"].is_valid()
				check(complete,"text is shaped for body and headers, style %d: %s" % [style,sample])
	ui._set_type_choice(previous)

	ui.playtest_session = false
	ui.campaign.start("uk",0,["uk","de","jp","us"])
	ui._show_game()
	ui._refresh_campaign()
	for width: int in [320,360,430,1366]:
		root.size = Vector2i(width,768)
		ui._set_game_page(0)
		await process_frame
		await process_frame
		check(ui.destination_choice.item_count>0 and ui.destination_choice.selected==-1 and ui.destination_choice.text=="인접 항구 선택","destination cannot arm itself at "+str(width))
		check(not ui.fleet_choice.text.is_empty() and ui.build_ship.selected==-1 and not ui.build_ship.text.is_empty(),"fleet and shipyard labels visible without arming construction at "+str(width))
		check(ui.enemy_choice.selected==-1 and not ui.enemy_choice.text.is_empty(),"opponent prompt remains unarmed at "+str(width))
		var item: String = ui.fleet_choice.get_item_text(ui.fleet_choice.selected)
		check(ui.fleet_choice.tooltip_text.contains(item) and ui.fleet_choice.get_item_tooltip(ui.fleet_choice.selected)==item,"same full fleet label available in control and popup at "+str(width))
		check(ui.build_ship.size.x>=ui.fleet_choice.size.x*0.75 and ui.fleet_choice.size.x<float(width),"larger standalone ship selector fits available width "+str(width))
		ui._set_game_page(1)
		await process_frame
		check(ui.trade_route.selected==-1 and ui.trade_route.text=="기존 교역로 없음","no existing contract prompt at "+str(width))
	var before: Dictionary = ui.campaign.monthly_snapshot()
	ui._fleet_command("move")
	ui._fleet_command("build")
	ui._trade_remove()
	check(ui.campaign.monthly_snapshot()==before,"an unselected destination, ship or trade route cannot commit an action")
	ui._set_game_page(-1)
	ui._toggle_advisors()
	await process_frame
	check(ui.advisor_dialog.title.contains("상설 7개 보직") and ui.advisor_toggle.text.contains("현재 안건"),"standing roles and actionable agendas are separately labelled")
	var before_keys: Dictionary = ui._current_agenda_keys({"diplomacy":{"action":"treaty","target":"us"},"finance":{"action":"reserve"}})
	var after_keys: Dictionary = ui._current_agenda_keys({"diplomacy":{"action":"treaty","target":"jp"},"finance":{"action":"reserve"},"logistics":{"port":5,"fleet":1}})
	check(ui._new_council_agendas(before_keys,after_keys)==2,"replacement and newly available cards are counted without altering valid agendas")
	ui._close_council()

func _test_meeting_scene_art(ui) -> void:
	ui._close_council()
	ui.meeting_art_cache.clear()
	ui.advisor_banner.texture = null
	ui.saver.save_path = "user://inline_council_%d.json" % Time.get_ticks_usec()
	ui.playtest_session = true
	ui.campaign.start("uk",0,["uk","de","jp","us"])
	ui._show_game()
	ui._set_game_page(-1)
	ui.opening_staff_confirmed = true
	ui.headquarters_seen = ui.campaign.turn
	var before: String = JSON.stringify(ui.saver.snapshot(ui.campaign))
	check(ui.advisor_banner.texture==null,"council illustration waits until the actual modal opens")
	for viewport: Vector2i in [Vector2i(320,640),Vector2i(360,740),Vector2i(430,740),Vector2i(1366,768)]:
		root.size = viewport
		await process_frame
		await process_frame
		ui.advisor_toggle.pressed.emit()
		await process_frame
		await process_frame
		var council: TextureRect = ui.advisor_banner
		var scroll: ScrollContainer = ui.advisor_scroll
		var first_row: Control = ui.advisor_details.get_child(0)
		var choice: Button = first_row.find_children("*","Button",true,false)[0]
		var clip: Rect2 = scroll.get_global_rect()
		var banner_rect: Rect2 = council.get_global_rect()
		var choice_rect: Rect2 = choice.get_global_rect()
		check(ui.advisor_dialog.visible and ui.advisor_priority_button.button_pressed and council.is_visible_in_tree() and council.texture.get_size()==Vector2(1050,460),"actual council opens on 우선 with art inline "+str(viewport))
		check(scroll.is_ancestor_of(council) and council.get_parent().get_child(0)==council and council.mouse_filter==Control.MOUSE_FILTER_IGNORE and council.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"art is first in the meeting scroll, keeps aspect, and does not capture touches "+str(viewport))
		check(clip.encloses(banner_rect) and clip.encloses(choice_rect) and scroll.size.y>160 and ui.advisor_dialog.get_ok_button().visible,"scene and first real choice fit in visible scroll above footer "+str(viewport))
		if viewport.x<=430:
			var px_scale := minf(viewport.x/ui.get_viewport_rect().size.x,viewport.y/ui.get_viewport_rect().size.y)
			check(choice_rect.size.y*px_scale>=43.9 and ui.advisor_priority_button.custom_minimum_size.y==44 and ui.advisor_dialog.get_theme_stylebox("panel").get_margin(SIDE_LEFT)==8,"mobile primary action retains ≥44px while navigation remains compact and side margins shrink "+str(viewport))
		check(ui.advisor_dialog.find_child("CouncilSceneButton",true,false)==null,"no separate scene-view button "+str(viewport))
		var bar: VScrollBar = scroll.get_v_scroll_bar()
		var limit := roundi(bar.max_value-bar.page)
		check(limit>0,"long agenda still scrolls "+str(viewport))
		scroll.scroll_vertical = limit
		await process_frame
		check(scroll.scroll_vertical>0 and council.get_global_rect().position.y<clip.position.y,"art scrolls with the agenda instead of obscuring actions "+str(viewport))
		for category: String in ["fleets","home","foreign","priority"]:
			ui._choose_advisor_category(category)
			await process_frame
			await process_frame
			check(ui.advisor_banner==council and council.is_visible_in_tree() and scroll.scroll_vertical==0 and scroll.get_global_rect().encloses(council.get_global_rect()),"same scene remains visible after switching to "+category+" "+str(viewport))
		check(JSON.stringify(ui.saver.snapshot(ui.campaign))==before,"opening and browsing scene never alters campaign/resources "+str(viewport))
		print("INLINE_COUNCIL ",viewport," modal=",ui.advisor_dialog.size," actual=",ui.get_window().size," viewport=",ui.get_viewport_rect().size," scroll=",clip," art=",banner_rect," first_choice=",choice_rect)
		ui._close_council()
	ui.campaign.turn = 4
	ui.headquarters_seen = 1
	ui.meeting_art_cache.erase("headquarters")
	before = JSON.stringify(ui.saver.snapshot(ui.campaign))
	for viewport: Vector2i in [Vector2i(320,640),Vector2i(360,740),Vector2i(430,740),Vector2i(1366,768)]:
		root.size = viewport
		await process_frame
		await process_frame
		ui._open_headquarters(false)
		await process_frame
		await process_frame
		var hq: AcceptDialog = ui.headquarters_dialog
		var picture: TextureRect = hq.find_child("HeadquartersSceneBanner",true,false)
		var scroll: ScrollContainer = picture.get_parent().get_parent()
		print("INLINE_HQ ",viewport," title=",hq.title," hq=",hq.size," actual=",ui.get_window().size," viewport=",ui.get_viewport_rect().size," scroll=",scroll.get_global_rect()," art=",picture.get_global_rect()," shown=",picture.is_visible_in_tree()," ok=",hq.get_ok_button().visible)
		check(hq.title=="분기 상부 보고" and picture.is_visible_in_tree() and picture.texture.get_size()==Vector2(1050,460) and scroll.get_global_rect().encloses(picture.get_global_rect()) and hq.get_ok_button().visible,"upper report scene and completion button appear together "+str(viewport))
		check(hq.find_child("HeadquartersSceneButton",true,false)==null and ui.headquarters_seen==1 and JSON.stringify(ui.saver.snapshot(ui.campaign))==before,"upper report art requires no click and does not file the report "+str(viewport))
		hq.canceled.emit()
		await process_frame
	root.size = Vector2i(1366,768)
	await process_frame
	await process_frame
	ui._open_headquarters(false)
	await process_frame
	var desktop_hq: AcceptDialog = ui.headquarters_dialog
	var image_desktop: TextureRect = desktop_hq.find_child("HeadquartersSceneBanner",true,false)
	check(image_desktop.visible and image_desktop.texture.get_size()==Vector2(1050,460) and desktop_hq.get_ok_button().visible,"desktop quarterly banner renders without covering the report action")
	desktop_hq.canceled.emit()
	await process_frame
	ui.playtest_session = false
	ui._show_game()
	ui._set_game_page(-1)
	ui._toggle_advisors()
	await process_frame
	check(ui.advisor_banner.visible and ui.advisor_banner.texture.get_size()==Vector2(1050,460) and ui.advisor_dialog.find_child("CouncilSceneButton",true,false)==null,"desktop renders new council banner inline")
	ui._close_council()

func _civic_parity(ui) -> void:
	var game = Campaign.new()
	check(game.start("uk",0,["uk","de","fr","us"]),"civic fixture starts")
	var id := int(game.goal["home"])
	var ports: Array = game.ports
	var eco = game.economy
	var saver = preload("res://scripts/save/campaign_save.gd").new()
	var q: Dictionary = eco.project_quote(game,id,"market",false)
	check(not q.has("error") and int(q["ready"])==game.turn+3,"civilian capital investment date and common quote")
	game.trade.cash_reserve = eco.gold
	check(not eco.confirm_project(game,q),"reserve and stale quote block without charging")
	game.trade.cash_reserve = 0
	var balance: int = eco.gold
	check(eco.confirm_project(game,q) and eco.gold==balance-55 and not eco.confirm_project(game,q),"one confirmed payment; no replay")
	check(game.government.used[str(id)]==game.turn and game.government.civil_program_quote(game,id,"relief").has("error"),"shared port development slot")
	var save_bytes = JSON.parse_string(JSON.stringify(saver.snapshot(game)))
	var resumed = Campaign.new()
	check(saver.restore(resumed,save_bytes),"resume active construction")
	check(resumed.economy.project==eco.project,"project survives JSON numeric representation")
	game.turn = int(q["ready"])-1
	var baseline: Dictionary = Budget.forecast(game)
	eco.finish_project(game)
	check(eco.facilities.is_empty(),"no incentive before scheduled completion")
	check(game.advance() and eco.last_income==int(baseline["income"]) and eco.facilities[str(id)]["level"]==1,"complete only after monthly settlement")
	var next: Dictionary = Budget.forecast(game)
	check(int(next["income"])>=3,"completed market included in forecast")
	var completed := EcoBaseline(game)
	check(int(next["income"])-completed==3,"forecast market incentive exact")
	var upgrade: Dictionary = eco.project_quote(game,id,"market",true)
	check(not upgrade.has("error") and int(upgrade["cash"])==88 and eco.confirm_project(game,upgrade),"one-stage expansion cost and payment")
	check(eco.effective_facility(ports[id])["level"]==1,"prior facility continues during expansion")
	game.turn = int(upgrade["ready"])
	eco.finish_project(game)
	check(eco.facilities[str(id)]["level"]==2 and eco.project_quote(game,id,"market",true).has("error"),"expansion completes once")
	ports[id]["damage"] = 40
	check(eco.effective_facility(ports[id]).is_empty(),"damage threshold disables effect")
	ports[id]["damage"] = 0
	var legacy = saver.snapshot(game)
	legacy["economy"].erase("infrastructure")
	check(saver.restore(resumed,legacy) and resumed.economy.facilities.is_empty(),"old save restores with no invented project")
	game.diplomacy.change("uk","de","truce")
	game.government.armistices["de"] = game.turn+2
	check(game.government.settlement_quote(game,"de","extend").has("error"),"historical faction lock remains")
	game.alternate_history = true
	check(game.government.settlement_quote(game,"de","peace").has("error"),"counterparty can decline peace without payment")
	var terms: Dictionary = game.government.settlement_quote(game,"de","extend")
	var old_cash: int = eco.gold
	var old_peer: int = game.trade.treasury["de"]
	check(not terms.has("error") and game.government.confirm_settlement(game,terms),"timed armistice accepted and confirmed")
	check(game.government.armistices["de"]==game.turn+6 and eco.gold==old_cash-int(terms["cost"]) and game.trade.treasury["de"]==old_peer+int(terms["cost"]) and not game.government.confirm_settlement(game,terms),"quantified settlement persists exactly once")
	game.turn += 1
	game.government.treaties.append("de")
	var peace: Dictionary = game.government.settlement_quote(game,"de","peace")
	check(not peace.has("error") and game.government.confirm_settlement(game,peace) and game.diplomacy.relation("de","uk")=="peace" and not game.government.armistices.has("de"),"accepted peace establishes reciprocal durable relationship")
	ui.playtest_session = false
	ui.campaign = Campaign.new()
	ui.campaign.start("uk",0,["uk","de","fr","us"])
	ui._refresh_campaign()
	for width in [320,360,430,1366]:
		root.size = Vector2i(width,740)
		ui._select_value(ui.port_choice,int(ui.campaign.goal["home"]))
		ui.infrastructure_expanded = true
		ui._refresh_development_note()
		await process_frame
		check(ui.infrastructure_panel.get_child_count()>=7,"all five facilities visible at %dpx"%width)
		check(ui.infrastructure_panel.get_children().filter(func(n):return n is Button).all(func(n):return n.autowrap_mode!=TextServer.AUTOWRAP_OFF),"narrow controls wrap all quote text at %dpx"%width)

func EcoBaseline(game) -> int:
	var prior: Dictionary = game.economy.facilities
	game.economy.facilities = {}
	var expected: int = Budget.forecast(game)["income"]
	game.economy.facilities = prior
	return expected
