extends VBoxContainer

signal back_to_home
signal lesson_changed
const CampaignState = preload("res://scripts/core/campaign_state.gd")
const FleetState = preload("res://scripts/naval/fleet_state.gd")
const BODY_SIZE := 15
const HEADING_SIZE := 17
const LESSONS = preload("res://data/web_academy.json")
const PRACTICE_CELLS = [8,9,15]
var topics: OptionButton
var title: Label
var explanation: Label
var progress: Label
var back: Button
var next: Button
var practice: VBoxContainer
var first_turn: VBoxContainer
var first_status: Label
var first_move: Button
var first_next: Button
var training = null
var training_fleet := -1
var training_port := -1
var training_step := 0
var drill_status: Label
var board: GridContainer
var cells: Array[Button] = []
var known := {}
var shots := {}
var drill_mode := "sonar"
var drill_turn := 1
var actions := 3
var course := 0

func _ready() -> void:
	add_theme_constant_override("separation",10)
	title = _text("")
	title.add_theme_font_size_override("font_size",HEADING_SIZE)
	title.add_theme_color_override("font_color",Color("#f3d393"))
	progress = _text("")
	_text("저장 없이 바로 실습")
	var shortcuts := HFlowContainer.new()
	add_child(shortcuts)
	for item in [["first_turn","출항·턴 넘기기"],["practice","소나·사격"]]:
		var kind: String = item[0]
		var index: int = LESSONS.data["lessons"].find_custom(func(lesson): return lesson[2] == kind)
		if index >= 0:
			_button(shortcuts,item[1],_select_course.bind(index))
	topics = OptionButton.new()
	topics.custom_minimum_size.y = 42
	topics.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	topics.add_theme_font_size_override("font_size",BODY_SIZE)
	topics.fit_to_longest_item = false
	topics.clip_text = true
	add_child(topics)
	for topic in LESSONS.data["lessons"]:
		topics.add_item(topic[0])
	topics.item_selected.connect(_select_course)
	explanation = _text("")
	explanation.add_theme_constant_override("line_spacing",4)
	first_turn = VBoxContainer.new()
	add_child(first_turn)
	first_status = Label.new()
	first_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	first_turn.add_child(first_status)
	var commands := HFlowContainer.new()
	first_turn.add_child(commands)
	_button(commands,"첫 이동 준비",_prepare_move)
	first_move = _button(commands,"이동 (석유 %d톤)" % (FleetState.MOVE_OIL*100),_move_training_fleet)
	first_next = _button(commands,"턴 종료",_advance_training)
	_button(commands,"다시 실습",_reset_training)
	practice = VBoxContainer.new()
	add_child(practice)
	drill_status = Label.new()
	drill_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	practice.add_child(drill_status)
	board = GridContainer.new()
	board.columns = 6
	practice.add_child(board)
	for i in range(36):
		var button := _button(board,"?",_fire.bind(i))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(37,40)
		cells.append(button)
	var instruments := HFlowContainer.new()
	practice.add_child(instruments)
	_button(instruments,"소나",_mode.bind("sonar"))
	_button(instruments,"주포",_mode.bind("shell"))
	_button(instruments,"다음 연습 턴",_drill_next)
	_button(instruments,"다시 실습",_reset_drill)
	var nav := HFlowContainer.new()
	add_child(nav)
	back = _button(nav,"이전",func(): _select_course(course-1))
	next = _button(nav,"다음",func(): _select_course(course+1))
	_button(nav,"메인 화면",func(): back_to_home.emit())
	_select_course(0)

func _text(value: String) -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	return l

func _button(parent: Control, caption: String, go: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size.y = 42
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	b.add_theme_font_size_override("font_size",BODY_SIZE)
	b.pressed.connect(go)
	parent.add_child(b)
	return b

func _select_course(index: int) -> void:
	var lessons: Array = LESSONS.data["lessons"]
	if index >= lessons.size():
		back_to_home.emit()
		return
	course = clampi(index,0,lessons.size()-1)
	var row: Array = lessons[course]
	topics.select(course)
	title.text = row[0]
	explanation.text = row[1]
	progress.text = "해군사관학교 · %d / %d" % [course+1,lessons.size()]
	back.disabled = course == 0
	next.text = "훈련 완료" if course == lessons.size()-1 else "다음"
	practice.visible = row[2] == "practice"
	first_turn.visible = row[2] == "first_turn"
	if first_turn.visible and training == null:
		_reset_training()
	_draw_drill()
	lesson_changed.emit()

func _reset_training() -> void:
	training = CampaignState.new()
	training.ai.difficulty = "easy"
	training_step = 0
	training_fleet = -1
	training_port = -1
	training.start("jp",0,["jp","cn","us","uk"],"national")
	for fleet in training.naval.fleets:
		if str(fleet["side"]) != training.side or int(fleet["supply"]) < 10:
			continue
		for destination in training.ai.adjacent_ports(int(fleet["port"])):
			if training.ports[destination]["owner"] == training.side:
				training_fleet = int(fleet["id"])
				training_port = int(destination)
				break
		if training_fleet >= 0:
			break
	first_status.text = "1단계 · ‘첫 이동 준비’로 연습 함대와 목적지를 확인하십시오."
	first_move.disabled = true
	first_next.disabled = true

func _prepare_move() -> void:
	if training_step != 0 or training_fleet < 0:
		return
	training_step = 1
	first_status.text = "2단계 · 함대 #%d → %s. 항로를 확인했으면 이동을 명령하십시오." % [training_fleet,training.ports[training_port]["name"]]
	first_move.disabled = false

func _move_training_fleet() -> void:
	if training_step != 1:
		return
	if not training.naval.move(training_fleet,training_port,training.side,training.turn,training.ports,training.diplomacy,training.economy):
		first_status.text = "이동할 수 없습니다. ‘다시 실습’에서 처음부터 확인하십시오."
		return
	training_step = 2
	first_move.disabled = true
	first_next.disabled = false
	first_status.text = "3단계 · %s 도착. 같은 함대에 두 번 이동을 명령할 수 없습니다. ‘턴 종료’로 다음 달을 확인하십시오." % training.ports[training_port]["name"]

func _advance_training() -> void:
	if training_step != 2 or not training.advance():
		return
	training_step = 3
	first_next.disabled = true
	var date: Array = training.current_date()
	first_status.text = "훈련 완료 · %d년 %d월, %d턴. 실습 결과는 캠페인에 저장되지 않습니다." % [date[0],date[1],training.turn]

func _mode(selected: String) -> void:
	drill_mode = selected
	_draw_drill()

func _reset_drill() -> void:
	known.clear()
	shots.clear()
	drill_mode = "sonar"
	drill_turn = 1
	actions = 3
	_draw_drill()

func _drill_next() -> void:
	if _remaining() > 0:
		drill_turn += 1
		actions = 3
	_draw_drill()

func _remaining() -> int:
	var left: int = 0
	for idx in PRACTICE_CELLS:
		if not shots.has(idx):
			left += 1
	return left

func _fire(i: int) -> void:
	if actions <= 0 or _remaining() == 0:
		return
	if drill_mode == "sonar":
		if known.has(i):
			return
		var contacts: int = 0
		for j in PRACTICE_CELLS:
			if not shots.has(j) and absi(j%6-i%6) <= 1 and absi(j/6-i/6) <= 1:
				contacts += 1
		known[i] = contacts
	else:
		if shots.has(i):
			return
		shots[i] = i in PRACTICE_CELLS
	actions -= 1
	_draw_drill()

func _draw_drill() -> void:
	var remaining: int = _remaining()
	drill_status.text = "%s · 남은 표적 %d/3 · %d턴 · 행동력 %d/3%s" % ["소나" if drill_mode == "sonar" else "주포",remaining,drill_turn,actions," · 훈련 승리" if remaining == 0 else ""]
	for i in range(cells.size()):
		var b := cells[i]
		b.text = ("■" if shots[i] else "×") if shots.has(i) else str(known.get(i,"?"))
		b.disabled = remaining == 0 or actions == 0 or (shots.has(i) if drill_mode == "shell" else known.has(i))
		b.tooltip_text = "%s%d" % [char(65 + i%6),i/6 + 1]
