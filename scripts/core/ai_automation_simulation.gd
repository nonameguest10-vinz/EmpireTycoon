extends RefCounted
class_name AIAndAutomationSimulation

const PIPELINE := ["discovery", "data_readiness", "prototype", "validation", "deployment"]

static func initialize_project(project: Dictionary, template: Dictionary) -> Dictionary:
	if str(project.get("industry_id", "")) != "ai_automation":
		return {}
	var updated := project.duplicate(true)
	updated["stage"] = "discovery"
	updated["use_case_name"] = str(template.get("use_case_name", "Business Process Automation"))
	updated["use_case_description"] = str(template.get("use_case_description", "Automate a repetitive business workflow with measurable quality and time savings."))
	updated["data_readiness_score"] = float(template.get("data_readiness_score", 58.0))
	updated["data_readiness_threshold"] = float(template.get("data_readiness_threshold", 65.0))
	updated["target_accuracy"] = float(template.get("target_accuracy", 82.0))
	updated["accuracy_score"] = 0.0
	updated["adoption_score"] = 0.0
	updated["phase_days_remaining"] = int(template.get("discovery_days", 2))
	updated["phase_history"] = []
	updated["prototype_iterations"] = 0
	updated["validation_attempts"] = 0
	updated["compute_cost_per_day"] = int(template.get("compute_cost_per_day", 95000))
	updated["compute_cost_total"] = 0
	updated["deployment_cost"] = int(template.get("deployment_cost", 850000))
	updated["implementation_fee"] = int(template.get("implementation_fee", 12500000))
	updated["subscription_monthly_fee"] = int(template.get("subscription_monthly_fee", 650000))
	updated["subscription_active"] = false
	updated["subscription_days_until_invoice"] = 30
	updated["subscription_revenue"] = 0
	updated["deployment_day"] = 0
	updated["rework_required"] = false
	updated["status"] = "in_progress"
	return updated


static func advance_project(project: Dictionary, employees: Array, day_number: int) -> Dictionary:
	var updated := project.duplicate(true)
	if str(updated.get("industry_id", "")) != "ai_automation":
		return {"project": updated, "daily_cost": 0, "revenue": 0}
	if bool(updated.get("subscription_active", false)) and str(updated.get("status", "")) == "completed":
		return advance_subscription(updated)
	if str(updated.get("status", "")) != "in_progress":
		return {"project": updated, "daily_cost": 0, "revenue": 0}
	var assigned_ids: Array = updated.get("assigned_employee_ids", [])
	var productivity := 0.0
	var experience := 0.0
	var count := 0
	for employee in employees:
		if assigned_ids.has(str(employee.get("id", ""))):
			count += 1
			productivity += float(employee.get("productivity", 1.0))
			experience += float(employee.get("experience_years", 0))
	var skill := 1.0
	if count > 0:
		skill = clampf((productivity / count) * 0.7 + (1.0 + minf(experience / count, 8.0) * 0.04) * 0.3, 0.75, 1.35)
	var daily_cost := maxi(0, int(updated.get("daily_operating_cost", 0)))
	var compute_cost := maxi(0, int(updated.get("compute_cost_per_day", 0)))
	var total_daily_cost := daily_cost + compute_cost
	updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + total_daily_cost
	updated["compute_cost_total"] = int(updated.get("compute_cost_total", 0)) + compute_cost
	updated["elapsed_days"] = int(updated.get("elapsed_days", 0)) + 1
	updated["progress"] = minf(100.0, float(updated.get("progress", 0.0)) + float(updated.get("base_daily_progress", 10.0)) * skill)
	var stage := str(updated.get("stage", "discovery"))
	var revenue := 0
	updated["phase_days_remaining"] = int(updated.get("phase_days_remaining", 1)) - 1
	match stage:
		"discovery":
			updated["data_readiness_score"] = minf(100.0, float(updated.get("data_readiness_score", 50.0)) + 4.0 * skill)
			if int(updated["phase_days_remaining"]) <= 0:
				_advance_phase(updated, "data_readiness", 2)
		"data_readiness":
			updated["data_readiness_score"] = minf(100.0, float(updated.get("data_readiness_score", 50.0)) + 6.0 * skill)
			if int(updated["phase_days_remaining"]) <= 0:
				if float(updated.get("data_readiness_score", 0.0)) < float(updated.get("data_readiness_threshold", 65.0)):
					updated["data_readiness_score"] = minf(100.0, float(updated["data_readiness_score"]) + 12.0)
				_advance_phase(updated, "prototype", 4)
		"prototype":
			updated["prototype_iterations"] = int(updated.get("prototype_iterations", 0)) + 1
			updated["quality_score"] = clampf(float(updated.get("quality_score", 60.0)) + 1.2 * skill, 30.0, 100.0)
			if int(updated["phase_days_remaining"]) <= 0:
				_advance_phase(updated, "validation", 2)
		"validation":
			if int(updated["phase_days_remaining"]) <= 0:
				updated["validation_attempts"] = int(updated.get("validation_attempts", 0)) + 1
				var accuracy := clampf(float(updated.get("quality_score", 60.0)) * 0.72 + float(updated.get("data_readiness_score", 50.0)) * 0.28 + (skill - 1.0) * 8.0, 35.0, 99.0)
				updated["accuracy_score"] = accuracy
				updated["adoption_score"] = clampf(accuracy * 0.65 + float(updated.get("data_readiness_score", 50.0)) * 0.35, 0.0, 100.0)
				if accuracy < float(updated.get("target_accuracy", 82.0)) and int(updated.get("validation_attempts", 0)) < 3:
					updated["rework_required"] = true
					updated["prototype_iterations"] = int(updated.get("prototype_iterations", 0)) + 1
					updated["quality_score"] = minf(100.0, float(updated.get("quality_score", 60.0)) + 5.0)
					_advance_phase(updated, "validation", 2)
				else:
					_advance_phase(updated, "deployment", 2)
		"deployment":
			if int(updated["phase_days_remaining"]) <= 0:
				var deployment_cost := maxi(0, int(updated.get("deployment_cost", 0)))
				total_daily_cost += deployment_cost
				updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + deployment_cost
				updated["status"] = "completed"
				updated["stage"] = "deployed"
				updated["completed_day"] = day_number
				updated["deployment_day"] = day_number
				updated["subscription_active"] = true
				updated["completion_revenue"] = maxi(0, int(updated.get("implementation_fee", 0)))
				revenue += int(updated["completion_revenue"])
				updated["subscription_days_until_invoice"] = 30
	return {"project": updated, "daily_cost": total_daily_cost, "revenue": revenue}


static func advance_subscription(project: Dictionary) -> Dictionary:
	var updated := project.duplicate(true)
	var compute_cost := maxi(0, int(updated.get("compute_cost_per_day", 0)))
	var support_cost := maxi(0, int(updated.get("daily_operating_cost", 0)))
	var daily_cost := compute_cost + support_cost
	updated["compute_cost_total"] = int(updated.get("compute_cost_total", 0)) + compute_cost
	updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + daily_cost
	updated["subscription_days_until_invoice"] = int(updated.get("subscription_days_until_invoice", 30)) - 1
	var revenue := 0
	if int(updated["subscription_days_until_invoice"]) <= 0:
		revenue = maxi(0, int(updated.get("subscription_monthly_fee", 0)))
		updated["subscription_revenue"] = int(updated.get("subscription_revenue", 0)) + revenue
		updated["subscription_days_until_invoice"] = 30
	return {"project": updated, "daily_cost": daily_cost, "revenue": revenue}


static func _advance_phase(project: Dictionary, next_stage: String, days: int) -> void:
	var history: Array = project.get("phase_history", [])
	history.append({"stage": str(project.get("stage", "")), "completed_day": int(project.get("elapsed_days", 0))})
	project["phase_history"] = history
	project["stage"] = next_stage
	project["phase_days_remaining"] = days
