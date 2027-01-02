extends SceneTree

const GameStateScript = preload("res://scripts/core/game_state.gd")
const FinanceLedger = preload("res://scripts/economy/finance_ledger.gd")

const TEST_SAVE_PATH := "user://empire_tycoon_roundtrip_test.json"
const TEST_BACKUP_PATH := "user://empire_tycoon_roundtrip_test.backup.json"


func _init() -> void:
	_remove_test_files()
	var failures: Array = []

	var original: Variant = _create_test_state()
	_check(original.has_new_startup == false, "Fresh test GameState unexpectedly loaded a startup.", failures)
	_check(FileAccess.file_exists(TEST_SAVE_PATH) == false, "The isolated test save path was not applied.", failures)

	var started: bool = original.start_new_game(
		"QA Founder",
		"Female",
		"software_house",
		"Roundtrip Software",
		"nova_coworking"
	)
	_check(started, "Could not create the Software House test startup.", failures)
	if not started:
		_finish(original, null, null, null, failures)
		return

	original.set_avatar_style("modern")
	_check(original.hire_employee("soft_dev_01"), "Could not hire the Software Developer test candidate.", failures)
	_check(original.hire_employee("soft_ux_01"), "Could not hire the UI/UX Designer test candidate.", failures)
	_check(original.create_project("client_application", "Roundtrip CRM"), "Could not create the Software House test project.", failures)

	var project_id := ""
	var projects_before: Array = original.get_projects()
	_check(projects_before.size() == 1, "Expected one project before save.", failures)
	if projects_before.size() == 1:
		project_id = str(projects_before[0].get("project_id", ""))
		_check(original.accept_software_proposal(project_id), "Could not accept the Software House proposal.", failures)

	# Advance an accepted project so persistence covers a live simulation day,
	# including project operating costs, rent, and payroll ledger entries.
	original.advance_day()
	_check(int(original.current_day) == 2, "The accepted Software House project did not advance one simulation day.", failures)

	# Force the most recent complete snapshot into both the primary and backup files.
	original._save_game()
	var expected_cash: int = int(original.cash)
	var expected_company: Dictionary = original.startup_company.duplicate(true)
	var expected_employees: Array = original.hired_employees.duplicate(true)
	var expected_projects: Array = original.get_projects()
	var expected_ledger: Array = original.finance_ledger.duplicate(true)
	var expected_candidates: Array = original.available_candidate_ids.duplicate(true)
	var expected_style: String = str(original.avatar_style_id)
	var expected_day: int = int(original.current_day)
	var expected_next_transaction_id: int = int(original.next_finance_transaction_id)
	_check(expected_projects.size() == 1 and not project_id.is_empty(), "Project snapshot was incomplete.", failures)
	_check(expected_ledger.size() >= 8, "Expected funding, office, hiring, project, operating-cost, rent, and payroll entries in the finance ledger.", failures)
	_check(FinanceLedger.validate_entries(expected_ledger).is_empty(), "Finance ledger snapshot failed validation.", failures)
	var daily_categories: Array = []
	for entry in expected_ledger:
		if int(entry.get("day", 0)) == expected_day:
			daily_categories.append(str(entry.get("category", "")))
	for required_category in ["project_operating_cost", "office_rent", "payroll"]:
		_check(daily_categories.has(required_category), "Missing daily finance category: %s." % required_category, failures)
	var expected_summary: Dictionary = original.get_finance_summary()
	_check(int(expected_summary.get("reconciliation_delta", 1)) == 0, "Original GameState ledger does not reconcile to cash.", failures)
	_check(FileAccess.file_exists(TEST_SAVE_PATH), "Primary test save file was not written.", failures)
	_check(FileAccess.file_exists(TEST_BACKUP_PATH), "Backup test save file was not written.", failures)

	var loaded: Variant = _create_test_state()
	_check(loaded.has_new_startup, "Round-trip load did not restore startup state.", failures)
	_check(int(loaded.cash) == expected_cash, "Round-trip load changed company cash.", failures)
	_check(str(loaded.player_name) == "QA Founder" and str(loaded.avatar_style_id) == expected_style, "Round-trip load changed founder identity or appearance.", failures)
	_check(int(loaded.current_day) == expected_day, "Round-trip load changed the current day.", failures)
	_check(str(loaded.selected_industry_id) == "software_house" and str(loaded.startup_office_id) == "nova_coworking", "Round-trip load changed the selected industry or office.", failures)
	_check(_same_json(loaded.available_candidate_ids, expected_candidates), "Round-trip load changed available candidate IDs.", failures)
	_check(int(loaded.next_finance_transaction_id) == expected_next_transaction_id, "Round-trip load changed the next finance transaction ID.", failures)
	if not _same_json(loaded.startup_company, expected_company):
		_debug_difference("Round-trip company", expected_company, loaded.startup_company)
	_check(_same_json(loaded.startup_company, expected_company), "Round-trip load changed company state.", failures)
	if not _same_json(loaded.hired_employees, expected_employees):
		_debug_difference("Round-trip employees", expected_employees, loaded.hired_employees)
	_check(_same_json(loaded.hired_employees, expected_employees), "Round-trip load changed hired employees.", failures)
	if not _same_json(loaded.get_projects(), expected_projects):
		_debug_difference("Round-trip projects", expected_projects, loaded.get_projects())
	_check(_same_json(loaded.get_projects(), expected_projects), "Round-trip load changed project lifecycle state.", failures)
	if not _same_json(loaded.finance_ledger, expected_ledger):
		_debug_difference("Round-trip finance ledger", expected_ledger, loaded.finance_ledger)
	_check(_same_json(loaded.finance_ledger, expected_ledger), "Round-trip load changed finance ledger entries.", failures)
	_check(int(loaded.get_finance_summary().get("reconciliation_delta", 1)) == 0, "Loaded finance ledger does not reconcile to cash.", failures)

	# Corrupt the primary save. The latest valid backup must restore the same complete state.
	var corrupt_file := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	_check(corrupt_file != null, "Could not open the primary test save for corruption.", failures)
	if corrupt_file != null:
		corrupt_file.store_string("{ invalid save json")
		corrupt_file.flush()
		corrupt_file.close()

	var recovered: Variant = _create_test_state()
	_check(recovered.has_new_startup, "Backup recovery did not restore startup state.", failures)
	_check(int(recovered.cash) == expected_cash, "Backup recovery changed company cash.", failures)
	_check(_same_json(recovered.startup_company, expected_company), "Backup recovery changed company state.", failures)
	_check(_same_json(recovered.hired_employees, expected_employees), "Backup recovery changed hired employees.", failures)
	_check(_same_json(recovered.get_projects(), expected_projects), "Backup recovery changed project lifecycle state.", failures)
	_check(_same_json(recovered.finance_ledger, expected_ledger), "Backup recovery changed finance ledger entries.", failures)
	_check(str(recovered.selected_industry_id) == "software_house" and str(recovered.startup_office_id) == "nova_coworking", "Backup recovery changed the selected industry or office.", failures)
	_check(str(recovered.avatar_style_id) == expected_style and int(recovered.current_day) == expected_day, "Backup recovery changed founder appearance or current day.", failures)
	_check(_same_json(recovered.available_candidate_ids, expected_candidates), "Backup recovery changed available candidate IDs.", failures)
	_check(int(recovered.next_finance_transaction_id) == expected_next_transaction_id, "Backup recovery changed the next finance transaction ID.", failures)
	_check(int(recovered.get_finance_summary().get("reconciliation_delta", 1)) == 0, "Recovered finance ledger does not reconcile to cash.", failures)
	var repaired_primary_after_syntax: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_PATH))
	_check(repaired_primary_after_syntax is Dictionary and str(repaired_primary_after_syntax.get("selected_industry_id", "")) == "software_house", "Malformed-primary recovery did not repair the primary save file.", failures)

	# A syntactically valid JSON file can still contain broken game references.
	# Semantic validation must reject it and recover the valid backup as well.
	var backup_content := FileAccess.get_file_as_string(TEST_BACKUP_PATH)
	var semantic_corruption: Variant = JSON.parse_string(backup_content)
	_check(semantic_corruption is Dictionary, "Could not read the valid backup before semantic-corruption test.", failures)
	if semantic_corruption is Dictionary:
		semantic_corruption["selected_industry_id"] = "missing_industry"
		var semantic_file := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
		_check(semantic_file != null, "Could not write semantic corruption to primary save.", failures)
		if semantic_file != null:
			semantic_file.store_string(JSON.stringify(semantic_corruption, "\t"))
			semantic_file.flush()
			semantic_file.close()

	var semantic_recovered: Variant = _create_test_state()
	_check(semantic_recovered.has_new_startup, "Semantic backup recovery did not restore startup state.", failures)
	_check(str(semantic_recovered.selected_industry_id) == "software_house", "Semantic backup recovery did not restore the valid industry.", failures)
	_check(int(semantic_recovered.cash) == expected_cash, "Semantic backup recovery changed company cash.", failures)
	_check(_same_json(semantic_recovered.startup_company, expected_company), "Semantic backup recovery changed company state.", failures)
	_check(_same_json(semantic_recovered.get_projects(), expected_projects), "Semantic backup recovery changed project lifecycle state.", failures)
	_check(_same_json(semantic_recovered.finance_ledger, expected_ledger), "Semantic backup recovery changed finance ledger entries.", failures)
	var repaired_primary_after_semantic: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_PATH))
	_check(repaired_primary_after_semantic is Dictionary and str(repaired_primary_after_semantic.get("selected_industry_id", "")) == "software_house", "Semantic backup recovery did not repair the primary save file.", failures)

	_finish(original, loaded, recovered, semantic_recovered, failures)


func _same_json(expected: Variant, actual: Variant) -> bool:
	return JSON.stringify(expected) == JSON.stringify(actual)


func _debug_difference(label: String, expected: Variant, actual: Variant) -> void:
	print("DEBUG " + label + " expected=" + JSON.stringify(expected))
	print("DEBUG " + label + " actual=" + JSON.stringify(actual))


func _check(condition: bool, message: String, failures: Array) -> void:
	if not condition:
		failures.append(message)


func _create_test_state() -> Variant:
	var state: Node = GameStateScript.new()
	state.set("save_file_path", TEST_SAVE_PATH)
	state.set("backup_file_path", TEST_BACKUP_PATH)
	state.call("_load_catalogs")
	state.call("_load_game")
	return state


func _remove_test_files() -> void:
	var save_absolute := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	var backup_absolute := ProjectSettings.globalize_path(TEST_BACKUP_PATH)
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(save_absolute)
	if FileAccess.file_exists(TEST_BACKUP_PATH):
		DirAccess.remove_absolute(backup_absolute)


func _finish(
	original: Variant,
	loaded: Variant,
	recovered: Variant,
	semantic_recovered: Variant,
	failures: Array
) -> void:
	for value in [original, loaded, recovered, semantic_recovered]:
		if is_instance_valid(value):
			value.free()
	_remove_test_files()
	if not failures.is_empty():
		for failure in failures:
			push_error("Persistence test: " + str(failure))
		quit(1)
		return
	print("Empire Tycoon persistence tests passed: startup, employees, project lifecycle, finance ledger round-trip, daily cash posting, and syntax/semantic backup recovery with primary-file repair.")
	quit(0)
