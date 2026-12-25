extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Yard=preload("res://scripts/core/yard_readiness.gd")
const Scene=preload("res://scenes/main.tscn")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
var count:=0
var fails:=0
func _initialize() -> void:
	call_deferred("_run")
func check(value:bool,message:String) -> void:
	count+=1
	if not value:
		fails+=1
		push_error(message)
func open(side:String):
	var g:=Game.new()
	assert(g.start(side,0,[side,"us","uk"] if side!="uk" else ["uk","us","nz"]))
	return g
func _order(g,id:int) -> String:
	var y:=Yard.earliest(Yard.catalog(g,id,true))
	if y.is_empty():
		return ""
	var key: String=y["id"]
	var ok:bool=g.naval.order_repeat(key,g.side,id,1939,g.turn,g.ports,g.economy) if y["held"] else g.naval.order_ship(key,g.side,id,1939,g.turn,g.ports,g.economy)
	return key if ok else ""
func _settlement_lookahead(chart,saver) -> void:
	var g:=Game.new()
	g.ai.difficulty="easy"
	check(g.start("jp",3,["jp","us","uk","cn","au","nl","nz","de"]),"1942 Japan month-label fixture")
	Historic.apply_resources(g)
	chart.campaign=g
	chart._refresh_campaign()
	check(not chart.settlement_outlook.visible and chart.settlement_outlook.text.is_empty(),"First month does not invent a prior settlement or month comparison")
	check(g.advance(),"Actual August closes")
	var state: Dictionary=saver.snapshot(g)
	chart._refresh_campaign()
	var current: Dictionary=Budget.forecast(g)
	var settled: Dictionary=g.last_settlement_record()
	var lost: Array=g.port_month_review(settled)["events"].filter(func(event): return event["own"] and event["from"]=="jp")
	check(lost.size()==5 and int(settled["after"]["gold"])-int(settled["before"]["gold"])==130 and current["cash_delta"]==114,"Real August port loss changes expected September cash")
	check(chart.settlement_cash.text.begins_with("확정 · 1942년 08월") and chart.settlement_cash.text.contains("자금 +130백만") and chart.settlement_goods.text.contains("3,700톤"),"The map report labels actual cash and goods with their August date")
	check(not chart.settlement_outlook.visible and chart.settlement_brief.visible,"Monthly summary defaults to compact without hiding essential outcome")
	chart.settlement_detail_button.pressed.emit()
	check(chart.settlement_outlook.visible and chart.settlement_outlook.text.contains("1942년 09월") and chart.settlement_outlook.text.contains("자금 +114백만") and chart.settlement_outlook.text.contains("2,600톤"),"The map separately labels September cash and goods as a current forecast")
	check(chart.settlement_goods.text.contains("항구 수가 같아도") and chart.settlement_ports.text.contains("다음 달 정산부터 반영"),"Stockpile effects and ownership timing are separately explained")
	chart._toggle_advisors()
	chart._choose_advisor_category("priority")
	await process_frame
	var toggle: Button=chart.advisor_details.find_child("CouncilSettlementToggle",true,false)
	if toggle!=null:
		toggle.pressed.emit()
		await process_frame
	var estimate:Label=chart.advisor_details.find_child("CouncilSettlementOutlook",true,false)
	var treasury:Label=chart.advisor_details.find_child("CouncilSettlementTreasury",true,false)
	check(estimate!=null and treasury!=null and estimate.text==chart.settlement_outlook.text and treasury.text.begins_with("확정 · 1942년 08월"),"The same distinct dates and forecast are visible in the 360px council")
	check(saver.snapshot(g)==state,"Opening and expanding both displays does not modify the campaign")
	chart._close_council()
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(state))),"Lookahead remains available from unchanged save format")
	chart.campaign=restored
	chart._refresh_settlement()
	check(chart.settlement_outlook.text.contains("자금 +114백만") and restored.advance() and int(restored.economy.gold)==int(current["cash_due"]),"Forecast survives a reload and matches the next no-order settlement")
	restored.outcome={"win":true}
	chart._refresh_settlement()
	check(not chart.settlement_outlook.visible and chart.settlement_outlook.text.is_empty(),"A completed campaign does not forecast another settlement")

func _run() -> void:
	var saver:=Save.new()
	var nz=open("nz")
	var home:int=nz.goal["home"]
	var before:Dictionary=nz.monthly_snapshot()
	var key:=_order(nz,home)
	check(not key.is_empty(),"Actual New Zealand order succeeds")
	nz.record_council_dispatch("조선 비용 결정","발주",before)
	var ready:int=nz.naval.construction[0]["ready"]
	check(nz.yard_review()["pending"][0]["ready"]==ready and nz.yard_review()["events"].is_empty(),"Pending is not misreported as delivered")
	check(nz.advance(),"First month settlement completes")
	check(nz.last_council_dispatches().size()==1 and nz.last_council_dispatches()[0]["delta"]["gold"]<0,"Execution charge stays separate from subsequent settlement")
	var actual:Dictionary=nz.last_settlement_record()
	check(actual["before"]["gold"]<before["gold"] and actual["after"]["gold"]==nz.economy.gold,"Settlement uses treasury after paying the order")
	check(nz.yard_review()["pending"].size()==1 and nz.yard_review()["events"].is_empty(),"After one month the future order is still publicly pending")
	while nz.turn<ready:
		if not nz.advance():
			break
	var built:Dictionary={"key":key,"port":home,"state":"delivered"}
	check(nz.yard_review()["events"]==[built] and nz.yard_review()["pending"].is_empty(),"A completed ship remains visible after the original dispatch expires")
	check(nz.naval.ships.has(key),"Reported delivery is present in actual roster")
	var serialized = JSON.parse_string(JSON.stringify(saver.snapshot(nz)))
	var restored:=Game.new()
	check(saver.restore(restored,serialized) and restored.yard_review()["events"]==[built],"Existing serializer retains delivered report")
	var invalid:Dictionary=serialized.duplicate(true)
	invalid["chronicle"].back()["yard_events"].append_array([{"port":-1,"key":key,"side":"nz","state":"lost_yard"},{"port":home,"key":"invalid","side":"nz","state":"lost_yard"},{"port":home,"key":key,"side":"tr","state":"delivered"},{"port":home,"key":key,"side":"nz","state":"delivered"},null])
	check(saver.restore(restored,invalid) and restored.yard_review()["events"]==[built],"Bad or duplicate optional reports are ignored")
	invalid["chronicle"].back().erase("yard_events")
	check(saver.restore(restored,invalid) and restored.yard_review()["events"].is_empty(),"Older saves do not require shipyard reports")
	var tr=open("tr")
	var turkish_home:int=tr.goal["home"]
	var v:=_order(tr,turkish_home)
	tr.ports[turkish_home]["owner"]="neutral"
	check(tr.advance() and not v.is_empty() and tr.yard_review()["events"]==[{"key":v,"port":turkish_home,"state":"lost_yard"}],"Lost yard shows only actual removed order")
	check(not tr.naval.ships.has(v),"A canceled order is not shown as delivered")
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	root.size=Vector2i(360,740)
	ui.campaign=nz
	ui._show_game()
	ui._refresh_campaign()
	var snapshot:=saver.snapshot(nz)
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var toggle:Button=ui.advisor_details.find_child("CouncilSettlementToggle",true,false)
	check(toggle!=null and toggle.is_visible_in_tree(),"360px council exposes settlement toggle")
	check(ui.advisor_details.find_child("CouncilSettlementReport",true,false)==null,"Report is collapsed on mobile")
	if toggle!=null:
		toggle.pressed.emit()
		await process_frame
		var treasury:Label=ui.advisor_details.find_child("CouncilSettlementTreasury",true,false)
		var yard:Label=ui.advisor_details.find_child("CouncilYardReport",true,false)
		check(treasury!=null and treasury.text.contains("실제 월말 자금") and yard!=null and yard.text.contains("인도 1척"),"Mobile report distinguishes cash and delivered orders")
		check(saver.snapshot(nz)==snapshot,"Reviewing results makes no additional charges or game changes")
	check(nz.advance() and nz.yard_review()["events"].is_empty(),"Events displayed only for the month they occurred")
	ui.free()
	var pacific:=Game.new()
	check(pacific.start("jp",2,["jp","us","uk","au","nl"]),"1941-Pacific report fixture")
	var all_loss := 0
	var last_with_changes: Dictionary = {}
	for month in range(3):
		var ownership_before := pacific._port_watch()
		var own_before := pacific.owned_count()
		check(pacific.advance(),"Real AI month advances")
		var record: Dictionary = pacific.last_settlement_record()
		var result: Dictionary = pacific.port_month_review(record)
		var net := 0
		var region_net := 0
		var correct := not result.is_empty()
		for event: Dictionary in result.get("events",[]):
			correct = correct and event["from"]==ownership_before[event["port"]]["owner"] and event["to"]==pacific.ports[event["port"]]["owner"]
			correct = correct and event.get("relation_before","")==ownership_before[event["port"]]["relation"] and event.get("relation_after","")==pacific.diplomacy.relation(pacific.side,event["to"])

			var loss: bool = event["own"] and event["from"]=="jp"
			all_loss += int(loss)
			if event["own"]:
				net += -1 if loss else 1
			region_net += event["region"]
			if event["captured"]:
				correct = correct and pacific.ai.last_actions.any(func(action): return action["action"]=="capture" and action["port"]==event["port"] and action["side"]==event["to"])
		check(correct and net==pacific.owned_count()-own_before and region_net==result.get("region_after",0)-result.get("region_before",0),"Per-port changes reconcile to the real ownership and coverage deltas")
		if not result.get("events",[]).is_empty():
			last_with_changes = record
	check(all_loss>0 and not last_with_changes.is_empty(),"Real Pacific turns reproduce at least one lost home-side port")
	var preserved: Dictionary = JSON.parse_string(JSON.stringify(saver.snapshot(pacific)))
	var reloaded := Game.new()
	var restore_ok:=saver.restore(reloaded,preserved)
	check(restore_ok and reloaded.port_month_review(reloaded.chronicle[int(last_with_changes["turn"])-2])==pacific.port_month_review(last_with_changes),"Named changes persist across save and reload")
	var older: Dictionary = last_with_changes.duplicate(true)
	older.erase("port_report")
	check(pacific.port_month_review(older).is_empty(),"Old saves do not infer events that were never recorded")
	var legacy_relation:Dictionary=last_with_changes.duplicate(true)
	for event:Dictionary in legacy_relation["port_report"]["events"]:
		event.erase("relation_before");event.erase("relation_after")
	check(pacific.port_month_review(legacy_relation)["events"].all(func(e):return not e.has("relation_before") and not e.has("relation_after")),"Older event logs never fabricate relation evidence")

	var broken: Dictionary = JSON.parse_string(JSON.stringify(last_with_changes))
	broken["port_report"]["events"].append_array([null,{"port":-1,"region":1},{"port":1,"region":100}])
	check(pacific.port_month_review(broken)==pacific.port_month_review(last_with_changes),"Malformed display records do not invent events")
	var chart=Scene.instantiate()
	root.add_child(chart)
	await process_frame
	chart.campaign=pacific
	chart._show_game()
	chart._refresh_campaign()
	check(chart._monthly_port_lines(last_with_changes,3).size()>1,"Current reports show at least one named port instead of only net counts")
	check("\n".join(chart._monthly_port_lines(last_with_changes,3)).contains("새 소유권은 다음 달 정산부터 반영"),"Real captured home-side ports explain the current-before and next-after order")
	check(chart._monthly_port_lines(older,3).is_empty(),"No port-transition explanation is invented for legacy records lacking the actual report")
	var econ = pacific.economy
	var original_flags := [bool(econ.material_storage_balance),bool(econ.surplus_balance)]
	econ.material_storage_balance = true
	econ.surplus_balance = true
	chart._refresh_settlement()
	check(econ.material_storage_note()==econ.SURPLUS_RULE_NOTE and chart.settlement_goods.text.contains(econ.material_storage_note()) and not chart.settlement_goods.text.contains(econ.STORAGE_RULE_NOTE),"Monthly panel displays the same tiered storage rule as the brief")
	econ.surplus_balance = false
	chart._refresh_settlement()
	check(econ.material_storage_note()==econ.STORAGE_RULE_NOTE and chart.settlement_goods.text.contains(econ.STORAGE_RULE_NOTE),"Legacy governed 60 percent wording is used only with that rule")
	econ.material_storage_balance = false
	chart._refresh_settlement()
	check(econ.material_storage_note().is_empty() and not chart.settlement_goods.text.contains(econ.STORAGE_RULE_NOTE),"Existing snapshots with no reduction flags gain no invented rule")
	econ.material_storage_balance = original_flags[0]
	econ.surplus_balance = original_flags[1]
	check(chart._opening_threshold_text("해역 확보",18,25,"개 항구").contains("목표 해역 내 자국·동맹 항구") and chart.goal_label.text.contains("목표 해역 내 자국·동맹 항구"),"Brief and in-game progress both name allied port coverage")

	await _settlement_lookahead(chart,saver)

	var america:=Game.new()
	check(america.start("us",2,["us","jp","au","uk"]),"US combat dropdown fixture")
	america.diplomacy.change("us","au","ally")
	america.diplomacy.change("us","jp","war")
	chart.campaign=america
	var friendly: Dictionary = america.naval.fleets.filter(func(f):return f["side"]=="us")[0]
	var hostile: Array = america.naval.fleets.filter(func(f):return f["side"]=="jp")
	var close_id:int=int(friendly["port"])
	var far_id:int=0
	while america.combat.in_battle_range(close_id,far_id):
		far_id+=1
	for enemy: Dictionary in hostile:
		enemy["port"]=far_id
	hostile[0]["port"]=close_id
	var allies: Array = america.naval.fleets.filter(func(f):return f["side"]=="au")
	allies[0]["port"]=close_id
	chart._refresh_campaign()
	chart._select_value(chart.fleet_choice,int(friendly["id"]))
	chart._fleet_details()
	check(chart.enemy_choice.item_count==1 and chart.enemy_choice.get_item_metadata(0)==hostile[0]["id"],"same-port hostile appears; same-port allies and distant hostiles do not")
	hostile[0]["port"]=far_id
	chart._open_tab(3)
	check(chart.enemy_choice.item_count==0 and chart.enemy_choice.disabled,"no local opponent leaves the list visibly inactive")
	var neighbor: int = int(america.ai.adjacent_ports(close_id)[0])
	hostile[0]["port"]=neighbor
	chart._open_tab(3)
	check(chart.enemy_choice.item_count==1 and not chart.enemy_choice.disabled,"adjacent hostile appears on roster refresh")
	check(chart._opening_threshold_text("자국 항구",8,6,"곳").contains("기준 6곳 이상") and not chart._opening_threshold_text("자국 항구",8,6,"곳").contains("→"),"already-met objective never shows a downward arrow")
	check(chart._opening_threshold_text("자국 항구",3,6,"곳").contains("목표 6곳 이상"),"unmet objective remains visible")
	chart.free()
	var mobile=Scene.instantiate()
	root.add_child(mobile)
	await process_frame
	var wrap:=VBoxContainer.new()
	mobile.add_child(wrap)
	var selector: OptionButton=mobile._roomy_option(wrap,"작전")
	mobile._item(selector,"먼 항구를 잇는 아주 긴 작전 이름의 함대 12345",44)
	mobile._item(selector,"짧은",55)
	var detail: Label=selector.get_meta("selection_detail")
	mobile._select_value(selector,44)
	await process_frame
	check(detail.visible and detail.text==selector.get_item_text(0),"Long selected values are fully readable without widening the mobile panel")
	mobile._select_value(selector,55)
	wrap.size.x=300
	await process_frame
	check(not detail.visible and mobile._selected(selector)==55 and selector.get_popup().max_size.y==340,"Short choices use no extra space and retain a bounded popup")
	mobile._unselect_option(selector)
	check(not detail.visible and mobile._selected(selector)==null,"Empty selection has no stale caption and cannot pass a command ID")
	mobile.free()
	await _check_portrait_navigation()
	print("COUNCIL_FOLLOWUP_CHECKS ",count," failures ",fails)
	quit(1 if fails else 0)


func _check_portrait_navigation() -> void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.min_size=Vector2i.ZERO
	root.size=Vector2i(320,720)
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	await process_frame
	check(ui.campaign.start("jp",2,["jp","us","uk"]),"Portrait navigation fixture loads")
	ui._show_game()
	ui._refresh_campaign()
	var shell:ScrollContainer=ui.get_node("Center")
	for width in [320,390,1280]:
		root.size=Vector2i(width,720)
		await process_frame
		await process_frame
		for tab in range(5):
			ui._open_tab(tab)
			await process_frame
			await process_frame
			check(shell.offset_left==(4.0 if width<540 else 0.0) and shell.get_h_scroll_bar().max_value==shell.get_h_scroll_bar().page,"All tabs fit the touch inset or original desktop width")
	root.size=Vector2i(320,720)
	ui._set_game_page(-1)
	await process_frame
	await process_frame
	shell.get_node("Panel").custom_minimum_size.x=410.0
	await process_frame
	await process_frame
	shell.scroll_horizontal=42
	check(shell.scroll_horizontal>0,"Oversized content reproduces a sideways mobile scroll offset")
	ui._scroll_to_game_map()
	check(shell.scroll_horizontal==0,"Map shortcut cannot leave the portrait layout scrolled sideways")
	shell.scroll_horizontal=42
	ui._open_tab(1)
	await process_frame
	await process_frame
	check(shell.scroll_horizontal==0 and shell.scroll_vertical==0,"Tab navigation clears stale scroll offsets")
	ui._set_game_page(-1)
	ui._toggle_advisors()
	ui._choose_advisor_category("foreign")
	ui._close_council()
	ui._toggle_advisors()
	check(ui.advisor_category=="foreign" and ui.advisor_terms.is_empty(),"Reopening the council restores only the same-turn tab, not a pending approval")
	ui._close_council()
	ui.campaign.turn+=1
	ui._toggle_advisors()
	check(ui.council_last_tab_turn!=ui.campaign.turn and ui.advisor_category!="foreign","New turn opens current business instead of a stale tab")

	ui.free()
