extends Control
signal port_selected(id: int)
const WORLD = preload("res://data/world_registry.json")
const LAND = preload("res://data/world_land.json")
const RELIEF = preload("res://assets/chart/legacy-relief.png")
const CampaignGoals = preload("res://data/national_goals.json")
const CHART_FONT = preload("res://assets/ui/sd-hangul.otf")
const CHART_COMPASS = preload("res://assets/interface/compass.svg")
var relation_filter: String = "all"
var chart_font: Font = CHART_FONT
var polygons: Array[PackedVector2Array] = []
var selected_side: String = "jp"
var current_ports: Array = WORLD.data["ports"]
var diplomacy
var selected_port: int = -1
var zoom: float = 1.0
var pan := Vector2.ZERO
var dragging := false
var drag_distance: float = 0.0
var touches: Dictionary = {}
var touch_start := Vector2.ZERO
var touch_moved := false
var fleet_ports: Dictionary = {}
var active_fleet_port: int = -1
var route_ports: Array = []


func _ready() -> void:
	clip_contents = true
	for polygon in LAND.data:
		var normalized := PackedVector2Array()
		for point in polygon:
			normalized.append(Vector2(float(point[0])/360.0,float(point[1])/180.0))
		if normalized.size() >= 3:
			var check := PackedVector2Array()
			for point in normalized:
				check.append(point * Vector2(720,360))
			if not Geometry2D.triangulate_polygon(check).is_empty():
				polygons.append(normalized)
	resized.connect(func(): _clamp_pan(); queue_redraw())

func set_state(side: String, ports: Array, relations = null) -> void:
	selected_side = side
	current_ports = ports
	diplomacy = relations
	queue_redraw()

func set_fleets(fleets: Array, ships: Dictionary, active_port: int, routes: Array) -> void:
	fleet_ports.clear()
	for fleet in fleets:
		if fleet["side"] != selected_side:
			continue
		for key in fleet["ships"]:
			if int(ships[key]["hp"]) > 0:
				var id: int = int(fleet["port"])
				fleet_ports[id] = int(fleet_ports.get(id,0)) + 1
				break
	active_fleet_port = active_port
	route_ports = routes.duplicate()
	queue_redraw()

func select_port(id: int) -> void:
	selected_port = id
	queue_redraw()

func focus_port(id: int, scale: float = 2.5) -> void:
	if id < 0 or id >= current_ports.size():
		return
	zoom = clampf(scale,1.0,4.0)
	pan = Vector2.ZERO
	var geo: Array = current_ports[id]["geo"]
	pan = size / 2.0 - project(geo[0],geo[1])
	_clamp_pan()
	queue_redraw()

func project(lon: float, lat: float) -> Vector2:
	return _transform(Vector2((lon + 180.0) / 360.0 * size.x, (90.0 - lat) / 180.0 * size.y))

func _transform(point: Vector2) -> Vector2:
	return (point - size / 2.0) * zoom + size / 2.0 + pan

func _clamp_pan() -> void:
	var limit := size * (zoom - 1.0) / 2.0
	if zoom > 1.2:
		limit.x += size.x * 0.34 # leave ocean room at the edge so coastal focus stays readable.
	pan = pan.clamp(-limit, limit)

func change_zoom(factor: float) -> void:
	_zoom_at(factor,size / 2.0)

func _zoom_at(factor: float, anchor: Vector2) -> void:
	var previous := zoom
	zoom = clampf(zoom * factor, 1.0, 4.0)
	var offset := anchor - size / 2.0
	pan = offset + (pan - offset) * zoom / previous
	_clamp_pan()
	queue_redraw()

func reset_view() -> void:
	zoom = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if touches.is_empty():
				touch_start = event.position
				touch_moved = false
			else:
				touch_moved = true
			touches[event.index] = event.position
		elif touches.has(event.index):
			var tap: bool = touches.size() == 1 and not touch_moved and event.position.distance_to(touch_start) < 10
			touches.erase(event.index)
			if tap and not event.canceled:
				_pick(event.position)
		accept_event()
	elif event is InputEventScreenDrag and touches.has(event.index):
		var old: Vector2 = touches[event.index]
		touches[event.index] = event.position
		if touches.size() == 2:
			var indices: Array = touches.keys()
			var other: Vector2 = touches[indices[1] if indices[0] == event.index else indices[0]]
			var previous: float = old.distance_to(other)
			if previous > 2.0:
				_zoom_at(event.position.distance_to(other) / previous,(old+other)/2.0)
				pan += (event.position-old)/2.0
			touch_moved = true
		elif touches.size() == 1:
			if event.position.distance_to(touch_start) >= 10:
				touch_moved = true
			if touch_moved:
				pan += event.relative
		_clamp_pan()
		queue_redraw()
		accept_event()
	elif event is InputEventMouseButton:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			accept_event()
			return
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			_zoom_at(1.25 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8,event.position)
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
		if event.device != InputEvent.DEVICE_ID_EMULATION:
			drag_distance += event.relative.length()
			pan += event.relative
			_clamp_pan()
			queue_redraw()
		accept_event()

func relation_kind(owner: String) -> String:
	if owner == selected_side:
		return "own"
	if owner == "neutral" or owner.is_empty():
		return "unclaimed"
	var rel: String = diplomacy.relation(selected_side,owner) if diplomacy != null else ""
	if rel in ["war","ally"]:
		return rel
	if CampaignGoals.data.get(owner,[]).size() > 0 and CampaignGoals.data[owner][0] == "neutral":
		return "neutral"
	return "other"

func set_relation_filter(value: String) -> void:
	relation_filter = value
	queue_redraw()

func _passes(port: Dictionary) -> bool:
	return relation_filter == "all" or int(port["id"]) == selected_port or relation_kind(str(port["owner"])) == relation_filter

func _pick(position: Vector2) -> void:
	var distance: float = 18.0
	var nearest: int = -1
	for port in current_ports:
		if not _passes(port):
			continue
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
	# Preserve the Web chart's blue water/relief contrast without changing map geometry or hit targets.
	for i in range(40):
		var ratio: float = float(i)/39.0
		var base: Color = Color("#2b5667").lerp(Color("#112b42"),ratio)
		draw_rect(Rect2(0,size.y*i/40.0,size.x,ceilf(size.y/40.0)),base)
	for lon in range(-150, 180, 30):
		draw_line(project(lon,-90),project(lon,90),Color(0.53,0.70,0.69,0.16),0.7)
	for lat in range(-60,90,30):
		draw_line(project(-180,lat),project(180,lat),Color(0.53,0.70,0.69,0.16),0.7)
	for uv in polygons:
		var points := PackedVector2Array()
		for point in uv:
			points.append(_transform(point * size))
		draw_colored_polygon(points,Color("#657963"))
		draw_polygon(points,PackedColorArray([Color(0.8,0.83,0.75,0.48)]),uv,RELIEF)
		var boundary := points.duplicate()
		boundary.append(points[0])
		draw_polyline(boundary,Color("#aeaa84"),0.8,true)
	if zoom <= 1.65:
		for sea in [[-147.0,27.0,"북태평양"],[-102.0,-30.0,"남태평양"],[-46.0,20.0,"대서양"],[80.0,-23.0,"인도양"]]:
			var at := project(sea[0],sea[1])
			draw_string(chart_font,at,sea[2],HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color(0.68,0.81,0.81,0.57))
	for edge in WORLD.data["edges"]:
		var a: Array = current_ports[int(edge[0])]["geo"]
		var b: Array = current_ports[int(edge[1])]["geo"]
		if zoom > 1.25 and _passes(current_ports[int(edge[0])]) and _passes(current_ports[int(edge[1])]) and absf(float(a[0]) - float(b[0])) < 180:
			draw_dashed_line(project(a[0], a[1]), project(b[0], b[1]), Color(0.55,0.70,0.68,0.39), 0.85, 4.0)
	if active_fleet_port >= 0 and active_fleet_port < current_ports.size():
		var origin: Array = current_ports[active_fleet_port]["geo"]
		for id in route_ports:
			var dest: Array = current_ports[id]["geo"]
			if absf(float(origin[0])-float(dest[0])) < 180:
				draw_dashed_line(project(origin[0],origin[1]),project(dest[0],dest[1]),Color("#e8c76c"),1.5,5.0)
	for port in current_ports:
		if not _passes(port):
			continue
		var geo: Array = port["geo"]
		var pos := project(geo[0], geo[1])
		var owner: String = str(port["owner"])
		var own: bool = owner == selected_side
		var relation: String = relation_kind(owner)
		var color: Color = Color("#f3cb76") if own else (Color("#fa8178") if relation == "war" else (Color("#7cd1ad") if relation == "ally" else (Color("#dfc58a") if relation == "neutral" else Color("#b7c6c8"))))
		var level: int = int(port.get("port", 0))
		draw_circle(pos, 5.0 if own else 3.0, Color("#162b35"))
		if own:
			draw_rect(Rect2(pos - Vector2(3.4,3.4),Vector2(6.8,6.8)),color)
		elif relation == "war":
			draw_colored_polygon(PackedVector2Array([pos+Vector2(0,-4),pos+Vector2(4,3),pos+Vector2(-4,3)]),color)
		elif relation == "ally":
			draw_colored_polygon(PackedVector2Array([pos+Vector2(0,-4),pos+Vector2(4,0),pos+Vector2(0,4),pos+Vector2(-4,0)]),color)
		else:
			draw_arc(pos,2.4,0,TAU,12,color,1.0,true)
		if level > 1 and (own or zoom > 1.5):
			draw_arc(pos, 5.0 + minf(level, 4), 0, TAU, 20, color, 1.0, true)
		if int(port["id"]) == selected_port:
			var label: String = str(port["name"])
			var label_width: float = chart_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
			var point := Vector2(clampf(pos.x+8,2,maxf(2,size.x-label_width-7)),clampf(pos.y-6,18,size.y-5))
			draw_rect(Rect2(point-Vector2(4,15),Vector2(label_width+8,21)),Color(0.05,0.13,0.21,0.92))
			draw_string(chart_font,point,label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f5e6cb"))
		var id: int = int(port["id"])
		if fleet_ports.has(id):
			draw_circle(pos + Vector2(0,8),4.5,Color("#122631"))
			draw_circle(pos + Vector2(0,8),3.1,Color("#f7d98a"))
			if zoom > 1.5:
				draw_string(chart_font,pos + Vector2(5,15),str(fleet_ports[id]),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f7d98a"))
		if id == active_fleet_port:
			draw_arc(pos,11,0,TAU,24,Color("#efd48e"),2,true)
		if int(port["id"]) == selected_port:
			draw_arc(pos, 8, 0, TAU, 24, Color.WHITE, 2, true)

	var compass_at := Vector2(size.x-25,24)
	draw_circle(compass_at,14,Color(0.06,0.14,0.20,0.8))
	draw_texture_rect(CHART_COMPASS,Rect2(compass_at-Vector2(11,11),Vector2(22,22)),false)
