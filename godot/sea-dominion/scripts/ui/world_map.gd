extends Control
signal port_selected(id: int)
const WORLD = preload("res://data/world_registry.json")
const LAND = preload("res://data/world_land.json")
var selected_side: String = "jp"
var current_ports: Array = WORLD.data["ports"]
var diplomacy
var selected_port: int = -1

func _ready() -> void:
	resized.connect(queue_redraw)

func set_state(side: String, ports: Array, relations = null) -> void:
	selected_side = side
	current_ports = ports
	diplomacy = relations
	queue_redraw()

func project(lon: float, lat: float) -> Vector2:
	return Vector2((lon + 180.0) / 360.0 * size.x, (90.0 - lat) / 180.0 * size.y)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var distance: float = 15.0
		var nearest: int = -1
		for port in current_ports:
			var geo: Array = port["geo"]
			var d: float = event.position.distance_to(project(geo[0],geo[1]))
			if d < distance:
				distance = d
				nearest = int(port["id"])
		if nearest >= 0:
			selected_port = nearest
			port_selected.emit(nearest)
			queue_redraw()
			accept_event()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#173747"))
	for polygon in LAND.data:
		var points := PackedVector2Array()
		for point in polygon:
			points.append(Vector2(float(point[0]) / 360.0 * size.x, float(point[1]) / 180.0 * size.y))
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
		draw_circle(pos, 4.0 if own else 2.5, color)
		if int(port["id"]) == selected_port:
			draw_arc(pos, 8, 0, TAU, 24, Color.WHITE, 2, true)
