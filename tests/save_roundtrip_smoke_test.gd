extends SceneTree

const GameStateScript = preload("res://scripts/core/game_state.gd")
const FinanceLedger = preload("res://scripts/economy/finance_ledger.gd")

const TEST_SAVE_PATH := "user://empire_tycoon_roundtrip_test.json"
const TEST_BACKUP_PATH := "user://empire_tycoon_roundtrip_test.backup.json"


func _init() -> void:
	_remove_test_files()
	var checks_passed := true

	var original: Variant = _create_test_state()
	root.add_child(original)
	if not original.start_new_game(
		"QA Founder",
		"Female",
		"software_house",
		"Roundtrip Software",
		"nova_coworking"
	):
		checks_passed = false
		_finish(original, null, null, checks_passed)
		return

	original.set_avatar_style("modern")
	if not original.hire_employee("soft_dev_01"):
		checks_passed = false
	if not original.hire_employee("soft_ux_01"):
		checks_passed = false
	if not original.create_project("client_application", "Roundtrip CRM"):
		checks_passed = false

	var project_id := ""
	var projects_before: Array = original.get_projects()
	if projects_before.size() != 1:
		checks_passed = false
	else:
		project_id = str(projects_before[0].get("project_id", ""))
		if not original.accept_software_proposal(project_id):
			checks_passed = false

	# Force the most recent complete snapshot into both the primary and backup files.
	original._save_game()
	var expected_cash: int = int(original.cash)
	var expected_company: Dictionary = original.startup_company.duplicate(true)
	var expected_employees: Array = original.hired_employees.duplicate(true)
	var expected_projects: Array = original.get_projects()
	var expected_ledger: Array = original.finance_ledger.duplicate(true)
	var expected_style: String = str(original.avatar_style_id)
	var expected_day: int = int(original.current_day)
	if expected_projects.size() != 1 or project_id.is_empty():
		checks_passed = false
	if expected_ledger.size() < 5:
		checks_passed = false
	if FinanceLedger.validate_entries(expected_ledger).size() > 0:
		checks_passed = false
	var expected_summary: Dictionary = original.get_finance_summary()
	if int(expected_summary.get("reconciliation_delta", 1)) != 0:
		checks_passed = false

	var loaded: Variant = _create_test_state()
	root.add_child(loaded)
	if not loaded.has_new_startup:
		checks_passed = false
	if loaded.cash != expected_cash:
		checks_passed = false
	if loaded.player_name != "QA Founder" or loaded.avatar_style_id != expected_style:
		checks_passed = false
	if loaded.current_day != expected_day:
		checks_passed = false
	if loaded.selected_industry_id != "software_house" or loaded.startup_office_id != "nova_coworking":
		checks_passed = false
	if loaded.startup_company != expected_company:
		checks_passed = false
	if loaded.hired_employees != expected_employees:
		checks_passed = false
	if loaded.get_projects() != expected_projects:
		checks_passed = false
	if loaded.finance_ledger != expected_ledger:
		checks_passed = false
	if int(loaded.get_finance_summary().get("reconciliation_delta", 1)) != 0:
		checks_passed = false

	# Corrupt the primary save. The latest valid backup must restore the same complete state.
	var corrupt_file := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	if corrupt_file == null:
		checks_passed = false
	else:
		corrupt_file.store_string("{ invalid save json")
		corrupt_file.flush()
		corrupt_file.close()

	var recovered: Variant = _create_test_state()
	root.add_child(recovered)
	if not recovered.has_new_startup:
		checks_passed = false
	if recovered.cash != expected_cash:
		checks_passed = false
	if recovered.startup_company != expected_company:
		checks_passed = false
	if recovered.hired_employees != expected_employees:
		checks_passed = false
	if recovered.get_projects() != expected_projects:
		checks_passed = false
	if recovered.finance_ledger != expected_ledger:
		checks_passed = false

	_finish(original, loaded, recovered, checks_passed)


func _create_test_state() -> Variant:
	var state: Node = GameStateScript.new()
	state.set("save_file_path", TEST_SAVE_PATH)
	state.set("backup_file_path", TEST_BACKUP_PATH)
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
	checks_passed: bool
) -> void:
	if is_instance_valid(original):
		original.free()
	if is_instance_valid(loaded):
		loaded.free()
	if is_instance_valid(recovered):
		recovered.free()
	_remove_test_files()
	if not checks_passed:
		push_error("Empire Tycoon full save/load and backup-recovery smoke tests failed.")
		quit(1)
		return
	print("Empire Tycoon persistence tests passed: startup, employees, project lifecycle, finance ledger round-trip, and complete backup recovery.")
	quit(0)
