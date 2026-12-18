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
		check(cost_stat!=null and cost_stat.text.contains("약 20턴"),"Payback reflects the verified 120 cost and six monthly income")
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
	print("CAPITAL_COUNCIL_CHECKS ",count," failures ",fails)
	quit(1 if fails else 0)
