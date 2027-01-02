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
		checks_passed = _mark_failed()

	var invalid_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "not_a_genre",
		"theme": "fantasy",
		"platform": "pc",
		"audience": "core",
		"scope": "standard"
	}, options)
	if not invalid_project.is_empty():
		checks_passed = _mark_failed()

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
		checks_passed = _mark_failed()
	if int(game_project.get("bug_count", -1)) != 0:
		checks_passed = _mark_failed()
	if int(game_project.get("qa_days_remaining", -1)) != 0:
		checks_passed = _mark_failed()

	var launch_config := {
		"price": 69000,
		"campaign_id": "community_push",
		"distribution_id": "indie_pc_store",
		"publisher_id": "indie_publisher"
	}
	var forecast := GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, launch_config, market_options)
	if forecast.is_empty():
		checks_passed = _mark_failed()
	else:
		if float(forecast.get("review_score", 0.0)) < 1.0 or float(forecast.get("review_score", 0.0)) > 10.0:
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_review_count", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(forecast.get("target_units", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_net_revenue", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_publisher_share", 0)) != (
			int(forecast.get("estimated_advance_recouped", 0)) +
			int(forecast.get("estimated_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_net_revenue", 0)) != (
			int(forecast.get("estimated_gross_revenue", 0)) -
			int(forecast.get("estimated_platform_fee", 0)) -
			int(forecast.get("estimated_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_publisher_advance_remaining", -1)) != (
			int(forecast.get("publisher_advance", 0)) -
			int(forecast.get("estimated_advance_recouped", 0))
		):
			checks_passed = _mark_failed()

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
		checks_passed = _mark_failed()
	else:
		if int(cheaper_forecast.get("target_units", 0)) <= int(forecast.get("target_units", 0)):
			checks_passed = _mark_failed()
		if int(major_campaign_forecast.get("target_units", 0)) <= int(forecast.get("target_units", 0)):
			checks_passed = _mark_failed()
		if int(self_publish_forecast.get("estimated_publisher_share", 0)) != 0:
			checks_passed = _mark_failed()
		if int(forecast.get("publisher_advance", 0)) != 1500000:
			checks_passed = _mark_failed()
		if int(forecast.get("publisher_contract_term_days", 0)) != 180:
			checks_passed = _mark_failed()
		if int(major_publisher_forecast.get("publisher_advance", 0)) != 5000000:
			checks_passed = _mark_failed()
		if int(major_publisher_forecast.get("publisher_contract_term_days", 0)) != 365:
			checks_passed = _mark_failed()
		if float(lower_royalty_forecast.get("publisher_share", 1.0)) >= float(forecast.get("publisher_share", 0.0)):
			checks_passed = _mark_failed()
		if int(lower_royalty_forecast.get("publisher_advance", -1)) >= int(forecast.get("publisher_advance", 0)):
			checks_passed = _mark_failed()
		if float(marketing_support_forecast.get("publisher_share", 0.0)) <= float(forecast.get("publisher_share", 1.0)):
			checks_passed = _mark_failed()
		if int(marketing_support_forecast.get("publisher_advance", 0)) <= int(forecast.get("publisher_advance", 0)):
			checks_passed = _mark_failed()
		if float(marketing_support_forecast.get("publisher_visibility_multiplier", 0.0)) <= float(forecast.get("publisher_visibility_multiplier", 1.0)):
			checks_passed = _mark_failed()
		if int(marketing_support_forecast.get("publisher_contract_term_days", 0)) <= int(forecast.get("publisher_contract_term_days", 0)):
			checks_passed = _mark_failed()
		if str(lower_royalty_forecast.get("contract_terms_id", "")) != "lower_royalty":
			checks_passed = _mark_failed()
		if int(forecast.get("campaign_cost", 0)) <= 0:
			checks_passed = _mark_failed()
		if str(forecast.get("distribution_id", "")) != "indie_pc_store":
			checks_passed = _mark_failed()
		if int(forecast.get("listing_fee", 0)) != 250000:
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_platform_fee", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(forecast.get("total_launch_cost", 0)) != int(forecast.get("campaign_cost", 0)) + 250000:
			checks_passed = _mark_failed()
		if int(forecast.get("organic_target_units", 0)) != int(organic_forecast.get("target_units", -1)):
			checks_passed = _mark_failed()
		if int(forecast.get("campaign_incremental_units", 0)) != (
			int(forecast.get("target_units", 0)) - int(forecast.get("organic_target_units", 0))
		):
			checks_passed = _mark_failed()
		if int(forecast.get("campaign_incremental_units", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(forecast.get("estimated_incremental_gross_revenue", 0)) != (
			int(forecast.get("campaign_incremental_units", 0)) * int(forecast.get("price", 0))
		):
			checks_passed = _mark_failed()

	if not GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 0, "campaign_id": "organic", "distribution_id": "indie_pc_store", "publisher_id": "self_publish"
	}, market_options).is_empty():
		checks_passed = _mark_failed()
	if not GameDevelopmentSimulation.get_launch_forecast(game_project, 12.0, {
		"price": 69000, "campaign_id": "organic", "distribution_id": "mobile_app_store", "publisher_id": "self_publish"
	}, market_options).is_empty():
		checks_passed = _mark_failed()

	var launch_result := GameDevelopmentSimulation.launch_game_project(game_project, 12.0, 25, launch_config, market_options)
	if launch_result.is_empty():
		checks_passed = _mark_failed()
	else:
		game_project = launch_result.get("project", {})
		if str(game_project.get("stage", "")) != "launched":
			checks_passed = _mark_failed()
		if int(game_project.get("launch_revenue", -1)) != 0:
			checks_passed = _mark_failed()
		if int(launch_result.get("marketing_cost", 0)) != int(forecast.get("campaign_cost", -1)):
			checks_passed = _mark_failed()
		if int(launch_result.get("distribution_listing_fee", 0)) != 250000:
			checks_passed = _mark_failed()
		if int(launch_result.get("total_launch_cost", 0)) != int(forecast.get("total_launch_cost", -1)):
			checks_passed = _mark_failed()
		if float(game_project.get("platform_fee_rate", 0.0)) != 0.12:
			checks_passed = _mark_failed()
		if int(launch_result.get("publisher_advance", 0)) != 1500000:
			checks_passed = _mark_failed()
		if str(game_project.get("publisher_contract_terms_id", "")) != "standard":
			checks_passed = _mark_failed()
		if str(game_project.get("publisher_contract_status", "")) != "active":
			checks_passed = _mark_failed()
		if int(game_project.get("publisher_contract_days_remaining", 0)) != 180:
			checks_passed = _mark_failed()
		if int(game_project.get("publisher_advance_remaining", 0)) != 1500000:
			checks_passed = _mark_failed()
		if int(game_project.get("review_count", -1)) != 0:
			checks_passed = _mark_failed()
		if int(game_project.get("estimated_review_count", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(game_project.get("marketing_incremental_units_forecast", -1)) != int(forecast.get("campaign_incremental_units", -2)):
			checks_passed = _mark_failed()
		var sales_total_units := 0
		var sales_total_revenue := 0
		for sales_day in range(30):
			var sales_result := GameDevelopmentSimulation.advance_sales_day(game_project, market_options)
			game_project = sales_result.get("project", game_project)
			sales_total_units += int(sales_result.get("units_sold", 0))
			sales_total_revenue += int(sales_result.get("revenue", 0))
		if str(game_project.get("stage", "")) != "sales_ended":
			checks_passed = _mark_failed()
		if sales_total_units != int(forecast.get("target_units", 0)):
			checks_passed = _mark_failed()
		if sales_total_revenue != int(game_project.get("sales_net_revenue", 0)):
			checks_passed = _mark_failed()
		if int(game_project.get("sales_gross_revenue", 0)) - int(game_project.get("sales_platform_fee_paid", 0)) - sales_total_revenue != int(game_project.get("sales_publisher_cash_paid", -1)):
			checks_passed = _mark_failed()
		if int(game_project.get("sales_platform_fee_paid", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(game_project.get("sales_publisher_share_accrued", 0)) != (
			int(game_project.get("sales_publisher_share_recouped", 0)) +
			int(game_project.get("sales_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed()
		if int(game_project.get("publisher_advance_received", 0)) != 1500000:
			checks_passed = _mark_failed()
		if int(game_project.get("publisher_advance_remaining", -1)) != (
			1500000 - int(game_project.get("sales_publisher_share_recouped", 0))
		):
			checks_passed = _mark_failed()
		if int(game_project.get("review_count", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(game_project.get("review_positive_count", 0)) + int(game_project.get("review_neutral_count", 0)) + int(game_project.get("review_negative_count", 0)) != int(game_project.get("review_count", -1)):
			checks_passed = _mark_failed()
		if game_project.get("review_samples", []).is_empty():
			checks_passed = _mark_failed()
		if float(game_project.get("review_score", 0.0)) <= 0.0 or float(game_project.get("review_score", 0.0)) > 10.0:
			checks_passed = _mark_failed()
		if int(game_project.get("sales_days_remaining", -1)) != 0:
			checks_passed = _mark_failed()
		if game_project.get("marketing_campaign_daily_history", []).size() != 30:
			checks_passed = _mark_failed()
		if int(game_project.get("marketing_incremental_units_attributed", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(game_project.get("marketing_incremental_gross_revenue_attributed", 0)) <= 0:
			checks_passed = _mark_failed()
		if float(game_project.get("marketing_campaign_roi", -99.0)) <= -1.0:
			checks_passed = _mark_failed()
		if float(game_project.get("marketing_cost_per_incremental_unit", 0.0)) <= 0.0:
			checks_passed = _mark_failed()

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
		checks_passed = _mark_failed()
	if int(high_project_after_reviews.get("review_positive_count", 0)) <= int(high_project_after_reviews.get("review_negative_count", 0)):
		checks_passed = _mark_failed()
	if int(low_project_after_reviews.get("review_negative_count", 0)) <= int(low_project_after_reviews.get("review_positive_count", 0)):
		checks_passed = _mark_failed()
	if float(high_project_after_reviews.get("review_score", 0.0)) <= float(low_project_after_reviews.get("review_score", 0.0)):
		checks_passed = _mark_failed()

	var small_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "casual", "theme": "cozy", "platform": "mobile", "audience": "family", "scope": "small"
	}, options)
	var ambitious_project := GameDevelopmentSimulation.apply_game_concept(base_project, {
		"genre": "strategy", "theme": "sci_fi", "platform": "pc", "audience": "core", "scope": "ambitious"
	}, options)
	if small_project.is_empty() or ambitious_project.is_empty():
		checks_passed = _mark_failed()
	else:
		if int(ambitious_project.get("setup_cost", 0)) <= int(small_project.get("setup_cost", 0)):
			checks_passed = _mark_failed()
		if int(ambitious_project.get("duration_days", 0)) <= int(small_project.get("duration_days", 0)):
			checks_passed = _mark_failed()
		if int(ambitious_project.get("base_completion_revenue", 0)) <= int(small_project.get("base_completion_revenue", 0)):
			checks_passed = _mark_failed()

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
		checks_passed = _mark_failed()
	if str(expired_contract.get("publisher_contract_status", "")) != "expired":
		checks_passed = _mark_failed()

	var renewal_result := GameDevelopmentSimulation.renew_publisher_contract(expired_contract, "lower_royalty", market_options, 58)
	var renewed_contract: Dictionary = renewal_result.get("project", {})
	if renewed_contract.is_empty():
		checks_passed = _mark_failed()
	else:
		if str(renewed_contract.get("publisher_contract_status", "")) != "active":
			checks_passed = _mark_failed()
		if int(renewed_contract.get("publisher_contract_days_remaining", 0)) != 180:
			checks_passed = _mark_failed()
		if float(renewed_contract.get("publisher_revenue_share", 1.0)) >= 0.12:
			checks_passed = _mark_failed()
		if int(renewed_contract.get("publisher_advance_received", -1)) != 1500000:
			checks_passed = _mark_failed()
		if int(renewed_contract.get("publisher_contract_renewal_count", 0)) != 1:
			checks_passed = _mark_failed()
	if not GameDevelopmentSimulation.renew_publisher_contract(contract_lifecycle_project, "standard", market_options, 59).is_empty():
		checks_passed = _mark_failed()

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
		checks_passed = _mark_failed()
	if str(terminated_contract.get("publisher_contract_status", "")) != "terminated":
		checks_passed = _mark_failed()
	if int(terminated_contract.get("publisher_advance_remaining", -1)) != 0:
		checks_passed = _mark_failed()
	if int(terminated_contract.get("publisher_advance_buyout_paid", 0)) != 600000:
		checks_passed = _mark_failed()
	var post_termination_sales := GameDevelopmentSimulation.advance_sales_day(terminated_contract, market_options)
	if int(post_termination_sales.get("publisher_share", -1)) != 0:
		checks_passed = _mark_failed()
	if not GameDevelopmentSimulation.terminate_publisher_contract(terminated_contract, 61).is_empty():
		checks_passed = _mark_failed()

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
		checks_passed = _mark_failed()
	var update_start := GameDevelopmentSimulation.start_post_launch_update(update_project, "stability_patch", market_options, 70)
	if update_start.is_empty() or int(update_start.get("total_cost", 0)) != 800000:
		checks_passed = _mark_failed()
	else:
		update_project = update_start.get("project", update_project)
		if not GameDevelopmentSimulation.start_post_launch_update(update_project, "hotfix", market_options, 70).is_empty():
			checks_passed = _mark_failed()
		var update_units := 0
		var update_reputation := 0.0
		for update_day in range(4):
			var update_result := GameDevelopmentSimulation.advance_game_project(update_project, employees, 71 + update_day, market_options)
			update_project = update_result.get("project", update_project)
			update_units += int(update_result.get("units_sold", 0))
			update_reputation += float(update_result.get("reputation_delta", 0.0))
		if update_units <= 0 or int(update_project.get("sales_units_sold", 0)) <= 0:
			checks_passed = _mark_failed()
		if not (update_project.get("post_launch_update_active", {}) as Dictionary).is_empty():
			checks_passed = _mark_failed()
		if float(update_project.get("quality_score", 0.0)) <= 55.0 or float(update_project.get("review_score", 0.0)) <= 5.0 or update_reputation <= 0.0:
			checks_passed = _mark_failed()
		var update_history: Array = update_project.get("post_launch_update_history", [])
		if update_history.size() != 1 or int(update_history[0].get("sales_units_during_update", 0)) <= 0 or int(update_history[0].get("gross_sales_during_update", 0)) <= 0:
			checks_passed = _mark_failed()
		if int(update_project.get("post_launch_update_total_costs", 0)) != 800000:
			checks_passed = _mark_failed()
	var completed_sales_project: Dictionary = update_project.duplicate(true)
	completed_sales_project["stage"] = "sales_ended"
	var ended_start := GameDevelopmentSimulation.start_post_launch_update(completed_sales_project, "hotfix", market_options, 80)
	if ended_start.is_empty():
		checks_passed = _mark_failed()
	else:
		completed_sales_project = ended_start.get("project", completed_sales_project)
		var units_before := int(completed_sales_project.get("sales_units_sold", 0))
		var ended_day := GameDevelopmentSimulation.advance_game_project(completed_sales_project, employees, 81, market_options)
		completed_sales_project = ended_day.get("project", completed_sales_project)
		if int(completed_sales_project.get("sales_units_sold", -1)) != units_before or int(completed_sales_project.get("post_launch_update_active", {}).get("days_remaining", 0)) != 1:
			checks_passed = _mark_failed()


	var franchise_parent: Dictionary = update_project.duplicate(true)
	franchise_parent["stage"] = "sales_ended"
	franchise_parent["sales_units_sold"] = 2400
	franchise_parent["sales_net_revenue"] = 12000000
	franchise_parent["platform_fee_rate"] = 0.12
	franchise_parent["publisher_contract_status"] = "expired"
	franchise_parent["publisher_revenue_share"] = 0.12
	var invalid_dlc := GameFranchiseSimulation.create_dlc(invalid_update_project, "expansion_pack", market_options, 90)
	if not invalid_dlc.is_empty():
		checks_passed = _mark_failed()
	var dlc_start := GameFranchiseSimulation.create_dlc(franchise_parent, "expansion_pack", market_options, 90)
	if dlc_start.is_empty() or int(dlc_start.get("cost", 0)) != 650000:
		checks_passed = _mark_failed()
	else:
		franchise_parent = dlc_start.get("project", franchise_parent)
		if not GameFranchiseSimulation.create_dlc(franchise_parent, "premium_expansion", market_options, 91).is_empty():
			checks_passed = _mark_failed()
		for dlc_day in range(5):
			var dlc_result := GameFranchiseSimulation.advance_products(franchise_parent, 91 + dlc_day)
			franchise_parent = dlc_result.get("project", franchise_parent)
		var dlc_products: Array = franchise_parent.get("franchise_products", [])
		if dlc_products.size() != 1 or str(dlc_products[0].get("stage", "")) != "released":
			checks_passed = _mark_failed()
		var dlc_revenue := 0
		for dlc_sales_day in range(14):
			var dlc_sales := GameFranchiseSimulation.advance_products(franchise_parent, 96 + dlc_sales_day)
			franchise_parent = dlc_sales.get("project", franchise_parent)
			dlc_revenue += int(dlc_sales.get("revenue", 0))
		dlc_products = franchise_parent.get("franchise_products", [])
		if str(dlc_products[0].get("stage", "")) != "sales_ended" or int(dlc_products[0].get("sales_units_sold", 0)) <= 0:
			checks_passed = _mark_failed()
		if dlc_revenue <= 0 or int(dlc_products[0].get("net_revenue", 0)) != dlc_revenue:
			checks_passed = _mark_failed()
		var franchise_summary := GameFranchiseSimulation.get_franchise_summary(franchise_parent)
		if int(franchise_summary.get("dlc_count", 0)) != 1 or int(franchise_summary.get("total_revenue", 0)) <= int(franchise_parent.get("sales_net_revenue", 0)):
			checks_passed = _mark_failed()


	var publisher_dlc_parent: Dictionary = franchise_parent.duplicate(true)
	publisher_dlc_parent["project_id"] = "publisher_dlc_parent"
	publisher_dlc_parent["franchise_products"] = []
	publisher_dlc_parent["publisher_contract_status"] = "active"
	publisher_dlc_parent["publisher_advance_remaining"] = 50000
	publisher_dlc_parent["publisher_revenue_share"] = 0.12
	var publisher_dlc_start := GameFranchiseSimulation.create_dlc(publisher_dlc_parent, "expansion_pack", market_options, 115)
	if publisher_dlc_start.is_empty():
		checks_passed = _mark_failed()
	else:
		publisher_dlc_parent = publisher_dlc_start.get("project", publisher_dlc_parent)
		for publisher_dlc_day in range(5):
			publisher_dlc_parent = GameFranchiseSimulation.advance_products(publisher_dlc_parent, 116 + publisher_dlc_day).get("project", publisher_dlc_parent)
		for publisher_dlc_sales_day in range(14):
			publisher_dlc_parent = GameFranchiseSimulation.advance_products(publisher_dlc_parent, 121 + publisher_dlc_sales_day).get("project", publisher_dlc_parent)
		if int(publisher_dlc_parent.get("publisher_advance_remaining", 50000)) >= 50000:
			checks_passed = _mark_failed()
		if int(publisher_dlc_parent.get("sales_publisher_share_accrued", 0)) != (
			int(publisher_dlc_parent.get("sales_publisher_share_recouped", 0)) +
			int(publisher_dlc_parent.get("sales_publisher_cash_paid", 0))
		):
			checks_passed = _mark_failed()

	var sequel := GameFranchiseSimulation.create_sequel(franchise_parent, "company_project_999", "Test Game II", 120)
	if sequel.is_empty():
		checks_passed = _mark_failed()
	else:
		if str(sequel.get("stage", "")) != "development" or str(sequel.get("status", "")) != "in_progress":
			checks_passed = _mark_failed()
		if str(sequel.get("game_franchise_parent_id", "")) != str(franchise_parent.get("project_id", "")):
			checks_passed = _mark_failed()
		if str(sequel.get("game_franchise_type", "")) != "sequel" or int(sequel.get("game_franchise_sequel_number", 0)) != 1:
			checks_passed = _mark_failed()
		if int(sequel.get("sales_units_sold", -1)) != 0 or int(sequel.get("sales_net_revenue", -1)) != 0:
			checks_passed = _mark_failed()
		if int(sequel.get("total_operating_costs", -1)) != 0 or int(sequel.get("completion_revenue", -1)) != 0:
			checks_passed = _mark_failed()
		sequel["stage"] = "sales_ended"
		var next_sequel := GameFranchiseSimulation.create_sequel(sequel, "company_project_1000", "Test Game III", 122)
		if next_sequel.is_empty() or int(next_sequel.get("game_franchise_sequel_number", 0)) != 2:
			checks_passed = _mark_failed()
		if str(next_sequel.get("game_franchise_root_id", "")) != str(franchise_parent.get("project_id", "")):
			checks_passed = _mark_failed()
	if not GameFranchiseSimulation.create_sequel(invalid_update_project, "bad_sequel", "Invalid Sequel", 121).is_empty():
		checks_passed = _mark_failed()

	if daily_cost_total <= 0:
		checks_passed = _mark_failed()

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


func _mark_failed() -> bool:
	var stack: Array = get_stack()
	if stack.size() > 1:
		var caller: Dictionary = stack[1]
		push_error("Game Development assertion failed at %s:%s" % [str(caller.get("source", "unknown")), str(caller.get("line", 0))])
	return false
