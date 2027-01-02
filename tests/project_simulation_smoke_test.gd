extends SceneTree

const ProjectSimulation = preload("res://scripts/core/project_simulation.gd")
const GameDevelopmentSimulation = preload("res://scripts/core/game_development_simulation.gd")
const TEMPLATES_PATH := "res://data/projects/industry_project_templates.json"


func _init() -> void:
	var templates: Variant = _load_json(TEMPLATES_PATH)
	var checks_passed: bool = false
	if templates is Array:
		checks_passed = templates.size() == 5
	var seen_industries: Dictionary = {}
	var market_options := GameDevelopmentSimulation.get_market_options()
	var employees: Array = [
		{
			"id": "test_specialist",
			"role_id": "qa_tester",
			"productivity": 1.15,
			"experience_years": 3
		}
	]

	if templates is Array:
		for template in templates:
			var industry_id := str(template.get("industry_id", ""))
			if industry_id.is_empty() or seen_industries.has(industry_id):
				checks_passed = false
			seen_industries[industry_id] = true

			var project := ProjectSimulation.create_project(
				"test_project_%s" % industry_id,
				"test_company",
				template,
				str(template.get("default_project_name", "Test Project")),
				1,
				["test_specialist"]
			)
			if project.is_empty():
				checks_passed = false
				continue
			if industry_id == "software_house":
				if str(project.get("stage", "")) != "proposal" or str(project.get("contract_status", "")) != "proposal_pending":
					checks_passed = false
				continue

			if industry_id == "game_dev":
				var design_options := GameDevelopmentSimulation.get_design_options()
				project = GameDevelopmentSimulation.apply_game_concept(project, {
					"genre": "adventure",
					"theme": "fantasy",
					"platform": "pc",
					"audience": "core",
					"scope": "standard"
				}, design_options)
				if project.is_empty():
					checks_passed = false
					continue

			var daily_cost_total := 0
			var completion_revenue := 0
			for simulated_day in range(1, 40):
				if industry_id == "game_dev" and str(project.get("stage", "")) == "ready_to_launch":
					break
				var result: Dictionary = ProjectSimulation.advance_project(project, employees, simulated_day + 1, market_options)
				project = result.get("project", project)
				daily_cost_total += int(result.get("daily_cost", 0))
				completion_revenue += int(result.get("revenue", 0))
				if industry_id != "game_dev" and str(project.get("status", "")) == "completed":
					break

			if industry_id == "game_dev":
				if str(project.get("stage", "")) != "ready_to_launch":
					checks_passed = false
				else:
					var launch_result := GameDevelopmentSimulation.launch_game_project(project, 10.0, 20, {
						"price": 69000,
						"campaign_id": "organic",
						"publisher_id": "self_publish"
					}, market_options)
					project = launch_result.get("project", project)
					for sales_day in range(30):
						var sales_result: Dictionary = ProjectSimulation.advance_project(project, employees, 21 + sales_day, market_options)
						project = sales_result.get("project", project)
						completion_revenue += int(sales_result.get("revenue", 0))
					if str(project.get("stage", "")) != "sales_ended":
						checks_passed = false
					if int(project.get("sales_units_sold", 0)) != int(project.get("sales_target_units", -1)):
						checks_passed = false
					if completion_revenue != int(project.get("sales_net_revenue", -1)):
						checks_passed = false
			if str(project.get("status", "")) != "completed":
				checks_passed = false
			if float(project.get("progress", 0.0)) < 100.0:
				checks_passed = false
			if industry_id != "game_dev" and completion_revenue <= 0:
				checks_passed = false
			if daily_cost_total <= 0:
				checks_passed = false
			if int(project.get("total_operating_costs", 0)) != daily_cost_total:
				checks_passed = false

	if seen_industries.size() != 5:
		checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon project simulation smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon project tests passed: all five industry templates, including the Game Studio release-to-sales route.")
	quit(0)


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
