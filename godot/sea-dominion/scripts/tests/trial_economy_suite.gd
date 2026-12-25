extends RefCounted
const Game=preload("res://scripts/core/campaign_state.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const Scenario=preload("res://scripts/core/scenario_state.gd")
var checks:=0
var failures:=0
var completed:=false
func check(ok:bool,msg:String) -> void:
 checks+=1
 if not ok:
  failures+=1
  push_error(msg)
func run(ui,saver) -> void:
 var previous=ui.campaign
 var prior_strategy=ui.strategy_trial
 var prior_session:bool=ui.playtest_session
 var original:Dictionary=saver.snapshot(previous)
 var before_bytes:=FileAccess.get_file_as_string(saver.save_path)
 var count:=0
 var high:=0
 var max_original:=0
 var max_adjusted:=0
 var choices:=0
 for ix:int in range(Game.YEARS.size()):
  var year:int=Game.YEARS[ix]
  for side:String in Game.GOALS.data.keys():
   var peers:Array=Scenario.recommended_participants(side,year)
   var opening:Dictionary=ui._build_opening(side,ix,peers,"national","normal",false,true,false)
   check(not opening.is_empty(),"Trial start "+side+str(year))
   if opening.is_empty():continue
   var g:Game=opening["game"]
   var state:Dictionary=saver.snapshot(g)
   var reported:Dictionary=opening["profile"].get("trial_economy",{})
   var actual:=Budget.forecast(g)
   var enabled:bool=g.economy.strategy_balance_v2
   g.economy.strategy_balance_v2=false
   g.economy.policy_tradeoffs=false
   var baseline:=Budget.forecast(g)
   g.economy.strategy_balance_v2=enabled
   g.economy.policy_tradeoffs=true
   check(saver.snapshot(g)==state and not reported.is_empty(),"Trial baseline read does not mutate selected game "+side+str(year))
   var threshold:=maxi(75,ceili(g.economy.gold*.20))
   check(reported["baseline"]==baseline["cash_delta"] and reported["surplus"]==actual["cash_delta"] and reported["cost"]==int(actual["upkeep"])-int(baseline["upkeep"]),"Trial opening explanation matches actual forecast "+side+str(year))
   check(g.economy.policy_tradeoffs and actual["income"]==baseline["income"] and actual["resources"]==baseline["resources"],"Trial gross production and policy access "+side+str(year))
   if enabled:
    high+=1
    check(int(baseline["cash_delta"])>=threshold and int(actual["cash_delta"])>=maxi(15,ceili(g.economy.gold*.05)) and int(actual["cash_due"])>=int(actual["reserve"]) and int(actual["cash_delta"])<int(baseline["cash_delta"]),"Extra inherited-network cost confined to affordable excess surplus "+side+str(year))
   else:
    check(actual==baseline,"Small economy stays unchanged at balanced policy "+side+str(year))
   for policy:String in ["industry","security","trade"]:
    var quote:=Budget.economic_policy_quote(g,policy)
    check(not quote.is_empty() and quote["after"]==Budget.forecast(g,{},{ "role":"economic_policy","policy":policy}),"Exact trial policy quote "+side+str(year)+policy)
    if not quote.is_empty():choices+=1
   check(saver.snapshot(g)==state,"Forecast and quotes read-only "+side+str(year))
   count+=1
   max_original=maxi(max_original,int(baseline["cash_delta"]))
   max_adjusted=maxi(max_adjusted,int(actual["cash_delta"]))
 check(count==162 and high==27 and choices==486 and max_original==178 and max_adjusted==93,"162 trial starts, 27 bounded adjustments and 486 choices")
 var alt:Dictionary=ui._build_opening("uk",2,["uk","de","us","jp"],"national","normal",true,true,false)
 check(not alt.is_empty() and not alt["game"].economy.strategy_balance_v2 and not alt["game"].economy.policy_tradeoffs,"Alternate history trial unchanged")
 # Exercise the public entry-point confirmation in a save-free trial.
 var selected:Dictionary=ui._build_opening("uk",2,Scenario.recommended_participants("uk",1941),"national","normal",false,true,false)
 ui.campaign=selected["game"];ui.strategy_trial=selected["strategy"];ui.playtest_session=true
 ui._show_game();ui._refresh_campaign()
 await ui.get_tree().process_frame
 var g:Game=ui.campaign
 var initial:Dictionary=saver.snapshot(g)
 # The fixture starts after the existing monthly headquarters and staff gates.
 ui._close_council()
 ui.opening_staff_confirmed=true
 ui.headquarters_seen=g.turn
 ui.headquarters_emergency.clear()
 for width:int in [360,430]:
  ui.get_tree().root.size=Vector2i(width,740)
  ui._toggle_advisors();ui._choose_advisor_category("home")
  await ui.get_tree().process_frame
  var toggle:Button=ui.advisor_details.find_child("CouncilEconomicPolicyToggle",true,false)
  check(toggle!=null,"Trial home council policy toggle at "+str(width))
  if toggle!=null:
   if not ui.council_economic_policy_open:toggle.pressed.emit()
   await ui.get_tree().process_frame
   var panel:Control=ui.advisor_details.find_child("CouncilEconomicPolicy",true,false)
   check(panel!=null and panel.find_children("CouncilEconomicPolicy_*","Button",true,false).size()==4,"Four trial policies displayed at "+str(width))
   if panel!=null:
    var b:Button=panel.find_child("CouncilEconomicPolicy_trade",true,false)
    check(b!=null and b.size.x<=width,"Trial policy control fits mobile width "+str(width))
    if b!=null:
     b.pressed.emit()
     check(is_instance_valid(ui.civic_review),"Trial council opens reviewed quote at "+str(width))
     if is_instance_valid(ui.civic_review):ui.civic_review.canceled.emit()
   await ui.get_tree().process_frame
  ui._close_council()
 check(saver.snapshot(g)==initial,"Opening and canceling both mobile council views is read-only")
 var quoted:=Budget.economic_policy_quote(g,"trade")
 ui._review_economic_policy("trade",g.turn,false)
 check(is_instance_valid(ui.civic_review),"Trial opens policy confirmation")
 if is_instance_valid(ui.civic_review):ui.civic_review.canceled.emit()
 await ui.get_tree().process_frame
 check(saver.snapshot(g)==initial,"Canceled trial policy changes nothing")
 ui._review_economic_policy("trade",g.turn,false)
 if is_instance_valid(ui.civic_review):ui.civic_review.confirmed.emit()
 await ui.get_tree().process_frame
 check(g.economy.policy=="trade" and g.economy.gold==int(initial["economy"]["gold"]) and Budget.economic_policy_quote(g,"industry").is_empty(),"Trial policy confirmed once without upfront expense")
 var due:=Budget.forecast(g)
 check(due==quoted["after"],"Confirmed trial policy matches reviewed forecast")
 check(g.advance(),"Trial policy advances to next month")
 check(g.economy.last_income==due["income"] and g.economy.last_upkeep==due["upkeep"],"Trial policy actual monthly income and expenses match forecast")
 check(not Budget.economic_policy_quote(g,"industry").is_empty(),"Next month policy comparison available again")
 check(FileAccess.get_file_as_string(saver.save_path)==before_bytes,"Actual test-only policy never overwrites saved campaign")
 ui.campaign=previous;ui.strategy_trial=prior_strategy;ui.playtest_session=prior_session
 ui._show_game();ui._refresh_campaign()
 await ui.get_tree().process_frame
 check(saver.snapshot(previous)==original,"Original fixture campaign is preserved")
 completed=true
 print("TRIAL_ECONOMY_CHECKS ",checks," failures ",failures," selected ",high," choices ",choices," max ",max_original," -> ",max_adjusted)
