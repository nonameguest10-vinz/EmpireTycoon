extends SceneTree

const IndustryCatalog = preload("res://scripts/core/industry_catalog.gd")
const CompanyModel = preload("res://scripts/core/company_model.gd")
const GameStateScript = preload("res://scripts/core/game_state.gd")

const SECTORS_PATH := "res://data/business_sectors/business_sectors.json"
const OFFICES_PATH := "res://data/properties/startup_offices.json"
const CANDIDATES_PATH := "res://data/employees/technology_candidates.json"


func _init() -> void:
	var industries := IndustryCatalog.load_starting_industries()
	var industry_errors := IndustryCatalog.validate_catalog(industries)
	var sectors: Variant = _load_json(SECTORS_PATH)
	var offices: Variant = _load_json(OFFICES_PATH)
	var candidates: Variant = _load_json(CANDIDATES_PATH)
	var checks_passed := industry_errors.is_empty()
	var legacy_v3 := {
		"save_version": 3,
		"business_active": true,
		"rented_property_id": "cedar_shop"
	}
	var legacy_resaved_v4 := {
		"save_version": 4,
		"legacy_mode": true,
		"business_active": true,
		"rented_property_id": "cedar_shop"
	}
	var new_startup_v4 := {
		"save_version": 4,
		"legacy_mode": false,
		"startup_company": {"company_id": "new_company"}
	}
	if not GameStateScript.is_legacy_save_data(legacy_v3):
		checks_passed = false
	if not GameStateScript.is_legacy_save_data(legacy_resaved_v4):
		checks_passed = false
	if GameStateScript.is_legacy_save_data(new_startup_v4):
		checks_passed = false

	if industries.size() != 5:
		checks_passed = false
	if not (sectors is Array) or sectors.size() < 8:
		checks_passed = false
	if not (offices is Array) or offices.size() < 3:
		checks_passed = false
	if not (candidates is Array) or candidates.size() < 10:
		checks_passed = false

	var office_list: Array = offices if offices is Array else []
	var candidate_list: Array = candidates if candidates is Array else []
	for industry in industries:
		var industry_id := str(industry.get("id", ""))
		var compatible_office_found := false
		for office in office_list:
			if str(office.get("office_type", "")) == str(industry.get("office_type", "")):
				compatible_office_found = true
		if not compatible_office_found:
			checks_passed = false

		var matching_candidate_found := false
		var available_roles: Variant = industry.get("available_roles", [])
		for candidate in candidate_list:
			if str(candidate.get("industry_id", "")) == industry_id and available_roles is Array:
				if available_roles.has(str(candidate.get("role_id", ""))):
					matching_candidate_found = true
		if not matching_candidate_found:
			checks_passed = false

		var startup := CompanyModel.create_startup(
			"company_test_%s" % industry_id,
			"Test %s" % str(industry.get("name", "Startup")),
			industry,
			"character_founder",
			3
		)
		if CompanyModel.validate_company(startup).size() > 0:
			checks_passed = false
		if str(startup.get("industry_id", "")) != industry_id:
			checks_passed = false
		if int(startup.get("cash", 0)) != int(industry.get("starting_cash", -1)):
			checks_passed = false

	if not checks_passed:
		for error in industry_errors:
			push_error(str(error))
		push_error("Empire Tycoon startup foundation smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon startup foundation tests passed: five industries, offices, candidates, sectors, and company ownership.")
	quit(0)


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
