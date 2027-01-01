extends RefCounted
class_name GameDevelopmentSimulation

static func get_design_options(path: String = "res://data/game_development/game_design_options.json") -> Dictionary:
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


static func launch_game_project(project: Dictionary, company_reputation: float, day_number: int) -> Dictionary:
	var updated := project.duplicate(true)
	if str(updated.get("industry_id", "")) != "game_dev":
		return {}
	if str(updated.get("stage", "")) != "ready_to_launch" or not bool(updated.get("qa_completed", false)):
		return {}
	var reputation_multiplier := clampf(0.90 + company_reputation / 250.0, 0.90, 1.30)
	var quality_multiplier := clampf(float(updated.get("quality_score", 50.0)) / 70.0, 0.60, 1.50)
	var revenue := int(round(float(updated.get("base_completion_revenue", 0)) * reputation_multiplier * quality_multiplier))
	updated["status"] = "completed"
	updated["stage"] = "launched"
	updated["completed_day"] = day_number
	updated["launched_day"] = day_number
	updated["launch_revenue"] = revenue
	updated["completion_revenue"] = revenue
	return {"project": updated, "revenue": revenue}


static func _find_option(options: Variant, option_id: String) -> Dictionary:
	if not options is Array:
		return {}
	for option in options:
		if str(option.get("id", "")) == option_id:
			return option.duplicate(true)
	return {}
