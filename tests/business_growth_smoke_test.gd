extends SceneTree

const GameStateScript = preload("res://scripts/core/game_state.gd")
const CareerProgression = preload("res://scripts/core/career_progression.gd")
const OpportunityService = preload("res://scripts/core/opportunity_service.gd")
const CompanyModel = preload("res://scripts/core/company_model.gd")

const TEST_SAVE_PATH := "user://empire_tycoon_growth_test.json"
const TEST_BACKUP_PATH := "user://empire_tycoon_growth_test.backup.json"


func _init() -> void:
	_remove_test_files()
	var failures: Array = []
	var state: Variant = _create_test_state()
	_check(not state.has_new_startup, "Fresh growth fixture unexpectedly loaded a startup.", failures)

	var started: bool = state.start_new_game(
		"Growth Founder",
		"Male",
		"software_house",
		"Growth Software",
		"nova_coworking"
	)
	_check(started, "Could not create Software House growth fixture.", failures)
	if not started:
		_finish(state, failures)
		return

	var pending: Array = state.get_business_opportunities()
	_check(pending.size() == 2, "Software House should initially receive one client lead and one investor offer.", failures)
	var client_id := ""
	var investor_id := ""
	for offer in pending:
		match str(offer.get("type", "")):
			"client_contract":
				client_id = str(offer.get("opportunity_id", ""))
			"equity_investment":
				investor_id = str(offer.get("opportunity_id", ""))
	_check(not client_id.is_empty(), "Initial client lead was not generated.", failures)
	_check(not investor_id.is_empty(), "Initial investor offer was not generated.", failures)

	var cash_before_investment: int = state.cash
	_check(state.can_accept_business_opportunity(investor_id), "Investor offer should be acceptable at the starting reputation.", failures)
	_check(state.respond_to_business_opportunity(investor_id, true), "Could not accept investor offer.", failures)
	_check(state.cash == cash_before_investment + 8000000, "Investor funding did not increase company cash by the offered amount.", failures)
	var ownership: Array = state.startup_company.get("ownership", [])
	var founder_share := -1.0
	var investor_share := -1.0
	for owner in ownership:
		if str(owner.get("owner_type", "")) == "character":
			founder_share = float(owner.get("share_percent", 0.0))
		elif str(owner.get("owner_type", "")) == "investor":
			investor_share = float(owner.get("share_percent", 0.0))
	_check(absf(founder_share - 92.0) < 0.01 and absf(investor_share - 8.0) < 0.01, "Investor offer did not correctly dilute the founder by eight percentage points.", failures)
	_check(CompanyModel.validate_company(state.startup_company).is_empty(), "Company ownership did not remain valid after investment.", failures)

	_check(state.can_accept_business_opportunity(client_id), "Client lead should be acceptable without an active project.", failures)
	_check(state.respond_to_business_opportunity(client_id, true), "Could not accept industry-specific client lead.", failures)
	var projects: Array = state.get_projects()
	_check(projects.size() == 1, "Accepting a client lead should create one project.", failures)
	if projects.size() == 1:
		_check(str(projects[0].get("template_id", "")) == "client_application", "Client lead did not create the Software House project template.", failures)
		_check(not str(projects[0].get("client_name", "")).is_empty(), "Client lead did not attach the client identity to the project.", failures)
		_check(str(projects[0].get("stage", "")) == "proposal", "Software House client project should still require explicit proposal acceptance.", failures)

	var capacity_before: int = state.get_employee_capacity()
	_check(state.purchase_office_upgrade("team_pod"), "Could not purchase the Team Pod office upgrade.", failures)
	_check(state.get_employee_capacity() == capacity_before + 2, "Team Pod did not increase employee capacity by two.", failures)
	_check(not state.purchase_office_upgrade("team_pod"), "The same office upgrade was purchased twice.", failures)
	_check(not state.get_office_upgrades().is_empty(), "Office upgrade catalog was not available.", failures)
	var finance_summary: Dictionary = state.get_finance_summary()
	_check(int(finance_summary.get("reconciliation_delta", 1)) == 0, "Growth actions caused the finance ledger to stop reconciling.", failures)
	var categories: Dictionary = finance_summary.get("categories", {})
	_check(categories.has("investor_funding"), "Investor funding was not posted to the finance ledger.", failures)
	_check(categories.has("office_upgrade"), "Office upgrade was not posted to the finance ledger.", failures)

	state._save_game()
	var expected_company: Dictionary = state.startup_company.duplicate(true)
	var expected_cash: int = state.cash
	var loaded: Variant = _create_test_state()
	_check(loaded.has_new_startup, "Growth state did not load after save.", failures)
	_check(loaded.cash == expected_cash, "Growth save/load changed company cash.", failures)
	_check(JSON.stringify(loaded.startup_company) == JSON.stringify(expected_company), "Growth save/load changed investors, opportunities, projects, or upgrades.", failures)
	var loaded_opportunities: Array = loaded.startup_company.get("opportunities", [])
	var investor_offer_count := 0
	for offer in loaded_opportunities:
		if str(offer.get("template_id", "")) == "investor_offer":
			investor_offer_count += 1
	_check(investor_offer_count == 1, "Accepted investor opportunity was regenerated after save/load.", failures)

	var beginner: Dictionary = CareerProgression.get_profile(0, 5.0, 0, 0)
	_check(str(beginner.get("current_tier", {}).get("id", "")) == "beginner", "Fresh company should start at Beginner career tier.", failures)
	var small_owner: Dictionary = CareerProgression.get_profile(3000000, 5.0, 1, 1)
	_check(str(small_owner.get("current_tier", {}).get("id", "")) == "small_entrepreneur", "Career progression did not unlock Small Entrepreneur at its defined thresholds.", failures)
	_check(float(beginner.get("progress_to_next", 0.0)) > 0.0, "Career progress towards the next tier was not calculated.", failures)

	var grant_templates: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/opportunities/opportunity_templates.json"))
	var grant_offers: Array = OpportunityService.generate_opportunities(grant_templates, "software_house", 12, 12.0, 1, [], false)
	var grant_found := false
	for offer in grant_offers:
		if str(offer.get("id", "")) == "innovation_grant":
			grant_found = true
	_check(grant_found, "Completed project and reputation thresholds did not unlock the innovation grant.", failures)

	loaded.free()
	_finish(state, failures)


func _create_test_state() -> Variant:
	var state: Node = GameStateScript.new()
	state.set("save_file_path", TEST_SAVE_PATH)
	state.set("backup_file_path", TEST_BACKUP_PATH)
	state.call("_load_catalogs")
	state.call("_load_game")
	return state


func _remove_test_files() -> void:
	for path in [TEST_SAVE_PATH, TEST_BACKUP_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _check(condition: bool, message: String, failures: Array) -> void:
	if not condition:
		failures.append(message)


func _finish(state: Variant, failures: Array) -> void:
	if is_instance_valid(state):
		state.free()
	_remove_test_files()
	if not failures.is_empty():
		for failure in failures:
			push_error("Business growth test: " + str(failure))
		quit(1)
		return
	print("Empire Tycoon growth tests passed: client leads, investor dilution, finance posting, office upgrades, career tiers, grant unlocks, and persistence.")
	quit(0)
