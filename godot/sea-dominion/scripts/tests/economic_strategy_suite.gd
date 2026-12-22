extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
var n:int=0
var failures:int=0
func check(ok:bool,msg:String)->void:
	n+=1
	if not ok:failures+=1;push_error(msg)
func _new(side:String,index:int):
	var g:=Game.new()
	var peers:Array=g.scenario.ANCHORS.data[str(Game.YEARS[index])]["defaults"][side]["4"].duplicate()
	if not g.start(side,index,peers):return null
	Historic.configure_regular(g);g.enable_staff_council();return g
func _matrix(saver)->void:
	var i:int=0
	var types:Dictionary={}
	for side:String in Game.GOALS.data:
		var g=_new(side,i%6)
		i+=1
		var frozen:Dictionary=saver.snapshot(g)
		var review:=Budget.strategy_review(g)
		check(not review.is_empty() and review["rows"].size()==4 and review["held"]==Budget.forecast(g),"All country economic comparison grounded "+side)
		var valid:bool=true
		for offer:Dictionary in review["offers"]:
			var q:Dictionary=offer["quote"]
			types[offer["type"]]=int(types.get(offer["type"],0))+1
			match offer["type"]:
				"policy":valid=valid and Budget.economic_policy_quote(g,q["to"])==q and int(offer["forecast"]["cash_due"])>=int(review["reserve"])
				"project":valid=valid and g.economy.project_quote(g,int(q["id"]),q["kind"],q["upgrade"])==q and int(q["balance"])>=int(review["reserve"]) and int(offer["first_settlement"])==int(q["ready"])+1
				"supply":
					var row:Array=review["rows"].filter(func(item):return item["resource"]==q["route"]["resource"])
					valid=valid and not row.is_empty() and Budget.supply_offer(g,review["held"],row[0])==q and int(offer["forecast"]["cash_due"])>=int(review["reserve"])
		check(valid and review["offers"].size()<=3 and saver.snapshot(g)==frozen,"Canonical bounded offers read-only "+side)
		check(g.advance(),"Real settlement "+side)
		var actual:=Budget.strategy_review(g)
		var last:Dictionary=g.last_settlement_record()
		check(not actual.is_empty() and actual["actual"]["gold"]==int(last["after"]["gold"])-int(last["before"]["gold"]),"Next meeting actual cash "+side)
	check(i==27 and types.has("project"),"27 nations across six dates and long-term candidate coverage")
	print("ECONOMIC_STRATEGY_OFFER_TYPES ",JSON.stringify(types))
func _ui(ui,saver)->void:
	var tree:SceneTree=ui.get_tree();var previous=ui.campaign;var size:Vector2i=tree.root.size
	for spec:Array in [["pt",1,"policy"],["jp",0,"project"],["pt",1,"supply"]]:
		var g=_new(spec[0],spec[1])
		if spec[2]=="supply":g.economy.resources["oil"]=1
		ui.campaign=g;ui.playtest_session=false;ui._show_game();ui._refresh_campaign()
		tree.root.size=Vector2i(360,740);await tree.process_frame
		ui._toggle_advisors();ui._choose_advisor_category("priority");await tree.process_frame
		var frozen:Dictionary=saver.snapshot(g)
		var toggle:Button=ui.advisor_details.find_child("EconomicStrategyToggle",true,false)
		check(toggle!=null and toggle.is_visible_in_tree(),"Economic strategy shortcut visible "+str(spec))
		if toggle!=null:toggle.pressed.emit();await tree.process_frame;await tree.process_frame
		var panel:Control=ui.advisor_details.find_child("EconomicStrategyCouncil",true,false)
		var b:Button=ui.advisor_details.find_child("EconomicStrategyOffer_"+spec[2],true,false)
		var review:=Budget.strategy_review(g)
		var choices:Array=review["offers"].filter(func(o):return o["type"]==spec[2])
		check(panel!=null and panel.is_visible_in_tree() and b!=null and not choices.is_empty() and saver.snapshot(g)==frozen,"Actual review no spend "+str(spec))
		if b==null or choices.is_empty():ui._close_council();continue
		var offer:Dictionary=choices[0];var q:Dictionary=offer["quote"]
		b.pressed.emit();await tree.process_frame
		check(is_instance_valid(ui.civic_review) and saver.snapshot(g)==frozen,"Explicit quote and no pre-confirm cost "+str(spec))
		if not is_instance_valid(ui.civic_review):ui._close_council();continue
		ui.civic_review.canceled.emit();await tree.process_frame
		check(saver.snapshot(g)==frozen,"Cancel preserves state "+str(spec))
		ui._review_economic_strategy(offer,g.turn,ui._national_story_scope());await tree.process_frame
		if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit();await tree.process_frame
		match spec[2]:
			"policy":check(g.economy.policy==q["to"] and g.economy.gold==int(frozen["economy"]["gold"]),"Real operating policy only "+str(spec))
			"project":check(g.economy.project.get("kind")==q["kind"] and g.economy.gold==int(frozen["economy"]["gold"])-int(q["cash"]),"Real project and exact outlay "+str(spec))
			"supply":check(g.trade.routes.has(q["route"]) and g.economy.gold==int(frozen["economy"]["gold"]),"Real contract no advance payment "+str(spec))
		ui._close_council()
		check(g.advance(),"Actual next month "+str(spec))
		var loaded:=Game.new()
		check(saver.restore(loaded,JSON.parse_string(JSON.stringify(saver.snapshot(g)))),"Actual strategy state load "+str(spec))
		var after:=Budget.strategy_review(g)
		check(not after.is_empty() and not after["actual"].is_empty(),"Next council actual report "+str(spec))
		if spec[2]=="project":
			var ready:int=int(q["ready"])
			while g.turn<ready:
				if not g.advance():break
			check(g.turn==ready and g.economy.project.is_empty() and not g.economy.project_notice.is_empty(),"Actual timed project completion or interruption")
		elif spec[2]=="supply":
			var receipt:Dictionary=g.foreign_council_contracts(q["route"]["partner"]).get(q["route"]["resource"],{}).get("receipt",{})
			check(not receipt.is_empty() and int(receipt["month"])==g.turn-1,"Real next-month imported contract receipt")
	ui._close_council();ui.campaign=previous;tree.root.size=size;ui._show_game();ui._refresh_campaign();await tree.process_frame
func run(ui,saver)->void:
	_matrix(saver)
	await _ui(ui,saver)
	print("ECONOMIC_STRATEGY_SUBCHECKS ",n," failures ",failures)
