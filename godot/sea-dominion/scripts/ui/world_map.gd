extends Control
signal port_selected(id: int)
signal nearby_ports_requested(ids: Array[int])
const MAX_ZOOM: float = 12.0
const WORLD = preload("res://data/world_registry.json")
const DAYLIGHT_ATLAS = preload("res://assets/chart/daylight-atlas.webp")
const CampaignGoals = preload("res://data/national_goals.json")
const CHART_FONT = preload("res://assets/ui/sd-hangul.otf")
const CHART_COMPASS = preload("res://assets/interface/compass.svg")
var relation_filter: String = "all"
var setup_preview := false
var preview_participants: Array = []
var chart_font: Font = CHART_FONT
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

	resized.connect(func(): _clamp_pan(); queue_redraw())

# Rendering and picking use only references valid in the current map
# snapshot. During return-home, restore or scenario switching it can be empty.
func _valid_port_id(id: int) -> bool:
	return id>=0 and id<current_ports.size()

func set_state(side: String, ports: Array, relations = null) -> void:
	var changed_side:=selected_side!=side
	selected_side = side
	current_ports = ports
	diplomacy = relations
	if changed_side or not _valid_port_id(selected_port):
		selected_port=-1
	if changed_side or not _valid_port_id(active_fleet_port):
		active_fleet_port=-1
		route_ports.clear()
	else:
		route_ports=route_ports.filter(func(id):return _valid_port_id(int(id)))
	if changed_side:
		fleet_ports.clear()
	else:
		for id in fleet_ports.keys():
			if not _valid_port_id(int(id)):fleet_ports.erase(id)
	queue_redraw()

func set_fleets(fleets: Array, ships: Dictionary, active_port: int, routes: Array) -> void:
	fleet_ports.clear()
	for fleet in fleets:
		if fleet["side"] != selected_side:
			continue
		var id:int=int(fleet["port"])
		if not _valid_port_id(id):continue
		for key in fleet["ships"]:
			if ships.has(key) and int(ships[key]["hp"]) > 0:
				fleet_ports[id] = int(fleet_ports.get(id,0)) + 1
				break
	active_fleet_port = active_port if _valid_port_id(active_port) else -1
	route_ports = routes.filter(func(id):return _valid_port_id(int(id))) if active_fleet_port>=0 else []
	queue_redraw()

func select_port(id: int) -> void:
	selected_port = id if _valid_port_id(id) else -1
	queue_redraw()

func focus_port(id: int, scale: float = 2.5) -> void:
	if id < 0 or id >= current_ports.size():
		return
	zoom = clampf(scale,1.0,MAX_ZOOM)
	pan = Vector2.ZERO
	var geo: Array = current_ports[id]["geo"]
	pan = size / 2.0 - project(geo[0],geo[1])
	_clamp_pan()
	queue_redraw()

func focus_geography(lon: float, lat: float, scale: float) -> void:
	zoom = clampf(scale,1.0,MAX_ZOOM)
	pan = Vector2.ZERO
	pan = size / 2.0 - project(lon,lat)
	_clamp_pan()
	queue_redraw()

func _chart_rect() -> Rect2:
	var width := minf(size.x,size.y * 2.0)
	var chart_size := Vector2(width,width * 0.5)
	return Rect2((size-chart_size) * 0.5,chart_size)

func _world_span() -> float:
	return _chart_rect().size.x * zoom

func _wrap_x_near(x: float, anchor: float) -> float:
	var span := _world_span()
	return anchor + fposmod(x - anchor + span * 0.5, span) - span * 0.5 if span > 0.0 else x

func _raw_project(lon: float, lat: float) -> Vector2:
	var chart := _chart_rect()
	return _transform(chart.position + Vector2((lon + 180.0) / 360.0, (90.0 - lat) / 180.0) * chart.size)

func project(lon: float, lat: float) -> Vector2:
	var point := _raw_project(lon,lat)
	point.x = _wrap_x_near(point.x,size.x * 0.5)
	return point

func _transform(point: Vector2) -> Vector2:
	return (point - size / 2.0) * zoom + size / 2.0 + pan

func _clamp_pan() -> void:
	var span := _world_span()
	# Keep the world map centered when unzoomed and the full world fits; in a
	# zoomed view longitude wraps without exposing a blank rectangular edge.
	pan.x = 0.0 if span <= size.x + 0.5 else _wrap_x_near(pan.x,0.0)
	var vertical_limit := maxf((_chart_rect().size.y * zoom - size.y) * 0.5,0.0)
	pan.y = clampf(pan.y,-vertical_limit,vertical_limit)

func _draw_wrapped_route(a: Array, b: Array, color: Color, width: float, dash: float) -> void:
	var from := project(a[0],a[1])
	var to := _raw_project(b[0],b[1])
	to.x = _wrap_x_near(to.x,from.x)
	var span := _world_span()
	for copy in [-1,0,1]:
		var offset := Vector2(copy * span,0)
		var ends := [from.x + offset.x,to.x + offset.x]
		if maxf(ends[0],ends[1]) >= 0.0 and minf(ends[0],ends[1]) <= size.x:
			draw_dashed_line(from + offset,to + offset,color,width,dash)

func change_zoom(factor: float) -> void:
	_zoom_at(factor,size / 2.0)

func _zoom_at(factor: float, anchor: Vector2) -> void:
	var previous := zoom
	zoom = clampf(zoom * factor, 1.0, MAX_ZOOM)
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
			if setup_preview and not event.ctrl_pressed:
				return # Ordinary wheel keeps scrolling the setup page.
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
	var id: int = int(port["id"])
	if id == selected_port:
		return true
	var owner: String = str(port["owner"])
	if relation_filter != "all" and relation_kind(owner) != relation_filter:
		return false
	# At world scale, show one core port per nation instead of a dense cluster.
	if setup_preview and zoom <= 1.35:
		return int(WORLD.data["homes"].get(owner,-1)) == id
	return true

func _ports_at(position: Vector2) -> Array[Dictionary]:
	var picks: Array[Dictionary] = []
	var bounds := Rect2(Vector2.ZERO,size)
	for port in current_ports:
		if not _passes(port):
			continue
		var geo: Array = port["geo"]
		var point := project(geo[0],geo[1])
		point.x = _wrap_x_near(point.x,position.x)
		var distance: float = position.distance_to(point)
		if bounds.has_point(point) and distance < 18.0:
			picks.append({"id":int(port["id"]),"distance":distance,"point":point})
	picks.sort_custom(func(a,b): return a["distance"] < b["distance"])
	return picks

func _pick(position: Vector2) -> void:
	var picks := _ports_at(position)
	if picks.is_empty():
		return
	# Dense markers aren't guessable on a phone. Give the player the final choice.
	if not setup_preview and picks.size() > 1 and Vector2(picks[0]["point"]).distance_to(picks[1]["point"]) < 13.0:
		var choices: Array[int] = []
		for entry in picks:
			if choices.size() >= 9:
				break
			choices.append(int(entry["id"]))
		nearby_ports_requested.emit(choices)
		return
	select_port(int(picks[0]["id"]))
	port_selected.emit(selected_port)

# The collision pass reserves exactly the space where the selected label is drawn.
func _selected_label_layout(at: Vector2, label_width: float) -> Dictionary:
	var ext := minf(label_width,maxf(1.0,size.x-10.0))
	var pen := Vector2(clampf(at.x+8.0,5.0,maxf(5.0,size.x-ext-5.0)),clampf(at.y-6.0,16.0,maxf(16.0,size.y-7.0)))
	var label := Rect2(pen-Vector2(4,15),Vector2(ext+8,21))
	if label.intersects(_compass_bounds()) and size.y >= 67.0:
		pen.y = 56.0
		label.position.y = pen.y-15.0
	return {"pen":pen,"width":ext,"rect":label}

func _compass_bounds() -> Rect2:
	return Rect2(Vector2(size.x-40,9),Vector2(30,30))

# A name may move just a little from its geographic anchor; otherwise hide
# it instead of drawing it through a port label, another name, or the compass.
func _context_label_layout(at: Vector2, measured: float, occupied: Array[Rect2]) -> Dictionary:
	var bounds := Rect2(Vector2.ZERO,size).grow(-3)
	for offset in [Vector2.ZERO,Vector2(0,20),Vector2(0,-20),Vector2(-18,0),Vector2(18,0)]:
		var pen: Vector2 = at+offset
		var area := Rect2(pen-Vector2(3,13),Vector2(measured+6,17))
		if not bounds.encloses(area):
			continue
		if occupied.any(func(s: Rect2): return s.grow(2).intersects(area)):
			continue
		return {"pen":pen,"rect":area}
	return {}

func _chart_context_labels(occupied: Array[Rect2]) -> Array[Dictionary]:
	var slots := occupied.duplicate()
	var accepted: Array[Dictionary] = []
	var landmarks: Array = []
	if zoom <= 1.45:
		landmarks = [[-150.0,25.0,"태평양"],[-47.0,21.0,"대서양"],[72.0,-22.0,"인도양"]]
	else:
		landmarks = [[101.0,51.0,"아시아 본토"],[114.0,9.0,"남중국해"],[145.0,29.0,"북서태평양"]]
	for row: Array in landmarks:
		var point := project(row[0],row[1])
		point.x = _wrap_x_near(point.x,size.x*0.5)
		var label: String = row[2]
		var width := chart_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
		var entry := _context_label_layout(point-Vector2(width/2,0),width,slots)
		if entry.is_empty():
			continue
		entry["label"] = label
		slots.append(entry["rect"])
		accepted.append(entry)
	return accepted

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#17374a"))
	var frame := _chart_rect()
	var span := _world_span()
	if span <= 0.0:
		return
	var frame_origin := _transform(frame.position)
	var copies: Array = [0] if span < size.x - 0.5 else [-1,0,1]
	for copy in copies:
		var offset := Vector2(copy * span,0)
		var tile := Rect2(frame_origin+offset,frame.size*zoom)
		if tile.end.x < 0 or tile.position.x > size.x:
			continue
		draw_texture_rect(DAYLIGHT_ATLAS,tile,false)
		for lon in range(-180,180,30):
			draw_line(_raw_project(lon,-88)+offset,_raw_project(lon,88)+offset,Color(0.77,0.89,0.86,0.14),0.6)
		for lat in range(-60,90,30):
			draw_line(_raw_project(-180,lat)+offset,_raw_project(180,lat)+offset,Color(0.77,0.89,0.86,0.14),0.6)
	if not setup_preview and zoom>1.25:
		for edge in WORLD.data["edges"]:
			var from_id:int=int(edge[0])
			var to_id:int=int(edge[1])
			if not _valid_port_id(from_id) or not _valid_port_id(to_id):continue
			var a:Dictionary=current_ports[from_id]
			var b:Dictionary=current_ports[to_id]
			if _passes(a) and _passes(b):
				_draw_wrapped_route(a["geo"],b["geo"], Color(0.55,0.70,0.68,0.39), 0.85, 4.0)
	if _valid_port_id(active_fleet_port):
		var origin: Array = current_ports[active_fleet_port]["geo"]
		for id in route_ports:
			if not _valid_port_id(int(id)):continue
			var dest: Array = current_ports[id]["geo"]
			_draw_wrapped_route(origin,dest,Color("#e8c76c"),1.5,5.0)
	var name_slots: Array[Rect2] = [_compass_bounds()]
	var markers: Array[Rect2] = []
	var selection_label: Dictionary = {}
	var selected_name := ""
	if selected_port >= 0 and selected_port < current_ports.size():
		var chosen: Dictionary = current_ports[selected_port]
		var selected_geo: Array = chosen["geo"]
		var selected_point := project(selected_geo[0],selected_geo[1])
		if _passes(chosen) and Rect2(Vector2.ZERO,size).grow(16).has_point(selected_point):
			selected_name = str(chosen["name"])
			var width := chart_font.get_string_size(selected_name,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
			selection_label = _selected_label_layout(selected_point,width)
			name_slots.append(selection_label["rect"])
	for port in current_ports:
		if not _passes(port):
			continue
		var geo: Array = port["geo"]
		var pos := project(geo[0], geo[1])
		if not Rect2(Vector2.ZERO,size).grow(16).has_point(pos):
			continue
		var owner: String = str(port["owner"])
		var own: bool = owner == selected_side
		var relation: String = relation_kind(owner)
		var color: Color = Color("#f3cb76") if own else (Color("#fa8178") if relation == "war" else (Color("#7cd1ad") if relation == "ally" else (Color("#dfc58a") if relation == "neutral" else Color("#b7c6c8"))))
		if setup_preview and not preview_participants.has(owner) and int(port["id"]) != selected_port:
			color = color.lerp(Color("#8da5a6"),0.60)
			color.a = 0.54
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
		var id: int = int(port["id"])
		markers.append(Rect2(pos-Vector2(6,7),Vector2(13,27) if fleet_ports.has(id) else Vector2(13,14)))
		if zoom >= 5.5 and not setup_preview and id != selected_port and (level > 1 or own):
			var name: String = str(port["name"])
			var baseline := pos + Vector2(7,-5)
			var label_width := chart_font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
			var label_rect := Rect2(baseline-Vector2(3,12),Vector2(label_width+6,16))
			var free := Rect2(Vector2.ZERO,size).grow(-3).encloses(label_rect)
			for prior in name_slots:
				if prior.intersects(label_rect):
					free = false
					break
			if free:
				name_slots.append(label_rect)
				draw_rect(label_rect,Color(0.055,0.14,0.19,0.85))
				draw_string(chart_font,baseline,name,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#e9f1e7"))
		if fleet_ports.has(id):
			draw_circle(pos + Vector2(0,8),4.5,Color("#122631"))
			draw_circle(pos + Vector2(0,8),3.1,Color("#f7d98a"))
			if zoom > 1.5:
				draw_string(chart_font,pos + Vector2(5,15),str(fleet_ports[id]),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f7d98a"))
		if id == active_fleet_port:
			draw_arc(pos,11,0,TAU,24,Color("#efd48e"),2,true)
		if int(port["id"]) == selected_port:
			draw_arc(pos, 8, 0, TAU, 24, Color.WHITE, 2, true)

	name_slots.append_array(markers)
	for context: Dictionary in _chart_context_labels(name_slots):
		draw_string_outline(chart_font,context["pen"],context["label"],HORIZONTAL_ALIGNMENT_LEFT,-1,12,3,Color("#234551"))
		draw_string(chart_font,context["pen"],context["label"],HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#e3eee2"))
	if not selection_label.is_empty():
		draw_rect(selection_label["rect"],Color(0.05,0.13,0.21,0.92))
		draw_string(chart_font,selection_label["pen"],selected_name,HORIZONTAL_ALIGNMENT_LEFT,float(selection_label["width"])+0.5,14,Color("#f5e6cb"))

	var compass_at := Vector2(size.x-25,24)
	draw_circle(compass_at,14,Color(0.06,0.14,0.20,0.8))
	draw_texture_rect(CHART_COMPASS,Rect2(compass_at-Vector2(11,11),Vector2(22,22)),false)
