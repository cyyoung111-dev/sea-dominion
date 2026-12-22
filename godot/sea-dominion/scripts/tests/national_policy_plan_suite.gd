extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Plan=preload("res://scripts/core/national_policy_plan.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Scene=preload("res://scenes/main.tscn")
var n:=0
var failures:=0
func check(ok:bool,msg:String) -> void:
	n+=1
	if not ok:
		failures+=1
		push_error(msg)
func focus(g) -> String:
	var rows:Dictionary=g._council_goal_snapshot()
	for name:String in rows:
		if name!="경과 턴" and int(rows[name]["actual"])<int(rows[name]["target"]):return name
	return "본토 유지"
func _new(side:String,index:int):
	var g:=Game.new()
	var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[index])]["defaults"][side]["4"].duplicate()
	if not g.start(side,index,peers):return null
	Historic.configure_regular(g);g.enable_staff_council()
	return g
func _matrix(saver) -> void:
	var count:=0
	var policies:Array=Plan.Economy.POLICY_LABELS.keys()
	var countries:Array=Game.GOALS.data.keys()
	for index:int in range(Game.YEARS.size()):
		for side:String in countries:
			var g=_new(side,index)
			check(g!=null,"actual country start "+side)
			if g==null:continue
			var before:Dictionary=saver.snapshot(g)
			var key:String=focus(g)
			var policy:String=policies[(count+index)%policies.size()]
			var duration:int=3 if count%2==0 else 6
			var q:=Plan.quote(g,policy,duration,key)
			check(not q.is_empty() and saver.snapshot(g)==before,"read-only genuine plan "+side)
			if q.is_empty():continue
			check(Plan.confirm(g,q) and g.economy.policy==policy and g.economy.gold==int(before["economy"]["gold"]) and g.victory.targets==before["targets"],"actual policy applies, no upfront gold or changed victory "+side)
			check(not Plan.confirm(g,q),"same month repeat rejected "+side)
			var start_copy:=Game.new()
			check(saver.restore(start_copy,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and start_copy.national_policy_plan==g.national_policy_plan,"optional plan roundtrip "+side)
			check(g.advance(),"actual first month "+side)
			var current:Dictionary=g.national_policy_plan["current"]
			var row:Dictionary=current["months"][0] if current["months"].size()>0 else {}
			check(not row.is_empty() and row["policy"]==policy and row["cash"]==g.economy.gold and row["goal"]==g._council_goal_snapshot()[key]["actual"],"month actual policy, cash and victory evidence "+side)
			check(row.get("trade",{}).has("partners") and row.get("relations") is Array,"actual trade and relation evidence "+side)
			var resources:Dictionary=row["trade"].get("by_resource",{})
			var traded:=0
			for material:String in resources:
				traded+=int(resources[material]["imports"])+int(resources[material]["exports"])
			check(row.get("oil")==g.economy.resources["oil"] and resources.size()==4 and traded==int(row["trade"]["imports"])+int(row["trade"]["exports"]),"oil and per-material actual receipts "+side)
			var review:Dictionary=Plan.review_followup(g)
			check(review.get("settled_turn")==g.turn-1 and review.get("goal_gap",-1)>=0 and review.get("oil_flow")==g.oil_month_report(g.last_settlement_record()),"Next meeting uses settled policy evidence "+side)
			var frozen:Dictionary=saver.snapshot(g)
			var implementation:=Plan.implementation_review(g)
			var offers:=Plan.implementation_offers(g)
			check(implementation.get("actual")==row["goal"] and implementation.get("remaining")==duration-1 and implementation.get("has_month")==true,"Actual plan checkpoint "+side)
			var valid:=offers.size()<=2
			for offer:Dictionary in offers:
				var oq:Dictionary=offer["quote"]
				if offer["type"]=="diplomacy":
					valid=valid and Plan.regional_alliance_quote(g,oq["peer"])==oq and int(oq["balance"])>=int(implementation["reserve"])
				elif offer["type"]=="cooperation":
					valid=valid and Plan.regional_cooperation_quote(g,oq["peer"])==oq and int(oq["cash_due"])>=int(implementation["reserve"])
				elif offer["type"]=="program":
					valid=valid and g.victory.program_quote(g,oq["category"],oq["subject"],oq["action"])==oq and int(oq["gold"])-int(oq["cash"])>=int(implementation["reserve"])
				else:
					valid=valid and g.government.civil_investment_quote(g,int(oq["id"]),oq["kind"])==oq and int(oq["balance"])>=int(implementation["reserve"])
			check(valid and saver.snapshot(g)==frozen,"Implementation offers exact canonical read-only "+side)
			var copied:=Game.new()
			check(saver.restore(copied,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and copied.national_policy_plan==g.national_policy_plan,"actual settled plan survives save "+side)
			count+=1
	check(count==162,"all 27 × 6 campaigns processed")
	print("NATIONAL_POLICY_STARTS ",count)
func _duration(saver) -> void:
	for spec:Array in [["uk",0,3,"trade"],["ca",1,6,"industry"],["br",2,3,"security"],["ro",3,6,"balanced"],["pt",4,3,"industry"],["cl",5,6,"trade"]]:
		var g=_new(spec[0],spec[1])
		var q:=Plan.quote(g,spec[3],spec[2],focus(g))
		check(Plan.confirm(g,q),"actual multi-month plan "+str(spec))
		for month:int in range(spec[2]):
			check(g.advance(),"real settlement "+str(spec)+str(month))
			var state:Dictionary=g.national_policy_plan.get("current",{})
			check(state.get("months",[]).size()==month+1,"exact and bounded proceeds "+str(spec))
			if state.get("months",[]).is_empty():continue
			var r:Dictionary=state["months"].back()
			check(r["cash"]==g.economy.gold and r["turn"]==g.turn-1,"monthly actual not forecast "+str(spec))
			var saved:=Game.new()
			check(saver.restore(saved,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and saved.national_policy_plan==g.national_policy_plan,"months persist "+str(spec))
		check(g.national_policy_plan["current"].get("status")=="completed" and g.national_policy_plan["current"].has("outcome"),"deadline verified outcome "+str(spec))
	var g=_new("ca",0)
	var original:Dictionary=saver.snapshot(g)
	var key:String=focus(g)
	var q:=Plan.quote(g,"industry",6,key)
	check(Plan.confirm(g,q) and g.advance(),"active alternate fixture")
	var change:=Budget.economic_policy_quote(g,"trade")
	check(Budget.confirm_economic_policy(g,change) and g.advance(),"actual unrelated policy change")
	check(g.national_policy_plan["current"]["months"].back()["policy"]=="trade","plan tracks changed actual policy rather than overwriting")
	var stop:=Plan.stop_quote(g)
	var cash:int=g.economy.gold
	check(Plan.stop(g,stop) and g.economy.policy=="trade" and g.economy.gold==cash,"stop commitment preserves actual policy/cash")
	check(g.advance(),"stopped plan no further months")
	check(g.national_policy_plan["current"]["months"].size()==2 and g.national_policy_plan["current"]["status"]=="stopped","stopped history frozen")
	var new_q:=Plan.quote(g,"security",3,key)
	check(Plan.confirm(g,new_q) and g.national_policy_plan["previous"]["status"]=="stopped","explicit new commitment retains prior history")
	check(g.advance(),"new commitment actual settlement")
	var saved:Dictionary=saver.snapshot(g)
	var loaded:=Game.new()
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saved))) and loaded.national_policy_plan==g.national_policy_plan,"replacement and prior history survive")
	# Invalid optional data must not invent a plan, nor reject legacy saves.
	var tampered:Dictionary=saved.duplicate(true)
	tampered["national_policy_plan"]["current"]["goal_target"]+=999
	check(saver.restore(loaded,tampered) and not loaded.national_policy_plan.has("current"),"malformed plan goal does not restore")
	check(saver.restore(loaded,original) and loaded.national_policy_plan.is_empty(),"old snapshot stays without plan")
func _resource_evidence(saver) -> void:
	var g=_new("pt",1)
	g.trade.cash_reserve=80
	var q:=Plan.quote(g,"trade",3,focus(g))
	check(Plan.confirm(g,q) and Plan.active(g).get("committed_reserve")==80,"Commit reserve at confirmation")
	# Exercise actual mixed receipts from the canonical contract processing path.
	var peer:String=""
	var destination:Dictionary={}
	var origin:Dictionary={}
	for p:Dictionary in g.ports:
		if p["owner"]==g.side:origin=p;break
	for p:Dictionary in g.ports:
		if p["owner"]!=g.side and p["owner"] in g.participants and g.diplomacy.relation(g.side,p["owner"]) in ["peace","ally","truce"]:
			peer=p["owner"];destination=p;break
	check(not peer.is_empty() and not origin.is_empty(),"Actual trade participants and ports")
	if peer.is_empty() or origin.is_empty():return
	var added:bool=g.trade.add_route(g.side,peer,"oil",6,"buy",int(origin["id"]),int(destination["id"]),g.ports,g.diplomacy)
	check(added,"Actual oil contract exists")
	g.trade.foreign[peer]["oil"]=0
	g.trade.cash_reserve=0
	check(g.advance(),"Actual month after oil contract and changed reserve")
	var p:Dictionary=Plan.active(g)
	var row:Dictionary=p["months"].back()
	var detail:Dictionary=row["trade"]["by_resource"]
	var current_oil:Dictionary=g.oil_month_report(g.last_settlement_record())
	check(row["oil"]==g.economy.resources["oil"] and detail["oil"]["imports"]==current_oil["buy"] and detail["oil"]["exports"]==current_oil["sell"],"Oil balance independently agrees with monthly record")
	check(Plan.review_followup(g)["reserve_target"]==80,"Lowering present reserve cannot erase initial commitment")
	var saved:Dictionary=saver.snapshot(g)
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saved))) and restored.national_policy_plan==g.national_policy_plan,"New resource actual records roundtrip")
	var legacy:Dictionary=saved.duplicate(true)
	legacy["national_policy_plan"]["current"].erase("committed_reserve")
	for old:Dictionary in legacy["national_policy_plan"]["current"]["months"]:
		old.erase("oil");old["trade"].erase("by_resource")
	for rec:Dictionary in legacy["chronicle"]:
		if rec.has("national_policy_month"):
			rec["national_policy_month"]["actual"].erase("oil")
			rec["national_policy_month"]["actual"]["trade"].erase("by_resource")
	check(saver.restore(restored,legacy) and not restored.national_policy_plan["current"].has("committed_reserve") and not restored.national_policy_plan["current"]["months"][0].has("oil"),"Old plan remains valid without inventing missing evidence")
	var tampered:Dictionary=saved.duplicate(true)
	for rec:Dictionary in tampered["chronicle"]:
		if rec.has("national_policy_month"):
			rec["national_policy_month"]["actual"]["trade"]["by_resource"]["oil"]["imports"]+=1
	check(saver.restore(restored,tampered) and not restored.national_policy_plan.has("current"),"Inconsistent resource evidence is not accepted as actual")
func _ui(ui,saver) -> void:
	var tree:SceneTree=ui.get_tree()
	var root:Window=tree.root
	var previous=ui.campaign
	var original_size:=root.size
	await tree.process_frame
	var g=_new("pt",1)
	ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
	var saved:Dictionary=saver.snapshot(g)
	var panel:Control=ui.advisor_details.find_child("NationalPolicyPlan",true,false)
	check(panel!=null,"360px policy plan visible in real council")
	if panel==null:
		_ui_cleanup(ui,previous,original_size);return
	var b:Button=panel.find_child("NationalPolicyToggle",true,false)
	b.pressed.emit();await tree.process_frame
	var choice:Button=ui.advisor_details.find_child("NationalPolicyChoice_trade",true,false)
	check(choice!=null and not choice.disabled and saver.snapshot(g)==saved,"view actual plan alternatives no order")
	if choice==null:
		_ui_cleanup(ui,previous,original_size);return
	choice.pressed.emit();await tree.process_frame
	check(is_instance_valid(ui.civic_review) and saver.snapshot(g)==saved,"review before actual implementation")
	if not is_instance_valid(ui.civic_review):
		_ui_cleanup(ui,previous,original_size);return
	ui.civic_review.confirmed.emit();await tree.process_frame
	check(g.economy.policy=="trade" and Plan.active(g).get("duration")==3,"actual confirmation applies economic policy")
	ui._close_council()
	# Deterministic low-stock fixture for the real follow-up navigation.
	g.economy.resources["oil"]=1
	check(g.advance(),"actual game month in UI")
	ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
	var actual:Label=ui.advisor_details.find_child("NationalPolicyActual",true,false)
	check(actual!=null and actual.text.contains("석유") and ui.advisor_details.find_child("NationalPolicyTradeActual",true,false)!=null and ui.advisor_details.find_child("NationalPolicyMaterialActual",true,false)!=null and ui.advisor_details.find_child("NationalPolicyFollowup",true,false)!=null and ui.advisor_details.find_child("NationalPolicyOilFlow",true,false)!=null,"actual monthly resource follow-up visible")
	var follow:Dictionary=Plan.review_followup(g)
	check(follow["material_risks"].any(func(row):return row["material"]=="oil"),"Low oil fixture triggers actual oil shortage")
	if not follow["material_risks"].is_empty():
		var key:String="oil"
		var action:Button=ui.advisor_details.find_child("NationalPolicyMaterialFollowup_"+key,true,false)
		var frozen:Dictionary=saver.snapshot(g)
		check(action!=null,"Resource-specific supply review exists")
		if action!=null and not action.disabled:
			action.pressed.emit();await tree.process_frame
			check(ui.advisor_category=="foreign" and saver.snapshot(g)==frozen,"Navigation makes no financial decision")
			var back:Button=ui.advisor_details.find_child("CouncilTradePolicyReturn",true,false)
			if back!=null:back.pressed.emit();await tree.process_frame
			else:ui._choose_advisor_category("priority");await tree.process_frame
	var hold:Button=ui.advisor_details.find_child("NationalPolicyKeep",true,false)
	var held:Dictionary=saver.snapshot(g)
	if hold!=null:hold.pressed.emit()
	check(hold!=null and saver.snapshot(g)==held,"explicit keep choice does not spend or change policy")
	ui._close_council()
	_ui_cleanup(ui,previous,original_size)
func _ui_cleanup(ui, previous, original_size:Vector2i) -> void:
	ui._close_council()
	ui.get_tree().root.size=original_size
	ui.campaign=previous
	ui._show_game()
	ui._refresh_campaign()
func _implementation_ui(ui,saver) -> void:
	var tree:SceneTree=ui.get_tree()
	var previous=ui.campaign
	var size:Vector2i=tree.root.size
	for spec:Array in [["pt",1,"trade","국가 발전 과제","program"],["jp",0,"industry","해역 확보","diplomacy"],["uk",0,"industry","해역 확보","civil"]]:
		var g=_new(spec[0],spec[1])
		var q:=Plan.quote(g,spec[2],3,spec[3])
		check(Plan.confirm(g,q),"Commit before implementation "+str(spec))
		ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
		tree.root.size=Vector2i(360,740)
		await tree.process_frame
		ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
		var frozen:Dictionary=saver.snapshot(g)
		var shortcut:Button=ui.advisor_details.find_child("PriorityBriefPlan",true,false)
		if shortcut!=null:shortcut.pressed.emit()
		await tree.process_frame;await tree.process_frame
		var foreign:Button=ui.advisor_details.find_child("NationalPolicyImplementationForeign",true,false)
		if foreign!=null and not foreign.disabled:
			foreign.pressed.emit();await tree.process_frame
			var back:Button=ui.advisor_details.find_child("CouncilTradePolicyReturn",true,false)
			check(ui.advisor_category=="foreign" and back!=null and saver.snapshot(g)==frozen,"Foreign review exact and read-only "+str(spec))
			if back!=null:back.pressed.emit();await tree.process_frame;await tree.process_frame
			else:ui._choose_advisor_category("priority");await tree.process_frame
		var card:Control=ui.advisor_details.find_child("NationalPolicyImplementation",true,false)
		var offers:=Plan.implementation_offers(g)
		var index:int=offers.find_custom(func(o):return o["type"]==spec[4])
		var b:Button=ui.advisor_details.find_child("NationalPolicyImplementationOffer_%d" % index,true,false)
		check(card!=null and card.is_visible_in_tree() and b!=null and b.is_visible_in_tree() and not offers.is_empty() and saver.snapshot(g)==frozen,"Actual visible implementation button "+str(spec))
		if b==null or offers.is_empty():
			ui._close_council();continue
		var chosen:Dictionary=offers[index]
		var oq:Dictionary=chosen["quote"]
		var compare:=Plan.implementation_comparison(g,chosen)
		check(not compare.is_empty() and b.text.contains("즉시") and saver.snapshot(g)==frozen,"Visible goal comparison without changes "+str(spec))
		if chosen["type"]=="civil":check(not compare["forecast"].is_empty() and b.text.contains("회수"),"Real forecast/payback displayed "+str(spec))
		var before_gold:int=g.economy.gold
		b.pressed.emit();await tree.process_frame
		check(is_instance_valid(ui.civic_review) and saver.snapshot(g)==frozen,"No spending before real review "+str(spec))
		if not is_instance_valid(ui.civic_review):
			ui._close_council();continue
		ui.civic_review.canceled.emit();await tree.process_frame
		check(saver.snapshot(g)==frozen,"Cancel does not change game "+str(spec))
		ui._open_policy_implementation(chosen,g.turn,g.get_instance_id(),1)
		await tree.process_frame
		if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit();await tree.process_frame
		check(g.economy.gold==before_gold-int(oq.get("cash",oq.get("cost",0))),"Existing exact cost charged once "+str(spec))
		if chosen["type"]=="diplomacy":
			check(oq["action"]=="treaty" and g.government.treaties.has(oq["peer"]) and g._council_goal_snapshot()[spec[3]]["actual"]==oq["goal_before"],"Actual treaty does not manufacture region gain "+str(spec))
		elif chosen["type"]=="program":
			check(g.victory.program_status(g)[oq["category"]],"Actual development flag reached "+str(spec))
		else:
			check(int(g.ports[int(oq["id"])][oq["field"]])==int(oq["next"]),"Actual civilian development level reached "+str(spec))
		var executed:Dictionary=saver.snapshot(g)
		ui._open_policy_implementation(chosen,g.turn,g.get_instance_id(),1)
		check(not is_instance_valid(ui.civic_review) and saver.snapshot(g)==executed,"Old action quote now stale "+str(spec))
		ui._close_council()
		check(g.advance(),"Real month with implementation "+str(spec))
		var result:=Plan.implementation_review(g)
		check(result["has_month"] and result["actual"]==g._council_goal_snapshot()[spec[3]]["actual"] and result["remaining"]==2,"Real next meeting checkpoint "+str(spec))
		if chosen["type"]=="diplomacy":
			var next:=Plan.regional_alliance_quote(g,oq["peer"])
			check(not next.is_empty() and next["action"]=="ally" and not next["agreement"]["accepted"] and next["goal_add"]==0,"Treaty alone cannot buy a historical JP-US alliance "+str(spec))
			if not next.is_empty():
				var old_goal:int=g._council_goal_snapshot()[spec[3]]["actual"]
				var old_cash:int=g.economy.gold
				var old_relation:String=g.diplomacy.relation(g.side,oq["peer"])
				check(Plan.confirm_regional_alliance(g,next) and g.economy.gold==old_cash and g.diplomacy.relation(g.side,oq["peer"])==old_relation and g._council_goal_snapshot()[spec[3]]["actual"]==old_goal,"Decline: zero cost or artificial goal change "+str(spec))
				check(not Plan.confirm_regional_alliance(g,next),"Old rejected quote cannot execute twice")
				check(g.alliance_followup(oq["peer"]).get("receipt",{}).get("accepted",true)==false,"Actual decline retained in council journal")
				result=Plan.implementation_review(g)

		var loaded:=Game.new()
		check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and Plan.implementation_review(loaded)==result,"Implementation derived after load "+str(spec))
	_ui_cleanup(ui,previous,size)

func _alliance_contract(saver) -> void:
	# Historical real opening, no invented relation or funding.
	var g=_new("jp",0)
	var q:Dictionary=g.government.alliance_quote(g,"us")
	check(not q.has("error") and not q["accepted"],"Opening JP-US alliance not unconditional")
	var frozen:Dictionary=saver.snapshot(g)
	check(not g.government.negotiate(g,"us","ally") and saver.snapshot(g)==frozen,"Direct command cannot bypass refusal")
	check(g.government.treaty(g,"us"),"Actual prior treaty")
	check(g.government.alliance_quote(g,"us").has("error"),"Cannot advance treaty and alliance in same month")
	var saved:=Game.new()
	check(saver.restore(saved,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and saved.government.alliance_quote(saved,"us").has("error"),"Treaty wait survives load")
	check(g.advance(),"Real post-treaty settlement")
	q=g.government.alliance_quote(g,"us")
	check(not q.has("error") and not q["accepted"] and q["cost"]==0 and q["treaty"],"Actual insufficient cooperation refusal")
	var cash:int=g.economy.gold
	var relation:String=g.diplomacy.relation(g.side,"us")
	check(g.government.confirm_alliance(g,q) and g.economy.gold==cash and g.diplomacy.relation(g.side,"us")==relation,"Recorded rejection changes no cash or relation")
	var follow:Dictionary=g.alliance_followup("us")
	check(saver.restore(saved,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and saved.alliance_followup("us")==follow,"Refusal evidence save roundtrip")
	check(g.advance() and g.alliance_followup("us")["turn"]==g.turn-1,"Refusal persists into next council")
	# Rejection may be retried only with a fresh quote; direct command still cannot bypass.
	check(not g.government.confirm_alliance(g,q),"Expired quote rejected")
	var next:Dictionary=g.government.alliance_quote(g,"us")
	check(not next.has("error") and not next["accepted"],"No automatic acceptance on next turn")
	# Actual 1939 France/Australia with shared UK alignment and Germany as
	# common adversary, from the real all-participant scenario.
	var allied:=Game.new()
	check(allied.start("fr",0,Game.GOALS.data.keys()),"Full historical participant start")
	Historic.configure_regular(allied);allied.enable_staff_council()
	check(allied.government.treaty(allied,"au") and allied.advance(),"Genuine earlier treaty and settlement")
	var accept:Dictionary=allied.government.alliance_quote(allied,"au")
	check(accept.get("accepted",false) and accept["common"].has("de") and accept["shared"].has("uk") and accept["conflict"].is_empty(),"Shared actual interests support acceptance")
	if accept.get("accepted",false):
		var old_gold:int=allied.economy.gold
		var other_gold:int=allied.trade.treasury["au"]
		check(allied.government.confirm_alliance(allied,accept) and allied.economy.gold==old_gold-int(accept["cost"]) and allied.trade.treasury["au"]==other_gold+int(accept["cost"]) and allied.diplomacy.relation("fr","au")=="ally","Actual accepted alliance transfers exact fee and updates relation")
		check(not allied.government.confirm_alliance(allied,accept),"No duplicate accepted alliance")
		check(saver.restore(saved,JSON.parse_string(JSON.stringify(saver.snapshot(allied)))) and saved.diplomacy.relation("fr","au")=="ally" and saved.alliance_followup("au")==allied.alliance_followup("au"),"Accepted relation and receipt survive save")
	# Verify the blocker against actual opening third-country relationships.
	var found:bool=false
	for side:String in ["fr","uk","jp","de","su","us"]:
		if found:break
		var sample:=Game.new()
		sample.start(side,2,Game.GOALS.data.keys());Historic.configure_regular(sample);sample.enable_staff_council()
		for peer:String in sample.participants:
			var conflict:Dictionary=sample.government.alliance_quote(sample,peer)
			if conflict.get("reason")!="third_conflict":continue
			found=true
			var before:Dictionary=saver.snapshot(sample)
			check(not conflict["accepted"] and not conflict["conflict"].is_empty() and not sample.government.negotiate(sample,peer,"ally") and saver.snapshot(sample)==before,"Real third-country conflict blocks direct command")
			break
	check(found,"Real third-country conflict fixture")


func _alliance_ui(ui,saver) -> void:
	var tree:SceneTree=ui.get_tree();var previous=ui.campaign;var original:Vector2i=tree.root.size
	tree.root.size=Vector2i(360,740)
	for path:String in ["foreign","workspace"]:
		var g=_new("jp",0)
		ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign();await tree.process_frame
		var frozen:Dictionary=saver.snapshot(g)
		if path=="foreign":
			ui._toggle_advisors();ui.foreign_council_partner="us";ui._choose_advisor_category("foreign");await tree.process_frame
			var b:Button=ui.advisor_details.find_child("ForeignAllianceReview",true,false)
			check(b!=null and not b.disabled and b.is_visible_in_tree(),"Actual foreign council proposal button")
			if b!=null:b.pressed.emit();await tree.process_frame
		else:
			ui._open_tab(2);await tree.process_frame
			ui._select_value(ui.partner_choice,"us");ui._select_value(ui.command_choice,"ally")
			ui._government_command();await tree.process_frame
		check(is_instance_valid(ui.civic_review) and ui.civic_review.dialog_text.contains("거절") and saver.snapshot(g)==frozen,"Both surfaces use common refusal quote "+path)
		if not is_instance_valid(ui.civic_review):
			ui._close_council();continue
		ui.civic_review.canceled.emit();await tree.process_frame
		check(saver.snapshot(g)==frozen,"Cancel preserves all state "+path)
		if path=="foreign":ui._review_shared_alliance("us",true)
		else:ui._government_command()
		await tree.process_frame
		if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit();await tree.process_frame
		check(g.economy.gold==int(frozen["economy"]["gold"]) and g.alliance_followup("us").get("receipt",{}).get("accepted",true)==false,"Actual declined proposal receipt without charge "+path)
		ui._close_council()
		check(g.advance(),"Next month for recorded refusal "+path)
		ui._refresh_campaign();ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
		check(ui.advisor_details.find_child("PriorityAllianceFollowup",true,false)!=null,"Next council exposes actual rejected proposal "+path)
		var next:Button=ui.advisor_details.find_child("PriorityAllianceReview",true,false)
		if next!=null:next.pressed.emit();await tree.process_frame
		check(ui.advisor_category=="foreign" and ui.foreign_council_partner=="us" and ui.advisor_details.find_child("ForeignAllianceFollowup",true,false)!=null,"Direct follow-up to same partner "+path)
		ui._close_council()
	_ui_cleanup(ui,previous,original)

func _cooperation_followup(ui,saver) -> void:
	var g=_new("jp",0)
	var plan:=Plan.quote(g,"balanced",6,"해역 확보")
	check(Plan.confirm(g,plan),"Regional cooperation plan")
	var initial:=Plan.regional_alliance_quote(g,"us")
	check(initial.get("action")=="treaty" and Plan.confirm_regional_alliance(g,initial),"Real treaty prerequisite")
	check(g.advance(),"Treaty month settles")
	var rejected:=Plan.regional_alliance_quote(g,"us")
	check(rejected.get("action")=="ally" and not rejected["agreement"]["accepted"],"Treaty alone cannot ensure alliance")
	var before:Dictionary=saver.snapshot(g)
	var offers:=Plan.implementation_offers(g)
	check(not offers.any(func(o):return o["type"]=="diplomacy" and o["quote"]["action"]=="ally" and not o["quote"]["agreement"]["accepted"]) and saver.snapshot(g)==before,"No rejected proposal at top of advice")
	check(Plan.confirm_regional_alliance(g,rejected) and g.advance(),"Manual refusal receipt retained")
	var again:Dictionary=g.government.alliance_quote(g,"us")
	check(Plan.repeat_refusal(g,again),"Unchanged refusal retained")
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and Plan.repeat_refusal(restored,restored.government.alliance_quote(restored,"us")),"Refusal evidence survives save")
	# Real US/Australia 1941 treaty path, with a synthetic supply-shortage fixture.
	var h=_new("us",2)
	check(Plan.confirm(h,Plan.quote(h,"balanced",6,"해역 확보")),"US regional six-month plan")
	var treaty:=Plan.regional_alliance_quote(h,"au")
	check(treaty.get("action")=="treaty" and Plan.confirm_regional_alliance(h,treaty) and h.advance(),"US-AU treaty settled")
	for material:String in ["food","steel","parts","oil"]:h.economy.resources[material]=1
	var q:=Plan.regional_cooperation_quote(h,"au")
	check(not q.is_empty(),"Legal cooperation fixture")
	if q.is_empty():return
	var frozen:Dictionary=saver.snapshot(h)
	var cash:int=h.economy.gold
	var goal:int=h._council_goal_snapshot()["해역 확보"]["actual"]
	check(q==Plan.regional_cooperation_quote(h,"au") and saver.snapshot(h)==frozen,"Cooperation quote read-only and deterministic")
	var tree:SceneTree=ui.get_tree();var previous=ui.campaign;var size:Vector2i=tree.root.size
	ui.campaign=h;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	tree.root.size=Vector2i(360,740);await tree.process_frame
	ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame;await tree.process_frame
	var shortcut:Button=ui.advisor_details.find_child("PriorityBriefPlan",true,false)
	if shortcut!=null:shortcut.pressed.emit()
	await tree.process_frame;await tree.process_frame
	var offers_h:=Plan.implementation_offers(h)
	var index:int=offers_h.find_custom(func(o):return o["type"]=="cooperation" and o["quote"]==q)
	var button:Button=ui.advisor_details.find_child("NationalPolicyImplementationOffer_%d" % index,true,false)
	check(index>=0 and button!=null and button.is_visible_in_tree() and button.text.contains("실물 교역"),"Actual cooperation offer visible on 360px")
	if button!=null:
		button.pressed.emit();await tree.process_frame
		check(is_instance_valid(ui.civic_review) and saver.snapshot(h)==frozen,"Cooperation review does not charge")
		if is_instance_valid(ui.civic_review):ui.civic_review.canceled.emit();await tree.process_frame
		check(saver.snapshot(h)==frozen,"Cooperation cancellation preserves state")
		ui._open_policy_implementation(offers_h[index],h.turn,h.get_instance_id(),1);await tree.process_frame
		if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit();await tree.process_frame;await tree.process_frame
	check(h.trade.routes.size()==1 and h.economy.gold==cash and h._council_goal_snapshot()["해역 확보"]["actual"]==goal,"Contract registration has no instant cash/goal effect")
	ui._close_council()
	check(not Plan.confirm_regional_cooperation(h,q),"Duplicate cooperation route rejected")
	check(h.advance(),"Contract settles through canonical monthly path")
	var a:Dictionary=h.government.alliance_quote(h,"au")
	check(int(a.get("delivered",0))>0 and a.get("accepted",false),"Negotiation uses actual delivery and changed acceptance")
	var fresh:=Plan.regional_alliance_quote(h,"au")
	var old_goal:int=h._council_goal_snapshot()["해역 확보"]["actual"]
	check(fresh.get("goal_add",0)>0 and Plan.confirm_regional_alliance(h,fresh) and h._council_goal_snapshot()["해역 확보"]["actual"]==old_goal+int(fresh["goal_add"]),"Actual accepted agreement changes evaluator, no invented score")
	var copy:=Game.new()
	check(saver.restore(copy,JSON.parse_string(JSON.stringify(saver.snapshot(h)))) and copy.diplomacy.relation("us","au")=="ally","Cooperation outcome survives restore")
	_ui_cleanup(ui,previous,size)

func run(ui,saver) -> void:
	await _ui(ui,saver)
	await _implementation_ui(ui,saver)
	_alliance_contract(saver)
	await _cooperation_followup(ui,saver)
	await _alliance_ui(ui,saver)
	_resource_evidence(saver)
	_duration(saver)
	_matrix(saver)
	print("NATIONAL_POLICY_SUBCHECKS ",n," failures ",failures)
