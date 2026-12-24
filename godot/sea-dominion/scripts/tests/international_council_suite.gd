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

func _civil_exchange_followup(ui,saver) -> void:
	var original=ui.campaign
	var size:Vector2i=ui.get_tree().root.size
	var g:=Game.new()
	check(g.start("pt",0,["pt","uk","fr","es","de"]),"Civil trade fixture starts")
	Historic.configure_regular(g);g.enable_staff_council()
	# Synthetic stocks deliberately force a three-month commercial test. The
	# matrix below is separate from this controlled shortage fixture.
	g.diplomacy.change("es","fr","peace")
	g.diplomacy.change("es","pt","ally")
	g.diplomacy.change("fr","pt","ally")
	g.diplomacy.change("es","uk","ally")
	g.diplomacy.change("fr","uk","war")
	var buyer=g.ai.economies["es"]
	var supplier=g.ai.economies["fr"]
	for month:int in range(3):
		for peer:String in g.ai.economies:
			g.ai.economies[peer].resources["food"]=140
			g.ai.economies[peer].gold=500
		buyer.resources["food"]=20
		supplier.resources["food"]=300
		var prior:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn-1)
		g.ai.last_actions.clear()
		var player:Dictionary=g.monthly_snapshot()
		var export_pool:Dictionary=g.trade.foreign.duplicate(true)
		g.ai._civilian_exchange(g,prior)
		var rows:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn)
		check(rows.size()==1 and rows[0]["side"]=="es" and rows[0]["supplier"]=="fr" and rows[0]["streak"]==month+1,"AI selects real shortage, supplier and repeat agreement")
		check(buyer.resources["food"]==32 and supplier.resources["food"]==288 and buyer.gold==476 and supplier.gold==524,"Conserved AI food and cash, actual delivery")
		check(g.monthly_snapshot()==player and g.trade.foreign==export_pool,"No player charge or synthetic export debit")
		if month==2:check(rows[0]["decision"]=="third_conflict" and rows[0]["third"]=="uk" and g.diplomacy.relation("es","fr")=="peace","Third country blocks alliance but trade remains")
		g.turn+=1
	# Maintain an actual recent receipt across a month with no delivery.
	var receipt:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn-1)
	var previous_action:Array=g.ai.last_actions.duplicate(true)
	g.chronicle.append({"turn":g.turn,"before":g.monthly_snapshot(),"after":g.monthly_snapshot(),"income":0,"upkeep":0,"civil_exchanges":receipt})
	g.ai.last_actions.clear();g.turn+=1
	check(g.ai.civil_history(g)==receipt,"Previous fulfilled commerce remains visible during a skipped month")
	g.turn-=1;g.ai.last_actions=previous_action;g.chronicle.pop_back()
	var saved:Dictionary=saver.snapshot(g)
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saved))) and restored.ai.civil_receipts(restored,restored.ai.last_actions,restored.turn-1)==g.ai.civil_receipts(g,g.ai.last_actions,g.turn-1),"AI receipt and streak survive save/load")
	ui.campaign=g;ui.playtest_session=false;ui._close_council();ui._show_game();ui._refresh_campaign()
	ui.get_tree().root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(ui.get_tree())
	var node:Control=ui.advisor_details.find_child("InternationalCivilReceipt_0",true,false)
	var link:Button=ui.advisor_details.find_child("InternationalCivilPeer_0",true,false)
	check(node!=null and link!=null and link.size.y>=44,"Next meeting shows real AI result with usable link")
	if link!=null:
		link.pressed.emit();await frames(ui.get_tree())
		check(ui.advisor_category=="foreign" and ui.foreign_council_partner=="fr" and saver.snapshot(g)==saved,"AI report opens actual partner read-only")
	ui._close_council()
	g.diplomacy.change("fr","uk","peace")
	buyer.resources["food"]=20;supplier.resources["food"]=300
	buyer.gold=500;supplier.gold=500
	var prior:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn-1)
	g.ai.last_actions.clear()
	g.ai._civilian_exchange(g,prior)
	var accepted:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn)
	check(accepted.size()==1 and accepted[0]["decision"]=="accepted" and g.diplomacy.relation("es","fr")=="ally" and g.diplomacy.relation("fr","es")=="ally","Fulfilled trade and compatible third-country ties form actual mutual agreement")
	check(buyer.gold==446 and supplier.gold==494,"Alliance charges both actual AI treasuries")
	check(g.ai.civil_receipts(g,[{"action":"civil_exchange","month":g.turn,"side":"es","supplier":"fr","amount":999} ],g.turn).is_empty(),"Malformed legacy receipt rejected")
	var observed:=World.capture(g)
	g.diplomacy.change("es","fr","peace")
	var before_relation:=World.capture(g)
	g.diplomacy.change("es","fr","ally")
	check(World.changes(g,before_relation,observed).any(func(r):return not r["own"] and r["before"]=="peace" and r["after"]=="ally"),"New AI alliance affects existing third-country council context")
	g.diplomacy.change("es","fr","war")
	buyer.resources["food"]=0;supplier.resources["food"]=300
	buyer.gold=500;supplier.gold=500
	g.ai.last_actions.clear();g.ai._civilian_exchange(g,[])
	check(g.ai.civil_receipts(g,g.ai.last_actions,g.turn).is_empty() and buyer.resources["food"]==0 and buyer.gold==500,"No trade with current adversary")
	g.diplomacy.change("es","fr","peace");buyer.gold=75
	g.ai.last_actions.clear();g.ai._civilian_exchange(g,[])
	check(g.ai.civil_receipts(g,g.ai.last_actions,g.turn).is_empty() and buyer.gold==75,"No trade spends protected cash reserve")

	var monthly:=Game.new()
	check(monthly.start("pt",0,["pt","es","fr"]),"Integrated AI commerce settlement starts")
	Historic.configure_regular(monthly);monthly.enable_staff_council()
	monthly.diplomacy.change("es","fr","peace")
	monthly.ai.economies["es"].resources["food"]=0
	monthly.ai.economies["fr"].resources["food"]=350
	monthly.ai.economies["es"].gold=1500;monthly.ai.economies["fr"].gold=1500
	check(monthly.advance(),"Integrated game month completes")
	var actual:Array[Dictionary]=monthly.ai.civil_receipts(monthly,monthly.ai.last_actions,monthly.turn-1)
	check(not actual.is_empty() and monthly.last_settlement_record().get("civil_exchanges",[])==actual,"Game settlement journals actual AI exchanges")
	var monthly_load:=Game.new()
	check(saver.restore(monthly_load,JSON.parse_string(JSON.stringify(saver.snapshot(monthly)))) and monthly_load.ai.civil_history(monthly_load)==actual,"Actual monthly commerce history survives save")
	ui.campaign=original;ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=size
	await frames(ui.get_tree())

func _recommended_scope_followup(ui,saver) -> void:
	var scenario=preload("res://scripts/core/scenario_state.gd")
	var count:=0
	for side:String in Game.GOALS.data:
		for year:int in Game.YEARS:
			var peers:Array=scenario.recommended_participants(side,year)
			check(peers.size()>=4 and peers.size()<=14 and peers[0]==side and peers.all(func(p):return Game.GOALS.data.has(p) and peers.count(p)==1),"Recommendation valid "+side+str(year))
			count+=1
	check(count==162 and scenario.recommended_participants("us",1939).size()==8 and scenario.recommended_participants("us",1944).size()==14 and scenario.recommended_participants("pt",1944).size()==5,"Different campaign and national sizes")
	var previous=ui.campaign
	var old_side:String=ui.chosen_side
	var old_year:int=ui.chosen_year
	var old_scope=ui._selected(ui.start_scope,0)
	var old_goal=ui._selected(ui.start_goal,"national")
	var old_manual:bool=ui.participant_toggle.button_pressed
	var old_peers:Array=ui.manual_participants.duplicate()
	ui.participant_toggle.set_pressed_no_signal(false)
	ui.chosen_side="us";ui.chosen_year=5
	ui._select_value(ui.start_scope,0);ui._select_value(ui.start_goal,"national")
	# _country_preview_year reads start_year; the exact setup scope can be
	# compared against the actual selected year without forcing a new campaign.
	var selected_year:int=ui._country_preview_year()
	check(ui._active_participants()==scenario.recommended_participants("us",selected_year),"Actual default setup chooses recommendation")
	ui._select_value(ui.start_scope,4)
	check(ui._active_participants().size()==4,"Explicit compact legacy mode retained")
	ui._select_value(ui.start_goal,"world")
	check(ui._active_participants().size()==27,"World goal retains 27 countries")
	ui._select_value(ui.start_goal,"national");ui._select_value(ui.start_scope,0)
	ui.participant_toggle.set_pressed_no_signal(true);ui.manual_participants=["us","ca"]
	check(ui._active_participants()==["us","ca"],"Manual choice remains authoritative")
	ui.participant_toggle.set_pressed_no_signal(old_manual);ui.manual_participants=old_peers
	ui.chosen_side=old_side;ui.chosen_year=old_year;ui._select_value(ui.start_scope,old_scope);ui._select_value(ui.start_goal,old_goal)
	var g:=Game.new()
	check(g.start("pt",0,scenario.recommended_participants("pt",1939)),"Recommended game starts")
	Historic.configure_regular(g);g.enable_staff_council()
	var original_fleets:int=g.naval.fleets.size()
	var historical_ports:Array=g.ports.duplicate(true)
	g.ai.enable_background(g)
	check(g.ports==historical_ports,"Background initialization preserves every live port")
	check(g.participants.size()==5 and g.ai.background_economies.size()==22 and g.naval.fleets.size()==original_fleets,"All countries represented without fleet inflation")
	var core=g.ai.economies["es"]
	var offstage=g.ai.background_economies["br"]
	for e in g.ai._civil_actors().values():
		e.gold=500;e.resources["food"]=140
	core.resources["food"]=0;offstage.resources["food"]=800
	var before=g.monthly_snapshot()
	g.ai._civilian_exchange(g,[])
	var receipt:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn)
	check(receipt.any(func(r):return r["side"]=="es" and r["supplier"]=="br") and core.resources["food"]==12 and core.gold==476 and offstage.resources["food"]==788 and offstage.gold==524,"Offstage export really changes core resources and both wallets")
	check(g.monthly_snapshot()==before and not g.participants.has("br") and not g.diplomacy.relations.has("br"),"No invisible player charge or false active diplomacy")
	g.turn+=1
	g.ports[14]["port"]=5;g.ports[14]["damage"]=32
	var stored:Dictionary=saver.snapshot(g)
	var loaded:=Game.new()
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(stored))) and loaded.ai._background_snapshot()==g.ai._background_snapshot() and loaded.ai.civil_history(loaded)==g.ai.civil_history(g),"Background wallets and receipts survive load")
	check(int(loaded.ports[14]["port"])==5 and int(loaded.ports[14]["damage"])==32,"Restoring background preserves damaged and improved saved ports")
	var legacy:Dictionary=stored.duplicate(true);legacy["ai_staff"].erase("background")
	var old:=Game.new()
	check(saver.restore(old,legacy) and old.ai.background_economies.is_empty(),"Existing save never silently activates background countries")
	g.ai.economies["es"].resources["food"]=0;g.ai.background_economies["br"].resources["food"]=800
	check(g.advance(),"Recommended actual monthly settlement advances")
	check(not g.last_settlement_record().get("civil_exchanges",[]).is_empty() and g.ai.background_economies.size()==22,"Background economy settles and journals commerce")
	ui.campaign=g;ui._close_council();ui._show_game();ui._refresh_campaign()
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(ui.get_tree())
	check(ui.advisor_details.find_child("InternationalBackground",true,false)!=null,"Next meeting distinguishes background civil countries")
	ui._close_council();ui.campaign=previous;ui._show_game();ui._refresh_campaign();await frames(ui.get_tree())

func _civil_pact_followup(ui,saver) -> void:
	var previous=ui.campaign
	var old_size:Vector2i=ui.get_tree().root.size
	var g:=Game.new()
	check(g.start("pt",0,["pt","es","fr","uk","de"]),"Pact fixture starts")
	Historic.configure_regular(g);g.enable_staff_council();g.ai.enable_background(g);g.ai.enable_civil_pacts(g)
	var buyer=g.ai.economies["es"]
	var seller=g.ai.background_economies["br"]
	var actors:Dictionary=g.ai._civil_actors()
	for e in actors.values():e.resources["food"]=140;e.gold=500
	buyer.resources["food"]=0;seller.resources["food"]=800
	var player:Dictionary=g.monthly_snapshot()
	g.ai._civilian_exchange(g,[])
	check(g.ai.civil_pacts.has("es") and g.ai.civil_pacts.get("es",{}).get("supplier")=="br" and g.ai.civil_pacts.get("es",{}).get("until")==4,"Actual delivery creates time-bounded offstage pact")
	check(buyer.resources["food"]==12 and buyer.gold==476 and seller.resources["food"]==788 and seller.gold==524,"Signing does not invent instant additional goods or charges")
	check(g.monthly_snapshot()==player,"Pact does not spend player funds")
	g.turn+=1
	check(g.ai.pact_events(g).any(func(r):return r["state"]=="signed" and r["side"]=="es"),"New pact is a recorded next-month diplomatic event")
	var loaded:=Game.new()
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and loaded.ai.pact_enabled and loaded.ai.civil_pacts==g.ai.civil_pacts,"Pact terms survive save and restore")
	ui.campaign=g;ui.playtest_session=false;ui._close_council();ui._show_game();ui._refresh_campaign()
	ui.get_tree().root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(ui.get_tree())
	check(ui.advisor_details.find_child("InternationalPacts",true,false)!=null and ui.advisor_details.find_child("InternationalPactEvent_0",true,false)!=null,"Actual mobile-width next meeting renders pact and event")
	ui._close_council()
	buyer.resources["food"]=0;seller.resources["food"]=800
	buyer.gold=500;seller.gold=500;g.ai.last_actions.clear()
	g.ai._civilian_exchange(g,[])
	var deliveries:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn)
	check(deliveries.any(func(r):return r["side"]=="es" and r.get("pact",false) and r["amount"]==18) and buyer.resources["food"]==18 and buyer.gold==464 and seller.resources["food"]==782 and seller.gold==536,"Next month actual contracted capacity 18 versus spot 12")
	check(g.ai.civil_pacts.get("es",{}).get("delivered")==18,"Pact progress is actual delivery")
	g.turn+=1
	check(g.ai.pact_events(g).any(func(r):return r["state"]=="fulfilled" and r["amount"]==18),"Following council sees real execution")
	# Two months of actual need but insufficient cash terminates commitment.
	for month:int in range(2):
		buyer.resources["food"]=0;buyer.gold=75
		seller.resources["food"]=800
		g.ai.last_actions.clear();g.ai._civilian_exchange(g,[])
		g.turn+=1
	check(not g.ai.civil_pacts.has("es") and g.ai.pact_events(g).any(func(r):return r["state"]=="ended" and r["reason"]=="two_misses"),"Two verified missed months end pact, no fabricated delivery")
	# Refusal must not prevent legal spot commerce or fabricate an alliance.
	buyer.resources["food"]=0;buyer.gold=500;seller.resources["food"]=162;seller.gold=500
	g.ai.last_actions.clear();g.ai._civilian_exchange(g,[])
	var spot:Array[Dictionary]=g.ai.civil_receipts(g,g.ai.last_actions,g.turn)
	check(spot.any(func(r):return r["side"]=="es" and r["amount"]==12) and not g.ai.civil_pacts.has("es"),"Supplier reserve causes agreement refusal after real spot trade")
	g.turn+=1
	check(g.ai.pact_events(g).any(func(r):return r["state"]=="refused" and r["reason"]=="stock"),"Refused accord reason appears in following meeting")
	# A competing commitment is a refusal, not an artificial diplomatic break.
	var contest:=Game.new()
	check(contest.start("pt",0,["pt","es","fr","uk","de"]),"Core diplomatic fixture starts")
	Historic.configure_regular(contest);contest.enable_staff_council();contest.ai.enable_civil_pacts(contest)
	contest.diplomacy.change("es","fr","peace");contest.diplomacy.change("es","uk","ally");contest.diplomacy.change("fr","uk","war")
	for e in contest.ai._civil_actors().values():e.gold=500;e.resources["food"]=140
	contest.ai.economies["es"].resources["food"]=0;contest.ai.economies["fr"].resources["food"]=500
	contest.ai._civilian_exchange(contest,[]);contest.turn+=1
	check(contest.ai.pact_events(contest).any(func(r):return r["state"]=="refused" and r["reason"]=="third_conflict") and contest.diplomacy.relation("es","fr")=="peace","Third-country conflict refuses accord without changing political relation")
	# Normal month, followed by actual journal and reload. No synthetic
	# relationship changes are required to form the background trade pact.
	var actual:=Game.new()
	check(actual.start("pt",0,["pt","es","fr","uk","de"]),"Full monthly pact fixture starts")
	Historic.configure_regular(actual);actual.enable_staff_council();actual.ai.enable_background(actual);actual.ai.enable_civil_pacts(actual)
	for e in actual.ai._civil_actors().values():e.gold=1500;e.resources["food"]=140
	actual.ai.economies["es"].resources["food"]=0;actual.ai.background_economies["br"].resources["food"]=900
	check(actual.advance(),"Real campaign advances with accord proposals")
	var journal:Array=actual.last_settlement_record().get("civil_pact_events",[])
	check(not journal.is_empty() and journal==actual.ai.pact_events(actual),"Actual game journals accord outcomes")
	var actual_load:=Game.new()
	check(saver.restore(actual_load,JSON.parse_string(JSON.stringify(saver.snapshot(actual)))) and actual_load.ai.pact_history(actual_load)==actual.ai.pact_history(actual),"Pact journal survives actual monthly save")
	# Exercise expiry without manufacturing demand or delivered goods.
	var exp:=Game.new()
	check(exp.start("pt",0,["pt","es","fr"]),"Expiry fixture starts")
	Historic.configure_regular(exp);exp.enable_staff_council();exp.ai.enable_civil_pacts(exp)
	exp.diplomacy.change("es","fr","peace")
	for e in exp.ai._civil_actors().values():e.gold=500;e.resources["food"]=140
	exp.ai.economies["es"].resources["food"]=0;exp.ai.economies["fr"].resources["food"]=800
	exp.ai._civilian_exchange(exp,[])
	check(exp.ai.civil_pacts.has("es"),"Expiry fixture has actual commercial pact")
	for month:int in range(2,6):
		exp.turn=month
		exp.ai.economies["es"].resources["food"]=140;exp.ai.last_actions.clear()
		exp.ai._civilian_exchange(exp,[])
	exp.turn+=1
	check(not exp.ai.civil_pacts.has("es") and exp.ai.pact_events(exp).any(func(r):return r["state"]=="expired"),"Expiry closes agreement instead of perpetual auto-renew")
	var legacy:Dictionary=saver.snapshot(g);legacy["ai_staff"].erase("civil_pacts")
	var old:=Game.new()
	check(saver.restore(old,legacy) and not old.ai.pact_enabled and old.ai.civil_pacts.is_empty(),"Old campaign does not invent pacts")
	ui.campaign=previous;ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=old_size;await frames(ui.get_tree())

func _diplomatic_traits_followup(ui,saver) -> void:
	var prior=ui.campaign
	var old_size:Vector2i=ui.get_tree().root.size
	var g:=Game.new()
	check(g.start("pt",0,["pt","us","uk","ca","se","no","fi"]),"Trait fixture starts")
	Historic.configure_regular(g);g.enable_staff_council();g.ai.enable_civil_pacts(g);g.ai.enable_diplomatic_traits(g)
	var actors:Dictionary=g.ai._civil_actors()
	for a:String in g.participants:
		for b:String in g.participants:
			if a!=b:g.diplomacy.change(a,b,"peace")
	var seen:Dictionary={}
	for country:String in Game.GOALS.data:
		var p:Dictionary=g.ai.trait_profile(g,country)
		check(p.get("label","")!="" and p.has("proof") and p.has("alliance_min") and int(p["reserve"])>=0,"All nation personalities configured "+country)
		var key:String=str([p["ally"],p["peace"],p["reserve"],p["stock"],p["proof"],p["alliance_min"],p["region"]])
		seen[key]=true
	check(seen.size()==27,"27 distinct policy parameter sets at 1939 start")
	var before:Dictionary=g.monthly_snapshot()
	var uk_quote:Dictionary=g.government.alliance_quote(g,"uk")
	var se_quote:Dictionary=g.government.alliance_quote(g,"se")
	check(not uk_quote.has("error") and not se_quote.has("error") and int(uk_quote["minimum"])<int(se_quote["minimum"]) and uk_quote["personality"]!=se_quote["personality"],"Same player alliance offer uses target personality requirements")
	check(g.monthly_snapshot()==before,"Personality review spends nothing")
	g.diplomacy.change("us","uk","ally")
	var pre_ally:int=g.ai._partner_score(g,"us","uk",300)
	var pre_neutral:int=g.ai._partner_score(g,"us","ca",300)
	var pre:String=g.ai.trait_profile(g,"us")["label"]
	g.turn=28
	var post_ally:int=g.ai._partner_score(g,"us","uk",300)
	var post_neutral:int=g.ai._partner_score(g,"us","ca",300)
	check(pre_neutral>pre_ally and post_ally>post_neutral and pre!=g.ai.trait_profile(g,"us")["label"],"US period changes actual partner ranking")
	g.turn=1
	for e in actors.values():e.gold=500;e.resources["food"]=500
	g.ai._pact_offer(g,actors,"uk","ca",5)
	g.ai._pact_offer(g,actors,"se","no",5)
	check(g.ai.civil_pacts.has("uk") and not g.ai.civil_pacts.has("se"),"Same delivered quantity produces different trade pact acceptance")
	g.turn+=1
	check(g.ai.pact_events(g).any(func(r):return r["side"]=="se" and r["reason"]=="proof"),"Actual cautious-country refusal explained")
	g.ai.civil_pacts.clear();g.ai.last_actions.clear()
	g.ai._pact_offer(g,actors,"se","no",5,3)
	check(g.ai.civil_pacts.has("se"),"Verified repeat trade overcomes higher proof condition")
	g.ai.civil_pacts.clear();g.ai.last_actions.clear()
	for e in actors.values():e.gold=500;e.resources["food"]=140
	actors["se"].gold=85;actors["se"].resources["food"]=0
	actors["ca"].gold=85;actors["ca"].resources["food"]=0
	actors["no"].resources["food"]=700;actors["fi"].resources["food"]=700
	g.ai._civilian_exchange(g,[])
	check(actors["se"].gold==85 and actors["se"].resources["food"]==0 and actors["ca"].gold<85 and actors["ca"].resources["food"]>0,"Different treasury priorities affect actual purchases")
	g.turn+=1
	var stored:Dictionary=saver.snapshot(g)
	var loaded:=Game.new()
	check(saver.restore(loaded,JSON.parse_string(JSON.stringify(stored))) and loaded.ai.traits_enabled and loaded.ai.trait_profile(loaded,"se")==g.ai.trait_profile(g,"se"),"Trait mode and era profile survive save")
	var legacy:Dictionary=stored.duplicate(true);legacy["ai_staff"].erase("diplomatic_traits")
	var old:=Game.new()
	check(saver.restore(old,legacy) and not old.ai.traits_enabled and old.ai.trait_profile(old,"se")["label"]=="공통 기준","Old saves retain former diplomacy rules")
	ui.campaign=g;ui._close_council();ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(ui.get_tree())
	check(ui.advisor_details.find_child("InternationalDiplomaticTraits",true,false)!=null,"Actual council displays diplomatic personality")
	ui._close_council();ui.campaign=prior;ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=old_size;await frames(ui.get_tree())

func _ai_strategy_followup(ui,saver) -> void:
	var previous=ui.campaign
	var old_size:Vector2i=ui.get_tree().root.size
	var g:=Game.new()
	check(g.start("pt",0,["pt","es","uk","de","se"]),"AI national strategy fixture starts")
	Historic.configure_regular(g);g.enable_staff_council();g.ai.enable_background(g);g.ai.enable_civil_pacts(g);g.ai.enable_diplomatic_traits(g)
	var actors:Dictionary=g.ai._civil_actors()
	for e in actors.values():
		e.gold=600;e.resources["food"]=500;e.resources["steel"]=100;e.resources["parts"]=100
	var player:Dictionary=g.monthly_snapshot()
	var targets:Dictionary=g.victory.targets.duplicate(true)
	g.ai.enable_national_strategy(g)
	check(g.ai.national_strategy.size()==26 and not g.ai.national_strategy.has(g.side),"Every non-player country has its own actual plan")
	check(g.ai.national_strategy["es"]["focus"]=="commerce" and g.ai.national_strategy["fi"]["focus"]=="food" and g.ai.national_strategy["de"]["focus"]=="industry","Different national objectives choose different actual focus")
	check(g.monthly_snapshot()==player and g.victory.targets==targets,"Planning does not alter player budget or victory conditions")
	for month:int in range(3):
		for e in actors.values():e.resources["food"]=500
		check(g.advance(),"Real quarter month "+str(month+1))
	var old:Dictionary=g.ai.national_strategy["es"].duplicate(true)
	check(old["months"]==3 and old["actual"]==0 and old["status"]=="missed" and old["target"]==12,"Actual lack of deliveries causes failed quarter, no invented progress")
	var saved:Dictionary=saver.snapshot(g)
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(saved))) and restored.ai.strategy_enabled and restored.ai.national_strategy==g.ai.national_strategy,"Quarter plans with actual results persist")
	g.ai._strategy_begin(g)
	var next:Dictionary=g.ai.national_strategy["es"]
	check(next["focus"]!="commerce" and next["reason"]=="adaptation" and next["previous"]["status"]=="missed","Failed commerce changes next quarter based on actual result")
	check(g.advance() and g.ai.economies["es"].policy==next["policy"] and g.ai.national_strategy["es"]["months"]==1,"Next real settlement executes selected policy")
	var background=g.ai.background_economies["fi"]
	check(background.policy==g.ai.national_strategy["fi"]["policy"],"Offstage economy executes its own national policy")
	var terms:Dictionary=background.policy_month_terms(g.ports,"fi")
	check(background.last_policy_effect["gold"]==int(terms["income"])-int(terms["cost"]),"AI economic policy terms are real treasury effects")
	var legacy:Dictionary=saver.snapshot(g);legacy["ai_staff"].erase("national_strategy")
	var old_game:=Game.new()
	check(saver.restore(old_game,legacy) and not old_game.ai.strategy_enabled and old_game.ai.national_strategy.is_empty(),"Old save does not invent past strategies")
	ui.campaign=g;ui.playtest_session=false;ui._close_council();ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(ui.get_tree())
	var more:Button=ui.advisor_details.find_child("InternationalAIStrategyMore",true,false)
	check(ui.advisor_details.find_child("InternationalAIStrategy",true,false)!=null and more!=null and more.size.y>=44,"Real next meeting shows compact AI strategic report")
	if more!=null:
		more.pressed.emit();await frames(ui.get_tree())
		check(ui.advisor_details.find_child("InternationalAIStrategy_fi",true,false).is_visible_in_tree(),"Background national strategy accessible in expanded report")
	ui._close_council();ui.campaign=previous;ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=old_size;await frames(ui.get_tree())

func _civil_competition_followup(ui,saver) -> void:
	var original=ui.campaign
	var old_size:Vector2i=ui.get_tree().root.size
	var g:=Game.new()
	check(g.start("pt",0,["pt","es","fr","uk","de"]),"Competition fixture starts")
	Historic.configure_regular(g);g.enable_staff_council();g.ai.enable_background(g);g.ai.enable_civil_pacts(g);g.ai.enable_diplomatic_traits(g);g.ai.enable_national_strategy(g);g.ai.enable_trade_competition(g)
	var a:Dictionary=g.ai._civil_actors()
	for side:String in a:
		a[side].gold=500;a[side].resources["food"]=140
	g.diplomacy.change("es","fr","peace");g.diplomacy.change("uk","fr","peace")
	a["es"].resources["food"]=125;a["uk"].resources["food"]=120;a["fr"].resources["food"]=400
	g.ai.national_strategy["fr"]["focus"]="cash";g.ai.national_strategy["fr"]["policy"]="trade"
	var before:Dictionary=g.monthly_snapshot()
	var cash:int=0;var food:int=0
	for side:String in a:cash+=a[side].gold;food+=a[side].resources["food"]
	g.ai._civilian_exchange(g,[])
	check(g.ai.competition_history.size()==1,"A real scarce supplier awards one of two bidders")
	if g.ai.competition_history.is_empty():return
	var record:Dictionary=g.ai.competition_history[0]
	var loser:String=record["rival"];var winner:String=record["winner"]
	check(record["supplier"]=="fr" and winner in ["es","uk"] and loser in ["es","uk"] and winner!=loser,"Three actual countries in competition")
	check(int(record["won"])>0 and record["received"]==0 and record["alternative"]=="","Denied buyer observes unmet demand without invented cargo")
	check(a[winner].resources["food"]>125 if winner=="es" else a[winner].resources["food"]>120,"Actual winning buyer receives stock")
	var cash_after:int=0;var food_after:int=0
	for side:String in a:cash_after+=a[side].gold;food_after+=a[side].resources["food"]
	check(cash_after==cash and food_after==food and g.monthly_snapshot()==before,"Civilian competition conserves money and stock; no player debit")
	# Alternative supplier delivers in a fresh controlled month. The prior month
	# is deliberately cleared of pacts to isolate competition from pact priority.
	g.turn=2;g.ai.civil_pacts.clear();g.ai.last_actions.clear()
	for side:String in a:a[side].resources["food"]=140
	a["es"].resources["food"]=125;a["uk"].resources["food"]=120;a["fr"].resources["food"]=500
	a["de"].resources["food"]=170;g.diplomacy.change("es","de","peace");g.diplomacy.change("uk","de","peace")
	g.ai._civilian_exchange(g,[])
	var latest:Dictionary={}
	for row:Dictionary in g.ai.competition_history:
		if row["month"]==2:latest=row
	check(not latest.is_empty() and latest.get("alternative")=="de" and int(latest.get("received",0))>0,"Actual rival can negotiate alternate and receives real stock")
	g.turn=3
	var snap:Dictionary=saver.snapshot(g)
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(snap))) and restored.ai.competition_enabled and restored.ai.competition_history==g.ai.competition_history,"Negotiation outcomes persist and revalidate")
	var old:Dictionary=snap.duplicate(true);old["ai_staff"].erase("civil_competition")
	var legacy:=Game.new()
	check(saver.restore(legacy,old) and not legacy.ai.competition_enabled and legacy.ai.competition_history.is_empty(),"Older saved campaigns retain existing economics")
	# A failed quarter with actual unresolved contest changes the next plan.
	g.turn=4;a[loser].gold=500;a[loser].resources["food"]=500;a[loser].resources["steel"]=200;a[loser].resources["parts"]=200
	g.ai.national_strategy[loser]={"start":1,"focus":"commerce","policy":"trade","baseline":0,"target":12,"actual":0,"settled":3,"months":3,"status":"missed","reason":"identity"}
	g.ai._strategy_begin(g)
	check(g.ai.national_strategy[loser]["reason"]=="competition" and g.ai.national_strategy[loser]["focus"]=="food","Actual unmet prior competition changes next quarter policy")
	var response:Dictionary=g.ai.national_strategy[loser].get("supply_pressure",{})
	check(int(response.get("unmet",0))>=4 and int(response.get("months",0))>=1 and response.get("changed")==true,"Quarter response records actual denied quantity and change")
	check(g.ai.competition_reliability(loser,"fr",g.turn)<0 and g.ai.competition_reliability(loser,"de",g.turn)>0,"Actual losing supplier and delivered alternative influence next negotiations")
	var response_saved:Dictionary=saver.snapshot(g)
	var response_loaded:=Game.new()
	check(saver.restore(response_loaded,JSON.parse_string(JSON.stringify(response_saved))) and response_loaded.ai.national_strategy[loser].get("supply_pressure",{})==response,"Quarter response report survives save and reload")
	ui.campaign=g;ui.playtest_session=false;ui._close_council();ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=Vector2i(360,740)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(ui.get_tree())
	check(ui.advisor_details.find_child("InternationalCompetition",true,false)!=null and ui.advisor_details.find_child("InternationalCompetition_0",true,false)!=null,"Actual mobile council reports prior actual supply contest")
	check(ui.advisor_details.find_child("InternationalCompetitionGoal",true,false)!=null and ui.advisor_details.find_child("InternationalCompetitionPeer_1",true,false)!=null,"Mobile strategy council compares multiple affected core countries and real national goals")
	var review:Button=ui.advisor_details.find_child("InternationalCompetitionReview",true,false)
	check(review!=null and review.size.y>=44,"Relevant core country has a mobile-friendly trade review")
	if review!=null:
		review.pressed.emit();await frames(ui.get_tree())
		check(ui.advisor_category=="foreign","Competition review opens actual foreign council")
	ui._close_council();ui.campaign=original;ui._show_game();ui._refresh_campaign();ui.get_tree().root.size=old_size;await frames(ui.get_tree())

func _repeated_supply_response() -> void:
	var g:=Game.new()
	check(g.start("pt",0,["pt","es","fr","uk","de"]),"Repeated supply fixture starts")
	Historic.configure_regular(g);g.enable_staff_council();g.ai.enable_background(g);g.ai.enable_civil_pacts(g);g.ai.enable_diplomatic_traits(g);g.ai.enable_national_strategy(g);g.ai.enable_trade_competition(g)
	var a:Dictionary=g.ai._civil_actors()
	var denied:String=""
	for month:int in [1,2]:
		g.turn=month;g.ai.civil_pacts.clear();g.ai.last_actions.clear()
		for e in a.values():e.gold=500;e.resources["food"]=140;e.resources["steel"]=200;e.resources["parts"]=200
		a["es"].resources["food"]=125;a["uk"].resources["food"]=120;a["fr"].resources["food"]=400
		g.diplomacy.change("es","fr","peace");g.diplomacy.change("uk","fr","peace")
		g.ai.national_strategy["fr"]["focus"]="cash";g.ai.national_strategy["fr"]["policy"]="trade"
		g.ai._civilian_exchange(g,[])
		var actual:Array=g.ai.competition_history.filter(func(row):return row["month"]==month and row["supplier"]=="fr" and row["received"]==0)
		check(actual.size()==1,"Real repeat competition produces unmet delivery month "+str(month))
		if actual.is_empty():return
		if month==1:denied=actual[0]["rival"]
		else:check(actual[0]["rival"]==denied,"Same country suffers repeated shortage")
	g.turn=4
	for e in a.values():e.gold=500;e.resources["food"]=140;e.resources["steel"]=200;e.resources["parts"]=200
	a["fr"].resources["food"]=400
	a[denied].resources["food"]=120
	g.ai.national_strategy[denied]={"start":1,"focus":"food","policy":"security","baseline":120,"target":155,"actual":120,"settled":3,"months":3,"status":"missed","reason":"food"}
	# Same pre-quarter state, no legal supplier: preservation is rational.
	var saver=preload("res://scripts/save/campaign_save.gd").new()
	var blocked:=Game.new()
	check(saver.restore(blocked,JSON.parse_string(JSON.stringify(saver.snapshot(g)))),"Same actual two-month shortage restored for comparison")
	for peer:String in blocked.ai._civil_actors():
		if peer!=denied:blocked.diplomacy.change(denied,peer,"war")
	blocked.ai._strategy_begin(blocked)
	check(blocked.ai.national_strategy[denied]["focus"]!="commerce","No diversion to trade when a legal supplier is unavailable")
	g.ai._strategy_begin(g)
	var next:Dictionary=g.ai.national_strategy[denied]
	check(next["focus"]=="commerce" and next["policy"]=="trade" and next["reason"]=="competition","Repeated failed security response changes real policy when legal payable supplier exists")
	check(int(next.get("supply_pressure",{}).get("months",0))==2 and next["supply_pressure"]["changed"],"Actual repeated pressure retained as reason")
	check(g.advance() and g.ai._civil_actors()[denied].policy=="trade","Following month executes the newly selected trade policy")

func _first_open_and_treaty_preview(ui,saver) -> void:
	var original=ui.campaign
	var tree:SceneTree=ui.get_tree()
	var original_size:=tree.root.size
	var g:=Game.new()
	check(g.start("pt",0,["pt","uk","fr","es","de"]),"Council opening fixture")
	Historic.configure_regular(g);g.enable_staff_council()
	g.diplomacy.change("pt","fr","peace")
	g.economy.gold=500
	g.economy.resources["steel"]=0
	g.economy.resources["food"]=0
	g.economy.resources["parts"]=0
	g.trade.foreign["fr"]["steel"]=500
	g.trade.foreign["fr"]["food"]=500
	g.trade.foreign["fr"]["parts"]=500
	g.trade.routes.clear()
	var before:Dictionary=saver.snapshot(g)
	var preview:Dictionary=ui.BudgetPlan.treaty_trade_preview(g,"fr")
	check(not preview.is_empty() and preview["held_cash"]-preview["treaty_cash"]==30 and not preview["offers"].is_empty(),"Treaty cost and payable independent offers use actual forecast")
	for offer:Dictionary in preview.get("offers",[]):
		check(int(offer["delivered"])>0 and int(offer["paid"])==int(offer["delivered"])*int(offer["price"]) and int(offer["cash_due"])>=int(offer["reserve"]),"Individual offer preserves reserve and price arithmetic")
	check(saver.snapshot(g)==before,"Treaty review cannot commit or charge")
	ui._close_council();ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
	for resolution:Vector2i in [Vector2i(1280,720),Vector2i(360,780)]:
		ui._close_council();tree.root.size=resolution;await frames(tree)
		ui.council_last_tab="";ui.council_last_tab_turn=-1
		ui.council_scroll_positions.clear()
		ui._toggle_advisors();await frames(tree);await frames(tree)
		var area:Vector2=ui.get_viewport_rect().size
		var position:Vector2=Vector2(ui.advisor_dialog.position)
		var extent:Vector2=Vector2(ui.advisor_dialog.size)
		check(position.x>=0 and position.y>=0 and position.x+extent.x<=area.x+1 and position.y+extent.y<=area.y+1,"Fresh council is in viewport "+str(resolution))
		check(ui.advisor_scroll.scroll_vertical==0 and ui.advisor_details.find_child("PriorityBrief",true,false)!=null,"Fresh first agenda starts at top "+str(resolution))
		check(ui.regular_council_personnel.get_parent()==ui.advisor_note.get_parent() and ui.regular_council_personnel.size.y>=44,"Compact personnel navigation retains touch size")
		check(not ui._treaty_preview_lines("fr").is_empty() and saver.snapshot(g)==before,"UI treaty terms preserve game state")
	# Explicit synthetic third-country change tests the review link only.
	ui._render_month_international_followup(ui.advisor_details,[{"from":"fr","to":"es","region":1}])
	var link:Button=ui.advisor_details.find_child("MonthlyInternationalPeer_0",true,false)
	check(link!=null,"Third country month evidence generates follow-up")
	if link!=null:
		link.pressed.emit();await frames(tree)
		check(ui.advisor_category=="foreign" and ui.foreign_council_partner=="fr" and saver.snapshot(g)==before,"Follow-up opens diplomacy without assigning player credit or committing orders")
	ui._close_council();ui.campaign=original;tree.root.size=original_size
	ui._show_game();ui._refresh_campaign();await frames(tree)


# MUSE #350 actual-game P0: isolated balance mode, real conserved goods and
# cash, limited losses, current-turn defense, forecasts and save compatibility.
func _strategic_balance_review(saver) -> void:
	var g:=Game.new()
	check(g.start("pt",2,["pt","es","uk","fr"]),"P0 treaty scenario")
	Historic.configure_regular(g);g.enable_staff_council();g.strategic_balance_enabled=true
	g.diplomacy.change("pt","es","peace")
	check(g.government.treaty(g,"es"),"P0 explicit trade agreement")
	g.economy.resources["food"]=300;g.ai.economies["es"].resources["food"]=20
	g.ai.economies["es"].gold=500
	var wallet:int=g.economy.gold;var amount:int=g.economy.resources["food"]
	var buyer=g.ai.economies["es"];var peer_cash:int=buyer.gold;var peer_food:int=buyer.resources["food"]
	var sales:Array=g.StrategicBalance.treaty_exports(g)
	check(sales.size()==1 and sales[0]["peer"]=="es" and sales[0]["resource"]=="food","P0 actual surplus traded to real partner")
	if sales.size()==1:
		var row:Dictionary=sales[0]
		check(g.economy.gold==wallet+row["cash"] and buyer.gold==peer_cash-row["cash"] and g.economy.resources["food"]==amount-row["amount"] and buyer.resources["food"]==peer_food+row["amount"],"P0 cash and goods both conserved")
	g.diplomacy.change("pt","es","war")
	check(g.StrategicBalance.treaty_exports(g).is_empty(),"P0 war blocks treaty export")
	g.diplomacy.change("pt","es","peace");buyer.gold=75
	check(g.StrategicBalance.treaty_exports(g).is_empty(),"P0 other nation's reserve respected")
	var own_home:int=g.goal["home"]
	var fort_cost:int=g.government.defense_cost(g,g.ports[own_home]);var before:int=g.economy.gold
	check(fort_cost==35*(int(g.ports[own_home].get("fort",0))+1) and g.government.invest(g,own_home,"defense") and g.economy.gold==before-fort_cost and g.government.has_monthly_defense(g,own_home),"P0 paid current-month protective game rule")
	var load:=Game.new()
	check(saver.restore(load,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and load.strategic_balance_enabled and load.government.has_monthly_defense(load,own_home),"Protection and balance survive save")
	var budget:=preload("res://scripts/core/council_budget.gd").forecast(g)
	check(g.advance(),"P0 real settlement")
	var actual:Dictionary=g.StrategicBalance.resource_report(g.last_settlement_record())
	check(not actual.is_empty() and actual==budget["resource_usage"] and int(actual["used"]["oil"])>0,"P0 actual oil expense forecast and settlement match")
	check(own_home in g.last_settlement_record()["protected_ports"] and not g.government.has_monthly_defense(g,own_home),"P0 protective period expires after one turn")
	var snapshot:Dictionary=saver.snapshot(g)
	var restored:=Game.new()
	check(saver.restore(restored,JSON.parse_string(JSON.stringify(snapshot))) and restored.strategic_balance_enabled and restored.StrategicBalance.resource_report(restored.last_settlement_record())==actual,"P0 measured costs persist")
	snapshot.erase("strategic_balance_v1")
	var legacy:=Game.new()
	check(saver.restore(legacy,snapshot) and not legacy.strategic_balance_enabled and legacy.government.defense_cost(legacy,legacy.ports[own_home])==60*(int(legacy.ports[own_home].get("fort",0))+1),"P0 pre-upgrade saves retain previous rules")
	var jp:=Game.new()
	check(jp.start("jp",3,Game.GOALS.data.keys()),"P0 high-pressure Japan campaign")
	Historic.configure_regular(jp);jp.enable_staff_council();jp.strategic_balance_enabled=true
	var cap:int=jp.StrategicBalance.player_port_cap(jp)
	var exposed:Array=jp.current_port_alerts()
	var protected:int=-1
	for ix:int in exposed:
		if jp.government.invest(jp,ix,"defense"):
			protected=ix;break
	check(jp.advance(),"P0 high-pressure month completes")
	var events:Array=jp.last_settlement_record()["port_report"]["events"]
	check(events.filter(func(r):return r["own"] and r["from"]=="jp").size()<=cap and events.filter(func(r):return r["own"] and r["from"]=="jp").all(func(r):return int(r["port"]) in exposed and int(r["port"])!=protected),"P0 bounded actual losses after prior visible alerts; paid protection excludes that port")

func _trade_ledger_review(ui,saver) -> void:
	var g:=Game.new()
	check(g.start("pt",2,["pt","uk","es","fr","de"]),"Ledger fixture opens")
	Historic.configure_regular(g);g.enable_staff_council();g.strategic_balance_enabled=true
	g.diplomacy.change("pt","uk","peace")
	g.diplomacy.change("pt","es","peace")
	check(g.government.treaty(g,"es"),"Ledger fixture treaty")
	g.economy.gold=1500
	g.economy.resources["food"]=300
	g.economy.resources["oil"]=1
	g.ai.economies["es"].resources["food"]=5
	g.ai.economies["es"].gold=500
	var snapshot:Dictionary=saver.snapshot(g)
	var quote:Dictionary=g.StrategicBalance.treaty_quote(g,"es")
	check(not quote.is_empty() and saver.snapshot(g)==snapshot,"Treaty conditional potential is read-only")
	var from:int=int(g.ports.filter(func(p):return p["owner"]=="pt")[0]["id"])
	var to:int=int(g.ports.filter(func(p):return p["owner"]=="uk")[0]["id"])
	check(g.trade.add_route("pt","uk","oil",4,"buy",from,to,g.ports,g.diplomacy),"Real monthly contract registration")
	check(g.trade.add_route("pt","uk","steel",3,"sell",from,to,g.ports,g.diplomacy),"Real monthly sale contract")
	g.trade.foreign["uk"]["oil"]=300;g.trade.treasury["uk"]=500
	var route:Dictionary=g.trade.routes[0].duplicate(true)
	check(g.advance(),"Actual monthly cash settles")
	var r:Dictionary=g.last_settlement_record()
	var ledger:Dictionary=g.TradeLedger.report(g,r)
	check(not ledger.is_empty() and ledger.get("routes",[]).size()==2,"Actual receipts bind both route identities")
	if not ledger.is_empty():
		check(int(ledger["paid"])==int(g.trade.last[0].get("amount",0))*int(g.trade.last[0].get("price",0)),"Purchase receipt equals delivered amount times unit price")
		check(int(ledger["received"])==int(g.trade.last[1].get("amount",0))*int(g.trade.last[1].get("price",0)),"Sale receipt equals delivered amount times unit price")
		check(int(r["income"])-int(r["upkeep"])+int(ledger["received"])-int(ledger["paid"])+int(ledger["treaty"])+int(ledger["other"])==int(r["after"]["gold"])-int(r["before"]["gold"]),"Cash components reconcile exactly")
		var own:Dictionary=g.TradeLedger.find_route(ledger["routes"],route)
		check(not own.is_empty(),"Prior route identity lookup")
		var misidentified:=route.duplicate(true);misidentified["quantity"]=int(route["quantity"])+1
		check(g.TradeLedger.find_route(ledger["routes"],misidentified).is_empty(),"Changed quantity never misattributes receipt")
		g.trade.toggle_route(0)
		check(g.trade.last.is_empty() and g.TradeLedger.report(g,g.last_settlement_record())==ledger,"Route edit does not erase prior actual receipt")
		var restored:=Game.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.TradeLedger.report(restored,restored.last_settlement_record())==ledger,"Ledger survives JSON save and restore")
		var old:=r.duplicate(true);old.erase("trade_ledger")
		check(g.TradeLedger.report(g,old).is_empty(),"Legacy absent ledger never interpreted as zero")
		var corrupt:=r.duplicate(true);corrupt["trade_ledger"]["routes"][0]["cash"]+=1
		check(g.TradeLedger.report(g,corrupt).is_empty(),"Reject tampered payment")
		var zero=route.duplicate(true);var synthetic:=g.TradeLedger.capture([zero],[{"status":"reserve","amount":0,"price":4}],100,100)
		check(not synthetic.is_empty() and synthetic["routes"][0]["cash"]==0,"Zero delivery records zero payment")
		check(g.TradeLedger.capture([zero],[{"status":"reserve","amount":0,"price":4}],100,96).is_empty(),"Cannot mislabel unrelated cash payment as zero-delivery contract")
		var original=ui.campaign
		ui.campaign=g
		check(ui._settlement_cash_summary(r).contains("협정 수출") and ui._settlement_cash_summary(r).contains("계약 판매") and ui._settlement_cash_summary(r).contains("매입"),"Visible cash separates sources")
		check(ui._settlement_contract_lines(r).size()==3,"Both historical route details with explanation")
		ui.campaign=original
	# An unaffiliated third-country relation is shown without attributing it to the player.
	g.diplomacy.change("pt","fr","peace");g.diplomacy.change("pt","de","peace")
	g.diplomacy.change("fr","de","peace")
	var before:=World.capture(g)
	g.diplomacy.change("fr","de","ally")
	var after:=World.capture(g)
	var all:=World.changes(g,before,after,true)
	check(all.any(func(x):return not x["own"] and x["a"]=="de" and x["b"]=="fr" and x["after"]=="ally"),"All-pair view includes independent third-country change")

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
	await _civil_exchange_followup(ui,saver)
	await _recommended_scope_followup(ui,saver)
	await _civil_pact_followup(ui,saver)
	await _diplomatic_traits_followup(ui,saver)
	await _ai_strategy_followup(ui,saver)
	await _civil_competition_followup(ui,saver)
	_repeated_supply_response()
	await _first_open_and_treaty_preview(ui,saver)
	_strategic_balance_review(saver)
	_trade_ledger_review(ui,saver)
	await _warning_layout_review(ui,saver)
	print("INTERNATIONAL_COUNCIL_CHECKS ",n," failures ",failures)

func _warning_layout_review(ui,saver) -> void:
	var original=ui.campaign
	var size:Vector2i=ui.get_tree().root.size
	var g:=Game.new()
	check(g.start("uk",0,["uk","de","fr","us"]),"Warning display fixture starts")
	Historic.configure_regular(g);g.enable_staff_council()
	var ids:Array[int]=[]
	for p:Dictionary in g.ports:
		if p["owner"]==g.side:ids.append(int(p["id"]))
	check(ids.size()>=3,"Enough owned port IDs in fixture")
	if ids.size()<3:return
	var warnings:Array[Dictionary]=[{"port":ids[0],"observed":true},{"port":ids[1],"observed":false}]
	var baseline:Dictionary=saver.snapshot(g)
	var other:=Game.new()
	check(saver.restore(other,baseline),"Identical baseline restore")
	check(g.advance(warnings) and other.advance(),"Warning receipt and baseline advance")
	var stored:Dictionary=g.last_settlement_record().get("warnings_before",{})
	check(stored.get("confirmed",[])==[ids[0]] and stored.get("general",[])==[ids[1]],"Actual pre-month warning categories retained")
	var compare:Dictionary=g.port_warning_month_review(g.last_settlement_record())
	check(not compare.is_empty(),"Actual settled month compares warning receipt")
	var saved:Dictionary=saver.snapshot(g)
	var preserved:=Game.new()
	check(saver.restore(preserved,JSON.parse_string(JSON.stringify(saved))) and preserved.port_warning_month_review(preserved.last_settlement_record())==compare,"Warning/history comparison survives JSON restore")
	var no_receipt:Dictionary=saved.duplicate(true)
	no_receipt["chronicle"].back().erase("warnings_before")
	check(no_receipt==saver.snapshot(other),"Only presentation receipt differs; no gameplay outcome changes")
	var legacy:=Game.new()
	check(saver.restore(legacy,no_receipt) and legacy.port_warning_month_review(legacy.last_settlement_record()).is_empty(),"Legacy save has no fabricated warning receipt")
	# Fixture for all three categories using existing, valid report schema; no action is issued.
	var fixture:Dictionary=g.last_settlement_record().duplicate(true)
	fixture["port_report"]["events"]=[]
	for id:int in ids.slice(0,3):
		fixture["port_report"]["events"].append({"port":id,"from":"uk","to":"de","own":true,"region":0,"captured":false})
	var categories:=g.port_warning_month_review(fixture)
	check(categories.get("confirmed_lost",[])==[ids[0]] and categories.get("general_lost",[])==[ids[1]] and categories.get("outside_lost",[])==[ids[2]],"Prior warning groups and outside-list actual changes separated")
	var malformed:=fixture.duplicate(true)
	malformed["warnings_before"]["general"]=[ids[0]]
	check(g.port_warning_month_review(malformed).is_empty(),"Duplicate IDs rejected rather than fabricated history")
	malformed=fixture.duplicate(true);malformed["warnings_before"]["turn"]=99
	check(g.port_warning_month_review(malformed).is_empty(),"Wrong month rejected")
	malformed=fixture.duplicate(true);malformed["port_report"]["events"].append({"port":-1})
	check(g.port_warning_month_review(malformed).is_empty(),"Incomplete result journal not presented as validated comparison")
	ui.campaign=g;ui.playtest_session=false;ui._close_council();ui._show_game();ui._refresh_campaign()
	await frames(ui.get_tree())
	var report_lines:PackedStringArray=ui._warning_result_lines(fixture)
	check("\n".join(report_lines).contains("목록 외 상실 1곳") and "\n".join(report_lines).contains("정산 직전 관찰"),"Report distinguishes actual result and time-bound observations")
	var frozen:Dictionary=saver.snapshot(g)
	for width:int in [360,412,1440]:
		ui.get_tree().root.size=Vector2i(width,740 if width<500 else 900)
		ui._setup_columns()
		await frames(ui.get_tree())
		var base_height:float=ui.map_view.custom_minimum_size.y
		check(ui.map_expand_button.visible and ui.map_expand_button.custom_minimum_size.y>=44,"Map expansion accessible "+str(width))
		ui.map_expand_button.pressed.emit()
		await frames(ui.get_tree())
		check(ui.map_expanded and ui.map_view.custom_minimum_size.y>=base_height+50 and ui.compact_game_dock.is_visible_in_tree(),"Expanded map retains fixed menu "+str(width))
		ui._setup_columns()
		check(ui.map_view.custom_minimum_size.y>=base_height+50,"Responsive refresh preserves chosen map height "+str(width))
		ui.map_expand_button.pressed.emit()
		ui.briefing_fold_button.pressed.emit()
		await frames(ui.get_tree())
		check(not ui.map_expanded and ui.briefing_folded and not ui.first_hint.visible and ui.advisor_toggle.visible,"Summary folds but meeting action remains "+str(width))
		ui.briefing_fold_button.pressed.emit()
		ui._compact_open_menu()
		await frames(ui.get_tree())
		check(ui.secondary_navigation.visible and ui.compact_game_dock.get_global_rect().end.y<=ui.get_viewport_rect().size.y,"Fixed menu accessible "+str(width))
		ui._close_navigation_menu()
		check(saver.snapshot(g)==frozen,"UI operations do not change saved game "+str(width))
	var shell:ScrollContainer=ui.get_node("Center")
	ui._open_tab(4);await frames(ui.get_tree())
	ui.logs.text+="\n"+"\n".join(PackedStringArray(Array(range(30)).map(func(n):return "test record "+str(n))))
	await frames(ui.get_tree())
	var bar:=shell.get_v_scroll_bar()
	var desired:int=mini(80,maxi(0,int(bar.max_value-bar.page)))
	if desired>0:
		shell.scroll_vertical=desired
		ui._open_tab(1);await frames(ui.get_tree())
		check(shell.scroll_horizontal==0,"Opening another panel clears horizontal offset")
		ui._open_tab(4);await frames(ui.get_tree())
		check(abs(shell.scroll_vertical-desired)<=1,"Return retains only same panel vertical position")
	else: check(false,"Long test log must be scrollable")
	check(saver.snapshot(g)==frozen,"Panel navigation remains read-only")
	var before_warning:Array[Dictionary]=ui._council_opening_port_warnings()
	var expected:=g._capture_port_warning_snapshot(before_warning)
	ui._advance_turn()
	check(g.last_settlement_record().get("warnings_before",{})==expected,"Real UI month close captures current warning list before settlement")
	ui._close_council();ui.campaign=original
	if original.side.is_empty():ui._home()
	else:ui._show_game();ui._refresh_campaign()
	ui.get_tree().root.size=size
	await frames(ui.get_tree())
