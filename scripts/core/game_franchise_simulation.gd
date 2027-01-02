extends RefCounted
class_name GameFranchiseSimulation


static func create_dlc(parent: Dictionary, dlc_id: String, options: Dictionary, day_number: int) -> Dictionary:
	if str(parent.get("industry_id", "")) != "game_dev" or str(parent.get("stage", "")) not in ["launched", "sales_ended"]:
		return {}
	var products: Array = parent.get("franchise_products", []).duplicate(true)
	for product in products:
		if str(product.get("product_id", "")) == dlc_id or str(product.get("stage", "")) in ["development", "released"]:
			return {}
	var selected: Dictionary = _find_option(options.get("dlc_options", []), dlc_id)
	if selected.is_empty():
		return {}
	var duration := maxi(1, int(selected.get("duration_days", 1)))
	var cost := maxi(0, int(selected.get("development_cost", 0)))
	var updated := parent.duplicate(true)
	products.append({
		"product_id": dlc_id, "product_type": "dlc", "name": str(selected.get("name", "Expansion")),
		"stage": "development", "started_day": day_number, "duration_days": duration,
		"days_remaining": duration, "development_cost": cost,
		"price": maxi(1, int(selected.get("price", 1))),
		"demand_multiplier": maxf(0.1, float(selected.get("demand_multiplier", 0.5))),
		"quality_score": clampf(float(parent.get("quality_score", 50.0)) + float(selected.get("quality_bonus", 0.0)), 0.0, 100.0),
		"sales_days_remaining": 14, "sales_target_units": 0, "sales_units_sold": 0,
		"gross_revenue": 0, "net_revenue": 0, "completed_day": 0
	})
	updated["franchise_products"] = products
	updated["franchise_dlc_count"] = int(updated.get("franchise_dlc_count", 0)) + 1
	updated["franchise_development_costs"] = int(updated.get("franchise_development_costs", 0)) + cost
	return {"project": updated, "cost": cost, "product": products[-1]}


static func create_sequel(parent: Dictionary, new_project_id: String, sequel_name: String, day_number: int) -> Dictionary:
	if str(parent.get("industry_id", "")) != "game_dev" or str(parent.get("stage", "")) not in ["launched", "sales_ended"]:
		return {}
	if sequel_name.strip_edges().is_empty() or new_project_id.is_empty():
		return {}
	var sequel := parent.duplicate(true)
	sequel["project_id"] = new_project_id
	sequel["name"] = sequel_name.strip_edges()
	sequel["status"] = "in_progress"
	sequel["stage"] = "development"
	sequel["created_day"] = day_number
	sequel["elapsed_days"] = 0
	sequel["progress"] = 0.0
	sequel["duration_days"] = maxi(1, int(ceil(float(parent.get("duration_days", 10)) * 1.15)))
	sequel["base_daily_progress"] = maxf(1.0, float(parent.get("base_daily_progress", 10.0)) * 0.9)
	sequel["setup_cost"] = maxi(0, int(round(float(parent.get("setup_cost", 0)) * 1.25)))
	sequel["daily_operating_cost"] = maxi(0, int(round(float(parent.get("daily_operating_cost", 0)) * 1.15)))
	sequel["base_quality"] = clampf(float(parent.get("quality_score", 50.0)) * 0.85 + float(parent.get("review_score", 5.0)) * 1.5, 30.0, 95.0)
	sequel["quality_score"] = sequel["base_quality"]
	sequel["base_completion_revenue"] = maxi(1, int(round(float(parent.get("base_completion_revenue", 0)) * 1.25)))
	sequel["qa_days_remaining"] = 0
	sequel["bug_count"] = 0
	sequel["qa_completed"] = false
	sequel["launch_revenue"] = 0
	sequel["completed_day"] = 0
	sequel["launched_day"] = 0
	sequel["total_operating_costs"] = 0
	sequel["completion_revenue"] = 0
	sequel["game_franchise_parent_id"] = str(parent.get("project_id", ""))
	sequel["game_franchise_root_id"] = str(parent.get("game_franchise_root_id", parent.get("project_id", "")))
	sequel["game_franchise_parent_name"] = str(parent.get("name", "Original Game"))
	sequel["game_franchise_type"] = "sequel"
	sequel["game_franchise_sequel_number"] = int(parent.get("game_franchise_sequel_number", 0)) + 1
	sequel["franchise_products"] = []
	sequel["franchise_dlc_count"] = 0
	sequel["franchise_development_costs"] = 0
	sequel["post_launch_update_active"] = {}
	sequel["post_launch_update_history"] = []
	sequel["post_launch_update_total_costs"] = 0
	# A sequel is a new commercial project. Keep franchise lineage and inherited
	# game concept, but do not carry over the original game's publisher deal.
	sequel["publisher_id"] = ""
	sequel["publisher_name"] = ""
	sequel["publisher_contract_terms_id"] = ""
	sequel["publisher_contract_terms_name"] = ""
	sequel["publisher_contract_status"] = "none"
	sequel["publisher_contract_term_days"] = 0
	sequel["publisher_contract_days_remaining"] = 0
	sequel["publisher_contract_days_elapsed"] = 0
	sequel["publisher_contract_total_days_elapsed"] = 0
	sequel["publisher_contract_renewal_count"] = 0
	sequel["publisher_contract_expired_day"] = 0
	sequel["publisher_contract_last_renewed_day"] = 0
	sequel["publisher_contract_terminated_day"] = 0
	sequel["publisher_contract_history"] = []
	sequel["publisher_revenue_share"] = 0.0
	sequel["publisher_visibility_multiplier"] = 1.0
	sequel["publisher_advance_recoupable"] = false
	sequel["publisher_advance_remaining"] = 0
	sequel["publisher_advance_received"] = 0
	sequel["publisher_advance_buyout_paid"] = 0

	# Reset distribution, launch, marketing, review, and sales ledgers.
	sequel["launch_price"] = 0
	sequel["distribution_id"] = ""
	sequel["distribution_name"] = ""
	sequel["distribution_listing_fee"] = 0
	sequel["platform_fee_rate"] = 0.0
	sequel["marketing_campaign_id"] = ""
	sequel["marketing_campaign_name"] = ""
	sequel["marketing_campaign_cost"] = 0
	sequel["marketing_campaign_demand_multiplier"] = 1.0
	sequel["marketing_organic_target_units"] = 0
	sequel["marketing_incremental_units_forecast"] = 0
	sequel["marketing_incremental_units_attributed"] = 0
	sequel["marketing_incremental_gross_revenue_attributed"] = 0
	sequel["marketing_campaign_daily_history"] = []
	sequel["marketing_campaign_roi"] = 0.0
	sequel["marketing_cost_per_incremental_unit"] = 0.0
	sequel["estimated_review_count"] = 0
	sequel["review_score"] = 0.0
	sequel["review_count"] = 0
	sequel["review_positive_count"] = 0
	sequel["review_neutral_count"] = 0
	sequel["review_negative_count"] = 0
	sequel["review_samples"] = []
	sequel["sales_days_remaining"] = 0
	sequel["sales_days_elapsed"] = 0
	sequel["sales_target_units"] = 0
	sequel["sales_daily_decay_rate"] = 0.9
	sequel["sales_units_sold"] = 0
	sequel["sales_gross_revenue"] = 0
	sequel["sales_net_revenue"] = 0
	sequel["sales_platform_fee_paid"] = 0
	sequel["sales_publisher_share_accrued"] = 0
	sequel["sales_publisher_share_recouped"] = 0
	sequel["sales_publisher_cash_paid"] = 0
	sequel["sales_publisher_share_paid"] = 0
	sequel["last_daily_units_sold"] = 0
	sequel["last_daily_gross_revenue"] = 0
	sequel["last_daily_net_revenue"] = 0
	sequel["last_daily_campaign_incremental_units"] = 0
	sequel["last_daily_campaign_incremental_revenue"] = 0
	sequel["review_score"] = 0.0
	sequel["review_count"] = 0
	sequel["review_positive_count"] = 0
	sequel["review_neutral_count"] = 0
	sequel["review_negative_count"] = 0
	sequel["review_samples"] = []
	sequel["marketing_campaign_daily_history"] = []
	sequel["marketing_incremental_units_attributed"] = 0
	sequel["marketing_incremental_gross_revenue_attributed"] = 0
	sequel["marketing_campaign_roi"] = 0.0
	sequel["marketing_cost_per_incremental_unit"] = 0.0
	sequel["post_launch_update_count"] = 0
	sequel["assigned_employee_ids"] = parent.get("assigned_employee_ids", []).duplicate()
	return sequel


static func advance_products(parent: Dictionary, day_number: int) -> Dictionary:
	var updated := parent.duplicate(true)
	var products: Array = updated.get("franchise_products", []).duplicate(true)
	var revenue := 0
	var changed := false
	for index in range(products.size()):
		var product: Dictionary = products[index]
		if str(product.get("stage", "")) == "development":
			product["days_remaining"] = maxi(0, int(product.get("days_remaining", 0)) - 1)
			if int(product.get("days_remaining", 0)) == 0:
				product["stage"] = "released"
				product["completed_day"] = day_number
				product["sales_target_units"] = maxi(1, int(round(
					float(maxi(int(updated.get("sales_units_sold", 0)), int(updated.get("sales_target_units", 0)))) *
					float(product.get("demand_multiplier", 0.5)) *
					(0.75 + float(product.get("quality_score", 50.0)) / 200.0)
				)))
			products[index] = product
			changed = true
		elif str(product.get("stage", "")) == "released" and int(product.get("sales_days_remaining", 0)) > 0:
			var days_elapsed := 14 - int(product.get("sales_days_remaining", 0))
			var target := int(product.get("sales_target_units", 0))
			var previous_units := int(round(float(target) * float(days_elapsed) / 14.0))
			var next_units := target if int(product.get("sales_days_remaining", 0)) == 1 else int(round(float(target) * float(days_elapsed + 1) / 14.0))
			var units := maxi(0, next_units - previous_units)
			var gross := units * int(product.get("price", 1))
			var fee_rate := clampf(float(updated.get("platform_fee_rate", 0.0)), 0.0, 0.5)
			var publisher_rate := clampf(float(updated.get("publisher_revenue_share", 0.0)), 0.0, 0.8) if str(updated.get("publisher_contract_status", "none")) == "active" else 0.0
			var platform_fee := int(round(float(gross) * fee_rate))
			var publisher_share := int(round(float(gross - platform_fee) * publisher_rate))
			var advance_remaining := maxi(0, int(updated.get("publisher_advance_remaining", 0)))
			var advance_recouped := mini(advance_remaining, publisher_share) if publisher_rate > 0.0 else 0
			var publisher_cash_paid := publisher_share - advance_recouped
			var net := gross - platform_fee - publisher_cash_paid
			updated["publisher_advance_remaining"] = maxi(0, advance_remaining - advance_recouped)
			updated["sales_publisher_share_accrued"] = int(updated.get("sales_publisher_share_accrued", 0)) + publisher_share
			updated["sales_publisher_share_recouped"] = int(updated.get("sales_publisher_share_recouped", 0)) + advance_recouped
			updated["sales_publisher_cash_paid"] = int(updated.get("sales_publisher_cash_paid", 0)) + publisher_cash_paid
			product["publisher_share_accrued"] = int(product.get("publisher_share_accrued", 0)) + publisher_share
			product["publisher_advance_recouped"] = int(product.get("publisher_advance_recouped", 0)) + advance_recouped
			product["publisher_cash_paid"] = int(product.get("publisher_cash_paid", 0)) + publisher_cash_paid
			product["sales_units_sold"] = int(product.get("sales_units_sold", 0)) + units
			product["gross_revenue"] = int(product.get("gross_revenue", 0)) + gross
			product["net_revenue"] = int(product.get("net_revenue", 0)) + net
			product["sales_days_remaining"] = maxi(0, int(product.get("sales_days_remaining", 0)) - 1)
			if int(product.get("sales_days_remaining", 0)) == 0:
				product["stage"] = "sales_ended"
			revenue += net
			products[index] = product
			changed = true
	if changed:
		updated["franchise_products"] = products
	return {"project": updated, "revenue": revenue, "changed": changed}


static func get_franchise_summary(project: Dictionary) -> Dictionary:
	var products: Array = project.get("franchise_products", [])
	var dlc_count := 0
	var total_revenue := int(project.get("sales_net_revenue", 0))
	var total_costs := int(project.get("franchise_development_costs", 0))
	for product in products:
		if str(product.get("product_type", "")) == "dlc":
			dlc_count += 1
		total_revenue += int(product.get("net_revenue", 0))
	return {"dlc_count": dlc_count, "product_count": products.size(), "total_revenue": total_revenue, "development_costs": total_costs}


static func _find_option(options: Variant, option_id: String) -> Dictionary:
	if not options is Array:
		return {}
	for option in options:
		if str(option.get("id", "")) == option_id:
			return option.duplicate(true)
	return {}
