extends RefCounted
## Fictional civilian economic programs. No fleet, technology, or combat rules change.
const PROGRAMS := {
	"market": ["민간 유통 연구", 45, "gold", 3],
	"food": ["식량 보존 연구", 45, "food", 2],
	"industry": ["민간 생산 공정 연구", 55, "parts", 2],
}
const DURATION := 2
var focus := ""
var queued: Dictionary = {}
var completed: Array[String] = []

static func tracks(profile: Array) -> Array[String]:
	var key := str(profile[2])
	if key=="food":
		return ["food","market"]
	if key in ["steel","parts","oil"]:
		return ["industry","market"]
	return ["market","food"]

static func permits(game) -> bool:
	return not game.side.is_empty() and not game.battle_active and not game.outcome.get("win",false) and not game.outcome.get("defeat",false)

func choose(game, profile: Array, id: String) -> bool:
	if not permits(game) or not focus.is_empty() or not queued.is_empty() or not tracks(profile).has(id) or completed.has(id):
		return false
	focus = id
	return true

func quote(game, id: String) -> Dictionary:
	if not permits(game) or not PROGRAMS.has(id):
		return {"error":"현재 민간 연구를 시작할 수 없습니다."}
	var program: Array = PROGRAMS[id]
	var cost := ceili(int(program[1])*0.8) if focus==id else int(program[1])
	var reserve: int = game.trade.cash_reserve
	var q := {"id":id,"turn":game.turn,"ready":game.turn+DURATION,"cost":cost,"balance":game.economy.gold-cost,"reserve":reserve,"focus":focus}
	if not queued.is_empty():
		q["error"] = "전국 연구 한 건이 이미 진행 중입니다."
	elif completed.has(id):
		q["error"] = "이미 완료한 연구입니다."
	elif int(q["balance"])<reserve:
		q["error"] = "연구비 지출 후 예비금이 부족합니다."
	return q

func confirm(game, approved: Dictionary) -> bool:
	var current := quote(game,str(approved.get("id","")))
	if approved!=current or current.has("error"):
		return false
	game.economy.gold -= int(current["cost"])
	queued = {"id":current["id"],"started":current["turn"],"ready":current["ready"]}
	return true

func finish(turn: int) -> void:
	if not queued.is_empty() and turn>=int(queued["ready"]):
		completed.append(str(queued["id"]))
		queued.clear()

func snapshot() -> Dictionary:
	return {"focus":focus,"queued":queued,"completed":completed}.duplicate(true)

func restore(raw: Variant, turn: int, profile: Array) -> void:
	focus = ""
	queued = {}
	completed.clear()
	if not raw is Dictionary:
		return
	var new_focus := str(raw.get("focus",""))
	if tracks(profile).has(new_focus):
		focus = new_focus
	var items: Variant = raw.get("completed")
	if items is Array and items.size()<=PROGRAMS.size():
		for id in items:
			if id is String and PROGRAMS.has(id) and not completed.has(id):
				completed.append(id)
	var pending: Variant = raw.get("queued")
	if pending is Dictionary:
		var id := str(pending.get("id",""))
		var started: Variant = pending.get("started")
		var ready: Variant = pending.get("ready")
		if (started is int or started is float) and (ready is int or ready is float) and started>=1 and started<=turn and started==floorf(started) and ready==started+DURATION and ready>turn and PROGRAMS.has(id) and not completed.has(id):
			queued = {"id":id,"started":int(started),"ready":int(ready)}
