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
	var scenario := preload("res://scripts/core/scenario_state.gd").new()
	var world := preload("res://data/world_registry.json")
	var representative = preload("res://scripts/ui/national_representative.gd")
	check(nations.size() == 27, "27 playable nations")
	var retired_sides := {"Ilya Fisanovich":"su","Viktor Drozd":"su","Sergei Zakharov":"su","Kaarlo Kijanen":"fi","Antti A. K. Salminen":"fi","Graham Fallowfield":"nz","Gunnar Hagberg":"se","Hendrik van der Stad":"nl"}
	var roster: Array = preload("res://data/naval_roster.json").data["people"]
	var art_class = preload("res://scripts/ui/fleet_art.gd")
	for old: String in retired_sides:
		var nation: String = retired_sides[old]
		var replacement: String = Save.RETIRED_PERSONNEL[old]
		check(not roster.any(func(row): return row["en"]==old) and roster.filter(func(row): return row["en"]==replacement and row["side"]==nation).size()==1,"Only verified replacement appears in roster "+replacement)
		check(art_class.portrait_basis(replacement,false)=="복무 기록 참고 창작 초상","No photographic claim for "+replacement)
		var seeded = Campaign.new()
		var active: Array = Regional.participants(nation,4,nations)
		check(seeded.start(nation,2,active),"Legacy slot fixture starts "+nation)
		var old_save: Dictionary = saver.snapshot(seeded)
		old_save["government"]["appointments"] = {"finance":old}
		old_save["government"]["staff"] = {old:2}
		old_save["government"]["used"] = {"service/"+old:2}
		old_save["council_reputation"] = {"finance":{old:{"last":"met","score":1}}}
		var before := JSON.stringify(old_save)
		var restored = Campaign.new()
		check(saver.restore(restored,old_save),"Restores legacy appointment "+old)
		check(restored.government.appointments.get("finance","")==replacement and restored.government.staff.get(replacement,-1)==2 and restored.government.used.get("service/"+replacement,-1)==2,"Preserves appointment and progress for "+replacement)
		check(restored.council_reputation.get("finance",{}).get(replacement,{}).get("score",0)==1 and JSON.stringify(old_save)==before,"Preserves council score without mutating saved input "+replacement)

	for nation in nations:
		for year in Campaign.YEARS:
			var date_code: int = year*100+scenario.month(year)
			var row: Array = representative.at_date(nation,date_code)
			check(row.size() == 3 and not str(row[1]).is_empty() and not str(row[2]).is_empty(),
				"%s %s national representative" % [nation,date_code])
	check(representative.at_date("es",193901)[1] == "마누엘 아사냐", "Spanish Republic at opening")
	check(representative.at_date("es",194007)[1] == "프란시스코 프랑코", "Spanish succession")
	check(representative.at_date("ar",194401)[1] == "페드로 파블로 라미레스", "Argentina January 1944")
	check(representative.at_date("cl",194207)[1] == "후안 안토니오 리오스", "Chile July 1942")
	check(representative.office_mark("dk","국왕") == "royal", "Danish royal office mark")
	check(not representative.civilian("크리스티안 10세") and representative.civilian("페드로 아기레 세르다"), "portrait dress follows artwork role")

	for y in Campaign.YEARS:
		var web: Dictionary = scenario.ANCHORS.data[str(y)]
		var relations := preload("res://scripts/diplomacy/diplomacy_state.gd").new()
		relations.initialize(nations)
		scenario.relations(relations,nations,y,true)
		var ports: Array = world.data["ports"].duplicate(true)
		scenario.owners(ports,y,true)
		for a in nations:
			for b in nations:
				if str(a) < str(b):
					check(relations.relation(a,b)==web["rel"].get(a+"|"+b,"peace"),"%s starting diplomacy %s/%s" % [y,a,b])
		for port in ports:
			if web["owners"].has(port["name"]):
				check(port["owner"] == web["owners"][port["name"]],"%s historical port %s" % [y,port["name"]])
	for nation in nations:
		for index in range(Campaign.YEARS.size()):
			var game = Campaign.new()
			game.ai.difficulty = ["easy","normal","hard","expert"][index % 4]
			var active: Array = Regional.participants(nation,4,nations)
			var context: String = "%s %s" % [nation,Campaign.YEARS[index]]
			check(game.start(nation,index,active),context + " start")
			check(game.current_date() == [Campaign.YEARS[index],scenario.month(Campaign.YEARS[index])],context + " calendar")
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
			check(restored.current_date() == game.current_date() and restored.turn == game.turn and restored.naval.fleets.size() == game.naval.fleets.size() and restored.outcome == game.outcome,context + " roundtrip")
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
	# Crew changes must preserve old saves and prevent repeat action or invalid data.
	var crew_game = Campaign.new()
	crew_game.start("jp",0,Regional.participants("jp",4,nations))
	var crew_fleet: Dictionary = crew_game.naval.fleets[0]
	var crew_key: String = crew_fleet["ships"][0]
	var gold_before: int = crew_game.economy.gold
	check(crew_game.naval.crew_command(crew_fleet["id"],"train","jp",crew_game.turn,crew_game.ports,crew_game.economy),"crew training")
	check(crew_game.naval.ships[crew_key]["xp"] == 30 and crew_game.economy.gold == gold_before - crew_fleet["ships"].size()*10,"crew progression and cost")
	check(not crew_game.naval.crew_command(crew_fleet["id"],"rest","jp",crew_game.turn,crew_game.ports,crew_game.economy),"crew repeat blocked")
	var crew_save: Dictionary = saver.snapshot(crew_game)
	var crew_restored = Campaign.new()
	check(saver.restore(crew_restored,JSON.parse_string(JSON.stringify(crew_save))) and int(crew_restored.naval.ships[crew_key]["xp"]) == 30,"crew save roundtrip")
	var invalid_crew: Dictionary = crew_save.duplicate(true)
	invalid_crew["naval"]["ships"][crew_key]["fatigue"] = 101
	check(not saver.restore(Campaign.new(),invalid_crew),"invalid crew rejected")
	for row in crew_save["naval"]["ships"].values():
		for field in ["xp","morale","fatigue","trained"]:
			row.erase(field)
	check(saver.restore(Campaign.new(),crew_save),"legacy Godot save accepted")
	crew_game.turn += 1
	crew_game.naval.ships[crew_key]["fatigue"] = 60
	check(crew_game.naval.crew_command(crew_fleet["id"],"rest","jp",crew_game.turn,crew_game.ports,crew_game.economy) and crew_game.naval.ships[crew_key]["fatigue"] == 25,"crew rest")
	crew_game.naval.recover_crews()
	check(crew_game.naval.ships[crew_key]["fatigue"] == 20,"monthly crew recovery")
	var defender: Dictionary = {}
	for f in crew_game.naval.fleets:
		if f["side"] != crew_game.side:
			defender = f
			break
	check(crew_game.tactical.setup(crew_fleet,defender,crew_game.naval.ships),"posture fixture")
	check(crew_game.tactical.set_posture("rush") and crew_game.tactical.points == 4,"rush setup")
	check(not crew_game.tactical.set_posture("guard"),"posture cannot be repeated")
	crew_game.tactical.end_phase()
	crew_game.tactical.end_phase()
	check(crew_game.tactical.round_number == 2 and crew_game.tactical.points == 3,"posture first round only")
	var art = preload("res://scripts/ui/fleet_art.gd")
	check(art.ship(crew_game.naval.ROSTER.data["ships"][crew_key]).get_width() == 144,"ship art")
	for hull in ["CV","BB","CA","DD","SS","AO","CL","FF"]:
		check(ResourceLoader.exists(art.ship_painting({"abbr":hull})),"recognizable daylight hull illustration "+hull)
	var by_hull: Dictionary = {}
	for ship_key: String in crew_game.naval.ROSTER.data["ships"]:
		var spec: Dictionary = crew_game.naval.ROSTER.data["ships"][ship_key]
		var path: String = art.ship_painting(spec,ship_key)
		if not path.begins_with("res://assets/fleet-daylight/"):
			continue
		by_hull[path] = true
		check(ResourceLoader.exists(path) and path == art.ship_painting(spec,ship_key),"new stable ship card art "+ship_key)
	check(by_hull.size() == 8,"all eight new ship illustrations can appear in the actual roster")
	var named_hulls: Dictionary = preload("res://data/named_fleet_gallery.json").data
	var detail_records: Dictionary = preload("res://data/web_entity_archive.json").data["ships"]
	var named_assets: Array[String] = []
	var named_digests: Array[String] = []
	check(named_hulls.size() >= 243 and named_hulls.has("fiIku-Turso") and named_hulls.has("noUla") and named_hulls.has("seGustaf V"),"existing sourced ship set and Gustaf V are populated")
	for named_key: String in named_hulls:
		var named_slug: String = named_hulls[named_key]["slug"]
		check(art.named_ship_has_reference(named_key) and not str(named_hulls[named_key].get("credit","")).is_empty(),"archive provenance recorded "+named_key)
		var record: Dictionary = detail_records.get(named_key,{})
		var reference_only: bool = named_hulls[named_key].get("archive_mode","") == "reference_only"
		check(record.is_empty() if reference_only else (not str(record.get("file","")).is_empty() and not str(record.get("license","")).is_empty()),"details-only licensed archive or reference-only art "+named_key)
		var named_path: String = "res://assets/named-fleet-gallery/%s.shipart" % named_slug
		var image_hash: String = FileAccess.get_sha256(named_path)
		var named_tex: Texture2D = art.named_ship_illustration(named_key)
		check(crew_game.naval.ROSTER.data["ships"].has(named_key) and named_tex != null and named_tex.get_width() >= 480 and not named_assets.has(named_slug) and not named_digests.has(image_hash),"unique registered named artwork "+named_key)
		named_assets.append(named_slug)
		named_digests.append(image_hash)
	check(art.ship_gallery_cache.size() <= 12,"named ship cache remains bounded")
	check(art.named_ship_illustration("grHydra").get_size()==Vector2(650,406) and not detail_records.has("grHydra"),"Hydra has dedicated 650x406 art and no embedded archive photo")
	check(art.named_ship_illustration("fiIku-Turso").get_size() == Vector2(650,406),"Iku-Turso standard ship plate")
	for hull_key_148: String in ["frLe Malin","nzKiwi","grAdrias","nlPiet Hein","grVasilissa Olga","roMărăști","roMărășești","seGöteborg","seStockholm","ptTejo","fiRiilahti","roNăluca","roRegina Maria","ptDouro","seDraken","seUlven","seGripen","deDithmarschen","brGreenhalgh","grSpetsai","brCabedelo","clSerrano","suOktyabrskaya Revolutsiya","seEhrensköld","brMarcílio Dias","brCarioca","brTupi"]:
		check(art.named_ship_illustration(hull_key_148).get_size()==Vector2(650,406),"standard complete hull plate "+hull_key_148)
	for batch_ship: String in ["deZ23","deZ24","deZ25","deU-96","deU-99"]:
		var batch_plate: Texture2D = art.named_ship_illustration(batch_ship)
		check(batch_plate != null and batch_plate.get_size() == Vector2(650,406) and art.named_ship_uses_historical_record(batch_ship) and not detail_records.has(batch_ship),"illustrated hull plate is 650x406 and is not an archival photo "+batch_ship)
	check(art.named_ship_illustration("unknown") == null,"unknown hulls still use class fallback")
	var harbor_pairs: Dictionary = {"그디니아":["gdynia-interwar-archive","port",3],"요코스카":["yokosuka","port"],"구레":["kure-irifuneyama-archive","industry",4],"지브롤터":["gibraltar","port"],"케이프타운":["cape-town-period-archive","commerce",4],"도버":["dover-period-archive","port",3],"알렉산드리아":["alexandria","port",4],"시드니":["sydney-period-archive","industry",4],"홍콩":["hong-kong-victoria-archive","commerce",3]}
	var early_images: Array[PackedByteArray] = []
	for title: String in harbor_pairs:
		var profile: Array = harbor_pairs[title]
		var harbor_view: Dictionary = {"name":title,"kind":"군항","commerce":3,"industry":3,"port":3,"damage":0}
		var threshold: int = int(profile[2]) if profile.size() > 2 else 4
		harbor_view[profile[1]] = threshold-1
		var basic: Image = art.harbor(harbor_view).get_image()
		check(art.harbor_scene(harbor_view) == profile[0] and art.named_harbor_stage(harbor_view) == "기본" and not early_images.has(basic.get_data()),"distinct baseline art "+title)
		early_images.append(basic.get_data())
		harbor_view[profile[1]] = threshold
		var grown: Image = art.harbor(harbor_view).get_image()
		check(art.harbor_scene(harbor_view) == profile[0]+"-expanded" and art.named_harbor_stage(harbor_view) == "확장" and basic.get_data() != grown.get_data(),"facility development changes the entire painting "+title)
		harbor_view["damage"] = 18
		_check_harbor_damage(harbor_view, grown, profile[0]+"-expanded", title)
	for plate: String in ["fleet","economy","diplomacy","tactical","chronicle"]:
		check(ResourceLoader.exists("res://assets/menu-daylight/%s.webp" % plate),"campaign menu painting exported "+plate)
	var gallery: Dictionary = preload("res://data/harbor_gallery.json").data
	var registry: Array = preload("res://data/world_registry.json").data["ports"]
	check(gallery.size() == 199,"199 gallery harbor pairs")
	for world_port: Dictionary in registry:
		var world_harbor := str(world_port["name"])
		check(not art.named_harbor_development(world_port).is_empty(),"every world harbor has individual development plates "+world_harbor)
	check(str(gallery["툴체아"][0]) == "tulcea-panorama","Tulcea now uses the archival panorama composition")
	check(FileAccess.file_exists("res://assets/harbor-gallery/tulcea-danube.portart") and FileAccess.file_exists("res://assets/harbor-gallery/tulcea-danube-expanded.portart"),"original Danube illustration pair remains reusable")
	check(str(gallery["푸껫"][0]) == "phuket-geography","Phuket reuses both earlier compositions with revised geography")
	check(FileAccess.file_exists("res://assets/harbor-gallery/phuket-trade.portart") and FileAccess.file_exists("res://assets/harbor-gallery/phuket-trade-expanded.portart"),"earlier Phuket paintings are retained intact")
	check(str(gallery["비사카파트남"][0]) == "visakhapatnam-photo-coast","Visakhapatnam uses the geographical photo-informed repaint")
	check(FileAccess.file_exists("res://assets/harbor-gallery/visakhapatnam-inner.portart") and FileAccess.file_exists("res://assets/harbor-gallery/visakhapatnam-inner-expanded.portart"),"earlier Visakhapatnam paintings are retained")
	check(str(gallery["리틀턴"][0]) == "lyttelton-te-papa-archive","Lyttelton replaces generic background with its own coastline and stages")
	check(FileAccess.file_exists("res://assets/harbor-gallery/wellington.portart") and FileAccess.file_exists("res://assets/harbor-gallery/wellington-expanded.portart"),"keep the original reusable Wellington fallback pair")
	check(FileAccess.file_exists("res://assets/harbor-gallery/lyttelton-whakaraupo-archive.portart") and FileAccess.file_exists("res://assets/harbor-gallery/lyttelton-whakaraupo-archive-expanded.portart"),"retain older Lyttelton pair")
	var quebec_base := {"name":"퀘벡","commerce":2}
	var quebec_built := {"name":"퀘벡","commerce":3}
	check(art.harbor_scene(quebec_base)=="quebec-riverfront-1930s" and art.harbor_scene(quebec_built)=="quebec-riverfront-1930s-expanded","Quebec shows the development variant")
	check(art.harbor(quebec_base).get_size()==Vector2(700,438) and art.harbor(quebec_built).get_size()==Vector2(700,438),"Quebec uses fixed port dimensions")
	check(FileAccess.file_exists("res://assets/harbor-gallery/quebec.portart") and FileAccess.file_exists("res://assets/harbor-gallery/quebec-expanded.portart"),"older Quebec art retained")
	var references_only: Dictionary = preload("res://data/historical_portraits.json").data
	check(not references_only.has("Rollo Mainguy") and not references_only.has("Philippe Auboyneau"),"reference-only photos are not in the game's archive")
	for gallery_name: String in gallery:
		var match_index: int = registry.find_custom(func(entry): return entry["name"] == gallery_name)
		check(match_index >= 0,"gallery harbor in canonical registry "+gallery_name)
		if match_index < 0:
			continue
		var gallery_entry: Array = gallery[gallery_name]
		var gallery_port: Dictionary = registry[match_index].duplicate(true)
		gallery_port[gallery_entry[1]] = gallery_port["size"]
		var early: Image = art.harbor(gallery_port).get_image()
		check(art.named_harbor_stage(gallery_port) == "기본" and early.get_width() >= 400,"gallery starting art decodes "+gallery_name)
		gallery_port[gallery_entry[1]] = int(gallery_entry[2])
		var advanced: Image = art.harbor(gallery_port).get_image()
		check(art.named_harbor_stage(gallery_port) == "확장" and advanced.get_width() >= 400 and early.get_data() != advanced.get_data(),"gallery upgrade uses new art "+gallery_name)
		gallery_port["damage"] = 18
		var expanded_scene := str(gallery_entry[4]) if gallery_entry.size()>4 else str(gallery_entry[0])+"-expanded"
		_check_harbor_damage(gallery_port, advanced, expanded_scene, gallery_name)
	for ship_id: String in ["dkHvalen","usEnterprise","thMaeklong","suSteregushchy","zaSouthern Seas","zaProtea"]:
		var picture: Texture2D = art.named_ship_illustration(ship_id)
		check(picture!=null and picture.get_size()==Vector2(650,406) and art.named_ship_has_reference(ship_id),"Exact standard referenced exterior art "+ship_id)
	var thai_roster: Dictionary = preload("res://data/naval_roster.json").data
	var thai_expansion: Array = preload("res://data/historical_expansion.json").data["expansion_nations"]["th"]["ships"]
	check(thai_roster["ships"]["thMaeklong"]["side"] == "th" and thai_roster["ship_dates"]["thMaeklong"][0] == 1937 and not thai_roster["ships"].has("thPhraya Phiphit"), "Maeklong is an independent Thai design; unverified old design retired")
	check(thai_expansion.any(func(row): return row[0] == "Maeklong") and not thai_expansion.any(func(row): return row[0] == "Phraya Phiphit"),"Thai expansion roster selects only the sourced replacement")
	var detail_deck: Texture2D = art.papanikolis_deck()
	var papanikolis_card: Texture2D = art.named_ship_illustration("grPapanikolis")
	check(detail_deck!=null and detail_deck.get_size()==Vector2(650,406) and papanikolis_card!=null and papanikolis_card.get_size()==Vector2(650,406) and papanikolis_card.get_image().get_data()!=detail_deck.get_image().get_data() and named_hulls["grPapanikolis"].get("art_license","")=="CC BY-SA 4.0","Papanikolis model-inspired hull is separate from the preserved deck and carries individual attribution")
	check(ResourceLoader.exists("res://assets/enterprise-cv6.webp") and detail_records.has("usEnterprise") and not detail_records.has("grPapanikolis"),"Prior Enterprise art and documentary record remain; the new Greek drawing is not a documentary photo")
	var aeger: Texture2D = art.named_ship_illustration("noÆger")
	check(aeger!=null and aeger.get_size()==Vector2(650,406) and art.named_ship_has_reference("noÆger") and not detail_records.has("noÆger"),"Æger uses its own standard archive-informed artwork without republishing the photo")
	var kount: Texture2D = art.ship_detail_texture("grKountouriotis")
	var kount_card: Texture2D = art.named_ship_illustration("grKountouriotis")
	check(kount!=null and kount.get_size()==Vector2(650,406) and kount_card!=null and kount_card.get_size()==Vector2(650,406) and kount_card.get_image().get_data()!=kount.get_image().get_data() and art.named_ship_uses_historical_record("grKountouriotis") and not detail_records.has("grKountouriotis"),"Kountouriotis has separate standard hull and aerial images without registering an archival photo")
	check(art.ship_detail_entry("grKountouriotis").get("license_url","")=="https://creativecommons.org/licenses/by/4.0/" and art.ship_detail_entry("grPapanikolis").get("source","")==art.PAPANIKOLIS_DECK_SOURCE,"Detail source captions keep the matching archive and original photo license")
	check(named_hulls["usEnterprise"]["reference"]=="https://www.archives.gov/research/military/navy-ships/aircraft-carriers.html" and named_hulls["usEnterprise"]["credit"].contains("520811") and detail_records.has("usEnterprise"),"Enterprise official catalog index corrected without replacing the documentary record")
	var piraeus := {"name":"피레아스","commerce":3}
	var piraeus_basic: Image = art.harbor(piraeus).get_image()
	piraeus["commerce"] = 4
	check(art.uses_archive_harbor_reference(piraeus) and art.harbor_scene(piraeus)=="piraeus-new-archive-expanded" and piraeus_basic.get_size()==Vector2i(700,438) and FileAccess.file_exists("res://assets/harbor-gallery/piraeus-new-archive.portart"),"Piraeus archive plate keeps the existing expanded painting and preserves the original basic asset")
	var dedicated_harbors := {
		"퍼스":["perth-swan-jetty-period","fremantle","port",3],
		"프레데릭스하운":["frederikshavn-old-harbor-period","frederikshavn-reused","port",2],
		"난퉁":["nantong-tianshenggang-period","nantong-reused","commerce",2],
		"망갈리아":["mangalia-interwar-period","mangalia-reused","port",3],
		"송클라":["songkhla-bo-yang-period","songkhla-reused","commerce",2],
		"과달카날":["guadalcanal-lunga-coast-period","guadalcanal-reused","port",3],
		"플리머스":["plymouth-sutton-harbor-period","plymouth-reused","industry",4],
		"암본":["ambon-bay-period","espiritu-santo-reused","port",2]
	}
	var port_photo_records: Dictionary = preload("res://data/web_entity_archive.json").data["ports"]
	var dedicated_hashes: Dictionary = {}
	for harbor_name: String in dedicated_harbors:
		var rule: Array = dedicated_harbors[harbor_name]
		var sample: Dictionary = {"name":harbor_name,rule[2]:int(rule[3])-1}
		check(not art.uses_repurposed_harbor_art(sample) and art.uses_archive_harbor_reference(sample) and not port_photo_records.has(harbor_name),"dedicated fictional art does not add an archive photo "+harbor_name)
		for suffix: String in ["","-expanded"]:
			sample[rule[2]] = int(rule[3]) - (1 if suffix.is_empty() else 0)
			var path := "res://assets/harbor-gallery/%s%s.portart" % [rule[0],suffix]
			var hash := FileAccess.get_sha256(path)
			check(art.harbor_scene(sample) == str(rule[0])+suffix and art.harbor(sample).get_size() == Vector2(700,438) and not hash.is_empty() and not dedicated_hashes.has(hash),"distinct correctly sized art at existing development level "+harbor_name+suffix)
			dedicated_hashes[hash] = true
			check(FileAccess.file_exists("res://assets/harbor-gallery/%s%s.portart" % [rule[1],suffix]),"old fallback retained "+harbor_name+suffix)
	for documented_port_name: String in ["포르투","헤시피","올레순","보되","산투스","다윈","툴롱","콜롬보","웰링턴","헬싱키","마드라스","덴헬더","알제","트링코말리","리틀턴","봄베이","프리맨틀","베르겐","로테르담","스톡홀름","칭다오","리우데자네이루","피레아스","오슬로","트론헤임","시드니","케이프타운","발파라이소","푼샬","폰타델가다","도버"]:
		check(not art.uses_repurposed_harbor_art({"name":documented_port_name}) and str(gallery[documented_port_name][0]).ends_with("-archive"),"historical art stays on the documented harbor "+documented_port_name)
	for name: String in ["로사이스","살라미스"]:
		var port_row: Dictionary={"name":name,"port":2}
		var plate: Image=art.harbor(port_row).get_image()
		port_row["port"]=3
		var expanded: Image=art.harbor(port_row).get_image()
		check(not art.uses_repurposed_harbor_art(port_row) and art.uses_archive_harbor_reference(port_row) and plate.get_size()==Vector2i(700,438) and expanded.get_size()==plate.get_size() and expanded.get_data()!=plate.get_data(),"Dedicated historical harbor stages "+name)
		var old_slug: String="rosyth-reused" if name=="로사이스" else "salamis-reused"
		check(not port_photo_records.has(name) and FileAccess.file_exists("res://assets/harbor-gallery/"+old_slug+".portart") and FileAccess.file_exists("res://assets/harbor-gallery/"+old_slug+"-expanded.portart"),"Retain original scenes and do not add an unlicensed harbor photo "+name)
	var new_harbors := {"디에고수아레스":["diego-suarez-dockyard-period","diego-suarez-reused","port",3],"나탈":["natal-potengi-period","natal-recife-reuse","port",2],"벨렝":["belem-guajara-period","santos-reused","commerce",2]}
	for name: String in new_harbors:
		var spec: Array=new_harbors[name]
		var harbor: Dictionary={"name":name,spec[2]:spec[3]-1}
		var basic: Image=art.harbor(harbor).get_image()
		check(art.harbor_scene(harbor)==spec[0] and art.uses_archive_harbor_reference(harbor) and not art.uses_repurposed_harbor_art(harbor),"Dedicated basic harbor and original threshold "+name)
		harbor[spec[2]]=spec[3]
		var developed: Image=art.harbor(harbor).get_image()
		check(art.harbor_scene(harbor)==spec[0]+"-expanded" and basic.get_size()==Vector2i(700,438) and developed.get_size()==basic.get_size() and developed.get_data()!=basic.get_data(),"Dedicated expanded harbor "+name)
		check(not port_photo_records.has(name) and FileAccess.file_exists("res://assets/harbor-gallery/"+spec[1]+".portart") and FileAccess.file_exists("res://assets/harbor-gallery/"+spec[1]+"-expanded.portart"),"Legacy harbor stages remain, with no documentary photo "+name)
	var newer=[["이키케", "iquique-nitrate-period", "iquique-reused", "commerce", 2], ["베르겐 외항", "bergen-outer-nordnes-period", "bergen", "industry", 3], ["이스트런던", "east-london-buffalo-period", "east-london-reused", "port", 2], ["룰레오", "lulea-svarton-period", "lulea-reused", "industry", 2]]
	for spec in newer:
		var typed: Dictionary={"name":spec[0],spec[3]:spec[4]-1}
		var base: Image=art.harbor(typed).get_image()
		check(art.harbor_scene(typed)==spec[1] and art.uses_archive_harbor_reference(typed) and not art.uses_repurposed_harbor_art(typed),"Port-specific basic art and unchanged stage "+spec[0])
		typed[spec[3]]=spec[4]
		var expanded: Image=art.harbor(typed).get_image()
		check(art.harbor_scene(typed)==spec[1]+"-expanded" and base.get_size()==Vector2i(700,438) and expanded.get_size()==base.get_size() and expanded.get_data()!=base.get_data(),"Port-specific expanded stage "+spec[0])
		check(not port_photo_records.has(spec[0]) and FileAccess.file_exists("res://assets/harbor-gallery/"+spec[2]+".portart") and FileAccess.file_exists("res://assets/harbor-gallery/"+spec[2]+"-expanded.portart"),"Previous reusable stages preserved with no mismatched photo "+spec[0])
	var da_vinci: Texture2D=art.named_ship_illustration("itDa Vinci")
	check(da_vinci!=null and da_vinci.get_size()==Vector2(650,406) and art.named_ship_has_reference("itDa Vinci") and not detail_records.has("itDa Vinci"),"Wartime Da Vinci displays standard exterior fictional art, not a photo")
	for id: String in ["dkRota","itTarvisio","grKatsonis"]:
		var dedicated: Texture2D=art.named_ship_illustration(id)
		check(dedicated!=null and dedicated.get_size()==Vector2(650,406) and not detail_records.has(id),"Dedicated hull only, not a photo "+id)
	check(port_photo_records.has("산투스") and not port_photo_records.has("벨렝"),"Santos archive is never displayed on dedicated Belém scenery")
	for previous in ["fortaleza","funchal-period-archive","ponta-delgada-reused","natal","porto","recife","alesund-reused","bodo-reused","santos-reused","darwin-reused","belem"]:
		check(FileAccess.file_exists("res://assets/harbor-gallery/"+previous+".portart") and FileAccess.file_exists("res://assets/harbor-gallery/"+previous+"-expanded.portart"),"previous original stages retained: "+previous)
	var brest := {"name":"브레스트","kind":"무역항","port":3,"damage":0}
	var brest_basic: Image = art.harbor(brest).get_image()
	brest["port"]=4
	var brest_developed: Image = art.harbor(brest).get_image()
	check(art.uses_archive_harbor_reference(brest) and art.harbor_scene(brest)=="brest-1940-archive-expanded" and brest_basic.get_size()==Vector2i(700,438) and brest_developed.get_size()==brest_basic.get_size() and brest_developed.get_data()!=brest_basic.get_data(),"Brest documented basic and developed standard plates are distinct")
	check(FileAccess.file_exists("res://assets/harbor-gallery/brest.portart") and FileAccess.file_exists("res://assets/harbor-gallery/brest-expanded.portart"),"Brest previous scene pair retained")
	var pearl := {"name":"진주만","kind":"본토 군항","port":4,"damage":0}
	var pearl_early: Image = art.harbor(pearl).get_image()
	pearl["port"] = 5
	check(art.harbor_scene(pearl) == "pearl-ford-island-archive-expanded" and pearl_early.get_data() != art.harbor(pearl).get_image().get_data() and art.uses_archive_harbor_reference(pearl) and ResourceLoader.exists("res://assets/painted-daylight/port-oahu-expanded.webp"),"Pearl Harbor keeps the expansion rule, original and a distinct basic stage")
	for pair: Array in [["kure","maizuru"],["yokosuka","ominato"],["malta","bizerte"]]:
		for suffix: String in ["","-expanded"]:
			var old_dir: String = "res://assets/harbor-gallery/" if pair[0] == "malta" else "res://assets/painted-daylight/port-"
			var old_ext: String = ".portart" if pair[0] == "malta" else ".webp"
			var from_file: String = old_dir + pair[0] + suffix + old_ext
			var to_file: String = "res://assets/harbor-gallery/" + pair[1] + suffix + ".portart"
			# Source textures are imported resources in exported packs, not raw WebP files.
			var original := Image.new()
			if pair[0]=="malta":
				original.load_webp_from_buffer(FileAccess.get_file_as_bytes(from_file))
			elif ResourceLoader.exists(from_file):
				var legacy: Texture2D = load(from_file)
				if legacy!=null:
					original = legacy.get_image()
			var adapted := Image.new()
			var decoded := adapted.load_webp_from_buffer(FileAccess.get_file_as_bytes(to_file))
			check(decoded==OK and not original.is_empty() and not adapted.is_empty() and original.get_data()!=adapted.get_data(),"repurposed harbor has distinct artwork " + pair[1] + suffix)
	check(art.gallery_cache.size() <= 12,"gallery memory remains bounded")
	var wake := {"name":"웨이크섬","kind":"전초기지","damage":0}
	var wake_source: Image = preload("res://assets/harbor/wake.webp").get_image()
	check(art.harbor_scene(wake) == "wake-atoll" and art.harbor(wake).get_width() >= 480 and not wake_source.is_empty(),"Wake uses the new documented atoll plate; original source art retained")
	var manila: Dictionary = {"name":"마닐라","kind":"무역항","commerce":3,"damage":0}
	var manila_source := Image.new()
	var expanded_source := Image.new()
	check(manila_source.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/harbor-gallery/manila.portart")) == OK and expanded_source.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/harbor-gallery/manila-expanded.portart")) == OK,"Manila documented source assets decode")
	var manila_before: Image = art.harbor(manila).get_image()
	check(art.harbor_scene(manila) == "manila" and manila_before.get_data() == manila_source.get_data(),"Manila starts on the exact new basic art")
	manila["commerce"] = 4
	var manila_after: Image = art.harbor(manila).get_image()
	check(art.harbor_scene(manila) == "manila-expanded" and manila_before.get_data() != manila_after.get_data() and manila_after.get_data() == expanded_source.get_data(),"Manila upgrade switches to exact developed artwork")
	var batavia := {"name":"바타비아","kind":"무역항","commerce":4}
	check(art.harbor_scene(batavia) == "batavia-archive-expanded" and ResourceLoader.exists("res://assets/painted-daylight/port-monsoon.webp"),"Batavia uses the new exact plate; previous regional art remains available")
	manila["damage"] = 70
	_check_harbor_damage(manila, manila_after, "manila-expanded", "마닐라 · 심한 피해")
	var fallback_harbor := {"name":"Unregistered fallback harbor","kind":"무역항","commerce":4,"damage":18}
	check(art.harbor_scene(fallback_harbor).is_empty() and art.harbor(fallback_harbor).get_width() == 144,"generic harbor retains damage diagram fallback")
	check(art.insignia("staff",3).get_width() == 144,"rank art")
	check(art.portrait("role test",true,0,"","jp").get_image().get_data() != art.portrait("role test",true,0,"","us").get_image().get_data(),"regional period dress assets remain distinct")
	for dress: String in ["civil","naval"]:
		for region: String in ["east","west","med","tropic"]:
			for variant in range(1 if dress == "civil" and region in ["med","tropic"] else 2):
				check(ResourceLoader.exists("res://assets/portrait-daylight/%s-%s-%d.webp" % [dress,region,variant]),"new role portrait loads")
	check(art.portrait_painting("빌헬미나",true,"nl").ends_with("civil-royal.webp"),"queen uses the role-appropriate dedicated illustration")
	var documented_people: Dictionary = preload("res://data/named_portrait_gallery.json").data
	for added_person: String in ["Izrail Ilyich Fisanovich", "Valentin Petrovich Drozd", "Semyon Egorovich Zakharov", "Kalervo Kijanen", "Arto Kivikuru", "Sydney W. Hicks", "Stig H:son Ericson", "Henri Herman Laurens Pröpper", "Fang Ying", "Pieter Andréa Mulock van der Vlies Bik", "Ernst Krüder", "Heinrich Liebe", "Wilhelm Meisel", "Jisaku Okada", "Noboru Owada", "Werner Fuchs", "Hans-Günther Lange", "John Hilliard", "Rudolf Stange", "Hans-Heinrich Wurmbach", "Kurt Fricke", "Herbert Schultze", "Heinrich Lehmann-Willenbrock", "Fritz-Julius Lemp", "Werner Hartmann", "Jürgen Oesten", "Adalbert Schnee", "Victor Oehrn", "Klaus Scholtz", "Helmuth von Ruckteschell", "Günther Gumprich", "Aleksandr Orel", "Gino Pavesi", "Luigi Longanesi Cattani", "Livio Piomarta", "Valentin Starikov", "Walter Warzecha", "Admiral Hubert Schmundt", "Theodor Burchardi", "Günther Prien", "Joachim Schepke", "Wolfgang Lüth", "Reinhard Hardegen", "Yaroslav Iosseliani", "Luang Sinthusongkhramchai", "Luang Phrom Viraphan", "Pieter de Jong", "Ivan Eliseev", "Otto Kretschmer", "Ernst Lindemann", "Hans Langsdorff", "Hans-Georg von Friedeburg", "Erich Topp", "Otto Ciliax", "Hellmuth Heye", "Bernhard Rogge", "Ian McGeoch", "Roman Stankiewicz", "André Marquis", "Francisco Moreno Fernández", "Charles Lamb", "Henryk Kłoczkowski", "Jerzy Umecki", "Pierre Gilly", "Zenji Abe", "Toshio Abe", "Sangad Chaloryu", "James Dalgleish", "Enea Navarrini", "Romeo Oliva", "Athos Fraternale", "Enzo Grossi", "Dimitrios Ikonomou", "H. M. L. F. E. van Oostrom Soede", "Vladimir Konovalov", "Ivan Travkin", "Vasily Platonov", "Vladimir Alafuzov", "Stepan Kucherov", "Yuri Panteleyev", "Nikolai Vinogradov", "Georgy Kholostyakov", "Grigory Shchedrin", "Magomet Gadzhiyev", "Otto Schniewind", "Hermann Böhm", "Wilhelm Marschall", "Alfred Saalwächter", "Bruno Brivonesi", "Mario Falangola", "Giovanni Galati", "Giuseppe Lombardi", "Epameinondas Kavvadias", "Lin Zun", "Hugh Mackenzie", "Erik af Klint", "Stanisław Hryniewiecki", "Tadeusz Morgenstern-Podjazd", "Nicolae Păiș", "Tadeusz Gorazdowski", "Karol Korytowski", "Borys Karnicki", "Eugeniusz Pławski"]:
		var added_portrait: Texture2D = art.portrait(added_person,false,0,"","",false)
		check(not art.documented_portrait_path(added_person,false).is_empty() and added_portrait!=null and added_portrait.get_size()==Vector2(500,625) and documented_people[added_person]["archive_mode"]=="reference_only" and not preload("res://data/historical_portraits.json").data.has(added_person),"Dedicated archive-inspired portrait without embedded photograph "+added_person)
	check(art.portrait("James D. Prentice",false,0,"","ca",false).get_size()==Vector2(500,625) and documented_people["James D. Prentice"]["archive_mode"]=="reference_only" and not preload("res://data/historical_portraits.json").data.has("James D. Prentice"),"Prentice scene portrait loads without a packaged photo")
	check(art.named_ship_illustration("ptLima").get_size()==Vector2(650,406) and not detail_records.has("ptLima"),"Lima illustration has standard framing and no packaged photograph")
	var bergen_detail:Texture2D=art.record_detail_texture("port","베르겐")
	check(bergen_detail!=null and bergen_detail.get_size()==Vector2(700,438) and preload("res://data/harbor_gallery.json").data["베르겐"][0]=="bergen-archive","Bergen harbor detail coexists with the original gallery")
	var institutional_portrait_refs := {"Henry Morgenthau Jr.":"https://home.treasury.gov/about/history/prior-secretaries/henry-morgenthau-jr-1934-1945", "Georges Cabanier":"https://www.ordredelaliberation.fr/fr/compagnons/georges-cabanier", "Georges Thierry d’Argenlieu":"https://www.ordredelaliberation.fr/fr/compagnons/georges-thierry-dargenlieu", "Jean L’Herminier":"https://museedelaresistanceenligne.org/media2772-Commandant-Lherminier", "Marcel Gensoul":"https://museedesetoiles.fr/piece/amiral-gensoul-3/", "Robert Sherbrooke":"https://www.npg.org.uk/collections/search/portrait/mw102968/Robert-Rupert-St-Vincent-Sherbrooke", "Philippe Auboyneau":"https://www.ordredelaliberation.fr/fr/collection/630f095a18d4961067e38359","Rollo Mainguy":"https://www.canada.ca/en/navy/services/history/leaders/commanders-list/edmond-rollo-mainguy.html","Victor Brodeur":"https://www.warmuseum.ca/cwm/exhibitions/navy/print_description-e.aspx%40source%3Dsearch%26section%3D4%26h_number%3D4-A-15-m%26img_file%3De-20000209-005_front.html","Frederick Getting": "https://collection.awm.gov.au/C324532", "Harold Showers": "https://www.awm.gov.au/collection/C358723","Harry DeWolf": "https://www.canada.ca/en/navy/services/history/leaders/commanders-list/harry-george-dewolf.html", "Jorge Dodsworth Martins": "https://www.marinha.mil.br/com1dn/conteudo/contra-almirante-jorge-dodsworth-martins", "Alfredo Carlos Soares Dutra": "https://repositoriodphdm.marinha.mil.br/bitstream/handle/123456789/849673/Alfredo%20Carlos%20Soares%20Dutra%20-%20AE.pdf?isAllowed=y&sequence=3", "Julio Allard Pinto": "https://arhisar.infodi.cl/items/show/10511", "Ary dos Santos Rangel": "https://hotsites.marinha.mil.br/construcao-naval/ary-rongel.html"}
	institutional_portrait_refs["Izrail Ilyich Fisanovich"] = "https://holocaustmuseum.kharkov.ua/didgest-e/didgest-2014/11-2014/index.html"
	institutional_portrait_refs["Valentin Petrovich Drozd"] = "https://ke-culture.gov-murman.ru/slovnik/?ELEMENT_ID=94268"
	institutional_portrait_refs["Semyon Egorovich Zakharov"] = "https://photo.rgakfd.ru/person/915492"
	institutional_portrait_refs["Kalervo Kijanen"] = "https://www.doria.fi/bitstream/handle/10024/182619/Sotamuseo_Vesikko_EN_2021_netti.pdf?sequence=1#page=10"
	institutional_portrait_refs["Arto Kivikuru"] = "https://www.doria.fi/bitstream/handle/10024/130588/S%C3%A4%C3%A4m%C3%A4nen_verkkoversio_final1-1.pdf#page=55"
	institutional_portrait_refs["Sydney W. Hicks"] = "https://navymuseum.co.nz/explore/by-collections/oral-histories/hicks-lieutenant-commander-s-w/"
	institutional_portrait_refs["Stig H:son Ericson"] = "https://www.svensktidskrift.se/flottans-beredskapstjanst-under-tre-ar/"
	institutional_portrait_refs["Henri Herman Laurens Pröpper"] = "https://openbeelden.nl/media/43830/Nieuwe_bevelhebber_der_zeestrijdkrachten"
	institutional_portrait_refs["Ioan Bălănescu"] = "https://www.navy.ro/despre/comandanti/comandanti_14.php"
	institutional_portrait_refs["Constantin Costăchescu"] = "https://www.navy.ro/media/revista_mr/numere/rmr66.pdf#page=28"
	institutional_portrait_refs["Jacques-Yves Cousteau"] = "https://www.academie-francaise.fr/les-immortels/jacques-yves-cousteau"
	institutional_portrait_refs["Philippe de Gaulle"] = "https://www.ordredelaliberation.fr/fr/deces-de-lamiral-philippe-de-gaulle"
	institutional_portrait_refs["Paul Ortoli"] = "https://www.ordredelaliberation.fr/fr/compagnons/paul-ortoli"
	institutional_portrait_refs["Pierre Ponchardier"] = "https://www.ordredelaliberation.fr/fr/compagnons/pierre-ponchardier"
	institutional_portrait_refs["Horatio Nelson Lay"] = "https://navalandmilitarymuseum.org/wp-content/uploads/2021/12/CFB-Esquimalt-Museum-Crowsnest-Volume10-Number-03-Jan-1958.pdf#page=11"
	institutional_portrait_refs["James D. Prentice"] = "https://legionmagazine.com/the-newfoundland-escort-force/"
	institutional_portrait_refs["Frederick H. Sherwood"] = "https://www.canada.ca/en/navy/corporate/history-heritage/canadian-naval-heroes/fred-sherwood.html"
	institutional_portrait_refs["Thore Horve"] = "https://snl.no/Thore_Horve"
	institutional_portrait_refs["Jeffry Brock"] = "https://navalandmilitarymuseum.org/wp-content/uploads/2021/10/CFB-Esquimalt-Museum-Crowsnest-Volume16-Number-11-Nov-1964.pdf#page=14"
	institutional_portrait_refs["Guy Hallifax"] = "https://www.samilitaryhistory.org/jnl2/vol192ls.html"
	for art_person: String in ["Jeffry Brock","Guy Hallifax"]:
		var new_portrait: Texture2D = art.portrait(art_person,false,0,"","",false)
		check(not art.documented_portrait_path(art_person,false).is_empty() and new_portrait!=null and new_portrait.get_size()==Vector2(500,625) and documented_people[art_person]["archive_mode"]=="reference_only","archive inspired Brock/Hallifax portrait "+art_person)
	for art_hull: String in ["thTrad","thPhuket","thPatani","thSinsamut"]:
		var new_hull: Texture2D = art.named_ship_illustration(art_hull)
		check(new_hull!=null and new_hull.get_size()==Vector2(650,406) and not detail_records.has(art_hull),"Thai art is independent and does not embed a photograph "+art_hull)
		check(art.named_ship_uses_sister_reference(art_hull)==(art_hull!="thSinsamut"),"sister-reference caption is limited to documented entries "+art_hull)
	var registered_people_photos: Dictionary = preload("res://data/historical_portraits.json").data
	var canadian_lay := art.portrait("Horatio Nelson Lay",false,0,"","ca",false)
	var canadian_welland := art.portrait("Robert P. Welland",false,0,"","ca",false)
	for name_key: String in ["Horatio Nelson Lay","호레이쇼 레이","Robert P. Welland"]:
		var t: Texture2D = art.portrait(name_key,false,0,"","ca",false)
		check(t!=null and t.get_size()==Vector2(500,625) and documented_people[name_key]["archive_mode"]=="reference_only" and not registered_people_photos.has(name_key),"Canadian archive-inspired portrait without packaged photograph "+name_key)
	check(art.documented_portrait_path("호레이쇼 레이",false)==art.documented_portrait_path("Horatio Nelson Lay",false),"English and Korean Lay map to the same dedicated portrait")
	check(canadian_lay.get_image().get_data()!=canadian_welland.get_image().get_data(),"Canadian archive-inspired portraits display distinct faces")
	for name_key: String in ["Frederick H. Sherwood","Elias Corneliussen","Thore Horve"]:
		var t: Texture2D = art.portrait(name_key,false,0,"","",false)
		check(t!=null and t.get_size()==Vector2(500,625) and documented_people[name_key]["archive_mode"]=="reference_only" and not registered_people_photos.has(name_key),"New sourced portrait without documentary photo "+name_key)
	check(documented_people["Elias Corneliussen"]["art_license"]=="CC BY-SA 3.0","Portrait adaptation credits the original license")
	for ship_key: String in ["ptDelfim","ptGolfinho","ptEspadarte"]:
		var t: Texture2D = art.named_ship_illustration(ship_key)
		check(t!=null and t.get_size()==Vector2(650,406) and not detail_records.has(ship_key),"New ship reference installs only the redrawn hull "+ship_key)
	var harbor_base: Dictionary = preload("res://data/harbor_gallery.json").data
	for port: String in ["트롬쇠","크리스티안산"]:
		var t: Texture2D = art.record_detail_texture("port",port)
		var base_slug := "tromso" if port=="트롬쇠" else "kristiansand"
		check(t!=null and t.get_size()==Vector2(700,438) and harbor_base[port][0]==base_slug and harbor_base[port][1]=="commerce" and int(harbor_base[port][2])==2,"Optional historical harbor view keeps base/development selection "+port)

	for iberia_person_key: String in ["Jacques-Yves Cousteau","Philippe de Gaulle"]:
		var portrait: Texture2D = art.portrait(iberia_person_key,false,0,"","fr",false)
		check(portrait!=null and portrait.get_size()==Vector2(500,625) and documented_people[iberia_person_key]["archive_mode"]=="reference_only" and not registered_people_photos.has(iberia_person_key),"Dedicated early-career creative French portrait "+iberia_person_key)
	for iberia_ship_key: String in ["esHuesca","esTeruel"]:
		var hull: Texture2D = art.named_ship_illustration(iberia_ship_key)
		check(hull!=null and hull.get_size()==Vector2(650,406) and art.named_ship_has_reference(iberia_ship_key) and not detail_records.has(iberia_ship_key),"Dedicated reference-only Spanish ship "+iberia_ship_key)
	for romanian_person_key: String in ["Ioan Bălănescu","Constantin Costăchescu"]:
		var portrait: Texture2D = art.portrait(romanian_person_key,false,0,"","ro",false)
		check(portrait!=null and portrait.get_size()==Vector2(500,625) and documented_people[romanian_person_key]["archive_mode"]=="reference_only" and not registered_people_photos.has(romanian_person_key),"Romanian portrait stays separate from archival photos "+romanian_person_key)
	var marsuinul: Texture2D = art.named_ship_illustration("roMarsuinul")
	check(marsuinul!=null and marsuinul.get_size()==Vector2(650,406) and art.named_ship_has_reference("roMarsuinul") and not detail_records.has("roMarsuinul"),"Marsuinul uses its creative ship illustration only")
	var constanta_detail: Texture2D = art.record_detail_texture("port","콘스탄차")
	check(constanta_detail!=null and constanta_detail.get_size()==Vector2(700,438) and harbor_base["콘스탄차"]==["constanta-historical-archive","industry",4.0],"Constanta detail leaves its old base and industry expansion intact")
	var palma: Texture2D = art.record_detail_texture("port","팔마")
	check(palma!=null and palma.get_size()==Vector2(700,438) and harbor_base["팔마"]==["palma-archive","commerce",2.0],"Palma detail preserves the original harbor selector")
	var trondheim: Texture2D = art.record_detail_texture("port","트론헤임")
	check(trondheim!=null and trondheim.get_size()==Vector2(700,438) and harbor_base["트론헤임"]==["trondheim-period-archive","port",3.0],"Trondheim detail preserves the original harbor selector")
	check(documented_people["Thore Horve"]["license_url"]=="https://creativecommons.org/licenses/by/2.0/","Horve archive attribution retains the original license")
	institutional_portrait_refs["도조 히데키"] = "https://www.ndl.go.jp/portrait/datas/142"
	institutional_portrait_refs["요나이 미쓰마사"] = "https://www.ndl.go.jp/portrait/e/datas/218/"
	institutional_portrait_refs["히라누마 기이치로"] = "https://www.ndl.go.jp/portrait/e/datas/179/"
	institutional_portrait_refs["고이소 구니아키"] = "https://www.ndl.go.jp/portrait/e/datas/74/"
	institutional_portrait_refs["시데하라 기주로"] = "https://www.ndl.go.jp/portrait/e/datas/274/"
	institutional_portrait_refs["아베 노부유키"] = "https://www.ndl.go.jp/portrait/e/datas/2/"
	institutional_portrait_refs["스즈키 간타로"] = "https://www.ndl.go.jp/portrait/e/datas/113/"
	for name_key: String in ["요나이 미쓰마사","히라누마 기이치로","고이소 구니아키","시데하라 기주로","아베 노부유키","스즈키 간타로"]:
		var is_civilian := name_key in ["히라누마 기이치로","시데하라 기주로","스즈키 간타로"]
		check(art.portrait(name_key,is_civilian,0,"","jp",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has(name_key),"NDL-sourced cabinet art is full sized and contains no archive photo "+name_key)
	institutional_portrait_refs["Jean Abrial"] = "https://museedesetoiles.fr/piece/amiral-abrial-7/"
	institutional_portrait_refs["Gabriel Auphan"] = "https://museedesetoiles.fr/piece/contre-amiral-auphan/"
	institutional_portrait_refs["Louis Kahn"] = "https://museedesetoiles.fr/piece/ingenieur-general-marine-kahn-2/"
	institutional_portrait_refs["Henri Nomy"] = "https://museedesetoiles.fr/piece/amiral-nomy/"
	institutional_portrait_refs["René Godfroy"] = "https://museedesetoiles.fr/piece/vice-amiral-godfroy/"
	institutional_portrait_refs["Georges Robert"] = "https://museedesetoiles.fr/piece/amiral-robert/"
	institutional_portrait_refs["Pierre Barjot"] = "https://museedesetoiles.fr/piece/amiral-barjot-3/"
	for name_key: String in ["Jean Abrial","Gabriel Auphan","Louis Kahn","Henri Nomy"]:
		check(art.portrait(name_key,false,0,"","fr",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has(name_key),"French museum portrait is full size with no packaged documentary photo "+name_key)
	institutional_portrait_refs["Dudley North"] = "https://www.npg.org.uk/collections/search/portrait/mw110106/Sir-Dudley-Burton-Napier-North"
	institutional_portrait_refs["Gerald Dickens"] = "https://www.npg.org.uk/collections/search/portrait/mw108559/Sir-Gerald-Charles-Dickens"
	institutional_portrait_refs["Lachlan Mackintosh"] = "https://www.npg.org.uk/collections/search/portrait/mw237659/Lachlan-Donald-Mackintosh"
	institutional_portrait_refs["Friedrich Ruge"] = "https://www.bild.bundesarchiv.de/dba/en/search/?query=118604031"
	for name: String in ["Gerald Dickens","Dudley North","Lachlan Mackintosh","Friedrich Ruge"]:
		check(art.portrait(name,false,0,"","uk",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has(name),"Dedicated portrait is not a photograph "+name)
	institutional_portrait_refs["Silvio de Noronha"] = "https://www.arquivodamarinha.dphdm.mar.mil.br/index.php/noronha-sylvio-de"
	check(not art.documented_portrait_path("Silvio de Noronha",false).is_empty() and art.portrait("Silvio de Noronha",false,0,"","br",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Silvio de Noronha"),"New period portrait, no packaged photo: Silvio de Noronha")
	institutional_portrait_refs["Carlo Cattaneo"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/CattaneoCarlo.aspx"
	check(not art.documented_portrait_path("Carlo Cattaneo",false).is_empty() and art.portrait("Carlo Cattaneo",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Carlo Cattaneo"),"New period portrait, no packaged photo: Carlo Cattaneo")
	institutional_portrait_refs["Antonio Toscano"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/ToscanoAntonino.aspx"
	check(not art.documented_portrait_path("Antonio Toscano",false).is_empty() and art.portrait("Antonio Toscano",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Antonio Toscano"),"New period portrait, no packaged photo: Antonio Toscano")
	institutional_portrait_refs["Gianfranco Gazzana Priaroggia"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/GazzanaPriaroggia.aspx"
	check(not art.documented_portrait_path("Gianfranco Gazzana Priaroggia",false).is_empty() and art.portrait("Gianfranco Gazzana Priaroggia",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Gianfranco Gazzana Priaroggia"),"New period portrait, no packaged photo: Gianfranco Gazzana Priaroggia")
	institutional_portrait_refs["Salvatore Todaro"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/TodaroSalvatore.aspx"
	check(not art.documented_portrait_path("Salvatore Todaro",false).is_empty() and art.portrait("Salvatore Todaro",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Salvatore Todaro"),"New period illustration, not a source photo: Salvatore Todaro")
	institutional_portrait_refs["Primo Longobardo"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/LongobardoPrimo.aspx"
	check(not art.documented_portrait_path("Primo Longobardo",false).is_empty() and art.portrait("Primo Longobardo",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Primo Longobardo"),"New period illustration, not a source photo: Primo Longobardo")
	institutional_portrait_refs["Teseo Tesei"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/Teseiteseo.aspx"
	check(not art.documented_portrait_path("Teseo Tesei",false).is_empty() and art.portrait("Teseo Tesei",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Teseo Tesei"),"New period illustration, not a source photo: Teseo Tesei")
	institutional_portrait_refs["Mario Arillo"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/MarioArillo.aspx"
	check(not art.documented_portrait_path("Mario Arillo",false).is_empty() and art.portrait("Mario Arillo",false,0,"","it",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has("Mario Arillo"),"New period illustration, not a source photo: Mario Arillo")
	var named_people_hashes: Array[String] = []
	check(documented_people.size() >= 301 and documented_people.has("Frederick Getting") and documented_people.has("André Lemonnier"),"documented portrait catalog preserves existing and newly covered subjects")
	for name_key: String in ["조지 6세","Kingsley Wood","John Anderson","Pierre Mendès France","Henry Morgenthau Jr."]:
		check(art.portrait(name_key,true,0,"","uk",false).get_size()==Vector2(500,625) and not art.documented_portrait_path(name_key,true).is_empty(),"standard sourced civilian portrait "+name_key)
	institutional_portrait_refs["Tadeusz Gorazdowski"] = "https://www.foto.karta.org.pl/nasze-zbiory/kolekcje/ok_0915_instytut_polski_i_muzeum_sikorskiego,57720,zdjecie.html"
	institutional_portrait_refs["Karol Korytowski"] = "https://kulturaparyska.com/fr/publication/download/12307#page=59"
	institutional_portrait_refs["Borys Karnicki"] = "https://www.kombatanci.gov.pl/images/DOC/Kombatant/2013/201304.pdf#page=6"
	institutional_portrait_refs["Eugeniusz Pławski"] = "https://www.sosw.elblag.com.pl/sosw/zolnierze_tulacze/33_PLAWSKI_Eugeniusz_komdr.pdf#page=1"
	institutional_portrait_refs["Ioannis Toumbas"] = "https://www.searchculture.gr/aggregator/edm/ELIA/000100-22_429955"
	institutional_portrait_refs["Eugène Lacomblé"] = "https://museummilitairetraditie.nl/thema-expositie-koninklijke-marine/"
	institutional_portrait_refs["Edward Fegen"] = "https://vcgca.org/our-people/profile/1651/Edward-Stephen-Fogarty-FEGEN"
	institutional_portrait_refs["William James"] = "https://www.rmg.co.uk/collections/objects/rmgc-object-266577"
	institutional_portrait_refs["Gui Yongqing"] = "https://navy.mnd.gov.tw/AboutUs/About_Info.aspx?CID=30267&ID=30015"
	institutional_portrait_refs["Epameinondas Kavvadias"] = "https://hellenicnavy.gr/diatelesantes-archigoi-gen/yponayarchos-epameinondas-kavvadias-pn/"
	institutional_portrait_refs["Lin Zun"] = "https://www.xinhuanet.com/politics/2015-08/27/c_1116397432.htm"
	institutional_portrait_refs["Vasily Platonov"] = "https://sevcbs.ru/main/wp-content/uploads/2014/12/Komanduyushhie-6-e-izd.pdf#page=16"
	institutional_portrait_refs["Vladimir Alafuzov"] = "https://history.milportal.ru/sovetskij-flotovodec-v-a-alafuzov/"
	institutional_portrait_refs["Stepan Kucherov"] = "https://www.sounb.ru/calendar/calendar.php?ELEMENT_ID=485"
	institutional_portrait_refs["Yuri Panteleyev"] = "https://ke-culture.gov-murman.ru/slovnik/?ELEMENT_ID=98670"
	institutional_portrait_refs["Nikolai Vinogradov"] = "https://russiainphoto.ru/photos/180613/"
	institutional_portrait_refs["Georgy Kholostyakov"] = "https://rusmuseumvrm.ru/online_resources/art_gallery/vov/index.php?p=0&page=1&ps=60&show=name&t=828"
	institutional_portrait_refs["Grigory Shchedrin"] = "https://msun.ru/ru/news/id-3804"
	institutional_portrait_refs["Magomet Gadzhiyev"] = "https://www.prlib.ru/history/619825"
	institutional_portrait_refs["Hans Langsdorff"] = "https://www.awm.gov.au/collection/C39416"
	institutional_portrait_refs["Hans-Georg von Friedeburg"] = "https://www.loc.gov/pictures/item/90709884/"
	institutional_portrait_refs["Bernhard Rogge"] = "https://www.usni.org/people/bernhard-rogge"
	institutional_portrait_refs["Ian McGeoch"] = "https://www.npg.org.uk/collections/search/portrait/mw237622/Sir-Ian-Lachlan-Mackay-McGeoch"
	institutional_portrait_refs["Roman Stankiewicz"] = "https://foto.karta.org.pl/nasze-zbiory/kolekcje/ok_0915_instytut_polski_i_muzeum_sikorskiego,57868,zdjecie.html"
	institutional_portrait_refs["André Marquis"] = "https://www.servicehistorique.sga.defense.gouv.fr/ark/1029993"
	institutional_portrait_refs["Francisco Moreno Fernández"] = "https://www.boe.es/buscar/doc.php?id=BOE-A-1941-9626&lang=es"
	institutional_portrait_refs["Charles Lamb"] = "https://www.weidenfeldandnicolson.co.uk/titles/charles-lamb/war-in-a-stringbag/9780304358410/"
	institutional_portrait_refs["Henryk Kłoczkowski"] = "https://muzeummw.pl/wp-content/uploads/2022/02/5_1974.pdf#page=44"
	institutional_portrait_refs["Jerzy Umecki"] = "https://www.foto.karta.org.pl/nasze-zbiory/kolekcje/ok_0915_instytut_polski_i_muzeum_sikorskiego,57874,zdjecie.html"
	institutional_portrait_refs["Pierre Gilly"] = "https://www.awm.gov.au/collection/C1137765"
	institutional_portrait_refs["Zenji Abe"] = "https://texashistory.unt.edu/ark:/67531/metapth1687877/"
	institutional_portrait_refs["Toshio Abe"] = "https://cnrj.cnic.navy.mil/News/Article/3076080/the-yokosuka-built-aircraft-carrier-shinano/"
	institutional_portrait_refs["Sangad Chaloryu"] = "https://www.soc.go.th/?page_id=5925"
	institutional_portrait_refs["James Dalgleish"] = "https://ditsong.org.za/en/images-of-south-african-naval-operations-during-the-second-world-war-1939-1945/"
	institutional_portrait_refs["Enea Navarrini"] = "https://www.quirinale.it/onorificenze/insigniti/3205"
	institutional_portrait_refs["Romeo Oliva"] = "https://musei.difesa.it/allegati/Uomini%20della%20Marina%201861-1946/files/basic-html/page386.html"
	institutional_portrait_refs["Athos Fraternale"] = "https://musei.difesa.it/allegati/Uomini%20della%20Marina%201861-1946/files/basic-html/page239.html"
	institutional_portrait_refs["Enzo Grossi"] = "https://coll.patrimonio.archivioluce.com/luce-web/detail/IL0010032177/13/il-comandante-enzo-grossi-e-alcuni-sommergibilisti-ascoltano-l-ufficiale-appena-salito-bordo-1.html?startPage=40"
	institutional_portrait_refs["Dimitrios Ikonomou"] = "https://hellenicnavy.gr/diatelesantes-archigoi-gen/antinayarchos-dimitrios-oikonomoy-pn/"
	institutional_portrait_refs["H. M. L. F. E. van Oostrom Soede"] = "https://www.nationaalarchief.nl/onderzoeken/archief/2.13.257/invnr/@1~1728~2390"
	institutional_portrait_refs["Vladimir Konovalov"] = "https://1418museum.ru/heroes/69987114/"
	institutional_portrait_refs["Ivan Travkin"] = "https://www.prlib.ru/item/457694"
	institutional_portrait_refs["Luigi Longanesi Cattani"] = "https://www.cultura.trentino.it/Fotografia-Storica/BETASOM.-LONGANESI-CATTANI-E-PARONA"
	institutional_portrait_refs["Livio Piomarta"] = "https://www.marina.difesa.it/cosa-facciamo/storia/la-nostra-storia/medaglie/Pagine/PiomartaLivio.aspx"
	institutional_portrait_refs["Valentin Starikov"] = "https://1418museum.ru/heroes/58970092/"
	institutional_portrait_refs["Admiral Hubert Schmundt"] = "https://www.deutsche-biographie.de/sfz114265.html?language=en"
	institutional_portrait_refs["Reinhard Hardegen"] = "https://personen.niedersaechsische-bibliographie.de/person/1043090053/?beruf_1=Kommandant&search_type=extended"
	institutional_portrait_refs["Yaroslav Iosseliani"] = "https://search.rsl.ru/ru/record/01005803919"
	institutional_portrait_refs["Luang Sinthusongkhramchai"] = "https://ci.nii.ac.jp/ncid/BB14062696"
	institutional_portrait_refs["Luang Phrom Viraphan"] = "https://www.finearts.go.th/storage/contents/2020/08/file/gvWYbBigJlGV7BLuOvFMox9F6vxn6qQI5iYBw4WQ.pdf#page=81"
	institutional_portrait_refs["Pieter de Jong"] = "https://magazines.defensie.nl/defensiekrant/2015/07/portret-piet-de-jong"
	institutional_portrait_refs["Ivan Eliseev"] = "https://rodina-history.ru/2024/09/28/zhizn-i-smert-vice-admirala-eliseeva.html"
	institutional_portrait_refs["Hans-Heinrich Wurmbach"] = "https://tidsskrift.dk/magasin/article/download/66650/96067/145502#page=10"
	institutional_portrait_refs["Kurt Fricke"] = "https://audiovis.nac.gov.pl/obraz/1605/"
	institutional_portrait_refs["Heinrich Lehmann-Willenbrock"] = "https://www.bild.bundesarchiv.de/dba/en/search/?query=Bild+101II-MW-3483-05"
	institutional_portrait_refs["Werner Hartmann"] = "https://www.bridgemanimages.com/en/noartistknown/sea-captain-werner-hartmann-b-w-photo/black-and-white-photograph/asset/2997256"
	institutional_portrait_refs["Jürgen Oesten"] = "https://www.historisches-marinearchiv.de/projekte/u_boot_kommandanten/ausgabe.php?lang=1&where_value=942"
	institutional_portrait_refs["Adalbert Schnee"] = "https://www.historisches-marinearchiv.de/projekte/crewlisten/ww2/ausgabe.php?lang_cl=1&where_value=51562"
	institutional_portrait_refs["Victor Oehrn"] = "https://www.historisches-marinearchiv.de/projekte/u_boot_kommandanten/ausgabe.php?lang=2&where_value=940"
	institutional_portrait_refs["Klaus Scholtz"] = "https://www.historisches-marinearchiv.de/projekte/u_boot_kommandanten/ausgabe.php?lang=1&where_value=1166"
	institutional_portrait_refs["Günther Gumprich"] = "https://www.historisches-marinearchiv.de/projekte/crewlisten/ww2/ausgabe.php?lang_cl=1&where_value=18335"
	institutional_portrait_refs["Aleksandr Orel"] = "https://www.pravo.mgimo.ru/?q=node%2F6020"
	institutional_portrait_refs["Fang Ying"] = "https://gpost.lib.nccu.edu.tw/view_orgpos.php?orgpos1=%E6%B5%B7%E8%BB%8D%E6%A5%9A%E6%9C%89%E8%BB%8D%E8%89%A6%3B%3B%E8%89%A6%E9%95%B7"
	institutional_portrait_refs["Pieter Andréa Mulock van der Vlies Bik"] = "https://www.openarchieven.nl/nha:6ABC1CEF-58C8-7FEA-E053-CA00A8C0CBDA/en"
	institutional_portrait_refs["Ernst Krüder"] = "https://www.erinnerungen-im-netz.de/erinnerungen/erin-artikel/heinrich-kraft-matrose-auf-dem-hilfskreuzer-pinguin/"
	institutional_portrait_refs["Heinrich Liebe"] = "https://uboat.net/men/liebe.htm"
	institutional_portrait_refs["Wilhelm Meisel"] = "https://www.krigsbilder.net/coppermine/displayimage.php?pid=43602"
	institutional_portrait_refs["Jisaku Okada"] = "https://www.jacar.archives.go.jp/das/meta/C12070374800"
	institutional_portrait_refs["Noboru Owada"] = "https://www.mod.go.jp/msdf/museum/document/kaigunsenshi/02-06.pdf#page=98"
	institutional_portrait_refs["Hans-Günther Lange"] = "https://uboat.net/men/commanders/695.html"
	institutional_portrait_refs["John Hilliard"] = "https://medals.navymuseum.co.nz/profile/hilliard-john-george-nicholson/"
	institutional_portrait_refs["Rudolf Stange"] = "https://www.lexikon-der-wehrmacht.de/Gliederungen/Marinegruppenkommandos/AdmiralNiederlande-R.htm"
	for name_key: String in documented_people:
		var entry: Dictionary = documented_people[name_key]
		var civil_dress: bool = bool(entry["civilian"])
		var named_file: String = art.documented_portrait_path(name_key,civil_dress)
		var named_file_hash: String = FileAccess.get_sha256(named_file)
		if name_key == "호레이쇼 레이":
			check(not named_file_hash.is_empty() and entry == documented_people.get("Horatio Nelson Lay",{}) and named_file == art.documented_portrait_path("Horatio Nelson Lay",false),"Lay bilingual alias uses exactly the original of the same person")
			check(art.documented_portrait_path(name_key,true).is_empty(),"Lay alias preserves naval dress")
			continue
		if name_key == "클레멘트 애틀리":
			var original: Dictionary = documented_people.get("클레먼트 애틀리",{})
			check(not named_file_hash.is_empty() and entry == original and named_file == art.documented_portrait_path("클레먼트 애틀리",true),"Attlee spelling alias uses exactly the original of the same person")
			check(art.documented_portrait_path(name_key,false).is_empty(),"Attlee alias preserves civilian dress")
			continue
		check(not named_file.is_empty() and not named_people_hashes.has(named_file_hash) and (entry["reference"].begins_with("https://commons.wikimedia.org/wiki/File:") or (name_key == "Gordey Levchenko" and entry["reference"] == "https://esu.com.ua/article-53947") or (name_key == "Emile Dechaineux" and entry["reference"] == "https://www.awm.gov.au/collection/C284666") or (institutional_portrait_refs.has(name_key) and entry["reference"] == institutional_portrait_refs[name_key])),"individual portrait pixels and reference "+name_key)
		check(art.documented_portrait_path(name_key,not civil_dress).is_empty(),"wrong dress never uses historical portrayal "+name_key)
		named_people_hashes.append(named_file_hash)
	for adviser: String in ["Alexander H. Van Keuren","Daniel W. Bell","James Fife Jr.","John Wilkes"]:
		check(art.portrait(adviser,adviser=="Daniel W. Bell",0,"","us",false).get_size()==Vector2(500,625),"new council adviser portrait "+adviser)
	for person: String in ["Georges Cabanier","Georges Thierry d’Argenlieu","Jean L’Herminier"]:
		check(art.portrait(person,false,0,"","fr",false).get_size()==Vector2(500,625) and not preload("res://data/historical_portraits.json").data.has(person),"new French portrait uses standard artwork without an embedded archive photo "+person)
	check(art.portrait("Marcel Gensoul",false,0,"","uk",false).get_size()==Vector2(500,625),"standard new portrait Marcel Gensoul")
	check(art.portrait("Eugene Esmonde",false,0,"","uk",false).get_size()==Vector2(500,625),"standard new portrait Eugene Esmonde")
	check(art.portrait("Robert Sherbrooke",false,0,"","uk",false).get_size()==Vector2(500,625),"standard new portrait Robert Sherbrooke")
	check(art.portrait("Frederick Getting",false,0,"","au",false).get_size() == Vector2(500,625),"Getting standard portrait plate")
	for person: String in ["Victor Brodeur","Harold Grant","Philippe Auboyneau","Rollo Mainguy"]:
		check(art.portrait(person,false,0,"","ca",false).get_size()==Vector2(500,625),"standard Canadian period portrait "+person)
	check(preload("res://data/historical_portraits.json").data["Harold Grant"]["file"]=="Capt. H.T.W. Grant.jpg" and not detail_records.has("nzKiwi"),"1944 Grant detail record and no Kiwi detail reuse")
	var representative_names := {}
	var leader_data: Dictionary = preload("res://data/web_entity_archive.json").data["leaders"]
	for nation in leader_data:
		for row in leader_data[nation]:
			var official: String = row[1]
			representative_names[official] = true
			var official_key: String = representative.portrait_key(official)
			var official_civilian: bool = representative.civilian(official)
			check(not art.documented_portrait_path(official_key,official_civilian).is_empty(),
				"individual representative artwork "+official)
	var individual_staff := ["Thomas C. Hart","James Somerville","Hector Waller","François Darlan","Henry Harwood","Richard O’Kane","Dudley Morton"]
	var staff_textures := {}
	for member: String in individual_staff:
		var doc: String = art.documented_portrait_path(member,false)
		var idle: Image = art.portrait(member,false,0).get_image()
		var promoted: Image = art.portrait(member,false,3).get_image()
		var art_sha: String = FileAccess.get_sha256(doc) if not doc.is_empty() else ""
		check(not art_sha.is_empty() and not staff_textures.has(art_sha) and idle.get_width() >= 420 and idle.get_data() != promoted.get_data(), "sourced staff art and insignia "+member)
		staff_textures[art_sha] = true
	var nimitz_source := Image.new()
	var nimitz_path: String = art.documented_portrait_path("Chester Nimitz",false)
	check(not nimitz_path.is_empty() and nimitz_source.load_webp_from_buffer(FileAccess.get_file_as_bytes(nimitz_path)) == OK and art.portrait("Chester Nimitz",false,0).get_size() == Vector2(nimitz_source.get_size()),"Nimitz single portrait is not cropped a second time")
	check(representative_names.size() == 53,"53 national representative identities")
	check(art.portrait("히로히토",false,0,"royal","jp",false).get_image().get_data() ==
		art.portrait("히로히토",false,3,"royal","jp",false).get_image().get_data(),
		"state portrait never receives an invented naval rank")
	var commissioned: Image = art.portrait("William Halsey",false,0,"","us").get_image()
	var promoted: Image = art.portrait("William Halsey",false,3,"","us").get_image()
	var face := Rect2i(0,0,commissioned.get_width(),commissioned.get_height()-40)
	check(commissioned.get_region(face).get_data() == promoted.get_region(face).get_data() and commissioned.get_data() != promoted.get_data(),"documented officer keeps face after promotion")
	check(art.portrait("프랭클린 D. 루스벨트",true,0,"","us").get_image().get_data() == art.portrait("프랭클린 D. 루스벨트",true,3,"","us").get_image().get_data(),"documented civilian does not gain a rank badge")
	var rank_zero: Image = art.portrait("test officer",false,0,"","jp").get_image()
	var rank_high: Image = art.portrait("test officer",false,3,"","jp").get_image()
	check(rank_zero.get_region(Rect2i(0,0,rank_zero.get_width(),rank_zero.get_height()-40)).get_data() == rank_high.get_region(Rect2i(0,0,rank_high.get_width(),rank_high.get_height()-40)).get_data() and rank_zero.get_data() != rank_high.get_data(),"promotion keeps face and changes only rank overlay")
	check(art.portrait("test civilian",true,0,"","jp").get_image().get_data() == art.portrait("test civilian",true,3,"","jp").get_image().get_data(),"civilian never receives a navy rank badge")
	# Trade reserve, paused contract, timed armistice and chronicle compatibility.
	var econ_game = Campaign.new()
	econ_game.start("jp",0,Regional.participants("jp",4,nations))
	var peer: String = "us"
	var own_home: int = int(econ_game.goal["home"])
	var peer_home: int = int(econ_game.WORLD.data["homes"][peer])
	econ_game.diplomacy.change("jp",peer,"peace")
	check(econ_game.trade.add_route("jp",peer,"oil",20,"buy",own_home,peer_home,econ_game.ports,econ_game.diplomacy),"reserve route")
	econ_game.economy.gold = 100
	econ_game.economy.resources["oil"] = 80
	econ_game.trade.cash_reserve = 80
	econ_game.trade.settle("jp",econ_game.ports,econ_game.economy,econ_game.diplomacy)
	check(econ_game.economy.gold == 80 and econ_game.economy.resources["oil"] == 85,"cash reserve limits imports")
	check(econ_game.trade.toggle_route(0),"pause contract")
	econ_game.economy.gold = 400
	econ_game.trade.settle("jp",econ_game.ports,econ_game.economy,econ_game.diplomacy)
	check(econ_game.trade.last[0]["status"] == "paused" and econ_game.economy.gold == 400,"paused contract no transaction")
	check(econ_game.trade.toggle_route(0),"resume contract")
	econ_game.trade.settle("jp",econ_game.ports,econ_game.economy,econ_game.diplomacy)
	check(econ_game.economy.resources["oil"] == 100,"import cap")
	check(econ_game.trade.add_route("jp",peer,"oil",100,"sell",own_home,peer_home,econ_game.ports,econ_game.diplomacy),"sale route")
	econ_game.trade.toggle_route(0)
	econ_game.trade.policy = "stockpile"
	econ_game.trade.settle("jp",econ_game.ports,econ_game.economy,econ_game.diplomacy)
	check(econ_game.trade.last[1]["status"] == "reserve" and econ_game.economy.resources["oil"] == 100,"export floor")
	econ_game.ports[own_home]["damage"] = 50
	check(econ_game.government.invest(econ_game,own_home,"repair") and econ_game.ports[own_home]["damage"] == 25,"port facility repair")
	check(not econ_game.government.invest(econ_game,own_home,"repair"),"port repair turn limit")
	econ_game.diplomacy.change("jp",peer,"war")
	check(econ_game.government.negotiate(econ_game,peer,"truce") and econ_game.government.armistices[peer] == 7,"six-turn armistice")
	check(not econ_game.government.negotiate(econ_game,peer,"extend"),"no early armistice renewal")
	check(econ_game.advance() and econ_game.chronicle.size() == 1 and econ_game.chronicle[0]["turn"] == 2,"monthly chronicle")
	var econ_restored = Campaign.new()
	check(saver.restore(econ_restored,JSON.parse_string(JSON.stringify(saver.snapshot(econ_game)))) and econ_restored.trade.policy == "stockpile" and econ_restored.trade.cash_reserve == 80 and econ_restored.trade.routes[0]["paused"] and econ_restored.chronicle.size() == 1 and int(econ_restored.government.armistices[peer]) == 7,"economic and truce persistence")
	econ_restored.turn = 4
	econ_restored.economy.gold = 200
	check(econ_restored.government.negotiate(econ_restored,peer,"extend") and econ_restored.government.armistices[peer] == 10,"renewal within three turns")
	econ_restored.turn = 10
	econ_restored.government.expire_armistices(econ_restored)
	check(econ_restored.diplomacy.relation("jp",peer) == "war" and not econ_restored.government.armistices.has(peer),"timed truce expires")
	var invalid_policy: Dictionary = saver.snapshot(econ_game)
	invalid_policy["trade"]["policy"] = "unknown"
	check(not saver.restore(Campaign.new(),invalid_policy),"invalid trade policy rejected")
	# Staff appointments: role effects, nationality, one change per turn, and save.
	var staff_game = Campaign.new()
	staff_game.start("us",0,Regional.participants("us",4,nations))
	staff_game.economy.gold = 500
	check(staff_game.government.assign(staff_game,"Chester Nimitz","logistics"),"appoint own admiral")
	check(staff_game.government.bonus(staff_game,"logistics") > 0,"logistics bonus")
	check(not staff_game.government.assign(staff_game,"Chester Nimitz","operations"),"appointment once per turn")
	check(staff_game.government.promote(staff_game,"Chester Nimitz"),"promotion")
	staff_game.turn += 1
	check(not staff_game.government.assign(staff_game,"Isoroku Yamamoto","operations"),"foreign staff excluded")
	check(staff_game.government.assign(staff_game,"Chester Nimitz","operations") and not staff_game.government.appointments.has("logistics"),"staff cannot hold two roles")
	var staff_saved: Dictionary = saver.snapshot(staff_game)
	var staff_restored = Campaign.new()
	check(saver.restore(staff_restored,JSON.parse_string(JSON.stringify(staff_saved))) and staff_restored.government.bonus(staff_restored,"operations") == staff_game.government.bonus(staff_game,"operations"),"staff restore")
	staff_saved["government"]["appointments"]["logistics"] = "Chester Nimitz"
	check(not saver.restore(Campaign.new(),staff_saved),"duplicate staff rejected")
	check(staff_game.government.person_entry("Isoroku Yamamoto","jp",1945).is_empty(),"historical staff availability")
	# AI maintenance uses only the AI budget, not the player economy.
	var ai_game = Campaign.new()
	ai_game.start("jp",0,Regional.participants("jp",4,nations))
	var ai_fleet: Dictionary = {}
	for f in ai_game.naval.fleets:
		if f["side"] != "jp":
			ai_fleet = f
			break
	var ai_key: String = ai_fleet["ships"][0]
	var ai_ship: Dictionary = ai_game.naval.ships[ai_key]
	ai_ship["hp"] = int(ai_ship["max_hp"])/2
	var hp: int = ai_ship["hp"]
	var player_gold: int = ai_game.economy.gold
	ai_game.ai.advance(ai_game)
	check(ai_ship["hp"] > hp and ai_game.economy.gold == player_gold,"AI repairs using own economy")
	ai_game.turn += 1
	for k in ai_fleet["ships"]:
		ai_game.naval.ships[k]["fatigue"] = 80
	ai_game.ai.advance(ai_game)
	check(ai_ship["fatigue"] < 80,"AI crew rest")
	# Multi-hop strategic planning and recovery without exposing player funds.
	var routes_game = Campaign.new()
	routes_game.start("jp",0,nations,"world")
	routes_game.ai.adjacency = {0:[1],1:[0,2],2:[1,3],3:[2]}
	for i in range(3):
		routes_game.ports[i]["owner"] = "jp"
	routes_game.ports[3]["owner"] = "neutral"
	check(routes_game.ai.route_step(0,"jp",routes_game,false) == 1,"AI traverses quiet ports toward a frontier")
	routes_game.ports[0]["owner"] = "us"
	check(routes_game.ai.route_step(0,"jp",routes_game,true) == 1,"AI withdraws toward friendly port")
	var own_fleet: Dictionary = {}
	for f in routes_game.naval.fleets:
		if f["side"] == "jp":
			own_fleet = f
			break
	for k in own_fleet["ships"]:
		routes_game.naval.ships[k]["hp"] = 0
	check(not routes_game.naval.move(own_fleet["id"],1,"jp",1,routes_game.ports,routes_game.diplomacy,routes_game.economy),"sunk fleet cannot move")
	var portraits: Dictionary = preload("res://data/historical_portraits.json").data
	var archive: Dictionary = preload("res://data/web_entity_archive.json").data
	for detail_entity: String in ["Harold Farncomb","Inigo Campioni","Leonard Murray","Percy Nelles","Oskar Kummetz","John Thach","Thomas C. Hart","Dudley Morton"]:
		check(not str(portraits.get(detail_entity,{}).get("file","")).is_empty() and not art.documented_portrait_path(detail_entity,false).is_empty(),"verified archive photo and separate painted portrait "+detail_entity)
	for detail_entity: String in ["무르만스크","블라디보스토크","웰링턴","사이공"]:
		check(not str(archive["ports"].get(detail_entity,{}).get("file","")).is_empty() and gallery.has(detail_entity),"verified archive photo and separate geographic art "+detail_entity)
	check(str(portraits["Oskar Kummetz"]["license_url"]) == "https://creativecommons.org/licenses/by-sa/3.0/de/" and str(archive["ports"]["웰링턴"]["license_url"]) == "https://creativecommons.org/licenses/by/2.0/","attribution license links remain explicit")
	check(portraits.size() >= 162 and portraits.has("Chester Nimitz") and portraits.has("Tamon Yamaguchi") and portraits["Henry Morgenthau Jr."]["file"]=="Henry Morgenthau, Jr. (1932).jpg" and portraits["Kingsley Wood"]["file"]=="Kingsley Wood cropped.jpg","expanded archive portrait catalog")
	check(archive["ships"].size() >= 178 and archive["ships"]["fiIku-Turso"]["file"] == "Iku-Turso.jpg" and archive["ships"].has("jpShigure") and archive["ships"].has("usEnterprise") and archive["ships"]["seGustaf V"]["file"]=="H M S Gustaf V.jpg" and archive["ships"]["seGustaf V"]["license"]=="CC0 1.0","expanded exact hull photo catalog")
	check(archive["ports"].size() == 86 and archive["ports"].has("몰타") and not archive["ports"].has("비제르테") and archive["ports"].has("웨이크섬") and archive["ports"].has("진주만"),"expanded exact harbor photo catalog")
	check(archive["ports"]["폰타델가다"]["file"] != archive["ports"]["푼샬"]["file"] and archive["ports"]["폰타델가다"]["credit"].contains("1949"),"Ponta Delgada detail is its own archive and labelled by date")
	var cadiz_basic := {"name":"카디스","kind":"상업항","port":3,"commerce":3,"industry":3,"damage":0}
	var cadiz_expanded := cadiz_basic.duplicate()
	cadiz_expanded["port"] = 4
	check(art.harbor_scene(cadiz_basic) == "cadiz-1930-archive" and art.harbor_scene(cadiz_expanded) == "cadiz-1930-archive-expanded","Cádiz keeps same-place development pair for the new archive-based treatment")
	check(FileAccess.file_exists("res://assets/harbor-gallery/cadiz.portart") and FileAccess.file_exists("res://assets/harbor-gallery/cadiz-expanded.portart"),"old Cádiz plates preserved")
	check(archive["ports"].has("퀘벡") and str(archive["ports"]["덴헬더"]["file"]).contains("RAA003012925") and archive["ports"]["퀘벡"]["file"] != archive["ports"]["덴헬더"]["file"],"Den Helder and Quebec use their own independent archive photos")
	check(archive["ships"]["nzAchilles"]["file"] == "HMS Achilles (70).jpg","new Achilles illustration preserves its distinct existing detail photograph")
	check(portraits.has("Charles McMorris") and portraits.has("Daniel Callaghan") and portraits.has("Robert Ghormley"),"new licensed portraits have matching archive details")
	check(archive["ports"]["예테보리"]["file"].begins_with("Göteborgs hamn") and str(gallery["스톡홀름"][0]).begins_with("stockholm-free-port") and not archive["ports"].has("룰레오"),"Gothenburg’s exact yard photo stays separate from Stockholm and Luleå")
	check(archive["ports"].has("마카오") and not archive["ports"].has("난퉁"),"Macau detail photo present and the reworked Nantong has no mismatched photo")
	check(archive["ships"]["fiVesikko"]["license_url"] == "https://creativecommons.org/licenses/by/4.0/" and portraits["Väinö Valve"]["license_url"] == "https://creativecommons.org/licenses/by/4.0/","Finnish archive image attribution and license links")
	check(archive["ports"].has("살바도르") and archive["ports"].has("리우데자네이루") and str(archive["ports"]["산투스"]["file"]).contains("LCCN2016820922") and not archive["ports"].has("벨렝"),"Santos, Salvador and Rio keep their own records; Belém has no reused photo")
	check(archive["ships"].has("frLe Fantasque") and archive["ships"].has("ptDão") and archive["ships"].has("ptVouga"),"exact hull archive identities bound to newly sourced paintings")
	check(archive["ports"]["오슬로"]["license_url"] == "https://creativecommons.org/licenses/by-sa/4.0/" and archive["ports"]["트론헤임"]["license_url"] == "https://creativecommons.org/licenses/by/2.0/","new harbor records retain applicable open licensing")
	check(archive["ships"]["plGarland"]["license"] == "PD-UKGov" and portraits["Malcolm Wanklyn"]["license"] == "PD-UKGov","photographs in British government collections retain archive credit")
	check(archive["ports"]["포트엘리자베스"]["license_url"] == "https://creativecommons.org/publicdomain/zero/1.0/" and archive["ports"]["시드니"]["file"] == "Aerial view of Garden Island (4931126816).jpg","Rijksmuseum photo has CC0 attribution and Sydney keeps its earlier record")
	check(archive["ships"]["caSnowberry"]["license"] == "PD-UKGov" and portraits["William D. Leahy"]["license"] == "PD-USGov-Military-Navy","new detail photos match their archives")
	check(archive["ports"]["도버"]["file"] == "Admiralty Pier, Dover, England-LCCN2002696720.jpg" and not archive["ports"].has("로사이스"),"Dover keeps its historic photo while Rosyth remains illustration-only")
	check(archive["ships"]["plPiorun"]["file"] == "ORP Piorun2.jpg" and not portraits.has("Harry DeWolf"),"existing historic hull record stays unchanged; unlicensed portrait stays reference only")
	check(archive["ports"]["브레머하펜"]["license_url"].begins_with("https://creativecommons.org/licenses/by-sa/3.0/de/"),"Bremerhaven archive retains exact ShareAlike attribution")
	check(archive["ports"]["콘스탄차"]["file"].begins_with("Constanţa") and not archive["ports"].has("망갈리아"),"Constanța archival photo not assigned to Mangalia reuse")
	check(gallery.has("진해") and not archive["ports"].has("진해"),"postwar Jinhae geography is used only for original game art")
	check(archive["ports"]["옌타이"]["file"].begins_with("Chefoo,") and not archive["ports"].has("난퉁"),"Yantai keeps its own historical record, never assigned to Nantong")
	check(archive["ports"].has("테살로니키") and not archive["ports"].has("살라미스"),"Thessaloniki archive stays distinct from fictional Salamis art")
	check(archive["ships"]["nlO 21"]["license_url"] == "https://creativecommons.org/licenses/by-sa/4.0/" and portraits["Anton Bussemaker"]["license_url"] == "https://creativecommons.org/licenses/by-sa/4.0/","Dutch archive records retain share-alike license links")
	check(archive["ports"].has("그디니아") and archive["ports"].has("타란토") and not archive["ports"].has("카디스"),"historical photos attach only to verified port records, not Cádiz engraving")
	for named_port: String in ["라바울","타라와","트루크","누메아","포트모르즈비","에스피리투산토","스캐퍼플로","포츠머스"]:
		check(archive["ports"].has(named_port) and str(archive["ports"][named_port]["license"]).begins_with("PD-"),"documented port photo source "+named_port)
	check(archive["ports"]["시드니"]["license_url"] == "https://creativecommons.org/licenses/by/2.0/","Sydney archival credit and CC BY license link")
	for person in portraits:
		check(not str(portraits[person]["file"]).is_empty() and not str(portraits[person]["license"]).is_empty(),"portrait provenance "+person)
	var oil_port: Dictionary = {"name":"Test","kind":"유전","port":2,"industry":2,"commerce":2,"damage":0}
	var yard_port: Dictionary = oil_port.duplicate(true)
	yard_port["kind"] = "조선소"
	check(art.harbor(oil_port).get_image().get_data() != art.harbor(yard_port).get_image().get_data(),"different harbor types have different art")
	var damaged_port: Dictionary = yard_port.duplicate(true)
	damaged_port["damage"] = 70
	check(art.harbor(yard_port).get_image().get_data() != art.harbor(damaged_port).get_image().get_data(),"damage changes harbor art")
	check(art.tactical_icon(crew_game.naval.ROSTER.data["ships"][crew_key]).get_width()==30,"overhead combat icon")
	# Long campaigns with no artificial player intervention: 24 monthly turns.
	for nation in ["jp","us","uk","de","nl"]:
		var long_game = Campaign.new()
		long_game.start(nation,0,nations,"world")
		for month in range(24):
			check(long_game.advance(),"long advance %s %d" % [nation,month])
			check(long_game.chronicle.size() <= 12,"bounded chronicle %s %d" % [nation,month])
			check(long_game.economy.resources.values().all(func(v): return v >= 0),"nonnegative resources")
			for f in long_game.naval.fleets:
				if f["supply"] < 0 or f["supply"] > 100:
					check(false,"fleet supply invalid")
			if month in [11,23]:
				var continued = Campaign.new()
				check(saver.restore(continued,JSON.parse_string(JSON.stringify(saver.snapshot(long_game)))) and continued.turn == long_game.turn,"long save and restore "+nation)
				if continued.turn == long_game.turn:
					long_game = continued
		check(long_game.turn >= 25,"24 turns completed "+nation)
		game.turn = 5
	check(game.current_date() == [1940,1],"September calendar rollover")
	var legacy = Campaign.new()
	check(legacy.start("jp",0,["jp","cn"],"national",true),"prepare original January campaign")
	legacy.turn = 13
	var legacy_save: Dictionary = saver.snapshot(legacy)
	legacy_save.erase("start_month")
	var restored_old = Campaign.new()
	check(saver.restore(restored_old,legacy_save) and restored_old.current_date() == [1940,1],"old saves retain original calendar")
	for opening in [["fi",0,1,3],["uk",1,3,8],["us",5,3,9]]:
		var opening_game = Campaign.new()
		var side: String = opening[0]
		var peers: Array = ["us","jp","de","uk","fi"]
		check(opening_game.start(side,opening[1],peers),"initial-power scenario starts "+side)
		var own_groups: Array = opening_game.naval.fleets.filter(func(f): return f["side"] == side)
		var assigned: Array = []
		var owned_ports: Array = []
		for f: Dictionary in own_groups:
			assigned.append_array(f["ships"])
			owned_ports.append(f["port"])
			check(opening_game.ports[int(f["port"])]["owner"] == side,"opening formation starts in an owned port "+side)
		check(own_groups.size() == opening[2] and assigned.size() == opening[3],"country/date formation count and strength "+side)
		check(assigned.all(func(key): return assigned.count(key) == 1),"opening never duplicates a hull "+side)
		if own_groups.size() == 3:
			check(owned_ports.all(func(key): return owned_ports.count(key) == 1),"three opening groups have distinct ports "+side)
	var launched = Campaign.new()
	check(launched.start("us",2,["us","jp","de","uk"]),"December opening")
	check(launched.current_date() == [1941,12] and launched.diplomacy.relation("us","jp") == "war" and launched.diplomacy.relation("us","de") == "war","actual Pacific opening belligerents")
	check(not launched.naval.ships.has("deBismarck"),"Bismarck not deployed after its loss")
	var selected_ports: Dictionary = {}
	for port in launched.ports:
		selected_ports[port["name"]] = port["owner"]
	check(selected_ports["홍콩"] == "jp" and selected_ports["마닐라"] == "us" and selected_ports["싱가포르"] == "uk","December captured and held ports")
	check(launched.start("jp",5,["us","jp","de","uk"]),"October opening")
	for port in launched.ports:
		selected_ports[port["name"]] = port["owner"]
	check(launched.current_date() == [1944,10] and selected_ports["사이판"] == "us" and selected_ports["마닐라"] == "jp","October start territorial anchors")
	check(not launched.naval.ships.has("deScharnhorst"),"a ship lost before October does not spawn")
	var country_copy: Dictionary = preload("res://data/campaign_country_context.json").data
	check(country_copy.size() == nations.size() and nations.all(func(k): return country_copy.has(k) and country_copy[k].size() == 2 and str(country_copy[k][1]).length() > 35),"every playable country has a specific historical goal rationale")
	game.turn = 13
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
	var player := preload("res://scripts/ui/feedback_sound.gd").new()
	root.add_child(player)
	check(player.cues.is_empty() and not player.playing,"Audio does not start when the player enters the game")
	player.set_level(0)
	player.play_cue("command")
	check(player.cues.is_empty() and not player.playing,"Mute suppresses creating and playing cues")
	player.set_level(2)
	player.play_cue("cancel")
	check(player.cues.is_empty(),"Unsupported event never plays")
	player.play_cue("command")
	var command: AudioStreamWAV = player.stream
	player.play_cue("council")
	var council: AudioStreamWAV = player.stream
	check(command!=null and council!=null and command.data!=council.data and council.get_length()<0.4,"Two distinct short PCM feedback cues")
	player.set_level(0)
	check(not player.playing,"Muting stops an active cue")
	player.free()
	print("SEA_DOMINION_FUNCTIONAL_CHECKS ",checks," failures ",failures.size())
	quit(0 if failures.is_empty() else 1)


func _check_harbor_damage(port: Dictionary, expanded: Image, scene: String, name: String) -> void:
	var art = preload("res://scripts/ui/fleet_art.gd")
	var damaged: Image = art.harbor(port).get_image()
	check(art.harbor_scene(port) == scene and art.named_harbor_stage(port) == "피해 상태" and art.named_harbor_development(port) == "확장" and damaged.get_size() == expanded.get_size() and damaged.get_data() != expanded.get_data(), "damage preserves developed harbor composition "+name)
	port["damage"] = 17
	check(art.named_harbor_stage(port) == "확장" and art.harbor(port).get_image().get_data() == expanded.get_data(), "repair restores exact normal harbor artwork "+name)
