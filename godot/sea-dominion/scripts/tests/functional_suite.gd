extends SceneTree

const Campaign = preload("res://scripts/core/campaign_state.gd")
const Regional = preload("res://scripts/regional_campaign.gd")
const Save = preload("res://scripts/save/campaign_save.gd")
var failures: Array = []
var checks := 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var nations: Array = Regional.profiles().keys()
	var saver = Save.new()
	for nation in nations:
		for index in range(Campaign.YEARS.size()):
			var game = Campaign.new()
			game.ai.difficulty = ["easy","normal","hard","expert"][index % 4]
			var active: Array = Regional.participants(nation,4,nations)
			var context: String = "%s %s" % [nation,Campaign.YEARS[index]]
			check(game.start(nation,index,active),context + " start")
			check(game.current_date()[0] == Campaign.YEARS[index],context + " calendar")
			check(game.ports.size() == 202 and game.owned_count() > 0,context + " territory")
			check(game.ports[game.goal["home"]]["owner"] == nation,context + " home")
			var fleet_count := 0
			var assigned: Dictionary = {}
			for fleet in game.naval.fleets:
				for key in fleet["ships"]:
					check(not assigned.has(key), context + " duplicate ship")
					assigned[key] = true
				if fleet["side"] == nation:
					fleet_count += 1
					check(game.ports[fleet["port"]]["owner"] == nation,context + " fleet port")
			check(fleet_count > 0 and game.naval.ships.size() == assigned.size(),context + " own fleet")
			check(not game.outcome["conditions"].is_empty() and not game.outcome["win"] and not game.outcome["defeat"],context + " goal")
			check(game.advance() and game.turn == 2,context + " turn")
			var restored = Campaign.new()
			check(saver.restore(restored,JSON.parse_string(JSON.stringify(saver.snapshot(game)))),context + " restore")
			check(restored.turn == game.turn and restored.naval.fleets.size() == game.naval.fleets.size() and restored.outcome == game.outcome,context + " roundtrip")
	var game = Campaign.new()
	for mode in ["national","sea","world","survival"]:
		for level in ["easy","normal","hard","expert"]:
			game.ai.difficulty = level
			check(game.start("jp",0,nations,mode),mode + " " + level)
			check(game.goal["mode"] == mode and game.participants.size() == 27,mode + " mode")
			check(not game.outcome["win"],mode + " early win")
			if mode == "world":
				check(game.victory.targets["own"] == 202,"world conquest")
	game.start("jp",0,Regional.participants("jp",4,nations))
	var fleet: Dictionary = game.naval.fleets[0]
	var origin: int = fleet["port"]
	var dest: int = -1
	for id in game.ai.adjacent_ports(origin):
		if game.ports[id]["owner"] == game.side:
			dest = id
			break
	check(dest >= 0,"movement fixture")
	if dest >= 0:
		check(game.naval.move(fleet["id"],dest,game.side,game.turn,game.ports,game.diplomacy,game.economy),"move")
		check(not game.naval.move(fleet["id"],origin,game.side,game.turn,game.ports,game.diplomacy,game.economy),"repeat movement blocked")
		check(game.naval.resupply(fleet["id"],game.side,game.ports,game.economy),"resupply")
	var key: String = fleet["ships"][0]
	game.naval.ships[key]["hp"] -= 50
	check(game.naval.repair(fleet["id"],key,game.side,game.ports,game.economy),"repair")
	check(game.naval.split_fleet(fleet["id"],key,game.side),"split")
	var split: Dictionary = game.naval.fleets.back()
	check(game.naval.transfer_ship(fleet["id"],split["id"],fleet["ships"][0],game.side),"transfer")
	var build_port: int = game.goal["home"]
	var built := false
	for ship in game.naval.ROSTER.data["ships"]:
		if game.naval.order_ship(ship,game.side,build_port,game.year,game.turn,game.ports,game.economy):
			var ready: int = game.naval.construction.back()["ready"]
			game.naval.finish_orders(ready - 1,game.ports)
			check(not game.naval.ships.has(ship),"not constructed early")
			game.naval.finish_orders(ready,game.ports)
			check(game.naval.ships.has(ship),"construction delivered")
			built = true
			break
	check(built,"construction availability")
	var partner: String = "us"
	var other: int = int(game.WORLD.data["homes"][partner])
	check(game.trade.add_route(game.side,partner,"oil",2,"buy",build_port,other,game.ports,game.diplomacy),"trade route")
	check(not game.trade.add_route(game.side,partner,"oil",2,"buy",build_port,other,game.ports,game.diplomacy),"duplicate trade route")
	# Abstract alternate-history operations: eligibility, price, shared quota, persistence.
	game.diplomacy.change("jp","us","war")
	game.diplomacy.change("jp","cn","war")
	game.diplomacy.change("us","cn","ally")
	game.economy.gold = 500
	check(not game.government.intelligence_operation(game,"us","break_alliance","cn"),"history protects alliance")
	game.alternate_history = true
	check(game.government.intelligence_operation(game,"us","break_alliance","cn"),"covert attempt")
	check(game.economy.gold == 420,"covert cost")
	check(not game.government.intelligence_operation(game,"us","recon"),"shared intelligence quota")
	var covert_restore = Campaign.new()
	check(saver.restore(covert_restore, JSON.parse_string(JSON.stringify(saver.snapshot(game)))) and covert_restore.alternate_history and covert_restore.government.intelligence.size() == 1,"covert roundtrip")
	game.turn = 13
	check(game.current_date() == [1940,1],"turn date rollover")
	saver.save_path = "user://sea_dominion_functional_%d.json" % Time.get_ticks_usec()
	check(saver.save(game),"initial disk save")
	game.turn += 1
	check(saver.save(game),"second disk save")
	var bad: Dictionary = saver.snapshot(game)
	bad["naval"]["fleets"][0]["port"] = 9999
	var handle := FileAccess.open(saver.save_path,FileAccess.WRITE)
	handle.store_string(JSON.stringify(bad))
	handle.close()
	var recovered = Campaign.new()
	check(saver.load_campaign(recovered) and recovered.turn == game.turn - 1,"semantic corruption backup fallback")
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(saver.save_path + suffix))
	print("SEA_DOMINION_FUNCTIONAL_CHECKS ",checks," failures ",failures.size())
	quit(0 if failures.is_empty() else 1)
