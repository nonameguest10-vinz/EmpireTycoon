extends Control

const COLOR_BACKGROUND := Color("#f4f1ea")
const COLOR_PANEL := Color("#fffdf8")
const COLOR_TEXT := Color("#263238")
const COLOR_MUTED := Color("#718096")
const COLOR_ACCENT := Color("#315c54")
const COLOR_ACCENT_DARK := Color("#24463f")
const COLOR_BORDER := Color("#e3ded3")

var day_label: Label
var cash_label: Label
var profile_name_input: LineEdit
var gender_option: OptionButton
var business_status_label: Label
var business_stats_label: Label
var result_label: Label
var start_business_button: Button
var advance_day_button: Button


func _ready() -> void:
	_build_interface()
	GameState.state_changed.connect(_refresh_dashboard)
	_refresh_dashboard()


func _build_interface() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 16)
	root.add_theme_stylebox_override("panel", _panel_style(COLOR_BACKGROUND, 0))
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root.add_child(header)

	var brand := _make_label("EMPIRE TYCOON", 25, COLOR_TEXT, true)
	header.add_child(brand)
	header.add_spacer(false)

	day_label = _make_label("DAY 01", 17, COLOR_MUTED, true)
	header.add_child(day_label)
	cash_label = _make_label("Rp 25.000.000", 19, COLOR_ACCENT, true)
	header.add_child(cash_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)

	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size = Vector2(210, 0)
	sidebar.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, 1))
	body.add_child(sidebar)

	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 10)
	sidebar.add_child(nav)
	nav.add_child(_make_label("MANAGEMENT", 12, COLOR_MUTED, true))
	_add_nav_item(nav, "Dashboard", true)
	_add_nav_item(nav, "City", false)
	_add_nav_item(nav, "Business", false)
	_add_nav_item(nav, "Employees", false)
	_add_nav_item(nav, "Finance", false)
	_add_nav_item(nav, "Career", false)
	nav.add_spacer(false)
	nav.add_child(_make_label("Prototype 0.1.0", 11, COLOR_MUTED, false))

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	body.add_child(content)

	content.add_child(_make_label("Build your first venture", 29, COLOR_TEXT, true))
	content.add_child(_make_label(
		"Start with a small business, learn the market, and grow your company one day at a time.",
		14, COLOR_MUTED, false
	))

	var profile_panel := _make_panel()
	content.add_child(profile_panel)
	var profile_box := VBoxContainer.new()
	profile_box.add_theme_constant_override("separation", 9)
	profile_panel.add_child(profile_box)
	profile_box.add_child(_make_label("YOUR BUSINESS PROFILE", 12, COLOR_ACCENT, true))
	var profile_row := HBoxContainer.new()
	profile_row.add_theme_constant_override("separation", 10)
	profile_box.add_child(profile_row)

	profile_name_input = LineEdit.new()
	profile_name_input.placeholder_text = "Owner name"
	profile_name_input.text = GameState.player_name
	profile_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile_name_input.custom_minimum_size.y = 44
	profile_row.add_child(profile_name_input)

	gender_option = OptionButton.new()
	gender_option.custom_minimum_size = Vector2(150, 44)
	gender_option.add_item("Not set")
	gender_option.add_item("Male")
	gender_option.add_item("Female")
	match GameState.player_gender:
		"Male":
			gender_option.select(1)
		"Female":
			gender_option.select(2)
		_:
			gender_option.select(0)
	profile_row.add_child(gender_option)

	var profile_button := _make_button("Save profile", false)
	profile_button.pressed.connect(_on_save_profile_pressed)
	profile_box.add_child(profile_button)

	var business_panel := _make_panel()
	content.add_child(business_panel)
	var business_box := VBoxContainer.new()
	business_box.add_theme_constant_override("separation", 10)
	business_panel.add_child(business_box)
	business_box.add_child(_make_label("BUSINESS OVERVIEW", 12, COLOR_ACCENT, true))
	business_status_label = _make_label("No active business yet", 21, COLOR_TEXT, true)
	business_box.add_child(business_status_label)
	business_stats_label = _make_label(
		"Starting capital: Rp 25.000.000\nFirst business setup: Rp 8.000.000",
		14, COLOR_MUTED, false
	)
	business_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	business_box.add_child(business_stats_label)

	start_business_button = _make_button("Open a restaurant  ·  Rp 8.000.000", true)
	start_business_button.pressed.connect(_on_start_business_pressed)
	business_box.add_child(start_business_button)

	var operations_panel := _make_panel()
	content.add_child(operations_panel)
	var operations_box := VBoxContainer.new()
	operations_box.add_theme_constant_override("separation", 10)
	operations_panel.add_child(operations_box)
	operations_box.add_child(_make_label("DAILY OPERATIONS", 12, COLOR_ACCENT, true))
	result_label = _make_label(
		"Your business has not opened yet. Start a business to begin the daily simulation.",
		14, COLOR_MUTED, false
	)
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	operations_box.add_child(result_label)
	advance_day_button = _make_button("Advance one day", true)
	advance_day_button.disabled = true
	advance_day_button.pressed.connect(_on_advance_day_pressed)
	operations_box.add_child(advance_day_button)

	content.add_spacer(false)
	content.add_child(_make_label(
		"Early prototype: business simulation and local save/load foundation. More city and industry systems will follow.",
		11, COLOR_MUTED, false
	))


func _add_nav_item(parent: VBoxContainer, title: String, active: bool) -> void:
	var button := Button.new()
	button.text = title
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 42
	button.disabled = not active
	button.add_theme_color_override("font_color", COLOR_ACCENT if active else COLOR_MUTED)
	button.add_theme_stylebox_override("normal", _panel_style(
		Color("#e7eee9") if active else COLOR_PANEL, 8
	))
	button.add_theme_stylebox_override("disabled", _panel_style(COLOR_PANEL, 8))
	parent.add_child(button)


func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, 14))
	return panel


func _panel_style(background: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = COLOR_BORDER
	style.set_border_width_all(1 if radius > 0 else 0)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	return style


func _make_label(value: String, size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	return label


func _make_button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 46
	button.add_theme_stylebox_override(
		"normal",
		_panel_style(COLOR_ACCENT if primary else Color("#e7eee9"), 10)
	)
	button.add_theme_stylebox_override(
		"hover",
		_panel_style(COLOR_ACCENT_DARK if primary else Color("#dce7e0"), 10)
	)
	button.add_theme_stylebox_override(
		"pressed",
		_panel_style(COLOR_ACCENT_DARK, 10)
	)
	button.add_theme_color_override("font_color", Color.WHITE if primary else COLOR_ACCENT)
	button.add_theme_color_override("font_hover_color", Color.WHITE if primary else COLOR_ACCENT_DARK)
	return button


func _refresh_dashboard() -> void:
	day_label.text = "DAY %02d" % GameState.current_day
	cash_label.text = _format_currency(GameState.cash)
	profile_name_input.text = GameState.player_name

	if GameState.business_active:
		business_status_label.text = GameState.business_name
		business_stats_label.text = "Type: Restaurant\nLifetime revenue: %s\nLifetime costs: %s" % [
			_format_currency(GameState.lifetime_revenue),
			_format_currency(GameState.lifetime_costs)
		]
		start_business_button.disabled = true
		start_business_button.text = "Your first business is open"
		advance_day_button.disabled = false
		result_label.text = "Last day: revenue %s  ·  costs %s  ·  profit %s" % [
			_format_currency(GameState.last_daily_revenue),
			_format_currency(GameState.last_daily_costs),
			_format_currency(GameState.last_daily_profit)
		]
	else:
		business_status_label.text = "No active business yet"
		business_stats_label.text = "Starting capital: %s\nFirst business setup: %s" % [
			_format_currency(GameState.cash),
			_format_currency(GameState.RESTAURANT_STARTUP_COST)
		]
		start_business_button.disabled = GameState.cash < GameState.RESTAURANT_STARTUP_COST
		start_business_button.text = "Open a restaurant  ·  %s" % _format_currency(GameState.RESTAURANT_STARTUP_COST)
		advance_day_button.disabled = true
		result_label.text = "Open your first business to begin the daily simulation."


func _on_save_profile_pressed() -> void:
	var gender_index := gender_option.selected
	var gender_value := "Not set"
	if gender_index == 1:
		gender_value = "Male"
	elif gender_index == 2:
		gender_value = "Female"
	GameState.set_player_identity(profile_name_input.text, gender_value)


func _on_start_business_pressed() -> void:
	if GameState.start_restaurant("Corner Bistro"):
		result_label.text = "Corner Bistro is now open. Advance the day to see your first business results."


func _on_advance_day_pressed() -> void:
	GameState.advance_day()


func _format_currency(amount: int) -> String:
	var digits := str(absi(amount))
	var groups := PackedStringArray()
	while digits.length() > 3:
		groups.push_front(digits.right(3))
		digits = digits.left(digits.length() - 3)
	groups.push_front(digits)
	var prefix := "-" if amount < 0 else ""
	return "%sRp %s" % [prefix, ".".join(groups)]
