extends SceneTree

const OFFICE_PATH := "res://scripts/world/office_interior.gd"
const CITY_PATH := "res://scripts/world/city_map.gd"

const EXPECTED_INTERACTIONS := [
	"founder_desk",
	"workstation",
	"meeting_room",
	"recruitment_npc",
	"business_advisor_npc",
	"city_exit"
]


func _init() -> void:
	var checks_passed := true
	var office_source := FileAccess.get_file_as_string(OFFICE_PATH)
	var city_source := FileAccess.get_file_as_string(CITY_PATH)
	var main_source := FileAccess.get_file_as_string("res://scripts/main/main.gd")

	if office_source.is_empty() or city_source.is_empty() or main_source.is_empty():
		push_error("Pixel-world source files could not be read.")
		quit(1)
		return

	for required_ui_contract in ["func _set_world_presentation", "func _show_startup_office_upgrades", "Control.PRESET_BOTTOM_WIDE", "var world_mode := GameState.has_new_startup"]:
		if not main_source.contains(required_ui_contract):
			checks_passed = false

	# Keep this CI check source-based: importing or instantiating Control nodes
	# in a headless contract test is not required to verify the world contract.
	if not office_source.contains('static func get_visual_style() -> String:'):
		checks_passed = false
	if not city_source.contains('static func get_visual_style() -> String:'):
		checks_passed = false
	if not office_source.contains('"original-kairosoft-inspired-pixel-art"'):
		checks_passed = false
	if not city_source.contains('"original-kairosoft-inspired-pixel-art"'):
		checks_passed = false

	for interaction_id in EXPECTED_INTERACTIONS:
		if not office_source.contains('"id": "' + interaction_id + '"'):
			checks_passed = false

	for required_contract in [
		"func request_interaction(",
		"func _try_complete_pending_interaction()",
		"signal interaction_ready(interactable_id: String)",
		"func set_founder_appearance(",
		"func set_employee_count(",
		"func _render_pixel_world()",
		"func _refresh_avatar_texture()"
	]:
		if not office_source.contains(required_contract):
			checks_passed = false

	for required_contract in [
		"signal property_selected(property_id: String)",
		"func _handle_tap(",
		"func _is_walkable(",
		"func _render_pixel_city()",
		"func _refresh_avatar_texture()"
	]:
		if not city_source.contains(required_contract):
			checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon pixel-world source contract smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon pixel-world source contracts passed: visual direction, six office interactions, founder/team APIs, city navigation and world renderers.")
	quit(0)
