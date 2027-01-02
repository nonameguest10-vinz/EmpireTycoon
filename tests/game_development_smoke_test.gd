extends SceneTree

const GameDevelopmentSimulation = preload("res://scripts/core/game_development_simulation.gd")
const GameFranchiseSimulation = preload("res://scripts/core/game_franchise_simulation.gd")
const ProjectSimulation = preload("res://scripts/core/project_simulation.gd")
const TEMPLATE_PATH := "res://data/projects/industry_project_templates.json"


func _init() -> void:
	var options := GameDevelopmentSimulation.get_design_options()
	var market_options := GameDevelopmentSimulation.get_market_options()
	var templates: Variant = _load_json(TEMPLATE_PATH)
	var game_template: Dictionary = {}
	if templates is Array:
		for template in templates:
			if str(template.get("industry_id", "")) == "game_dev":
				game_template = template
	var checks_passed: bool = not options.is_empty() and not game_template.is_empty() and not market_options.is_empty()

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
		checks_passed = _mark_failed(1)

	var invalid_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "not_a_genre",
		"theme": "fantasy",
		"platform": "pc",
		"audience": "core",
		"scope": "standard"
	}, options)
	if not invalid_project.is_empty():
		checks_passed = _mark_failed(2)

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
		checks_passed = _mark_failed(3)
	if int(game_project.get("bug_count", -1)) != 0:
		checks_passed = _mark_failed(4)
	if int(game_project.get("qa_days_remaining", -1)) != 0:
		checks_passed = _mark_failed(5)

	var launch_config := {
		"price": 69000,
		"campaign_id": "community_push",
		"distribution_id": "indie_pc_store",
		"publisher_id": "indie_publisher"
	}
	var forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, launch_config, market_options)
	if forecast.is_empty():
		checks_passed = _mark_failed(6)
	else:
		if float(forecast.get("review_score", 0.0)) < 1.0 or float(forecast.get("review_score", 0.0)) > 10.0:
			checks_passed = _mark_failed(7)
		if int(forecast.get("estimated_review_count", 0)) <= 0:
			checks_passed = _mark_failed(8)
		if int(forecast.get("target_units", 0)) <= 0:
			checks_passed = _mark_failed(9)
		if int(forecast.get("estimated_net_revenue", 0)) <= 0:
			checks_passed = _mark_failed(10)
		if int(forecast.get("estimated_publisher_share", 0)) != (
			int(forecast.get("estimated_advance_recouped", 0)) +
			int(forecast.get("estimated_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed(11)
		if int(forecast.get("estimated_net_revenue", 0)) != (
			int(forecast.get("estimated_gross_revenue", 0)) -
			int(forecast.get("estimated_platform_fee", 0)) -
			int(forecast.get("estimated_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed(12)
		if int(forecast.get("estimated_publisher_advance_remaining", -1)) != (
			int(forecast.get("publisher_advance", 0)) -
			int(forecast.get("estimated_advance_recouped", 0))
		):
			checks_passed = _mark_failed(13)

	var cheaper_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 49000, "campaign_id": "community_push", "distribution_id": "indie_pc_store", "publisher_id": "indie_publisher"
	}, market_options)
	var major_campaign_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "major_campaign", "distribution_id": "indie_pc_store", "publisher_id": "indie_publisher"
	}, market_options)
	var self_publish_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "community_push", "distribution_id": "indie_pc_store", "publisher_id": "self_publish"
	}, market_options)
	var organic_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "organic", "distribution_id": "indie_pc_store", "publisher_id": "indie_publisher"
	}, market_options)
	var lower_royalty_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "community_push", "distribution_id": "indie_pc_store",
		"publisher_id": "indie_publisher", "contract_terms_id": "lower_royalty"
	}, market_options)
	var marketing_support_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "community_push", "distribution_id": "indie_pc_store",
		"publisher_id": "indie_publisher", "contract_terms_id": "marketing_support"
	}, market_options)
	var major_publisher_forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "community_push", "distribution_id": "indie_pc_store", "publisher_id": "major_publisher"
	}, market_options)
	if cheaper_forecast.is_empty() or major_campaign_forecast.is_empty() or self_publish_forecast.is_empty() or major_publisher_forecast.is_empty() or organic_forecast.is_empty() or lower_royalty_forecast.is_empty() or marketing_support_forecast.is_empty():
		checks_passed = _mark_failed(14)
	else:
		if int(cheaper_forecast.get("target_units", 0)) <= int(forecast.get("target_units", 0)):
			checks_passed = _mark_failed(15)
		if int(major_campaign_forecast.get("target_units", 0)) <= int(forecast.get("target_units", 0)):
			checks_passed = _mark_failed(16)
		if int(self_publish_forecast.get("estimated_publisher_share", 0)) != 0:
			checks_passed = _mark_failed(17)
		if int(forecast.get("publisher_advance", 0)) != 1500000:
			checks_passed = _mark_failed(18)
		if int(forecast.get("publisher_contract_term_days", 0)) != 180:
			checks_passed = _mark_failed(19)
		if int(major_publisher_forecast.get("publisher_advance", 0)) != 5000000:
			checks_passed = _mark_failed(20)
		if int(major_publisher_forecast.get("publisher_contract_term_days", 0)) != 365:
			checks_passed = _mark_failed(21)
		if float(lower_royalty_forecast.get("publisher_share", 1.0)) >= float(forecast.get("publisher_share", 0.0)):
			checks_passed = _mark_failed(22)
		if int(lower_royalty_forecast.get("publisher_advance", -1)) >= int(forecast.get("publisher_advance", 0)):
			checks_passed = _mark_failed(23)
		if float(marketing_support_forecast.get("publisher_share", 0.0)) <= float(forecast.get("publisher_share", 1.0)):
			checks_passed = _mark_failed(24)
		if int(marketing_support_forecast.get("publisher_advance", 0)) <= int(forecast.get("publisher_advance", 0)):
			checks_passed = _mark_failed(25)
		if float(marketing_support_forecast.get("publisher_visibility_multiplier", 0.0)) <= float(forecast.get("publisher_visibility_multiplier", 1.0)):
			checks_passed = _mark_failed(26)
		if int(marketing_support_forecast.get("publisher_contract_term_days", 0)) <= int(forecast.get("publisher_contract_term_days", 0)):
			checks_passed = _mark_failed(27)
		if str(lower_royalty_forecast.get("contract_terms_id", "")) != "lower_royalty":
			checks_passed = _mark_failed(28)
		if int(forecast.get("campaign_cost", 0)) <= 0:
			checks_passed = _mark_failed(29)
		if str(forecast.get("distribution_id", "")) != "indie_pc_store":
			checks_passed = _mark_failed(30)
		if int(forecast.get("listing_fee", 0)) != 250000:
			checks_passed = _mark_failed(31)
		if int(forecast.get("estimated_platform_fee", 0)) <= 0:
			checks_passed = _mark_failed(32)
		if int(forecast.get("total_launch_cost", 0)) != int(forecast.get("campaign_cost", 0)) + 250000:
			checks_passed = _mark_failed(33)
		if int(forecast.get("organic_target_units", 0)) != int(organic_forecast.get("target_units", -1)):
			checks_passed = _mark_failed(34)
		if int(forecast.get("campaign_incremental_units", 0)) != (
			int(forecast.get("target_units", 0)) - int(forecast.get("organic_target_units", 0))
		):
			checks_passed = _mark_failed(35)
		if int(forecast.get("campaign_incremental_units", 0)) <= 0:
			checks_passed = _mark_failed(36)
		if int(forecast.get("estimated_incremental_gross_revenue", 0)) != (
			int(forecast.get("campaign_incremental_units", 0)) * int(forecast.get("price", 0))
		):
			checks_passed = _mark_failed(37)

	if not GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 0, "campaign_id": "organic", "distribution_id": "indie_pc_store", "publisher_id": "self_publish"
	}, market_options).is_empty():
		checks_passed = _mark_failed(38)
	if not GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "organic", "distribution_id": "mobile_app_store", "publisher_id": "self_publish"
	}, market_options).is_empty():
		checks_passed = _mark_failed(39)

	var launch_result := GameDevelopmentSimulation.launch_game_project(game_project, 12.0, 25, launch_config, market_options)
	if launch_result.is_empty():
		checks_passed = _mark_failed(40)
	else:
		game_project = launch_result.get("project", {})
		if str(game_project.get("stage", "")) != "launched":
			checks_passed = _mark_failed(41)
		if int(game_project.get("launch_revenue", -1)) != 0:
			checks_passed = _mark_failed(42)
		if int(launch_result.get("marketing_cost", 0)) != int(forecast.get("campaign_cost", -1)):
			checks_passed = _mark_failed(43)
		if int(launch_result.get("distribution_listing_fee", 0)) != 250000:
			checks_passed = _mark_failed(44)
		if int(launch_result.get("total_launch_cost", 0)) != int(forecast.get("total_launch_cost", -1)):
			checks_passed = _mark_failed(45)
		if float(game_project.get("platform_fee_rate", 0.0)) != 0.12:
			checks_passed = _mark_failed(46)
		if int(launch_result.get("publisher_advance", 0)) != 1500000:
			checks_passed = _mark_failed(47)
		if str(game_project.get("publisher_contract_terms_id", "")) != "standard":
			checks_passed = _mark_failed(48)
		if str(game_project.get("publisher_contract_status", "")) != "active":
			checks_passed = _mark_failed(49)
		if int(game_project.get("publisher_contract_days_remaining", 0)) != 180:
			checks_passed = _mark_failed(50)
		if int(game_project.get("publisher_advance_remaining", 0)) != 1500000:
			checks_passed = _mark_failed(51)
		if int(game_project.get("review_count", -1)) != 0:
			checks_passed = _mark_failed(52)
		if int(game_project.get("estimated_review_count", 0)) <= 0:
			checks_passed = _mark_failed(53)
		if int(game_project.get("marketing_incremental_units_forecast", -1)) != int(forecast.get("campaign_incremental_units", -2)):
			checks_passed = _mark_failed(54)
		var sales_total_units := 0
		var sales_total_revenue := 0
		for sales_day in range(30):
			var sales_result := GameDevelopmentSimulation.advance_sales_day(game_project, market_options)
			game_project = sales_result.get("project", game_project)
			sales_total_units += int(sales_result.get("units_sold", 0))
			sales_total_revenue += int(sales_result.get("revenue", 0))
		if str(game_project.get("stage", "")) != "sales_ended":
			checks_passed = _mark_failed(55)
		if sales_total_units != int(forecast.get("target_units", 0)):
			checks_passed = _mark_failed(56)
		if sales_total_revenue != int(game_project.get("sales_net_revenue", 0)):
			checks_passed = _mark_failed(57)
		if int(game_project.get("sales_gross_revenue", 0)) - int(game_project.get("sales_platform_fee_paid", 0)) - sales_total_revenue != int(game_project.get("sales_publisher_cash_paid", -1)):
			checks_passed = _mark_failed(58)
		if int(game_project.get("sales_platform_fee_paid", 0)) <= 0:
			checks_passed = _mark_failed(59)
		if int(game_project.get("sales_publisher_share_accrued", 0)) != (
			int(game_project.get("sales_publisher_share_recouped", 0)) +
			int(game_project.get("sales_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed(60)
		if int(game_project.get("publisher_advance_received", 0)) != 1500000:
			checks_passed = _mark_failed(61)
		if int(game_project.get("publisher_advance_remaining", -1)) != (
			1500000 - int(game_project.get("sales_publisher_share_recouped", 0))
		):
			checks_passed = _mark_failed(62)
		if int(game_project.get("review_count", 0)) <= 0:
			checks_passed = _mark_failed(63)
		if int(game_project.get("review_positive_count", 0)) + int(game_project.get("review_neutral_count", 0)) + int(game_project.get("review_negative_count", 0)) != int(game_project.get("review_count", -1)):
			checks_passed = _mark_failed(64)
		if game_project.get("review_samples", []).is_empty():
			checks_passed = _mark_failed(65)
		if float(game_project.get("review_score", 0.0)) <= 0.0 or float(game_project.get("review_score", 0.0)) > 10.0:
			checks_passed = _mark_failed(66)
		if int(game_project.get("sales_days_remaining", -1)) != 0:
			checks_passed = _mark_failed(67)
		if game_project.get("marketing_campaign_daily_history", []).size() != 30:
			checks_passed = _mark_failed(68)
		if int(game_project.get("marketing_incremental_units_attributed", 0)) <= 0:
			checks_passed = _mark_failed(69)
		if int(game_project.get("marketing_incremental_gross_revenue_attributed", 0)) <= 0:
			checks_passed = _mark_failed(70)
		if float(game_project.get("marketing_campaign_roi", -99.0)) <= -1.0:
			checks_passed = _mark_failed(71)
		if float(game_project.get("marketing_cost_per_incremental_unit", 0.0)) <= 0.0:
			checks_passed = _mark_failed(72)

	var high_review_project: Dictionary = game_project.duplicate(true)
	high_review_project["stage"] = "launched"
	high_review_project["sales_days_remaining"] = 30
	high_review_project["sales_days_elapsed"] = 0
	high_review_project["sales_units_sold"] = 0
	high_review_project["sales_target_units"] = 1000
	high_review_project["sales_daily_decay_rate"] = 0.90
	high_review_project["review_score"] = 9.5
	high_review_project["review_count"] = 0
	high_review_project["review_positive_count"] = 0
	high_review_project["review_neutral_count"] = 0
	high_review_project["review_negative_count"] = 0
	high_review_project["review_samples"] = []
	high_review_project["quality_score"] = 98.0
	var low_review_project: Dictionary = high_review_project.duplicate(true)
	low_review_project["review_score"] = 3.0
	low_review_project["quality_score"] = 30.0
	var high_review_day := GameDevelopmentSimulation.advance_sales_day(high_review_project, market_options)
	var low_review_day := GameDevelopmentSimulation.advance_sales_day(low_review_project, market_options)
	var high_project_after_reviews: Dictionary = high_review_day.get("project", {})
	var low_project_after_reviews: Dictionary = low_review_day.get("project", {})
	if int(high_review_day.get("units_sold", 0)) <= int(low_review_day.get("units_sold", 0)):
		checks_passed = _mark_failed(73)
	if int(high_project_after_reviews.get("review_positive_count", 0)) <= int(high_project_after_reviews.get("review_negative_count", 0)):
		checks_passed = _mark_failed(74)
	if int(low_project_after_reviews.get("review_negative_count", 0)) <= int(low_project_after_reviews.get("review_positive_count", 0)):
		checks_passed = _mark_failed(75)
	if float(high_project_after_reviews.get("review_score", 0.0)) <= float(low_project_after_reviews.get("review_score", 0.0)):
		checks_passed = _mark_failed(76)

	var small_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "casual", "theme": "cozy", "platform": "mobile", "audience": "family", "scope": "small"
	}, options)
	var ambitious_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "strategy", "theme": "sci_fi", "platform": "pc", "audience": "core", "scope": "ambitious"
	}, options)
	if small_project.is_empty() or ambitious_project.is_empty():
		checks_passed = _mark_failed(77)
	else:
		if int(ambitious_project.get("setup_cost", 0)) <= int(small_project.get("setup_cost", 0)):
			checks_passed = _mark_failed(78)
		if int(ambitious_project.get("duration_days", 0)) <= int(small_project.get("duration_days", 0)):
			checks_passed = _mark_failed(79)
		if int(ambitious_project.get("base_completion_revenue", 0)) <= int(small_project.get("base_completion_revenue", 0)):
			checks_passed = _mark_failed(80)

	var contract_lifecycle_project: Dictionary = game_project.duplicate(true)
	contract_lifecycle_project["stage"] = "launched"
	contract_lifecycle_project["publisher_contract_status"] = "active"
	contract_lifecycle_project["publisher_contract_days_remaining"] = 2
	contract_lifecycle_project["publisher_contract_days_elapsed"] = 0
	contract_lifecycle_project["sales_days_remaining"] = 0
	contract_lifecycle_project["sales_days_elapsed"] = 30
	var contract_day_one := GameDevelopmentSimulation.advance_game_project(contract_lifecycle_project, employees, 56, market_options)
	var contract_day_two := GameDevelopmentSimulation.advance_game_project(contract_day_one.get("project", contract_lifecycle_project), employees, 57, market_options)
	var expired_contract: Dictionary = contract_day_two.get("project", {})
	if int(expired_contract.get("publisher_contract_days_remaining", -1)) != 0:
		checks_passed = _mark_failed(81)
	if str(expired_contract.get("publisher_contract_status", "")) != "expired":
		checks_passed = _mark_failed(82)

	var renewal_result := GameDevelopmentSimulation.renew_publisher_contract(expired_contract, "lower_royalty", market_options, 58)
	var renewed_contract: Dictionary = renewal_result.get("project", {})
	if renewed_contract.is_empty():
		checks_passed = _mark_failed(83)
	else:
		if str(renewed_contract.get("publisher_contract_status", "")) != "active":
			checks_passed = _mark_failed(84)
		if int(renewed_contract.get("publisher_contract_days_remaining", 0)) != 180:
			checks_passed = _mark_failed(85)
		if float(renewed_contract.get("publisher_revenue_share", 1.0)) >= 0.12:
			checks_passed = _mark_failed(86)
		if int(renewed_contract.get("publisher_advance_received", -1)) != 1500000:
			checks_passed = _mark_failed(87)
		if int(renewed_contract.get("publisher_contract_renewal_count", 0)) != 1:
			checks_passed = _mark_failed(88)
	if not GameDevelopmentSimulation.renew_publisher_contract(contract_lifecycle_project, "standard", market_options, 59).is_empty():
		checks_passed = _mark_failed(89)

	var termination_project: Dictionary = game_project.duplicate(true)
	termination_project["stage"] = "launched"
	termination_project["publisher_contract_status"] = "active"
	termination_project["publisher_contract_days_remaining"] = 100
	termination_project["publisher_advance_remaining"] = 600000
	termination_project["sales_days_remaining"] = 30
	termination_project["sales_days_elapsed"] = 0
	termination_project["sales_units_sold"] = 0
	termination_project["sales_target_units"] = 1000
	var termination_result := GameDevelopmentSimulation.terminate_publisher_contract(termination_project, 60)
	var terminated_contract: Dictionary = termination_result.get("project", {})
	if int(termination_result.get("termination_fee", -1)) != 600000:
		checks_passed = _mark_failed(90)
	if str(terminated_contract.get("publisher_contract_status", "")) != "terminated":
		checks_passed = _mark_failed(91)
	if int(terminated_contract.get("publisher_advance_remaining", -1)) != 0:
		checks_passed = _mark_failed(92)
	if int(terminated_contract.get("publisher_advance_buyout_paid", 0)) != 600000:
		checks_passed = _mark_failed(93)
	var post_termination_sales := GameDevelopmentSimulation.advance_sales_day(terminated_contract, market_options)
	if int(post_termination_sales.get("publisher_share", -1)) != 0:
		checks_passed = _mark_failed(94)
	if not GameDevelopmentSimulation.terminate_publisher_contract(terminated_contract, 61).is_empty():
		checks_passed = _mark_failed(95)

	var update_project: Dictionary = game_project.duplicate(true)
	update_project["stage"] = "launched"
	update_project["sales_days_remaining"] = 10
	update_project["sales_days_elapsed"] = 0
	update_project["sales_target_units"] = 1000
	update_project["sales_units_sold"] = 0
	update_project["sales_gross_revenue"] = 0
	update_project["sales_net_revenue"] = 0
	update_project["sales_platform_fee_paid"] = 0
	update_project["sales_publisher_share_accrued"] = 0
	update_project["sales_publisher_share_recouped"] = 0
	update_project["sales_publisher_cash_paid"] = 0
	update_project["review_score"] = 5.0
	update_project["quality_score"] = 55.0
	update_project["publisher_contract_status"] = "none"
	update_project["publisher_contract_days_remaining"] = 0
	var invalid_update_project: Dictionary = game_project.duplicate(true)
	invalid_update_project["stage"] = "ready_to_launch"
	if not GameDevelopmentSimulation.start_post_launch_update(invalid_update_project, "stability_patch", market_options, 70).is_empty():
		checks_passed = _mark_failed(96)
	var update_start := GameDevelopmentSimulation.start_post_launch_update(update_project, "stability_patch", market_options, 70)
	if update_start.is_empty() or int(update_start.get("total_cost", 0)) != 800000:
		checks_passed = _mark_failed(97)
	else:
		update_project = update_start.get("project", update_project)
		if not GameDevelopmentSimulation.start_post_launch_update(update_project, "hotfix", market_options, 70).is_empty():
			checks_passed = _mark_failed(98)
		var update_units := 0
		var update_reputation := 0.0
		for update_day in range(4):
			var update_result := GameDevelopmentSimulation.advance_game_project(update_project, employees, 71 + update_day, market_options)
			update_project = update_result.get("project", update_project)
			update_units += int(update_result.get("units_sold", 0))
			update_reputation += float(update_result.get("reputation_delta", 0.0))
		if update_units <= 0 or int(update_project.get("sales_units_sold", 0)) <= 0:
			checks_passed = _mark_failed(99)
		if not (update_project.get("post_launch_update_active", {}) as Dictionary).is_empty():
			checks_passed = _mark_failed(100)
		if float(update_project.get("quality_score", 0.0)) <= 55.0 or float(update_project.get("review_score", 0.0)) <= 5.0 or update_reputation <= 0.0:
			checks_passed = _mark_failed(101)
		var update_history: Array = update_project.get("post_launch_update_history", [])
		if update_history.size() != 1 or int(update_history[0].get("sales_units_during_update", 0)) <= 0 or int(update_history[0].get("gross_sales_during_update", 0)) <= 0:
			checks_passed = _mark_failed(102)
		if int(update_project.get("post_launch_update_total_costs", 0)) != 800000:
			checks_passed = _mark_failed(103)
	var completed_sales_project: Dictionary = update_project.duplicate(true)
	completed_sales_project["stage"] = "sales_ended"
	var ended_start := GameDevelopmentSimulation.start_post_launch_update(completed_sales_project, "hotfix", market_options, 80)
	if ended_start.is_empty():
		checks_passed = _mark_failed(104)
	else:
		completed_sales_project = ended_start.get("project", completed_sales_project)
		var units_before := int(completed_sales_project.get("sales_units_sold", 0))
		var ended_day := GameDevelopmentSimulation.advance_game_project(completed_sales_project, employees, 81, market_options)
		completed_sales_project = ended_day.get("project", completed_sales_project)
		if int(completed_sales_project.get("sales_units_sold", -1)) != units_before or int(completed_sales_project.get("post_launch_update_active", {}).get("days_remaining", 0)) != 1:
			checks_passed = _mark_failed(105)


	var franchise_parent: Dictionary = update_project.duplicate(true)
	franchise_parent["stage"] = "sales_ended"
	franchise_parent["sales_units_sold"] = 2400
	franchise_parent["sales_net_revenue"] = 12000000
	franchise_parent["platform_fee_rate"] = 0.12
	franchise_parent["publisher_contract_status"] = "expired"
	franchise_parent["publisher_revenue_share"] = 0.12
	franchise_parent["publisher_visibility_multiplier"] = 1.7
	franchise_parent["publisher_revenue_share"] = 0.12
	var invalid_dlc := GameFranchiseSimulation.create_dlc(invalid_update_project, "expansion_pack", market_options, 90)
	if not invalid_dlc.is_empty():
		checks_passed = _mark_failed(106)
	var dlc_start := GameFranchiseSimulation.create_dlc(franchise_parent, "expansion_pack", market_options, 90)
	if dlc_start.is_empty() or int(dlc_start.get("cost", 0)) != 650000:
		checks_passed = _mark_failed(107)
	else:
		franchise_parent = dlc_start.get("project", franchise_parent)
		if not GameFranchiseSimulation.create_dlc(franchise_parent, "premium_expansion", market_options, 91).is_empty():
			checks_passed = _mark_failed(108)
		for dlc_day in range(5):
			var dlc_result := GameFranchiseSimulation.advance_products(franchise_parent, 91 + dlc_day)
			franchise_parent = dlc_result.get("project", franchise_parent)
		var dlc_products: Array = franchise_parent.get("franchise_products", [])
		if dlc_products.size() != 1 or str(dlc_products[0].get("stage", "")) != "released":
			checks_passed = _mark_failed(109)
		var dlc_revenue := 0
		for dlc_sales_day in range(14):
			var dlc_sales := GameFranchiseSimulation.advance_products(franchise_parent, 96 + dlc_sales_day)
			franchise_parent = dlc_sales.get("project", franchise_parent)
			dlc_revenue += int(dlc_sales.get("revenue", 0))
		dlc_products = franchise_parent.get("franchise_products", [])
		if str(dlc_products[0].get("stage", "")) != "sales_ended" or int(dlc_products[0].get("sales_units_sold", 0)) <= 0:
			checks_passed = _mark_failed(110)
		if dlc_revenue <= 0 or int(dlc_products[0].get("net_revenue", 0)) != dlc_revenue:
			checks_passed = _mark_failed(111)
		var franchise_summary := GameFranchiseSimulation.get_franchise_summary(franchise_parent)
		if int(franchise_summary.get("dlc_count", 0)) != 1 or int(franchise_summary.get("total_revenue", 0)) <= int(franchise_parent.get("sales_net_revenue", 0)):
			checks_passed = _mark_failed(112)


	var publisher_dlc_parent: Dictionary = franchise_parent.duplicate(true)
	publisher_dlc_parent["project_id"] = "publisher_dlc_parent"
	publisher_dlc_parent["franchise_products"] = []
	publisher_dlc_parent["publisher_contract_status"] = "active"
	publisher_dlc_parent["publisher_advance_remaining"] = 50000
	publisher_dlc_parent["publisher_revenue_share"] = 0.12
	var publisher_dlc_start := GameFranchiseSimulation.create_dlc(publisher_dlc_parent, "expansion_pack", market_options, 115)
	if publisher_dlc_start.is_empty():
		checks_passed = _mark_failed(113)
	else:
		publisher_dlc_parent = publisher_dlc_start.get("project", publisher_dlc_parent)
		for publisher_dlc_day in range(5):
			publisher_dlc_parent = GameFranchiseSimulation.advance_products(publisher_dlc_parent, 116 + publisher_dlc_day).get("project", publisher_dlc_parent)
		for publisher_dlc_sales_day in range(14):
			publisher_dlc_parent = GameFranchiseSimulation.advance_products(publisher_dlc_parent, 121 + publisher_dlc_sales_day).get("project", publisher_dlc_parent)
		if int(publisher_dlc_parent.get("publisher_advance_remaining", 50000)) >= 50000:
			checks_passed = _mark_failed(114)
		if int(publisher_dlc_parent.get("sales_publisher_share_accrued", 0)) != (
			int(publisher_dlc_parent.get("sales_publisher_share_recouped", 0)) +
			int(publisher_dlc_parent.get("sales_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed(115)

	# Seed non-default parent commercial state to prove a sequel starts with clean ledgers.
	franchise_parent["launched_day"] = 99
	franchise_parent["publisher_id"] = "indie_publisher"
	franchise_parent["publisher_name"] = "Indie Publisher"
	franchise_parent["publisher_contract_terms_id"] = "standard"
	franchise_parent["publisher_contract_terms_name"] = "Standard Offer"
	franchise_parent["publisher_contract_status"] = "expired"
	franchise_parent["publisher_contract_term_days"] = 180
	franchise_parent["publisher_contract_total_days_elapsed"] = 210
	franchise_parent["publisher_contract_renewal_count"] = 2
	franchise_parent["publisher_contract_expired_day"] = 111
	franchise_parent["publisher_contract_last_renewed_day"] = 90
	franchise_parent["publisher_contract_terminated_day"] = 112
	franchise_parent["publisher_advance_recoupable"] = true
	franchise_parent["publisher_advance_received"] = 1500000
	franchise_parent["publisher_advance_remaining"] = 250000
	franchise_parent["publisher_advance_buyout_paid"] = 100000
	franchise_parent["sales_publisher_share_paid"] = 600000
	franchise_parent["launch_price"] = 69000
	franchise_parent["distribution_id"] = "indie_pc_store"
	franchise_parent["distribution_name"] = "Indie PC Store"
	franchise_parent["distribution_listing_fee"] = 250000
	franchise_parent["platform_fee_rate"] = 0.12
	franchise_parent["marketing_campaign_id"] = "community_push"
	franchise_parent["marketing_campaign_name"] = "Community Push"
	franchise_parent["marketing_campaign_cost"] = 450000
	franchise_parent["marketing_campaign_demand_multiplier"] = 1.2
	franchise_parent["marketing_organic_target_units"] = 500
	franchise_parent["marketing_incremental_units_forecast"] = 200
	franchise_parent["marketing_incremental_units_attributed"] = 42
	franchise_parent["marketing_incremental_gross_revenue_attributed"] = 123456
	franchise_parent["estimated_review_count"] = 120
	franchise_parent["post_launch_update_active"] = {"id": "legacy_update"}
	franchise_parent["post_launch_update_history"] = [{"id": "old_update"}]
	franchise_parent["post_launch_update_total_costs"] = 999000
	franchise_parent["post_launch_update_count"] = 3
	franchise_parent["last_daily_gross_revenue"] = 69000
	franchise_parent["last_daily_campaign_incremental_units"] = 2
	franchise_parent["last_daily_campaign_incremental_revenue"] = 138000
	var sequel := GameFranchiseSimulation.create_sequel(franchise_parent, "company_project_999", "Test Game II", 120)
	if sequel.is_empty():
		checks_passed = _mark_failed(116)
	else:
		if str(sequel.get("stage", "")) != "development" or str(sequel.get("status", "")) != "in_progress":
			checks_passed = _mark_failed(117)
		if str(sequel.get("game_franchise_parent_id", "")) != str(franchise_parent.get("project_id", "")):
			checks_passed = _mark_failed(118)
		if str(sequel.get("game_franchise_type", "")) != "sequel" or int(sequel.get("game_franchise_sequel_number", 0)) != 1:
			checks_passed = _mark_failed(119)
		if int(sequel.get("sales_units_sold", -1)) != 0 or int(sequel.get("sales_net_revenue", -1)) != 0:
			checks_passed = _mark_failed(120)
		if int(sequel.get("total_operating_costs", -1)) != 0 or int(sequel.get("completion_revenue", -1)) != 0:
			checks_passed = _mark_failed(121)
		if str(sequel.get("publisher_id", "missing")) != "" or str(sequel.get("publisher_name", "missing")) != "":
			checks_passed = _mark_failed(126)
		if str(sequel.get("publisher_contract_terms_id", "missing")) != "" or str(sequel.get("publisher_contract_terms_name", "missing")) != "":
			checks_passed = _mark_failed(127)
		if int(sequel.get("publisher_contract_term_days", -1)) != 0 or int(sequel.get("publisher_contract_total_days_elapsed", -1)) != 0 or int(sequel.get("publisher_contract_renewal_count", -1)) != 0:
			checks_passed = _mark_failed(128)
		if int(sequel.get("publisher_contract_expired_day", -1)) != 0 or int(sequel.get("publisher_contract_last_renewed_day", -1)) != 0 or int(sequel.get("publisher_contract_terminated_day", -1)) != 0:
			checks_passed = _mark_failed(129)
		if bool(sequel.get("publisher_advance_recoupable", true)) or int(sequel.get("publisher_advance_received", -1)) != 0 or int(sequel.get("publisher_advance_buyout_paid", -1)) != 0:
			checks_passed = _mark_failed(130)
		if int(sequel.get("sales_publisher_share_paid", -1)) != 0:
			checks_passed = _mark_failed(131)
		if int(sequel.get("launch_price", -1)) != 0 or str(sequel.get("distribution_id", "missing")) != "" or int(sequel.get("distribution_listing_fee", -1)) != 0 or float(sequel.get("platform_fee_rate", -1.0)) != 0.0:
			checks_passed = _mark_failed(132)
		if str(sequel.get("marketing_campaign_id", "missing")) != "" or int(sequel.get("marketing_campaign_cost", -1)) != 0 or float(sequel.get("marketing_campaign_demand_multiplier", -1.0)) != 1.0 or int(sequel.get("marketing_organic_target_units", -1)) != 0 or int(sequel.get("marketing_incremental_units_forecast", -1)) != 0:
			checks_passed = _mark_failed(133)
		if int(sequel.get("estimated_review_count", -1)) != 0:
			checks_passed = _mark_failed(134)
		if int(sequel.get("last_daily_gross_revenue", -1)) != 0 or int(sequel.get("last_daily_campaign_incremental_units", -1)) != 0 or int(sequel.get("last_daily_campaign_incremental_revenue", -1)) != 0:
			checks_passed = _mark_failed(135)
		if int(sequel.get("launched_day", -1)) != 0:
			checks_passed = _mark_failed(144)
		if sequel.get("game_concept", {}) != franchise_parent.get("game_concept", {}):
			checks_passed = _mark_failed(145)
		if str(sequel.get("publisher_contract_status", "missing")) != "none" or float(sequel.get("publisher_revenue_share", -1.0)) != 0.0 or float(sequel.get("publisher_visibility_multiplier", -1.0)) != 1.0:
			checks_passed = _mark_failed(136)
		if int(sequel.get("publisher_advance_remaining", -1)) != 0 or int(sequel.get("publisher_advance_received", -1)) != 0 or int(sequel.get("publisher_advance_buyout_paid", -1)) != 0:
			checks_passed = _mark_failed(143)
		if int(sequel.get("publisher_contract_days_remaining", -1)) != 0 or int(sequel.get("publisher_contract_days_elapsed", -1)) != 0 or int(sequel.get("publisher_advance_remaining", -1)) != 0:
			checks_passed = _mark_failed(137)
		if not sequel.get("publisher_contract_history", []).is_empty():
			checks_passed = _mark_failed(138)
		if str(sequel.get("distribution_name", "missing")) != "" or str(sequel.get("marketing_campaign_name", "missing")) != "":
			checks_passed = _mark_failed(139)
		if int(sequel.get("marketing_incremental_units_attributed", -1)) != 0 or int(sequel.get("marketing_incremental_gross_revenue_attributed", -1)) != 0 or not sequel.get("marketing_campaign_daily_history", []).is_empty():
			checks_passed = _mark_failed(140)
		if not sequel.get("post_launch_update_active", {}).is_empty() or not sequel.get("post_launch_update_history", []).is_empty() or int(sequel.get("post_launch_update_total_costs", -1)) != 0 or int(sequel.get("post_launch_update_count", -1)) != 0:
			checks_passed = _mark_failed(141)
		if not sequel.get("franchise_products", []).is_empty() or int(sequel.get("franchise_dlc_count", -1)) != 0 or int(sequel.get("franchise_development_costs", -1)) != 0:
			checks_passed = _mark_failed(142)
		sequel["stage"] = "sales_ended"
		var next_sequel := GameFranchiseSimulation.create_sequel(sequel, "company_project_1000", "Test Game III", 122)
		if next_sequel.is_empty() or int(next_sequel.get("game_franchise_sequel_number", 0)) != 2:
			checks_passed = _mark_failed(122)
		if str(next_sequel.get("game_franchise_root_id", "")) != str(franchise_parent.get("project_id", "")):
			checks_passed = _mark_failed(123)
	if not GameFranchiseSimulation.create_sequel(invalid_update_project, "bad_sequel", "Invalid Sequel", 121).is_empty():
		checks_passed = _mark_failed(124)

	if daily_cost_total <= 0:
		checks_passed = _mark_failed(125)

	if not checks_passed:
		push_error("Game Development gameplay smoke tests failed.")
		quit(1)
		return
	print("Game Development tests passed: concept, QA, live reviews, publisher lifecycle, pricing, marketing, post-launch updates, DLC lifecycle, franchise revenue, and sequel creation.")
	quit(0)


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _mark_failed(assertion_id: int) -> bool:
	push_error("Game Development assertion failed at assertion #%d. Find this ID in tests/game_development_smoke_test.gd." % assertion_id)
	return false
