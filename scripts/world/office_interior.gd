extends Control

signal interaction_ready(interactable_id: String)
signal player_position_changed(normalized_position: Vector2)

const BACKGROUND := Color("#e8e8df")
const WALL := Color("#d4d8cf")
const FLOOR := Color("#d7cbb8")
const FLOOR_LIGHT := Color("#e4d9c7")
const WOOD := Color("#88664d")
const WOOD_LIGHT := Color("#b28b69")
const INK := Color("#34433d")
const MUTED := Color("#6b786f")
const ACCENT := Color("#315c54")
const ACCENT_SOFT := Color("#dce9df")

const INTERACTABLES := [
	{
		"id": "founder_desk",
		"label": "Founder Desk",
		"description": "Your personal workspace. Review company performance, cash position, and the next steps for your startup.",
		"action_label": "Open dashboard",
		"bounds": Rect2(0.08, 0.62, 0.22, 0.18),
		"stand_position": Vector2(0.34, 0.71)
	},
	{
		"id": "workstation",
		"label": "Project Workstation",
		"description": "Plan, monitor, and advance your active product or client project from the management screen.",
		"action_label": "Open projects",
		"bounds": Rect2(0.37, 0.29, 0.15, 0.15),
		"stand_position": Vector2(0.56, 0.46)
	},
	{
		"id": "meeting_room",
		"label": "Meeting Table",
		"description": "A shared space for project reviews, client discussions, and strategic planning. Current project and proposal tools are available from the Projects screen.",
		"action_label": "Review project work",
		"bounds": Rect2(0.61, 0.51, 0.22, 0.15),
		"stand_position": Vector2(0.57, 0.70)
	},
	{
		"id": "recruitment_npc",
		"label": "Nadia · Recruitment Partner",
		"description": "Nadia can connect you with specialists for your selected industry. Review candidates, hiring fees, salaries, and available office capacity.",
		"action_label": "View candidates",
		"bounds": Rect2(0.82, 0.20, 0.09, 0.23),
		"stand_position": Vector2(0.77, 0.45)
	},
	{
		"id": "business_advisor_npc",
		"label": "Raka · Business Advisor",
		"description": "Raka helps you review the company direction and prepare for client, investor, and partnership conversations. Current business activity is tracked in your company and project screens.",
		"action_label": "Review company",
		"bounds": Rect2(0.69, 0.23, 0.08, 0.20),
		"stand_position": Vector2(0.65, 0.43)
	},
	{
		"id": "city_exit",
		"label": "Office Entrance",
		"description": "Step outside to explore Nova City and inspect the available business locations.",
		"action_label": "Go to Nova City",
		"bounds": Rect2(0.02, 0.37, 0.08, 0.22),
		"stand_position": Vector2(0.15, 0.49)
	}
]

const FURNITURE_BLOCKERS := [
	Rect2(0.08, 0.62, 0.22, 0.18),
	Rect2(0.37, 0.29, 0.15, 0.15),
	Rect2(0.61, 0.51, 0.22, 0.15),
	Rect2(0.17, 0.30, 0.17, 0.12)
]

var player_position := Vector2.ZERO
var target_position := Vector2.ZERO
var movement_speed := 255.0
var pending_interactable_id := ""
var founder_display_name := "Founder"
var avatar_style_id := "classic"
var _last_size := Vector2.ZERO


static func get_interactable_ids() -> Array:
	var ids: Array = []
	for item in INTERACTABLES:
		ids.append(str(item.get("id", "")))
	return ids


static func get_interactable_info(interactable_id: String) -> Dictionary:
	for item in INTERACTABLES:
		if str(item.get("id", "")) == interactable_id:
			return item.duplicate(true)
	return {}


static func get_appearance_options() -> Array:
	return [
		{"id": "classic", "label": "Classic Executive"},
		{"id": "creative", "label": "Creative"},
		{"id": "modern", "label": "Modern"}
	]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	resized.connect(_on_resized)
	_reset_player_position()


func _on_resized() -> void:
	if _last_size.x > 0.0 and player_position != Vector2.ZERO:
		var normalized := Vector2(player_position.x / _last_size.x, player_position.y / _last_size.y)
		player_position = Vector2(normalized.x * size.x, normalized.y * size.y)
		var target_normalized := Vector2(target_position.x / _last_size.x, target_position.y / _last_size.y)
		target_position = Vector2(target_normalized.x * size.x, target_normalized.y * size.y)
	else:
		_reset_player_position()
	_last_size = size
	queue_redraw()


func _reset_player_position() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	player_position = Vector2(size.x * 0.48, size.y * 0.86)
	target_position = player_position
	_last_size = size
	queue_redraw()


func set_founder_appearance(display_name: String, style_id: String) -> void:
	founder_display_name = display_name.strip_edges()
	if founder_display_name.is_empty():
		founder_display_name = "Founder"
	var valid_style := false
	for option in get_appearance_options():
		if str(option.get("id", "")) == style_id:
			valid_style = true
			break
	avatar_style_id = style_id if valid_style else "classic"
	queue_redraw()


func get_player_position() -> Vector2:
	return player_position


func request_interaction(interactable_id: String) -> bool:
	var info := get_interactable_info(interactable_id)
	if info.is_empty() or size.x <= 0.0 or size.y <= 0.0:
		return false
	pending_interactable_id = interactable_id
	var stand: Vector2 = info.get("stand_position", Vector2(0.5, 0.8))
	target_position = Vector2(stand.x * size.x, stand.y * size.y)
	_try_complete_pending_interaction()
	queue_redraw()
	return true


func _process(delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard_direction.length_squared() > 0.01:
		pending_interactable_id = ""
		target_position = _clamp_to_walkable(player_position + keyboard_direction.normalized() * movement_speed * delta * 2.5)

	var previous_position := player_position
	var desired := player_position.move_toward(target_position, movement_speed * delta)
	var candidate_x := Vector2(desired.x, player_position.y)
	if _is_walkable(candidate_x):
		player_position.x = candidate_x.x
	var candidate_y := Vector2(player_position.x, desired.y)
	if _is_walkable(candidate_y):
		player_position.y = candidate_y.y

	if previous_position.distance_squared_to(player_position) > 0.04:
		queue_redraw()
		player_position_changed.emit(Vector2(player_position.x / size.x, player_position.y / size.y))

	_try_complete_pending_interaction()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)
		accept_event()


func _handle_tap(point: Vector2) -> void:
	for item in INTERACTABLES:
		var bounds: Rect2 = item.get("bounds", Rect2())
		if _normalized_rect(bounds).has_point(point):
			request_interaction(str(item.get("id", "")))
			return
	pending_interactable_id = ""
	target_position = _clamp_to_walkable(point)
	queue_redraw()


func _try_complete_pending_interaction() -> void:
	if pending_interactable_id.is_empty() or player_position == Vector2.ZERO:
		return
	var info := get_interactable_info(pending_interactable_id)
	if info.is_empty():
		pending_interactable_id = ""
		return
	var stand: Vector2 = info.get("stand_position", Vector2(0.5, 0.8))
	var stand_position := Vector2(stand.x * size.x, stand.y * size.y)
	if player_position.distance_to(stand_position) <= 22.0:
		var completed_id := pending_interactable_id
		pending_interactable_id = ""
		interaction_ready.emit(completed_id)


func _clamp_to_walkable(point: Vector2) -> Vector2:
	return Vector2(
		clampf(point.x, size.x * 0.055, size.x * 0.945),
		clampf(point.y, size.y * 0.14, size.y * 0.91)
	)


func _is_walkable(point: Vector2) -> bool:
	var clamped := _clamp_to_walkable(point)
	if clamped.distance_squared_to(point) > 0.1:
		return false
	var normalized := Vector2(point.x / size.x, point.y / size.y)
	for blocker in FURNITURE_BLOCKERS:
		if blocker.has_point(normalized):
			return false
	return true


func _normalized_rect(rect: Rect2) -> Rect2:
	return Rect2(
		Vector2(rect.position.x * size.x, rect.position.y * size.y),
		Vector2(rect.size.x * size.x, rect.size.y * size.y)
	)


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return

	draw_rect(Rect2(Vector2.ZERO, size), WALL, true)
	draw_rect(Rect2(size.x * 0.035, size.y * 0.12, size.x * 0.93, size.y * 0.83), FLOOR, true)
	draw_rect(Rect2(size.x * 0.035, size.y * 0.12, size.x * 0.93, size.y * 0.83), Color("#a9a99d"), false, 5.0)

	# Windows and wall details.
	for x_ratio in [0.22, 0.48, 0.74]:
		var window_rect := _normalized_rect(Rect2(x_ratio, 0.035, 0.16, 0.075))
		draw_rect(window_rect.grow(5.0), Color("#f4f0e4"), true)
		draw_rect(window_rect, Color("#b9d2d2"), true)
		draw_line(Vector2(window_rect.get_center().x, window_rect.position.y), Vector2(window_rect.get_center().x, window_rect.end.y), Color("#f1f5ef"), 3.0)
		draw_line(Vector2(window_rect.position.x, window_rect.get_center().y), Vector2(window_rect.end.x, window_rect.get_center().y), Color("#f1f5ef"), 3.0)

	# Soft central rug and floor seams.
	draw_rect(_normalized_rect(Rect2(0.36, 0.39, 0.26, 0.37)), FLOOR_LIGHT, true)
	draw_rect(_normalized_rect(Rect2(0.36, 0.39, 0.26, 0.37)), Color("#c2b49f"), false, 2.0)
	for x_ratio in [0.14, 0.31, 0.48, 0.65, 0.82]:
		draw_line(Vector2(size.x * x_ratio, size.y * 0.14), Vector2(size.x * x_ratio, size.y * 0.94), Color("#c9bda9", 0.45), 1.0)

	_draw_sofa()
	_draw_founder_desk()
	_draw_workstation()
	_draw_meeting_table()
	_draw_npc(Vector2(size.x * 0.865, size.y * 0.31), "NADIA", Color("#bd8068"))
	_draw_npc(Vector2(size.x * 0.73, size.y * 0.34), "RAKA", Color("#617b91"))
	_draw_plant(Vector2(size.x * 0.11, size.y * 0.23))
	_draw_plant(Vector2(size.x * 0.90, size.y * 0.80))
	_draw_door()

	# Interactable areas have a subtle ring so touch targets are discoverable.
	for item in INTERACTABLES:
		var bounds: Rect2 = _normalized_rect(item.get("bounds", Rect2()))
		var active := str(item.get("id", "")) == pending_interactable_id
		var ring_color := Color(ACCENT, 0.48) if active else Color(ACCENT, 0.14)
		draw_rect(bounds.grow(4.0), ring_color, false, 2.0)

	_draw_avatar()
	var font := ThemeDB.fallback_font
	if font != null:
		draw_string(font, Vector2(18, size.y - 12), "TAP TO MOVE  ·  TAP AN OBJECT OR PERSON TO INTERACT", HORIZONTAL_ALIGNMENT_LEFT, size.x - 36, 11, MUTED)


func _draw_sofa() -> void:
	var rect := _normalized_rect(Rect2(0.17, 0.30, 0.17, 0.12))
	draw_rect(rect.grow(5.0), Color("#b7a795"), true)
	draw_rect(rect, Color("#6c8a80"), true)
	draw_rect(Rect2(rect.position + Vector2(8, 8), Vector2(rect.size.x * 0.42, rect.size.y - 16.0)), Color("#8da79b"), true)
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.53, 8), Vector2(rect.size.x * 0.42, rect.size.y - 16.0)), Color("#8da79b"), true)
	draw_line(Vector2(rect.position.x + 6, rect.end.y - 5), Vector2(rect.end.x - 6, rect.end.y - 5), Color("#4e6b63"), 3.0)


func _draw_founder_desk() -> void:
	var rect := _normalized_rect(Rect2(0.08, 0.62, 0.22, 0.18))
	draw_rect(rect.grow(5.0), Color("#76553f"), true)
	draw_rect(rect, WOOD, true)
	draw_rect(Rect2(rect.position + Vector2(10, 8), Vector2(rect.size.x - 20, rect.size.y - 16)), WOOD_LIGHT, true)
	draw_rect(_normalized_rect(Rect2(0.145, 0.64, 0.085, 0.055)), Color("#34423f"), true)
	draw_rect(_normalized_rect(Rect2(0.153, 0.646, 0.069, 0.041)), Color("#a9c6c1"), true)
	draw_rect(_normalized_rect(Rect2(0.24, 0.655, 0.025, 0.065)), Color("#e8e4d8"), true)
	_draw_label("FOUNDER DESK", Vector2(size.x * 0.19, size.y * 0.85), 10, INK)


func _draw_workstation() -> void:
	var rect := _normalized_rect(Rect2(0.37, 0.29, 0.15, 0.15))
	draw_rect(rect.grow(4.0), Color("#795941"), true)
	draw_rect(rect, WOOD, true)
	draw_rect(_normalized_rect(Rect2(0.397, 0.305, 0.096, 0.068)), Color("#263a3c"), true)
	draw_rect(_normalized_rect(Rect2(0.404, 0.312, 0.082, 0.054)), Color("#9fc1c0"), true)
	draw_line(Vector2(size.x * 0.445, size.y * 0.374), Vector2(size.x * 0.445, size.y * 0.405), INK, 3.0)
	draw_rect(_normalized_rect(Rect2(0.425, 0.405, 0.04, 0.012)), INK, true)
	_draw_label("PROJECTS", Vector2(size.x * 0.445, size.y * 0.275), 10, INK)


func _draw_meeting_table() -> void:
	var rect := _normalized_rect(Rect2(0.61, 0.51, 0.22, 0.15))
	draw_rect(rect.grow(6.0), Color("#9a8b78"), true)
	draw_rect(rect, WOOD_LIGHT, true)
	draw_rect(rect.grow(-7.0), Color("#c8a17a"), true)
	for offset in [Vector2(0.025, 0.025), Vector2(0.17, 0.025), Vector2(0.025, 0.105), Vector2(0.17, 0.105)]:
		draw_circle(Vector2(rect.position.x + size.x * offset.x, rect.position.y + size.y * offset.y), 7.0, Color("#52645d"))
	_draw_label("MEETING ROOM", Vector2(size.x * 0.72, size.y * 0.70), 10, INK)


func _draw_npc(position: Vector2, label: String, outfit: Color) -> void:
	_draw_round_rect(Rect2(position + Vector2(-10, 22), Vector2(20, 28)), outfit, 7.0)
	draw_circle(position + Vector2(0, 10), 9.0, Color("#d8b49a"))
	draw_arc(position + Vector2(0, 8), 10.0, PI, TAU, 16, Color("#4a3b34"), 4.0)
	_draw_label(label, position + Vector2(0, 62), 9, INK)


func _draw_plant(position: Vector2) -> void:
	draw_rect(Rect2(position + Vector2(-10, 18), Vector2(20, 20)), Color("#a66f4d"), true)
	draw_circle(position + Vector2(-7, 8), 10.0, Color("#668a6b"))
	draw_circle(position + Vector2(6, 2), 12.0, Color("#7da17c"))
	draw_circle(position + Vector2(10, 13), 8.0, Color("#557a61"))


func _draw_door() -> void:
	var rect := _normalized_rect(Rect2(0.02, 0.37, 0.08, 0.22))
	draw_rect(rect, Color("#735c4c"), true)
	draw_rect(rect.grow(-5.0), Color("#b88e68"), true)
	draw_circle(Vector2(rect.end.x - 10, rect.get_center().y), 3.0, Color("#e5d7ae"))
	_draw_label("CITY", Vector2(size.x * 0.06, size.y * 0.62), 9, INK)


func _draw_avatar() -> void:
	var outfit := Color("#315c54")
	var shirt := Color("#f1eee4")
	var hair := Color("#4c3b32")
	match avatar_style_id:
		"creative":
			outfit = Color("#9b654f")
			shirt = Color("#f0dfd3")
			hair = Color("#342f3d")
		"modern":
			outfit = Color("#536a85")
			shirt = Color("#f6f6f1")
			hair = Color("#493a32")

	draw_circle(player_position + Vector2(0, 26), 11.0, Color("#000000", 0.16))
	draw_rect(Rect2(player_position + Vector2(-8, 23), Vector2(6, 15)), Color("#394b56"), true)
	draw_rect(Rect2(player_position + Vector2(2, 23), Vector2(6, 15)), Color("#394b56"), true)
	_draw_round_rect(Rect2(player_position + Vector2(-13, 3), Vector2(26, 25)), outfit, 7.0)
	draw_rect(Rect2(player_position + Vector2(-4, 7), Vector2(8, 17)), shirt, true)
	draw_circle(player_position + Vector2(0, -7), 10.0, Color("#d7b197"))
	draw_arc(player_position + Vector2(0, -9), 10.0, PI, TAU, 18, hair, 5.0)
	draw_circle(player_position + Vector2(-3, -7), 1.0, INK)
	draw_circle(player_position + Vector2(3, -7), 1.0, INK)
	_draw_label(founder_display_name.to_upper(), player_position + Vector2(0, 52), 9, INK)


func _draw_label(value: String, position: Vector2, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	if font != null:
		draw_string(font, position, value, HORIZONTAL_ALIGNMENT_CENTER, 180, font_size, color)


func _draw_round_rect(rect: Rect2, color: Color, radius: float) -> void:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	draw_rect(Rect2(rect.position.x + r, rect.position.y, rect.size.x - r * 2.0, rect.size.y), color, true)
	draw_rect(Rect2(rect.position.x, rect.position.y + r, rect.size.x, rect.size.y - r * 2.0), color, true)
	draw_circle(rect.position + Vector2(r, r), r, color)
	draw_circle(rect.position + Vector2(rect.size.x - r, r), r, color)
	draw_circle(rect.position + Vector2(r, rect.size.y - r), r, color)
	draw_circle(rect.position + Vector2(rect.size.x - r, rect.size.y - r), r, color)
