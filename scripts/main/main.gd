extends Control

const CityMapScript = preload("res://scripts/world/city_map.gd")
const OfficeInteriorScript = preload("res://scripts/world/office_interior.gd")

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
var outer_container: MarginContainer
var page_container: VBoxContainer
var header_container: HBoxContainer
var body_container: HBoxContainer
var content_scroll: ScrollContainer
var brand_label: Label
var nav_buttons: Dictionary = {}

var profile_name_input: LineEdit
var gender_option: OptionButton
var avatar_style_option: OptionButton
var industry_option: OptionButton
var company_name_input: LineEdit
var office_option: OptionButton
var industry_description_label: Label
var office_description_label: Label
var startup_feedback_label: Label
var startup_city_detail_label: Label
var project_template_option: OptionButton
var project_name_input: LineEdit
var project_template_description_label: Label
var project_feedback_label: Label
var game_design_controls: Dictionary = {}
var game_launch_price_input: SpinBox
var game_launch_campaign_option: OptionButton
var game_launch_distribution_option: OptionButton
var game_launch_publisher_option: OptionButton
var game_launch_contract_terms_option: OptionButton
var game_launch_forecast_label: Label
var game_launch_project_id: String = ""
var game_launch_button: Button

var sidebar_container: Control
var city_map: Control
var office_interior: Control
var office_interaction_title_label: Label
var office_interaction_detail_label: Label
var office_interaction_button: Button
var office_interaction_action_id := ""
var property_title_label: Label
var property_detail_label: Label
var property_status_label: Label
var property_action_button: Button


func _ready() -> void:
	_build_shell()
	GameState.state_changed.connect(_on_game_state_changed)
	_refresh_header()
	if GameState.has_new_startup:
		_show_startup_dashboard()
	elif GameState.legacy_mode:
		_show_dashboard()
	else:
		_show_new_game()


func _build_shell() -> void:
	var background := ColorRect.new()
	background.color = COLOR_BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var outer := MarginContainer.new()
	outer_container = outer
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 22)
	outer.add_theme_constant_override("margin_right", 22)
	outer.add_theme_constant_override("margin_top", 16)
	outer.add_theme_constant_override("margin_bottom", 16)
	add_child(outer)

	var page := VBoxContainer.new()
	page_container = page
	page.add_theme_constant_override("separation", 14)
	outer.add_child(page)

	var header := HBoxContainer.new()
	header_container = header
	header.add_theme_constant_override("separation", 18)
	page.add_child(header)
	brand_label = _make_label("EMPIRE TYCOON", 25, COLOR_TEXT, true)
	header.add_child(brand_label)
	header.add_child(_make_spacer(true))
	day_label = _make_label("DAY 01", 16, COLOR_MUTED, true)
	header.add_child(day_label)
	cash_label = _make_label("Rp 25.000.000", 19, COLOR_ACCENT, true)
	header.add_child(cash_label)

	var body := HBoxContainer.new()
	body_container = body
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	page.add_child(body)

	var sidebar := PanelContainer.new()
	sidebar_container = sidebar
	sidebar.custom_minimum_size = Vector2(184, 0)
	sidebar.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, 14))
	body.add_child(sidebar)

	var navigation := VBoxContainer.new()
	navigation.add_theme_constant_override("separation", 8)
	sidebar.add_child(navigation)
	navigation.add_child(_make_label("COMPANY", 11, COLOR_MUTED, true))
	_add_navigation_button(navigation, "Dashboard", "dashboard")
	_add_navigation_button(navigation, "Office", "office")
	_add_navigation_button(navigation, "Nova City", "city")
	navigation.add_child(_make_spacer(false))
	navigation.add_child(_make_label("MANAGEMENT", 11, COLOR_MUTED, true))
	_add_navigation_button(navigation, "Projects", "projects")
	_add_navigation_button(navigation, "Employees", "employees")
	_add_navigation_button(navigation, "Finance", "finance")
	_add_navigation_button(navigation, "Opportunities", "opportunities")
	_add_navigation_button(navigation, "Career", "career")
	navigation.add_child(_make_spacer(false))
	navigation.add_child(_make_label("Prototype 0.4.0", 10, COLOR_MUTED, false))

	var content_scroll := ScrollContainer.new()
	self.content_scroll = content_scroll
	content_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(content_scroll)

	screen_host = VBoxContainer.new()
	screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_host.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	screen_host.add_theme_constant_override("separation", 12)
	content_scroll.add_child(screen_host)



func _show_new_game() -> void:
	current_screen = "new_game"
	_update_navigation_styles()
	_clear_screen()

	screen_host.add_child(_make_label("Start Your Technology Company", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Create your founder, choose a technology industry, and select a small office in Nova City.",
		13, COLOR_MUTED, false
	))

	var founder_panel := _make_card()
	screen_host.add_child(founder_panel)
	var founder_box := VBoxContainer.new()
	founder_box.add_theme_constant_override("separation", 9)
	founder_panel.add_child(founder_box)
	founder_box.add_child(_make_label("FOUNDER PROFILE", 11, COLOR_ACCENT, true))
	var founder_row := HBoxContainer.new()
	founder_row.add_theme_constant_override("separation", 10)
	founder_box.add_child(founder_row)
	profile_name_input = LineEdit.new()
	profile_name_input.placeholder_text = "Founder name"
	profile_name_input.text = GameState.player_name
	profile_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile_name_input.custom_minimum_size.y = 42
	founder_row.add_child(profile_name_input)
	gender_option = OptionButton.new()
	gender_option.custom_minimum_size = Vector2(150, 42)
	gender_option.add_item("Not set")
	gender_option.add_item("Male")
	gender_option.add_item("Female")
	gender_option.select(0)
	founder_row.add_child(gender_option)

	var appearance_row := HBoxContainer.new()
	appearance_row.add_theme_constant_override("separation", 10)
	founder_box.add_child(appearance_row)
	appearance_row.add_child(_make_label("FOUNDER LOOK", 11, COLOR_MUTED, true))
	avatar_style_option = OptionButton.new()
	avatar_style_option.custom_minimum_size = Vector2(240, 40)
	for appearance in OfficeInteriorScript.get_appearance_options():
		avatar_style_option.add_item(str(appearance.get("label", "Classic Executive")))
		avatar_style_option.set_item_metadata(avatar_style_option.item_count - 1, str(appearance.get("id", "classic")))
	if avatar_style_option.item_count > 0:
		avatar_style_option.select(0)
	appearance_row.add_child(avatar_style_option)

	var industry_panel := _make_card()
	screen_host.add_child(industry_panel)
	var industry_box := VBoxContainer.new()
	industry_box.add_theme_constant_override("separation", 8)
	industry_panel.add_child(industry_box)
	industry_box.add_child(_make_label("CHOOSE YOUR STARTUP INDUSTRY", 11, COLOR_ACCENT, true))
	industry_option = OptionButton.new()
	industry_option.custom_minimum_size.y = 44
	industry_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for industry in GameState.starting_industry_catalog:
		industry_option.add_item(str(industry.get("name", "Industry")))
		industry_option.set_item_metadata(industry_option.item_count - 1, str(industry.get("id", "")))
	industry_box.add_child(industry_option)
	industry_description_label = _make_label("", 12, COLOR_MUTED, false)
	industry_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	industry_box.add_child(industry_description_label)
	industry_option.item_selected.connect(_on_new_game_industry_changed)

	var company_panel := _make_card()
	screen_host.add_child(company_panel)
	var company_box := VBoxContainer.new()
	company_box.add_theme_constant_override("separation", 8)
	company_panel.add_child(company_box)
	company_box.add_child(_make_label("COMPANY & OFFICE", 11, COLOR_ACCENT, true))
	company_name_input = LineEdit.new()
	company_name_input.placeholder_text = "Company name"
	company_name_input.text = "Nova Technologies"
	company_name_input.custom_minimum_size.y = 42
	company_box.add_child(company_name_input)
	office_option = OptionButton.new()
	office_option.custom_minimum_size.y = 44
	office_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	office_option.item_selected.connect(_on_new_game_office_changed)
	company_box.add_child(office_option)
	office_description_label = _make_label("", 12, COLOR_MUTED, false)
	office_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	company_box.add_child(office_description_label)

	startup_feedback_label = _make_label("", 12, Color("#a04a3d"), false)
	startup_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_host.add_child(startup_feedback_label)
	var start_button := _make_button("Establish Startup", true)
	start_button.pressed.connect(_on_establish_startup_pressed)
	screen_host.add_child(start_button)

	if industry_option.item_count > 0:
		industry_option.select(0)
		_refresh_new_game_industry()


func _selected_industry_id() -> String:
	if not is_instance_valid(industry_option) or industry_option.item_count == 0:
		return ""
	return str(industry_option.get_item_metadata(industry_option.selected))


func _selected_office_id() -> String:
	if not is_instance_valid(office_option) or office_option.item_count == 0:
		return ""
	return str(office_option.get_item_metadata(office_option.selected))


func _on_new_game_industry_changed(_index: int) -> void:
	_refresh_new_game_industry()


func _refresh_new_game_industry() -> void:
	if not is_instance_valid(industry_option):
		return
	var industry := GameState.get_industry(_selected_industry_id())
	if industry.is_empty():
		industry_description_label.text = "No industry definition is available."
		office_option.clear()
		return

	industry_description_label.text = "%s\n%s\nStarting capital: %s" % [
		str(industry.get("tagline", "")),
		str(industry.get("description", "")),
		_format_currency(int(industry.get("starting_cash", 0)))
	]
	office_option.clear()
	var offices := GameState.get_available_offices(_selected_industry_id())
	for office in offices:
		office_option.add_item(str(office.get("name", "Startup Office")))
		office_option.set_item_metadata(office_option.item_count - 1, str(office.get("id", "")))
	if office_option.item_count > 0:
		office_option.select(0)
		_refresh_new_game_office()
	else:
		office_description_label.text = "No compatible office is currently available."


func _on_new_game_office_changed(_index: int) -> void:
	_refresh_new_game_office()


func _refresh_new_game_office() -> void:
	if not is_instance_valid(office_option) or office_option.item_count == 0:
		return
	var office := GameState.get_startup_office(_selected_office_id())
	if office.is_empty():
		return
	var upfront := int(office.get("deposit", 0)) + int(office.get("setup_cost", 0))
	var industry := GameState.get_industry(_selected_industry_id())
	var remaining := int(industry.get("starting_cash", 0)) - upfront
	office_description_label.text = "%s\nDeposit: %s · Setup: %s · Rent: %s/day · Capacity: %d employees\nCash after setup: %s" % [
		str(office.get("description", "")),
		_format_currency(int(office.get("deposit", 0))),
		_format_currency(int(office.get("setup_cost", 0))),
		_format_currency(int(office.get("daily_rent", 0))),
		int(office.get("employee_capacity", 0)),
		_format_currency(remaining)
	]


func _on_establish_startup_pressed() -> void:
	var gender_value := "Not set"
	if gender_option.selected == 1:
		gender_value = "Male"
	elif gender_option.selected == 2:
		gender_value = "Female"
	var success := GameState.start_new_game(
		profile_name_input.text,
		gender_value,
		_selected_industry_id(),
		company_name_input.text,
		_selected_office_id()
	)
	if not success:
		startup_feedback_label.text = "Unable to create the startup. Check the founder/company name and selected industry/office."
		return
	var selected_style_id := "classic"
	if is_instance_valid(avatar_style_option) and avatar_style_option.item_count > 0:
		selected_style_id = str(avatar_style_option.get_item_metadata(avatar_style_option.selected))
	GameState.set_avatar_style(selected_style_id)
	_show_startup_dashboard()


func _show_startup_dashboard() -> void:
	current_screen = "dashboard"
	_update_navigation_styles()
	_clear_screen()
	var company: Dictionary = GameState.startup_company
	var industry := GameState.get_current_industry()
	var office := GameState.get_startup_office(GameState.startup_office_id)

	screen_host.add_child(_make_label("Your Technology Startup", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Day %02d · %s · Founded by %s" % [
			GameState.current_day,
			str(industry.get("name", "Technology")),
			GameState.player_name
		], 13, COLOR_MUTED, false
	))

	var overview_panel := _make_card()
	screen_host.add_child(overview_panel)
	var overview_box := VBoxContainer.new()
	overview_box.add_theme_constant_override("separation", 9)
	overview_panel.add_child(overview_box)
	overview_box.add_child(_make_label("COMPANY OVERVIEW", 11, COLOR_ACCENT, true))
	overview_box.add_child(_make_label(str(company.get("name", GameState.business_name)), 23, COLOR_TEXT, true))
	var company_detail := "%s\n%s\nReputation: %d/100 · Team: %d/%d" % [
		str(industry.get("tagline", "")),
		str(office.get("name", "Startup Office")) + " · " + str(office.get("district", "Nova City")),
		int(round(float(company.get("reputation", 5.0)))),
		GameState.hired_employees.size(),
		GameState.get_employee_capacity()
	]
	var company_detail_label := _make_label(company_detail, 13, COLOR_MUTED, false)
	company_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overview_box.add_child(company_detail_label)

	var finance_panel := _make_card()
	screen_host.add_child(finance_panel)
	var finance_box := VBoxContainer.new()
	finance_box.add_theme_constant_override("separation", 8)
	finance_panel.add_child(finance_box)
	finance_box.add_child(_make_label("STARTUP FINANCES", 11, COLOR_ACCENT, true))
	finance_box.add_child(_make_label("Available company cash: %s" % _format_currency(GameState.cash), 21, COLOR_TEXT, true))
	finance_box.add_child(_make_label(
		"Office rent: %s/day · Setup paid: %s · Deposit paid: %s" % [
			_format_currency(int(office.get("daily_rent", 0))),
			_format_currency(int(office.get("setup_cost", 0))),
			_format_currency(int(office.get("deposit", 0)))
		], 12, COLOR_MUTED, false
	))

	var next_panel := _make_card()
	screen_host.add_child(next_panel)
	var next_box := VBoxContainer.new()
	next_box.add_theme_constant_override("separation", 8)
	next_panel.add_child(next_box)
	next_box.add_child(_make_label("NEXT: BUILD YOUR FIRST PRODUCT", 11, COLOR_ACCENT, true))
	var next_description := _make_label(
		"Your industry starter project is '%s'. Start a project, hire relevant specialists, and advance days to develop it and earn completion revenue." % str(industry.get("starter_project_template", "first_project")),
		13, COLOR_MUTED, false
	)
	next_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_box.add_child(next_description)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 10)
	next_box.add_child(action_row)
	var staff_button := _make_button("Manage Employees", false)
	staff_button.pressed.connect(_show_startup_employees)
	action_row.add_child(staff_button)
	var projects_button := _make_button("Open Projects", false)
	projects_button.pressed.connect(_show_startup_projects)
	action_row.add_child(projects_button)
	var office_button := _make_button("Enter Office", false)
	office_button.pressed.connect(_show_startup_office)
	action_row.add_child(office_button)
	var city_button := _make_button("Explore Nova City", true)
	city_button.pressed.connect(_show_startup_city)
	action_row.add_child(city_button)
	var opportunity_button := _make_button("Business Opportunities", false)
	opportunity_button.pressed.connect(_show_startup_opportunities)
	action_row.add_child(opportunity_button)
	var career_button := _make_button("Career Progression", false)
	career_button.pressed.connect(_show_startup_career)
	action_row.add_child(career_button)

	screen_host.add_child(_make_label(
		"Prototype 0.4.0 · Startup creation, industry-specific hiring, project development, daily operating costs, and completion revenue are available.",
		10, COLOR_MUTED, false
	))



func _show_startup_office() -> void:
	if not GameState.has_new_startup:
		_show_city()
		return
	current_screen = "office"
	_update_navigation_styles()
	_clear_screen()
	_add_world_toolbar(true)

	var world_stage := Control.new()
	world_stage.name = "OfficeWorldStage"
	world_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	world_stage.custom_minimum_size = Vector2(640, 360)
	world_stage.clip_contents = true
	screen_host.add_child(world_stage)

	office_interior = OfficeInteriorScript.new()
	office_interior.name = "OfficeInterior"
	office_interior.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	office_interior.set_founder_appearance(GameState.player_name, GameState.avatar_style_id)
	office_interior.set_employee_count(GameState.hired_employees.size())
	office_interior.interaction_ready.connect(_on_office_interaction_ready)
	world_stage.add_child(office_interior)

	# The context tray replaces a permanent right-hand inspector.
	var interaction_tray := PanelContainer.new()
	interaction_tray.name = "OfficeInteractionTray"
	interaction_tray.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	interaction_tray.offset_left = 10
	interaction_tray.offset_top = -88
	interaction_tray.offset_right = -10
	interaction_tray.offset_bottom = -8
	interaction_tray.custom_minimum_size.y = 70
	interaction_tray.add_theme_stylebox_override("panel", _panel_style(Color("#f4e7c7"), 5))
	world_stage.add_child(interaction_tray)

	var tray_row := HBoxContainer.new()
	tray_row.add_theme_constant_override("separation", 12)
	interaction_tray.add_child(tray_row)

	var interaction_copy := VBoxContainer.new()
	interaction_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	interaction_copy.add_theme_constant_override("separation", 2)
	tray_row.add_child(interaction_copy)

	office_interaction_title_label = _make_label("NOVA STARTUP OFFICE", 14, COLOR_TEXT, true)
	office_interaction_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interaction_copy.add_child(office_interaction_title_label)
	office_interaction_detail_label = _make_label(
		"Tap an open floor tile to walk. Tap a desk, workstation, meeting table, or colleague to approach.",
		10, COLOR_MUTED, false
	)
	office_interaction_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interaction_copy.add_child(office_interaction_detail_label)
	interaction_copy.add_child(_make_label(
		"TEAM  %d / %d" % [GameState.hired_employees.size(), GameState.get_employee_capacity()],
		9, COLOR_ACCENT, true
	))

	office_interaction_button = _make_button("INTERACT", true)
	office_interaction_button.custom_minimum_size = Vector2(132, 42)
	office_interaction_button.disabled = true
	office_interaction_button.pressed.connect(_on_office_interaction_pressed)
	tray_row.add_child(office_interaction_button)




func _add_world_toolbar(show_office_view: bool) -> void:
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 6)
	screen_host.add_child(toolbar)

	var scene_label := _make_label("OFFICE" if show_office_view else "NOVA CITY", 12, COLOR_TEXT, true)
	toolbar.add_child(scene_label)
	toolbar.add_child(_make_spacer(true))

	var world_button := _make_button("CITY" if show_office_view else "ENTER OFFICE", false)
	world_button.custom_minimum_size.y = 34
	if show_office_view:
		world_button.pressed.connect(_show_startup_city)
	else:
		world_button.pressed.connect(_show_startup_office)
	toolbar.add_child(world_button)

	var company_button := _make_button("COMPANY", false)
	company_button.custom_minimum_size.y = 34
	company_button.pressed.connect(_show_startup_dashboard)
	toolbar.add_child(company_button)

	var staff_button := _make_button("TEAM", false)
	staff_button.custom_minimum_size.y = 34
	staff_button.pressed.connect(_show_startup_employees)
	toolbar.add_child(staff_button)

	var projects_button := _make_button("PROJECTS", false)
	projects_button.custom_minimum_size.y = 34
	projects_button.pressed.connect(_show_startup_projects)
	toolbar.add_child(projects_button)

	var finance_button := _make_button("FINANCE", false)
	finance_button.custom_minimum_size.y = 34
	finance_button.pressed.connect(_show_startup_finance)
	toolbar.add_child(finance_button)

	if show_office_view:
		var upgrades_button := _make_button("UPGRADES", true)
		upgrades_button.custom_minimum_size.y = 34
		upgrades_button.pressed.connect(_show_startup_office_upgrades)
		toolbar.add_child(upgrades_button)


func _show_startup_office_upgrades() -> void:
	current_screen = "office_upgrades"
	_update_navigation_styles()
	_clear_screen()

	screen_host.add_child(_make_label("OFFICE UPGRADES", 24, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Expand your workspace and improve the company environment.",
		12, COLOR_MUTED, false
	))

	var actions := HBoxContainer.new()
	screen_host.add_child(actions)
	var back_button := _make_button("BACK TO OFFICE", false)
	back_button.pressed.connect(_show_startup_office)
	actions.add_child(back_button)

	var upgrade_panel := _make_card()
	screen_host.add_child(upgrade_panel)
	var upgrade_box := VBoxContainer.new()
	upgrade_box.add_theme_constant_override("separation", 10)
	upgrade_panel.add_child(upgrade_box)
	_add_office_upgrade_controls(upgrade_box)




func _add_office_upgrade_controls(parent: VBoxContainer) -> void:
	parent.add_child(_make_label("OFFICE UPGRADES", 11, COLOR_ACCENT, true))
	for upgrade in GameState.get_office_upgrades():
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		parent.add_child(row)
		row.add_child(_make_label(str(upgrade.get("name", "Office Upgrade")), 12, COLOR_TEXT, true))
		var description := _make_label(str(upgrade.get("description", "")), 10, COLOR_MUTED, false)
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(description)
		var effect_text := "Cost: %s" % _format_currency(int(upgrade.get("cost", 0)))
		if int(upgrade.get("capacity_bonus", 0)) > 0:
			effect_text += " · Team capacity +%d" % int(upgrade.get("capacity_bonus", 0))
		if int(upgrade.get("reputation_bonus", 0)) > 0:
			effect_text += " · Reputation +%d" % int(upgrade.get("reputation_bonus", 0))
		row.add_child(_make_label(effect_text, 10, COLOR_MUTED, false))
		var upgrade_button := _make_button(
			"Purchased" if bool(upgrade.get("purchased", false)) else "Buy Upgrade",
			not bool(upgrade.get("purchased", false))
		)
		upgrade_button.disabled = not bool(upgrade.get("can_purchase", false))
		var upgrade_id := str(upgrade.get("id", ""))
		upgrade_button.pressed.connect(_on_office_upgrade_pressed.bind(upgrade_id))
		row.add_child(upgrade_button)


func _on_office_upgrade_pressed(upgrade_id: String) -> void:
	GameState.purchase_office_upgrade(upgrade_id)


func _on_office_interaction_ready(interactable_id: String) -> void:
	if not is_instance_valid(office_interaction_title_label):
		return
	var info := OfficeInteriorScript.get_interactable_info(interactable_id)
	if info.is_empty():
		return
	office_interaction_action_id = interactable_id
	office_interaction_title_label.text = str(info.get("label", "Office interaction"))
	office_interaction_detail_label.text = str(info.get("description", ""))
	office_interaction_button.text = str(info.get("action_label", "Interact"))
	office_interaction_button.disabled = false


func _on_office_interaction_pressed() -> void:
	match office_interaction_action_id:
		"founder_desk", "business_advisor_npc":
			_show_startup_dashboard()
		"workstation", "meeting_room":
			_show_startup_projects()
		"recruitment_npc":
			_show_startup_employees()
		"city_exit":
			_show_startup_city()
		_:
			office_interaction_button.disabled = true


func _show_startup_projects() -> void:
	current_screen = "projects"
	_update_navigation_styles()
	_clear_screen()
	var industry := GameState.get_current_industry()
	screen_host.add_child(_make_label("Projects & Products", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Develop products that match your %s startup. Project costs, team fit, and quality influence the final result." % str(industry.get("name", "technology")),
		13, COLOR_MUTED, false
	))

	var projects := GameState.get_projects()
	for project in projects:
		var project_panel := _make_card()
		screen_host.add_child(project_panel)
		var project_box := VBoxContainer.new()
		project_box.add_theme_constant_override("separation", 8)
		project_panel.add_child(project_box)
		var project_industry_id := str(project.get("industry_id", ""))
		var completed := str(project.get("status", "")) == "completed"
		var project_stage := str(project.get("stage", ""))
		var project_card_status := "GAME RELEASED" if project_stage == "launched" else "SALES COMPLETE" if project_stage == "sales_ended" else "COMPLETED PROJECT" if completed else "ACTIVE PROJECT"
		project_box.add_child(_make_label(
			project_card_status,
			11, COLOR_ACCENT, true
		))
		project_box.add_child(_make_label(str(project.get("name", "Project")), 20, COLOR_TEXT, true))
		if str(project.get("game_franchise_type", "")) == "sequel":
			project_box.add_child(_make_label("SEQUEL OF %s" % str(project.get("game_franchise_parent_name", "Original Game")), 11, COLOR_ACCENT, true))
		project_box.add_child(_make_label(
			"%s · Day %d · Quality %.0f/100" % [
				str(project.get("stage", project.get("status", "in_progress"))).replace("_", " ").capitalize(),
				int(project.get("elapsed_days", 0)),
				float(project.get("quality_score", 0.0))
			], 12, COLOR_MUTED, false
		))

		if project_industry_id == "game_dev":
			var concept: Dictionary = project.get("game_concept", {})
			var concept_label := _make_label(
				"Genre: %s · Theme: %s\nPlatform: %s · Audience: %s\nScope: %s" % [
					str(concept.get("genre", "—")),
					str(concept.get("theme", "—")),
					str(concept.get("platform", "—")),
					str(concept.get("audience", "—")),
					str(concept.get("scope", "—"))
				], 12, COLOR_MUTED, false
			)
			concept_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			project_box.add_child(concept_label)

			var stage := project_stage
			if stage == "development":
				var progress_bar := ProgressBar.new()
				progress_bar.min_value = 0.0
				progress_bar.max_value = 100.0
				progress_bar.value = float(project.get("progress", 0.0))
				progress_bar.custom_minimum_size.y = 18
				project_box.add_child(progress_bar)
				project_box.add_child(_make_label(
					"Development cost: %s/day · Assigned team: %d specialist(s)" % [
						_format_currency(int(project.get("daily_operating_cost", 0))),
						(project.get("assigned_employee_ids", []) as Array).size()
					], 12, COLOR_MUTED, false
				))
				var advance_button := _make_button("Advance Development Day", true)
				advance_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(advance_button)
			elif stage == "qa":
				project_box.add_child(_make_label(
					"QUALITY ASSURANCE\nRemaining QA days: %d · Open bugs: %d\nQA reduces bugs before the game can launch." % [
						int(project.get("qa_days_remaining", 0)),
						int(project.get("bug_count", 0))
					], 12, COLOR_MUTED, false
				))
				var qa_button := _make_button("Run QA Day", true)
				qa_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(qa_button)
			elif stage == "ready_to_launch":
				_add_game_launch_controls(project, project_box)
			elif stage == "launched":
				var sales_days_total := int(project.get("sales_days_elapsed", 0)) + int(project.get("sales_days_remaining", 0))
				project_box.add_child(_make_label(
					"PLAYER REVIEWS\nLive rating: %.1f/10 · %s reviews (launch estimate: %s)\nPositive: %s · Neutral: %s · Negative: %s" % [
						float(project.get("review_score", 0.0)),
						_format_integer(int(project.get("review_count", 0))),
						_format_integer(int(project.get("estimated_review_count", 0))),
						_format_integer(int(project.get("review_positive_count", 0))),
						_format_integer(int(project.get("review_neutral_count", 0))),
						_format_integer(int(project.get("review_negative_count", 0)))
					], 12, COLOR_ACCENT, true
				))
				var review_samples: Variant = project.get("review_samples", [])
				if review_samples is Array:
					for review_index in range(maxi(0, review_samples.size() - 3), review_samples.size()):
						var review: Dictionary = review_samples[review_index]
						project_box.add_child(_make_label(
							"Day %d · %s · %.1f/5 · %s reviews\n“%s”" % [
								int(review.get("day", 0)),
								str(review.get("sentiment", "neutral")).capitalize(),
								float(review.get("stars", 3.0)),
								_format_integer(int(review.get("count", 0))),
								str(review.get("text", ""))
							], 11, COLOR_MUTED, false
						))
				project_box.add_child(_make_label(
					"CONTRACT & SALES\nPrice: %s · Campaign: %s\nStore: %s · %d%% platform fee · Listing: %s\nPlatform fees paid so far: %s\nPublisher: %s · %d%% share · %d-day term\nAdvance received: %s · Unrecouped balance: %s\nRoyalties accrued: %s · Advance recouped: %s · Cash paid to publisher: %s" % [
						_format_currency(int(project.get("launch_price", 0))),
						str(project.get("marketing_campaign_name", "Organic")),
						str(project.get("distribution_name", "Direct Distribution")),
						int(round(float(project.get("platform_fee_rate", 0.0)) * 100.0)),
						_format_currency(int(project.get("distribution_listing_fee", 0))),
						_format_currency(int(project.get("sales_platform_fee_paid", 0))),
						str(project.get("publisher_name", "Self-publish")),
						int(round(float(project.get("publisher_revenue_share", 0.0)) * 100.0)),
						int(project.get("publisher_contract_term_days", 0)),
						str(project.get("publisher_contract_terms_name", "Standard Offer")),
						_format_currency(int(project.get("publisher_advance_received", 0))),
						_format_currency(int(project.get("publisher_advance_remaining", 0))),
						_format_currency(int(project.get("sales_publisher_share_accrued", 0))),
						_format_currency(int(project.get("sales_publisher_share_recouped", 0))),
						_format_currency(int(project.get("sales_publisher_cash_paid", 0)))
					], 12, COLOR_MUTED, false
				))
				project_box.add_child(_make_label(
					"MARKETING PERFORMANCE\\nForecast incremental units: %s · Attributed so far: %s\\nIncremental gross sales attributed: %s\\nCampaign spend: %s · Cost per incremental unit: %s\\nRealized campaign ROI: %.1f%%" % [
						_format_integer(int(project.get("marketing_incremental_units_forecast", 0))),
						_format_integer(int(project.get("marketing_incremental_units_attributed", 0))),
						_format_currency(int(project.get("marketing_incremental_gross_revenue_attributed", 0))),
						_format_currency(int(project.get("marketing_campaign_cost", 0))),
						_format_currency(int(round(float(project.get("marketing_cost_per_incremental_unit", 0.0))))),
						float(project.get("marketing_campaign_roi", 0.0)) * 100.0
					], 12, COLOR_ACCENT, true
				))
				var sales_progress := ProgressBar.new()
				sales_progress.min_value = 0.0
				sales_progress.max_value = 100.0
				sales_progress.value = 100.0 * float(project.get("sales_days_elapsed", 0)) / float(maxi(1, sales_days_total))
				sales_progress.custom_minimum_size.y = 18
				project_box.add_child(sales_progress)
				project_box.add_child(_make_label(
					"Sales day %d/%d · Units sold %s/%s\nGross sales: %s · Platform fees: %s · Publisher cash payout: %s\nStudio net sales revenue: %s\nLast sales day: %d units · %s" % [
						int(project.get("sales_days_elapsed", 0)),
						sales_days_total,
						_format_integer(int(project.get("sales_units_sold", 0))),
						_format_integer(int(project.get("sales_target_units", 0))),
						_format_currency(int(project.get("sales_gross_revenue", 0))),
						_format_currency(int(project.get("sales_platform_fee_paid", 0))),
						_format_currency(int(project.get("sales_publisher_cash_paid", 0))),
						_format_currency(int(project.get("sales_net_revenue", 0))),
						int(project.get("last_daily_units_sold", 0)),
						_format_currency(int(project.get("last_daily_net_revenue", 0)))
					], 12, COLOR_MUTED, false
				))
				if int(project.get("sales_days_remaining", 0)) > 0:
					var sales_button := _make_button("Advance Sales Day", true)
					sales_button.pressed.connect(_on_advance_project_day_pressed)
					project_box.add_child(sales_button)
				else:
					project_box.add_child(_make_label("Sales period completed.", 12, COLOR_ACCENT, true))
				_add_publisher_contract_controls(project, project_box)
				_add_post_launch_update_controls(project, project_box)
				_add_franchise_controls(project, project_box)
			elif stage == "sales_ended":
				project_box.add_child(_make_label(
					"FINAL MARKET RESULTS\nPlayer rating: %.1f/10 (%s reviews)\nPositive: %s · Neutral: %s · Negative: %s\nUnits sold: %s · Gross sales: %s\nStore: %s · Platform fees paid: %s · Listing fee: %s\nPublisher advance: %s · Unrecouped: %s\nRoyalties accrued: %s · Recouped: %s · Cash payout: %s\nStudio net sales revenue: %s\nMarketing spend: %s" % [
						float(project.get("review_score", 0.0)),
						_format_integer(int(project.get("review_count", 0))),
						_format_integer(int(project.get("review_positive_count", 0))),
						_format_integer(int(project.get("review_neutral_count", 0))),
						_format_integer(int(project.get("review_negative_count", 0))),
						_format_integer(int(project.get("sales_units_sold", 0))),
						_format_currency(int(project.get("sales_gross_revenue", 0))),
						str(project.get("distribution_name", "Direct Distribution")),
						_format_currency(int(project.get("sales_platform_fee_paid", 0))),
						_format_currency(int(project.get("distribution_listing_fee", 0))),
						_format_currency(int(project.get("publisher_advance_received", 0))),
						_format_currency(int(project.get("publisher_advance_remaining", 0))),
						_format_currency(int(project.get("sales_publisher_share_accrued", 0))),
						_format_currency(int(project.get("sales_publisher_share_recouped", 0))),
						_format_currency(int(project.get("sales_publisher_cash_paid", 0))),
						_format_currency(int(project.get("sales_net_revenue", 0))),
						_format_currency(int(project.get("marketing_campaign_cost", 0)))
					], 12, COLOR_ACCENT, true
				))
				_add_publisher_contract_controls(project, project_box)
				_add_post_launch_update_controls(project, project_box)
				_add_franchise_controls(project, project_box)
		elif project_industry_id == "software_house":
			var software_stage := str(project.get("stage", "proposal"))
			project_box.add_child(_make_label(
				"CLIENT: %s · CONTRACT: %s" % [str(project.get("client_name", "Client")), str(project.get("contract_status", "proposal_pending")).replace("_", " ").to_upper()],
				12, COLOR_ACCENT, true
			))
			project_box.add_child(_make_label(str(project.get("client_brief", "")), 12, COLOR_MUTED, false))
			project_box.add_child(_make_label(
				"Contract value: %s · Deadline: %d days · Acceptance target: %.0f/100" % [
					_format_currency(int(project.get("contract_value", 0))),
					int(project.get("contract_deadline_days", 0)),
					float(project.get("acceptance_threshold", 70.0))
				], 12, COLOR_TEXT, true
			))
			if software_stage == "proposal":
				project_box.add_child(_make_label("PROPOSAL REVIEW\nMilestone payments: 30% / 40% / 30%. Accept the brief to begin delivery and unlock milestone billing.", 12, COLOR_MUTED, false))
				var accept_proposal_button := _make_button("Accept Client Proposal", true)
				accept_proposal_button.pressed.connect(_on_accept_software_proposal.bind(str(project.get("project_id", ""))))
				project_box.add_child(accept_proposal_button)
			elif software_stage == "development":
				var software_progress := ProgressBar.new()
				software_progress.min_value = 0.0
				software_progress.max_value = 100.0
				software_progress.value = float(project.get("progress", 0.0))
				software_progress.custom_minimum_size.y = 18
				project_box.add_child(software_progress)
				project_box.add_child(_make_label(
					"Deadline remaining: %d days · Milestones paid: %d/3\nScope changes: %d · Penalties accrued: %s\nOperating cost: %s/day · Team: %d specialist(s)" % [
						int(project.get("contract_days_remaining", 0)),
					(project.get("milestones_paid", []) as Array).size(),
					int(project.get("client_scope_changes", 0)),
					_format_currency(int(project.get("contract_penalties", 0))),
					_format_currency(int(project.get("daily_operating_cost", 0))),
				(project.get("assigned_employee_ids", []) as Array).size()
				], 12, COLOR_MUTED, false
				))
				var scope_row := HBoxContainer.new()
				for change in [{"id":"minor","label":"Minor scope"},{"id":"standard","label":"Standard scope"},{"id":"major","label":"Major scope"}]:
					var scope_button := _make_button(str(change["label"]), false)
					scope_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					scope_button.pressed.connect(_on_software_scope_change.bind(str(project.get("project_id", "")), str(change["id"])))
					scope_row.add_child(scope_button)
				project_box.add_child(scope_row)
				var advance_software_button := _make_button("Advance Client Project Day", true)
				advance_software_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(advance_software_button)
			elif software_stage == "delivered":
				project_box.add_child(_make_label(
					"DELIVERY READY\nQuality: %.0f/100 · Client satisfaction: %.0f/100\nReview the delivered work and accept it to activate the maintenance contract." % [
						float(project.get("delivery_quality_score", 0.0)),
						float(project.get("client_satisfaction", 0.0))
					], 12, COLOR_ACCENT, true
				))
				var accept_delivery_button := _make_button("Accept Final Delivery", true)
				accept_delivery_button.disabled = float(project.get("delivery_quality_score", 0.0)) < float(project.get("acceptance_threshold", 70.0))
				accept_delivery_button.pressed.connect(_on_accept_software_delivery.bind(str(project.get("project_id", ""))))
				project_box.add_child(accept_delivery_button)
			elif completed:
				project_box.add_child(_make_label(
					"DELIVERY ACCEPTED · Maintenance %s\nMaintenance fee: %s / 30 days · Daily support cost: %s\nMaintenance revenue collected: %s · Scope change fees: %s" % [
						"active" if bool(project.get("maintenance_active", false)) else "inactive",
						_format_currency(int(project.get("maintenance_monthly_fee", 0))),
						_format_currency(int(project.get("maintenance_cost_per_day", 0))),
						_format_currency(int(project.get("maintenance_revenue", 0))),
						_format_currency(int(project.get("scope_change_costs", 0)))
					], 12, COLOR_MUTED, false
				))
				var maintenance_button := _make_button("Advance Maintenance Day", true)
				maintenance_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(maintenance_button)
		elif project_industry_id == "ai_automation":
			var ai_stage := str(project.get("stage", "discovery"))
			project_box.add_child(_make_label(
				"USE CASE: %s · PIPELINE: %s" % [str(project.get("use_case_name", "Automation")), ai_stage.replace("_", " ").to_upper()],
				12, COLOR_ACCENT, true
			))
			project_box.add_child(_make_label(str(project.get("use_case_description", "")), 12, COLOR_MUTED, false))
			var ai_progress := ProgressBar.new()
			ai_progress.min_value = 0.0
			ai_progress.max_value = 100.0
			ai_progress.value = float(project.get("progress", 0.0))
			ai_progress.custom_minimum_size.y = 18
			project_box.add_child(ai_progress)
			project_box.add_child(_make_label(
				"Data readiness: %.0f/100 (target %.0f)\nModel accuracy: %.1f%% (target %.0f%%) · Adoption forecast: %.1f%%\nPrototype iterations: %d · Validation attempts: %d\nCompute cost: %s/day · Accumulated compute: %s" % [
					float(project.get("data_readiness_score", 0.0)),
					float(project.get("data_readiness_threshold", 0.0)),
					float(project.get("accuracy_score", 0.0)),
					float(project.get("target_accuracy", 0.0)),
					float(project.get("adoption_score", 0.0)),
					int(project.get("prototype_iterations", 0)),
					int(project.get("validation_attempts", 0)),
					_format_currency(int(project.get("compute_cost_per_day", 0))),
					_format_currency(int(project.get("compute_cost_total", 0)))
				], 12, COLOR_MUTED, false
			))
			if completed:
				project_box.add_child(_make_label(
					"DEPLOYED · Implementation fee: %s\nSubscription: %s / 30 days · Revenue collected: %s\nNext invoice in %d days · Daily support + compute: %s" % [
						_format_currency(int(project.get("completion_revenue", 0))),
						_format_currency(int(project.get("subscription_monthly_fee", 0))),
						_format_currency(int(project.get("subscription_revenue", 0))),
						int(project.get("subscription_days_until_invoice", 30)),
						_format_currency(int(project.get("daily_operating_cost", 0)) + int(project.get("compute_cost_per_day", 0)))
					], 12, COLOR_ACCENT, true
				))
				var subscription_button := _make_button("Advance Subscription Day", true)
				subscription_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(subscription_button)
			else:
				project_box.add_child(_make_label(
					"Stage days remaining: %d · Deployment fee: %s · Implementation fee: %s" % [
						int(project.get("phase_days_remaining", 0)),
						_format_currency(int(project.get("deployment_cost", 0))),
						_format_currency(int(project.get("implementation_fee", 0)))
					], 12, COLOR_MUTED, false
				))
				var ai_advance_button := _make_button("Advance AI Pipeline Day", true)
				ai_advance_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(ai_advance_button)
		else:
			if completed:
				project_box.add_child(_make_label(
					"Completion revenue: %s · Operating costs: %s · Model: %s" % [
						_format_currency(int(project.get("completion_revenue", 0))),
						_format_currency(int(project.get("total_operating_costs", 0))),
						str(project.get("revenue_model", "project_revenue")).replace("_", " ").capitalize()
					], 12, COLOR_MUTED, false
				))
			else:
				var progress_bar := ProgressBar.new()
				progress_bar.min_value = 0.0
				progress_bar.max_value = 100.0
				progress_bar.value = float(project.get("progress", 0.0))
				progress_bar.custom_minimum_size.y = 18
				project_box.add_child(progress_bar)
				var assigned_employee_count := 0
				var assigned_employee_ids: Variant = project.get("assigned_employee_ids", [])
				if assigned_employee_ids is Array:
					assigned_employee_count = assigned_employee_ids.size()
				project_box.add_child(_make_label(
					"Daily project cost: %s · Assigned team: %d specialist(s)" % [
						_format_currency(int(project.get("daily_operating_cost", 0))),
						assigned_employee_count
					], 12, COLOR_MUTED, false
				))
				var advance_button := _make_button("Advance one project day", true)
				advance_button.pressed.connect(_on_advance_project_day_pressed)
				project_box.add_child(advance_button)

	if GameState.get_active_project().is_empty():
		_show_project_creation_panel()


func _show_project_creation_panel() -> void:
	var create_panel := _make_card()
	screen_host.add_child(create_panel)
	var create_box := VBoxContainer.new()
	create_box.add_theme_constant_override("separation", 8)
	create_panel.add_child(create_box)
	create_box.add_child(_make_label("START A NEW PROJECT", 11, COLOR_ACCENT, true))
	project_template_option = OptionButton.new()
	project_template_option.custom_minimum_size.y = 44
	project_template_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var templates := GameState.get_project_templates()
	for template in templates:
		project_template_option.add_item(str(template.get("name", "Project")))
		project_template_option.set_item_metadata(project_template_option.item_count - 1, str(template.get("id", "")))
	create_box.add_child(project_template_option)
	project_name_input = LineEdit.new()
	project_name_input.placeholder_text = "Project name"
	project_name_input.custom_minimum_size.y = 42
	if not templates.is_empty():
		project_name_input.text = str(templates[0].get("default_project_name", "My First Project"))
	create_box.add_child(project_name_input)

	game_design_controls.clear()
	if GameState.selected_industry_id == "game_dev":
		create_box.add_child(_make_label("GAME CONCEPT", 11, COLOR_ACCENT, true))
		var design_options := GameState.get_game_design_options()
		for option_key in ["genres", "themes", "platforms", "audiences", "scopes"]:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var row_label := _make_label(option_key.capitalize().trim_suffix("s"), 12, COLOR_MUTED, true)
			row_label.custom_minimum_size.x = 105
			row.add_child(row_label)
			var option_control := OptionButton.new()
			option_control.custom_minimum_size.y = 40
			option_control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var entries: Variant = design_options.get(option_key, [])
			if entries is Array:
				for entry in entries:
					option_control.add_item(str(entry.get("name", "Option")))
					option_control.set_item_metadata(option_control.item_count - 1, str(entry.get("id", "")))
			if option_control.item_count > 0:
				option_control.select(0)
				option_control.item_selected.connect(_on_game_design_option_changed)
			row.add_child(option_control)
			create_box.add_child(row)
			game_design_controls[option_key] = option_control
	project_template_description_label = _make_label("", 12, COLOR_MUTED, false)
	project_template_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	create_box.add_child(project_template_description_label)
	project_feedback_label = _make_label("", 12, Color("#a04a3d"), false)
	project_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	create_box.add_child(project_feedback_label)
	var create_button := _make_button("Start Project", true)
	create_button.disabled = templates.is_empty()
	create_button.pressed.connect(_on_create_project_pressed)
	create_box.add_child(create_button)
	project_template_option.item_selected.connect(_on_project_template_selected)
	if project_template_option.item_count > 0:
		project_template_option.select(0)
		_refresh_project_template_description()
	else:
		project_template_description_label.text = "No project template is available for this industry yet."


func _selected_game_concept() -> Dictionary:
	var concept := {}
	for option_key in ["genres", "themes", "platforms", "audiences", "scopes"]:
		if not game_design_controls.has(option_key):
			continue
		var control: OptionButton = game_design_controls[option_key]
		if control.item_count > 0:
			var concept_key: String = str(option_key).trim_suffix("s")
			concept[concept_key] = str(control.get_item_metadata(control.selected))
	return concept


func _on_game_design_option_changed(_index: int) -> void:
	_refresh_project_template_description()


func _selected_project_template_id() -> String:
	if not is_instance_valid(project_template_option) or project_template_option.item_count == 0:
		return ""
	return str(project_template_option.get_item_metadata(project_template_option.selected))


func _on_project_template_selected(_index: int) -> void:
	_refresh_project_template_description()


func _refresh_project_template_description() -> void:
	if not is_instance_valid(project_template_option):
		return
	var template := GameState.get_project_template(_selected_project_template_id())
	if template.is_empty():
		return
	var required_roles: Array = template.get("required_roles", [])
	var setup_cost := int(template.get("setup_cost", 0))
	var daily_cost := int(template.get("daily_operating_cost", 0))
	var expected_revenue := int(template.get("base_completion_revenue", 0))
	var duration := int(template.get("duration_days", 1))
	if GameState.selected_industry_id == "game_dev":
		var design_options := GameState.get_game_design_options()
		var concept := _selected_game_concept()
		var scope_id := str(concept.get("scope", "standard"))
		for scope_option in design_options.get("scopes", []):
			if str(scope_option.get("id", "")) == scope_id:
				setup_cost = int(round(float(setup_cost) * float(scope_option.get("setup_cost_multiplier", 1.0))))
				daily_cost = int(round(float(daily_cost) * float(scope_option.get("daily_cost_multiplier", 1.0))))
				duration = int(ceil(float(duration) * float(scope_option.get("duration_multiplier", 1.0))))
				expected_revenue = int(round(float(expected_revenue) * float(scope_option.get("sales_multiplier", 1.0))))
				break
	project_template_description_label.text = "%s\nDuration: %d days · Setup cost: %s · Daily operating cost: %s\nBase launch forecast: %s\nRequired roles: %s" % [
		str(template.get("description", "")),
		duration,
		_format_currency(setup_cost),
		_format_currency(daily_cost),
		_format_currency(expected_revenue),
		", ".join(PackedStringArray(required_roles))
	]


func _on_create_project_pressed() -> void:
	if not GameState.create_project(_selected_project_template_id(), project_name_input.text, _selected_game_concept()):
		if is_instance_valid(project_feedback_label):
			project_feedback_label.text = "The project could not be started. Check the selected template, project name, and available cash."
		return
	_show_startup_projects()



func _add_game_launch_controls(project: Dictionary, parent: VBoxContainer) -> void:
	game_launch_project_id = str(project.get("project_id", ""))
	var panel := _make_card()
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label("LAUNCH STRATEGY", 11, COLOR_ACCENT, true))

	var market_options := GameState.get_game_market_options()
	var pricing: Dictionary = market_options.get("pricing", {})
	var price_row := HBoxContainer.new()
	price_row.add_theme_constant_override("separation", 8)
	price_row.add_child(_make_label("Game price", 12, COLOR_MUTED, true))
	game_launch_price_input = SpinBox.new()
	game_launch_price_input.min_value = int(pricing.get("minimum_price", 9000))
	game_launch_price_input.max_value = int(pricing.get("maximum_price", 249000))
	game_launch_price_input.step = int(pricing.get("step", 1000))
	game_launch_price_input.value = int(pricing.get("default_price", 69000))
	game_launch_price_input.custom_minimum_size = Vector2(150, 42)
	price_row.add_child(game_launch_price_input)
	box.add_child(price_row)

	box.add_child(_make_label("MARKETING CAMPAIGN", 11, COLOR_ACCENT, true))
	game_launch_campaign_option = OptionButton.new()
	game_launch_campaign_option.custom_minimum_size.y = 42
	game_launch_campaign_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var campaigns: Variant = market_options.get("marketing_campaigns", [])
	if campaigns is Array:
		for campaign in campaigns:
			game_launch_campaign_option.add_item(
				"%s · %s" % [str(campaign.get("name", "Campaign")), _format_currency(int(campaign.get("cost", 0)))]
			)
			game_launch_campaign_option.set_item_metadata(game_launch_campaign_option.item_count - 1, str(campaign.get("id", "")))
	box.add_child(game_launch_campaign_option)

	box.add_child(_make_label("PLATFORM STORE", 11, COLOR_ACCENT, true))
	game_launch_distribution_option = OptionButton.new()
	game_launch_distribution_option.custom_minimum_size.y = 42
	game_launch_distribution_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var game_platform_id := str(project.get("game_concept", {}).get("platform_id", ""))
	var stores: Variant = market_options.get("distribution_stores", [])
	if stores is Array:
		for store in stores:
			var supported_platforms: Variant = store.get("supported_platforms", [])
			if not supported_platforms is Array or not supported_platforms.has(game_platform_id):
				continue
			game_launch_distribution_option.add_item(
				"%s · %d%% fee · Listing %s" % [
					str(store.get("name", "Store")),
					int(round(float(store.get("platform_fee_rate", 0.0)) * 100.0)),
					_format_currency(int(store.get("listing_fee", 0)))
				]
			)
			game_launch_distribution_option.set_item_metadata(
				game_launch_distribution_option.item_count - 1,
				str(store.get("id", ""))
			)
			if str(store.get("id", "")) == "direct_distribution":
				game_launch_distribution_option.select(game_launch_distribution_option.item_count - 1)
	box.add_child(game_launch_distribution_option)

	box.add_child(_make_label("PUBLISHER", 11, COLOR_ACCENT, true))
	game_launch_publisher_option = OptionButton.new()
	game_launch_publisher_option.custom_minimum_size.y = 42
	game_launch_publisher_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var publishers: Variant = market_options.get("publishers", [])
	if publishers is Array:
		for publisher in publishers:
			game_launch_publisher_option.add_item(
				"%s · %s advance · %d%% share · %s days" % [
					str(publisher.get("name", "Publisher")),
					_format_currency(int(publisher.get("advance", 0))),
					int(round(float(publisher.get("revenue_share", 0.0)) * 100.0)),
					_format_integer(int(publisher.get("contract_term_days", 0)))
				]
			)
			game_launch_publisher_option.set_item_metadata(game_launch_publisher_option.item_count - 1, str(publisher.get("id", "")))
	box.add_child(_make_label("PUBLISHER CONTRACT NEGOTIATION", 11, COLOR_ACCENT, true))
	game_launch_contract_terms_option = OptionButton.new()
	game_launch_contract_terms_option.custom_minimum_size.y = 42
	game_launch_contract_terms_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var contract_terms: Variant = market_options.get("publisher_contract_terms", [])
	if contract_terms is Array:
		for terms in contract_terms:
			game_launch_contract_terms_option.add_item(str(terms.get("name", "Contract terms")))
			game_launch_contract_terms_option.set_item_metadata(
				game_launch_contract_terms_option.item_count - 1,
				str(terms.get("id", "standard"))
			)
	box.add_child(game_launch_contract_terms_option)
	box.add_child(_make_label(
		"Choose how to negotiate the publisher's royalty, advance, promotion, and contract duration. Terms are applied to the selected publisher's offer.",
		11, COLOR_MUTED, false
	))
	game_launch_forecast_label = _make_label("", 12, COLOR_MUTED, false)
	game_launch_forecast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(game_launch_forecast_label)

	game_launch_price_input.value_changed.connect(_on_game_launch_setting_changed)
	game_launch_campaign_option.item_selected.connect(_on_game_launch_setting_changed)
	game_launch_distribution_option.item_selected.connect(_on_game_launch_setting_changed)
	game_launch_publisher_option.item_selected.connect(_on_game_launch_setting_changed)
	game_launch_contract_terms_option.item_selected.connect(_on_game_launch_setting_changed)
	game_launch_button = _make_button("Launch Game", true)
	game_launch_button.pressed.connect(_on_launch_game_pressed.bind(game_launch_project_id))
	box.add_child(game_launch_button)
	_refresh_game_launch_forecast()


func _get_game_launch_config() -> Dictionary:
	var campaign_id := ""
	var distribution_id := ""
	var publisher_id := ""
	if is_instance_valid(game_launch_campaign_option) and game_launch_campaign_option.item_count > 0:
		campaign_id = str(game_launch_campaign_option.get_item_metadata(game_launch_campaign_option.selected))
	if is_instance_valid(game_launch_distribution_option) and game_launch_distribution_option.item_count > 0:
		distribution_id = str(game_launch_distribution_option.get_item_metadata(game_launch_distribution_option.selected))
	if is_instance_valid(game_launch_publisher_option) and game_launch_publisher_option.item_count > 0:
		publisher_id = str(game_launch_publisher_option.get_item_metadata(game_launch_publisher_option.selected))
	var contract_terms_id := "standard"
	if is_instance_valid(game_launch_contract_terms_option) and game_launch_contract_terms_option.item_count > 0:
		contract_terms_id = str(game_launch_contract_terms_option.get_item_metadata(game_launch_contract_terms_option.selected))
	return {
		"price": int(game_launch_price_input.value) if is_instance_valid(game_launch_price_input) else 69000,
		"campaign_id": campaign_id,
		"distribution_id": distribution_id,
		"publisher_id": publisher_id,
		"contract_terms_id": contract_terms_id
	}


func _on_game_launch_setting_changed(_value: Variant = null) -> void:
	_refresh_game_launch_forecast()


func _refresh_game_launch_forecast() -> void:
	if not is_instance_valid(game_launch_forecast_label) or game_launch_project_id.is_empty():
		return
	var forecast := GameState.get_game_launch_forecast(game_launch_project_id, _get_game_launch_config())
	if forecast.is_empty():
		game_launch_forecast_label.text = "Choose valid price, campaign, and publisher options to see the forecast."
		if is_instance_valid(game_launch_button):
			game_launch_button.disabled = true
		return
	var campaign_cost := int(forecast.get("campaign_cost", 0))
	var total_launch_cost := int(forecast.get("total_launch_cost", campaign_cost))
	game_launch_forecast_label.text = "EXPECTED PLAYER REVIEWS & CAMPAIGN LIFT\nRating: %.1f/10 · Approx. %s reviews\nEstimated sales: %s units\nOrganic baseline: %s units · Campaign lift: +%s units\nIncremental gross sales: %s · Est. campaign ROI: %.1f%%\nStore: %s · Platform fee: %s · Listing: %s\nGross revenue: %s\nPublisher royalties accrued: %s\nCash payout after advance recoup: %s\nStudio net sales: %s\nPublisher advance: %s · Advance remaining: %s · %s-day term\nCampaign cost: %s · Total launch cost: %s\nCash after launch: %s" % [
		float(forecast.get("review_score", 0.0)),
		_format_integer(int(forecast.get("estimated_review_count", 0))),
		_format_integer(int(forecast.get("target_units", 0))),
		_format_integer(int(forecast.get("organic_target_units", 0))),
		_format_integer(int(forecast.get("campaign_incremental_units", 0))),
		_format_currency(int(forecast.get("estimated_incremental_gross_revenue", 0))),
		float(forecast.get("estimated_campaign_roi", 0.0)) * 100.0,
		str(forecast.get("distribution_name", "Store")),
		_format_currency(int(forecast.get("estimated_platform_fee", 0))),
		_format_currency(int(forecast.get("listing_fee", 0))),
		_format_currency(int(forecast.get("estimated_gross_revenue", 0))),
		_format_currency(int(forecast.get("estimated_publisher_share", 0))),
		_format_currency(int(forecast.get("estimated_publisher_cash_paid", 0))),
		_format_currency(int(forecast.get("estimated_net_revenue", 0))),
		_format_currency(int(forecast.get("publisher_advance", 0))),
		_format_currency(int(forecast.get("estimated_publisher_advance_remaining", 0))),
		_format_integer(int(forecast.get("publisher_contract_term_days", 0))),
		str(forecast.get("contract_terms_name", "Standard Offer")),
		_format_currency(campaign_cost),
		_format_currency(total_launch_cost),
		_format_currency(GameState.cash + int(forecast.get("publisher_advance", 0)) - total_launch_cost)
	]
	if is_instance_valid(game_launch_button):
		game_launch_button.disabled = GameState.cash + int(forecast.get("publisher_advance", 0)) < total_launch_cost


func _on_accept_software_proposal(project_id: String) -> void:
	GameState.accept_software_proposal(project_id)
	_show_startup_projects()


func _on_software_scope_change(project_id: String, change_id: String) -> void:
	if not GameState.request_software_scope_change(project_id, change_id):
		return
	_show_startup_projects()


func _on_accept_software_delivery(project_id: String) -> void:
	GameState.accept_software_delivery(project_id)
	_show_startup_projects()


func _on_advance_project_day_pressed() -> void:
	GameState.advance_day()


func _on_launch_game_pressed(project_id: String) -> void:
	GameState.launch_game_project(project_id, _get_game_launch_config())


func _add_publisher_contract_controls(project: Dictionary, parent: VBoxContainer) -> void:
	var publisher_id := str(project.get("publisher_id", ""))
	var contract_status := str(project.get("publisher_contract_status", ""))
	if contract_status.is_empty():
		contract_status = (
			"active"
			if int(project.get("publisher_contract_term_days", 0)) > 0 and publisher_id != "self_publish"
			else "none"
		)
	if publisher_id.is_empty() or publisher_id == "self_publish" or contract_status == "none":
		return
	var project_id := str(project.get("project_id", ""))
	var remaining_days := maxi(0, int(project.get("publisher_contract_days_remaining", project.get("publisher_contract_term_days", 0))))
	var settlement_fee := maxi(0, int(project.get("publisher_advance_remaining", 0)))
	var panel := _make_card()
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label("PUBLISHER CONTRACT MANAGEMENT", 11, COLOR_ACCENT, true))
	match contract_status:
		"active":
			box.add_child(_make_label(
				"ACTIVE · %s days remaining · %d%% royalty share\nEarly termination requires settling the outstanding advance in full: %s." % [
					_format_integer(remaining_days),
					int(round(float(project.get("publisher_revenue_share", 0.0)) * 100.0)),
					_format_currency(settlement_fee)
				],
				12, COLOR_MUTED, false
			))
			var terminate_button := _make_button("Terminate & Settle · %s" % _format_currency(settlement_fee), false)
			terminate_button.disabled = GameState.cash < settlement_fee
			terminate_button.pressed.connect(_on_terminate_publisher_contract_pressed.bind(project_id))
			box.add_child(terminate_button)
		"expired":
			box.add_child(_make_label(
				"EXPIRED · No further publisher royalty is charged. The outstanding advance remains due until renewed or settled: %s." % _format_currency(settlement_fee),
				12, COLOR_MUTED, false
			))
			var renewal_terms_option := OptionButton.new()
			renewal_terms_option.custom_minimum_size.y = 42
			renewal_terms_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var terms: Variant = GameState.get_game_market_options().get("publisher_contract_terms", [])
			if terms is Array:
				for option in terms:
					renewal_terms_option.add_item(str(option.get("name", "Renewal terms")))
					renewal_terms_option.set_item_metadata(renewal_terms_option.item_count - 1, str(option.get("id", "standard")))
			if renewal_terms_option.item_count > 0:
				renewal_terms_option.select(0)
			box.add_child(renewal_terms_option)
			var renew_button := _make_button("Renew Publisher Contract", true)
			renew_button.disabled = renewal_terms_option.item_count == 0
			renew_button.pressed.connect(_on_renew_publisher_contract_pressed.bind(project_id, renewal_terms_option))
			box.add_child(renew_button)
			var settle_button := _make_button("Close & Settle · %s" % _format_currency(settlement_fee), false)
			settle_button.disabled = GameState.cash < settlement_fee
			settle_button.pressed.connect(_on_terminate_publisher_contract_pressed.bind(project_id))
			box.add_child(settle_button)
		"terminated":
			box.add_child(_make_label(
				"TERMINATED · Outstanding advance settled: %s. No further publisher royalties apply." % _format_currency(
					int(project.get("publisher_advance_buyout_paid", 0))
				),
				12, COLOR_MUTED, false
			))


func _add_post_launch_update_controls(project: Dictionary, parent: VBoxContainer) -> void:
	var project_id := str(project.get("project_id", ""))
	var active_update: Dictionary = project.get("post_launch_update_active", {})
	var history: Array = project.get("post_launch_update_history", [])
	var panel := _make_card()
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label("POST-LAUNCH SUPPORT", 11, COLOR_ACCENT, true))
	box.add_child(_make_label("Quality: %.0f/100 · Player rating: %.1f/10 · Total update spend: %s" % [
		float(project.get("quality_score", 0.0)), float(project.get("review_score", 0.0)),
		_format_currency(int(project.get("post_launch_update_total_costs", 0)))
	], 12, COLOR_MUTED, false))
	if active_update.is_empty():
		var options: Array = GameState.get_game_market_options().get("post_launch_updates", [])
		var selector := OptionButton.new()
		selector.custom_minimum_size.y = 42
		selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var minimum_cost := 0
		for option in options:
			var duration := maxi(1, int(option.get("duration_days", 1)))
			var cost := maxi(0, int(option.get("upfront_cost", 0))) + maxi(0, int(option.get("daily_cost", 0))) * duration
			if minimum_cost == 0 or cost < minimum_cost:
				minimum_cost = cost
			selector.add_item("%s · %d days · %s" % [str(option.get("name", "Update")), duration, _format_currency(cost)])
			selector.set_item_metadata(selector.item_count - 1, str(option.get("id", "")))
		if selector.item_count > 0:
			selector.select(0)
		box.add_child(selector)
		var start_button := _make_button("Start Post-Launch Update", true)
		start_button.disabled = selector.item_count == 0 or GameState.cash < minimum_cost
		start_button.pressed.connect(_on_start_post_launch_update_pressed.bind(project_id, selector))
		selector.item_selected.connect(_on_post_launch_update_selection_changed.bind(options, start_button))
		box.add_child(start_button)
	else:
		box.add_child(_make_label("UPDATE IN PROGRESS · %s\nRemaining: %d/%d days · Prepaid cost: %s" % [
			str(active_update.get("name", "Update")), int(active_update.get("days_remaining", 0)),
			int(active_update.get("duration_days", 1)), _format_currency(int(active_update.get("total_cost", 0)))
		], 12, COLOR_ACCENT, true))
		var progress := ProgressBar.new()
		progress.min_value = 0.0
		progress.max_value = 100.0
		progress.value = 100.0 * float(active_update.get("days_elapsed", 0)) / float(maxi(1, int(active_update.get("duration_days", 1))))
		progress.custom_minimum_size.y = 18
		box.add_child(progress)
	if not history.is_empty():
		box.add_child(_make_label("UPDATE HISTORY & IMPACT", 11, COLOR_ACCENT, true))
		for index in range(maxi(0, history.size() - 3), history.size()):
			var record: Dictionary = history[index]
			box.add_child(_make_label("%s · Day %d–%d · Cost %s\nQuality %+.1f · Rating %+.1f · Reputation %+.1f\nSales during update: %s units · %s gross" % [
				str(record.get("name", "Update")), int(record.get("started_day", 0)), int(record.get("completed_day", 0)),
				_format_currency(int(record.get("total_cost", 0))), float(record.get("quality_delta", 0.0)),
				float(record.get("rating_delta", 0.0)), float(record.get("reputation_delta", 0.0)),
				_format_integer(int(record.get("sales_units_during_update", 0))),
				_format_currency(int(record.get("gross_sales_during_update", 0)))
			], 11, COLOR_MUTED, false))


func _add_franchise_controls(project: Dictionary, parent: VBoxContainer) -> void:
	var project_id := str(project.get("project_id", ""))
	var products: Array = project.get("franchise_products", [])
	var panel := _make_card()
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	box.add_child(_make_label("FRANCHISE MANAGEMENT", 11, COLOR_ACCENT, true))
	var franchise_root_id := str(project.get("game_franchise_root_id", project_id))
	var franchise_summary := GameState.get_game_franchise_summary(franchise_root_id)
	var dlc_count := int(franchise_summary.get("dlc_count", 0))
	var active_products := false
	for product in products:
		if str(product.get("stage", "")) in ["development", "released"]:
			active_products = true
	box.add_child(_make_label("DLC products: %d · Sequels: %d · Franchise net revenue: %s" % [dlc_count, int(franchise_summary.get("sequel_count", 0)), _format_currency(int(franchise_summary.get("total_revenue", 0)))], 12, COLOR_MUTED, false))
	for product in products:
		box.add_child(_make_label("%s · %s · %d/%d days · Units %s · Net %s" % [
			str(product.get("name", "Franchise product")),
			str(product.get("stage", "development")).replace("_", " ").capitalize(),
			int(product.get("duration_days", 0)) - int(product.get("days_remaining", 0)),
			int(product.get("duration_days", 0)),
			_format_integer(int(product.get("sales_units_sold", 0))),
			_format_currency(int(product.get("net_revenue", 0)))
		], 11, COLOR_MUTED, false))
	if not active_products:
		var dlc_options: Array = GameState.get_game_market_options().get("dlc_options", [])
		for option in dlc_options:
			var option_id := str(option.get("id", ""))
			var cost := maxi(0, int(option.get("development_cost", 0)))
			var button := _make_button("Develop %s · %d days · %s" % [
				str(option.get("name", "Expansion")), int(option.get("duration_days", 1)), _format_currency(cost)
			], true)
			button.disabled = GameState.cash < cost
			button.pressed.connect(_on_create_game_dlc_pressed.bind(project_id, option_id))
			box.add_child(button)
		var sequel_button := _make_button("Develop Sequel · Setup %s" % _format_currency(int(round(float(project.get("setup_cost", 0)) * 1.25))), true)
		sequel_button.disabled = not GameState.get_active_project().is_empty() or GameState.cash < int(round(float(project.get("setup_cost", 0)) * 1.25))
		sequel_button.pressed.connect(_on_create_game_sequel_pressed.bind(project_id))
		box.add_child(sequel_button)
	else:
		var advance_button := _make_button("Advance Franchise Day", true)
		advance_button.pressed.connect(_on_advance_project_day_pressed)
		box.add_child(advance_button)


func _on_create_game_dlc_pressed(project_id: String, dlc_id: String) -> void:
	if GameState.create_game_dlc(project_id, dlc_id):
		_show_startup_projects()


func _on_create_game_sequel_pressed(project_id: String) -> void:
	if GameState.create_game_sequel(project_id):
		_show_startup_projects()


func _on_post_launch_update_selection_changed(index: int, options: Array, start_button: Button) -> void:
	if not is_instance_valid(start_button) or index < 0 or index >= options.size():
		return
	var selected: Dictionary = options[index]
	var duration := maxi(1, int(selected.get("duration_days", 1)))
	var total_cost := maxi(0, int(selected.get("upfront_cost", 0))) + maxi(0, int(selected.get("daily_cost", 0))) * duration
	start_button.disabled = GameState.cash < total_cost


func _on_start_post_launch_update_pressed(project_id: String, selector: OptionButton) -> void:
	if not is_instance_valid(selector) or selector.item_count == 0:
		return
	var update_id := str(selector.get_item_metadata(selector.selected))
	if GameState.start_post_launch_update(project_id, update_id):
		_show_startup_projects()


func _on_terminate_publisher_contract_pressed(project_id: String) -> void:
	GameState.terminate_publisher_contract(project_id)


func _on_renew_publisher_contract_pressed(project_id: String, terms_option: OptionButton) -> void:
	if not is_instance_valid(terms_option) or terms_option.item_count == 0:
		return
	var terms_id := str(terms_option.get_item_metadata(terms_option.selected))
	GameState.renew_publisher_contract(project_id, terms_id)


func _show_startup_employees() -> void:
	current_screen = "employees"
	_update_navigation_styles()
	_clear_screen()
	var industry := GameState.get_current_industry()
	screen_host.add_child(_make_label("Startup Team", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Recruit specialists for your %s company. Each role is selected from the industry's own hiring pool." % str(industry.get("name", "technology")),
		13, COLOR_MUTED, false
	))

	var team_panel := _make_card()
	screen_host.add_child(team_panel)
	var team_box := VBoxContainer.new()
	team_box.add_theme_constant_override("separation", 8)
	team_panel.add_child(team_box)
	team_box.add_child(_make_label(
		"YOUR TEAM · %d / %d" % [GameState.hired_employees.size(), GameState.get_employee_capacity()],
		11, COLOR_ACCENT, true
	))
	if GameState.hired_employees.is_empty():
		team_box.add_child(_make_label("No employees hired yet. Start with the specialist who best supports your first project.", 13, COLOR_MUTED, false))
	else:
		for employee in GameState.hired_employees:
			team_box.add_child(_make_label(
				"%s · %s · %s/day" % [
					str(employee.get("name", "Employee")),
					str(employee.get("role", "Specialist")),
					_format_currency(int(employee.get("salary_per_day", 0)))
				], 13, COLOR_TEXT, false
			))

	var candidate_panel := _make_card()
	screen_host.add_child(candidate_panel)
	var candidate_box := VBoxContainer.new()
	candidate_box.add_theme_constant_override("separation", 8)
	candidate_panel.add_child(candidate_box)
	candidate_box.add_child(_make_label("AVAILABLE INDUSTRY CANDIDATES", 11, COLOR_ACCENT, true))
	var candidates := GameState.get_available_candidates()
	if candidates.is_empty():
		candidate_box.add_child(_make_label("No starter candidates remain. More candidates can be recruited as the company grows.", 13, COLOR_MUTED, false))
	else:
		for candidate in candidates:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			candidate_box.add_child(row)
			var details := VBoxContainer.new()
			details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			details.add_child(_make_label(
				str(candidate.get("name", "Candidate")) + " · " + str(candidate.get("role", "Specialist")),
				13, COLOR_TEXT, true
			))
			details.add_child(_make_label(
				"%s · %s/day · %d years experience" % [
					str(candidate.get("specialty", "")),
					_format_currency(int(candidate.get("salary_per_day", 0))),
					int(candidate.get("experience_years", 0))
				], 10, COLOR_MUTED, false
			))
			row.add_child(details)
			var candidate_id := str(candidate.get("id", ""))
			var hire_button := _make_button("Hire · %s" % _format_currency(int(candidate.get("hiring_fee", 0))), false)
			hire_button.custom_minimum_size.x = 160
			hire_button.disabled = not GameState.can_hire_employee(candidate_id)
			hire_button.pressed.connect(_on_hire_employee_pressed.bind(candidate_id))
			row.add_child(hire_button)

	var note := _make_label(
		"One-time hiring fees reduce company cash immediately. Salaries are stored for the shared operating-cost simulation. Office capacity is %d employees." % GameState.get_employee_capacity(),
		10, COLOR_MUTED, false
	)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_host.add_child(note)


func _finance_category_label(category: String) -> String:
	return category.replace("_", " ").capitalize()


func _show_startup_finance() -> void:
	if not GameState.has_new_startup:
		_show_dashboard()
		return
	current_screen = "finance"
	_update_navigation_styles()
	_clear_screen()

	screen_host.add_child(_make_label("COMPANY FINANCE", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Every recorded cash movement is tracked with its category, in-game day, reference, and resulting balance.",
		13, COLOR_MUTED, false
	))

	var summary: Dictionary = GameState.get_finance_summary()
	var overview_panel := _make_card()
	screen_host.add_child(overview_panel)
	var overview_box := VBoxContainer.new()
	overview_box.add_theme_constant_override("separation", 8)
	overview_panel.add_child(overview_box)
	overview_box.add_child(_make_label("CASH POSITION", 11, COLOR_ACCENT, true))
	overview_box.add_child(_make_label(_format_currency(int(summary.get("current_balance", GameState.cash))), 27, COLOR_TEXT, true))
	var totals_row := HBoxContainer.new()
	totals_row.add_theme_constant_override("separation", 10)
	overview_box.add_child(totals_row)
	var income_panel := _make_card()
	income_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	totals_row.add_child(income_panel)
	var income_box := VBoxContainer.new()
	income_box.add_theme_constant_override("separation", 4)
	income_panel.add_child(income_box)
	income_box.add_child(_make_label("OPERATING INCOME", 10, COLOR_MUTED, true))
	income_box.add_child(_make_label(_format_currency(int(summary.get("income_total", 0))), 17, COLOR_ACCENT, true))
	var expense_panel := _make_card()
	expense_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	totals_row.add_child(expense_panel)
	var expense_box := VBoxContainer.new()
	expense_box.add_theme_constant_override("separation", 4)
	expense_panel.add_child(expense_box)
	expense_box.add_child(_make_label("RECORDED EXPENSES", 10, COLOR_MUTED, true))
	expense_box.add_child(_make_label(_format_currency(int(summary.get("expense_total", 0))), 17, COLOR_TEXT, true))
	var funding_panel := _make_card()
	funding_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	totals_row.add_child(funding_panel)
	var funding_box := VBoxContainer.new()
	funding_box.add_theme_constant_override("separation", 4)
	funding_panel.add_child(funding_box)
	funding_box.add_child(_make_label("FINANCING INFLOWS", 10, COLOR_MUTED, true))
	funding_box.add_child(_make_label(_format_currency(int(summary.get("financing_total", 0))), 17, COLOR_ACCENT, true))

	var net_flow := int(summary.get("net_cash_flow", 0))
	var net_sign := "+" if net_flow >= 0 else "−"
	overview_box.add_child(_make_label(
		"Net cash movement: %s%s · Transactions: %d" % [
			net_sign, _format_currency(abs(net_flow)), int(summary.get("transaction_count", 0))
		], 12, COLOR_MUTED, false
	))
	var reconciliation_delta := int(summary.get("reconciliation_delta", 0))
	var reconciliation_text := "Ledger reconciles with current cash."
	var reconciliation_color := COLOR_ACCENT
	if reconciliation_delta != 0:
		reconciliation_text = "Balance difference detected: %s" % _format_currency(abs(reconciliation_delta))
		reconciliation_color = Color("#a04a3d")
	overview_box.add_child(_make_label(reconciliation_text, 11, reconciliation_color, true))

	var category_panel := _make_card()
	screen_host.add_child(category_panel)
	var category_box := VBoxContainer.new()
	category_box.add_theme_constant_override("separation", 7)
	category_panel.add_child(category_box)
	category_box.add_child(_make_label("CATEGORY BREAKDOWN", 11, COLOR_ACCENT, true))
	var categories: Dictionary = summary.get("categories", {})
	var category_keys: Array = categories.keys()
	category_keys.sort()
	if category_keys.is_empty():
		category_box.add_child(_make_label("No categorized transactions yet.", 12, COLOR_MUTED, false))
	else:
		for category_key in category_keys:
			var category_id := str(category_key)
			var totals: Dictionary = categories.get(category_id, {})
			var income := int(totals.get("income", 0))
			var expense := int(totals.get("expense", 0))
			var financing := int(totals.get("financing", 0))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			category_box.add_child(row)
			var name_label := _make_label(_finance_category_label(category_id), 12, COLOR_TEXT, true)
			name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(name_label)
			row.add_child(_make_label("In %s" % _format_currency(income + financing), 11, COLOR_ACCENT, false))
			row.add_child(_make_label("Out %s" % _format_currency(expense), 11, COLOR_MUTED, false))

	var entries_panel := _make_card()
	screen_host.add_child(entries_panel)
	var entries_box := VBoxContainer.new()
	entries_box.add_theme_constant_override("separation", 7)
	entries_panel.add_child(entries_box)
	entries_box.add_child(_make_label("RECENT TRANSACTIONS", 11, COLOR_ACCENT, true))
	var entries := GameState.get_finance_entries("", 40)
	if entries.is_empty():
		entries_box.add_child(_make_label("No transactions recorded yet.", 12, COLOR_MUTED, false))
	else:
		for entry in entries:
			var entry_type := str(entry.get("type", ""))
			var amount := int(entry.get("amount", 0))
			var amount_text := "—"
			var amount_color := COLOR_MUTED
			if entry_type == "expense":
				amount_text = "−" + _format_currency(amount)
				amount_color = Color("#a04a3d")
			elif entry_type == "income":
				amount_text = "+" + _format_currency(amount)
				amount_color = COLOR_ACCENT
			elif entry_type == "financing":
				amount_text = "+" + _format_currency(amount) + " · Funding"
				amount_color = COLOR_ACCENT_DARK
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			entries_box.add_child(row)
			var details := VBoxContainer.new()
			details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			details.add_child(_make_label(
				"Day %02d · %s" % [int(entry.get("day", 1)), str(entry.get("description", "Transaction"))],
				12, COLOR_TEXT, true
			))
			details.add_child(_make_label(
				"%s · %s" % [
					_finance_category_label(str(entry.get("category", "uncategorized"))),
					str(entry.get("transaction_id", ""))
				], 10, COLOR_MUTED, false
			))
			row.add_child(details)
			var amount_label := _make_label(amount_text, 12, amount_color, true)
			amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(amount_label)

	var ledger_note := _make_label(
		"Financing (such as initial founder capital or a recoupable publisher advance) is shown separately from operating income. Historical activity before ledger activation is represented by an opening balance, not reconstructed transactions.",
		10, COLOR_MUTED, false
	)
	ledger_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_host.add_child(ledger_note)




func _show_startup_opportunities() -> void:
	if not GameState.has_new_startup:
		_show_dashboard()
		return
	current_screen = "opportunities"
	_update_navigation_styles()
	_clear_screen()
	GameState.refresh_business_opportunities()
	screen_host.add_child(_make_label("BUSINESS OPPORTUNITIES", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Meet clients, investors, and local programs. Offers depend on your industry, reputation, and completed work. Accepting an offer can start a project, add funding, or change company ownership.",
		13, COLOR_MUTED, false
	))

	var opportunities := GameState.get_business_opportunities()
	if opportunities.is_empty():
		var empty_panel := _make_card()
		screen_host.add_child(empty_panel)
		var empty_box := VBoxContainer.new()
		empty_panel.add_child(empty_box)
		empty_box.add_child(_make_label("No active offers right now", 18, COLOR_TEXT, true))
		empty_box.add_child(_make_label(
			"Advance the business by completing projects and improving your reputation. New leads and funding offers can become available as the company grows.",
			12, COLOR_MUTED, false
		))
	else:
		for opportunity in opportunities:
			var opportunity_id := str(opportunity.get("opportunity_id", ""))
			var opportunity_panel := _make_card()
			screen_host.add_child(opportunity_panel)
			var opportunity_box := VBoxContainer.new()
			opportunity_box.add_theme_constant_override("separation", 7)
			opportunity_panel.add_child(opportunity_box)
			opportunity_box.add_child(_make_label(
				str(opportunity.get("title", "Business Opportunity")),
				18, COLOR_TEXT, true
			))
			opportunity_box.add_child(_make_label(
				"%s · Expires Day %02d" % [
					str(opportunity.get("source_name", "Nova City Network")),
					int(opportunity.get("expires_day", GameState.current_day))
				], 10, COLOR_ACCENT, true
			))
			var description := _make_label(str(opportunity.get("description", "")), 12, COLOR_MUTED, false)
			description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			opportunity_box.add_child(description)

			match str(opportunity.get("type", "")):
				"client_contract":
					var by_industry: Dictionary = opportunity.get("project_template_by_industry", {})
					var template := GameState.get_project_template(str(by_industry.get(GameState.selected_industry_id, "")))
					opportunity_box.add_child(_make_label(
						"Project: %s · Setup: %s" % [
							str(template.get("name", "Industry Project")),
							_format_currency(int(template.get("setup_cost", 0)))
						], 12, COLOR_TEXT, true
					))
				"equity_investment":
					opportunity_box.add_child(_make_label(
						"Funding: %s · Investor ownership: %.1f%%" % [
							_format_currency(int(opportunity.get("funding_amount", 0))),
							float(opportunity.get("equity_percent", 0.0))
						], 13, COLOR_ACCENT, true
					))
				"grant":
					opportunity_box.add_child(_make_label(
						"Non-dilutive funding: %s" % _format_currency(int(opportunity.get("funding_amount", 0))),
						13, COLOR_ACCENT, true
					))

			var action_row := HBoxContainer.new()
			action_row.add_theme_constant_override("separation", 8)
			opportunity_box.add_child(action_row)
			var accept_button := _make_button("Accept Offer", true)
			accept_button.disabled = not GameState.can_accept_business_opportunity(opportunity_id)
			accept_button.pressed.connect(_on_business_opportunity_response.bind(opportunity_id, true))
			action_row.add_child(accept_button)
			var decline_button := _make_button("Decline", false)
			decline_button.pressed.connect(_on_business_opportunity_response.bind(opportunity_id, false))
			action_row.add_child(decline_button)

	var note := _make_label(
		"Investor funding issues new ownership shares and dilutes the founder. Grants do not change ownership. Client leads start an industry project; Software House contracts still require explicit proposal acceptance in the Projects screen.",
		10, COLOR_MUTED, false
	)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_host.add_child(note)


func _on_business_opportunity_response(opportunity_id: String, accept: bool) -> void:
	if not GameState.respond_to_business_opportunity(opportunity_id, accept):
		_show_startup_opportunities()


func _show_startup_career() -> void:
	if not GameState.has_new_startup:
		_show_dashboard()
		return
	current_screen = "career"
	_update_navigation_styles()
	_clear_screen()
	var profile: Dictionary = GameState.get_career_profile()
	var current_tier: Dictionary = profile.get("current_tier", {})
	var next_tier: Dictionary = profile.get("next_tier", {})
	screen_host.add_child(_make_label("CAREER PROGRESSION", 28, COLOR_TEXT, true))
	screen_host.add_child(_make_label(
		"Your business career grows through delivered work, operating revenue, company reputation, and team size.",
		13, COLOR_MUTED, false
	))

	var current_panel := _make_card()
	screen_host.add_child(current_panel)
	var current_box := VBoxContainer.new()
	current_box.add_theme_constant_override("separation", 8)
	current_panel.add_child(current_box)
	current_box.add_child(_make_label("CURRENT CAREER TIER", 11, COLOR_ACCENT, true))
	current_box.add_child(_make_label(str(current_tier.get("name", "Beginner")), 25, COLOR_TEXT, true))
	var current_description := _make_label(str(current_tier.get("description", "")), 12, COLOR_MUTED, false)
	current_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	current_box.add_child(current_description)
	current_box.add_child(_make_label(
		"Tier %d of %d" % [int(profile.get("tier_index", 0)) + 1, int(profile.get("tier_count", 7))],
		11, COLOR_MUTED, false
	))

	if next_tier.is_empty():
		current_box.add_child(_make_label("Highest career tier reached.", 14, COLOR_ACCENT, true))
	else:
		var next_panel := _make_card()
		screen_host.add_child(next_panel)
		var next_box := VBoxContainer.new()
		next_box.add_theme_constant_override("separation", 7)
		next_panel.add_child(next_box)
		next_box.add_child(_make_label("NEXT: " + str(next_tier.get("name", "Next Tier")), 15, COLOR_TEXT, true))
		var progress := ProgressBar.new()
		progress.min_value = 0.0
		progress.max_value = 100.0
		progress.value = float(profile.get("progress_to_next", 0.0)) * 100.0
		progress.show_percentage = true
		progress.custom_minimum_size.y = 18
		next_box.add_child(progress)
		for requirement in profile.get("requirements", []):
			var passed := bool(requirement.get("met", false))
			var requirement_label := _make_label(
				"%s · %s / %s" % [
					"✓" if passed else "○",
					_format_integer(int(requirement.get("current", 0))),
					_format_integer(int(requirement.get("target", 0)))
				], 12, COLOR_ACCENT if passed else COLOR_MUTED, false
			)
			next_box.add_child(requirement_label)
			var title_label := _make_label(str(requirement.get("label", "Requirement")), 10, COLOR_MUTED, false)
			next_box.add_child(title_label)

	var metrics_panel := _make_card()
	screen_host.add_child(metrics_panel)
	var metrics_box := VBoxContainer.new()
	metrics_box.add_theme_constant_override("separation", 7)
	metrics_panel.add_child(metrics_box)
	metrics_box.add_child(_make_label("CAREER RECORD", 11, COLOR_ACCENT, true))
	metrics_box.add_child(_make_label("Lifetime revenue: %s" % _format_currency(GameState.lifetime_revenue), 13, COLOR_TEXT, false))
	metrics_box.add_child(_make_label("Company reputation: %.1f / 100" % GameState.business_reputation, 13, COLOR_TEXT, false))
	metrics_box.add_child(_make_label("Employees: %d · Completed products/projects: %d" % [
		GameState.hired_employees.size(),
		GameState.get_completed_project_count()
	], 13, COLOR_TEXT, false))

	var ownership_panel := _make_card()
	screen_host.add_child(ownership_panel)
	var ownership_box := VBoxContainer.new()
	ownership_box.add_theme_constant_override("separation", 6)
	ownership_panel.add_child(ownership_box)
	ownership_box.add_child(_make_label("COMPANY OWNERSHIP", 11, COLOR_ACCENT, true))
	var ownership: Array = GameState.startup_company.get("ownership", [])
	for owner in ownership:
		ownership_box.add_child(_make_label(
			"%s · %.1f%%" % [
				str(owner.get("name", owner.get("owner_id", "Owner"))),
				float(owner.get("share_percent", 0.0))
			], 12, COLOR_TEXT, false
		))


func _show_startup_city() -> void:
	current_screen = "city"
	_update_navigation_styles()
	_clear_screen()
	_add_world_toolbar(false)

	var world_stage := Control.new()
	world_stage.name = "NovaCityWorldStage"
	world_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	world_stage.custom_minimum_size = Vector2(640, 360)
	world_stage.clip_contents = true
	screen_host.add_child(world_stage)

	city_map = CityMapScript.new()
	city_map.name = "NovaCityMap"
	city_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	city_map.set_startup_mode(true)
	city_map.set_selected_property(GameState.startup_office_id)
	city_map.property_selected.connect(_on_startup_office_selected)
	world_stage.add_child(city_map)

	var city_tray := PanelContainer.new()
	city_tray.name = "CityLocationTray"
	city_tray.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	city_tray.offset_left = 10
	city_tray.offset_top = -104
	city_tray.offset_right = -10
	city_tray.offset_bottom = -8
	city_tray.custom_minimum_size.y = 88
	city_tray.add_theme_stylebox_override("panel", _panel_style(Color("#f4e7c7"), 5))
	world_stage.add_child(city_tray)

	var tray_row := HBoxContainer.new()
	tray_row.add_theme_constant_override("separation", 12)
	city_tray.add_child(tray_row)

	var city_copy := VBoxContainer.new()
	city_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	city_copy.add_theme_constant_override("separation", 2)
	tray_row.add_child(city_copy)
	city_copy.add_child(_make_label("LOCATION", 9, COLOR_ACCENT, true))
	startup_city_detail_label = _make_label("Tap a building to inspect this district.", 11, COLOR_TEXT, true)
	startup_city_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	city_copy.add_child(startup_city_detail_label)
	var city_hint := _make_label("Tap an open street tile to walk around Nova City.", 9, COLOR_MUTED, false)
	city_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	city_copy.add_child(city_hint)

	var enter_office_button := _make_button("ENTER OFFICE", true)
	enter_office_button.custom_minimum_size = Vector2(136, 42)
	enter_office_button.pressed.connect(_show_startup_office)
	tray_row.add_child(enter_office_button)

	var company_button := _make_button("COMPANY", false)
	company_button.custom_minimum_size = Vector2(108, 42)
	company_button.pressed.connect(_show_startup_dashboard)
	tray_row.add_child(company_button)

	_on_startup_office_selected(GameState.startup_office_id)




func _on_startup_office_selected(office_id: String) -> void:
	var office := GameState.get_startup_office(office_id)
	if office.is_empty() or not is_instance_valid(startup_city_detail_label):
		return
	var is_owned := office_id == GameState.startup_office_id
	startup_city_detail_label.text = "%s\n%s\n\n%s\n\nDeposit: %s\nRent: %s/day\nCapacity: %d employees\n\n%s" % [
		str(office.get("name", "Office")),
		str(office.get("district", "Nova City")),
		"YOUR STARTUP OFFICE" if is_owned else "POTENTIAL EXPANSION LOCATION",
		_format_currency(int(office.get("deposit", 0))),
		_format_currency(int(office.get("daily_rent", 0))),
		int(office.get("employee_capacity", 0)),
		str(office.get("description", ""))
	]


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
	var world_mode := GameState.has_new_startup and current_screen in ["office", "city"]
	_set_world_presentation(world_mode)
	for title in nav_buttons.keys():
		var button: Button = nav_buttons[title]
		var active: bool = (str(title) == "Nova City" and current_screen == "city") or (str(title) == "Office" and current_screen == "office") or (str(title) == "Dashboard" and current_screen == "dashboard") or (str(title) == "Employees" and current_screen == "employees") or (str(title) == "Projects" and current_screen == "projects") or (str(title) == "Finance" and current_screen == "finance") or (str(title) == "Opportunities" and current_screen == "opportunities") or (str(title) == "Career" and current_screen == "career")
		button.add_theme_stylebox_override("normal", _panel_style(COLOR_SOFT_GREEN if active else COLOR_PANEL, 9))
		button.add_theme_stylebox_override("hover", _panel_style(Color("#dce8df"), 9))
		button.add_theme_stylebox_override("pressed", _panel_style(Color("#d2e0d6"), 9))
		button.add_theme_stylebox_override("disabled", _panel_style(COLOR_PANEL, 9))
		button.add_theme_color_override("font_color", COLOR_ACCENT if active else COLOR_MUTED)
		button.add_theme_color_override("font_disabled_color", COLOR_MUTED)

	if is_instance_valid(sidebar_container):
		sidebar_container.visible = not world_mode


func _on_navigation_pressed(screen: String) -> void:
	match screen:
		"city":
			_show_city()
		"office":
			_show_startup_office()
		"employees":
			_show_employees()
		"projects":
			if GameState.has_new_startup:
				_show_startup_projects()
			else:
				_show_dashboard()
		"finance":
			_show_startup_finance()
		"opportunities":
			_show_startup_opportunities()
		"career":
			_show_startup_career()
		"office_upgrades":
			_show_startup_office_upgrades()
		_:
			_show_dashboard()




func _on_game_state_changed() -> void:
	_refresh_header()
	if GameState.has_new_startup:
		match current_screen:
			"city":
				_show_startup_city()
			"office":
				_show_startup_office()
			"employees":
				_show_startup_employees()
			"projects":
				_show_startup_projects()
			"finance":
				_show_startup_finance()
			"opportunities":
				_show_startup_opportunities()
			"career":
				_show_startup_career()
			"office_upgrades":
				_show_startup_office_upgrades()
			_:
				_show_startup_dashboard()
	elif GameState.legacy_mode:
		match current_screen:
			"city":
				_show_city()
			"employees":
				_show_employees()
			_:
				_show_dashboard()
	else:
		_show_new_game()


func _set_world_presentation(enabled: bool) -> void:
	if not is_instance_valid(outer_container):
		return

	var margin := 6 if enabled else 22
	outer_container.add_theme_constant_override("margin_left", margin)
	outer_container.add_theme_constant_override("margin_right", margin)
	outer_container.add_theme_constant_override("margin_top", 5 if enabled else 16)
	outer_container.add_theme_constant_override("margin_bottom", 5 if enabled else 16)
	page_container.add_theme_constant_override("separation", 5 if enabled else 14)
	header_container.add_theme_constant_override("separation", 10 if enabled else 18)
	header_container.custom_minimum_size.y = 38 if enabled else 0
	body_container.add_theme_constant_override("separation", 0 if enabled else 14)
	content_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if enabled else ScrollContainer.SCROLL_MODE_AUTO
	screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL if enabled else Control.SIZE_SHRINK_BEGIN
	screen_host.add_theme_constant_override("separation", 5 if enabled else 12)

	if is_instance_valid(brand_label):
		brand_label.text = str(GameState.startup_company.get("name", "EMPIRE TYCOON")) if enabled else "EMPIRE TYCOON"
		brand_label.add_theme_font_size_override("font_size", 15 if enabled else 25)
		brand_label.add_theme_color_override("font_color", COLOR_TEXT)
	if is_instance_valid(day_label):
		day_label.add_theme_font_size_override("font_size", 13 if enabled else 16)
	if is_instance_valid(cash_label):
		cash_label.add_theme_font_size_override("font_size", 15 if enabled else 19)


func _refresh_header() -> void:
	if is_instance_valid(brand_label) and GameState.has_new_startup and current_screen in ["office", "city"]:
		brand_label.text = str(GameState.startup_company.get("name", "EMPIRE TYCOON"))
	if is_instance_valid(day_label):
		day_label.text = "DAY %02d" % GameState.current_day
	if is_instance_valid(cash_label):
		cash_label.text = _format_currency(GameState.cash)


func _clear_screen() -> void:
	for child in screen_host.get_children():
		screen_host.remove_child(child)
		child.queue_free()


func _show_dashboard() -> void:
	if GameState.has_new_startup:
		_show_startup_dashboard()
		return
	if not GameState.legacy_mode:
		_show_new_game()
		return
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
	if GameState.has_new_startup:
		_show_startup_employees()
		return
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
	if GameState.has_new_startup:
		_show_startup_city()
		return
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



func _format_integer(value: int) -> String:
	var raw := str(maxi(0, value))
	var result := ""
	for index in range(raw.length()):
		if index > 0 and (raw.length() - index) % 3 == 0:
			result += "."
		result += raw.substr(index, 1)
	return result


func _format_currency(amount: int) -> String:
	var digits := str(absi(amount))
	var groups := PackedStringArray()
	while digits.length() > 3:
		groups.insert(0, digits.right(3))
		digits = digits.left(digits.length() - 3)
	groups.insert(0, digits)
	var prefix := "-" if amount < 0 else ""
	return "%sRp %s" % [prefix, ".".join(groups)]
