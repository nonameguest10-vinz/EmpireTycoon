extends SceneTree

const IndustryCatalog = preload("res://scripts/core/industry_catalog.gd")
const CompanyModel = preload("res://scripts/core/company_model.gd")

const SECTORS_PATH := "res://data/business_sectors/business_sectors.json"
const OFFICES_PATH := "res://data/properties/startup_offices.json"


func _init() -> void:
	var industries := IndustryCatalog.load_starting_industries()
	var industry_errors := IndustryCatalog.validate_catalog(industries)
	var sectors: Variant = _load_json(SECTORS_PATH)
	var offices: Variant = _load_json(OFFICES_PATH)
	var checks_passed := industry_errors.is_empty()

	if industries.size() != 5:
		checks_passed = false
	if not (sectors is Array) or sectors.size() < 8:
		checks_passed = false
	if not (offices is Array) or offices.size() < 3:
		checks_passed = false

	var game_dev := IndustryCatalog.get_industry(industries, "game_dev")
	if game_dev.is_empty():
		checks_passed = false
	else:
		var startup := CompanyModel.create_startup(
			"company_test_001",
			"Test Game Studio",
			game_dev,
			"character_founder",
			3
		)
		if CompanyModel.validate_company(startup).size() > 0:
			checks_passed = false
		if str(startup.get("industry_id", "")) != "game_dev":
			checks_passed = false
		if int(startup.get("cash", 0)) != int(game_dev.get("starting_cash", -1)):
			checks_passed = false

	if not checks_passed:
		for error in industry_errors:
			push_error(str(error))
		push_error("Empire Tycoon startup foundation smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon startup foundation tests passed: industries, business sectors, offices, and company model.")
	quit(0)


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
