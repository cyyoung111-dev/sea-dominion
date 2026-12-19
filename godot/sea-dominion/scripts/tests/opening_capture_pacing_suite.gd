extends SceneTree

const Game=preload("res://scripts/core/campaign_state.gd")
const History=preload("res://scripts/core/historic_opening.gd")
const Save=preload("res://scripts/save/campaign_save.gd")
const ASIA=["jp","us","uk","cn","au","nl","nz","de"]
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(what)

func _game(nation: String, scenario: int, members: Array, difficulty: String, candidate: bool) -> Game:
	var game := Game.new()
	game.ai.difficulty = difficulty
	check(game.start(nation,scenario,members),"Start %s/%d/%s" % [nation,scenario,difficulty])
	History.apply_resources(game)
	game.ai.opening_capture_pacing = candidate
	return game

func _losses(game, turn: int) -> int:
	return game.combat.reports.filter(func(e):
		return e.get("action")=="capture" and int(e["turn"])==turn and e.get("previous_owner")==game.side and e.get("side")!=game.side).size()

func _progress(game, months: int) -> Array:
	var result: Array = []
	for month in range(months):
		var turn: int = game.turn
		if not game.advance():
			break
		result.append(_losses(game,turn))
	return result

func _response(game: Game, arrival: String, fort: String) -> bool:
	var stationed: Array = game.naval.fleets.filter(func(f):return f["side"]=="jp" and game.ports[int(f["port"])]["name"]=="사이판")
	var destination: int = game.ports.find_custom(func(p):return p["name"]==arrival)
	var defended: int = game.ports.find_custom(func(p):return p["name"]==fort)
	if stationed.is_empty() or destination<0 or defended<0:
		return false
	return game.naval.move(int(stationed[0]["id"]),destination,game.side,game.turn,game.ports,game.diplomacy,game.economy) and game.government.invest(game,defended,"defense")

func _held(game: Game, name: String) -> bool:
	return game.ports.any(func(p):return p["owner"]==game.side and p["name"]==name)

func _capture_trace(game: Game) -> Array:
	return game.combat.reports.filter(func(e):
		return e.get("action")=="capture" and e.get("previous_owner")==game.side and e.get("side")!=game.side).map(func(e):
		return [int(e["turn"]),int(e["port"]),str(e["side"])])

func _1941_responses() -> void:
	var comparisons := 0
	var okinawa := 0
	for arrival in ["팔라우","오키나와","웨이크섬","트루크"]:
		for fort in ["다카오(가오슝)","부산","오키나와","웨이크섬","콰잘레인","트루크","팔라우","홍콩"]:
			if arrival==fort:
				continue
			var control := _game("jp",2,ASIA,"easy",false)
			var revised := _game("jp",2,ASIA,"easy",true)
			var label: String = "%s / %s" % [arrival,fort]
			check(_response(control,arrival,fort) and _response(revised,arrival,fort),"Identical legal orders: "+label)
			var old_losses := _progress(control,3)
			var new_losses := _progress(revised,3)
			check(old_losses.size()==3 and old_losses==new_losses and _capture_trace(control)==_capture_trace(revised),"1941 capture order and timing match public rules: "+label)
			check(_held(control,arrival) and _held(revised,arrival),"The selected port remains held in both replays: "+label)
			comparisons+=1
			if arrival=="오키나와":
				okinawa+=1
	check(comparisons==28 and okinawa==7,"Preserve all 28 paired orders, including the seven Okinawa regressions")

func _run() -> void:
	var saver := Save.new()
	var active := _game("jp",3,ASIA,"easy",true)
	var historic := saver.snapshot(active)
	check(historic.get("opening_capture_pacing")==true,"Only an enabled historical candidate stores opt-in")
	check([active.ai.opening_capture_cap(1),active.ai.opening_capture_cap(2),active.ai.opening_capture_cap(3),active.ai.opening_capture_cap(4)]==[3,4,5,-1],"Three monthly caps and expiry")
	var original := _game("jp",3,ASIA,"easy",false)
	var legacy := saver.snapshot(original)
	check(not legacy.has("opening_capture_pacing"),"Existing scope serializes without the opt-in field")
	var restored := Game.new()
	check(saver.restore(restored,legacy) and not restored.ai.opening_capture_pacing,"Old easy save stays unchanged")
	check(_progress(restored,6)==[5,6,4,1,2,1],"Old 1942 easy fixture retains its existing progression")
	check(_progress(active,1)==[3],"Real candidate applies cap across opponents, not per opponent")
	var fixture := JSON.parse_string(JSON.stringify(saver.snapshot(active))) as Dictionary
	check(saver.restore(restored,fixture) and restored.turn==2 and restored.ai.opening_capture_pacing,"New campaign opts in across JSON save and resume")
	check(_progress(active,5)==_progress(restored,5) and restored.turn==7,"New save resumes with exact further losses")
	check(_progress(_game("jp",3,ASIA,"easy",true),6)==[3,4,5,3,1,2],"Real 1942 easy algorithm reproduces tested pressure curve")
	check(_progress(_game("jp",2,ASIA,"easy",true),6)==[3,4,1,0,0,0],"Real 1941 easy candidate preserves the tested curve")
	var responding := _game("jp",3,ASIA,"easy",true)
	check(_response(responding,"웨이크섬","싱가포르"),"Candidate keeps independent player orders")
	check(_progress(responding,3)==[3,4,5] and _held(responding,"웨이크섬"),"1942 response retains its objective, with fewer total early losses than the live rules")
	_1941_responses()
	for diff in ["normal","hard","expert"]:
		var a := _game("jp",3,ASIA,diff,true)
		var b := _game("jp",3,ASIA,diff,false)
		check(_progress(a,6)==_progress(b,6) and saver.snapshot(a)==saver.snapshot(b),"Even an accidental opt-in does not affect %s" % diff)
		var wrong := saver.snapshot(b)
		wrong["opening_capture_pacing"] = true
		check(saver.restore(restored,wrong) and not restored.ai.opening_capture_pacing,"Non-easy stored opt-in is ignored")
	var invalid := historic.duplicate(true)
	invalid["opening_capture_pacing"] = "true"
	check(saver.restore(restored,invalid) and not restored.ai.opening_capture_pacing,"Malformed optional value cannot enable rules")
	invalid["opening_capture_pacing"] = true
	invalid["alternate_history"] = true
	check(saver.restore(restored,invalid) and not restored.ai.opening_capture_pacing,"Alternate-history save stays unchanged")
	var all: Array = Game.GOALS.data.keys()
	var fixtures := 0
	var turns := 0
	for nation: String in all:
		for year in range(6):
			var game := _game(nation,year,all,"easy",true)
			var losses := _progress(game,6)
			fixtures += 1
			turns += losses.size()
			check(losses.size()==6,"Complete six-month fixture %s/%d" % [nation,year])
			for index in range(mini(losses.size(),3)):
				check(losses[index]<=[3,4,5][index],"Candidate budget %s/%d/month %d" % [nation,year,index+1])
	check(fixtures==162 and turns==972,"All campaign combinations checked")
	print("OPENING_CAPTURE_PACING_CHECKS ",checks," failures ",failures," fixtures ",fixtures," turns ",turns)
	quit(1 if failures else 0)
