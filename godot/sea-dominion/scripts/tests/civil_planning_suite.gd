extends SceneTree
const Campaign = preload("res://scripts/core/campaign_state.gd")
const Save = preload("res://scripts/save/campaign_save.gd")
const Budget = preload("res://scripts/core/council_budget.gd")
const Scene = preload("res://scenes/main.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(note)

func _run() -> void:
	var g := Campaign.new()
	var saver := Save.new()
	check(g.start("uk",0,["uk","de","us","jp"]),"campaign setup")
	var baseline := saver.snapshot(g)
	baseline["economy"].erase("civil_research")
	check(saver.restore(g,baseline) and g.economy.research.completed.is_empty() and g.economy.research.focus.is_empty(),"old Godot schema restores without civilian changes")
	var profile: Array = g.economy.SPECIALIZATIONS.data[g.side]
	var research = g.economy.research
	check(research.tracks(profile).size()==2 and research.tracks(profile)!=research.tracks(g.economy.SPECIALIZATIONS.data["us"]),"national study choices differ")
	var initial: int = g.economy.gold
	var original: Dictionary = research.quote(g,"market")
	check(not research.choose(g,profile,"industry") and research.choose(g,profile,"market") and not research.choose(g,profile,"food"),"choice limited, permanent and locally valid")
	var accepted: Dictionary = research.quote(g,"market")
	check(accepted["cost"]==ceili(original["cost"]*0.8) and accepted["ready"]==g.turn+2 and g.economy.gold==initial,"quote displays discount without charging")
	check(not research.confirm(g,original) and research.confirm(g,accepted) and not research.confirm(g,accepted) and not research.confirm(g,research.quote(g,"food")) and g.economy.gold==initial-accepted["cost"],"one paid research order; stale, repeat and second choices blocked")
	var pending: Dictionary = JSON.parse_string(JSON.stringify(saver.snapshot(g)))
	var restored := Campaign.new()
	check(saver.restore(restored,pending) and restored.economy.research.queued==research.queued,"research queue survives JSON reload")
	check(g.advance() and research.completed.is_empty() and g.advance() and research.completed==["market"],"research completes once after two turn boundaries")
	var forecast: Dictionary = Budget.forecast(g)
	var expected: int = int(forecast["income"])
	var completed := saver.snapshot(g)
	check(saver.restore(restored,completed) and restored.economy.research.completed==["market"] and restored.economy.research.queued.is_empty(),"completed research survives load")
	restored.economy.research.completed.clear()
	check(expected-int(Budget.forecast(restored)["income"])==3 and g.advance() and g.economy.last_income==expected,"production accounting uses real forecast and monthly cash settlement")
	var corrupt := completed.duplicate(true)
	corrupt["economy"]["civil_research"] = {"completed":["combat","market","market"],"focus":"unlisted","queued":{"id":"food","started":"nan","ready":99}}
	check(saver.restore(restored,corrupt) and restored.economy.research.completed==["market"] and restored.economy.research.queued.is_empty() and restored.economy.research.focus.is_empty(),"invalid optional data cannot create benefit or corrupt legacy data")
	check(g.start("uk",0,["uk","de","us","jp"]),"resource research sandbox")
	g.trade.routes.clear()
	g.trade.cash_reserve = g.economy.gold
	var blocked: Dictionary = g.economy.research.quote(g,"food")
	check(blocked.has("error") and not g.economy.research.confirm(g,blocked),"reserve blocks research before any spend")
	g.trade.cash_reserve = 0
	g.economy.research.completed.assign(["food","industry"])
	check(saver.restore(restored,saver.snapshot(g)),"resource research load")
	restored.economy.research.completed.clear()
	var added: Dictionary = Budget.forecast(g)
	var standard: Dictionary = Budget.forecast(restored)
	check(int(added["resources"]["food"])-int(standard["resources"]["food"])==2 and int(added["resources"]["parts"])-int(standard["resources"]["parts"])==2 and g.advance() and g.economy.resources==added["resources"],"actual material production matches forecast for both completed programs")
	check(g.start("uk",0,["uk","de","us","jp"]),"clean planning sandbox")
	var home: int = int(g.goal["home"])
	var other := -1
	for port in g.ports:
		if port["owner"]==g.side and port["id"]!=home:
			other = int(port["id"])
			break
	g.ports[home]["damage"] = 56
	var picture := saver.snapshot(g)
	var list: Array = Budget.civilian_candidates(g,"repair")
	var commercial: Array = Budget.civilian_candidates(g,"commerce")
	check(saver.snapshot(g)==picture and list.size()==1 and list[0]["quote"]["id"]==home and not commercial.is_empty(),"national rankings find eligible owned ports without writes")
	var base_investment:=Budget.forecast(g)
	for item: Dictionary in commercial:
		var planned:=Budget.forecast(g,{},{"role":"civil_investment","quote":item["quote"]})
		var income:=int(planned["income"])-int(base_investment["income"])
		var upkeep:=int(planned["upkeep"])-int(base_investment["upkeep"])
		check(item["rank"]==income-upkeep and item["cash_effect"]["upkeep"]==upkeep,"national commerce candidates rank by recurring net cash")
	var q: Dictionary = list[0]["quote"]
	var before: int = g.economy.gold
	var parts := int(g.economy.resources["parts"])
	g.trade.cash_reserve = before
	check(not g.government.confirm_civil_investment(g,q) and g.economy.gold==before,"reserve rechecked on confirmation")
	g.trade.cash_reserve = 0
	check(g.government.confirm_civil_investment(g,q) and g.economy.gold==before-int(q["cash"]) and int(g.economy.resources["parts"])==parts-int(q["parts"]) and g.ports[home]["damage"]==31,"actual repair uses same terms, costs and finite reduction")
	check(not g.government.confirm_civil_investment(g,q) and g.government.civil_investment_quote(g,home,"commerce").has("error") and not g.government.civil_investment_quote(g,other,"commerce").has("error"),"same port limited to one action, other ports remain eligible")
	check(g.government.civil_investment_quote(g,home,"defense").has("error") and g.government.civil_investment_quote(g,home,"port").has("error"),"national alternatives only show civilian actions")
	var ui = Scene.instantiate()
	root.add_child(ui)
	await process_frame
	ui.saver.save_path = "user://civil_planning_%d.json" % Time.get_ticks_usec()
	await _layouts(ui)
	await _council_investments(ui,saver)
	print("CIVIL_PLANNING_CHECKS ",checks," failures ",failures)
	quit(1 if failures else 0)

func _layouts(ui) -> void:
	for dimensions in [Vector2i(320,640),Vector2i(360,740),Vector2i(430,740)]:
		root.size = dimensions
		var g = ui.campaign
		check(g.start("uk",0,["uk","de","us","jp"]),"mobile campaign "+str(dimensions))
		ui._show_game()
		ui._refresh_campaign()
		ui.navigation_tabs[1].pressed.emit()
		await process_frame
		await process_frame
		var research: Button = ui.civilian_planning.find_child("CivilianResearchToggle",true,false)
		var investing: Button = ui.civilian_planning.find_child("CivilianInvestmentToggle",true,false)
		var original_gold: int = g.economy.gold
		check(research.is_visible_in_tree() and investing.is_visible_in_tree(),"both planning functions reachable under domestic page "+str(dimensions))
		if ui.civilian_research_body.visible:
			research.pressed.emit()
		research.pressed.emit()
		await process_frame
		var review: Button = ui.civilian_research_body.find_child("ReviewResearch_market",true,false)
		check(review!=null and review.is_visible_in_tree() and review.size.x<=ui.get_viewport_rect().size.x,"research choice visible and fits "+str(dimensions))
		review.pressed.emit()
		await process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("연구비") and g.economy.gold==original_gold,"research requires explicit approval "+str(dimensions))
		ui.civic_review.canceled.emit()
		await process_frame
		check(g.economy.gold==original_gold and g.economy.research.queued.is_empty(),"cancel does not spend resources "+str(dimensions))
		investing.pressed.emit()
		await process_frame
		var filter: Button = ui.civilian_investment_body.find_child("CivilianInvestmentFilter_commerce",true,false)
		filter.pressed.emit()
		await process_frame
		var candidates: Array[Node] = ui.civilian_investment_body.find_children("ReviewInvestment_*","Button",true,false)
		check(not candidates.is_empty() and candidates.size()<=3 and candidates[0].get_global_rect().size.x<=ui.get_viewport_rect().size.x,"national shortlist fits "+str(dimensions))
		candidates[0].pressed.emit()
		await process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("예상 다음 결산 잔액") and g.economy.gold==original_gold,"click previews real forecast and spends nothing "+str(dimensions))
		ui.civic_review.confirmed.emit()
		await process_frame
		check(g.economy.gold<original_gold and g.government.used.size()==1,"one confirmed investment through exact mobile UI "+str(dimensions))

func _council_investments(ui,saver) -> void:
	for dimensions in [Vector2i(360,740),Vector2i(412,740)]:
		root.size=dimensions
		var g:=Campaign.new()
		check(g.start("uk",0,["uk","de","us","jp"]),"council investment campaign")
		var home:int=g.goal["home"]
		g.ports[home]["damage"]=56
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		ui._toggle_advisors()
		await process_frame
		await process_frame
		var toggle:=ui.advisor_details.find_child("CouncilCivilInvestmentToggle",true,false) as Button
		check(toggle!=null,"investment comparison available in council")
		if toggle==null:
			ui._close_council()
			continue
		var original:Dictionary=saver.snapshot(g)
		toggle.pressed.emit()
		await process_frame
		for kind:String in ["commerce","industry","repair"]:
			var filter:=ui.advisor_details.find_child("CouncilCivilKind_"+kind,true,false) as Button
			check(filter!=null,"kind choice "+kind)
			if filter!=null and not filter.disabled:
				filter.pressed.emit()
				await process_frame
			var buttons:Array[Node]=ui.advisor_details.find_children("CouncilCivilCandidate_*","Button",true,false)
			check(not buttons.is_empty() and buttons.size()<=3,"bounded actual candidates "+kind)
		check(saver.snapshot(g)==original,"comparison is read only")
		ui._choose_advisor_category("home")
		await process_frame
		check(ui.advisor_details.find_child("CouncilCivilInvestment",true,false)!=null,"same investment comparison is present in home office")
		var repair:=ui.advisor_details.find_child("CouncilCivilCandidate_%d"%home,true,false) as Button
		check(repair!=null and repair.size.x<=dimensions.x,"actual damaged home choice fits mobile")
		if repair==null:
			ui._close_council()
			continue
		repair.pressed.emit()
		await process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("보류 대비 예상") and ui.civic_review.dialog_text.contains("예비금"),"named debate and exact projected terms require confirmation")
		check(saver.snapshot(g)==original,"opening consultation spends nothing")
		if is_instance_valid(ui.civic_review):
			ui.civic_review.canceled.emit()
		await process_frame
		check(saver.snapshot(g)==original,"cancel is read only")
		repair.pressed.emit()
		await process_frame
		var q:Dictionary=g.government.civil_investment_quote(g,home,"repair")
		var held:=Budget.forecast(g)
		var plan:=Budget.forecast(g,{},{ "role":"civil_investment","quote":q})
		var cash:int=g.economy.gold
		var parts:int=g.economy.resources["parts"]
		# A changed treasury invalidates the old confirmation, without a charge.
		g.economy.gold+=1
		check(not ui._execute_council_civil(q,held,plan,g.turn) and g.economy.gold==cash+1,"stale quote rejected")
		g.economy.gold=cash
		if is_instance_valid(ui.civic_review):
			check(Rect2i(Vector2i.ZERO,dimensions).has_point(Vector2i(ui.civic_review.size)-Vector2i.ONE),"confirmation fits mobile viewport")
			ui.civic_review.confirmed.emit()
		await process_frame
		check(g.economy.gold==cash-int(q["cash"]) and g.economy.resources["parts"]==parts-int(q["parts"]) and g.ports[home]["damage"]==31,"only confirmed repair executes once")
		check(not ui._execute_council_civil(q,held,plan,g.turn),"second execution rejected")
		var receipt:Dictionary=g.council_dispatches.back() if not g.council_dispatches.is_empty() else {}
		check(receipt.get("review",{}).get("port")==home and receipt.get("review",{}).get("goal_checked",false),"actual decision and national goal receipt")
		for key:String in ["steel","food","oil","parts"]:
			check(receipt.get("review",{}).get("projected_"+key)==plan["resources"][key],"exact decision forecast "+key)
		check(ui.advisor_details.find_child("CouncilLatestReceipt",true,false)!=null,"receipt is shown near top")
		check(g.advance(),"month settles")
		var restored:=Campaign.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.last_council_dispatches()==g.last_council_dispatches(),"settled receipt survives reload")
		ui._close_council()
		ui.campaign=restored
		ui._refresh_campaign()
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		await process_frame
		var report:=ui.advisor_details.find_child("CouncilSettledMaterials",true,false) as Label
		check(report!=null and report.text.contains("철강") and report.text.contains("식량"),"next council shows actual four-material settlement")
		ui._close_council()
