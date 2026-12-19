extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Scene=preload("res://scenes/main.tscn")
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
	assert(g.start(side,0,Game.GOALS.data.keys()))
	Historic.apply_resources(g)
	return g
func _row(bundle:Dictionary,key:String) -> Dictionary:
	for r:Dictionary in bundle.get("rows",[]):
		if r["key"]==key:
			return r
	return {}
func _run() -> void:
	var saver:=Save.new()
	for spec in [["uk",0,["uk","de","fr","it","no","nl","pl","us"],3,40],
			["jp",2,["jp","us","uk","au","cn","nl","nz"],4,60],
			["us",2,["jp","us","uk","au","cn","nl","nz"],4,60]]:
		var held:=Game.new()
		var developed:=Game.new()
		for state in [held,developed]:
			check(state.start(spec[0],spec[1],spec[2]),"recurring investment fixture "+str(spec[0]))
			Historic.apply_resources(state)
		var reviewed:=Budget.capital_options(developed)
		var effect:Dictionary=_row(reviewed,"commerce")["cash_effect"]
		check(effect=={"income":6,"upkeep":spec[3],"net":6-int(spec[3]),"payback":spec[4]},"net payback fixture "+str(spec[0]))
		var before_cash:int=developed.economy.gold
		check(developed.government.invest(developed,reviewed["home"],"commerce") and developed.economy.gold==before_cash-120,"actual fixed development cost "+str(spec[0]))
		check(held.advance() and developed.advance() and developed.economy.last_income-held.economy.last_income==effect["income"] and developed.economy.last_upkeep-held.economy.last_upkeep==effect["upkeep"],"actual recurring settlement matches forecast "+str(spec[0]))
	check(Budget.recurring_cash_effect({"income":10,"upkeep":4},{"income":12,"upkeep":6},120)["payback"]==0,"no fictional payback at zero net gain")
	for side:String in ["nz","tr","uk","us","jp","pl","nl"]:
		var g=open(side)
		var initial:=saver.snapshot(g)
		var baseline:=Budget.forecast(g)
		var bundle:=Budget.capital_options(g,baseline)
		check(_row(bundle,"hold")["month"]==baseline,"Hold uses actual regular settlement "+side)
		check(saver.snapshot(g)==initial,"Four options do not mutate game "+side)
		var yard:Dictionary=bundle["yard"]
		var pair:=_row(bundle,"both")
		if yard.is_empty() or pair.is_empty() or pair["month"].is_empty():
			continue
		var home:int=bundle["home"]
		check(_row(bundle,"yard")["extra_income"]==0 and _row(bundle,"commerce")["extra_income"]==6,"Development adds visible monthly taxes; queued construction does not "+side)
		var ok:bool
		if yard["held"]:
			ok = g.naval.order_repeat(yard["id"],side,home,1939,g.turn,g.ports,g.economy)
		else:
			ok = g.naval.order_ship(yard["id"],side,home,1939,g.turn,g.ports,g.economy)
		check(ok and g.economy.develop(g.ports[home],"commerce"),"Actual selected yard and development both execute "+side)
		check(g.economy.gold==pair["cash_now"] and g.economy.resources["steel"]==pair["steel_now"],"Immediate capital balances match engine "+side)
		check(g.advance() and g.economy.gold==pair["month"]["cash_due"] and g.economy.resources==pair["month"]["resources"],"Actual next-month settlement matches combined estimate "+side)
		print("CASE ",side," ",yard["id"]," ",pair["cash_now"]," ",pair["month"]["cash_due"])
	var nz=open("nz")
	var plans:=Budget.capital_options(nz)
	var both:=_row(plans,"both")
	var total:int=both["cost"]
	check(plans["guidance"]["action"]=="both","Healthy start can protect reserves while spending on both")
	nz.economy.gold=185
	var one:=Budget.capital_options(nz)
	check(one["guidance"]=={"action":"either","hold_reason":"","both_reason":"reserve_now"},"Competing orders can each be safe but not together")
	nz.economy.gold=150
	check(Budget.capital_options(nz)["guidance"]=={"action":"yard","hold_reason":"","both_reason":"cash"},"Low cash identifies the affordable, reserve-safe action")
	nz.trade.cash_reserve=100
	check(Budget.capital_options(nz)["guidance"]["action"]=="hold_choice","Raised trading reserve can make both purchases inadvisable")
	nz.trade.cash_reserve=0
	nz.economy.gold=40
	check(Budget.capital_options(nz)["guidance"]=={"action":"hold_floor","hold_reason":"reserve_now","both_reason":"missing"},"No-spend option can be too thin today despite positive settlement")
	var constrained:=Budget.capital_staff_positions(Budget.capital_options(nz))
	check(constrained.values().all(func(view):return view["key"]=="hold"),"Offices agree when no safe order exists instead of inventing conflict")
	var neither := Budget.capital_reserve_guidance([
		{"key":"hold","cash_now":120,"reserve_gap":0,"month_gap":0,"month":{"cash_due":125}},
		{"key":"both","cash_now":65,"reserve_gap":0,"month_gap":10,"month":{"cash_due":35}}])
	check(neither["action"]=="hold_choice" and neither["both_reason"]=="reserve_month","Month-end gap is independently identified")
	nz.economy.gold=total+5
	var reserve:=_row(Budget.capital_options(nz),"both")
	check(reserve["cash_now"]==5 and reserve["reserve_gap"]==40 and not reserve["month"].is_empty(),"Advisory buffer does not forbid a payable action")
	nz.economy.gold=total-1
	var low:=_row(Budget.capital_options(nz),"both")
	check(low["cash_now"]==-1 and low["month"].is_empty(),"Can't spend next month's receipts today")
	nz.economy.gold=270
	nz.government.used[str(int(nz.goal["home"]))]=nz.turn
	var used:=Budget.capital_options(nz)
	check(_row(used,"both").is_empty() and _row(used,"commerce").is_empty() and not _row(used,"yard").is_empty(),"Can't count a second same-turn development")
	nz.ports[int(nz.goal["home"])]["owner"]="neutral"
	check(Budget.capital_options(nz).is_empty(),"Foreign shipyard cannot be used in paired plan")

	var us=open("us")
	var us_home:int=us.goal["home"]
	var carrier:String=us.naval.repeat_identity("usEnterprise") if us.naval.ships.has("usEnterprise") else "usEnterprise"
	var selected := Budget.capital_options(us,{},carrier)
	var alternative:Dictionary=selected["alternate"]
	check(selected["yard"]["id"]==carrier and not alternative.is_empty(),"Player can compare an expensive real carrier instead of the default")
	var cheap:Dictionary=alternative["ship"]
	check(alternative["saved"]==105 and alternative["due_delta"]==-2 and alternative["cash_now"]==105,"Alternative clearly identifies savings and earlier delivery")
	check(int(_row(selected,"both")["reserve_gap"])==45 and alternative["cash_due"]>=45,"Only the replacement protects budget at both times")
	var positions:=Budget.capital_staff_positions(selected)
	check(positions["shipyard"]["key"]=="yard" and positions["finance"]["key"]=="hold" and positions["administration"]["key"]=="alternate","Offices disagree on a realistic carrier and port budget")
	check(positions["administration"]["cash_now"]==alternative["cash_now"] and positions["administration"]["month"]==alternative["cash_due"],"Staff quote uses exact alternative forecast")
	var before_change:=saver.snapshot(us)
	Budget.capital_options(us,{},carrier)
	check(before_change==saver.snapshot(us),"Alternative search is read-only")
	us.economy.resources["steel"]=12
	var steel:=Budget.capital_options(us,{},carrier)
	check(steel["guidance"]["both_reason"]=="steel" and not steel["alternate"].is_empty(),"Steel shortage is distinguished from cash and cheaper build is still possible")
	us.economy.resources["steel"]=4
	check(Budget.capital_options(us,{},carrier)["alternate"].is_empty(),"No replacement is shown when real steel is insufficient")
	us.economy.resources["steel"]=120
	us.economy.gold=400
	check(Budget.capital_options(us,{},carrier)["alternate"].is_empty(),"No replacement recommendation when selected plan meets reserve")
	check(Budget.capital_staff_positions(Budget.capital_options(us,{},carrier))["administration"]["key"]=="both","Domestic recommendation changes when both orders fit")
	us.economy.gold=270
	var actual:=Budget.capital_options(us,{},carrier)["alternate"] as Dictionary
	var item:Dictionary=actual["ship"]
	var built:bool=us.naval.order_repeat(item["id"],"us",us_home,1939,us.turn,us.ports,us.economy) if item["held"] else us.naval.order_ship(item["id"],"us",us_home,1939,us.turn,us.ports,us.economy)
	check(built and us.economy.develop(us.ports[us_home],"commerce") and us.economy.gold==actual["cash_now"],"Alternative plus development matches actual immediate charge")
	check(us.advance() and us.economy.gold==actual["cash_due"],"Alternative month end matches actual settled result")
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	root.size=Vector2i(360,740)
	ui.campaign=open("nz")
	ui._show_game()
	ui._refresh_campaign()
	var before:=saver.snapshot(ui.campaign)
	ui._toggle_advisors()
	ui._choose_advisor_category("priority")
	await process_frame
	var button:Button=ui.advisor_details.find_child("OpenCapitalReview",true,false)
	check(is_instance_valid(button) and button.is_visible_in_tree(),"Mobile capital choice is discoverable in normal council")
	check(ui.advisor_details.find_child("CapitalReview",true,false)==null,"Capital review is collapsed by default")
	if is_instance_valid(button):
		button.pressed.emit()
		await process_frame
		check(ui.advisor_details.find_child("Capital_both",true,false)!=null and ui.advisor_details.find_child("Capital_hold",true,false)!=null,"Mobile expands hold and combined choices")
		check(before==saver.snapshot(ui.campaign),"Mobile preview does not spend, queue, or update save")
		var hint:Label=ui.advisor_details.find_child("CapitalReserveGuidance",true,false)
		check(hint!=null and hint.text.contains("예비금을 지킬 수"),"Mobile summary explains the reserve condition")
		var cost_stat:Label=ui.advisor_details.find_child("CapitalCommercePayback",true,false)
		var local_base:=Budget.forecast(ui.campaign)
		var local_options:=Budget.capital_options(ui.campaign,local_base)
		var commerce_row:=_row(local_options,"commerce")
		var local_plan:Dictionary=commerce_row["month"]
		var net:int=int(local_plan["income"])-int(local_base["income"])-int(local_plan["upkeep"])+int(local_base["upkeep"])
		var local_turns:=ceili(int(commerce_row["cost"])/float(net))
		check(net>0 and cost_stat!=null and cost_stat.text.contains("약 %d턴"%local_turns),"Mobile payback uses net recurring cash")
		var effect_stat:Label=ui.advisor_details.find_child("CapitalInvestmentCashEffect",true,false)
		check(effect_stat!=null and effect_stat.text.contains("운영비") and effect_stat.text.contains("순증 %+d백만"%net),"Mobile comparison distinguishes gross, overhead and net")
		var again:Button=ui.advisor_details.find_child("OpenCapitalReview",true,false)
		check(again!=null,"Mobile collapse remains reachable")
		if again!=null:
			again.pressed.emit()
			await process_frame
			check(ui.advisor_details.find_child("CapitalReview",true,false)==null,"Mobile collapse releases the space")
		var unfold:Button=ui.advisor_details.find_child("OpenCapitalReview",true,false)
		if unfold!=null:
			unfold.pressed.emit()
			await process_frame
		var yard_review:Button=ui.advisor_details.find_child("CapitalYardReview",true,false)
		check(yard_review!=null and ui.advisor_details.find_child("CapitalCommerceDebate",true,false)!=null,"The preview leads to the existing review options")
		if yard_review!=null:
			yard_review.pressed.emit()
			await process_frame
			check(is_instance_valid(ui.spending_confirmation) and ui.spending_confirmation.visible,"Yard shortcut opens existing price confirmation")
			check(before==saver.snapshot(ui.campaign),"Opening confirmation does not spend")
			if is_instance_valid(ui.spending_confirmation):
				ui.spending_confirmation.canceled.emit()
				await process_frame
				check(not is_instance_valid(ui.spending_confirmation) and before==saver.snapshot(ui.campaign),"Cancellation leaves treasury and queue unchanged")
	ui.queue_free()
	await process_frame
	var us_ui=Scene.instantiate()
	root.add_child(us_ui)
	await process_frame
	root.size=Vector2i(360,740)
	us_ui.campaign=open("us")
	us_ui._show_game()
	us_ui._refresh_campaign()
	us_ui._toggle_advisors()
	us_ui._choose_advisor_category("priority")
	await process_frame
	var opener:Button=us_ui.advisor_details.find_child("OpenCapitalReview",true,false)
	check(opener!=null,"Mobile comparison can reopen in a different country")
	if opener!=null:
		opener.pressed.emit()
		await process_frame
		var choice:OptionButton=us_ui.advisor_details.find_child("CapitalBuildChoice",true,false)
		check(choice!=null and choice.item_count>=2,"Mobile offers real build candidates")
		if choice!=null and us_ui._select_value(choice,carrier):
			choice.item_selected.emit(choice.selected)
			await process_frame
			var voices:Button=us_ui.advisor_details.find_child("CapitalStaffDebateToggle",true,false)
			check(voices!=null and us_ui.advisor_details.find_child("CapitalStaffDebate",true,false)==null,"Staff exchange is opt-in on narrow displays")
			if voices!=null:
				var untouched:=saver.snapshot(us_ui.campaign)
				voices.pressed.emit()
				await process_frame
				var finance_focus:Button=us_ui.advisor_details.find_child("CapitalStaffFocus_finance",true,false)
				var domestic_focus:Button=us_ui.advisor_details.find_child("CapitalStaffFocus_administration",true,false)
				check(finance_focus!=null and domestic_focus!=null and finance_focus.text!=domestic_focus.text,"Mobile debate presents incompatible advice")
				if domestic_focus!=null:
					domestic_focus.pressed.emit()
					await process_frame
					var adopted:Label=us_ui.advisor_details.find_child("CapitalStaffSelectedPlan",true,false)
					var rebuttal=us_ui.advisor_details.find_child("CapitalStaffRebuttal",true,false)
					check(adopted!=null and adopted.text.contains("대안 함정") and rebuttal!=null,"Choosing a staff focus shows its figures and a different office replies")
					check(untouched==saver.snapshot(us_ui.campaign),"Staff dialogue and response do not spend or modify saves")
					var build:Button=us_ui.advisor_details.find_child("CapitalStaffQuote_build",true,false)
					var market:Button=us_ui.advisor_details.find_child("CapitalStaffQuote_commerce",true,false)
					check(build!=null and market!=null and market.text.contains(us_ui._port_name(us_home)),"Combined recommendation exposes each exact order separately")
					check(us_ui.advisor_details.find_child("CapitalStaffCostOfChoice",true,false)!=null,"Decision shows what it costs compared with waiting")
					var contract := Budget.capital_staff_review(Budget.capital_options(us_ui.campaign,{},carrier),"administration","build")
					check(contract.get("hull","")==cheap["id"] and contract.get("cost",0)==45,"Staff build points to the locally verified replacement rather than the carrier")
					check(Budget.capital_staff_review(Budget.capital_options(us_ui.campaign,{},carrier),"finance","build").is_empty(),"Holding cannot open a spending quote")
					if market!=null:
						us_ui.campaign.economy.gold-=1
						market.pressed.emit()
						await process_frame
						check(not is_instance_valid(us_ui.spending_confirmation),"Changed balance does not open the previous staff quote")
						us_ui.campaign.economy.gold+=1
						us_ui._choose_capital_hull(carrier)
						await process_frame

			var alt_button:Button=us_ui.advisor_details.find_child("CapitalAlternativeReview",true,false)
			check(alt_button!=null and alt_button.is_visible_in_tree(),"Mobile surfaces the reserve-safe replacement for the selected carrier")
			if alt_button!=null:
				us_ui.campaign.economy.gold=160
				alt_button.pressed.emit()
				await process_frame
				check(not is_instance_valid(us_ui.spending_confirmation) and us_ui.campaign.naval.construction.is_empty(),"Stale replacement cannot open a spending quote")
				us_ui.campaign.economy.gold=270
				us_ui._choose_capital_hull(carrier)
				await process_frame
				alt_button=us_ui.advisor_details.find_child("CapitalAlternativeReview",true,false)
				var unchanged:=saver.snapshot(us_ui.campaign)
				if alt_button!=null:
					alt_button.pressed.emit()
					await process_frame
					check(is_instance_valid(us_ui.spending_confirmation) and us_ui.spending_confirmation.visible and us_ui.spending_confirmation.dialog_text.contains("45백만"),"Alternative opens the normal quote at its own price")
					check(saver.snapshot(us_ui.campaign)==unchanged,"Alternative confirmation does not spend")
					if is_instance_valid(us_ui.spending_confirmation):
						us_ui.spending_confirmation.canceled.emit()
		else:
			check(false,"Selected carrier is discoverable in mobile picker")
	us_ui._set_game_page(-1)
	if us_ui.advisor_dialog.visible:
		us_ui._close_council()
	us_ui._toggle_advisors()
	us_ui._choose_advisor_category("priority")
	await process_frame
	if not us_ui.regular_capital_open:
		us_ui._toggle_capital_review()
	if not us_ui.capital_debate_open:
		us_ui._toggle_capital_debate()
	us_ui._choose_capital_hull(carrier)
	us_ui._select_capital_staff_focus("administration")
	await process_frame
	var before_market:=saver.snapshot(us_ui.campaign)
	var exact_market:Button=us_ui.advisor_details.find_child("CapitalStaffQuote_commerce",true,false)
	check(exact_market!=null,"The commercial review remains discoverable after revisiting the council")
	if exact_market!=null:
		exact_market.pressed.emit()
		await process_frame
		check(is_instance_valid(us_ui.spending_confirmation) and us_ui.spending_confirmation.dialog_text.contains(us_ui._port_name(us_home)) and us_ui.spending_confirmation.dialog_text.contains("%d백만" % int(Budget.capital_options(us_ui.campaign)["commerce_cost"])),"Commercial quote opens at the compared home port with the exact price")
		check(before_market==saver.snapshot(us_ui.campaign),"Opening the commercial quote leaves the model untouched")
		if is_instance_valid(us_ui.spending_confirmation):
			us_ui.spending_confirmation.canceled.emit()
			await process_frame
			check(before_market==saver.snapshot(us_ui.campaign),"Canceling a direct staff hand-off leaves both orders unexecuted")
	print("CAPITAL_COUNCIL_CHECKS ",count," failures ",fails)
	quit(1 if fails else 0)
