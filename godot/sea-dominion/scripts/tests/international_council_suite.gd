extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const World=preload("res://scripts/core/council_world.gd")
var n:=0
var failures:=0
func check(ok:bool,msg:String):
	n+=1
	if not ok:failures+=1;push_error(msg)
func frames(tree:SceneTree):
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame

func run(ui,saver):
	var original=ui.campaign
	var tree:SceneTree=ui.get_tree()
	var size:=tree.root.size
	var count:=0
	for side:String in Game.GOALS.data:
		for i:int in range(Game.YEARS.size()):
			var g:=Game.new()
			var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[i])]["defaults"][side]["4"].duplicate()
			check(g.start(side,i,peers),"International historical opening "+side+str(i))
			Historic.configure_regular(g);g.enable_staff_council()
			var snapshot:Dictionary=saver.snapshot(g)
			var opening:=World.opening(g,0)
			var info:=World.context(g,opening)
			check(not info.is_empty() and opening["stocks"]==g.economy.resources and opening["cash"]==g.economy.gold,"Actual country opening data "+side+str(i))
			for peer:String in peers:
				if peer!=side:check(World.relation(opening,side,peer)==g.diplomacy.relation(side,peer),"Actual participant relation "+side+peer)
			var focus:String=g.regular_quarter_focus(0)
			var alternatives:=World.options(g,focus,info)
			if g.NationalPolicyPlan.enabled(g):
				check(alternatives.size()==3 and World.mission_order(info)[0]==alternatives[0]["policy"],"Three distinct real mission options "+side+str(i))
			check(saver.snapshot(g)==snapshot,"Mission review read-only "+side+str(i))
			var loaded:=Game.new()
			check(saver.restore(loaded,JSON.parse_string(JSON.stringify(snapshot))) and World.opening(loaded,0)==opening,"Opening state persists "+side+str(i))
			count+=1
	check(count==162,"All 162 country/campaign openings assessed")
	var g:=Game.new()
	check(g.start("pt",1,["pt","uk","de","fr","es"]),"PT international test")
	Historic.configure_regular(g);g.enable_staff_council()
	var opening:=World.opening(g,0)
	var original_open_context:=World.context(g,opening)
	# Explicit synthetic state change exercises later-turn observation;
	# not represented as AI causation.
	g.diplomacy.change("pt","uk","ally")
	g.diplomacy.change("uk","es","war")
	g.economy.resources["food"]=1
	var current:=World.context(g,World.capture(g))
	check(current["priority"]=="food" and World.mission_order(current)[0]=="security" and World.context(g,World.opening(g,0))==original_open_context,"Mid-quarter priorities change without rewriting opening")
	check(current["conflicts"].any(func(c):return c["peer"]=="es" and c["other"]=="uk"),"Third-country current conflicting interests are observed")
	var baseline:Dictionary=saver.snapshot(g)
	ui.campaign=g;ui.playtest_session=false
	ui._close_council();ui._show_game();ui._refresh_campaign()
	for width:int in [360,412,1440]:
		tree.root.size=Vector2i(width,740 if width<500 else 900)
		ui._toggle_advisors();ui._choose_advisor_category("priority")
		await frames(tree)
		var card:Control=ui.advisor_details.find_child("InternationalCouncil",true,false)
		check(card!=null and card.is_visible_in_tree(),"Actual UI context "+str(width))
		var button:Button=card.find_child("InternationalMission_security",true,false) if card!=null else null
		check(button!=null and button.size.y>=44 and button.get_global_rect().end.x<=float(ui.advisor_dialog.size.x)+1,"Mission touch width "+str(width))
		if button!=null:
			button.pressed.emit();await frames(tree)
			check(is_instance_valid(ui.civic_review) and saver.snapshot(g)==baseline,"Review does not charge "+str(width))
			if is_instance_valid(ui.civic_review):ui.civic_review.canceled.emit();await frames(tree)
		var peer_button:Button=card.find_child("InternationalDiplomacy",true,false) if card!=null else null
		if is_instance_valid(peer_button):
			peer_button.pressed.emit();await frames(tree)
			var back:Button=ui.advisor_details.find_child("CouncilTradePolicyReturn",true,false)
			check(ui.advisor_category=="foreign" and back!=null and saver.snapshot(g)==baseline,"Foreign view is read-only")
			if back!=null:back.pressed.emit();await frames(tree)
			check(ui.advisor_category=="priority","Return to same agenda")
		ui._close_council()
	# Existing policy confirmation remains the only command path.
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(tree)
	var mission:Button=ui.advisor_details.find_child("InternationalMission_security",true,false)
	if mission!=null:
		mission.pressed.emit();await frames(tree)
		if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit();await frames(tree)
	check(g.NationalPolicyPlan.active(g).get("policy")=="security" and g.economy.policy=="security" and g.economy.gold==baseline["economy"]["gold"],"Confirmed mission has real policy, not fictitious charge")
	var offer:Button=ui.advisor_details.find_child("InternationalForeignOffer_0",true,false)
	check(offer!=null,"Available real diplomatic option")
	if offer!=null:
		var prior_cash:int=g.economy.gold
		var prior_treaties:int=g.government.treaties.size()
		offer.pressed.emit();await frames(tree)
		check(is_instance_valid(ui.civic_review) and g.economy.gold==prior_cash,"Diplomatic alternative freshly reviewed before spending")
		if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit();await frames(tree)
		check(g.government.treaties.size()==prior_treaties+1 and g.economy.gold==prior_cash-30,"Existing real treaty terms and charge are authoritative")
	ui._close_council()
	check(g.advance(),"Actual month settlement")
	check(g.NationalPolicyPlan.active(g).get("months",[]).size()==1,"Selected mission tracks actual month")
	var monthly:=World.monthly(g)
	check(monthly.any(func(r):return r["own"] and "uk" in [r["a"],r["b"]]),"Actual observed player relationship change carried to second meeting")
	check(monthly.any(func(r):return not r["own"] and "uk" in [r["a"],r["b"]] and "es" in [r["a"],r["b"]]),"Real third-country relation observation is linked")
	check(g.advance() and g.advance(),"Actual second and third month settlements")
	check(not World.opening(g,1).is_empty() and g.national_policy_plan["current"].get("months",[]).size()==3,"Quarter and three-month result from real settlement")
	var loaded:=Game.new()
	var saved:Dictionary=saver.snapshot(g)
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saved))) and loaded.national_policy_plan==g.national_policy_plan and World.opening(loaded,1)==World.opening(g,1),"Mission, results and international quarter survive restore")
	saved.erase("international_opening")
	for r:Dictionary in saved["chronicle"]:r.erase("international_before");r.erase("international_after")
	var legacy:=Game.new()
	check(saver.restore(legacy,saved) and World.opening(legacy,0).is_empty() and World.opening(legacy,1).is_empty() and World.monthly(legacy).is_empty(),"Old save does not fabricate international history")
	ui._close_council();ui.campaign=original;ui._show_game();ui._refresh_campaign()
	tree.root.size=size
	await frames(tree)
	print("INTERNATIONAL_COUNCIL_CHECKS ",n," failures ",failures)
