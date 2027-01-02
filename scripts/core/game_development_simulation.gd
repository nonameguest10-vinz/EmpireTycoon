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


static func get_post_launch_update_options(market_options: Dictionary) -> Array:
	var options: Variant = market_options.get("post_launch_updates", [])
	return options.duplicate(true) if options is Array else []


static func start_post_launch_update(project: Dictionary, update_id: String, market_options: Dictionary, day_number: int) -> Dictionary:
	if str(project.get("industry_id", "")) != "game_dev" or str(project.get("stage", "")) not in ["launched", "sales_ended"]:
		return {}
	var active_update: Dictionary = project.get("post_launch_update_active", {})
	if not active_update.is_empty():
		return {}
	var selected_update := _find_option(market_options.get("post_launch_updates", []), update_id)
	if selected_update.is_empty():
		return {}
	var duration := maxi(1, int(selected_update.get("duration_days", 1)))
	var total_cost := maxi(0, int(selected_update.get("upfront_cost", 0))) + maxi(0, int(selected_update.get("daily_cost", 0))) * duration
	var updated := project.duplicate(true)
	updated["post_launch_update_active"] = {
		"id": update_id, "name": str(selected_update.get("name", "Post-Launch Update")),
		"duration_days": duration, "days_remaining": duration, "days_elapsed": 0, "total_cost": total_cost,
		"quality_delta": float(selected_update.get("quality_delta", 0.0)),
		"review_score_delta": float(selected_update.get("review_score_delta", 0.0)),
		"reputation_delta": float(selected_update.get("reputation_delta", 0.0)),
		"started_day": day_number, "sales_units_at_start": int(project.get("sales_units_sold", 0)),
		"gross_sales_at_start": int(project.get("sales_gross_revenue", 0))
	}
	updated["post_launch_update_total_costs"] = int(updated.get("post_launch_update_total_costs", 0)) + total_cost
	return {"project": updated, "total_cost": total_cost, "update": selected_update.duplicate(true)}


static func advance_post_launch_update_day(project: Dictionary, day_number: int) -> Dictionary:
	var updated := project.duplicate(true)
	var active_update: Dictionary = updated.get("post_launch_update_active", {})
	if active_update.is_empty():
		return {"project": updated, "update_completed": false, "reputation_delta": 0.0}
	active_update["days_elapsed"] = int(active_update.get("days_elapsed", 0)) + 1
	active_update["days_remaining"] = maxi(0, int(active_update.get("days_remaining", 0)) - 1)
	updated["post_launch_update_active"] = active_update
	if int(active_update.get("days_remaining", 0)) > 0:
		return {"project": updated, "update_completed": false, "reputation_delta": 0.0}
	var quality_before := float(updated.get("quality_score", 0.0))
	var rating_before := float(updated.get("review_score", 0.0))
	var quality_after := clampf(quality_before + float(active_update.get("quality_delta", 0.0)), 0.0, 100.0)
	var rating_after := clampf(rating_before + float(active_update.get("review_score_delta", 0.0)), 1.0, 10.0)
	var reputation_delta := maxf(0.0, float(active_update.get("reputation_delta", 0.0)))
	updated["quality_score"] = quality_after
	updated["review_score"] = rating_after
	updated["post_launch_update_active"] = {}
	updated["post_launch_update_count"] = int(updated.get("post_launch_update_count", 0)) + 1
	var history: Array = updated.get("post_launch_update_history", []).duplicate(true)
	var record := {
		"id": str(active_update.get("id", "")), "name": str(active_update.get("name", "Update")),
		"started_day": int(active_update.get("started_day", day_number)), "completed_day": day_number,
		"duration_days": int(active_update.get("duration_days", 1)), "total_cost": int(active_update.get("total_cost", 0)),
		"quality_before": quality_before, "quality_after": quality_after, "quality_delta": quality_after - quality_before,
		"rating_before": rating_before, "rating_after": rating_after, "rating_delta": rating_after - rating_before,
		"reputation_delta": reputation_delta,
		"sales_units_during_update": maxi(0, int(updated.get("sales_units_sold", 0)) - int(active_update.get("sales_units_at_start", 0))),
		"gross_sales_during_update": maxi(0, int(updated.get("sales_gross_revenue", 0)) - int(active_update.get("gross_sales_at_start", 0)))
	}
	history.append(record)
	updated["post_launch_update_history"] = history
	return {"project": updated, "update_completed": true, "reputation_delta": reputation_delta, "update_record": record}


static func advance_game_project(project: Dictionary, employees: Array, day_number: int, market_options: Dictionary = {}) -> Dictionary:
	var stage := str(project.get("stage", ""))
	if stage in ["launched", "sales_ended"]:
		var result: Dictionary = {}
		if stage == "launched":
			result = advance_sales_day(project, market_options)
		else:
			result = {
				"project": project.duplicate(true), "daily_cost": 0, "revenue": 0, "units_sold": 0
			}
		var update_result := advance_post_launch_update_day(result.get("project", project), day_number)
		result["project"] = update_result.get("project", result.get("project", project))
		result["reputation_delta"] = float(result.get("reputation_delta", 0.0)) + float(update_result.get("reputation_delta", 0.0))
		result["update_completed"] = bool(update_result.get("update_completed", false))
		var contract_result := advance_publisher_contract_day(result["project"], day_number)
		result["project"] = contract_result.get("project", result["project"])
		return result
	var updated := project.duplicate(true)
	if str(updated.get("status", "")) != "in_progress":
		return {"project": updated, "daily_cost": 0, "revenue": 0}
	# Reuse the stage variable declared earlier in this function.
	stage = str(updated.get("stage", "development"))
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
	var distribution_id := str(launch_config.get("distribution_id", "direct_distribution"))
	var campaign := _find_option(market_options.get("marketing_campaigns", []), campaign_id)
	var publisher := _find_option(market_options.get("publishers", []), publisher_id)
	var distribution := _find_option(market_options.get("distribution_stores", []), distribution_id)
	var contract_terms_id := str(launch_config.get("contract_terms_id", "standard"))
	var contract_terms := _find_option(market_options.get("publisher_contract_terms", []), contract_terms_id)
	var game_platform_id := str(project.get("game_concept", {}).get("platform_id", ""))
	var supported_platforms: Variant = distribution.get("supported_platforms", [])
	if campaign.is_empty() or publisher.is_empty() or distribution.is_empty() or contract_terms.is_empty():
		return {}
	if not supported_platforms is Array or not supported_platforms.has(game_platform_id):
		return {}
	var negotiated_publisher := publisher.duplicate(true)
	negotiated_publisher["revenue_share"] = clampf(
		float(publisher.get("revenue_share", 0.0)) * float(contract_terms.get("share_multiplier", 1.0)), 0.0, 0.80
	)
	negotiated_publisher["advance"] = maxi(
		0, int(round(float(publisher.get("advance", 0)) * float(contract_terms.get("advance_multiplier", 1.0))))
	)
	negotiated_publisher["visibility_multiplier"] = maxf(
		0.1, float(publisher.get("visibility_multiplier", 1.0)) * float(contract_terms.get("visibility_multiplier", 1.0))
	)
	negotiated_publisher["contract_term_days"] = maxi(
		0, int(round(float(publisher.get("contract_term_days", 0)) * float(contract_terms.get("term_multiplier", 1.0))))
	)

	var quality := clampf(float(project.get("quality_score", 50.0)), 0.0, 100.0)
	var review_score := clampf(1.60 + quality * 0.075 + clampf(company_reputation, 0.0, 100.0) * 0.015, 1.0, 10.0)
	var review_multiplier := clampf(0.45 + review_score * 0.08, 0.55, 1.30)
	var reference_price := maxi(1, int(pricing.get("reference_price", 69000)))
	var elasticity := maxf(0.0, float(pricing.get("price_elasticity", 0.72)))
	var price_multiplier := clampf(pow(float(reference_price) / float(price), elasticity), 0.45, 1.80)
	var publisher_visibility := float(negotiated_publisher.get("visibility_multiplier", 1.0))
	var store_visibility := float(distribution.get("visibility_multiplier", 1.0))
	var campaign_demand_multiplier := maxf(0.0, float(campaign.get("demand_multiplier", 1.0)))
	var organic_demand_multiplier := review_multiplier * price_multiplier * publisher_visibility * store_visibility
	var demand_multiplier := organic_demand_multiplier * campaign_demand_multiplier
	var base_units := float(project.get("base_completion_revenue", 0)) / float(reference_price)
	var maximum_units := maxi(1, int(sales.get("maximum_target_units", 12000)))
	var minimum_units := maxi(1, int(sales.get("minimum_target_units", 12)))
	var organic_target_units := clampi(int(round(base_units * organic_demand_multiplier)), minimum_units, maximum_units)
	var target_units := clampi(int(round(base_units * demand_multiplier)), minimum_units, maximum_units)
	var campaign_incremental_units := maxi(0, target_units - organic_target_units)
	var gross_forecast := target_units * price
	var estimated_incremental_gross_revenue := campaign_incremental_units * price
	var campaign_cost := maxi(0, int(campaign.get("cost", 0)))
	var estimated_campaign_net_lift := estimated_incremental_gross_revenue - campaign_cost
	var estimated_campaign_roi := (
		float(estimated_campaign_net_lift) / float(campaign_cost)
		if campaign_cost > 0 else 0.0
	)
	var estimated_cost_per_incremental_unit := (
		float(campaign_cost) / float(campaign_incremental_units)
		if campaign_incremental_units > 0 else 0.0
	)
	var platform_fee_rate := clampf(float(distribution.get("platform_fee_rate", 0.0)), 0.0, 0.50)
	var estimated_platform_fee := int(round(float(gross_forecast) * platform_fee_rate))
	var estimated_store_net := gross_forecast - estimated_platform_fee
	var publisher_share := clampf(float(negotiated_publisher.get("revenue_share", 0.0)), 0.0, 0.80)
	var publisher_share_accrued := int(round(float(estimated_store_net) * publisher_share))
	var publisher_advance := maxi(0, int(negotiated_publisher.get("advance", 0)))
	var advance_recoupable := bool(publisher.get("advance_recoupable", false))
	var projected_advance_recouped := mini(publisher_advance, publisher_share_accrued) if advance_recoupable else 0
	var projected_publisher_cash_paid := publisher_share_accrued - projected_advance_recouped
	var net_forecast := estimated_store_net - projected_publisher_cash_paid
	var listing_fee := maxi(0, int(distribution.get("listing_fee", 0)))
	var total_launch_cost := campaign_cost + listing_fee
	var estimated_review_count := maxi(3, int(round(float(target_units) * 0.08 * float(campaign.get("review_count_multiplier", 1.0)))))

	return {
		"price": price,
		"campaign_id": campaign_id,
		"campaign_name": str(campaign.get("name", "")),
		"distribution_id": distribution_id,
		"distribution_name": str(distribution.get("name", "")),
		"platform_fee_rate": platform_fee_rate,
		"estimated_platform_fee": estimated_platform_fee,
		"listing_fee": listing_fee,
		"total_launch_cost": total_launch_cost,
		"campaign_cost": campaign_cost,
		"campaign_demand_multiplier": campaign_demand_multiplier,
		"organic_target_units": organic_target_units,
		"campaign_incremental_units": campaign_incremental_units,
		"estimated_incremental_gross_revenue": estimated_incremental_gross_revenue,
		"estimated_campaign_net_lift": estimated_campaign_net_lift,
		"estimated_campaign_roi": estimated_campaign_roi,
		"estimated_cost_per_incremental_unit": estimated_cost_per_incremental_unit,
		"publisher_id": publisher_id,
		"publisher_name": str(publisher.get("name", "")),
		"contract_terms_id": contract_terms_id,
		"contract_terms_name": str(contract_terms.get("name", "")),
		"publisher_share": publisher_share,
		"publisher_visibility_multiplier": float(negotiated_publisher.get("visibility_multiplier", 1.0)),
		"distribution_visibility_multiplier": store_visibility,
		"publisher_advance": publisher_advance,
		"publisher_contract_term_days": maxi(0, int(negotiated_publisher.get("contract_term_days", 0))),
		"publisher_advance_recoupable": advance_recoupable,
		"review_score": snappedf(review_score, 0.1),
		"estimated_review_count": estimated_review_count,
		"target_units": target_units,
		"estimated_gross_revenue": gross_forecast,
		"estimated_publisher_share": publisher_share_accrued,
		"estimated_publisher_cash_paid": projected_publisher_cash_paid,
		"estimated_advance_recouped": projected_advance_recouped,
		"estimated_publisher_advance_remaining": publisher_advance - projected_advance_recouped,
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
	updated["distribution_id"] = str(forecast.get("distribution_id", "direct_distribution"))
	updated["distribution_name"] = str(forecast.get("distribution_name", "Direct Distribution"))
	updated["platform_fee_rate"] = float(forecast.get("platform_fee_rate", 0.0))
	updated["distribution_listing_fee"] = int(forecast.get("listing_fee", 0))
	updated["sales_platform_fee_paid"] = 0
	updated["marketing_campaign_demand_multiplier"] = float(forecast.get("campaign_demand_multiplier", 1.0))
	updated["marketing_organic_target_units"] = int(forecast.get("organic_target_units", forecast["target_units"]))
	updated["marketing_incremental_units_forecast"] = int(forecast.get("campaign_incremental_units", 0))
	updated["marketing_incremental_units_attributed"] = 0
	updated["marketing_incremental_gross_revenue_attributed"] = 0
	updated["marketing_campaign_daily_history"] = []
	updated["marketing_campaign_roi"] = 0.0
	updated["marketing_cost_per_incremental_unit"] = 0.0
	updated["publisher_id"] = str(forecast["publisher_id"])
	updated["publisher_name"] = str(forecast["publisher_name"])
	updated["publisher_contract_terms_id"] = str(forecast.get("contract_terms_id", "standard"))
	updated["publisher_contract_terms_name"] = str(forecast.get("contract_terms_name", "Standard Offer"))
	updated["publisher_revenue_share"] = float(forecast["publisher_share"])
	updated["publisher_advance_received"] = int(forecast.get("publisher_advance", 0))
	updated["publisher_advance_remaining"] = int(forecast.get("publisher_advance", 0)) if bool(forecast.get("publisher_advance_recoupable", false)) else 0
	updated["publisher_advance_recoupable"] = bool(forecast.get("publisher_advance_recoupable", false))
	updated["publisher_contract_term_days"] = int(forecast.get("publisher_contract_term_days", 0))
	updated["publisher_contract_days_remaining"] = int(forecast.get("publisher_contract_term_days", 0))
	updated["publisher_contract_days_elapsed"] = 0
	updated["publisher_contract_total_days_elapsed"] = 0
	updated["publisher_contract_status"] = (
		"active"
		if int(forecast.get("publisher_contract_term_days", 0)) > 0 and str(forecast.get("publisher_id", "")) != "self_publish"
		else "none"
	)
	updated["publisher_contract_renewal_count"] = 0
	updated["publisher_contract_history"] = [{
		"event": "signed",
		"day": day_number,
		"terms_id": str(forecast.get("contract_terms_id", "standard")),
		"term_days": int(forecast.get("publisher_contract_term_days", 0)),
		"revenue_share": float(forecast.get("publisher_share", 0.0))
	}]
	updated["publisher_advance_buyout_paid"] = 0
	updated["review_score"] = float(forecast["review_score"])
	updated["estimated_review_count"] = int(forecast["estimated_review_count"])
	updated["review_count"] = 0
	updated["review_positive_count"] = 0
	updated["review_neutral_count"] = 0
	updated["review_negative_count"] = 0
	updated["review_samples"] = []
	updated["sales_target_units"] = int(forecast["target_units"])
	updated["sales_units_sold"] = 0
	updated["sales_days_elapsed"] = 0
	updated["sales_days_remaining"] = int(forecast["sales_duration_days"])
	updated["sales_gross_revenue"] = 0
	updated["sales_publisher_share_accrued"] = 0
	updated["sales_publisher_share_recouped"] = 0
	updated["sales_publisher_cash_paid"] = 0
	updated["sales_publisher_share_paid"] = 0
	updated["sales_net_revenue"] = 0
	updated["last_daily_units_sold"] = 0
	updated["last_daily_gross_revenue"] = 0
	updated["last_daily_net_revenue"] = 0
	updated["last_daily_campaign_incremental_units"] = 0
	updated["last_daily_campaign_incremental_revenue"] = 0
	updated["launch_revenue"] = 0
	updated["completion_revenue"] = 0
	updated["sales_daily_decay_rate"] = float(forecast["daily_decay_rate"])
	return {
		"project": updated,
		"revenue": 0,
		"marketing_cost": int(forecast["campaign_cost"]),
		"distribution_listing_fee": int(forecast.get("listing_fee", 0)),
		"total_launch_cost": int(forecast.get("total_launch_cost", forecast["campaign_cost"])),
		"publisher_advance": int(forecast.get("publisher_advance", 0)),
		"forecast": forecast
	}


static func advance_publisher_contract_day(project: Dictionary, day_number: int = 0) -> Dictionary:
	var updated := project.duplicate(true)
	var contract_status := str(updated.get("publisher_contract_status", ""))
	if contract_status.is_empty():
		contract_status = (
			"active"
			if int(updated.get("publisher_contract_term_days", 0)) > 0 and str(updated.get("publisher_id", "")) != "self_publish"
			else "none"
		)
		updated["publisher_contract_status"] = contract_status
	if contract_status != "active":
		return {"project": updated, "contract_expired": false, "days_remaining": int(updated.get("publisher_contract_days_remaining", 0))}
	var remaining := maxi(0, int(updated.get("publisher_contract_days_remaining", updated.get("publisher_contract_term_days", 0))))
	if remaining > 0:
		remaining -= 1
		updated["publisher_contract_days_elapsed"] = int(updated.get("publisher_contract_days_elapsed", 0)) + 1
		updated["publisher_contract_total_days_elapsed"] = int(updated.get("publisher_contract_total_days_elapsed", 0)) + 1
	updated["publisher_contract_days_remaining"] = remaining
	var expired := remaining <= 0
	if expired:
		updated["publisher_contract_status"] = "expired"
		updated["publisher_contract_expired_day"] = day_number
	return {"project": updated, "contract_expired": expired, "days_remaining": remaining}


static func renew_publisher_contract(
	project: Dictionary,
	contract_terms_id: String,
	market_options: Dictionary,
	day_number: int
) -> Dictionary:
	if str(project.get("publisher_contract_status", "")) != "expired":
		return {}
	var publisher_id := str(project.get("publisher_id", ""))
	if publisher_id.is_empty() or publisher_id == "self_publish":
		return {}
	var publisher := _find_option(market_options.get("publishers", []), publisher_id)
	var terms := _find_option(market_options.get("publisher_contract_terms", []), contract_terms_id)
	if publisher.is_empty() or terms.is_empty():
		return {}
	var renewal_days := maxi(1, int(round(float(publisher.get("contract_term_days", 0)) * float(terms.get("term_multiplier", 1.0)))))
	var renewed_share := clampf(float(publisher.get("revenue_share", 0.0)) * float(terms.get("share_multiplier", 1.0)), 0.0, 0.80)
	var renewed_visibility := maxf(0.1, float(publisher.get("visibility_multiplier", 1.0)) * float(terms.get("visibility_multiplier", 1.0)))
	var updated := project.duplicate(true)
	var history: Array = updated.get("publisher_contract_history", []).duplicate(true)
	history.append({
		"event": "renewed",
		"day": day_number,
		"terms_id": contract_terms_id,
		"term_days": renewal_days,
		"revenue_share": renewed_share
	})
	updated["publisher_contract_status"] = "active"
	updated["publisher_contract_term_days"] = renewal_days
	updated["publisher_contract_days_remaining"] = renewal_days
	updated["publisher_contract_days_elapsed"] = 0
	updated["publisher_contract_terms_id"] = contract_terms_id
	updated["publisher_contract_terms_name"] = str(terms.get("name", "Renewal Terms"))
	updated["publisher_revenue_share"] = renewed_share
	updated["publisher_visibility_multiplier"] = renewed_visibility
	updated["publisher_contract_renewal_count"] = int(updated.get("publisher_contract_renewal_count", 0)) + 1
	updated["publisher_contract_last_renewed_day"] = day_number
	updated["publisher_contract_history"] = history
	return {"project": updated, "renewal_term_days": renewal_days, "revenue_share": renewed_share}


static func terminate_publisher_contract(project: Dictionary, day_number: int) -> Dictionary:
	var contract_status := str(project.get("publisher_contract_status", ""))
	if contract_status.is_empty():
		contract_status = (
			"active"
			if int(project.get("publisher_contract_term_days", 0)) > 0 and str(project.get("publisher_id", "")) != "self_publish"
			else "none"
		)
	if contract_status not in ["active", "expired"]:
		return {}
	var settlement_fee := maxi(0, int(project.get("publisher_advance_remaining", 0)))
	var updated := project.duplicate(true)
	var history: Array = updated.get("publisher_contract_history", []).duplicate(true)
	history.append({"event": "terminated", "day": day_number, "settlement_fee": settlement_fee, "advance_buyout_paid": settlement_fee})
	updated["publisher_contract_status"] = "terminated"
	updated["publisher_contract_days_remaining"] = 0
	updated["publisher_contract_terminated_day"] = day_number
	updated["publisher_advance_buyout_paid"] = int(updated.get("publisher_advance_buyout_paid", 0)) + settlement_fee
	updated["publisher_advance_remaining"] = 0
	updated["publisher_contract_history"] = history
	return {"project": updated, "termination_fee": settlement_fee}


static func advance_sales_day(project: Dictionary, market_options: Dictionary = {}) -> Dictionary:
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
	var review_settings: Dictionary = market_options.get("reviews", {})
	var review_sensitivity := float(review_settings.get("sales_rating_sensitivity", 0.08))
	var review_sales_multiplier := clampf(
		1.0 + (float(updated.get("review_score", 6.5)) - 7.0) * review_sensitivity,
		0.70,
		1.25
	)
	var current_weight := pow(decay, float(elapsed)) * review_sales_multiplier
	var remaining_weight := current_weight
	for day_index in range(elapsed + 1, duration):
		remaining_weight += pow(decay, float(day_index))
	var units_sold := remaining_units
	if remaining_days > 1 and remaining_weight > 0.0:
		units_sold = mini(remaining_units, maxi(0, int(floor(float(remaining_units) * current_weight / remaining_weight))))

	var price := maxi(0, int(updated.get("launch_price", 0)))
	var gross_revenue := units_sold * price
	var platform_fee_rate := clampf(float(updated.get("platform_fee_rate", 0.0)), 0.0, 0.50)
	var platform_fee := int(round(float(gross_revenue) * platform_fee_rate))
	var store_net_revenue := gross_revenue - platform_fee
	var contract_status := str(updated.get("publisher_contract_status", ""))
	if contract_status.is_empty():
		contract_status = (
			"active"
			if int(updated.get("publisher_contract_term_days", 0)) > 0 and str(updated.get("publisher_id", "")) != "self_publish"
			else "none"
		)
	var share_rate := clampf(float(updated.get("publisher_revenue_share", 0.0)), 0.0, 0.80) if contract_status == "active" else 0.0
	var publisher_share_due := int(round(float(store_net_revenue) * share_rate))
	var advance_remaining := maxi(0, int(updated.get("publisher_advance_remaining", 0)))
	var advance_recouped := mini(advance_remaining, publisher_share_due) if bool(updated.get("publisher_advance_recoupable", false)) else 0
	var publisher_cash_paid := publisher_share_due - advance_recouped
	var net_revenue := store_net_revenue - publisher_cash_paid

	updated["sales_units_sold"] = int(updated.get("sales_units_sold", 0)) + units_sold
	updated["sales_days_elapsed"] = elapsed + 1
	updated["sales_days_remaining"] = maxi(0, duration - elapsed - 1)
	updated["sales_gross_revenue"] = int(updated.get("sales_gross_revenue", 0)) + gross_revenue
	updated["sales_platform_fee_paid"] = int(updated.get("sales_platform_fee_paid", 0)) + platform_fee
	updated["sales_publisher_share_accrued"] = int(updated.get("sales_publisher_share_accrued", 0)) + publisher_share_due
	updated["sales_publisher_share_recouped"] = int(updated.get("sales_publisher_share_recouped", 0)) + advance_recouped
	updated["publisher_advance_remaining"] = advance_remaining - advance_recouped
	updated["sales_publisher_cash_paid"] = int(updated.get("sales_publisher_cash_paid", 0)) + publisher_cash_paid
	updated["sales_publisher_share_paid"] = int(updated.get("sales_publisher_cash_paid", 0))
	updated["sales_net_revenue"] = int(updated.get("sales_net_revenue", 0)) + net_revenue
	updated["launch_revenue"] = int(updated.get("sales_net_revenue", 0))
	updated["completion_revenue"] = int(updated.get("sales_net_revenue", 0))
	updated["last_daily_units_sold"] = units_sold
	updated["last_daily_gross_revenue"] = gross_revenue
	updated["last_daily_net_revenue"] = net_revenue
	var incremental_forecast := maxi(0, int(updated.get("marketing_incremental_units_forecast", 0)))
	var target_forecast := maxi(1, int(updated.get("sales_target_units", 1)))
	var incremental_units_today := mini(
		units_sold,
		int(round(float(units_sold) * float(incremental_forecast) / float(target_forecast)))
	)
	var incremental_gross_today := incremental_units_today * price
	var attributed_units := int(updated.get("marketing_incremental_units_attributed", 0)) + incremental_units_today
	var attributed_revenue := int(updated.get("marketing_incremental_gross_revenue_attributed", 0)) + incremental_gross_today
	var campaign_cost_total := maxi(0, int(updated.get("marketing_campaign_cost", 0)))
	var campaign_roi := (
		float(attributed_revenue - campaign_cost_total) / float(campaign_cost_total)
		if campaign_cost_total > 0 else 0.0
	)
	var campaign_history: Array = updated.get("marketing_campaign_daily_history", []).duplicate(true)
	campaign_history.append({
		"day": elapsed + 1,
		"units_sold": units_sold,
		"incremental_units_attributed": incremental_units_today,
		"incremental_gross_revenue_attributed": incremental_gross_today,
		"campaign_cost": campaign_cost_total if elapsed == 0 else 0,
		"cumulative_campaign_roi": campaign_roi
	})
	updated["marketing_incremental_units_attributed"] = attributed_units
	updated["marketing_incremental_gross_revenue_attributed"] = attributed_revenue
	updated["marketing_campaign_roi"] = campaign_roi
	updated["marketing_cost_per_incremental_unit"] = (
		float(campaign_cost_total) / float(attributed_units)
		if attributed_units > 0 else 0.0
	)
	updated["last_daily_campaign_incremental_units"] = incremental_units_today
	updated["last_daily_campaign_incremental_revenue"] = incremental_gross_today
	updated["marketing_campaign_daily_history"] = campaign_history

	var review_result := _append_player_reviews(updated, units_sold, elapsed + 1, market_options)
	updated = review_result.get("project", updated)
	if int(updated["sales_days_remaining"]) <= 0:
		updated["stage"] = "sales_ended"
		updated["sales_days_remaining"] = 0
	return {
		"project": updated,
		"daily_cost": 0,
		"revenue": net_revenue,
		"gross_revenue": gross_revenue,
		"platform_fee": platform_fee,
		"publisher_share": publisher_share_due,
		"publisher_cash_paid": publisher_cash_paid,
		"advance_recouped": advance_recouped,
		"units_sold": units_sold,
		"reviews_added": int(review_result.get("reviews_added", 0)),
		"positive_reviews": int(review_result.get("positive_reviews", 0)),
		"negative_reviews": int(review_result.get("negative_reviews", 0)),
		"reputation_delta": float(review_result.get("reputation_delta", 0.0))
	}


static func _append_player_reviews(
	project: Dictionary,
	units_sold: int,
	sales_day: int,
	market_options: Dictionary
) -> Dictionary:
	var updated := project.duplicate(true)
	if units_sold <= 0:
		return {"project": updated, "reviews_added": 0, "reputation_delta": 0.0}

	var settings: Dictionary = market_options.get("reviews", {})
	var total_reviews := maxi(1, int(round(float(units_sold) * maxf(0.0, float(settings.get("reviews_per_unit", 0.018))))))
	var quality := clampf(float(updated.get("quality_score", 50.0)), 0.0, 100.0)
	var positive_ratio := clampf(
		float(settings.get("positive_ratio_base", 0.42)) +
		(quality - 65.0) * float(settings.get("positive_quality_sensitivity", 0.009)),
		0.05,
		0.90
	)
	var negative_ratio := clampf(
		float(settings.get("negative_ratio_base", 0.28)) -
		(quality - 65.0) * float(settings.get("negative_quality_sensitivity", 0.007)),
		0.05,
		0.80
	)
	if positive_ratio + negative_ratio > 0.95:
		negative_ratio = maxf(0.02, 0.95 - positive_ratio)
	var positive_count := clampi(int(round(float(total_reviews) * positive_ratio)), 0, total_reviews)
	var negative_count := clampi(int(round(float(total_reviews) * negative_ratio)), 0, total_reviews - positive_count)
	var neutral_count := total_reviews - positive_count - negative_count

	var positive_stars := float(settings.get("positive_star_rating", 4.5))
	var neutral_stars := float(settings.get("neutral_star_rating", 3.0))
	var negative_stars := float(settings.get("negative_star_rating", 1.8))
	var batch_average := 0.0
	if total_reviews > 0:
		batch_average = (
			float(positive_count) * positive_stars +
			float(neutral_count) * neutral_stars +
			float(negative_count) * negative_stars
		) * 2.0 / float(total_reviews)
	var previous_count := int(updated.get("review_count", 0))
	var previous_score := float(updated.get("review_score", 6.5))
	var new_count := previous_count + total_reviews
	updated["review_score"] = snappedf(
		((previous_score * float(previous_count)) + (batch_average * float(total_reviews))) / float(maxi(1, new_count)),
		0.1
	)
	updated["review_count"] = new_count
	updated["review_positive_count"] = int(updated.get("review_positive_count", 0)) + positive_count
	updated["review_neutral_count"] = int(updated.get("review_neutral_count", 0)) + neutral_count
	updated["review_negative_count"] = int(updated.get("review_negative_count", 0)) + negative_count

	var samples: Array = updated.get("review_samples", []).duplicate(true)
	var project_name := str(updated.get("name", "The game"))
	var groups := [
		{"sentiment": "positive", "count": positive_count, "stars": positive_stars, "phrases": settings.get("positive_phrases", [])},
		{"sentiment": "neutral", "count": neutral_count, "stars": neutral_stars, "phrases": settings.get("neutral_phrases", [])},
		{"sentiment": "negative", "count": negative_count, "stars": negative_stars, "phrases": settings.get("negative_phrases", [])}
	]
	for group_index in range(groups.size()):
		var group: Dictionary = groups[group_index]
		var phrase_list: Variant = group.get("phrases", [])
		if int(group.get("count", 0)) <= 0 or not phrase_list is Array or phrase_list.is_empty():
			continue
		var phrase_index: int = (sales_day + group_index + project_name.length()) % phrase_list.size()
		samples.append({
			"day": sales_day,
			"sentiment": str(group.get("sentiment", "neutral")),
			"stars": float(group.get("stars", 3.0)),
			"count": int(group.get("count", 0)),
			"text": str(phrase_list[phrase_index])
		})
	while samples.size() > 9:
		samples.pop_front()
	updated["review_samples"] = samples

	var reputation_delta := clampf(float(positive_count) * 0.012 - float(negative_count) * 0.020, -0.45, 0.45)
	return {
		"project": updated,
		"reviews_added": total_reviews,
		"positive_reviews": positive_count,
		"neutral_reviews": neutral_count,
		"negative_reviews": negative_count,
		"reputation_delta": reputation_delta,
		"batch_rating": batch_average
	}

static func _find_option(options: Variant, option_id: String) -> Dictionary:
	if not options is Array:
		return {}
	for option in options:
		if str(option.get("id", "")) == option_id:
			return option.duplicate(true)
	return {}
