extends SceneTree

const OfficeInterior = preload("res://scripts/world/office_interior.gd")
const CityMap = preload("res://scripts/world/city_map.gd")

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

	# This is a data-contract smoke test. Do not instantiate Control nodes here:
	# node lifecycle and texture rendering belong to the actual main-scene test.
	if OfficeInterior.get_visual_style() != "original-kairosoft-inspired-pixel-art":
		checks_passed = false
	if CityMap.get_visual_style() != "original-kairosoft-inspired-pixel-art":
		checks_passed = false

	var ids := OfficeInterior.get_interactable_ids()
	if ids.size() != EXPECTED_INTERACTIONS.size():
		checks_passed = false

	for expected_id in EXPECTED_INTERACTIONS:
		if not ids.has(expected_id):
			checks_passed = false
		var info := OfficeInterior.get_interactable_info(expected_id)
		if info.is_empty():
			checks_passed = false
			continue

		for required_key in ["label", "description", "action_label", "bounds", "stand_position"]:
			if not info.has(required_key):
				checks_passed = false

		var bounds: Rect2 = info.get("bounds", Rect2())
		var stand: Vector2 = info.get("stand_position", Vector2(-1, -1))
		if bounds.position.x < 0.0 or bounds.position.y < 0.0:
			checks_passed = false
		if bounds.end.x > 1.0 or bounds.end.y > 1.0:
			checks_passed = false
		if stand.x < 0.0 or stand.x > 1.0 or stand.y < 0.0 or stand.y > 1.0:
			checks_passed = false
		if bounds.has_point(stand):
			checks_passed = false

	var appearance_options := OfficeInterior.get_appearance_options()
	var appearance_ids: Array = []
	for option in appearance_options:
		appearance_ids.append(str(option.get("id", "")))
	if appearance_ids != ["classic", "creative", "modern"]:
		checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon pixel-world contract smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon pixel-world contracts passed: office/city visual style, six interaction hotspots, safe walk targets, and founder appearance presets.")
	quit(0)
