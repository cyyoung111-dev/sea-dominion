extends Control
const WORLD = preload("res://data/world_registry.json")
const LAND = preload("res://data/world_land.json")
var selected_side: String = "jp"
var campaign_index: int = 0
func _ready() -> void:
	resized.connect(queue_redraw)
func project(lon: float, lat: float) -> Vector2:
	return Vector2((lon + 180.0) / 360.0 * size.x, (90.0 - lat) / 180.0 * size.y)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#173747"))
	for polygon in LAND.data:
		var points := PackedVector2Array()
		for point in polygon:
			points.append(Vector2(float(point[0]) / 360.0 * size.x, float(point[1]) / 180.0 * size.y))
		if points.size() >= 3 and not Geometry2D.triangulate_polygon(points).is_empty():
			draw_colored_polygon(points, Color("#8b9074"))
	var ports: Array = WORLD.data["ports"]
	for edge in WORLD.data["edges"]:
		var a: Array = ports[int(edge[0])]["geo"]
		var b: Array = ports[int(edge[1])]["geo"]
		if absf(float(a[0]) - float(b[0])) < 180:
			draw_line(project(a[0], a[1]), project(b[0], b[1]), Color("#486779"), 0.7, true)
	for port in ports:
		var geo: Array = port["geo"]
		var pos := project(geo[0], geo[1])
		var owner: String = str(port["owner"])
		if port.has("owners"):
			owner = str(port["owners"][[0,0,1,2,2,3][campaign_index]])
		var own: bool = owner == selected_side
		draw_circle(pos, 4.0 if own else 2.0, Color("#f3cb76") if own else Color("#b7c6c8"))
