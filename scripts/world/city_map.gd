extends Control

signal property_selected(property_id: String)

const LOGICAL_SIZE := Vector2i(320, 240)
const VIEW_SIZE := Vector2i(320, 180)
const TEXT_COLOR := Color("#3b4a3e")
const PLAYER_COLOR := Color("#386d58")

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
var movement_speed := 225.0
var _pixel_texture: ImageTexture
var _avatar_texture: ImageTexture
var _animation_clock := 0.0
var _ambient_clock := 0.0
var _animation_frame := 0
var _traffic_offset := 0.0
var _last_size := Vector2.ZERO


static func get_visual_style() -> String:
	return "original-kairosoft-inspired-pixel-art"


func _ready() -> void:
	property_visuals = STARTUP_OFFICE_VISUALS if startup_mode else LEGACY_PROPERTY_VISUALS
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(true)
	resized.connect(_on_resized)
	_reset_player_position()
	_render_pixel_city()
	_refresh_avatar_texture()


func _on_resized() -> void:
	if _last_size.x > 0.0 and player_position != Vector2.ZERO:
		var normalized_player := Vector2(player_position.x / _last_size.x, player_position.y / _last_size.y)
		var normalized_target := Vector2(target_position.x / _last_size.x, target_position.y / _last_size.y)
		player_position = Vector2(normalized_player.x * size.x, normalized_player.y * size.y)
		target_position = Vector2(normalized_target.x * size.x, normalized_target.y * size.y)
	else:
		_reset_player_position()
	_last_size = size
	queue_redraw()


func _reset_player_position() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	player_position = size * Vector2(0.43, 0.54)
	target_position = player_position
	_last_size = size
	queue_redraw()


func set_selected_property(property_id: String) -> void:
	selected_property_id = property_id
	_render_pixel_city()
	queue_redraw()


func set_startup_mode(enabled: bool) -> void:
	startup_mode = enabled
	property_visuals = STARTUP_OFFICE_VISUALS if startup_mode else LEGACY_PROPERTY_VISUALS
	_render_pixel_city()
	queue_redraw()


func _process(delta: float) -> void:
	_animation_clock += delta
	_ambient_clock += delta
	_traffic_offset = fmod(_traffic_offset + delta * 22.0, float(VIEW_SIZE.x + 48))
	if _animation_clock >= 0.16:
		_animation_clock = 0.0
		_animation_frame = (_animation_frame + 1) % 4
		_refresh_avatar_texture()
		queue_redraw()
	if _ambient_clock >= 0.72:
		_ambient_clock = 0.0
		_render_pixel_city()
		queue_redraw()

	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard_direction.length_squared() > 0.01:
		target_position = _clamp_to_walkable(player_position + keyboard_direction.normalized() * movement_speed * delta * 2.0)

	var previous_position := player_position
	var desired := player_position.move_toward(target_position, movement_speed * delta)
	var candidate_x := Vector2(desired.x, player_position.y)
	if _is_walkable(candidate_x):
		player_position.x = candidate_x.x
	var candidate_y := Vector2(player_position.x, desired.y)
	if _is_walkable(candidate_y):
		player_position.y = candidate_y.y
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
			target_position = _clamp_to_walkable(Vector2(center.x, minf(property_rect.end.y + 30.0, size.y - 28.0)))
			property_selected.emit(selected_property_id)
			queue_redraw()
			return

	target_position = _clamp_to_walkable(point)
	queue_redraw()


func _clamp_to_walkable(point: Vector2) -> Vector2:
	return Vector2(
		clampf(point.x, 22.0, maxf(22.0, size.x - 22.0)),
		clampf(point.y, 22.0, maxf(22.0, size.y - 22.0))
	)


func _is_walkable(point: Vector2) -> bool:
	var clamped := _clamp_to_walkable(point)
	if clamped.distance_squared_to(point) > 0.1:
		return false
	for visual in property_visuals:
		var center := Vector2(size.x * float(visual["x"]), size.y * float(visual["y"]))
		var building_blocker := Rect2(center - Vector2(38.0, 27.0), Vector2(76.0, 54.0))
		if building_blocker.has_point(point):
			return false
	return true


func _property_rect(visual: Dictionary) -> Rect2:
	var center := Vector2(size.x * float(visual["x"]), size.y * float(visual["y"]))
	# Generous touch targets for mobile; actual art remains compact and pixel-sized.
	var building_size := Vector2(142.0, 88.0)
	return Rect2(center - building_size * 0.5, building_size)


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	if _pixel_texture == null:
		_render_pixel_city()
	if _pixel_texture != null:
		draw_texture_rect(_pixel_texture, Rect2(Vector2.ZERO, size), false)
	var player_pixel := Vector2(
		player_position.x / size.x * LOGICAL_SIZE.x,
		player_position.y / size.y * LOGICAL_SIZE.y
	)
	var target_pixel := Vector2(
		target_position.x / size.x * LOGICAL_SIZE.x,
		target_position.y / size.y * LOGICAL_SIZE.y
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(size.x / LOGICAL_SIZE.x, size.y / LOGICAL_SIZE.y))
	draw_rect(Rect2(Vector2(target_pixel.x - 3.0, target_pixel.y + 8.0), Vector2(7.0, 2.0)), Color("#4e604b", 0.45), true)
	if _avatar_texture != null:
		draw_texture(_avatar_texture, Vector2(player_pixel.x - 16.0, player_pixel.y - 25.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _refresh_avatar_texture() -> void:
	if not is_inside_tree():
		return
	var sprite := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	sprite.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_pedestrian(sprite, Vector2i(16, 17), Color("#356e68"), _animation_frame, true)
	_avatar_texture = ImageTexture.create_from_image(sprite)


func _render_pixel_city() -> void:
	if not is_inside_tree():
		return
	var image := Image.create(VIEW_SIZE.x, VIEW_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color("#a9c98e"))

	# Grass blocks, gardens and sidewalks.
	_px_rect(image, 0, 0, 320, 240, Color("#8fbd78"))
	_px_rect(image, 0, 0, 320, 106, Color("#9bc783"))
	_px_rect(image, 0, 150, 320, 90, Color("#8bb875"))
	for y in range(0, 240, 16):
		for x in range(0, 320, 20):
			if ((x / 20 + y / 16) % 3) == 0:
				_px_rect(image, x + 3, y + 4, 4, 2, Color("#a7cf86", 0.6))

	# Roads form the central city crossing with cream lane markings.
	_px_rect(image, 0, 108, 320, 39, Color("#888d8b"))
	_px_rect(image, 0, 105, 320, 3, Color("#d2c7a5"))
	_px_rect(image, 0, 147, 320, 3, Color("#d2c7a5"))
	_px_rect(image, 137, 0, 33, 240, Color("#888d8b"))
	_px_rect(image, 134, 0, 3, 240, Color("#d2c7a5"))
	_px_rect(image, 170, 0, 3, 240, Color("#d2c7a5"))
	for x in range(7, 320, 30):
		_px_rect(image, x, 125, 16, 2, Color("#f2e5bd"))
	for y in range(7, 240, 30):
		_px_rect(image, 152, y, 2, 15, Color("#f2e5bd"))

	# Block paths, small parking lots and paved pedestrian areas.
	_px_rect(image, 16, 97, 100, 6, Color("#c9ba97"))
	_px_rect(image, 190, 94, 115, 6, Color("#c9ba97"))
	_px_rect(image, 20, 151, 84, 6, Color("#c9ba97"))
	_px_rect(image, 192, 151, 112, 6, Color("#c9ba97"))
	_px_rect(image, 18, 18, 92, 5, Color("#c8b996"))
	_px_rect(image, 194, 18, 100, 5, Color("#c8b996"))

	# Parks, hedges, flower beds and trees provide a lively city-block rhythm.
	for point in [
		Vector2i(18, 29), Vector2i(105, 29), Vector2i(23, 83), Vector2i(108, 85),
		Vector2i(202, 28), Vector2i(299, 29), Vector2i(203, 82), Vector2i(297, 81),
		Vector2i(20, 178), Vector2i(102, 178), Vector2i(205, 185), Vector2i(299, 211),
		Vector2i(76, 218), Vector2i(243, 223)
	]:
		_draw_tree(image, point)
	_px_rect(image, 32, 28, 60, 5, Color("#639d5b"))
	_px_rect(image, 216, 28, 58, 5, Color("#639d5b"))
	_px_rect(image, 31, 182, 53, 5, Color("#639d5b"))
	_px_rect(image, 212, 186, 68, 5, Color("#639d5b"))

	# Build distinct storefront and office silhouettes around the street grid.
	for visual in property_visuals:
		_draw_property(image, visual)

	# Moving cars on the road and pedestrians make the district feel inhabited.
	var car_x := int(_traffic_offset) - 30
	_draw_car(image, car_x, 116, Color("#e8d16e"))
	_draw_car(image, int(fmod(_traffic_offset + 170.0, 368.0)) - 24, 137, Color("#d97967"))
	_draw_pedestrian(image, Vector2i(118 + (_animation_frame % 4) * 2, 161), Color("#a76b55"), _animation_frame)
	_draw_pedestrian(image, Vector2i(188 - (_animation_frame % 4) * 2, 88), Color("#597a9d"), _animation_frame + 1)

	_pixel_texture = ImageTexture.create_from_image(image)


func _draw_property(image: Image, visual: Dictionary) -> void:
	var center := Vector2i(
		int(round(float(visual["x"]) * LOGICAL_SIZE.x)),
		int(round(float(visual["y"]) * LOGICAL_SIZE.y))
	)
	var property_id := str(visual["id"])
	var is_selected := property_id == selected_property_id
	var building_color: Color = visual["color"]

	# Building shadow, pavement and small planted entrance.
	_px_rect(image, center.x - 34, center.y + 16, 70, 7, Color("#52664d", 0.45))
	_px_rect(image, center.x - 38, center.y + 17, 76, 7, Color("#c8b996"))
	_px_rect(image, center.x - 29, center.y + 10, 8, 8, Color("#4b8a56"))
	_px_rect(image, center.x + 23, center.y + 10, 8, 8, Color("#4b8a56"))

	# Pixel-art building wall with a stepped roof and a darker side face.
	_px_rect(image, center.x - 30, center.y - 23, 62, 39, Color("#715343"))
	_px_rect(image, center.x - 33, center.y - 28, 66, 8, Color("#5d473c"))
	_px_rect(image, center.x - 30, center.y - 22, 59, 29, building_color)
	_px_rect(image, center.x + 20, center.y - 20, 9, 27, building_color.darkened(0.24))
	_px_rect(image, center.x - 33, center.y - 29, 66, 5, Color("#f0d28d"))
	_px_rect(image, center.x - 28, center.y - 17, 56, 4, Color("#fff0c4"))

	# Windows and the entrance, with slight variation by building type.
	for window_x in [center.x - 23, center.x - 6, center.x + 11]:
		_px_rect(image, window_x, center.y - 9, 11, 12, Color("#416b78"))
		_px_rect(image, window_x + 2, center.y - 7, 3, 7, Color("#b5e1d4"))
		_px_rect(image, window_x + 7, center.y - 7, 2, 7, Color("#7eb5bb"))
	_px_rect(image, center.x - 4, center.y - 1, 10, 16, Color("#704633"))
	_px_rect(image, center.x - 2, center.y + 1, 6, 12, Color("#d5a56c"))
	_px_rect(image, center.x + 2, center.y + 7, 1, 1, Color("#f4e2a8"))

	if property_id.find("nova") >= 0 or property_id.find("cedar") >= 0:
		# Coworking/storefront: striped awning.
		_px_rect(image, center.x - 34, center.y - 13, 68, 7, Color("#f2e6c6"))
		for stripe_x in range(center.x - 32, center.x + 31, 12):
			_px_rect(image, stripe_x, center.y - 13, 6, 7, Color("#6e9db0"))
	elif property_id.find("tech") >= 0 or property_id.find("riverside") >= 0:
		# Loft/industrial building: broad steel roof and clerestory windows.
		_px_rect(image, center.x - 31, center.y - 29, 64, 7, Color("#597a87"))
		_px_rect(image, center.x - 24, center.y - 25, 48, 3, Color("#b8d7d4"))
	else:
		# Midtown office: extra floor, lit windows and rooftop sign.
		_px_rect(image, center.x - 25, center.y - 39, 50, 13, Color("#8c9f9e"))
		_px_rect(image, center.x - 21, center.y - 36, 42, 8, Color("#476d7d"))
		for window_x in [center.x - 16, center.x - 4, center.x + 8]:
			_px_rect(image, window_x, center.y - 35, 5, 5, Color("#d7e6b2"))
		_px_rect(image, center.x - 13, center.y - 48, 26, 7, Color("#f2d98e"))

	if is_selected:
		_px_outline(image, Rect2i(center.x - 39, center.y - 51, 78, 75), Color("#fff0a0"))


func _draw_tree(image: Image, point: Vector2i) -> void:
	_px_rect(image, point.x - 3, point.y + 3, 7, 11, Color("#75533c"))
	_px_rect(image, point.x - 9, point.y - 7, 18, 13, Color("#447f4d"))
	_px_rect(image, point.x - 6, point.y - 12, 13, 10, Color("#5c9b59"))
	_px_rect(image, point.x - 3, point.y - 10, 5, 4, Color("#a5cd70"))
	_px_rect(image, point.x + 4, point.y - 4, 5, 5, Color("#78af60"))


func _draw_car(image: Image, x: int, y: int, car_color: Color) -> void:
	_px_rect(image, x + 2, y + 8, 25, 3, Color("#4b4b4c"))
	_px_rect(image, x, y + 3, 29, 8, car_color.darkened(0.24))
	_px_rect(image, x + 3, y, 23, 8, car_color)
	_px_rect(image, x + 7, y + 1, 7, 5, Color("#a9d5d4"))
	_px_rect(image, x + 16, y + 1, 8, 5, Color("#a9d5d4"))
	_px_rect(image, x + 3, y + 10, 6, 3, Color("#393c40"))
	_px_rect(image, x + 20, y + 10, 6, 3, Color("#393c40"))


func _draw_pedestrian(image: Image, center: Vector2i, shirt: Color, frame: int, founder: bool = false) -> void:
	_px_rect(image, center.x - 7, center.y + 8, 14, 3, Color("#4c6047", 0.38))
	var step := frame % 2
	_px_rect(image, center.x - 4 + step, center.y + 3, 3, 6, Color("#454047"))
	_px_rect(image, center.x + 1 - step, center.y + 3, 3, 6, Color("#454047"))
	_px_rect(image, center.x - 5, center.y - 5, 10, 10, shirt)
	_px_rect(image, center.x - 7, center.y - 3, 3, 7, shirt.darkened(0.15))
	_px_rect(image, center.x + 5, center.y - 3, 3, 7, shirt.darkened(0.15))
	_px_rect(image, center.x - 4, center.y - 13, 8, 8, Color("#efbd94"))
	_px_rect(image, center.x - 5, center.y - 15, 10, 5, Color("#453832"))
	_px_rect(image, center.x - 5, center.y - 11, 2, 5, Color("#453832"))
	_px_rect(image, center.x + 3, center.y - 11, 2, 5, Color("#453832"))
	if founder:
		_px_rect(image, center.x - 2, center.y - 3, 4, 2, Color("#e8d59d"))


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
