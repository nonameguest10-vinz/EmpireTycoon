extends Control

signal interaction_ready(interactable_id: String)
signal player_position_changed(normalized_position: Vector2)

# Render the world at a fixed low resolution and scale it with nearest-neighbour
# filtering. This keeps pixel edges crisp on both desktop and Android.
const LOGICAL_SIZE := Vector2i(320, 240)
const VIEW_SIZE := Vector2i(320, 180)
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
		"stand_position": Vector2(0.89, 0.45)
	},
	{
		"id": "business_advisor_npc",
		"label": "Raka · Business Advisor",
		"description": "Raka helps you review the company direction and prepare for client, investor, and partnership conversations. Current business activity is tracked in your company and project screens.",
		"action_label": "Review company",
		"bounds": Rect2(0.69, 0.23, 0.08, 0.20),
		"stand_position": Vector2(0.55, 0.46)
	},
	{
		"id": "city_exit",
		"label": "Office Entrance",
		"description": "Step outside to explore Nova City and inspect the available business locations.",
		"action_label": "Go to Nova City",
		"bounds": Rect2(0.02, 0.37, 0.08, 0.22),
		"stand_position": Vector2(0.15, 0.82)
	}
]

const FURNITURE_BLOCKERS := [
	Rect2(0.08, 0.62, 0.22, 0.18),
	Rect2(0.37, 0.29, 0.15, 0.15),
	Rect2(0.61, 0.51, 0.22, 0.15),
	Rect2(0.17, 0.30, 0.17, 0.12)
]

const PALETTE := {
	"wall": Color("#e5c995"),
	"wall_dark": Color("#bd915e"),
	"floor": Color("#c98d58"),
	"floor_light": Color("#e0ad72"),
	"floor_dark": Color("#a66b43"),
	"wood": Color("#8b5638"),
	"wood_light": Color("#bd8050"),
	"wood_dark": Color("#593a31"),
	"green": Color("#4b8b55"),
	"green_light": Color("#80b96a"),
	"shadow": Color("#4b3b36"),
	"skin": Color("#f1bd91"),
	"ink": Color("#3c3542")
}

var player_position := Vector2.ZERO
var target_position := Vector2.ZERO
var movement_speed := 225.0
var pending_interactable_id := ""
var founder_display_name := "Founder"
var avatar_style_id := "classic"
var employee_count := 0
var _pixel_texture: ImageTexture
var _avatar_texture: ImageTexture
var _animation_clock := 0.0
var _ambient_clock := 0.0
var _animation_frame := 0
var _last_size := Vector2.ZERO


static func get_visual_style() -> String:
	return "original-kairosoft-inspired-pixel-art"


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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(true)
	resized.connect(_on_resized)
	_reset_player_position()
	_render_pixel_world()
	_refresh_avatar_texture()


func _on_resized() -> void:
	if _last_size.x > 0.0 and player_position != Vector2.ZERO:
		var normalized := Vector2(player_position.x / _last_size.x, player_position.y / _last_size.y)
		var target_normalized := Vector2(target_position.x / _last_size.x, target_position.y / _last_size.y)
		player_position = Vector2(normalized.x * size.x, normalized.y * size.y)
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
	_refresh_avatar_texture()
	queue_redraw()


func set_employee_count(count: int) -> void:
	employee_count = clampi(count, 0, 8)
	_render_pixel_world()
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
	_render_pixel_world()
	_try_complete_pending_interaction()
	queue_redraw()
	return true


func _process(delta: float) -> void:
	_animation_clock += delta
	if _animation_clock >= 0.16:
		_animation_clock = 0.0
		_animation_frame = (_animation_frame + 1) % 4
		_refresh_avatar_texture()
		queue_redraw()
	_ambient_clock += delta
	if _ambient_clock >= 0.72:
		_ambient_clock = 0.0
		_render_pixel_world()
		queue_redraw()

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
		if size.x > 0.0 and size.y > 0.0:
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
	_render_pixel_world()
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
		_render_pixel_world()
		interaction_ready.emit(completed_id)


func _clamp_to_walkable(point: Vector2) -> Vector2:
	return Vector2(
		clampf(point.x, size.x * 0.055, size.x * 0.945),
		clampf(point.y, size.y * 0.14, size.y * 0.91)
	)


func _is_walkable(point: Vector2) -> bool:
	if size.x <= 0.0 or size.y <= 0.0:
		return false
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
	if _pixel_texture == null:
		_render_pixel_world()
	if _pixel_texture != null:
		draw_texture_rect(_pixel_texture, Rect2(Vector2.ZERO, size), false)
	if _avatar_texture != null:
		var avatar_position := Vector2(
			player_position.x / size.x * LOGICAL_SIZE.x,
			player_position.y / size.y * LOGICAL_SIZE.y
		)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(size.x / LOGICAL_SIZE.x, size.y / LOGICAL_SIZE.y))
		draw_texture(_avatar_texture, Vector2(avatar_position.x - 16.0, avatar_position.y - 28.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _refresh_avatar_texture() -> void:
	if not is_inside_tree():
		return
	var outfit := Color("#356e68")
	var hair := Color("#45352f")
	if avatar_style_id == "creative":
		outfit = Color("#9b654f")
		hair = Color("#342f3d")
	elif avatar_style_id == "modern":
		outfit = Color("#536a85")
		hair = Color("#493a32")
	var sprite := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	sprite.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_character(sprite, Vector2i(16, 18), outfit, hair, Color("#f0bd95"), _animation_frame)
	_avatar_texture = ImageTexture.create_from_image(sprite)


func _render_pixel_world() -> void:
	if not is_inside_tree():
		return
	var image := Image.create(VIEW_SIZE.x, VIEW_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color("#d4a96d"))

	# Warm office walls, skirting, and a tiled wooden floor.
	_px_rect(image, 0, 0, 320, 46, Color("#e7cb91"))
	_px_rect(image, 0, 0, 320, 5, Color("#8a6949"))
	_px_rect(image, 0, 40, 320, 8, Color("#b67e4f"))
	_px_rect(image, 0, 46, 320, 194, Color("#a66d45"))
	# Diamond floor tiles create the elevated three-quarter room perspective.
	for row in range(0, 15):
		var tile_y := 56 + row * 12
		for column in range(0, 17):
			var tile_x := 10 + column * 20 + (10 if row % 2 == 1 else 0)
			var tile_color := Color("#d9a56d") if (row + column) % 2 == 0 else Color("#c98f5c")
			_draw_floor_diamond(image, tile_x, tile_y, 10, 6, tile_color)

	# Three bright windows and indoor lighting.
	for window_x in [42, 126, 210]:
		_px_rect(image, window_x - 3, 10, 52, 27, Color("#9b704d"))
		_px_rect(image, window_x, 12, 46, 23, Color("#8ed0da"))
		_px_rect(image, window_x + 2, 14, 19, 18, Color("#c6eef0"))
		_px_rect(image, window_x + 23, 14, 21, 18, Color("#79b9cd"))
		_px_rect(image, window_x + 22, 12, 2, 23, Color("#f2e4b9"))
		_px_rect(image, window_x, 22, 46, 2, Color("#f2e4b9"))
	_px_rect(image, 0, 43, 320, 2, Color("#f2d7a0"))

	# Rugs and floor details.
	_px_rect(image, 110, 100, 116, 83, Color("#70524b"))
	_px_rect(image, 114, 104, 108, 75, Color("#e6c887"))
	_px_rect(image, 118, 108, 100, 67, Color("#83a77b"))
	for x in range(122, 216, 12):
		_px_rect(image, x, 112, 2, 59, Color("#71946b", 0.8))

	# Sofa, bookcase and potted plants.
	_px_rect(image, 50, 70, 58, 29, Color("#59433d"))
	_px_rect(image, 53, 67, 52, 25, Color("#648f83"))
	_px_rect(image, 57, 70, 21, 17, Color("#a8c1a0"))
	_px_rect(image, 81, 70, 20, 17, Color("#91af91"))
	_px_rect(image, 51, 90, 56, 5, Color("#3c5f59"))
	_px_rect(image, 259, 49, 43, 45, Color("#684538"))
	_px_rect(image, 263, 53, 35, 7, Color("#bd8754"))
	for shelf_y in [66, 78]:
		_px_rect(image, 263, shelf_y, 35, 3, Color("#bd8754"))
	_px_rect(image, 266, shelf_y - 8, 7, 8, Color("#5b7892"))
	_px_rect(image, 276, shelf_y - 8, 7, 8, Color("#d5b66d"))
	_px_rect(image, 286, shelf_y - 8, 8, 8, Color("#7e9e75"))
	_draw_plant(image, Vector2i(23, 73))
	_draw_plant(image, Vector2i(295, 192))

	# Founder desk, dual-monitor workstation, and meeting table.
	_draw_desk(image, Rect2i(25, 149, 72, 42), true)
	_draw_desk(image, Rect2i(118, 69, 50, 39), false)
	_px_rect(image, 133, 75, 22, 14, Color("#384958"))
	_px_rect(image, 135, 77, 18, 10, Color("#76b8c1"))
	_px_rect(image, 139, 78, 8, 2, Color("#d8eee0"))
	_px_rect(image, 142, 89, 4, 5, Color("#57443b"))
	_px_rect(image, 137, 94, 15, 2, Color("#57443b"))
	_draw_meeting_table(image)

	# Main entrance: door, threshold, and welcome mat.
	_px_rect(image, 8, 169, 25, 43, Color("#624437"))
	_px_rect(image, 11, 172, 19, 37, Color("#b77d4b"))
	_px_rect(image, 14, 176, 13, 27, Color("#d5a268"))
	_px_rect(image, 25, 188, 2, 2, Color("#f5d98f"))
	_px_rect(image, 5, 212, 31, 8, Color("#5e7760"))
	_px_rect(image, 10, 214, 21, 2, Color("#d6c48c"))

	# Recruitment and business advisor characters.
	_draw_character(image, Vector2i(277, 83), Color("#b76d59"), Color("#493b38"), Color("#efbd96"), _animation_frame)
	_draw_character(image, Vector2i(234, 91), Color("#54799c"), Color("#453a32"), Color("#e5b18c"), _animation_frame + 1)
	_px_rect(image, 267, 96, 21, 5, Color("#fff1ce"))
	_px_rect(image, 224, 104, 20, 5, Color("#fff1ce"))

	# A small growing team makes the office feel occupied.
	var staff_positions := [
		Vector2i(92, 123), Vector2i(177, 91), Vector2i(245, 148), Vector2i(105, 207),
		Vector2i(161, 207), Vector2i(205, 207), Vector2i(250, 207), Vector2i(284, 145)
	]
	for index in range(employee_count):
		var staff_position: Vector2i = staff_positions[index]
		_px_rect(image, staff_position.x - 10, staff_position.y - 4, 21, 12, Color("#7d5239"))
		_px_rect(image, staff_position.x - 8, staff_position.y - 6, 17, 9, Color("#d0a06e"))
		_px_rect(image, staff_position.x - 4, staff_position.y - 12, 8, 6, Color("#3d5368"))
		_draw_character(image, staff_position + Vector2i(0, 7 + (_animation_frame % 2)), Color("#648d72") if index % 2 == 0 else Color("#627b9b"), Color("#493a34"), Color("#e8b58e"), _animation_frame + index)

	# Highlight the currently approached item without covering the art.
	if not pending_interactable_id.is_empty():
		var info := get_interactable_info(pending_interactable_id)
		var bounds: Rect2 = info.get("bounds", Rect2())
		var px_rect := Rect2i(
			int(bounds.position.x * LOGICAL_SIZE.x),
			int(bounds.position.y * LOGICAL_SIZE.y),
			int(bounds.size.x * LOGICAL_SIZE.x),
			int(bounds.size.y * LOGICAL_SIZE.y)
		)
		_px_outline(image, px_rect, Color("#ffe38a"))

	_pixel_texture = ImageTexture.create_from_image(image)


func _draw_floor_diamond(image: Image, center_x: int, center_y: int, half_width: int, half_height: int, color: Color) -> void:
	for row in range(-half_height, half_height + 1):
		var width_ratio := 1.0 - absf(float(row) / float(half_height))
		var row_width := maxi(1, int(round(float(half_width) * width_ratio)))
		_px_rect(image, center_x - row_width, center_y + row, row_width * 2 + 1, 1, color)
	if half_height > 0:
		_px_rect(image, center_x - half_width + 1, center_y + half_height, half_width * 2 - 1, 1, Color("#9d6949", 0.65))


func _draw_desk(image: Image, rect: Rect2i, founder_desk: bool) -> void:
	_px_rect(image, rect.position.x - 2, rect.position.y + rect.size.y - 5, rect.size.x + 4, 8, Color("#594034"))
	_px_rect(image, rect.position.x, rect.position.y, rect.size.x, rect.size.y - 6, Color("#704630"))
	_px_rect(image, rect.position.x + 3, rect.position.y + 3, rect.size.x - 6, rect.size.y - 12, Color("#c18a55"))
	_px_rect(image, rect.position.x + 5, rect.position.y + 4, rect.size.x - 10, 2, Color("#e0ae70"))
	if founder_desk:
		_px_rect(image, rect.position.x + 17, rect.position.y + 6, 27, 17, Color("#3b4a50"))
		_px_rect(image, rect.position.x + 19, rect.position.y + 8, 23, 13, Color("#7bc3c2"))
		_px_rect(image, rect.position.x + 22, rect.position.y + 10, 12, 2, Color("#d6f0da"))
		_px_rect(image, rect.position.x + 48, rect.position.y + 7, 11, 14, Color("#e9d8b0"))
		_px_rect(image, rect.position.x + 50, rect.position.y + 9, 7, 8, Color("#7c9c7a"))
	else:
		_px_rect(image, rect.position.x + 14, rect.position.y + 5, 20, 14, Color("#3b4a50"))
		_px_rect(image, rect.position.x + 16, rect.position.y + 7, 16, 10, Color("#7bc3c2"))
	_px_rect(image, rect.position.x + 8, rect.position.y + rect.size.y - 8, 4, 8, Color("#624331"))
	_px_rect(image, rect.position.x + rect.size.x - 12, rect.position.y + rect.size.y - 8, 4, 8, Color("#624331"))


func _draw_meeting_table(image: Image) -> void:
	_px_rect(image, 196, 125, 72, 37, Color("#6a4936"))
	_px_rect(image, 199, 121, 66, 35, Color("#9d6840"))
	_px_rect(image, 203, 125, 58, 26, Color("#d4a16a"))
	_px_rect(image, 203, 125, 58, 3, Color("#ebbd81"))
	for chair in [Vector2i(202, 116), Vector2i(248, 116), Vector2i(202, 157), Vector2i(248, 157)]:
		_px_rect(image, chair.x, chair.y, 12, 7, Color("#536c58"))
		_px_rect(image, chair.x + 2, chair.y + 1, 8, 4, Color("#83a47a"))
	_px_rect(image, 225, 132, 8, 5, Color("#f5e9c5"))
	_px_rect(image, 236, 132, 8, 5, Color("#6e9cba"))


func _draw_plant(image: Image, position: Vector2i) -> void:
	_px_rect(image, position.x - 6, position.y + 6, 13, 9, Color("#a76b43"))
	_px_rect(image, position.x - 5, position.y + 7, 11, 2, Color("#d6955b"))
	_px_rect(image, position.x - 10, position.y - 4, 9, 11, Color("#4c8c54"))
	_px_rect(image, position.x - 4, position.y - 11, 10, 15, Color("#6cab5e"))
	_px_rect(image, position.x + 3, position.y - 5, 8, 10, Color("#3e774b"))
	_px_rect(image, position.x - 1, position.y - 8, 3, 3, Color("#a4ce71"))


func _draw_character(image: Image, center: Vector2i, shirt: Color, hair: Color, skin: Color, frame: int) -> void:
	# Shadow, two animated feet, body, arms, head, fringe, and a tiny highlight.
	_px_rect(image, center.x - 8, center.y + 9, 16, 4, Color("#59463e", 0.45))
	var step := frame % 2
	_px_rect(image, center.x - 5 + step, center.y + 5, 4, 6, Color("#423b3d"))
	_px_rect(image, center.x + 1 - step, center.y + 5, 4, 6, Color("#423b3d"))
	_px_rect(image, center.x - 6, center.y - 3, 12, 11, shirt)
	_px_rect(image, center.x - 8, center.y - 1, 3, 8, shirt.darkened(0.12))
	_px_rect(image, center.x + 5, center.y - 1, 3, 8, shirt.darkened(0.12))
	_px_rect(image, center.x - 4, center.y - 12, 8, 9, skin)
	_px_rect(image, center.x - 5, center.y - 14, 10, 5, hair)
	_px_rect(image, center.x - 6, center.y - 11, 3, 5, hair)
	_px_rect(image, center.x + 3, center.y - 11, 3, 5, hair)
	_px_rect(image, center.x - 2, center.y - 8, 1, 1, Color("#453c3a"))
	_px_rect(image, center.x + 2, center.y - 8, 1, 1, Color("#453c3a"))
	_px_rect(image, center.x - 2, center.y - 2, 4, 2, Color("#e9d7a1"))


func _px_rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	var scale_y := float(VIEW_SIZE.y) / float(LOGICAL_SIZE.y) if image.get_width() == VIEW_SIZE.x and image.get_height() == VIEW_SIZE.y else 1.0
	var scaled_y := int(round(float(y) * scale_y))
	var scaled_height := maxi(1, int(round(float(height) * scale_y)))
	var left := clampi(x, 0, image.get_width())
	var top := clampi(scaled_y, 0, image.get_height())
	var right := clampi(x + width, 0, image.get_width())
	var bottom := clampi(scaled_y + scaled_height, 0, image.get_height())
	if right > left and bottom > top:
		image.fill_rect(Rect2i(left, top, right - left, bottom - top), color)


func _px_outline(image: Image, rect: Rect2i, color: Color) -> void:
	_px_rect(image, rect.position.x, rect.position.y, rect.size.x, 2, color)
	_px_rect(image, rect.position.x, rect.end.y - 2, rect.size.x, 2, color)
	_px_rect(image, rect.position.x, rect.position.y, 2, rect.size.y, color)
	_px_rect(image, rect.end.x - 2, rect.position.y, 2, rect.size.y, color)
