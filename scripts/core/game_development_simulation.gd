extends RefCounted
class_name GameDevelopmentSimulation


static func get_design_options(path: String = "res://data/game_development/game_design_options.json") -> Dictionary:
	return _load_dictionary(path)


static func get_market_options(path: String = "res://data/game_development/market_options.json") -> Dictionary:
	return _load_dictionary(path)


static func _load_dictionary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func apply_game_concept(project: Dictionary, concept: Dictionary, options: Dictionary) -> Dictionary:
	var updated := project.duplicate(true)
	if str(updated.get("industry_id", "")) != "game_dev":
		return {}
	var selected: Dictionary = {}
	for key in ["genres", "themes", "platforms", "audiences", "scopes"]:
		var option_id := str(concept.get(key.trim_suffix("s"), ""))
		var option := _find_option(options.get(key, []), option_id)
		if option.is_empty():
			return {}
		selected[key] = option

	var scope: Dictionary = selected["scopes"]
	updated["duration_days"] = maxi(1, int(ceil(float(updated.get("duration_days", 1)) * float(scope.get("duration_multiplier", 1.0)))))
	updated["setup_cost"] = int(round(float(updated.get("setup_cost", 0)) * float(scope.get("setup_cost_multiplier", 1.0))))
	updated["daily_operating_cost"] = int(round(float(updated.get("daily_operating_cost", 0)) * float(scope.get("daily_cost_multiplier", 1.0))))
	updated["base_quality"] = clampf(
		float(updated.get("base_quality", 50.0)) +
		float(selected["genres"].get("quality_bonus", 0)) +
		float(selected["themes"].get("quality_bonus", 0)) +
		float(scope.get("quality_bonus", 0)),
		30.0, 90.0
	)
	updated["quality_score"] = updated["base_quality"]
	updated["base_completion_revenue"] = int(round(
		float(updated.get("base_completion_revenue", 0)) *
		float(selected["genres"].get("market_weight", 1.0)) *
		float(selected["themes"].get("market_weight", 1.0)) *
		float(selected["platforms"].get("market_weight", 1.0)) *
		float(selected["audiences"].get("market_weight", 1.0)) *
		float(scope.get("sales_multiplier", 1.0))
	))
	updated["game_concept"] = {
		"genre_id": str(selected["genres"].get("id", "")),
		"genre": str(selected["genres"].get("name", "")),
		"theme_id": str(selected["themes"].get("id", "")),
		"theme": str(selected["themes"].get("name", "")),
		"platform_id": str(selected["platforms"].get("id", "")),
		"platform": str(selected["platforms"].get("name", "")),
		"audience_id": str(selected["audiences"].get("id", "")),
		"audience": str(selected["audiences"].get("name", "")),
		"scope_id": str(scope.get("id", "")),
		"scope": str(scope.get("name", ""))
	}
	updated["stage"] = "development"
	updated["qa_days_remaining"] = 0
	updated["bug_count"] = 0
	updated["qa_completed"] = false
	updated["launch_revenue"] = 0
	return updated


static func advance_game_project(project: Dictionary, employees: Array, day_number: int) -> Dictionary:
	if str(project.get("stage", "")) == "launched":
		return advance_sales_day(project)
	var updated := project.duplicate(true)
	if str(updated.get("status", "")) != "in_progress":
		return {"project": updated, "daily_cost": 0, "revenue": 0}
	var stage := str(updated.get("stage", "development"))
	var assigned_ids: Array = updated.get("assigned_employee_ids", [])
	var assigned_count := 0
	var productivity_total := 0.0
	var experience_total := 0.0
	var has_qa := false
	for employee in employees:
		if not assigned_ids.has(str(employee.get("id", ""))):
			continue
		assigned_count += 1
		productivity_total += maxf(0.5, float(employee.get("productivity", 1.0)))
		experience_total += maxf(0.0, float(employee.get("experience_years", 0)))
		if str(employee.get("role_id", "")) == "qa_tester":
			has_qa = true

	var speed_multiplier := 0.85
	var quality := float(updated.get("base_quality", 50.0))
	if assigned_count > 0:
		var avg_productivity := productivity_total / float(assigned_count)
		var avg_experience := experience_total / float(assigned_count)
		speed_multiplier = clampf(0.95 + (avg_productivity - 1.0) * 0.45 + minf(avg_experience, 5.0) * 0.025, 0.85, 1.35)
		quality += (avg_productivity - 1.0) * 18.0 + minf(avg_experience, 8.0) * 1.8
	updated["quality_score"] = clampf(quality, 30.0, 98.0)

	var daily_cost := maxi(0, int(updated.get("daily_operating_cost", 0)))
	updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + daily_cost
	updated["elapsed_days"] = int(updated.get("elapsed_days", 0)) + 1
	var revenue := 0

	if stage == "development":
		updated["progress"] = minf(100.0, float(updated.get("progress", 0.0)) + float(updated.get("base_daily_progress", 10.0)) * speed_multiplier)
		if float(updated.get("progress", 0.0)) >= 100.0:
			updated["stage"] = "qa"
			var starting_bugs := maxi(2, 8 - int(round(float(updated.get("quality_score", 50.0)) / 15.0)))
			updated["bug_count"] = maxi(1, starting_bugs)
			updated["qa_days_remaining"] = 3 if not has_qa else 2
	elif stage == "qa":
		var bugs_fixed := 1
		if has_qa:
			bugs_fixed = 3
			updated["quality_score"] = minf(100.0, float(updated.get("quality_score", 50.0)) + 2.5)
		updated["bug_count"] = maxi(0, int(updated.get("bug_count", 0)) - bugs_fixed)
		updated["qa_days_remaining"] = maxi(0, int(updated.get("qa_days_remaining", 0)) - 1)
		if int(updated.get("qa_days_remaining", 0)) <= 0 and int(updated.get("bug_count", 0)) <= 0:
			updated["stage"] = "ready_to_launch"
			updated["qa_completed"] = true
	else:
		return {"project": updated, "daily_cost": 0, "revenue": 0}

	return {"project": updated, "daily_cost": daily_cost, "revenue": revenue}


static func get_launch_forecast(
	project: Dictionary,
	company_reputation: float,
	launch_config: Dictionary,
	market_options: Dictionary
) -> Dictionary:
	return _build_launch_metrics(project, company_reputation, launch_config, market_options)


static func _build_launch_metrics(
	project: Dictionary,
	company_reputation: float,
	launch_config: Dictionary,
	market_options: Dictionary
) -> Dictionary:
	if str(project.get("industry_id", "")) != "game_dev":
		return {}
	if str(project.get("stage", "")) != "ready_to_launch" or not bool(project.get("qa_completed", false)):
		return {}

	var pricing: Dictionary = market_options.get("pricing", {})
	var sales: Dictionary = market_options.get("sales", {})
	if pricing.is_empty() or sales.is_empty():
		return {}
	var price := int(launch_config.get("price", pricing.get("default_price", 0)))
	var minimum_price := int(pricing.get("minimum_price", 1))
	var maximum_price := int(pricing.get("maximum_price", 1000000))
	if price < minimum_price or price > maximum_price:
		return {}

	var campaign_id := str(launch_config.get("campaign_id", "organic"))
	var publisher_id := str(launch_config.get("publisher_id", "self_publish"))
	var campaign := _find_option(market_options.get("marketing_campaigns", []), campaign_id)
	var publisher := _find_option(market_options.get("publishers", []), publisher_id)
	if campaign.is_empty() or publisher.is_empty():
		return {}

	var quality := clampf(float(project.get("quality_score", 50.0)), 0.0, 100.0)
	var review_score := clampf(1.60 + quality * 0.075 + clampf(company_reputation, 0.0, 100.0) * 0.015, 1.0, 10.0)
	var review_multiplier := clampf(0.45 + review_score * 0.08, 0.55, 1.30)
	var reference_price := maxi(1, int(pricing.get("reference_price", 69000)))
	var elasticity := maxf(0.0, float(pricing.get("price_elasticity", 0.72)))
	var price_multiplier := clampf(pow(float(reference_price) / float(price), elasticity), 0.45, 1.80)
	var demand_multiplier := (
		review_multiplier *
		price_multiplier *
		float(campaign.get("demand_multiplier", 1.0)) *
		float(publisher.get("visibility_multiplier", 1.0))
	)
	var base_units := float(project.get("base_completion_revenue", 0)) / float(reference_price)
	var maximum_units := maxi(1, int(sales.get("maximum_target_units", 12000)))
	var minimum_units := maxi(1, int(sales.get("minimum_target_units", 12)))
	var target_units := clampi(int(round(base_units * demand_multiplier)), minimum_units, maximum_units)
	var gross_forecast := target_units * price
	var publisher_share := clampf(float(publisher.get("revenue_share", 0.0)), 0.0, 0.80)
	var net_forecast := int(round(float(gross_forecast) * (1.0 - publisher_share)))
	var campaign_cost := maxi(0, int(campaign.get("cost", 0)))
	var estimated_review_count := maxi(3, int(round(float(target_units) * 0.08 * float(campaign.get("review_count_multiplier", 1.0)))))

	return {
		"price": price,
		"campaign_id": campaign_id,
		"campaign_name": str(campaign.get("name", "")),
		"campaign_cost": campaign_cost,
		"publisher_id": publisher_id,
		"publisher_name": str(publisher.get("name", "")),
		"publisher_share": publisher_share,
		"publisher_visibility_multiplier": float(publisher.get("visibility_multiplier", 1.0)),
		"review_score": snappedf(review_score, 0.1),
		"review_count": estimated_review_count,
		"target_units": target_units,
		"estimated_gross_revenue": gross_forecast,
		"estimated_publisher_share": gross_forecast - net_forecast,
		"estimated_net_revenue": net_forecast,
		"sales_duration_days": maxi(1, int(sales.get("duration_days", 30))),
		"daily_decay_rate": clampf(float(sales.get("daily_decay_rate", 0.90)), 0.01, 0.999)
	}


static func launch_game_project(
	project: Dictionary,
	company_reputation: float,
	day_number: int,
	launch_config: Dictionary,
	market_options: Dictionary
) -> Dictionary:
	var updated := project.duplicate(true)
	var forecast := _build_launch_metrics(updated, company_reputation, launch_config, market_options)
	if forecast.is_empty():
		return {}
	updated["status"] = "completed"
	updated["stage"] = "launched"
	updated["completed_day"] = day_number
	updated["launched_day"] = day_number
	updated["launch_price"] = int(forecast["price"])
	updated["marketing_campaign_id"] = str(forecast["campaign_id"])
	updated["marketing_campaign_name"] = str(forecast["campaign_name"])
	updated["marketing_campaign_cost"] = int(forecast["campaign_cost"])
	updated["publisher_id"] = str(forecast["publisher_id"])
	updated["publisher_name"] = str(forecast["publisher_name"])
	updated["publisher_revenue_share"] = float(forecast["publisher_share"])
	updated["review_score"] = float(forecast["review_score"])
	updated["review_count"] = int(forecast["review_count"])
	updated["sales_target_units"] = int(forecast["target_units"])
	updated["sales_units_sold"] = 0
	updated["sales_days_elapsed"] = 0
	updated["sales_days_remaining"] = int(forecast["sales_duration_days"])
	updated["sales_gross_revenue"] = 0
	updated["sales_publisher_share_paid"] = 0
	updated["sales_net_revenue"] = 0
	updated["last_daily_units_sold"] = 0
	updated["last_daily_gross_revenue"] = 0
	updated["last_daily_net_revenue"] = 0
	updated["launch_revenue"] = 0
	updated["completion_revenue"] = 0
	updated["sales_daily_decay_rate"] = float(forecast["daily_decay_rate"])
	return {"project": updated, "revenue": 0, "marketing_cost": int(forecast["campaign_cost"]), "forecast": forecast}


static func advance_sales_day(project: Dictionary) -> Dictionary:
	var updated := project.duplicate(true)
	if str(updated.get("stage", "")) != "launched":
		return {"project": updated, "daily_cost": 0, "revenue": 0, "units_sold": 0}
	var duration := maxi(1, int(updated.get("sales_days_remaining", 0)) + int(updated.get("sales_days_elapsed", 0)))
	var elapsed := maxi(0, int(updated.get("sales_days_elapsed", 0)))
	var remaining_days := maxi(0, duration - elapsed)
	var remaining_units := maxi(0, int(updated.get("sales_target_units", 0)) - int(updated.get("sales_units_sold", 0)))
	if remaining_days <= 0 or remaining_units <= 0:
		updated["stage"] = "sales_ended"
		updated["sales_days_remaining"] = 0
		return {"project": updated, "daily_cost": 0, "revenue": 0, "units_sold": 0}

	var decay := clampf(float(updated.get("sales_daily_decay_rate", 0.90)), 0.01, 0.999)
	var remaining_weight := 0.0
	for day_index in range(elapsed, duration):
		remaining_weight += pow(decay, float(day_index))
	var current_weight := pow(decay, float(elapsed))
	var units_sold := remaining_units
	if remaining_days > 1 and remaining_weight > 0.0:
		units_sold = mini(remaining_units, maxi(0, int(floor(float(remaining_units) * current_weight / remaining_weight))))
	var price := maxi(0, int(updated.get("launch_price", 0)))
	var gross_revenue := units_sold * price
	var share_rate := clampf(float(updated.get("publisher_revenue_share", 0.0)), 0.0, 0.80)
	var publisher_share := int(round(float(gross_revenue) * share_rate))
	var net_revenue := gross_revenue - publisher_share

	updated["sales_units_sold"] = int(updated.get("sales_units_sold", 0)) + units_sold
	updated["sales_days_elapsed"] = elapsed + 1
	updated["sales_days_remaining"] = maxi(0, duration - elapsed - 1)
	updated["sales_gross_revenue"] = int(updated.get("sales_gross_revenue", 0)) + gross_revenue
	updated["sales_publisher_share_paid"] = int(updated.get("sales_publisher_share_paid", 0)) + publisher_share
	updated["sales_net_revenue"] = int(updated.get("sales_net_revenue", 0)) + net_revenue
	updated["launch_revenue"] = int(updated.get("sales_net_revenue", 0))
	updated["completion_revenue"] = int(updated.get("sales_net_revenue", 0))
	updated["last_daily_units_sold"] = units_sold
	updated["last_daily_gross_revenue"] = gross_revenue
	updated["last_daily_net_revenue"] = net_revenue
	if int(updated["sales_days_remaining"]) <= 0:
		updated["stage"] = "sales_ended"
		updated["sales_days_remaining"] = 0
	return {
		"project": updated,
		"daily_cost": 0,
		"revenue": net_revenue,
		"gross_revenue": gross_revenue,
		"publisher_share": publisher_share,
		"units_sold": units_sold
	}


static func _find_option(options: Variant, option_id: String) -> Dictionary:
	if not options is Array:
		return {}
	for option in options:
		if str(option.get("id", "")) == option_id:
			return option.duplicate(true)
	return {}
