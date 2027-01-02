extends RefCounted
const Hull = preload("res://scripts/naval/hull_identity.gd")
const HistoricOpening = preload("res://scripts/core/historic_opening.gd")
const SCHEMA: int = 1
const PATH: String = "user://sea_dominion_campaign.json"
const WORLD = preload("res://data/world_registry.json")
const NationalStaff = preload("res://scripts/core/national_staff.gd")
const ROSTER = preload("res://data/naval_roster.json")
const GOALS = preload("res://data/national_goals.json")
# Campaign-slot migration only: replacement names are not historical aliases.
const RETIRED_PERSONNEL := {
	"Ilya Fisanovich": "Izrail Ilyich Fisanovich",
	"Viktor Drozd": "Valentin Petrovich Drozd",
	"Sergei Zakharov": "Semyon Egorovich Zakharov",
	"Kaarlo Kijanen": "Kalervo Kijanen",
	"Antti A. K. Salminen": "Arto Kivikuru",
	"Graham Fallowfield": "Sydney W. Hicks",
	"Gunnar Hagberg": "Stig H:son Ericson",
	"Hendrik van der Stad": "Henri Herman Laurens Pröpper",
}
var save_path: String = PATH

func snapshot(game) -> Dictionary:
	var ai_economies: Dictionary = {}
	for side in game.ai.economies:
		var e = game.ai.economies[side]
		ai_economies[side] = {"gold": e.gold, "resources": e.resources, "policy": e.policy}
		if e.oil_sector_rate>0:ai_economies[side]["oil_sector_rate"]=e.oil_sector_rate
	var saved: Dictionary = {"schema": SCHEMA, "chronicle": game.chronicle, "council_dispatches": game.council_dispatches, "council_deferred_move": game.council_deferred_move, "council_plan": game.council_plan, "major_council_order": game.major_council_order, "foreign_council_cases": game.foreign_council_cases, "economic_council_choices":game.economic_council_choices, "foreign_civil_cases": game.foreign_civil_cases, "neutral_harbor": {"pending":game.neutral_harbor.pending,"report":game.neutral_harbor.report,"mediation_pending":game.neutral_harbor.mediation_pending,"mediation_result":game.neutral_harbor.mediation_result,"follow":game.neutral_harbor.follow,"history":game.neutral_harbor.history}, "alternate_history": game.alternate_history, "government": game.government.snapshot(), "side": game.side, "year": game.year, "start_month": game.start_month, "turn": game.turn, "participants": game.participants, "ports": game.ports, "goal": game.goal, "targets": game.victory.targets, "baseline": game.victory.baseline, "outcome": game.outcome, "economy": {"gold": game.economy.gold, "resources": game.economy.resources, "policy": game.economy.policy, "last_income": game.economy.last_income, "last_upkeep": game.economy.last_upkeep,"infrastructure":game.economy.infrastructure_snapshot(),"civil_research":game.economy.research.snapshot()}, "relations": game.diplomacy.relations, "trade": {"routes": game.trade.routes, "policy": game.trade.policy, "cash_reserve": game.trade.cash_reserve, "foreign": game.trade.foreign, "treasury": game.trade.treasury, "last": game.trade.last,"oil_buyer_links":game.trade.oil_buyer_links}, "naval": {"ships": game.naval.ships, "fleets": game.naval.fleets, "construction": game.naval.construction, "next_id": game.naval.next_id}, "difficulty": game.ai.difficulty, "ai_economies": ai_economies, "combat_reports": game.combat.reports, "ai_actions": game.ai.last_actions}.duplicate(true)
	if game.strategic_balance_enabled:saved["strategic_balance_v1"]=true
	if not game.international_opening.is_empty():
		saved["international_opening"]=game.international_opening.duplicate(true)
	if not game.national_policy_plan.is_empty():
		saved["national_policy_plan"]=game.national_policy_plan.duplicate(true)
	if game.staff_council_enabled:
		saved["staff_council_enabled"]=true
		saved["ai_staff"]=game.ai.staff_snapshot()
	if not game.council_reputation.is_empty():
		saved["council_reputation"] = game.council_reputation.duplicate(true)
	if game.ai.opening_capture_pacing and game.ai.difficulty=="easy" and not game.alternate_history:
		saved["opening_capture_pacing"] = true
	if game.economy.oil_sector_rate>0:saved["economy"]["oil_sector_rate"]=game.economy.oil_sector_rate
	if game.economy.material_storage_balance:
		saved["economy"]["material_storage_balance"] = true
	if game.economy.port_overhead_balance:
		saved["economy"]["port_overhead_balance"] = true
	if game.economy.surplus_balance:
		saved["economy"]["surplus_balance"] = true
	if game.economy.parts_surplus_balance:
		saved["economy"]["parts_surplus_balance"] = true
	if game.economy.strategy_balance_v2:saved["economy"]["strategy_balance_v2"]=true
	if game.economy.policy_tradeoffs:
		saved["economy"]["policy_tradeoffs"] = true
	return saved

# All local write entry points (automatic, manual, archive, cloud undo)
# use the same persistence rule. Web sync is a request, not an acknowledgement.
func device_storage_available() -> bool:
	return not OS.has_feature("web") or OS.is_userfs_persistent()

func _flush_device_storage() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.force_fs_sync()

func save(game) -> bool:
	if game.side.is_empty() or game.battle_active:
		return false
	return _write_snapshot(save_path,snapshot(game),true)

# This slot is not rotated by ordinary saves.
func save_before_cloud_replace(game) -> bool:
	if game.battle_active:
		return false
	var data: Dictionary = read_snapshot() if game.side.is_empty() else snapshot(game)
	return data.is_empty() or _write_snapshot(save_path+".before-cloud",data,false)

# Prepare all displaced snapshots before changing either recovery or live slots.
# The ordinary rotating fallback remains available; historical versions are
# immutable content-addressed archives visible in the existing archive menu.
func replace_cloud_campaign(game,restored,update_undo:bool) -> bool:
	if game.battle_active or restored.battle_active or not device_storage_available():return false
	var target:=JSON.stringify(snapshot(restored))
	if not _valid_snapshot(JSON.parse_string(target)):return false
	var prior:=_current_snapshot_text() if game.side.is_empty() else JSON.stringify(snapshot(game))
	if not prior.is_empty() and not _valid_snapshot(JSON.parse_string(prior)):return false
	var active_tmp:=save_path+".tmp"
	var undo_path:=save_path+".before-cloud"
	var undo_tmp:=undo_path+".tmp"
	var rollback_tmp:=undo_path+".rollback.tmp"
	var had_undo:=FileAccess.file_exists(undo_path)
	var old_undo:=FileAccess.get_file_as_string(undo_path) if had_undo else ""
	var write_undo:=update_undo and not prior.is_empty() and prior!=old_undo
	# Repeating the exact already-live/committed payload is not a replacement.
	if prior==target and FileAccess.get_file_as_string(save_path)==target:return true
	if not _stage_exact(active_tmp,target):return false
	if write_undo and (not _stage_exact(undo_tmp,prior) or (had_undo and not _stage_exact(rollback_tmp,old_undo))):
		for path in [active_tmp,undo_tmp,rollback_tmp]:_discard_stage(path)
		return false
	# Reuse the same archive index as new campaigns. Exact prior bytes (even
	# fallback/undo snapshots) are retained; identical data uses one key.
	var displaced: Array[String]=[prior]
	# The canonical restored form may differ from legacy/source bytes. Keep it
	# once too so a later identical restore does not create a new archive.
	if not displaced.has(target):displaced.append(target)
	for path in [save_path,save_path+".bak",undo_path]:
		if FileAccess.file_exists(path):
			var text:=FileAccess.get_file_as_string(path)
			if _valid_snapshot(JSON.parse_string(text)) and not displaced.has(text):displaced.append(text)
	for text in displaced:
		if not _archive_text(text):
			for path in [active_tmp,undo_tmp,rollback_tmp]:_discard_stage(path)
			return false
	if write_undo and DirAccess.rename_absolute(ProjectSettings.globalize_path(undo_tmp),ProjectSettings.globalize_path(undo_path))!=OK:
		for path in [active_tmp,undo_tmp,rollback_tmp]:_discard_stage(path)
		return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(active_tmp),ProjectSettings.globalize_path(save_path))!=OK:
		if write_undo:
			if had_undo:
				# Old undo also remains in the verified archive if rename fails.
				DirAccess.rename_absolute(ProjectSettings.globalize_path(rollback_tmp),ProjectSettings.globalize_path(undo_path))
			else:
				_discard_stage(undo_path)
		for path in [active_tmp,undo_tmp,rollback_tmp]:_discard_stage(path)
		_flush_device_storage()
		return false
	_discard_stage(rollback_tmp)
	_flush_device_storage()
	return FileAccess.get_file_as_string(save_path)==target and (not write_undo or FileAccess.get_file_as_string(undo_path)==prior)

func snapshot_modified_at(before_cloud:bool=false) -> int:
	var paths: Array=[save_path+".before-cloud"] if before_cloud else [save_path,save_path+".bak"]
	for path in paths:
		if FileAccess.file_exists(path) and _valid_snapshot(JSON.parse_string(FileAccess.get_file_as_string(path))):
			return FileAccess.get_modified_time(path)
	return 0

func read_before_cloud() -> Dictionary:
	var path := save_path+".before-cloud"
	if not FileAccess.file_exists(path):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if _valid_snapshot(data) else {}

# Persist only a complete, independently readable JSON snapshot. Verify
# the exact staged bytes before touching any existing save or fallback.
func _write_stage_text(path: String,text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(text)
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	return ok

func _discard_stage(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _stage_exact(path: String,text: String) -> bool:
	if _write_stage_text(path,text) and FileAccess.get_file_as_string(path)==text:
		return true
	_discard_stage(path)
	return false

func _write_snapshot(path: String,data: Dictionary,rotate: bool) -> bool:
	if not device_storage_available():
		return false
	var text:=JSON.stringify(data)
	if not _valid_snapshot(JSON.parse_string(text)):
		return false
	var tmp:=path+".tmp"
	if not _stage_exact(tmp,text):
		return false
	var absolute: String = ProjectSettings.globalize_path(path)
	if rotate and FileAccess.file_exists(path):
		var previous:=FileAccess.get_file_as_string(path)
		if _valid_snapshot(JSON.parse_string(previous)):
			# Do not partially overwrite the fallback if backup staging fails.
			var backup_tmp:=path+".bak.tmp"
			if not _stage_exact(backup_tmp,previous):
				_discard_stage(tmp)
				return false
			if DirAccess.rename_absolute(ProjectSettings.globalize_path(backup_tmp),absolute+".bak")!=OK:
				_discard_stage(backup_tmp)
				_discard_stage(tmp)
				return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), absolute)!=OK:
		_discard_stage(tmp)
		return false
	if FileAccess.get_file_as_string(path)!=text:
		return false
	_flush_device_storage()
	return true

# New-campaign archives are separate from the rotating emergency .bak and
# cloud undo. The original JSON bytes remain unchanged and every distinct
# snapshot receives its own content-addressed slot.
func _current_snapshot_text() -> String:
	for path in [save_path,save_path+".bak"]:
		if FileAccess.file_exists(path):
			var text:=FileAccess.get_file_as_string(path)
			if _valid_snapshot(JSON.parse_string(text)):
				return text
	return ""

func current_snapshot_digest() -> String:
	var text:=_current_snapshot_text()
	return "" if text.is_empty() else text.sha256_text()

func _archive_path(digest: String) -> String:
	return save_path+".archive-"+digest+".json"

func _archive_text(text: String) -> bool:
	if text.is_empty():return true
	if not device_storage_available() or not _valid_snapshot(JSON.parse_string(text)):return false
	var path:=_archive_path(text.sha256_text())
	if FileAccess.file_exists(path):
		if FileAccess.get_file_as_string(path)!=text:return false
		_flush_device_storage()
		return true
	var tmp:=path+".tmp"
	if not _stage_exact(tmp,text):return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:
		_discard_stage(tmp)
		return false
	if FileAccess.get_file_as_string(path)!=text:return false
	_flush_device_storage()
	return true

func archive_current_campaign(expected_digest: String) -> bool:
	var text:=_current_snapshot_text()
	var actual: String="" if text.is_empty() else text.sha256_text()
	return actual==expected_digest and _archive_text(text)

func archive_live_campaign(game) -> bool:
	return not game.battle_active and (game.side.is_empty() or _archive_text(JSON.stringify(snapshot(game))))

func read_campaign_archive(digest: String) -> Dictionary:
	if digest.length()!=64 or not digest.is_valid_hex_number(false):return {}
	var path:=_archive_path(digest)
	if not FileAccess.file_exists(path):return {}
	var text:=FileAccess.get_file_as_string(path)
	if text.sha256_text()!=digest:return {}
	var data=JSON.parse_string(text)
	return data if _valid_snapshot(data) else {}

func list_campaign_archives() -> Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var prefix:=save_path.get_file()+".archive-"
	for name: String in DirAccess.get_files_at(save_path.get_base_dir()):
		if not name.begins_with(prefix) or not name.ends_with(".json"):continue
		var digest:=name.trim_prefix(prefix).trim_suffix(".json")
		var data:=read_campaign_archive(digest)
		if data.is_empty():continue
		out.append({"digest":digest,"side":data["side"],"year":int(data["year"]),"month":int(data.get("start_month",1)),"turn":int(data["turn"]),"modified":FileAccess.get_modified_time(_archive_path(digest))})
	out.sort_custom(func(a:Dictionary,b:Dictionary):return a["modified"]>b["modified"] if a["modified"]!=b["modified"] else a["digest"]<b["digest"])
	return out

func read_snapshot() -> Dictionary:
	for path in [save_path, save_path + ".bak"]:
		if FileAccess.file_exists(path):
			var data = JSON.parse_string(FileAccess.get_file_as_string(path))
			if _valid_snapshot(data):
				return data
	return {}

# Rewrite exact personnel identifiers in live state only. Leave reports and file bytes intact.
static func _replace_personnel_ids(value: Variant) -> Variant:
	if value is String:
		if RETIRED_PERSONNEL.has(value):
			return RETIRED_PERSONNEL[value]
		for prefix: String in ["service/", "medal/", "focus/"]:
			if value.begins_with(prefix) and RETIRED_PERSONNEL.has(value.trim_prefix(prefix)):
				return prefix + RETIRED_PERSONNEL[value.trim_prefix(prefix)]
	elif value is Array:
		var updated: Array = []
		for entry in value:
			updated.append(_replace_personnel_ids(entry))
		return updated
	elif value is Dictionary:
		var updated: Dictionary = {}
		for key in value:
			var corrected = _replace_personnel_ids(key)
			if corrected == key or not value.has(corrected):
				updated[corrected] = _replace_personnel_ids(value[key])
		return updated
	return value

static func _migrate_retired_personnel(data: Dictionary) -> Dictionary:
	var updated := data.duplicate()
	for field: String in ["government", "council_reputation", "council_dispatches", "council_plan", "major_council_order", "foreign_council_cases", "economic_council_choices", "foreign_civil_cases"]:
		if data.has(field):
			updated[field] = _replace_personnel_ids(data[field])
	return updated

func _valid_snapshot(data) -> bool:
	if not data is Dictionary or int(data.get("schema",0)) != SCHEMA:
		return false
	for key in ["side","year","turn","participants","ports","goal","targets","baseline","economy","relations","trade","naval","difficulty","ai_economies","combat_reports"]:
		if not data.has(key):
			return false
	if not GOALS.data.has(data["side"]) or not int(data["year"]) in [1939,1940,1941,1942,1943,1944] or int(data["turn"]) < 1 or not data["difficulty"] in ["easy","normal","hard","expert"]:
		return false
	if not data["participants"] is Array or not data["ports"] is Array or data["ports"].size() != WORLD.data["ports"].size() or not data["participants"].has(data["side"]):
		return false
	for side in data["participants"]:
		if not GOALS.data.has(side) or data["participants"].count(side) != 1:
			return false
	if data["participants"].size() < 2:
		return false
	for i in range(data["ports"].size()):
		var port = data["ports"][i]
		if not port is Dictionary or int(port.get("id",-1)) != i or not WORLD.data["nations"].has(port.get("owner","")):
			return false
		for key in ["name","size","kind","region","geo","commerce","industry","port","order","morale","damage","pop"]:
			if not port.has(key):
				return false
		if int(port["size"]) < 1 or int(port["size"]) > 3 or int(port["pop"]) <= 0:
			return false
	for key in ["economy","relations","trade","naval","ai_economies","goal","targets"]:
		if not data[key] is Dictionary:
			return false
	if not data["baseline"] is Array or not data["combat_reports"] is Array:
		return false
	for port in data["baseline"]:
		if not port is Dictionary or int(port.get("id",-1)) < 0 or int(port["id"]) >= data["ports"].size() or not port.has("commerce") or not port.has("industry") or not port.has("port"):
			return false
	var goal: Dictionary = data["goal"]
	for key in ["home","title","region","kind","growth"]:
		if not goal.has(key):
			return false
	if int(goal["home"]) != int(WORLD.data["homes"][data["side"]]) or not goal.get("mode","national") in ["national","sea","world","survival"]:
		return false
	for key in ["own","region","turns","gold","commerce","neutral","program"]:
		if not data["targets"].has(key):
			return false
	var economy: Dictionary = data["economy"]
	if not _valid_economy(economy):
		return false
	for side in data["ai_economies"]:
		if not data["ai_economies"][side] is Dictionary or not _valid_economy(data["ai_economies"][side]):
			return false
	var naval: Dictionary = data["naval"]
	if not naval.get("ships") is Dictionary or not naval.get("fleets") is Array or not naval.get("construction") is Array or int(naval.get("next_id",0)) < 1:
		return false
	var ids: Array = []
	var assigned: Array = []
	for fleet in naval["fleets"]:
		if not fleet is Dictionary:
			return false
		for key in ["id","port","side","ships","supply","used"]:
			if not fleet.has(key):
				return false
		if not fleet["ships"] is Array or fleet["ships"].is_empty() or fleet["ships"].size() > 12 or not data["participants"].has(fleet["side"]) or int(fleet["port"]) < 0 or int(fleet["port"]) >= data["ports"].size() or int(fleet["id"]) < 1 or int(fleet["id"]) >= int(naval["next_id"]) or ids.has(int(fleet["id"])):
			return false
		ids.append(int(fleet["id"]))
		for key in fleet["ships"]:
			if not naval["ships"].has(key) or Hull.family(str(key)).is_empty() or not naval["ships"][key] is Dictionary or assigned.has(key):
				return false
			var ship: Dictionary = naval["ships"][key]
			var original := Hull.family(str(key))
			if original!=key and (not naval["ships"].has(original) or Hull.spec(key)["side"]!=fleet["side"] or int(ship.get("max_hp",0))!=int(Hull.spec(key)["len"])*100):
				return false
			if ship.get("side","") != fleet["side"] or int(ship.get("max_hp",0)) <= 0 or int(ship.get("hp",-1)) < 0 or int(ship["hp"]) > int(ship["max_hp"]):
				return false
			for field in ["xp","morale","fatigue"]:
				if ship.has(field) and (not (ship[field] is float or ship[field] is int) or float(ship[field]) != int(ship[field]) or int(ship[field]) < 0 or int(ship[field]) > 100):
					return false
			if ship.has("trained") and (not (ship["trained"] is float or ship["trained"] is int) or int(ship["trained"]) < -1 or int(ship["trained"]) > int(data["turn"])):
				return false
			assigned.append(key)
	if assigned.size() != naval["ships"].size():
		return false
	for order in naval["construction"]:
		if not order is Dictionary or Hull.family(str(order.get("key",""))).is_empty() or assigned.has(order.get("key","")) or not data["participants"].has(order.get("side","")) or int(order.get("port",-1)) < 0 or int(order["port"]) >= data["ports"].size() or not order.has("ready"):
			return false
		var original := Hull.family(str(order["key"]))
		if original!=order["key"] and (not naval["ships"].has(original) or Hull.spec(order["key"])["side"]!=order["side"]):
			return false
		assigned.append(order["key"])
	var records = data.get("chronicle",[])
	if not records is Array or records.size() > 12:
		return false
	var previous := 0
	for record in records:
		if not record is Dictionary or not record.get("before") is Dictionary or not record.get("after") is Dictionary:
			return false
		var t: int = int(record.get("turn",0))
		if t < 2 or t > int(data["turn"]) or (previous > 0 and t != previous + 1):
			return false
		previous = t
		for state in [record["before"],record["after"]]:
			for field in ["gold","steel","food","oil","parts","ports","ships"]:
				if not (state.get(field) is int or state.get(field) is float):
					return false
		if not (record.get("income") is int or record.get("income") is float) or not (record.get("upkeep") is int or record.get("upkeep") is float):
			return false
	var gov = data.get("government",{})
	if not gov is Dictionary or not gov.get("armistices",{}) is Dictionary:
		return false
	if not gov.get("appointments",{}) is Dictionary:
		return false
	var appointed: Array = []
	for role in gov.get("appointments",{}):
		var person = _replace_personnel_ids(gov["appointments"][role])
		if not NationalStaff.ROLES.has(role) or not person is String or appointed.has(person):
			return false
		if not NationalStaff.known(person,str(data["side"])):
			return false
		appointed.append(person)
	for peer in gov.get("armistices",{}):
		if peer == data["side"] or not data["participants"].has(peer) or not (gov["armistices"][peer] is int or gov["armistices"][peer] is float) or int(gov["armistices"][peer]) <= int(data["turn"]):
			return false
	var trade: Dictionary = data["trade"]
	if not trade.get("policy","balanced") in ["balanced","stockpile","liquidity"] or not (trade.get("cash_reserve",0) is int or trade.get("cash_reserve",0) is float) or int(trade.get("cash_reserve",0)) < 0 or int(trade.get("cash_reserve",0)) > 99999:
		return false
	if not trade.get("routes") is Array or not trade.get("foreign") is Dictionary or not trade.get("treasury") is Dictionary:
		return false
	for route in trade["routes"]:
		if not route is Dictionary or not trade["foreign"].has(route.get("partner","")) or not trade["treasury"].has(route.get("partner","")) or not trade["foreign"][route["partner"]].has(route.get("resource","")) or not route.get("direction","") in ["buy","sell"] or int(route.get("quantity",0)) <= 0:
			return false
		if not route.get("paused",false) is bool:
			return false
		for key in ["origin","destination"]:
			if int(route.get(key,-1)) < 0 or int(route[key]) >= data["ports"].size():
				return false
	for side in data["participants"]:
		if not data["relations"].get(side) is Dictionary:
			return false
	return true

func _valid_economy(economy: Dictionary) -> bool:
	if not economy.has("gold") or not economy.has("policy") or not economy.get("resources") is Dictionary:
		return false
	for key in ["steel","food","oil","parts"]:
		if not economy["resources"].has(key) or int(economy["resources"][key]) < 0:
			return false
	return true

func restore(game, data: Dictionary) -> bool:
	if not _valid_snapshot(data):
		return false
	data = _migrate_retired_personnel(data)
	var year_index: int = game.YEARS.find(int(data["year"]))
	var loaded_month = data.get("start_month",game.scenario.legacy_month(int(data["year"])))
	if not (loaded_month is int or loaded_month is float) or not is_finite(float(loaded_month)) or loaded_month != int(loaded_month):
		return false
	var month_value: int = int(loaded_month)
	var legacy: bool = month_value == game.scenario.legacy_month(int(data["year"]))
	if not legacy and month_value != game.scenario.month(int(data["year"])):
		return false
	game.ai.difficulty = str(data["difficulty"])
	if not game.start(str(data["side"]), year_index, data["participants"], str(data["goal"].get("mode","national")), legacy):
		return false
	game.turn = int(data["turn"])
	game.chronicle = data.get("chronicle",[]).duplicate(true)
	game.restore_council_dispatches(data.get("council_dispatches",[]))
	game.restore_council_reputation(data.get("council_reputation",{}))
	game.restore_council_deferred_move(data.get("council_deferred_move"))
	game.alternate_history = bool(data.get("alternate_history", false))
	game.strategic_balance_enabled=data.get("strategic_balance_v1",false)==true and not game.alternate_history
	var pacing: Variant = data.get("opening_capture_pacing",false)
	game.ai.opening_capture_pacing = pacing is bool and pacing and game.ai.difficulty=="easy" and not game.alternate_history
	game.ports = data["ports"].duplicate(true)
	game.goal = data["goal"].duplicate(true)
	game.goal["home"] = int(game.goal["home"])
	game.goal["mode"] = str(game.goal.get("mode","national"))
	game.victory.targets = data["targets"].duplicate(true)
	for key in ["own","region","turns","gold","commerce","program"]:
		game.victory.targets[key] = int(game.victory.targets[key])
	game.victory.baseline = data["baseline"].duplicate(true)
	game.economy.gold = int(data["economy"]["gold"])
	game.economy.resources = data["economy"]["resources"].duplicate(true)
	game.economy.policy = str(data["economy"]["policy"])
	game.economy.oil_sector_rate = _sector_rate(data["economy"],game.side,game.year,game.alternate_history)
	game.economy.strategy_balance_v2 = data["economy"].get("strategy_balance_v2",false)==true and HistoricOpening.storage_balance_eligible(game.side,game.year,game.start_month,game.alternate_history)
	var storage_rule: Variant = data["economy"].get("material_storage_balance",false)
	game.economy.material_storage_balance = storage_rule is bool and storage_rule and HistoricOpening.storage_balance_eligible(game.side,game.year,game.start_month,game.alternate_history)
	var policy_rule: Variant = data["economy"].get("policy_tradeoffs",false)
	game.economy.policy_tradeoffs = policy_rule is bool and policy_rule and game.economy.material_storage_balance and game.economy.POLICY_LABELS.has(game.economy.policy)
	var surplus: Variant = data["economy"].get("surplus_balance",false)
	game.economy.surplus_balance = surplus is bool and surplus and game.economy.material_storage_balance
	var parts_surplus: Variant = data["economy"].get("parts_surplus_balance",false)
	game.economy.parts_surplus_balance = parts_surplus is bool and parts_surplus and game.economy.surplus_balance and HistoricOpening.parts_surplus_eligible(game.ai.difficulty,game.alternate_history)
	var overhead: Variant = data["economy"].get("port_overhead_balance",false)
	game.economy.port_overhead_balance = overhead is bool and overhead and HistoricOpening.port_overhead_eligible(game.side,game.year,game.start_month,game.alternate_history)
	game.economy.last_income = int(data["economy"].get("last_income",0))
	game.economy.last_upkeep = int(data["economy"].get("last_upkeep",0))
	game.economy.restore_infrastructure(data["economy"].get("infrastructure"),game.ports,game.turn)
	game.economy.research.restore(data["economy"].get("civil_research"),game.turn,game.economy.SPECIALIZATIONS.data[game.side])
	game.diplomacy.relations = data["relations"].duplicate(true)
	game.trade.routes = data["trade"]["routes"].duplicate(true)
	game.trade.policy = str(data["trade"].get("policy","balanced"))
	game.trade.cash_reserve = int(data["trade"].get("cash_reserve",0))
	for route in game.trade.routes:
		route["origin"] = int(route["origin"])
		route["destination"] = int(route["destination"])
	game.trade.foreign = data["trade"]["foreign"].duplicate(true)
	game.trade.treasury = data["trade"]["treasury"].duplicate(true)
	game.trade.last = data["trade"].get("last",[]).duplicate(true)
	game.trade.restore_oil_links(data["trade"].get("oil_buyer_links"),game.participants,game.side)
	game.naval.ships = data["naval"]["ships"].duplicate(true)
	game.naval.fleets = data["naval"]["fleets"].duplicate(true)
	for fleet in game.naval.fleets:
		fleet["port"] = int(fleet["port"])
		fleet["id"] = int(fleet["id"])
	game.naval.construction = data["naval"]["construction"].duplicate(true)
	for order in game.naval.construction:
		order["port"] = int(order["port"])
	game.naval.next_id = int(data["naval"]["next_id"])
	game.ai.difficulty = str(data["difficulty"])
	for side in game.ai.economies:
		var e = game.ai.economies[side]
		e.material_storage_balance = game.economy.material_storage_balance
		e.surplus_balance = game.economy.surplus_balance
		e.port_overhead_balance = game.economy.port_overhead_balance and HistoricOpening.port_overhead_eligible(str(side),game.year,game.start_month,game.alternate_history)
		if data["ai_economies"].has(side):
			var saved: Dictionary = data["ai_economies"][side]
			e.gold = int(saved["gold"])
			e.resources = saved["resources"].duplicate(true)
			e.policy = str(saved["policy"])
			e.oil_sector_rate = _sector_rate(saved,side,game.year,game.alternate_history)
	game.combat.reports = data["combat_reports"].duplicate(true)
	game.ai.last_actions = data.get("ai_actions",[]).duplicate(true)
	game.government.restore(data.get("government", {}))
	game.staff_council_enabled=data.get("staff_council_enabled",false)==true
	if game.staff_council_enabled:
		game.government.appointments=NationalStaff.sanitize(game.government.appointments,game.side,game.current_date())
	game.ai.restore_staff(game,data.get("ai_staff",{}))
	game.government.restore_field_personnel(game,data.get("government",{}).get("personnel",{}))
	game.government.restore_civil_access(game,data.get("government",{}).get("civil_access",{}))
	game.outcome = game.victory.evaluate(game)
	game.restore_council_plan(data.get("council_plan"))
	game.international_opening=game.CouncilWorld.clean(game,data.get("international_opening"),1)
	game.NationalPolicyPlan.restore(game,data.get("national_policy_plan"))
	game.restore_major_council_order(data.get("major_council_order"))
	game.restore_foreign_council_cases(data.get("foreign_council_cases"))
	game.restore_economic_council_choices(data.get("economic_council_choices"))
	game.restore_foreign_civil_cases(data.get("foreign_civil_cases"))
	game.neutral_harbor.restore(game,data.get("neutral_harbor"))
	return true

func load_campaign(game) -> bool:
	return restore(game, read_snapshot())

# Missing or malformed legacy evidence retains the preceding model.
func _sector_rate(data:Dictionary,side:String,year:int,alternate:bool) -> int:
	var value:Variant=data.get("oil_sector_rate",0)
	var allowed:int=HistoricOpening.sector_rate(side,year)
	return allowed if not alternate and (value is int or value is float) and value==allowed else 0
