extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const Yard=preload("res://scripts/core/yard_readiness.gd")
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
	assert(g.start(side,0,[side,"us","uk"] if side!="uk" else ["uk","us","nz"]))
	return g
func _order(g,id:int) -> String:
	var y:=Yard.earliest(Yard.catalog(g,id,true))
	if y.is_empty():
		return ""
	var key: String=y["id"]
	var ok:bool=g.naval.order_repeat(key,g.side,id,1939,g.turn,g.ports,g.economy) if y["held"] else g.naval.order_ship(key,g.side,id,1939,g.turn,g.ports,g.economy)
	return key if ok else ""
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
	print("COUNCIL_FOLLOWUP_CHECKS ",count," failures ",fails)
	quit(1 if fails else 0)
