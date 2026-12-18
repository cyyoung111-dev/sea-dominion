extends RefCounted
## Read-only debrief for the no-save strategy trial. This is not a campaign journal.
const MAX_VISIBLE := 3
var current: Array[Dictionary] = []
var previous: Array[Dictionary] = []
var active_turn := 0

func clear() -> void:
	current.clear()
	previous.clear()
	active_turn = 0

func roll(turn: int) -> void:
	if turn <= active_turn:
		return
	previous = current.duplicate(true) if turn==active_turn+1 else []
	current.clear()
	active_turn = turn

func record(turn: int, key: String, title: String, executed: bool, expected: String, before: Dictionary, after: Dictionary) -> void:
	if turn < active_turn or title.is_empty():
		return
	roll(turn)
	var actual: Dictionary = {}
	for k: String in ["cash","oil","parts","steel","cp"]:
		actual[k] = int(after.get(k,0))-int(before.get(k,0)) if executed else 0
	for i in range(current.size()-1,-1,-1):
		if current[i]["key"]==key and not current[i]["executed"]:
			current.remove_at(i)
			break
	current.append({"key":key,"title":title,"executed":executed,"expected":expected,"actual":actual})
	if current.size()>MAX_VISIBLE:
		current.pop_front()
