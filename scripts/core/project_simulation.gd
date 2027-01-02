extends RefCounted
class_name ProjectSimulation

const GameDevelopmentSimulation = preload("res://scripts/core/game_development_simulation.gd")
const SoftwareHouseSimulation = preload("res://scripts/core/software_house_simulation.gd")
const AIAndAutomationSimulation = preload("res://scripts/core/ai_automation_simulation.gd")

static func create_project(
	project_id: String,
	company_id: String,
	template: Dictionary,
	project_name: String,
	current_day: int,
	assigned_employee_ids: Array
) -> Dictionary:
	if project_id.strip_edges().is_empty() or company_id.strip_edges().is_empty():
		return {}
	if template.is_empty() or project_name.strip_edges().is_empty():
		return {}
	if int(template.get("duration_days", 0)) <= 0:
		return {}
	if float(template.get("base_daily_progress", 0.0)) <= 0.0:
		return {}
	var required_roles: Variant = template.get("required_roles", [])
	if not required_roles is Array:
		return {}

	var project := {
		"project_id": project_id,
		"company_id": company_id,
		"industry_id": str(template.get("industry_id", "")),
		"template_id": str(template.get("id", "")),
		"name": project_name.strip_edges(),
		"status": "in_progress",
		"created_day": maxi(1, current_day),
		"completed_day": 0,
		"elapsed_days": 0,
		"duration_days": int(template.get("duration_days", 1)),
		"progress": 0.0,
		"quality_score": float(template.get("base_quality", 50.0)),
		"base_quality": float(template.get("base_quality", 50.0)),
		"base_daily_progress": float(template.get("base_daily_progress", 10.0)),
		"setup_cost": int(template.get("setup_cost", 0)),
		"daily_operating_cost": int(template.get("daily_operating_cost", 0)),
		"base_completion_revenue": int(template.get("base_completion_revenue", 0)),
		"revenue_model": str(template.get("revenue_model", "project_revenue")),
		"required_roles": required_roles.duplicate(true),
		"assigned_employee_ids": assigned_employee_ids.duplicate(true),
		"total_operating_costs": 0,
		"completion_revenue": 0
	}
	if str(project.get("industry_id", "")) == "software_house":
		return SoftwareHouseSimulation.initialize_project(project, template)
	if str(project.get("industry_id", "")) == "ai_automation":
		return AIAndAutomationSimulation.initialize_project(project, template)
	return project



static func advance_project(project: Dictionary, employees: Array, day_number: int, market_options: Dictionary = {}) -> Dictionary:
	if str(project.get("industry_id", "")) == "game_dev":
		return GameDevelopmentSimulation.advance_game_project(project, employees, day_number, market_options)
	if str(project.get("industry_id", "")) == "software_house":
		if bool(project.get("maintenance_active", false)):
			return SoftwareHouseSimulation.advance_maintenance(project)
		return SoftwareHouseSimulation.advance_project(project, employees, day_number)
	if str(project.get("industry_id", "")) == "ai_automation":
		return AIAndAutomationSimulation.advance_project(project, employees, day_number)
	var updated := project.duplicate(true)
	if str(updated.get("status", "")) != "in_progress":
		return {"project": updated, "daily_cost": 0, "revenue": 0}

	var assigned_ids: Array = updated.get("assigned_employee_ids", [])
	var assigned_count := 0
	var productivity_total := 0.0
	var experience_total := 0.0
	for employee in employees:
		if assigned_ids.has(str(employee.get("id", ""))):
			assigned_count += 1
			productivity_total += maxf(0.5, float(employee.get("productivity", 1.0)))
			experience_total += maxf(0.0, float(employee.get("experience_years", 0)))

	var speed_multiplier := 0.85
	var quality_score := float(updated.get("base_quality", 50.0))
	if assigned_count > 0:
		var average_productivity := productivity_total / float(assigned_count)
		var average_experience := experience_total / float(assigned_count)
		speed_multiplier = clampf(0.95 + (average_productivity - 1.0) * 0.45 + minf(average_experience, 5.0) * 0.025, 0.85, 1.35)
		quality_score += (average_productivity - 1.0) * 18.0 + minf(average_experience, 8.0) * 1.8
	updated["quality_score"] = clampf(quality_score, 30.0, 98.0)
	updated["elapsed_days"] = int(updated.get("elapsed_days", 0)) + 1
	updated["progress"] = minf(
		100.0,
		float(updated.get("progress", 0.0)) + float(updated.get("base_daily_progress", 10.0)) * speed_multiplier
	)
	var daily_cost := maxi(0, int(updated.get("daily_operating_cost", 0)))
	updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + daily_cost

	var revenue := 0
	if float(updated.get("progress", 0.0)) >= 100.0:
		updated["status"] = "completed"
		updated["completed_day"] = day_number
		var quality_multiplier := clampf(float(updated.get("quality_score", 50.0)) / 70.0, 0.60, 1.50)
		revenue = int(round(float(updated.get("base_completion_revenue", 0)) * quality_multiplier))
		updated["completion_revenue"] = revenue

	return {
		"project": updated,
		"daily_cost": daily_cost,
		"revenue": revenue
	}
