extends SceneTree

const Economy = preload("res://scripts/economy/economy_simulation.gd")

func _init() -> void:
	var baseline: Dictionary = Economy.calculate_day(
		"restaurant", 1, 1.0, 1350000, 600000, 120000, 0, 1.0
	)
	var with_staff: Dictionary = Economy.calculate_day(
		"restaurant", 1, 1.0, 1350000, 600000, 120000, 85000, 1.0735
	)
	var properties: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/properties/nova_city_properties.json"))
	var employees: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/employees/starter_candidates.json"))

	var checks_passed := true
	if int(baseline.get("revenue", 0)) <= 0:
		checks_passed = false
	if int(baseline.get("costs", 0)) != 720000:
		checks_passed = false
	if int(with_staff.get("revenue", 0)) <= int(baseline.get("revenue", 0)):
		checks_passed = false
	if int(with_staff.get("costs", 0)) <= int(baseline.get("costs", 0)):
		checks_passed = false
	if not (properties is Array) or properties.size() != 3:
		checks_passed = false
	if not (employees is Array) or employees.size() < 4:
		checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon economy/data smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon smoke tests passed: economy, property catalog, employee catalog.")
	quit(0)
