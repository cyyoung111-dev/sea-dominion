extends RefCounted
# Independent previous-start baseline and actual preview controls; no real saves.
const Game=preload("res://scripts/core/campaign_state.gd")
const Historic=preload("res://scripts/core/historic_opening.gd")
const Budget=preload("res://scripts/core/council_budget.gd")
const WebBrief=preload("res://scripts/ui/web_campaign_brief.gd")
const Scenario=preload("res://scripts/core/scenario_state.gd")
var n:=0
var failures:=0
func check(ok: bool,msg: String) -> void:
	n+=1
	if not ok:
		failures+=1
		push_error(msg)

func previous_regular(side: String,index: int,active: Array,difficulty: String,alternate: bool,recommended: bool,goal: String="national") -> Game:
	var g:=Game.new()
	g.ai.difficulty=difficulty
	assert(g.start(side,index,active,goal))
	g.alternate_history=alternate
	g.ai.opening_capture_pacing=not alternate and difficulty=="easy"
	Historic.configure_regular(g,true)
	g.strategic_balance_enabled=not alternate
	g.enable_staff_council()
	if recommended:g.ai.enable_background(g)
	g.ai.enable_civil_pacts(g)
	g.ai.enable_diplomatic_traits(g)
	g.ai.enable_national_strategy(g)
	g.ai.enable_trade_competition(g)
	return g

func run(ui,saver) -> void:
	var previous=ui.campaign
	var previous_trial:bool=ui.playtest_session
	var previous_strategy=ui.strategy_trial
	var before: Dictionary=saver.snapshot(previous) if not previous.side.is_empty() else {}
	var countries:Array=Game.GOALS.data.keys()
	var combinations:=0
	for index:int in range(Game.YEARS.size()):
		var year:int=Game.YEARS[index]
		var month:int=Scenario.period(year)["month"]
		var identities:Dictionary={}
		for side:String in countries:
			var active:Array=Scenario.recommended_participants(side,year)
			if active.is_empty():active=Scenario.ANCHORS.data[str(year)]["defaults"][side]["4"].duplicate()
			var result:Dictionary=ui._build_opening(side,index,active,"national","normal",false,false,true)
			check(not result.is_empty(),"Opening briefing constructs "+side+str(year))
			if result.is_empty():continue
			combinations+=1
			var game:Game=result["game"]
			var expected:Game=previous_regular(side,index,active,"normal",false,true)
			var snap:Dictionary=saver.snapshot(game)
			var home:Dictionary=game.ports[int(game.goal["home"])]
			var abstract:bool=not str(home.get("historical_control","")).is_empty()
			check(ui._goal_measure_label("본토 유지",game)==("게임 운영 거점 유지" if abstract else "본토 유지"),"Objective distinguishes model base from sovereignty "+side+str(year))
			if abstract:
				check(Scenario.historical_base_note(home,year).contains("실제 통치권 아님") and ui._campaign_chapter(game,Budget.forecast(game)).contains("가상 거점"),"Historical note matches actual playable state "+side+str(year))

			check(snap==saver.snapshot(expected),"Opening state equals previous live initialization "+side+str(year))
			check(Budget.forecast(game)==Budget.forecast(expected),"Exact starting forecast "+side+str(year))
			check(game.staff_offices().size()==7 and game.government.appointments==Game.NationalStaff.opening(side,game.current_date()),"Seven staff seats match selected date "+side+str(year))
			var box:=VBoxContainer.new()
			ui._render_opening_staff(box,game)
			var summary:Label=box.find_child("OpeningStaffSummary",true,false)
			var named:int=game.government.appointments.size()
			check(summary!=null and summary.text.contains("실명 참모 %d/7" % named),"Brief shows actual named seat count "+side+str(year))
			for office:Dictionary in game.staff_offices():
				var role:String=office["role"]
				var line:Label=box.find_child("OpeningStaff_"+role,true,false)
				check(line!=null and line.text.contains(str(office["name"])) and line.text.ends_with(ui._staff_office_suffix(office)),"Actual seat shown without historical overclaim "+side+str(year)+role)
				var source:Variant=office.get("source","")
				var url:String=str(source[1]) if source is Array and source.size()>=2 else (str(source) if source is String else "")
				var link:LinkButton=box.find_child("OpeningStaffSource_"+role,true,false)
				check((link!=null and link.uri==url) if url.begins_with("https://") else link==null,"Exact known source only "+side+str(year)+role)
			box.free()
			check(saver.snapshot(game)==snap,"Opening staff rendering is read only "+side+str(year))
			var flag:=WebBrief.flag(side,year,month)
			var identity:=WebBrief.identity(side,year,month)
			check(flag!=null and identity!=null,"Both identity and historical ensign load "+side+str(year))
			var ensign:Dictionary=WebBrief.ensign_info(side,year,month)
			check(not ensign.is_empty() and str(ensign.get("source","")).begins_with("https://") and flag.resource_path.ends_with(str(ensign.get("asset",""))),"Dated naval ensign has traceable source and matching asset "+side+str(year))

			if identity!=null:
				check(not identities.has(identity.resource_path),"Distinct country identity "+side+str(year))
				identities[identity.resource_path]=true
		check(identities.size()==countries.size(),"All identities distinct in year "+str(year))
	check(combinations==162,"27 countries × six start dates")
	check(Scenario.political_status("fr",1943)["source"].ends_with("frus1942v02/d206") and Scenario.political_status("fr",1943)["historical_control"].contains("독일 점령"),"May 1943 France shows occupation of former unoccupied zone")
	check(Scenario.political_status("fr",1944)["state"].contains("임시정부") and Scenario.political_status("fr",1944).get("game_bases",[]).is_empty(),"October 1944 France provisional administration, no fabricated virtual bases")

	for side:String in ["us","uk","no","br","jp","fi","ro","su"]:
		var flag:=WebBrief.flag(side,1941,12)
		check(flag.get_width()==600 and flag.get_height()!=360,"Historical artwork retains varied native proportions "+side)
	check(WebBrief.flag("no",1941,12).get_image().get_pixel(590,178).a>0.2,"Norwegian central pennant present")
	check(WebBrief.flag("es",1939,9).resource_path.ends_with("historical-es.png") and WebBrief.ensign_info("es",1939,1)["note"].contains("실제 군함기가 아닙니다"),"Spain actual start and civil-war legacy badge distinguished")

	# Verify documented Nordic civilian seats without inventing post-occupation incumbents.
	for row:Array in [["dk",[1939,9],"finance","Vilhelm Buhl"],["dk",[1940,6],"diplomacy","P. Munch"],["dk",[1941,12],"diplomacy","Erik Scavenius"],["dk",[1942,8],"finance","Alsing Andersen"],["dk",[1943,5],"finance","K. H. Kofoed"],["se",[1939,9],"finance","Ernst Wigforss"],["se",[1941,12],"diplomacy","Christian Günther"]]:
		var office:Dictionary=Game.NationalStaff.historical(row[0],row[1],row[2])
		check(office.get("person","")==row[3] and not office.get("source",[]).is_empty() and Game.NationalStaff.opening(row[0],row[1]).get(row[2],"")==row[3],"Verified Nordic office "+str(row))
		check(not Game.NationalStaff.allowed(row[3],row[0],row[1],"operations"),"Civilian minister not an operations officer "+str(row))
	check(Game.NationalStaff.historical("dk",[1944,10],"finance").is_empty() and Game.NationalStaff.historical("dk",[1944,10],"diplomacy").is_empty(),"No false functioning Danish minister in October 1944")
	for row:Array in [["dk",0,"Vilhelm Buhl"],["dk",3,"Alsing Andersen"],["dk",4,"K. H. Kofoed"],["se",2,"Ernst Wigforss"]]:
		var trial:Dictionary=ui._build_opening(row[0],row[1],countries,"national","normal",false,true,false)
		check(not trial.is_empty() and trial["game"].government.appointments.get("finance","")==row[2],"Isolated trial assigns sourced Nordic finance office "+str(row))

	# Exact historical starts, not retroactive changes to saved diplomatic state.
	for year: int in Game.YEARS:
		var relation_game := Game.new()
		check(relation_game.start("uk",Game.YEARS.find(year),countries),"Full relation matrix starts "+str(year))
		for pair: Array in [["de","su"],["de","gr"],["uk","gr"]]:
			var expected_relation: String = "peace" if year<1941 else ("ally" if pair[0]=="uk" else "war")
			check(Scenario.opening_relation(pair[0],pair[1],year)==expected_relation and Scenario.opening_relation(pair[1],pair[0],year)==expected_relation,"Historical briefing pair "+str([year,pair]))
			check(relation_game.diplomacy.relation(pair[0],pair[1])==expected_relation and relation_game.diplomacy.relation(pair[1],pair[0])==expected_relation,"Live symmetric opening pair "+str([year,pair]))

	check(ui.campaign==previous and (before.is_empty() or saver.snapshot(previous)==before),"Matrix does not modify live scene campaign")
	# Manual and alternate mode preserve their existing separate rules.
	for sample:Array in [["us",2,["us","jp","uk","de"],"easy",true,false,"survival"],["fi",5,["fi","su","de","uk"],"hard",false,false,"national"],["uk",0,countries,"normal",false,false,"world"]]:
		var configured:Dictionary=ui._build_opening(sample[0],sample[1],sample[2],sample[6],sample[3],sample[4],false,sample[5])
		var expected:=previous_regular(sample[0],sample[1],sample[2],sample[3],sample[4],sample[5],sample[6])
		check(not configured.is_empty() and saver.snapshot(configured["game"])==saver.snapshot(expected),"Existing non-recommended mode is unchanged "+str(sample[0]))
	# Actual setup scene: mobile briefing, selected state, and actual Start.
	ui.playtest_session=false
	ui._show_setup()
	ui._date_card(0)
	ui._theater_card("atlantic")
	ui._country_card("uk")
	ui._open_setup_section("brief")
	await ui.get_tree().process_frame
	var chosen:Dictionary=ui._selected_opening(ui.chosen_side,ui.chosen_year)
	var anticipated:Game=chosen["game"]
	var real_staff:Label=ui.brief_body.find_child("OpeningStaff_operations",true,false)
	var identity_caption:Label=ui.brief_body.find_child("OpeningNationIdentityCaption",true,false)
	var ensign_caption:Label=ui.brief_body.find_child("HistoricalEnsignCaption",true,false)
	var fleet:Label=ui.brief_body.find_child("OpeningFleetSummary",true,false)
	var relations:Label=ui.brief_body.find_child("OpeningRelationsSummary",true,false)
	var forecast:Label=ui.brief_body.find_child("OpeningCashForecast",true,false)
	check(real_staff!=null and real_staff.text.contains(str(anticipated.staff_offices()[0]["name"])),"Actual scene displays start staff")
	var source_link:LinkButton=ui.brief_body.find_child("OpeningStaffSource_operations",true,false)
	if source_link!=null:
		check(ui._briefing_source_at(source_link.get_global_rect().get_center())==source_link,"Nested staff source is touch-targetable")
	check(identity_caption!=null and identity_caption.text.contains("국가 식별") and ensign_caption!=null and ensign_caption.text.contains("White Ensign"),"Actual scene distinguishes identity and common naval ensign")
	check(fleet!=null and fleet.text==ui._opening_balance(anticipated) and relations!=null and relations.text==ui._opening_relations(anticipated,anticipated.year) and forecast!=null and forecast.text==ui._opening_forecast_text(Budget.forecast(anticipated)),"Actual preview fleet, relations and forecast match expected game")
	ui._start_campaign()
	if is_instance_valid(ui.start_save_review):ui.start_save_review.confirmed.emit()
	await ui.get_tree().process_frame
	check(saver.snapshot(ui.campaign)==saver.snapshot(anticipated),"Actual Start applies identical staff and opening state")
	ui.campaign=previous
	ui.strategy_trial=previous_strategy
	ui.playtest_session=previous_trial
	ui._show_game()
	ui._refresh_campaign()
	await ui.get_tree().process_frame
	print("OPENING_BRIEF_COMBINATIONS ",combinations," CHECKS ",n," failures ",failures)
