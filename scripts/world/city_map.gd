extends Control

signal property_selected(property_id: String)

const BACKGROUND := Color("#e8eee8")
const ROAD := Color("#c7cfcb")
const ROAD_LINE := Color("#f5f1df")
const TEXT_COLOR := Color("#43534d")
const PLAYER_COLOR := Color("#315c54")

const LEGACY_PROPERTY_VISUALS := [
	{"id": "cedar_shop", "label": "CEDAR SHOP", "x": 0.20, "y": 0.29, "color": Color("#d5b99b")},
	{"id": "midtown_corner", "label": "MIDTOWN", "x": 0.54, "y": 0.24, "color": Color("#b8c7d8")},
	{"id": "riverside_foodlot", "label": "RIVERSIDE", "x": 0.79, "y": 0.69, "color": Color("#c8b7d8")}
]

const STARTUP_OFFICE_VISUALS := [
	{"id": "nova_coworking", "label": "NOVA HUB", "x": 0.20, "y": 0.29, "color": Color("#b8c7d8")},
	{"id": "midtown_office_suite", "label": "MIDTOWN", "x": 0.54, "y": 0.24, "color": Color("#d5b99b")},
	{"id": "tech_park_loft", "label": "TECH PARK", "x": 0.79, "y": 0.69, "color": Color("#c8b7d8")}
]

var selected_property_id := ""
var startup_mode := false
var property_visuals: Array = []
var player_position := Vector2.ZERO
var target_position := Vector2.ZERO
var movement_speed := 245.0


func _ready() -> void:
	property_visuals = STARTUP_OFFICE_VISUALS if startup_mode else LEGACY_PROPERTY_VISUALS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	resized.connect(_on_resized)
	_reset_player_position()


func _on_resized() -> void:
	if player_position == Vector2.ZERO:
		_reset_player_position()
	queue_redraw()


func _reset_player_position() -> void:
	player_position = size * Vector2(0.43, 0.54)
	target_position = player_position
	queue_redraw()


func set_selected_property(property_id: String) -> void:
	selected_property_id = property_id
	queue_redraw()


func set_startup_mode(enabled: bool) -> void:
	startup_mode = enabled
	property_visuals = STARTUP_OFFICE_VISUALS if startup_mode else LEGACY_PROPERTY_VISUALS
	queue_redraw()


func _process(delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard_direction.length_squared() > 0.01:
		target_position = player_position + keyboard_direction.normalized() * movement_speed * delta * 2.0

	var previous_position := player_position
	player_position = player_position.move_toward(target_position, movement_speed * delta)
	if previous_position.distance_squared_to(player_position) > 0.01:
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)
		accept_event()


func _handle_tap(point: Vector2) -> void:
	for visual in property_visuals:
		var property_rect := _property_rect(visual)
		if property_rect.has_point(point):
			selected_property_id = str(visual["id"])
			var center := property_rect.get_center()
			target_position = Vector2(center.x, minf(property_rect.end.y + 30.0, size.y - 28.0))
			property_selected.emit(selected_property_id)
			queue_redraw()
			return

	target_position = Vector2(
		clampf(point.x, 24.0, maxf(24.0, size.x - 24.0)),
		clampf(point.y, 24.0, maxf(24.0, size.y - 24.0))
	)


func _property_rect(visual: Dictionary) -> Rect2:
	var center := Vector2(size.x * float(visual["x"]), size.y * float(visual["y"]))
	var building_size := Vector2(142.0, 88.0)
	return Rect2(center - building_size * 0.5, building_size)


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return

	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND, true)

	# District blocks and green spaces.
	draw_rect(Rect2(Vector2(12, 12), Vector2(size.x * 0.39, size.y * 0.33)), Color("#dce8dc"), true)
	draw_rect(Rect2(Vector2(size.x * 0.61, 12), Vector2(size.x * 0.37, size.y * 0.34)), Color("#e4e8df"), true)
	draw_rect(Rect2(Vector2(12, size.y * 0.65), Vector2(size.x * 0.40, size.y * 0.32)), Color("#e1e9df"), true)
	draw_rect(Rect2(Vector2(size.x * 0.62, size.y * 0.64), Vector2(size.x * 0.36, size.y * 0.33)), Color("#e8e1ec"), true)

	# Main roads.
	draw_rect(Rect2(0, size.y * 0.47, size.x, size.y * 0.105), ROAD, true)
	draw_rect(Rect2(size.x * 0.43, 0, size.x * 0.085, size.y), ROAD, true)
	for x in range(12, int(size.x), 42):
		draw_line(Vector2(x, size.y * 0.522), Vector2(x + 20, size.y * 0.522), ROAD_LINE, 2.0)
	for y in range(10, int(size.y), 42):
		draw_line(Vector2(size.x * 0.472, y), Vector2(size.x * 0.472, y + 20), ROAD_LINE, 2.0)

	# Smaller streets and blocks.
	draw_rect(Rect2(size.x * 0.12, size.y * 0.39, size.x * 0.22, 8), ROAD, true)
	draw_rect(Rect2(size.x * 0.68, size.y * 0.35, size.x * 0.22, 8), ROAD, true)
	draw_rect(Rect2(size.x * 0.27, size.y * 0.73, 8, size.y * 0.20), ROAD, true)
	draw_rect(Rect2(size.x * 0.71, size.y * 0.73, 8, size.y * 0.20), ROAD, true)

	var font := ThemeDB.fallback_font
	if font != null:
		draw_string(font, Vector2(24, 36), "RESIDENTIAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TEXT_COLOR)
		draw_string(font, Vector2(size.x * 0.63, 36), "DOWNTOWN", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TEXT_COLOR)
		draw_string(font, Vector2(24, size.y - 20), "COMMERCIAL DISTRICT", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TEXT_COLOR)
		draw_string(font, Vector2(size.x * 0.64, size.y - 20), "RIVERSIDE", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TEXT_COLOR)

	# Trees and small city details.
	for point in [
		Vector2(size.x * 0.11, size.y * 0.17),
		Vector2(size.x * 0.34, size.y * 0.18),
		Vector2(size.x * 0.69, size.y * 0.17),
		Vector2(size.x * 0.88, size.y * 0.31),
		Vector2(size.x * 0.12, size.y * 0.82),
		Vector2(size.x * 0.59, size.y * 0.82),
		Vector2(size.x * 0.91, size.y * 0.84)
	]:
		draw_circle(point, 11.0, Color("#8eb29a"))
		draw_circle(point + Vector2(-3, -3), 4.0, Color("#b4cbb5"))

	for visual in property_visuals:
		_draw_property(visual, font)

	# Player destination marker and avatar.
	draw_circle(target_position, 8.0, Color(PLAYER_COLOR, 0.20))
	draw_arc(target_position, 12.0, 0.0, TAU, 24, Color(PLAYER_COLOR, 0.55), 2.0)
	draw_circle(player_position, 13.0, Color("#ffffff"))
	draw_circle(player_position, 9.0, PLAYER_COLOR)
	if font != null:
		draw_string(font, player_position + Vector2(-13, 30), "YOU", HORIZONTAL_ALIGNMENT_CENTER, 28, 10, TEXT_COLOR)


func _draw_property(visual: Dictionary, font: Font) -> void:
	var property_id := str(visual["id"])
	var building_rect := _property_rect(visual)
	var is_selected := property_id == selected_property_id
	var building_color: Color = visual["color"]
	draw_rect(building_rect.grow(5.0), Color("#ffffff"), true)
	draw_rect(building_rect, building_color, true)
	draw_rect(building_rect, PLAYER_COLOR if is_selected else Color("#8b9890"), false, 3.0 if is_selected else 1.5)
	draw_rect(
		Rect2(building_rect.position + Vector2(12, 12), Vector2(24, 18)),
		Color("#f5f0e4"),
		true
	)
	draw_rect(
		Rect2(building_rect.position + Vector2(47, 12), Vector2(24, 18)),
		Color("#f5f0e4"),
		true
	)
	draw_rect(
		Rect2(building_rect.position + Vector2(89, 12), Vector2(24, 18)),
		Color("#f5f0e4"),
		true
	)
	if font != null:
		draw_string(font, building_rect.position + Vector2(8, 72), str(visual["label"]), HORIZONTAL_ALIGNMENT_CENTER, building_rect.size.x - 16, 11, TEXT_COLOR)
