extends RefCounted
## Read-only debrief for the no-save strategy trial. This is not a campaign journal.
const MAX_VISIBLE := 3
var current: Array[Dictionary] = []
var previous: Array[Dictionary] = []
var active_turn := 0
var reserve_pledge: Dictionary = {}
var reserve_review: Dictionary = {}
var victory_changes: Array[Dictionary] = []
var deferred_move: Dictionary = {}

func clear() -> void:
	current.clear()
	previous.clear()
	active_turn = 0
	reserve_pledge.clear()
	reserve_review.clear()
	victory_changes.clear()
	deferred_move.clear()

func roll(turn: int) -> void:
	if turn <= active_turn:
		return
	if turn==active_turn+1:
		previous = current.duplicate(true)
	else:
		previous.clear()
	current.clear()
	active_turn = turn
	if not deferred_move.is_empty() and turn>int(deferred_move["due"]):
		deferred_move.clear()

func defer_move(turn: int, side: String, proposal: Dictionary, oil: int) -> bool:
	if not deferred_move.is_empty() or turn<1 or turn<active_turn or side.is_empty():
		return false
	var fleet: int = int(proposal.get("fleet",-1))
	var origin: int = int(proposal.get("origin",-1))
	var target: int = int(proposal.get("port",-1))
	if fleet<0 or origin<0 or target<0 or origin==target or proposal.get("directive",false):
		return false
	roll(turn)
	deferred_move = {"due":turn+1,"side":side,"fleet":fleet,"origin":origin,"port":target,
		"supply":int(proposal.get("supply",0)),"oil":oil}
	return true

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


func can_pledge_reserve(turn: int, target: int) -> bool:
	return turn>0 and turn>=active_turn and target>0 and reserve_pledge.is_empty()

func pledge_reserve(turn: int, target: int) -> bool:
	if not can_pledge_reserve(turn,target):
		return false
	roll(turn)
	reserve_pledge = {"offered":turn,"due":turn+1,"target":target}
	return true

func settle_reserve(next_turn: int, actual_cash: int, actual_reserve: int) -> bool:
	if reserve_pledge.is_empty() or next_turn!=int(reserve_pledge["due"]):
		return false
	var target: int = reserve_pledge["target"]
	reserve_review = {"offered":reserve_pledge["offered"],"reviewed":next_turn,"target":target,
		"cash":actual_cash,"reserve":actual_reserve,"has_cash":actual_cash>=target,"kept_policy":actual_reserve>=target}
	reserve_pledge.clear()
	return true

func record_victory(turn: int, source: String, before: Array, after: Array) -> void:
	var previous_values: Dictionary = {}
	for row: Dictionary in before:
		previous_values[row["name"]] = mini(row["actual"],row["target"])
	for row: Dictionary in after:
		var name: String = row["name"]
		if name=="경과 턴" or not previous_values.has(name):
			continue
		var current_value := mini(int(row["actual"]),int(row["target"]))
		if current_value!=int(previous_values[name]):
			victory_changes.append({"turn":turn,"source":source,"name":name,
				"change":current_value-int(previous_values[name]),"actual":row["actual"],"target":row["target"]})
		if victory_changes.size()>MAX_VISIBLE:
			victory_changes.pop_front()
