extends Control
signal port_selected(id: int)
const WORLD = preload("res://data/world_registry.json")
const LAND = preload("res://data/world_land.json")
var selected_side: String = "jp"
var current_ports: Array = WORLD.data["ports"]
var diplomacy
var selected_port: int = -1
var zoom: float = 1.0
var pan := Vector2.ZERO
var dragging := false
var drag_distance: float = 0.0


func _ready() -> void:
	clip_contents = true
	resized.connect(func(): _clamp_pan(); queue_redraw())

func set_state(side: String, ports: Array, relations = null) -> void:
	selected_side = side
	current_ports = ports
	diplomacy = relations
	queue_redraw()

func project(lon: float, lat: float) -> Vector2:
	return _transform(Vector2((lon + 180.0) / 360.0 * size.x, (90.0 - lat) / 180.0 * size.y))

func _transform(point: Vector2) -> Vector2:
	return (point - size / 2.0) * zoom + size / 2.0 + pan

func _clamp_pan() -> void:
	var limit := size * (zoom - 1.0) / 2.0
	pan = pan.clamp(-limit, limit)

func change_zoom(factor: float) -> void:
	var previous := zoom
	zoom = clampf(zoom * factor, 1.0, 4.0)
	pan *= zoom / previous
	_clamp_pan()
	queue_redraw()

func reset_view() -> void:
	zoom = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			change_zoom(1.25 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				dragging = true
				drag_distance = 0.0
			else:
				if dragging and drag_distance < 8.0:
					_pick(event.position)
				dragging = false
			accept_event()
	elif event is InputEventMouseMotion and dragging:
		drag_distance += event.relative.length()
		pan += event.relative
		_clamp_pan()
		queue_redraw()
		accept_event()

func _pick(position: Vector2) -> void:
	var distance: float = 18.0
	var nearest: int = -1
	for port in current_ports:
		var geo: Array = port["geo"]
		var d: float = position.distance_to(project(geo[0],geo[1]))
		if d < distance:
			distance = d
			nearest = int(port["id"])
	if nearest >= 0:
		selected_port = nearest
		port_selected.emit(nearest)
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#173747"))
	for lon in range(-150, 180, 30):
		draw_line(project(lon,-90),project(lon,90),Color("#284858"),0.6)
	for lat in range(-60,90,30):
		draw_line(project(-180,lat),project(180,lat),Color("#284858"),0.6)
	for polygon in LAND.data:
		var points := PackedVector2Array()
		for point in polygon:
			points.append(_transform(Vector2(float(point[0]) / 360.0 * size.x, float(point[1]) / 180.0 * size.y)))
		if points.size() >= 3 and not Geometry2D.triangulate_polygon(points).is_empty():
			draw_colored_polygon(points, Color("#8b9074"))
	for edge in WORLD.data["edges"]:
		var a: Array = current_ports[int(edge[0])]["geo"]
		var b: Array = current_ports[int(edge[1])]["geo"]
		if absf(float(a[0]) - float(b[0])) < 180:
			draw_dashed_line(project(a[0], a[1]), project(b[0], b[1]), Color("#486779"), 0.7, 4.0)
	for port in current_ports:
		var geo: Array = port["geo"]
		var pos := project(geo[0], geo[1])
		var owner: String = str(port["owner"])
		var own: bool = owner == selected_side
		var relation: String = diplomacy.relation(selected_side,owner) if diplomacy != null else ""
		var color: Color = Color("#f3cb76") if own else (Color("#fa8178") if relation == "war" else (Color("#7cd1ad") if relation == "ally" else Color("#b7c6c8")))
		var level: int = int(port.get("port", 0))
		draw_circle(pos, 5.0 if own else 3.0, Color("#162b35"))
		draw_circle(pos, 3.8 if own else 2.3, color)
		if level > 1 and (own or zoom > 1.5):
			draw_arc(pos, 5.0 + minf(level, 4), 0, TAU, 20, color, 1.0, true)
		if (own and zoom > 1.8) or int(port["id"]) == selected_port:
			draw_string(ThemeDB.fallback_font, pos + Vector2(8,-5), str(port["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f5e6cb"))
		if int(port["id"]) == selected_port:
			draw_arc(pos, 8, 0, TAU, 24, Color.WHITE, 2, true)
