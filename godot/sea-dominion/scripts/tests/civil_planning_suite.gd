extends SceneTree
const Campaign = preload("res://scripts/core/campaign_state.gd")
const Save = preload("res://scripts/save/campaign_save.gd")
const Budget = preload("res://scripts/core/council_budget.gd")
const Historic = preload("res://scripts/core/historic_opening.gd")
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
	_council_growth_outcomes(saver)
	_policy_matrix(saver)
	_policy_followup(saver)
	await _policy_layouts(ui,saver)
	_national_program_matrix(saver)
	await _national_program_layout(ui,saver)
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
		var slot := "port:%d:administrator"%home
		var original_person := ""
		var financial_person := ""
		for person: Dictionary in g.government.ROSTER.data["people"]:
			if person["side"]=="uk" and g.government.post_field(g,slot,str(person["en"])):
				original_person = str(person["en"])
				break
		for person: Dictionary in g.government.ROSTER.data["people"]:
			if person["side"]=="uk" and g.government.assign(g,str(person["en"]),"finance"):
				financial_person = str(person["en"])
				break
		check(not original_person.is_empty() and not financial_person.is_empty(),"real named port and financial appointment")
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
		check(repair!=null and repair.size.x<=dimensions.x and repair.text.contains(str(g.government.person_entry(original_person,g.side,g.current_date()[0])["name"])),"actual damaged home choice with appointed official fits mobile")
		if repair==null:
			ui._close_council()
			continue
		repair.pressed.emit()
		await process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("보류 대비 예상") and ui.civic_review.dialog_text.contains("예비금"),"named debate and exact projected terms require confirmation")
		check(ui.civic_review.dialog_text.contains(str(g.government.person_entry(original_person,g.side,g.current_date()[0])["name"])) and ui.civic_review.dialog_text.contains(str(g.government.person_entry(financial_person,g.side,g.current_date()[0])["name"])),"consultation identifies both actual officials")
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
		var authors := {"person":original_person,"finance":financial_person}
		# A replaced official also invalidates the old discussion, even with unchanged terms.
		g.government.field_postings.erase(slot)
		check(not ui._execute_council_civil(q,held,plan,g.turn,authors) and g.economy.gold==cash,"personnel change requires review again")
		g.government.field_postings[slot]=original_person
		# A changed treasury invalidates the old confirmation, without a charge.
		g.economy.gold+=1
		check(not ui._execute_council_civil(q,held,plan,g.turn,authors) and g.economy.gold==cash+1,"stale quote rejected")
		g.economy.gold=cash
		if is_instance_valid(ui.civic_review):
			check(Rect2i(Vector2i.ZERO,dimensions).has_point(Vector2i(ui.civic_review.size)-Vector2i.ONE),"confirmation fits mobile viewport")
			ui.civic_review.confirmed.emit()
		await process_frame
		check(g.economy.gold==cash-int(q["cash"]) and g.economy.resources["parts"]==parts-int(q["parts"]) and g.ports[home]["damage"]==31,"only confirmed repair executes once")
		check(not ui._execute_council_civil(q,held,plan,g.turn,authors),"second execution rejected")
		var receipt:Dictionary=g.council_dispatches.back() if not g.council_dispatches.is_empty() else {}
		check(receipt.get("review",{}).get("port")==home and receipt.get("review",{}).get("goal_checked",false),"actual decision and national goal receipt")
		for key:String in ["steel","food","oil","parts"]:
			check(receipt.get("review",{}).get("projected_"+key)==plan["resources"][key],"exact decision forecast "+key)
		check(ui.advisor_details.find_child("CouncilLatestReceipt",true,false)!=null,"receipt is shown near top")
		check(receipt["review"]["advice"]["person"]==original_person and receipt["review"]["advice"]["finance"]==financial_person,"receipt binds exact recommendation and consultation")
		var pending := Campaign.new()
		check(saver.restore(pending,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and pending.council_dispatches==g.council_dispatches,"pending civilian advice survives save")
		var corrupt: Dictionary=saver.snapshot(pending)
		var invalid: Dictionary=corrupt["council_dispatches"].back()["review"]["advice"]
		invalid.merge({"actual":31,"retained":true,"outcome":"met"})
		var rejected:=Campaign.new()
		check(saver.restore(rejected,corrupt) and not rejected.council_dispatches.back()["review"]["advice"].has("outcome"),"cannot preload a current-month evaluation")
		# A later event may damage the facility or transfer ownership before monthly review.
		for state: String in ["partial","missed","lost"]:
			var altered:=Campaign.new()
			check(saver.restore(altered,saver.snapshot(pending)),"independent consequence fixture")
			altered.ports[home]["damage"]=45 if state=="partial" else 56
			if state=="lost":
				altered.ports[home]["owner"]="de"
			altered._settle_council_civil()
			var outcome: Dictionary=altered.council_dispatches.back()["review"]["advice"]
			check(outcome["outcome"]==("partial" if state=="partial" else "missed") and outcome["retained"]==(state!="lost"),"exact result after changed facility or title "+state)
			altered._settle_council_civil()
			check(altered.council_dispatches.back()["review"]["advice"]==outcome,"settlement cannot score twice")
		g.government.field_postings.erase(slot)
		var successor := ""
		g.government.posting_turns.erase(slot)
		for person: Dictionary in g.government.ROSTER.data["people"]:
			if person["side"]=="uk" and person["en"]!=original_person and g.government.post_field(g,slot,str(person["en"])):
				successor=str(person["en"])
				break
		check(not successor.is_empty() and g.advance(),"month settles after genuine replacement")
		check(g.council_advice_record(original_person,"administration")=={"last":"met","score":1} and g.council_advice_record(successor,"administration")=={"last":"","score":0} and g.council_advice_record(financial_person,"finance")=={"last":"","score":0},"actual results belong only to original responsible official")
		var archived := Campaign.new()
		check(saver.restore(archived,saver.snapshot(g)),"settled outcome restore")
		var result_row:Dictionary=archived.council_dispatches.back()
		archived._archive_council_advice(result_row)
		archived.council_dispatches.clear()
		var durable:=Campaign.new()
		check(saver.restore(durable,saver.snapshot(archived)) and durable.council_advice_record(original_person,"administration")=={"last":"met","score":1},"archived trust survives report expiry and save")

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
		var actual_report:=ui.advisor_details.find_child("CouncilCivilActualOutcome",true,false) as Label
		check(actual_report!=null and actual_report.text.contains("목표 유지") and actual_report.text.contains("31%"),"next council actual retained investment shown")
		ui._close_council()

func _council_growth_outcomes(saver) -> void:
	for kind: String in ["commerce","industry"]:
		var g:=Campaign.new()
		check(g.start("uk",0,["uk","de","us","jp"]),"growth campaign "+kind)
		var home:int=g.goal["home"]
		g.ports[home][kind]=2
		var q:Dictionary=g.government.civil_investment_quote(g,home,kind)
		var before:Dictionary=g.monthly_snapshot()
		check(g.government.confirm_civil_investment(g,q),"actual growth order "+kind)
		g.record_council_dispatch("growth","confirmed",before,{"expected":"2 to 3","role":"administration","port":home,"advice":{"kind":"investment","investment":kind,"person":"","finance":"","port":home,"was":2,"target":3}})
		check(g.advance() and g.last_council_dispatches()[0]["review"]["advice"]["outcome"]=="met","actual month-end retained growth "+kind)
		check(g.council_advice_record("","administration")=={"last":"","score":0},"vacant position never receives trust")
		var restored:=Campaign.new()
		check(saver.restore(restored,saver.snapshot(g)) and restored.last_council_dispatches()==g.last_council_dispatches(),"vacant growth result roundtrips")

func _policy_matrix(saver) -> void:
	for nation: String in ["uk","jp","us","nz","ro"]:
		var g:=Campaign.new()
		check(g.start(nation,2,Campaign.GOALS.data.keys()),"ordinary policy opening "+nation)
		Historic.apply_resources(g,true)
		var original:Dictionary=saver.snapshot(g)
		var balanced:=Budget.forecast(g)
		var industry:=Budget.forecast(g,{},{"role":"economic_policy","policy":"industry"})
		var security:=Budget.forecast(g,{},{"role":"economic_policy","policy":"security"})
		var trade:=Budget.forecast(g,{},{"role":"economic_policy","policy":"trade"})
		check(saver.snapshot(g)==original and g.economy.policy_tradeoffs,"all policies are read-only forecasts "+nation)
		check(industry["upkeep"]>balanced["upkeep"] and int(industry["resources"]["steel"])>=int(balanced["resources"]["steel"]) and industry["cash_due"]<balanced["cash_due"],"industry pays operating cost "+nation)
		check(security["resources"]["food"]>=balanced["resources"]["food"] and security["resources"]["steel"]<=balanced["resources"]["steel"] and security["upkeep"]>balanced["upkeep"],"security real food and steel tradeoff "+nation)
		check(trade["income"]>balanced["income"] and trade["resources"]["steel"]<=balanced["resources"]["steel"] and trade["resources"]["parts"]<=balanced["resources"]["parts"],"commercial port return and opportunity cost "+nation)
		for choice: String in ["industry","security","trade"]:
			var run:=Campaign.new()
			check(saver.restore(run,original),"policy fixture restore "+nation+choice)
			var q:=Budget.economic_policy_quote(run,choice)
			var before:Dictionary=saver.snapshot(run)
			check(not q.is_empty() and saver.snapshot(run)==before,"policy quote is exact and non-mutating")
			run.economy.gold+=1
			check(not Budget.confirm_economic_policy(run,q),"changed treasury invalidates quote")
			run.economy.gold-=1
			check(Budget.confirm_economic_policy(run,q) and run.economy.gold==int(before["economy"]["gold"]) and run.economy.resources==before["economy"]["resources"],"explicit policy confirmation no upfront spend")
			check(not Budget.confirm_economic_policy(run,q) and Budget.economic_policy_quote(run,"balanced").is_empty(),"same month cannot switch twice")
			var restored:=Campaign.new()
			check(saver.restore(restored,saver.snapshot(run)) and restored.economy.policy==choice and restored.economy.policy_tradeoffs and Budget.economic_policy_quote(restored,"balanced").is_empty(),"saved monthly decision and rule survive")
			check(restored.advance() and restored.economy.gold==q["after"]["cash_due"] and restored.economy.resources==q["after"]["resources"],"real month matches exact selected forecast "+nation+choice)
			check(restored.last_settlement_record()["economic_policy"]["policy"]==choice and not Budget.economic_policy_quote(restored,"balanced").is_empty(),"actual monthly result and next month's new choice")
			check(restored.economic_policy_followup()["actual"]==q["after"]["policy_effect"],"direct effect matches measured policy estimate "+nation+choice)
			for key: String in ["steel","food","oil","parts"]:
				check(int(q["after"]["policy_effect"][key])==int(q["after"]["production_delta"][key])-int(balanced["production_delta"][key]),"direct storage effect equals balanced counterfactual "+key)
		var old:Dictionary=original.duplicate(true)
		old["economy"].erase("policy_tradeoffs")
		var legacy:=Campaign.new()
		check(saver.restore(legacy,old) and not legacy.economy.policy_tradeoffs and Budget.economic_policy_quote(legacy,"trade").is_empty(),"older save keeps existing rules "+nation)
		legacy.economy.policy="trade"
		check(Budget.forecast(legacy)==balanced,"legacy trade formula unchanged "+nation)

func _policy_followup(saver) -> void:
	var g:=Campaign.new()
	check(g.start("uk",2,Campaign.GOALS.data.keys()),"policy followup campaign")
	Historic.apply_resources(g,true)
	var roster: Array[String]=[]
	for row: Dictionary in g.government.ROSTER.data["people"]:
		if row["side"]==g.side and not g.government.person_entry(str(row["en"]),g.side,g.current_date()[0]).is_empty():
			roster.append(str(row["en"]))
			if roster.size()==2: break
	check(roster.size()==2,"real named officers available")
	if roster.size()!=2:return
	g.government.appointments["finance"]=roster[0]
	g.trade.cash_reserve=1000
	var q:=Budget.economic_policy_quote(g,"trade")
	check(q.get("recommendation",{}).get("choice")=="trade","reserve shortage produces actual trade recommendation")
	check(Budget.confirm_economic_policy(g,q),"accept measured recommendation")
	var pending: Dictionary=saver.snapshot(g)
	var forged: Dictionary=pending.duplicate(true)
	var forged_advice: Dictionary=forged["council_dispatches"].back()["review"]["advice"]
	forged_advice.merge({"actual":forged_advice["target"],"outcome":"met"})
	var forged_run:=Campaign.new()
	check(saver.restore(forged_run,forged) and not forged_run.council_dispatches.back()["review"]["advice"].has("outcome"),"current month cannot preload an adviser outcome")
	for mode: String in ["met","missed"]:
		var altered:=Campaign.new()
		check(saver.restore(altered,pending),"policy pending restore "+mode)
		altered.government.appointments["finance"]=roster[1]
		if mode=="missed":
			# Later commercial-port damage/ownership removes the policy benefit.
			for port: Dictionary in altered.ports:
				if port["owner"]==altered.side and (port["kind"]=="무역항" or int(port["commerce"])>=3):
					port["owner"]="de"
		check(altered.advance(),"actual policy settlement "+mode)
		var f: Dictionary=altered.economic_policy_followup()
		check(f.get("advice",{}).get("outcome")==mode,"original recommendation measured against real direct effect "+mode)
		check(altered.council_advice_record(roster[0],"finance")["last"]==mode and altered.council_advice_record(roster[1],"finance")["last"]=="","replacement receives no original credit "+mode)
		var restored:=Campaign.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(altered)))) and restored.economic_policy_followup()==f,"measured followup save roundtrip "+mode)
		var previous: Dictionary=restored.last_council_dispatches().back()
		restored._archive_council_advice(previous)
		restored.council_dispatches.clear()
		check(restored.council_advice_record(roster[0],"finance")["last"]==mode,"original trust survives archived detail "+mode)
	var no_credit:=Campaign.new()
	check(saver.restore(no_credit,pending),"untracked fixture restore")
	var old: Dictionary=saver.snapshot(no_credit)
	old["council_dispatches"].back()["review"].erase("advice")
	check(saver.restore(no_credit,old) and no_credit.advance() and no_credit.council_advice_record(roster[0],"finance")["last"]=="","player choice without recommendation earns no score")

func _policy_layouts(ui,saver) -> void:
	for dimensions: Vector2i in [Vector2i(360,740),Vector2i(412,740),Vector2i(1280,800)]:
		root.size=dimensions
		var g:=Campaign.new()
		check(g.start("uk",2,Campaign.GOALS.data.keys()),"ordinary UI policy scenario")
		Historic.apply_resources(g,true)
		ui.campaign=g
		ui.playtest_session=false
		ui._show_game()
		ui._refresh_campaign()
		ui._toggle_advisors()
		await process_frame
		await process_frame
		var toggle:=ui.advisor_details.find_child("CouncilEconomicPolicyToggle",true,false) as Button
		check(toggle!=null,"policy reachable in priority council")
		if toggle==null:
			ui._close_council()
			continue
		toggle.pressed.emit()
		await process_frame
		var panel:=ui.advisor_details.find_child("CouncilEconomicPolicy",true,false) as Control
		var choices:=panel.find_children("CouncilEconomicPolicy_*","Button",true,false)
		check(choices.size()==4 and choices.all(func(b):return b.size.x<=dimensions.x),"all four policies readable in viewport")
		var b:=panel.find_child("CouncilEconomicPolicy_trade",true,false) as Button
		var initial:Dictionary=saver.snapshot(g)
		b.pressed.emit()
		await process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("국가 특성") and ui.civic_review.dialog_text.contains("현재 정책 대비"),"named consultation and comparison")
		check(saver.snapshot(g)==initial,"preview no mutation")
		ui.civic_review.canceled.emit()
		await process_frame
		check(saver.snapshot(g)==initial,"cancel no mutation")
		b.pressed.emit()
		await process_frame
		check(Rect2i(Vector2i.ZERO,dimensions).has_point(Vector2i(ui.civic_review.size)-Vector2i.ONE),"policy confirmation fits viewport")
		ui.civic_review.confirmed.emit()
		await process_frame
		check(g.economy.policy=="trade" and int(g.government.used.get("economic_policy",0))==g.turn,"single confirmed policy from council")
		ui._close_council()
		check(g.advance(),"advance confirmed policy")
		ui._refresh_campaign()
		ui._toggle_advisors()
		ui._choose_advisor_category("priority")
		await process_frame
		var result:=ui.advisor_details.find_child("CouncilEconomicPolicyActual",true,false) as Label
		check(result!=null and result.text.contains("상업·무역"),"actual policy receipt visible next council")
		var direct := ui.advisor_details.find_child("CouncilPolicyDirectActual",true,false) as Label
		var jump := ui.advisor_details.find_child("CouncilPolicyFollowupReview",true,false) as Button
		check(direct!=null and jump!=null,"prior direct outcome and next-review button visible")
		if jump!=null:
			var held:Dictionary=saver.snapshot(g)
			jump.pressed.emit()
			await process_frame
			check(ui.advisor_category=="home" and ui.advisor_details.find_child("CouncilEconomicPolicy",true,false)!=null and saver.snapshot(g)==held,"one-click policy review only; no spending or decision")
		ui._close_council()

# Independent equivalent of the pre-existing five-condition victory rule.
func _old_program_count(g) -> int:
	var development:=false;var defense:=false;var civil:=false;var treaty:=false
	for old: Dictionary in g.victory.baseline:
		var port: Dictionary=g.ports[int(old["id"])]
		if port["owner"]!=g.side:continue
		development=development or port["commerce"]>old["commerce"] or port["industry"]>old["industry"] or port["port"]>old["port"]
		defense=defense or int(port.get("fort",0))>int(old.get("fort",0))
		civil=civil or g.government.civil.has(int(old["id"]))
	for partner in g.government.treaties:
		treaty=treaty or g.diplomacy.relation(g.side,partner) in ["peace","ally","truce"]
	return int(development)+int(defense)+int(civil)+int(treaty)+int(not g.government.staff.is_empty())

func _national_program_matrix(saver) -> void:
	var nations: Array=Campaign.GOALS.data.keys()
	var count:=0
	for nation: String in nations:
		var g:=Campaign.new()
		check(g.start(nation,2,nations),"all-nation program opening "+nation)
		Historic.apply_resources(g,true)
		var flags: Dictionary=g.victory.program_status(g)
		check(flags.size()==5 and flags.values().count(true)==_old_program_count(g),"unchanged original victory count "+nation)
		if int(g.victory.targets["program"])<=0:
			check(g.victory.program_options(g,"civil").is_empty(),"no invented goal "+nation)
			continue
		count+=1
		var before: Dictionary=saver.snapshot(g)
		var chosen: Dictionary={}
		for category: String in g.victory.PROGRAM_LABELS:
			var offers: Array[Dictionary]=g.victory.program_options(g,category)
			if not offers.is_empty() and chosen.is_empty():chosen=offers[0]
			check(offers.all(func(q):return q==g.victory.program_quote(g,q["category"],q["subject"],q["action"])),"all shown alternatives re-quote "+nation+category)
		check(saver.snapshot(g)==before,"program review never writes "+nation)
		if chosen.is_empty():continue
		var initial: int = g.economy.gold
		g.economy.gold+=1
		check(not g.victory.confirm_program(g,chosen),"stale treasury quote declined "+nation)
		g.economy.gold-=1
		check(g.victory.confirm_program(g,chosen) and g.economy.gold==initial-int(chosen["cash"]),"existing command exact costs "+nation)
		check(g.victory.program_status(g)[chosen["category"]] and _old_program_count(g)==flags.values().count(true)+1 and not g.victory.confirm_program(g,chosen),"one actual category only, duplicate denied "+nation)
	check(count==15,"15 small and neutral national programs, all 27 tested")
	var g:=Campaign.new()
	check(g.start("nz",2,nations),"detailed program fixture")
	Historic.apply_resources(g,true)
	g.economy.gold=2000
	g.trade.cash_reserve=0
	var start: Dictionary=saver.snapshot(g)
	for key: String in g.victory.PROGRAM_LABELS:
		var a:=Campaign.new()
		check(saver.restore(a,start),"separate category fixture")
		var quotes: Array[Dictionary]=a.victory.program_options(a,key)
		check(not quotes.is_empty(),"each of five original categories has an actual quote "+key)
		if quotes.is_empty():continue
		check(a.victory.confirm_program(a,quotes[0]) and _old_program_count(a)==1,"each real action counts only one category "+key)
		var roundtrip:=Campaign.new()
		check(saver.restore(roundtrip,JSON.parse_string(JSON.stringify(saver.snapshot(a)))) and roundtrip.victory.program_status(roundtrip)==a.victory.program_status(a),"program state from existing save "+key)
	# A new port is not part of the original opening baseline.
	var outsider: int=g.ports.find_custom(func(p):return p["owner"]!=g.side)
	if outsider>=0:
		g.ports[outsider]["owner"]=g.side
		check(g.victory.program_quote(g,"development",outsider,"commerce").is_empty(),"newly acquired port has no initial baseline credit")
	check(g.advance(),"opening settlement")
	var trade: Array[Dictionary]=g.victory.program_options(g,"trade")
	check(not trade.is_empty(),"agreement available")
	if not trade.is_empty():
		var partner: String=trade[0]["subject"]
		check(g.victory.confirm_program(g,trade[0]) and g.foreign_council_cases.get(partner,{}).get("action")=="treaty" and g.advance(),"agreement executed, linked to foreign council and settled")
		var follow: Dictionary=g.program_month_followup()
		check(follow.get("full_month",false) and follow["changes"].any(func(r):return r["category"]=="trade" and r["met"] and partner in r["subjects"]),"measured newly met category and partner")
		g.government.treaties.erase(partner)
		check(g.advance(),"agreement no longer active at next settlement")
		follow=g.program_month_followup()
		check(follow.get("changes",[]).any(func(r):return r["category"]=="trade" and not r["met"] and partner in r["subjects"]),"measured lost category and exact prior partner")
		var restored:=Campaign.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.program_month_followup()==follow,"monthly evidence survives save")
		var old: Dictionary=saver.snapshot(g)
		for record: Dictionary in old["chronicle"]:
			record.erase("program_before");record.erase("program_after");record.erase("program_evidence_before");record.erase("program_evidence_after")
		check(saver.restore(restored,old) and restored.program_month_followup().is_empty(),"older saves do not invent prior program history")

func _national_program_layout(ui,saver) -> void:
	for dims: Vector2i in [Vector2i(360,740),Vector2i(412,740),Vector2i(1280,800)]:
		root.size=dims
		var g:=Campaign.new()
		check(g.start("nz",2,Campaign.GOALS.data.keys()),"program council scene opening")
		Historic.apply_resources(g,true)
		ui.campaign=g;ui.playtest_session=false
		ui._show_game();ui._refresh_campaign();ui._toggle_advisors()
		await process_frame
		await process_frame
		var panel:=ui.advisor_details.find_child("CouncilNationalProgram",true,false) as Control
		check(panel!=null and panel.find_children("CouncilProgramStatus_*","",true,false).size()==5,"five exact goal categories visible")
		if panel==null:
			ui._close_council();continue
		var button:=panel.find_child("CouncilProgramStatus_civil",true,false) as Button
		if button==null:
			ui._close_council();continue
		var before: Dictionary=saver.snapshot(g)
		button.pressed.emit();await process_frame
		var offer:=ui.advisor_details.find_child("CouncilProgramOffer_0",true,false) as Button
		check(offer!=null and offer.size.x<=dims.x and saver.snapshot(g)==before,"read-only quote fits viewport")
		if offer==null:
			ui._close_council();continue
		offer.pressed.emit();await process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("예비금") and saver.snapshot(g)==before,"visible costs, cancellation and review before mutation")
		ui.civic_review.canceled.emit();await process_frame
		check(saver.snapshot(g)==before,"cancel preserves state")
		offer.pressed.emit();await process_frame
		check(Rect2i(Vector2i.ZERO,dims).has_point(Vector2i(ui.civic_review.size)-Vector2i.ONE),"confirmation fits viewport")
		ui.civic_review.confirmed.emit();await process_frame
		check(g.victory.program_status(g)["civil"] and not g.council_dispatches.is_empty(),"confirmation executes real program and records actual result")
		ui._close_council()
		check(g.advance(),"actual program month")
		ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority")
		await process_frame
		check(ui.advisor_details.find_child("CouncilProgramLastResult",true,false)!=null,"next council shows actual settlement rather than forecast")
		ui._close_council()
