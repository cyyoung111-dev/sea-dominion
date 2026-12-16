extends Control

var turn: int = 1
@onready var status: Label = $Center/Panel/Status
@onready var end_turn: Button = $Center/Panel/EndTurn

func _ready() -> void:
	end_turn.pressed.connect(_advance_turn)
	if "--smoke-test" in OS.get_cmdline_user_args():
		_run_smoke_test()

func _advance_turn() -> void:
	turn += 1
	status.text = "Godot prototype | Turn %d" % turn

func _run_smoke_test() -> void:
	if turn != 1 or status.text != "Godot prototype | Turn 1":
		push_error("Unexpected initial state")
		get_tree().quit(1)
		return
	end_turn.pressed.emit()
	if turn != 2 or status.text != "Godot prototype | Turn 2":
		push_error("Turn button did not update UI")
		get_tree().quit(1)
		return
	print("SEA_DOMINION_SMOKE_OK")
	get_tree().quit(0)
