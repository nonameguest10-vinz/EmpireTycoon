extends Node

signal state_changed

const Economy = preload("res://scripts/economy/economy_simulation.gd")
const Save = preload("res://scripts/save/save_manager.gd")
const FinanceLedgerScript = preload("res://scripts/economy/finance_ledger.gd")
const OpportunityServiceScript = preload("res://scripts/core/opportunity_service.gd")
const CareerProgressionScript = preload("res://scripts/core/career_progression.gd")
const IndustryCatalogScript = preload("res://scripts/core/industry_catalog.gd")
const CompanyModelScript = preload("res://scripts/core/company_model.gd")
const ProjectSimulationScript = preload("res://scripts/core/project_simulation.gd")
const GameDevelopmentSimulationScript = preload("res://scripts/core/game_development_simulation.gd")
const GameFranchiseSimulationScript = preload("res://scripts/core/game_franchise_simulation.gd")
const SoftwareHouseSimulationScript = preload("res://scripts/core/software_house_simulation.gd")

const PROPERTY_DATA_PATH := "res://data/properties/nova_city_properties.json"
const BUSINESS_DATA_PATH := "res://data/businesses/restaurant_basic.json"
const LEGACY_EMPLOYEE_DATA_PATH := "res://data/employees/starter_candidates.json"
const TECHNOLOGY_EMPLOYEE_DATA_PATH := "res://data/employees/technology_candidates.json"
const STARTUP_OFFICE_DATA_PATH := "res://data/properties/startup_offices.json"
const STARTING_INDUSTRIES_PATH := "res://data/industries/starting_industries.json"
const PROJECT_TEMPLATE_DATA_PATH := "res://data/projects/industry_project_templates.json"
const OPPORTUNITY_TEMPLATE_DATA_PATH := "res://data/opportunities/opportunity_templates.json"
const OFFICE_UPGRADE_DATA_PATH := "res://data/properties/office_upgrades.json"
const GAME_DESIGN_OPTIONS_PATH := "res://data/game_development/game_design_options.json"
const GAME_MARKET_OPTIONS_PATH := "res://data/game_development/market_options.json"
const STARTING_CASH := 25000000
const RESTAURANT_STARTUP_COST := 4500000
const CURRENT_SAVE_VERSION := 4

var player_name: String = "Alex"
var player_gender: String = "Not set"
var avatar_style_id: String = "classic"
var current_day: int = 1
var cash: int = STARTING_CASH
var finance_ledger: Array = []
var next_finance_transaction_id: int = 1
var save_file_path: String = Save.SAVE_PATH
var backup_file_path: String = Save.BACKUP_PATH

# Legacy 0.3.0 fields remain isolated so existing restaurant saves are not
# silently reinterpreted as technology startups.
var property_catalog: Array = []
var restaurant_definition: Dictionary = {}
var legacy_employee_catalog: Array = []
var legacy_mode: bool = false
var rented_property_id: String = ""
var business_active: bool = false
var business_name: String = ""
var business_type: String = ""
var business_base_daily_revenue: int = 1350000
var business_base_daily_costs: int = 600000
var business_location_demand: float = 1.0
var lifetime_revenue: int = 0
var lifetime_costs: int = 0
var business_days_operated: int = 0
var business_reputation: float = 5.0
var last_daily_revenue: int = 0
var last_daily_costs: int = 0
var last_daily_rent: int = 0
var last_daily_salary_cost: int = 0
var last_daily_profit: int = 0

# Technology startup foundation.
var starting_industry_catalog: Array = []
var startup_office_catalog: Array = []
var project_template_catalog: Array = []
var opportunity_template_catalog: Array = []
var office_upgrade_catalog: Array = []
var game_design_options: Dictionary = {}
var game_market_options: Dictionary = {}
var technology_employee_catalog: Array = []
var employee_catalog: Array = []
var available_candidate_ids: Array = []
var hired_employees: Array = []
var selected_industry_id: String = ""
var startup_office_id: String = ""
var startup_company: Dictionary = {}
var has_new_startup: bool = false


func _ready() -> void:
	_load_catalogs()
	_load_game()


func _load_catalogs() -> void:
	property_catalog = _load_array_file(PROPERTY_DATA_PATH)
	starting_industry_catalog = IndustryCatalogScript.load_starting_industries(STARTING_INDUSTRIES_PATH)
	startup_office_catalog = _load_array_file(STARTUP_OFFICE_DATA_PATH)
	project_template_catalog = _load_array_file(PROJECT_TEMPLATE_DATA_PATH)
	opportunity_template_catalog = _load_array_file(OPPORTUNITY_TEMPLATE_DATA_PATH)
	office_upgrade_catalog = _load_array_file(OFFICE_UPGRADE_DATA_PATH)
	game_design_options = GameDevelopmentSimulationScript.get_design_options(GAME_DESIGN_OPTIONS_PATH)
	game_market_options = GameDevelopmentSimulationScript.get_market_options(GAME_MARKET_OPTIONS_PATH)
	legacy_employee_catalog = _load_array_file(LEGACY_EMPLOYEE_DATA_PATH)
	technology_employee_catalog = _load_array_file(TECHNOLOGY_EMPLOYEE_DATA_PATH)

	restaurant_definition.clear()
	if FileAccess.file_exists(BUSINESS_DATA_PATH):
		var business_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUSINESS_DATA_PATH))
		if business_data is Dictionary:
			restaurant_definition = business_data

	employee_catalog = legacy_employee_catalog.duplicate(true)
	available_candidate_ids.clear()
	for candidate in employee_catalog:
		available_candidate_ids.append(str(candidate.get("id", "")))


func _load_array_file(path: String) -> Array:
	if not FileAccess.file_exists(path):
		push_warning("Data catalog was not found: %s" % path)
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Array:
		return parsed
	push_warning("Data catalog must contain a JSON array: %s" % path)
	return []


func get_industry(industry_id: String) -> Dictionary:
	return IndustryCatalogScript.get_industry(starting_industry_catalog, industry_id)


func get_startup_office(office_id: String) -> Dictionary:
	for office in startup_office_catalog:
		if str(office.get("id", "")) == office_id:
			return office.duplicate(true)
	return {}


func get_available_offices(industry_id: String) -> Array:
	var industry := get_industry(industry_id)
	if industry.is_empty():
		return []
	var required_office_type := str(industry.get("office_type", ""))
	var result: Array = []
	for office in startup_office_catalog:
		if str(office.get("office_type", "")) == required_office_type:
			result.append(office.duplicate(true))
	return result


func get_current_industry() -> Dictionary:
	return get_industry(selected_industry_id)


func _append_finance_entry(
	category: String,
	entry_type: String,
	amount: int,
	cash_delta: int,
	description: String,
	reference_id: String = ""
) -> void:
	var transaction_id := "FIN-%06d" % next_finance_transaction_id
	var entry := FinanceLedgerScript.create_entry(
		transaction_id,
		current_day,
		category,
		entry_type,
		amount,
		cash_delta,
		cash,
		description,
		reference_id
	)
	if entry.is_empty():
		return
	finance_ledger.append(entry)
	next_finance_transaction_id += 1


func _apply_finance_transaction(
	category: String,
	entry_type: String,
	amount: int,
	description: String,
	reference_id: String = ""
) -> bool:
	if not has_new_startup or amount <= 0:
		return false
	var cash_delta := 0
	match entry_type:
		"income", "financing":
			cash_delta = amount
		"expense":
			cash_delta = -amount
		_:
			return false
	cash += cash_delta
	_append_finance_entry(category, entry_type, amount, cash_delta, description, reference_id)
	return true


func _append_finance_opening_balance() -> void:
	var transaction_id := "FIN-%06d" % next_finance_transaction_id
	var entry := FinanceLedgerScript.create_opening_balance_entry(transaction_id, current_day, cash)
	if not entry.is_empty():
		finance_ledger.append(entry)
		next_finance_transaction_id += 1


func get_finance_summary() -> Dictionary:
	return FinanceLedgerScript.summarize(finance_ledger, cash)


func get_finance_entries(category_filter: String = "", limit: int = 30) -> Array:
	return FinanceLedgerScript.recent_entries(finance_ledger, category_filter, limit)


func get_completed_project_count() -> int:
	var completed := 0
	for project in get_projects():
		if str(project.get("status", "")) == "completed" or str(project.get("stage", "")) in ["launched", "sales_ended"]:
			completed += 1
	return completed


func get_career_profile() -> Dictionary:
	return CareerProgressionScript.get_profile(
		lifetime_revenue,
		business_reputation,
		hired_employees.size(),
		get_completed_project_count()
	)


func get_business_opportunities() -> Array:
	if not has_new_startup:
		return []
	var opportunities: Variant = startup_company.get("opportunities", [])
	if not opportunities is Array:
		return []
	return OpportunityServiceScript.get_pending_opportunities(opportunities, current_day)


func refresh_business_opportunities() -> void:
	if not has_new_startup:
		return
	var existing: Variant = startup_company.get("opportunities", [])
	var opportunities: Array = existing.duplicate(true) if existing is Array else []
	for index in range(opportunities.size()):
		if not opportunities[index] is Dictionary:
			continue
		if str(opportunities[index].get("status", "")) == "pending" and int(opportunities[index].get("expires_day", 0)) < current_day:
			opportunities[index]["status"] = "expired"
	var generated := OpportunityServiceScript.generate_opportunities(
		opportunity_template_catalog,
		selected_industry_id,
		current_day,
		business_reputation,
		get_completed_project_count(),
		opportunities,
		not get_active_project().is_empty()
	)
	for opportunity in generated:
		opportunities.append(opportunity)
	startup_company["opportunities"] = opportunities


func can_accept_business_opportunity(opportunity_id: String) -> bool:
	if not has_new_startup:
		return false
	var opportunities: Variant = startup_company.get("opportunities", [])
	if not opportunities is Array:
		return false
	var opportunity := OpportunityServiceScript.find_opportunity(opportunities, opportunity_id)
	if opportunity.is_empty() or str(opportunity.get("status", "")) != "pending":
		return false
	if int(opportunity.get("expires_day", 0)) < current_day:
		return false
	match str(opportunity.get("type", "")):
		"client_contract":
			if not get_active_project().is_empty():
				return false
			var templates_by_industry: Dictionary = opportunity.get("project_template_by_industry", {})
			var template_id := str(templates_by_industry.get(selected_industry_id, ""))
			var template := get_project_template(template_id)
			return not template.is_empty() and str(template.get("industry_id", "")) == selected_industry_id
		"equity_investment":
			var ownership: Array = startup_company.get("ownership", [])
			var founder_share := 0.0
			for owner in ownership:
				if str(owner.get("owner_type", "")) == "character" and str(owner.get("owner_id", "")) == "founder_player":
					founder_share = float(owner.get("share_percent", 0.0))
			return founder_share >= float(opportunity.get("equity_percent", 0.0))
		"grant":
			return int(opportunity.get("funding_amount", 0)) > 0
		_:
			return false


func respond_to_business_opportunity(opportunity_id: String, accept: bool) -> bool:
	if not has_new_startup:
		return false
	var opportunities: Array = startup_company.get("opportunities", []).duplicate(true)
	var opportunity_index := -1
	for index in range(opportunities.size()):
		if str(opportunities[index].get("opportunity_id", "")) == opportunity_id:
			opportunity_index = index
			break
	if opportunity_index < 0:
		return false
	var opportunity: Dictionary = opportunities[opportunity_index]
	if str(opportunity.get("status", "")) != "pending" or int(opportunity.get("expires_day", 0)) < current_day:
		return false
	if accept and not can_accept_business_opportunity(opportunity_id):
		return false

	if accept:
		match str(opportunity.get("type", "")):
			"client_contract":
				var templates_by_industry: Dictionary = opportunity.get("project_template_by_industry", {})
				var template_id := str(templates_by_industry.get(selected_industry_id, ""))
				var concept := {}
				if selected_industry_id == "game_dev":
					concept = {
						"genre": "adventure",
						"theme": "fantasy",
						"platform": "pc",
						"audience": "core",
						"scope": "small"
					}
				if not create_project(template_id, str(opportunity.get("project_name", "Client Project")), concept):
					return false
				var projects: Array = startup_company.get("projects", []).duplicate(true)
				var project_id := ""
				for index in range(projects.size() - 1, -1, -1):
					if int(projects[index].get("created_day", 0)) == current_day:
						project_id = str(projects[index].get("project_id", ""))
						projects[index]["opportunity_id"] = opportunity_id
						projects[index]["client_name"] = str(opportunity.get("client_name", opportunity.get("source_name", "New Client")))
						projects[index]["client_brief"] = str(opportunity.get("description", ""))
						break
				startup_company["projects"] = projects
				opportunity["linked_project_id"] = project_id
			"equity_investment":
				var ownership: Array = startup_company.get("ownership", []).duplicate(true)
				var equity_percent := clampf(float(opportunity.get("equity_percent", 0.0)), 0.0, 40.0)
				var founder_found := false
				for index in range(ownership.size()):
					if str(ownership[index].get("owner_type", "")) == "character" and str(ownership[index].get("owner_id", "")) == "founder_player":
						ownership[index]["share_percent"] = float(ownership[index].get("share_percent", 0.0)) - equity_percent
						founder_found = true
						break
				if not founder_found or equity_percent <= 0.0:
					return false
				var investor_id := "investor_%s" % opportunity_id.to_lower().replace("-", "_")
				ownership.append({
					"owner_type": "investor",
					"owner_id": investor_id,
					"name": str(opportunity.get("investor_name", "Angel Investor")),
					"share_percent": equity_percent
				})
				if CompanyModelScript.validate_company(startup_company).size() > 0:
					# Validate the prospective ownership before writing it to the company.
					var prospective := startup_company.duplicate(true)
					prospective["ownership"] = ownership
					if not CompanyModelScript.validate_company(prospective).is_empty():
						return false
				startup_company["ownership"] = ownership
				var investors: Array = startup_company.get("investors", []).duplicate(true)
				investors.append({
					"investor_id": investor_id,
					"name": str(opportunity.get("investor_name", "Angel Investor")),
					"equity_percent": equity_percent,
					"funding_amount": int(opportunity.get("funding_amount", 0)),
					"joined_day": current_day
				})
				startup_company["investors"] = investors
				if not _apply_finance_transaction(
					"investor_funding",
					"financing",
					int(opportunity.get("funding_amount", 0)),
					"Equity investment from %s" % str(opportunity.get("investor_name", "Angel Investor")),
					investor_id
				):
					return false
			"grant":
				if not _apply_finance_transaction(
					str(opportunity.get("funding_category", "innovation_grant")),
					"financing",
					int(opportunity.get("funding_amount", 0)),
					"Development grant: %s" % str(opportunity.get("source_name", "Grant Program")),
					opportunity_id
				):
					return false
			_:
				return false
		opportunity["status"] = "accepted"
		opportunity["resolved_day"] = current_day
	else:
		opportunity["status"] = "declined"
		opportunity["resolved_day"] = current_day

	opportunities[opportunity_index] = opportunity
	startup_company["opportunities"] = opportunities
	startup_company["cash"] = cash
	_save_game()
	state_changed.emit()
	return true


func start_new_game(
	founder_name: String,
	founder_gender: String,
	industry_id: String,
	company_name: String,
	office_id: String
) -> bool:
	if has_new_startup or legacy_mode:
		return false

	var clean_founder_name := founder_name.strip_edges()
	var clean_company_name := company_name.strip_edges()
	if clean_founder_name.is_empty() or clean_company_name.is_empty():
		return false

	var industry := get_industry(industry_id)
	var office := get_startup_office(office_id)
	if industry.is_empty() or office.is_empty():
		return false
	if str(office.get("office_type", "")) != str(industry.get("office_type", "")):
		return false

	var starting_cash := int(industry.get("starting_cash", 0))
	var upfront_cost := int(office.get("deposit", 0)) + int(office.get("setup_cost", 0))
	if starting_cash <= 0 or starting_cash < upfront_cost:
		return false

	var founder_id := "founder_player"
	var company_id := "company_%s_001" % industry_id
	var company := CompanyModelScript.create_startup(
		company_id,
		clean_company_name,
		industry,
		founder_id,
		1
	)
	if company.is_empty():
		return false

	player_name = clean_founder_name
	player_gender = founder_gender
	current_day = 1
	selected_industry_id = industry_id
	startup_office_id = office_id
	startup_company = company
	finance_ledger.clear()
	next_finance_transaction_id = 1
	cash = 0
	lifetime_revenue = 0
	lifetime_costs = 0
	business_days_operated = 0
	last_daily_revenue = 0
	last_daily_costs = 0
	last_daily_rent = 0
	last_daily_salary_cost = 0
	last_daily_profit = 0
	startup_company["property_ids"] = [office_id]
	startup_company["office_capacity"] = int(office.get("employee_capacity", 4))
	startup_company["office_daily_rent"] = int(office.get("daily_rent", 0))
	startup_company["office_deposit_paid"] = int(office.get("deposit", 0))
	startup_company["office_setup_cost_paid"] = int(office.get("setup_cost", 0))
	startup_company["industry_name"] = str(industry.get("name", industry_id))
	startup_company["projects"] = []
	startup_company["opportunities"] = []
	startup_company["investors"] = []
	startup_company["office_upgrades"] = []
	startup_company["office_capacity_bonus"] = 0

	business_active = true
	business_name = clean_company_name
	business_type = industry_id
	business_reputation = float(startup_company.get("reputation", 5.0))
	rented_property_id = ""
	legacy_mode = false
	has_new_startup = true
	_apply_finance_transaction("founder_funding", "financing", starting_cash, "Initial startup capital")
	_apply_finance_transaction("office_deposit", "expense", int(office.get("deposit", 0)), "Startup office security deposit", office_id)
	_apply_finance_transaction("office_setup", "expense", int(office.get("setup_cost", 0)), "Startup office setup", office_id)
	startup_company["cash"] = cash
	hired_employees.clear()
	employee_catalog = technology_employee_catalog.duplicate(true)
	available_candidate_ids.clear()
	for candidate in employee_catalog:
		if str(candidate.get("industry_id", "")) == industry_id:
			available_candidate_ids.append(str(candidate.get("id", "")))

	refresh_business_opportunities()
	_save_game()
	state_changed.emit()
	return true



func get_project_templates() -> Array:
	var result: Array = []
	for template in project_template_catalog:
		if str(template.get("industry_id", "")) == selected_industry_id:
			result.append(template.duplicate(true))
	return result


func get_project_template(template_id: String) -> Dictionary:
	for template in project_template_catalog:
		if str(template.get("id", "")) == template_id:
			return template.duplicate(true)
	return {}


func get_projects() -> Array:
	if not has_new_startup:
		return []
	var projects: Variant = startup_company.get("projects", [])
	if projects is Array:
		return projects.duplicate(true)
	return []


func get_game_franchise_summary(root_project_id: String) -> Dictionary:
	var total_revenue := 0
	var dlc_count := 0
	var sequel_count := 0
	var product_count := 0
	for project in get_projects():
		var project_id := str(project.get("project_id", ""))
		var root_id := str(project.get("game_franchise_root_id", project_id))
		if project_id != root_project_id and root_id != root_project_id:
			continue
		var summary := GameFranchiseSimulationScript.get_franchise_summary(project)
		total_revenue += int(summary.get("total_revenue", 0))
		dlc_count += int(summary.get("dlc_count", 0))
		product_count += int(summary.get("product_count", 0))
		if str(project.get("game_franchise_type", "")) == "sequel":
			sequel_count += 1
	return {"total_revenue": total_revenue, "dlc_count": dlc_count, "sequel_count": sequel_count, "product_count": product_count}


func get_active_project() -> Dictionary:
	for project in get_projects():
		if str(project.get("status", "")) == "in_progress":
			return project
	return {}


func create_project(template_id: String, project_name: String, game_concept: Dictionary = {}) -> bool:
	if not has_new_startup or not get_active_project().is_empty():
		return false
	var template := get_project_template(template_id)
	if template.is_empty() or str(template.get("industry_id", "")) != selected_industry_id:
		return false
	var clean_name := project_name.strip_edges()
	if clean_name.is_empty():
		clean_name = str(template.get("default_project_name", template.get("name", "New Project")))
	var setup_cost := maxi(0, int(template.get("setup_cost", 0)))

	var required_roles: Array = template.get("required_roles", [])
	var support_roles: Array = template.get("support_roles", [])
	var assigned_employee_ids: Array = []
	for employee in hired_employees:
		var role_id := str(employee.get("role_id", ""))
		if required_roles.has(role_id) or support_roles.has(role_id):
			assigned_employee_ids.append(str(employee.get("id", "")))

	var project_ids: Array = startup_company.get("project_ids", [])
	var project_number := project_ids.size() + 1
	var project_id := "%s_project_%03d" % [str(startup_company.get("company_id", "company")), project_number]
	var project := ProjectSimulationScript.create_project(
		project_id,
		str(startup_company.get("company_id", "")),
		template,
		clean_name,
		current_day,
		assigned_employee_ids
	)
	if project.is_empty():
		return false
	if selected_industry_id == "game_dev":
		project = GameDevelopmentSimulationScript.apply_game_concept(project, game_concept, game_design_options)
		if project.is_empty():
			return false

	var final_setup_cost := maxi(0, int(project.get("setup_cost", setup_cost)))
	if cash < final_setup_cost:
		return false
	_apply_finance_transaction("project_setup", "expense", final_setup_cost, "Project setup: %s" % clean_name, project_id)
	lifetime_costs += final_setup_cost
	project_ids.append(project_id)
	startup_company["project_ids"] = project_ids
	var projects: Array = startup_company.get("projects", [])
	projects.append(project)
	startup_company["projects"] = projects
	startup_company["cash"] = cash
	_save_game()
	state_changed.emit()
	return true


func accept_software_proposal(project_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "software_house":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var updated := SoftwareHouseSimulationScript.accept_proposal(projects[index])
		if updated.is_empty():
			return false
		projects[index] = updated
		startup_company["projects"] = projects
		_save_game()
		state_changed.emit()
		return true
	return false


func request_software_scope_change(project_id: String, change_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "software_house":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var result := SoftwareHouseSimulationScript.request_scope_change(projects[index], change_id)
		if result.is_empty():
			return false
		var fee := int(result.get("fee", 0))
		if fee <= 0 or cash < fee:
			return false
		projects[index] = result.get("project", projects[index])
		_apply_finance_transaction("scope_change_fee", "expense", fee, "Software project scope change", project_id)
		lifetime_costs += fee
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		last_daily_costs = fee
		last_daily_profit = -fee
		_save_game()
		state_changed.emit()
		return true
	return false


func accept_software_delivery(project_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "software_house":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var updated := SoftwareHouseSimulationScript.accept_delivery(projects[index])
		if updated.is_empty():
			return false
		updated["completed_day"] = current_day
		var final_payment := int(updated.get("completion_revenue", 0))
		_apply_finance_transaction("project_delivery", "income", final_payment, "Software project delivery payment", project_id)
		lifetime_revenue += final_payment
		last_daily_revenue = final_payment
		last_daily_profit = final_payment
		projects[index] = updated
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		_save_game()
		state_changed.emit()
		return true
	return false



func get_game_design_options() -> Dictionary:
	return game_design_options.duplicate(true)


func get_game_market_options() -> Dictionary:
	return game_market_options.duplicate(true)


func get_game_launch_forecast(project_id: String, launch_config: Dictionary) -> Dictionary:
	if not has_new_startup or selected_industry_id != "game_dev":
		return {}
	for project in get_projects():
		if str(project.get("project_id", "")) == project_id:
			return GameDevelopmentSimulationScript.get_launch_forecast(
				project,
				business_reputation,
				launch_config,
				game_market_options
			)
	return {}


func launch_game_project(project_id: String, launch_config: Dictionary) -> bool:
	if not has_new_startup or selected_industry_id != "game_dev":
		return false
	var projects: Array = startup_company.get("projects", [])
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var result := GameDevelopmentSimulationScript.launch_game_project(
			projects[index],
			business_reputation,
			current_day,
			launch_config,
			game_market_options
		)
		if result.is_empty():
			return false
		var marketing_cost := int(result.get("marketing_cost", 0))
		var distribution_listing_fee := int(result.get("distribution_listing_fee", 0))
		var total_launch_cost := marketing_cost + distribution_listing_fee
		var publisher_advance := int(result.get("publisher_advance", 0))
		if cash + publisher_advance < total_launch_cost:
			return false
		projects[index] = result.get("project", projects[index])
		if publisher_advance > 0:
			_apply_finance_transaction("publisher_advance", "financing", publisher_advance, "Recoupable publisher advance", project_id)
		if marketing_cost > 0:
			_apply_finance_transaction("marketing", "expense", marketing_cost, "Game launch marketing campaign", project_id)
		if distribution_listing_fee > 0:
			_apply_finance_transaction("distribution_listing", "expense", distribution_listing_fee, "Platform store listing fee", project_id)
		startup_company["publisher_advances_received"] = int(startup_company.get("publisher_advances_received", 0)) + publisher_advance
		lifetime_costs += total_launch_cost
		last_daily_revenue = 0
		last_daily_costs = total_launch_cost
		last_daily_profit = publisher_advance - total_launch_cost
		business_reputation = minf(100.0, business_reputation + 0.15)
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		startup_company["reputation"] = business_reputation
		_save_game()
		state_changed.emit()
		return true
	return false


func start_post_launch_update(project_id: String, update_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "game_dev":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var result := GameDevelopmentSimulationScript.start_post_launch_update(projects[index], update_id, game_market_options, current_day)
		if result.is_empty():
			return false
		var update_cost := int(result.get("total_cost", 0))
		if update_cost <= 0 or cash < update_cost:
			return false
		projects[index] = result.get("project", projects[index])
		_apply_finance_transaction("post_launch_update", "expense", update_cost, "Game post-launch update", project_id)
		lifetime_costs += update_cost
		last_daily_revenue = 0
		last_daily_costs = update_cost
		last_daily_profit = -update_cost
		startup_company["post_launch_update_costs_paid"] = int(startup_company.get("post_launch_update_costs_paid", 0)) + update_cost
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		_save_game()
		state_changed.emit()
		return true
	return false


func create_game_dlc(parent_project_id: String, dlc_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "game_dev":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != parent_project_id:
			continue
		var result := GameFranchiseSimulationScript.create_dlc(projects[index], dlc_id, game_market_options, current_day)
		if result.is_empty():
			return false
		var cost := int(result.get("cost", 0))
		if cost <= 0 or cash < cost:
			return false
		projects[index] = result.get("project", projects[index])
		_apply_finance_transaction("franchise_dlc_development", "expense", cost, "DLC development", parent_project_id)
		lifetime_costs += cost
		startup_company["franchise_development_costs_paid"] = int(startup_company.get("franchise_development_costs_paid", 0)) + cost
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		last_daily_revenue = 0
		last_daily_costs = cost
		last_daily_profit = -cost
		_save_game()
		state_changed.emit()
		return true
	return false


func create_game_sequel(parent_project_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "game_dev":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	var parent_index := -1
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) == parent_project_id:
			parent_index = index
			break
	if parent_index < 0 or not get_active_project().is_empty():
		return false
	var parent: Dictionary = projects[parent_index]
	var project_number := projects.size() + 1
	var root_id := str(parent.get("game_franchise_root_id", parent.get("project_id", "")))
	var sequel_number := 1
	for existing_project in projects:
		var existing_root := str(existing_project.get("game_franchise_root_id", existing_project.get("project_id", "")))
		if existing_root == root_id and str(existing_project.get("game_franchise_type", "")) == "sequel":
			sequel_number += 1
	var franchise_name := str(parent.get("name", "Game"))
	for existing_project in projects:
		if str(existing_project.get("project_id", "")) == root_id:
			franchise_name = str(existing_project.get("name", franchise_name))
			break
	var sequel_name := "%s %s" % [franchise_name, "II" if sequel_number == 1 else "III" if sequel_number == 2 else "IV" if sequel_number == 3 else "Sequel %d" % (sequel_number + 1)]
	var sequel := GameFranchiseSimulationScript.create_sequel(
		parent, "%s_project_%03d" % [str(startup_company.get("company_id", "company")), project_number],
		sequel_name, current_day
	)
	if sequel.is_empty():
		return false
	sequel["game_franchise_root_id"] = root_id
	sequel["game_franchise_sequel_number"] = sequel_number
	var cost := maxi(0, int(sequel.get("setup_cost", 0)))
	if cost <= 0 or cash < cost:
		return false
	_apply_finance_transaction("franchise_sequel_development", "expense", cost, "Sequel development setup: %s" % sequel_name, str(sequel.get("project_id", "")))
	lifetime_costs += cost
	var project_ids: Array = startup_company.get("project_ids", []).duplicate()
	project_ids.append(str(sequel.get("project_id", "")))
	projects.append(sequel)
	startup_company["project_ids"] = project_ids
	startup_company["projects"] = projects
	startup_company["cash"] = cash
	last_daily_revenue = 0
	last_daily_costs = cost
	last_daily_profit = -cost
	_save_game()
	state_changed.emit()
	return true


func renew_publisher_contract(project_id: String, contract_terms_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "game_dev":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var result := GameDevelopmentSimulationScript.renew_publisher_contract(
			projects[index], contract_terms_id, game_market_options, current_day
		)
		if result.is_empty():
			return false
		projects[index] = result.get("project", projects[index])
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		_save_game()
		state_changed.emit()
		return true
	return false


func terminate_publisher_contract(project_id: String) -> bool:
	if not has_new_startup or selected_industry_id != "game_dev":
		return false
	var projects: Array = startup_company.get("projects", []).duplicate(true)
	for index in range(projects.size()):
		if str(projects[index].get("project_id", "")) != project_id:
			continue
		var result := GameDevelopmentSimulationScript.terminate_publisher_contract(projects[index], current_day)
		if result.is_empty():
			return false
		var settlement_fee := int(result.get("termination_fee", 0))
		if cash < settlement_fee:
			return false
		projects[index] = result.get("project", projects[index])
		if settlement_fee > 0:
			_apply_finance_transaction("publisher_contract_settlement", "expense", settlement_fee, "Publisher contract termination settlement", project_id)
			lifetime_costs += settlement_fee
			last_daily_costs = settlement_fee
			last_daily_profit = -settlement_fee
		startup_company["publisher_contract_settlements_paid"] = int(
			startup_company.get("publisher_contract_settlements_paid", 0)
		) + settlement_fee
		startup_company["projects"] = projects
		startup_company["cash"] = cash
		_save_game()
		state_changed.emit()
		return true
	return false


func set_player_identity(name: String, gender: String) -> void:
	var clean_name := name.strip_edges()
	if not clean_name.is_empty():
		player_name = clean_name
	player_gender = gender
	if has_new_startup or legacy_mode:
		_save_game()
	state_changed.emit()


func set_avatar_style(style_id: String) -> void:
	if style_id not in ["classic", "creative", "modern"]:
		return
	avatar_style_id = style_id
	if has_new_startup or legacy_mode:
		_save_game()
	state_changed.emit()


func get_property(property_id: String) -> Dictionary:
	for property_data in property_catalog:
		if str(property_data.get("id", "")) == property_id:
			return property_data.duplicate(true)
	return {}


func get_rented_property() -> Dictionary:
	if has_new_startup:
		return get_startup_office(startup_office_id)
	return get_property(rented_property_id)


func rent_property(property_id: String) -> bool:
	if has_new_startup or business_active or not rented_property_id.is_empty():
		return false
	var property_data := get_property(property_id)
	if property_data.is_empty():
		return false
	var deposit := int(property_data.get("deposit", 0))
	if deposit <= 0 or cash < deposit:
		return false
	cash -= deposit
	rented_property_id = property_id
	_save_game()
	state_changed.emit()
	return true


func start_restaurant(name: String = "") -> bool:
	if has_new_startup or business_active or rented_property_id.is_empty():
		return false
	var property_data := get_rented_property()
	if property_data.is_empty():
		return false
	var startup_cost := int(property_data.get(
		"business_startup_cost",
		restaurant_definition.get("startup_cost", RESTAURANT_STARTUP_COST)
	))
	if cash < startup_cost:
		return false
	cash -= startup_cost
	business_active = true
	business_type = str(restaurant_definition.get("type", "restaurant"))
	business_name = name.strip_edges()
	if business_name.is_empty():
		business_name = str(property_data.get("default_business_name", "Corner Bistro"))
	business_base_daily_revenue = int(restaurant_definition.get("base_daily_revenue", 1350000))
	business_base_daily_costs = int(restaurant_definition.get("base_daily_costs", 600000))
	business_location_demand = float(property_data.get("demand_multiplier", 1.0))
	_save_game()
	state_changed.emit()
	return true




func get_office_upgrades() -> Array:
	if not has_new_startup:
		return []
	var purchased: Array = startup_company.get("office_upgrades", [])
	var result: Array = []
	for value in office_upgrade_catalog:
		if not value is Dictionary:
			continue
		var upgrade: Dictionary = value.duplicate(true)
		upgrade["purchased"] = purchased.has(str(upgrade.get("id", "")))
		upgrade["can_purchase"] = (
			not bool(upgrade["purchased"])
			and cash >= int(upgrade.get("cost", 0))
			and get_completed_project_count() >= int(upgrade.get("minimum_completed_projects", 0))
		)
		result.append(upgrade)
	return result


func purchase_office_upgrade(upgrade_id: String) -> bool:
	if not has_new_startup:
		return false
	var upgrade: Dictionary = {}
	for value in office_upgrade_catalog:
		if str(value.get("id", "")) == upgrade_id:
			upgrade = value.duplicate(true)
			break
	if upgrade.is_empty():
		return false
	var purchased: Array = startup_company.get("office_upgrades", []).duplicate(true)
	if purchased.has(upgrade_id):
		return false
	var cost := int(upgrade.get("cost", 0))
	if cost <= 0 or cash < cost:
		return false
	if get_completed_project_count() < int(upgrade.get("minimum_completed_projects", 0)):
		return false
	if not _apply_finance_transaction(
		"office_upgrade",
		"expense",
		cost,
		"Office upgrade: %s" % str(upgrade.get("name", upgrade_id)),
		upgrade_id
	):
		return false
	purchased.append(upgrade_id)
	startup_company["office_upgrades"] = purchased
	startup_company["office_capacity_bonus"] = int(startup_company.get("office_capacity_bonus", 0)) + int(upgrade.get("capacity_bonus", 0))
	if int(upgrade.get("reputation_bonus", 0)) > 0:
		business_reputation = clampf(business_reputation + float(upgrade.get("reputation_bonus", 0)), 0.0, 100.0)
		startup_company["reputation"] = business_reputation
	startup_company["cash"] = cash
	_save_game()
	state_changed.emit()
	return true


func get_employee_capacity() -> int:
	if has_new_startup:
		var office := get_startup_office(startup_office_id)
		var base_capacity := int(office.get("employee_capacity", startup_company.get("office_capacity", 4)))
		return maxi(0, base_capacity + int(startup_company.get("office_capacity_bonus", 0)))
	return maxi(0, int(restaurant_definition.get("employee_capacity", 5)))


func _get_employee_candidate(candidate_id: String) -> Dictionary:
	for candidate in employee_catalog:
		if str(candidate.get("id", "")) == candidate_id:
			return candidate.duplicate(true)
	return {}


func get_available_candidates() -> Array:
	var candidates: Array = []
	for candidate_id in available_candidate_ids:
		var candidate := _get_employee_candidate(str(candidate_id))
		if not candidate.is_empty():
			candidates.append(candidate)
	return candidates


func can_hire_employee(candidate_id: String) -> bool:
	if not business_active or hired_employees.size() >= get_employee_capacity():
		return false
	if not available_candidate_ids.has(candidate_id):
		return false
	var candidate := _get_employee_candidate(candidate_id)
	if candidate.is_empty():
		return false
	if has_new_startup:
		var industry := get_current_industry()
		var allowed_roles: Array = industry.get("available_roles", [])
		if not allowed_roles.has(str(candidate.get("role_id", ""))):
			return false
		if str(candidate.get("industry_id", "")) != selected_industry_id:
			return false
	return cash >= int(candidate.get("hiring_fee", 0))


func hire_employee(candidate_id: String) -> bool:
	if not can_hire_employee(candidate_id):
		return false
	var candidate := _get_employee_candidate(candidate_id)
	var hiring_fee := int(candidate.get("hiring_fee", 0))
	if has_new_startup:
		_apply_finance_transaction("hiring_fee", "expense", hiring_fee, "Hiring fee: %s" % str(candidate.get("name", candidate_id)), candidate_id)
	else:
		cash -= hiring_fee
	candidate["hired_day"] = current_day
	hired_employees.append(candidate)
	available_candidate_ids.erase(candidate_id)
	if has_new_startup:
		var employee_ids: Array = startup_company.get("employee_ids", [])
		employee_ids.append(candidate_id)
		startup_company["employee_ids"] = employee_ids
		startup_company["cash"] = cash
	_save_game()
	state_changed.emit()
	return true


func get_daily_salary_cost() -> int:
	var total := 0
	for employee in hired_employees:
		total += maxi(0, int(employee.get("salary_per_day", 0)))
	return total


func get_staff_productivity_multiplier() -> float:
	var productivity_total := 0.0
	for employee in hired_employees:
		productivity_total += maxf(0.0, float(employee.get("productivity", 1.0)))
	return 1.0 + minf(0.35, productivity_total * 0.07)


func advance_day() -> void:
	if not business_active:
		return

	if has_new_startup:
		var projects: Array = startup_company.get("projects", [])
		var day_number := current_day + 1
		var has_daily_activity := false
		var project_daily_costs := 0
		var daily_revenue := 0
		var daily_project_revenue := 0
		var daily_franchise_revenue := 0
		var review_reputation_delta := 0.0
		var updated_projects := projects.duplicate(true)

		for index in range(updated_projects.size()):
			var project: Dictionary = updated_projects[index]
			var status := str(project.get("status", ""))
			var stage := str(project.get("stage", ""))
			var industry_id := str(project.get("industry_id", ""))
			var should_advance := false
			var contract_status := str(project.get("publisher_contract_status", ""))
			if contract_status.is_empty() and int(project.get("publisher_contract_term_days", 0)) > 0:
				contract_status = "active"
			var has_active_publisher_contract := contract_status == "active"
			var active_update: Dictionary = project.get("post_launch_update_active", {})
			var has_active_post_launch_update := not active_update.is_empty()
			var franchise_products: Array = project.get("franchise_products", [])
			var has_active_franchise_products := false
			for franchise_product in franchise_products:
				if str(franchise_product.get("stage", "")) in ["development", "released"]:
					has_active_franchise_products = true
					break
			if status == "in_progress" and ((industry_id == "game_dev" and stage in ["development", "qa"]) or (industry_id == "software_house" and stage == "development") or industry_id not in ["game_dev", "software_house"]):
				should_advance = true
			elif industry_id == "ai_automation" and bool(project.get("subscription_active", false)):
				should_advance = true
			elif industry_id == "game_dev" and stage == "launched" and (
				int(project.get("sales_days_remaining", 0)) > 0 or has_active_publisher_contract or has_active_post_launch_update or has_active_franchise_products
			):
				should_advance = true
			elif industry_id == "software_house" and bool(project.get("maintenance_active", false)):
				should_advance = true
			elif industry_id == "game_dev" and stage == "sales_ended" and (
				has_active_publisher_contract or has_active_post_launch_update or has_active_franchise_products
			):
				should_advance = true
			if not should_advance:
				continue

			var project_result: Dictionary = ProjectSimulationScript.advance_project(
				project,
				hired_employees,
				day_number,
				game_market_options
			)
			updated_projects[index] = project_result.get("project", project)
			var franchise_result := GameFranchiseSimulationScript.advance_products(updated_projects[index], day_number)
			updated_projects[index] = franchise_result.get("project", updated_projects[index])
			project_daily_costs += int(project_result.get("daily_cost", 0))
			daily_project_revenue += int(project_result.get("revenue", 0))
			daily_franchise_revenue += int(franchise_result.get("revenue", 0))
			daily_revenue += int(project_result.get("revenue", 0)) + int(franchise_result.get("revenue", 0))
			review_reputation_delta += float(project_result.get("reputation_delta", 0.0))
			has_daily_activity = true

		if not has_daily_activity:
			return

		current_day = day_number
		var office := get_startup_office(startup_office_id)
		last_daily_rent = int(office.get("daily_rent", 0))
		last_daily_salary_cost = get_daily_salary_cost()
		last_daily_revenue = daily_revenue
		last_daily_costs = last_daily_rent + last_daily_salary_cost + project_daily_costs
		last_daily_profit = last_daily_revenue - last_daily_costs
		lifetime_revenue += last_daily_revenue
		lifetime_costs += last_daily_costs
		business_days_operated += 1
		if daily_project_revenue > 0:
			_apply_finance_transaction("project_revenue", "income", daily_project_revenue, "Daily project revenue")
		if daily_franchise_revenue > 0:
			_apply_finance_transaction("franchise_revenue", "income", daily_franchise_revenue, "Daily franchise product revenue")
		if project_daily_costs > 0:
			_apply_finance_transaction("project_operating_cost", "expense", project_daily_costs, "Daily project operating costs")
		if last_daily_rent > 0:
			_apply_finance_transaction("office_rent", "expense", last_daily_rent, "Daily startup office rent", startup_office_id)
		if last_daily_salary_cost > 0:
			_apply_finance_transaction("payroll", "expense", last_daily_salary_cost, "Daily employee payroll")
		if absf(review_reputation_delta) > 0.0001:
			business_reputation = clampf(business_reputation + review_reputation_delta, 0.0, 100.0)
		elif last_daily_revenue > 0:
			business_reputation = minf(100.0, business_reputation + 0.03)
		else:
			business_reputation = maxf(0.0, business_reputation - 0.02)
		startup_company["cash"] = cash
		startup_company["reputation"] = business_reputation
		startup_company["projects"] = updated_projects
		refresh_business_opportunities()
		_save_game()
		state_changed.emit()
		return

	current_day += 1
	var property_data := get_rented_property()
	last_daily_rent = int(property_data.get("daily_rent", 0))
	last_daily_salary_cost = get_daily_salary_cost()
	var result: Dictionary = Economy.calculate_day(
		business_type,
		current_day,
		business_location_demand,
		business_base_daily_revenue,
		business_base_daily_costs,
		last_daily_rent,
		last_daily_salary_cost,
		get_staff_productivity_multiplier()
	)
	last_daily_revenue = int(result.get("revenue", 0))
	last_daily_costs = int(result.get("costs", 0))
	last_daily_profit = int(result.get("profit", 0))
	lifetime_revenue += last_daily_revenue
	lifetime_costs += last_daily_costs
	business_days_operated += 1
	cash += last_daily_profit
	if last_daily_profit > 0:
		business_reputation = minf(100.0, business_reputation + 0.15)
	else:
		business_reputation = maxf(0.0, business_reputation - 0.10)
	_save_game()
	state_changed.emit()

func _save_game() -> void:
	if has_new_startup:
		startup_company["cash"] = cash
		startup_company["reputation"] = business_reputation
	var save_data := {
		"save_version": CURRENT_SAVE_VERSION,
		"player_name": player_name,
		"player_gender": player_gender,
		"avatar_style_id": avatar_style_id,
		"current_day": current_day,
		"cash": cash,
		"finance_ledger": finance_ledger,
		"next_finance_transaction_id": next_finance_transaction_id,
		"rented_property_id": rented_property_id,
		"business_active": business_active,
		"business_name": business_name,
		"business_type": business_type,
		"business_base_daily_revenue": business_base_daily_revenue,
		"business_base_daily_costs": business_base_daily_costs,
		"business_location_demand": business_location_demand,
		"lifetime_revenue": lifetime_revenue,
		"lifetime_costs": lifetime_costs,
		"business_days_operated": business_days_operated,
		"business_reputation": business_reputation,
		"last_daily_revenue": last_daily_revenue,
		"last_daily_costs": last_daily_costs,
		"last_daily_rent": last_daily_rent,
		"last_daily_salary_cost": last_daily_salary_cost,
		"last_daily_profit": last_daily_profit,
		"hired_employees": hired_employees,
		"available_candidate_ids": available_candidate_ids,
		"legacy_mode": legacy_mode,
		"selected_industry_id": selected_industry_id,
		"startup_office_id": startup_office_id,
		"startup_company": startup_company
	}
	if not Save.save_data(save_data, save_file_path, backup_file_path):
		push_warning("Game progress could not be saved.")


static func is_legacy_save_data(data: Dictionary) -> bool:
	if data.has("legacy_mode"):
		return bool(data.get("legacy_mode", false))
	var saved_version := int(data.get("save_version", 3))
	var has_legacy_business := bool(data.get("business_active", false)) or not str(data.get("rented_property_id", "")).is_empty()
	return saved_version <= 3 and has_legacy_business


func _validate_save_snapshot(data: Dictionary) -> bool:
	if data.is_empty():
		return false

	var startup_value: Variant = data.get("startup_company", {})
	if startup_value is Dictionary and not startup_value.is_empty():
		var saved_industry_id := str(data.get("selected_industry_id", startup_value.get("industry_id", "")))
		var saved_office_id := str(data.get("startup_office_id", ""))
		if get_industry(saved_industry_id).is_empty() or get_startup_office(saved_office_id).is_empty():
			return false
		if str(startup_value.get("industry_id", saved_industry_id)) != saved_industry_id:
			return false
		if startup_value.has("projects") and not startup_value.get("projects") is Array:
			return false
		var saved_employees: Variant = data.get("hired_employees", [])
		if not saved_employees is Array:
			return false
		if startup_value.has("cash") and data.has("cash"):
			if int(startup_value.get("cash", 0)) != int(data.get("cash", 0)):
				return false

		var saved_ledger: Variant = data.get("finance_ledger", null)
		if saved_ledger != null:
			if not saved_ledger is Array:
				return false
			if not saved_ledger.is_empty():
				if not FinanceLedgerScript.validate_entries(saved_ledger).is_empty():
					return false
				var saved_balance := int(startup_value.get("cash", data.get("cash", 0)))
				var summary := FinanceLedgerScript.summarize(saved_ledger, saved_balance)
				if int(summary.get("reconciliation_delta", 1)) != 0:
					return false
	else:
		var saved_property_id := str(data.get("rented_property_id", ""))
		if not saved_property_id.is_empty() and get_property(saved_property_id).is_empty():
			return false
	return true


func _load_game() -> void:
	var data: Dictionary = Save.load_data(
		save_file_path,
		backup_file_path,
		Callable(self, "_validate_save_snapshot")
	)
	if data.is_empty():
		return

	player_name = str(data.get("player_name", player_name))
	player_gender = str(data.get("player_gender", player_gender))
	avatar_style_id = str(data.get("avatar_style_id", "classic"))
	if avatar_style_id not in ["classic", "creative", "modern"]:
		avatar_style_id = "classic"
	current_day = maxi(1, int(data.get("current_day", current_day)))
	cash = int(data.get("cash", cash))

	var loaded_startup: Variant = data.get("startup_company", {})
	if loaded_startup is Dictionary and not loaded_startup.is_empty():
		startup_company = loaded_startup.duplicate(true)
		selected_industry_id = str(data.get("selected_industry_id", startup_company.get("industry_id", "")))
		startup_office_id = str(data.get("startup_office_id", ""))
		if get_industry(selected_industry_id).is_empty() or get_startup_office(startup_office_id).is_empty():
			push_warning("Startup save references an unknown industry or office. The save was not loaded as a playable startup.")
			startup_company.clear()
			return
		has_new_startup = true
		business_active = true
		business_name = str(startup_company.get("name", "Startup"))
		business_type = selected_industry_id
		business_reputation = clampf(float(startup_company.get("reputation", 5.0)), 0.0, 100.0)
		cash = int(startup_company.get("cash", cash))
		if not startup_company.get("projects", null) is Array:
			startup_company["projects"] = []
		employee_catalog = technology_employee_catalog.duplicate(true)
	else:
		# Version 3 and earlier saves keep their original restaurant semantics.
		business_active = bool(data.get("business_active", false))
		business_name = str(data.get("business_name", ""))
		business_type = str(data.get("business_type", ""))
		rented_property_id = str(data.get("rented_property_id", ""))
		legacy_mode = is_legacy_save_data(data)
		if business_active and rented_property_id.is_empty() and not get_property("cedar_shop").is_empty():
			rented_property_id = "cedar_shop"
		if not rented_property_id.is_empty() and get_property(rented_property_id).is_empty():
			rented_property_id = ""
		employee_catalog = legacy_employee_catalog.duplicate(true)

	business_reputation = clampf(float(data.get("business_reputation", business_reputation)), 0.0, 100.0)
	business_base_daily_revenue = int(data.get("business_base_daily_revenue", business_base_daily_revenue))
	business_base_daily_costs = int(data.get("business_base_daily_costs", business_base_daily_costs))
	business_location_demand = float(data.get("business_location_demand", business_location_demand))
	lifetime_revenue = int(data.get("lifetime_revenue", lifetime_revenue))
	lifetime_costs = int(data.get("lifetime_costs", lifetime_costs))
	business_days_operated = int(data.get("business_days_operated", business_days_operated))
	last_daily_revenue = int(data.get("last_daily_revenue", last_daily_revenue))
	last_daily_costs = int(data.get("last_daily_costs", last_daily_costs))
	last_daily_rent = int(data.get("last_daily_rent", last_daily_rent))
	last_daily_salary_cost = int(data.get("last_daily_salary_cost", 0))
	last_daily_profit = int(data.get("last_daily_profit", last_daily_profit))

	var loaded_finance_ledger: Variant = data.get("finance_ledger", null)
	if has_new_startup:
		finance_ledger.clear()
		if loaded_finance_ledger is Array and not loaded_finance_ledger.is_empty():
			var candidate_ledger: Array = loaded_finance_ledger.duplicate(true)
			var ledger_errors := FinanceLedgerScript.validate_entries(candidate_ledger)
			if ledger_errors.is_empty():
				finance_ledger = candidate_ledger
			else:
				push_warning("Saved finance ledger is invalid. Historical transactions are replaced by an opening balance.")
				_append_finance_opening_balance()
		else:
			_append_finance_opening_balance()
		next_finance_transaction_id = maxi(
			next_finance_transaction_id,
			int(data.get("next_finance_transaction_id", finance_ledger.size() + 1))
		)

	var loaded_hired_employees: Variant = data.get("hired_employees", [])
	if loaded_hired_employees is Array:
		hired_employees = loaded_hired_employees
	var loaded_candidate_ids: Variant = data.get("available_candidate_ids", null)
	if loaded_candidate_ids is Array:
		available_candidate_ids = loaded_candidate_ids
	elif has_new_startup:
		available_candidate_ids.clear()
		for candidate in employee_catalog:
			if str(candidate.get("industry_id", "")) == selected_industry_id:
				available_candidate_ids.append(str(candidate.get("id", "")))
	elif legacy_mode:
		available_candidate_ids.clear()
		for candidate in employee_catalog:
			available_candidate_ids.append(str(candidate.get("id", "")))

	if has_new_startup:
		if not startup_company.get("opportunities", null) is Array:
			startup_company["opportunities"] = []
		if not startup_company.get("investors", null) is Array:
			startup_company["investors"] = []
		refresh_business_opportunities()
