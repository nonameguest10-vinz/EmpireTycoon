extends Control

const CityMapScript = preload("res://scripts/world/city_map.gd")

const COLOR_BACKGROUND := Color("#f2f2ec")
const COLOR_PANEL := Color("#fffefa")
const COLOR_TEXT := Color("#263a34")
const COLOR_MUTED := Color("#718078")
const COLOR_ACCENT := Color("#315c54")
const COLOR_ACCENT_DARK := Color("#24463f")
const COLOR_BORDER := Color("#dce3dc")
const COLOR_SOFT_GREEN := Color("#e7eee8")

var current_screen := "dashboard"
var selected_property_id := "cedar_shop"

var day_label: Label
var cash_label: Label
var screen_host: VBoxContainer
var nav_buttons: Dictionary = {}

var profile_name_input: LineEdit
var gender_option: OptionButton

var city_map: Control
var property_title_label: Label
var property_detail_label: Label
var property_status_label: Label
var property_action_button: Button


func _ready() -> void:
	_build_shell()
	GameState.state_changed.connect(_on_game_state_changed)
	_refresh_header()
	_show_dashboard()


func _build_shell() -> void:
	var background := ColorRect.new()
	background.color = COLOR_BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 22)
	outer.add_theme_constant_override("margin_right", 22)
	outer.add_theme_constant_override("margin_top", 16)
	outer.add_theme_constant_override("margin_bottom", 16)
	add_child(outer)

	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	outer.add_child(page)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	page.add_child(header)
	var brand := _make_label("EMPIRE TYCOON", 25, COLOR_TEXT, true)
	header.add_child(brand)
	header.add_child(_make_spacer(true))
	day_label = _make_label("DAY 01", 16, COLOR_MUTED, true)
	header.add_child(day_label)
	cash_label = _make_label("Rp 25.000.000", 19, COLOR_ACCENT, true)
	header.add_child(cash_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	page.add_child(body)

	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size = Vector2(184, 0)
	sidebar.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, 14))
	body.add_child(sidebar)

	var navigation := VBoxContainer.new()
	navigation.add_theme_constant_override("separation", 8)
	sidebar.add_child(navigation)
	navigation.add_child(_make_label("COMPANY", 11, COLOR_MUTED, true))
	_add_navigation_button(navigation, "Dashboard", "dashboard")
	_add_navigation_button(navigation, "Nova City", "city")
	navigation.add_child(_make_spacer(false))
	navigation.add_child(_make_label("MANAGEMENT", 11, COLOR_MUTED, true))
	_add_navigation_button(navigation, "Business · Soon", "dashboard", false)
	_add_navigation_button(navigation, "Employees", "employees")
	_add_navigation_button(navigation, "Finance · Soon", "dashboard", false)
	_add_navigation_button(navigation, "Career · Soon", "dashboard", false)
	navigation.add_child(_make_spacer(false))
	navigation.add_child(_make_label("Prototype 0.2.0", 10, COLOR_MUTED, false))

	screen_host = VBoxContainer.new()
	screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen_host.add_theme_constant_override("separation", 12)
	body.add_child(screen_host)


func _add_navigation_button(parent: VBoxContainer, title: String, screen: String, enabled: bool = true) -> void:
	var button := Button.new()
	button.text = title
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 42
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not enabled
	if enabled:
		button.pressed.connect(_on_navigation_pressed.bind(screen))
	parent.add_child(button)
	nav_buttons[title] = button


func _update_navigation_styles() -> void:
	for title in nav_buttons.keys():
		var button: Button = nav_buttons[title]
		var active := (title == "Nova City" and current_screen == "city") or (title == "Dashboard" and current_screen == "dashboard") or (title == "Employees" and current_screen == "employees")
		button.add_theme_stylebox_override("normal", _panel_style(COLOR_SOFT_GREEN if active else COLOR_PANEL, 9))
		button.add_theme_stylebox_override("hover", _panel_style(Color("#dce8df"), 9))
		button.add_theme_stylebox_override("pressed", _panel_style(Color("#d2e0d6"), 9))
		button.add_theme_stylebox_override("disabled", _panel_style(COLOR_PANEL, 9))
		button.add_theme_color_override("font_color", COLOR_ACCENT if active else COLOR_MUTED)
		button.add_theme_color_override("font_disabled_color", COLOR_MUTED)


func _on_navigation_pressed(screen: String) -> void:
	match screen:
		"city":
			_show_city()
		"employees":
			_show_employees()
		_:
			_show_dashboard()


func _on_game_state_changed() -> void:
	_refresh_header()
	match current_screen:
		"city":
			_show_city()
		"employees":
			_show_employees()
		_:
			_show_dashboard()


func _refresh_header() -> void:
	if is_instance_valid(day_label):
		day_label.text = "DAY %02d" % GameState.current_day
	if is_instance_valid(cash_label):
		cash_label.text = _format_currency(GameState.cash)


func _clear_screen() -> void:
	for child in screen_host.get_children():
		screen_host.remove_child(child)
		child.queue_free()


func _show_dashboard() -> void:
	current_screen = "dashboard"
	_update_navigation_styles()
	_clear_screen()

	screen_host.add_child(_make_label("Build your first venture", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Choose a location, open your first company, and turn daily operations into long-term growth.",
		13, COLOR_MUTED, false
	))

	var profile_panel := _make_card()
	screen_host.add_child(profile_panel)
	var profile_box := VBoxContainer.new()
	profile_box.add_theme_constant_override("separation", 9)
	profile_panel.add_child(profile_box)
	profile_box.add_child(_make_label("FOUNDER PROFILE", 11, COLOR_ACCENT, true))
	var profile_row := HBoxContainer.new()
	profile_row.add_theme_constant_override("separation", 10)
	profile_box.add_child(profile_row)

	profile_name_input = LineEdit.new()
	profile_name_input.placeholder_text = "Owner name"
	profile_name_input.text = GameState.player_name
	profile_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile_name_input.custom_minimum_size.y = 42
	profile_row.add_child(profile_name_input)

	gender_option = OptionButton.new()
	gender_option.custom_minimum_size = Vector2(142, 42)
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

	var business_panel := _make_card()
	screen_host.add_child(business_panel)
	var business_box := VBoxContainer.new()
	business_box.add_theme_constant_override("separation", 9)
	business_panel.add_child(business_box)
	business_box.add_child(_make_label("BUSINESS OVERVIEW", 11, COLOR_ACCENT, true))

	var business_heading := "No company yet"
	var business_description := "Your starting capital is ready. Explore Nova City and rent a storefront that fits your budget."
	if not GameState.rented_property_id.is_empty():
		var rented := GameState.get_rented_property()
		business_heading = str(rented.get("name", "Rented Property"))
		business_description = "Deposit paid: %s  ·  Daily rent: %s" % [
			_format_currency(int(rented.get("deposit", 0))),
			_format_currency(int(rented.get("daily_rent", 0)))
		]
	if GameState.business_active:
		business_heading = GameState.business_name
		business_description = "Restaurant operating in %s. Reputation: %d/100. Team: %d/%d." % [
			str(GameState.get_rented_property().get("name", "Nova City")),
			int(round(GameState.business_reputation)),
			GameState.hired_employees.size(),
			GameState.get_employee_capacity()
		]

	business_box.add_child(_make_label(business_heading, 21, COLOR_TEXT, true))
	var business_description_label := _make_label(business_description, 13, COLOR_MUTED, false)
	business_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	business_box.add_child(business_description_label)

	var business_action := _make_button(
		"Restaurant is operating" if GameState.business_active else ("Open restaurant" if not GameState.rented_property_id.is_empty() else "Explore Nova City"),
		true
	)
	business_action.disabled = GameState.business_active
	business_action.pressed.connect(_on_dashboard_business_action)
	business_box.add_child(business_action)

	var operations_panel := _make_card()
	screen_host.add_child(operations_panel)
	var operations_box := VBoxContainer.new()
	operations_box.add_theme_constant_override("separation", 9)
	operations_panel.add_child(operations_box)
	operations_box.add_child(_make_label("DAILY OPERATIONS", 11, COLOR_ACCENT, true))

	if GameState.business_active:
		var finance_text := "Last day: revenue %s  ·  costs %s  ·  profit %s" % [
			_format_currency(GameState.last_daily_revenue),
			_format_currency(GameState.last_daily_costs),
			_format_currency(GameState.last_daily_profit)
		]
		var finance_label := _make_label(finance_text, 13, COLOR_MUTED, false)
		finance_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		operations_box.add_child(finance_label)
		operations_box.add_child(_make_label(
			"Lifetime revenue: %s  ·  Lifetime costs: %s" % [
				_format_currency(GameState.lifetime_revenue),
				_format_currency(GameState.lifetime_costs)
			],
			12, COLOR_MUTED, false
		))
		operations_box.add_child(_make_label(
			"Payroll: %s/day  ·  Staff productivity bonus: +%d%%" % [
				_format_currency(GameState.get_daily_salary_cost()),
				int(round((GameState.get_staff_productivity_multiplier() - 1.0) * 100.0))
			],
			12, COLOR_MUTED, false
		))
		var advance_button := _make_button("Advance one day", true)
		advance_button.pressed.connect(_on_advance_day_pressed)
		operations_box.add_child(advance_button)
	else:
		operations_box.add_child(_make_label(
			"Your business does not generate income until it is opened. Property deposits and daily rent are shown before you commit.",
			13, COLOR_MUTED, false
		))

	screen_host.add_child(_make_label(
		"Prototype 0.3.0 · Nova City, property rental, restaurant economics, and employee hiring.",
		10, COLOR_MUTED, false
	))


func _show_employees() -> void:
	current_screen = "employees"
	_update_navigation_styles()
	_clear_screen()

	screen_host.add_child(_make_label("EMPLOYEES", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Build a reliable team. Staff increase restaurant productivity, but their salaries are paid every in-game day.",
		13, COLOR_MUTED, false
	))

	if not GameState.business_active:
		var locked_panel := _make_card()
		screen_host.add_child(locked_panel)
		var locked_box := VBoxContainer.new()
		locked_box.add_theme_constant_override("separation", 10)
		locked_panel.add_child(locked_box)
		locked_box.add_child(_make_label("Open your first business to start hiring", 20, COLOR_TEXT, true))
		locked_box.add_child(_make_label(
			"Once your restaurant is operating, you can recruit service crew, kitchen staff, a cashier, and a shift supervisor.",
			13, COLOR_MUTED, false
		))
		var city_button := _make_button("Go to Nova City", true)
		city_button.pressed.connect(_show_city)
		locked_box.add_child(city_button)
		return

	var team_panel := _make_card()
	screen_host.add_child(team_panel)
	var team_box := VBoxContainer.new()
	team_box.add_theme_constant_override("separation", 8)
	team_panel.add_child(team_box)
	team_box.add_child(_make_label(
		"YOUR TEAM  ·  %d / %d" % [GameState.hired_employees.size(), GameState.get_employee_capacity()],
		11, COLOR_ACCENT, true
	))

	if GameState.hired_employees.is_empty():
		team_box.add_child(_make_label(
			"No employees hired yet. Consider hiring a service crew member or kitchen staff before expanding operations.",
			13, COLOR_MUTED, false
		))
	else:
		for employee in GameState.hired_employees:
			var employee_row := HBoxContainer.new()
			employee_row.add_theme_constant_override("separation", 10)
			team_box.add_child(employee_row)
			var employee_info := VBoxContainer.new()
			employee_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			employee_info.add_child(_make_label(
				str(employee.get("name", "Employee")) + "  ·  " + str(employee.get("role", "Staff")),
				14, COLOR_TEXT, true
			))
			employee_info.add_child(_make_label(
				"%s/day  ·  Productivity %.2fx  ·  Loyalty %d%%" % [
					_format_currency(int(employee.get("salary_per_day", 0))),
					float(employee.get("productivity", 1.0)),
					int(employee.get("loyalty", 0))
				],
				11, COLOR_MUTED, false
			))
			employee_row.add_child(employee_info)

	screen_host.add_child(_make_label(
		"TEAM PAYROLL: %s per in-game day  ·  Productivity bonus: +%d%%" % [
			_format_currency(GameState.get_daily_salary_cost()),
			int(round((GameState.get_staff_productivity_multiplier() - 1.0) * 100.0))
		],
		12, COLOR_ACCENT, true
	))

	var candidates_panel := _make_card()
	screen_host.add_child(candidates_panel)
	var candidates_box := VBoxContainer.new()
	candidates_box.add_theme_constant_override("separation", 8)
	candidates_panel.add_child(candidates_box)
	candidates_box.add_child(_make_label("AVAILABLE CANDIDATES", 11, COLOR_ACCENT, true))

	var candidates: Array = GameState.get_available_candidates()
	if candidates.is_empty():
		candidates_box.add_child(_make_label(
			"No candidates currently available. You have reviewed the starter roster.",
			13, COLOR_MUTED, false
		))
	else:
		for candidate in candidates:
			var candidate_row := HBoxContainer.new()
			candidate_row.add_theme_constant_override("separation", 10)
			candidates_box.add_child(candidate_row)

			var candidate_info := VBoxContainer.new()
			candidate_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			candidate_info.add_child(_make_label(
				str(candidate.get("name", "Candidate")) + "  ·  " + str(candidate.get("role", "Staff")),
				13, COLOR_TEXT, true
			))
			candidate_info.add_child(_make_label(
				"%s  ·  %s/day  ·  Productivity %.2fx  ·  %d years experience" % [
					str(candidate.get("specialty", "General operations")),
					_format_currency(int(candidate.get("salary_per_day", 0))),
					float(candidate.get("productivity", 1.0)),
					int(candidate.get("experience_years", 0))
				],
				10, COLOR_MUTED, false
			))
			candidate_row.add_child(candidate_info)

			var candidate_id := str(candidate.get("id", ""))
			var hire_fee := int(candidate.get("hiring_fee", 0))
			var hire_button := _make_button("Hire · %s" % _format_currency(hire_fee), false)
			hire_button.custom_minimum_size.x = 165
			hire_button.disabled = not GameState.can_hire_employee(candidate_id)
			hire_button.pressed.connect(_on_hire_employee_pressed.bind(candidate_id))
			candidate_row.add_child(hire_button)

	var employee_note := _make_label(
		"Hiring fee is a one-time cost. Salary is deducted from daily operating costs. Team capacity for this starter restaurant is %d." % GameState.get_employee_capacity(),
		10, COLOR_MUTED, false
	)
	employee_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_host.add_child(employee_note)


func _on_hire_employee_pressed(candidate_id: String) -> void:
	GameState.hire_employee(candidate_id)


func _show_city() -> void:
	current_screen = "city"
	_update_navigation_styles()
	_clear_screen()

	screen_host.add_child(_make_label("NOVA CITY", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Tap a storefront to inspect it, or tap an open street to move your avatar.",
		13, COLOR_MUTED, false
	))

	var city_content := HBoxContainer.new()
	city_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	city_content.add_theme_constant_override("separation", 12)
	screen_host.add_child(city_content)

	var map_panel := _make_card()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	city_content.add_child(map_panel)

	city_map = CityMapScript.new()
	city_map.custom_minimum_size = Vector2(650, 475)
	city_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	city_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	city_map.property_selected.connect(_on_property_selected)
	city_map.set_selected_property(selected_property_id)
	map_panel.add_child(city_map)

	var detail_panel := _make_card()
	detail_panel.custom_minimum_size = Vector2(276, 0)
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	city_content.add_child(detail_panel)

	var detail_box := VBoxContainer.new()
	detail_box.add_theme_constant_override("separation", 10)
	detail_panel.add_child(detail_box)
	detail_box.add_child(_make_label("PROPERTY DETAILS", 11, COLOR_ACCENT, true))
	property_title_label = _make_label("Select a location", 20, COLOR_TEXT, true)
	property_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_box.add_child(property_title_label)

	property_status_label = _make_label("Available for rent", 11, COLOR_ACCENT, true)
	detail_box.add_child(property_status_label)

	property_detail_label = _make_label("Choose one of the highlighted buildings on the map.", 13, COLOR_MUTED, false)
	property_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_box.add_child(property_detail_label)

	property_action_button = _make_button("Select a property", true)
	property_action_button.disabled = true
	property_action_button.pressed.connect(_on_property_action_pressed)
	detail_box.add_child(property_action_button)

	detail_box.add_child(_make_spacer(false))
	var note := _make_label(
		"Location affects demand and daily rent. The deposit is paid once and is not treated as a daily operating cost.",
		11, COLOR_MUTED, false
	)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_box.add_child(note)

	screen_host.add_child(_make_label(
		"City map is a schematic prototype. District layouts, building art, NPC traffic, and interiors will be expanded in later milestones.",
		10, COLOR_MUTED, false
	))
	_refresh_property_details()


func _refresh_property_details() -> void:
	if not is_instance_valid(property_title_label):
		return

	var property_data := GameState.get_property(selected_property_id)
	if property_data.is_empty():
		property_title_label.text = "Select a location"
		property_detail_label.text = "Choose one of the highlighted buildings on the map."
		property_status_label.text = "No location selected"
		property_action_button.text = "Select a property"
		property_action_button.disabled = true
		return

	var deposit := int(property_data.get("deposit", 0))
	var daily_rent := int(property_data.get("daily_rent", 0))
	var demand := float(property_data.get("demand_multiplier", 1.0))
	property_title_label.text = str(property_data.get("name", "Property"))
	property_detail_label.text = "%s\n\nDeposit: %s\nDaily rent: %s\nDemand index: %.2fx\n\n%s" % [
		str(property_data.get("district", "Nova City")),
		_format_currency(deposit),
		_format_currency(daily_rent),
		demand,
		str(property_data.get("description", ""))
	]

	if GameState.business_active and GameState.rented_property_id == selected_property_id:
		property_status_label.text = "YOUR ACTIVE BUSINESS"
		property_action_button.text = "View business dashboard"
		property_action_button.disabled = false
	elif GameState.rented_property_id == selected_property_id:
		property_status_label.text = "RENTED BY YOU"
		var startup_cost := int(property_data.get("business_startup_cost", GameState.RESTAURANT_STARTUP_COST))
		property_action_button.text = "Open restaurant · %s" % _format_currency(startup_cost)
		property_action_button.disabled = GameState.cash < startup_cost
	elif not GameState.rented_property_id.is_empty():
		property_status_label.text = "ANOTHER PROPERTY IS RENTED"
		property_action_button.text = "Already renting a property"
		property_action_button.disabled = true
	else:
		property_status_label.text = "AVAILABLE FOR RENT"
		property_action_button.text = "Rent property · %s" % _format_currency(deposit)
		property_action_button.disabled = GameState.cash < deposit


func _on_property_selected(property_id: String) -> void:
	selected_property_id = property_id
	if is_instance_valid(city_map):
		city_map.set_selected_property(property_id)
	_refresh_property_details()


func _on_property_action_pressed() -> void:
	if GameState.business_active and GameState.rented_property_id == selected_property_id:
		_show_dashboard()
		return

	if GameState.rented_property_id == selected_property_id:
		GameState.start_restaurant()
		return

	if GameState.rented_property_id.is_empty():
		GameState.rent_property(selected_property_id)


func _on_dashboard_business_action() -> void:
	if not GameState.rented_property_id.is_empty() and not GameState.business_active:
		GameState.start_restaurant()
	else:
		_show_city()


func _on_save_profile_pressed() -> void:
	var gender_value := "Not set"
	if gender_option.selected == 1:
		gender_value = "Male"
	elif gender_option.selected == 2:
		gender_value = "Female"
	GameState.set_player_identity(profile_name_input.text, gender_value)


func _on_advance_day_pressed() -> void:
	GameState.advance_day()


func _make_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, 13))
	return panel


func _panel_style(background: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = COLOR_BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


func _make_label(value: String, font_size: int, color: Color, _bold: bool) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 44
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_stylebox_override("normal", _panel_style(COLOR_ACCENT if primary else COLOR_SOFT_GREEN, 9))
	button.add_theme_stylebox_override("hover", _panel_style(COLOR_ACCENT_DARK if primary else Color("#dce8df"), 9))
	button.add_theme_stylebox_override("pressed", _panel_style(COLOR_ACCENT_DARK, 9))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#e5e8e3"), 9))
	button.add_theme_color_override("font_color", Color.WHITE if primary else COLOR_ACCENT)
	button.add_theme_color_override("font_hover_color", Color.WHITE if primary else COLOR_ACCENT_DARK)
	button.add_theme_color_override("font_disabled_color", COLOR_MUTED)
	return button


func _make_spacer(vertical: bool) -> Control:
	var spacer := Control.new()
	if vertical:
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return spacer


func _format_currency(amount: int) -> String:
	var digits := str(absi(amount))
	var groups := PackedStringArray()
	while digits.length() > 3:
		groups.push_front(digits.right(3))
		digits = digits.left(digits.length() - 3)
	groups.push_front(digits)
	var prefix := "-" if amount < 0 else ""
	return "%sRp %s" % [prefix, ".".join(groups)]
