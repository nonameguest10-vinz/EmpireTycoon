extends SceneTree

const GameDevelopmentSimulation = preload("res://scripts/core/game_development_simulation.gd")
const ProjectSimulation = preload("res://scripts/core/project_simulation.gd")
const TEMPLATE_PATH := "res://data/projects/industry_project_templates.json"


func _init() -> void:
	var options := GameDevelopmentSimulation.get_design_options()
	var market_options := GameDevelopmentSimulation.get_market_options()
	if market_options.is_empty():
		checks_passed = false
	var templates: Variant = _load_json(TEMPLATE_PATH)
	var game_template: Dictionary = {}
	if templates is Array:
		for template in templates:
			if str(template.get("industry_id", "")) == "game_dev":
				game_template = template
	var checks_passed: bool = not options.is_empty() and not game_template.is_empty()

	var concept := {
		"genre": "adventure",
		"theme": "fantasy",
		"platform": "pc",
		"audience": "core",
		"scope": "standard"
	}
	var base_project := ProjectSimulation.create_project(
		"game_test_001",
		"studio_test",
		game_template,
		"Chronicles of Nova",
		1,
		["programmer_1", "designer_1", "qa_1"]
	)
	var game_project := GameDevelopmentSimulation.apply_game_concept(base_project, concept, options)
	if game_project.is_empty():
		checks_passed = false

	var invalid_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "not_a_genre",
		"theme": "fantasy",
		"platform": "pc",
		"audience": "core",
		"scope": "standard"
	}, options)
	if not invalid_project.is_empty():
		checks_passed = false

	var employees: Array = [
		{"id": "programmer_1", "role_id": "programmer", "productivity": 1.10, "experience_years": 3},
		{"id": "designer_1", "role_id": "game_designer", "productivity": 1.08, "experience_years": 2},
		{"id": "qa_1", "role_id": "qa_tester", "productivity": 1.12, "experience_years": 3}
	]
	var development_completed := false
	var qa_completed := false
	var daily_cost_total := 0
	for simulated_day in range(1, 40):
		if str(game_project.get("stage", "")) == "ready_to_launch":
			qa_completed = true
			break
		var result := ProjectSimulation.advance_project(game_project, employees, simulated_day + 1)
		game_project = result.get("project", game_project)
		daily_cost_total += int(result.get("daily_cost", 0))
		if str(game_project.get("stage", "")) == "qa":
			development_completed = true

	if not development_completed or not qa_completed:
		checks_passed = false
	if int(game_project.get("bug_count", -1)) != 0:
		checks_passed = false
	if int(game_project.get("qa_days_remaining", -1)) != 0:
		checks_passed = false

	var launch_config := {
		"price": 69000,
		"campaign_id": "community_push",
		"publisher_id": "indie_publisher"
	}
	var forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, launch_config, market_options)
	if forecast.is_empty():
		checks_passed = false
	else:
		if float(forecast.get("review_score", 0.0)) < 1.0 or float(forecast.get("review_score", 0.0)) > 10.0:
			checks_passed = false
		if int(forecast.get("review_count", 0)) <= 0:
			checks_passed = false
		if int(forecast.get("target_units", 0)) <= 0:
			checks_passed = false
		if int(forecast.get("estimated_net_revenue", 0)) <= 0:
			checks_passed = false

	var cheaper_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 49000, "campaign_id": "community_push", "publisher_id": "indie_publisher"
	}, market_options)
	var major_campaign_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "major_campaign", "publisher_id": "indie_publisher"
	}, market_options)
	var self_publish_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "community_push", "publisher_id": "self_publish"
	}, market_options)
	if cheaper_forecast.is_empty() or major_campaign_forecast.is_empty() or self_publish_forecast.is_empty():
		checks_passed = false
	else:
		if int(cheaper_forecast.get("target_units", 0)) <= int(forecast.get("target_units", 0)):
			checks_passed = false
		if int(major_campaign_forecast.get("target_units", 0)) <= int(forecast.get("target_units", 0)):
			checks_passed = false
		if int(self_publish_forecast.get("estimated_publisher_share", 0)) != 0:
			checks_passed = false
		if int(forecast.get("campaign_cost", 0)) <= 0:
			checks_passed = false

	if not GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 0, "campaign_id": "organic", "publisher_id": "self_publish"
	}, market_options).is_empty():
		checks_passed = false

	var launch_result := GameDevelopmentSimulation.launch_game_project(game_project, 12.0, 25, launch_config, market_options)
	if launch_result.is_empty():
		checks_passed = false
	else:
		game_project = launch_result.get("project", {})
		if str(game_project.get("stage", "")) != "launched":
			checks_passed = false
		if int(game_project.get("launch_revenue", -1)) != 0:
			checks_passed = false
		if int(launch_result.get("marketing_cost", 0)) != int(forecast.get("campaign_cost", -1)):
			checks_passed = false
		var sales_total_units := 0
		var sales_total_revenue := 0
		for sales_day in range(30):
			var sales_result := GameDevelopmentSimulation.advance_sales_day(game_project)
			game_project = sales_result.get("project", game_project)
			sales_total_units += int(sales_result.get("units_sold", 0))
			sales_total_revenue += int(sales_result.get("revenue", 0))
		if str(game_project.get("stage", "")) != "sales_ended":
			checks_passed = false
		if sales_total_units != int(forecast.get("target_units", 0)):
			checks_passed = false
		if sales_total_revenue != int(game_project.get("sales_net_revenue", 0)):
			checks_passed = false
		if int(game_project.get("sales_gross_revenue", 0)) <= sales_total_revenue:
			checks_passed = false
		if int(game_project.get("sales_days_remaining", -1)) != 0:
			checks_passed = false

	var small_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "casual", "theme": "cozy", "platform": "mobile", "audience": "family", "scope": "small"
	}, options)
	var ambitious_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "strategy", "theme": "sci_fi", "platform": "pc", "audience": "core", "scope": "ambitious"
	}, options)
	if small_project.is_empty() or ambitious_project.is_empty():
		checks_passed = false
	else:
		if int(ambitious_project.get("setup_cost", 0)) <= int(small_project.get("setup_cost", 0)):
			checks_passed = false
		if int(ambitious_project.get("duration_days", 0)) <= int(small_project.get("duration_days", 0)):
			checks_passed = false
		if int(ambitious_project.get("base_completion_revenue", 0)) <= int(small_project.get("base_completion_revenue", 0)):
			checks_passed = false

	if daily_cost_total <= 0:
		checks_passed = false

	if not checks_passed:
		push_error("Game Development gameplay smoke tests failed.")
		quit(1)
		return
	print("Game Development tests passed: concept, scope, development, QA, reviews, pricing, marketing, publisher terms, and 30-day sales.")
	quit(0)


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
