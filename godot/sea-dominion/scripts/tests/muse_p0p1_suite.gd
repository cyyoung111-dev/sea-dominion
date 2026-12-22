extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
var n:int=0
var failures:int=0
func check(ok:bool,msg:String)->void:
	n+=1
	if not ok:failures+=1;push_error(msg)
func begin(side:String,date:int,peers:Array):
	var g:=Game.new()
	if not g.start(side,date,peers):return null
	Historic.configure_regular(g);g.enable_staff_council()
	return g
func frames(tree:SceneTree)->void:
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame
func run(ui,saver)->void:
	var original=ui.campaign
	var tree:SceneTree=ui.get_tree()
	var size:=tree.root.size
	var g=begin("us",3,["us","au","jp","uk"])
	check(g!=null,"US 1942 fixture")
	if g==null:return
	ui.campaign=g;ui.playtest_session=false;tree.root.size=Vector2i(360,740);ui._show_game();ui._refresh_campaign();await frames(tree)
	ui._toggle_advisors();ui._choose_advisor_category("foreign");await frames(tree)
	ui._choose_foreign_council_partner("au",g.turn);await frames(tree)
	var treaty:Dictionary=ui._foreign_council_choice("au","treaty")
	check(not treaty.is_empty() and not treaty.has("error"),"US-AU actual treaty quote")
	if not treaty.is_empty() and not treaty.has("error"):
		var held:Dictionary=saver.snapshot(g)
		ui._review_foreign_council_choice(treaty);await frames(tree)
		check(is_instance_valid(ui.civic_review) and saver.snapshot(g)==held,"Treaty quote read-only")
		ui.civic_review.canceled.emit();await frames(tree)
		check(saver.snapshot(g)==held,"Cancel unchanged")
		ui._review_foreign_council_choice(treaty);await frames(tree)
		ui.civic_review.confirmed.emit();await frames(tree)
		check(g.government.treaties.has("au") and g.economy.gold==int(held["economy"]["gold"])-30 and g.trade.routes.is_empty() and not g.council_dispatches.is_empty() and g.council_dispatches.back()["delta"].get("gold",0)==-30,"Treaty pays exactly once; actual council receipt; no invented route")
		var bridge=ui.advisor_details.find_child("TreatyTradeBridge",true,false)
		check(bridge!=null and bridge.find_child("TreatyTradeActual",true,false).text.contains("등록 노선 없음"),"Treaty without trade visibly distinct")
	# The US can be oil self-sufficient; absence of a qualifying contract is
	# legitimate. Use a separate historical PT-UK fixture with synthetic
	# low oil to verify the actual eligible follow-up.
	ui._close_council()
	g=begin("pt",1,["pt","uk","de","fr","es"])
	ui.campaign=g;ui._show_game();ui._refresh_campaign();await frames(tree)
	ui._toggle_advisors();ui._choose_advisor_category("foreign");ui._choose_foreign_council_partner("uk",g.turn);await frames(tree)
	treaty=ui._foreign_council_choice("uk","treaty")
	check(not treaty.is_empty() and not treaty.has("error"),"PT-UK treaty")
	if not treaty.is_empty() and not treaty.has("error"):
		ui._review_foreign_council_choice(treaty);await frames(tree)
		ui.civic_review.confirmed.emit();await frames(tree)
	g.economy.resources["oil"]=1
	ui._refresh_first_turn();await frames(tree)
	var bridge=ui.advisor_details.find_child("TreatyTradeBridge",true,false)
	var btn:Button=bridge.find_child("TreatyTradeOffer_oil",true,false) if bridge!=null else null
	var quote:Dictionary=ui._foreign_council_choice("uk","oil")
	check(btn!=null and not quote.has("error"),"Eligible treaty partner's real oil contract shown")
	if btn!=null:
		var before:Dictionary=saver.snapshot(g)
		btn.pressed.emit();await frames(tree)
		check(saver.snapshot(g)==before,"Separate actual trade quote cannot spend before approval")
		ui.civic_review.confirmed.emit();await frames(tree)
		check(g.trade.routes.has(quote["terms"]["route"]) and g.economy.gold==int(before["economy"]["gold"]) and g.council_dispatches.back()["result"].contains("월말"),"Route registered separately; no early cash and real receipt")
		ui._close_council()
		check(g.advance(),"Actual monthly settlement")
		ui._refresh_campaign();await frames(tree)
		ui._toggle_advisors();ui._choose_advisor_category("foreign");ui._choose_foreign_council_partner("uk",g.turn);await frames(tree)
		var receipt:Dictionary=g.foreign_council_contracts("uk").get("oil",{}).get("receipt",{})
		var actual=ui.advisor_details.find_child("TreatyTradeActual",true,false)
		check(not receipt.is_empty() and int(receipt["amount"])>0 and actual!=null and actual.text.contains(ui._tonnes(receipt["amount"])),"Real monthly UK trade receipt")
		var restored:=Game.new()
		check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(g)))) and restored.foreign_council_contracts("uk")==g.foreign_council_contracts("uk"),"Treaty and actual receipt save restore")

	# Scroll lane return through fixed tabs. All navigation is read only.
	var snapshot:Dictionary=saver.snapshot(g)
	var scroll:ScrollContainer=ui.advisor_scroll
	var bar:=scroll.get_v_scroll_bar()
	var offset:=mini(210,roundi(bar.max_value-bar.page))
	scroll.scroll_vertical=offset
	ui._choose_advisor_category("priority");await frames(tree)
	ui._choose_advisor_category("foreign");await frames(tree)
	check(offset>0 and scroll.scroll_vertical==offset and snapshot==saver.snapshot(g),"Return to prior lane preserves scroll and no game mutation")
	ui._close_council();ui._toggle_advisors();await frames(tree)
	check(scroll.scroll_vertical==offset and snapshot==saver.snapshot(g),"Reopen same turn keeps valid offset")
	for width:int in [360,412,1440]:
		tree.root.size=Vector2i(width,740 if width<500 else 900)
		ui._fit_advisor_frame();await frames(tree)
		var fixed:Button=ui.advisor_category_buttons["foreign"]
		check(fixed.is_visible_in_tree() and fixed.size.y>=40 and fixed.get_global_rect().end.x<=float(ui.advisor_dialog.size.x)+1,"Fixed lane tab visible at width "+str(width))
		scroll.scroll_vertical=0
		var point:Vector2=scroll.get_global_rect().get_center()
		var press:=InputEventScreenTouch.new();press.index=0;press.pressed=true;press.position=point
		scroll._input(press)
		var drag:=InputEventScreenDrag.new();drag.index=0;drag.position=point+Vector2(0,-100);drag.relative=Vector2(0,-100)
		scroll._input(drag)
		var release:=InputEventScreenTouch.new();release.index=0;release.pressed=false;release.position=drag.position
		scroll._input(release)
		await frames(tree)
		check(scroll.scroll_vertical>0 and snapshot==saver.snapshot(g),"Actual gesture keeps displaced scroll without commands "+str(width))

	ui._close_council()
	g=begin("pt",1,["pt","uk","de","fr","es"])
	ui.campaign=g;ui._show_game();ui._refresh_campaign();await frames(tree)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(tree)
	var q:=Budget.economic_policy_quote(g,"trade")
	check(not q.is_empty() and Budget.confirm_economic_policy(g,q),"Real policy decision")
	ui._close_council()
	check(g.advance(),"Policy actual month")
	ui._refresh_campaign();await frames(tree)
	ui._toggle_advisors();ui._choose_advisor_category("priority");await frames(tree)
	var actual:Control=ui.advisor_details.find_child("PriorityPolicyActual",true,false)
	var variance:Control=ui.advisor_details.find_child("PriorityPolicyVariance",true,false)
	var measured:Dictionary=g.economic_policy_followup()
	check(actual!=null and variance!=null and not measured.is_empty() and actual.text.contains(ui._policy_effect_line(measured["actual"])),"Direct policy effect and forecast variance visible at top")
	var prior:Dictionary=saver.snapshot(g)
	check(ui.advisor_details.find_child("PriorityBriefActual",true,false)!=null and saver.snapshot(g)==prior,"Total settlement still separate")
	ui._close_council();ui.campaign=original;tree.root.size=size
	if original.side.is_empty():ui._show_setup()
	else:ui._show_game();ui._refresh_campaign()
	await frames(tree)
	print("MUSE_P0P1_SUBCHECKS ",n," failures ",failures)
