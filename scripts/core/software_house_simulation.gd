extends RefCounted
class_name SoftwareHouseSimulation

static func initialize_project(project: Dictionary, template: Dictionary) -> Dictionary:
	if str(project.get("industry_id", "")) != "software_house":
		return {}
	var updated := project.duplicate(true)
	var contract_value := maxi(1000000, int(template.get("contract_value", project.get("base_completion_revenue", 0))))
	updated["stage"] = "proposal"
	updated["client_name"] = str(template.get("sample_client_name", "Nova Business Client"))
	updated["client_brief"] = str(template.get("client_brief", "Deliver a reliable client application against an agreed scope and acceptance checklist."))
	updated["contract_value"] = contract_value
	updated["contract_status"] = "proposal_pending"
	updated["contract_deadline_days"] = int(template.get("deadline_days", int(project.get("duration_days", 7)) + 4))
	updated["contract_days_elapsed"] = 0
	updated["contract_days_remaining"] = int(updated["contract_deadline_days"])
	updated["acceptance_threshold"] = float(template.get("acceptance_threshold", 70.0))
	updated["milestone_payments"] = template.get("milestone_payments", [0.30, 0.40, 0.30]).duplicate(true)
	updated["milestones_paid"] = []
	updated["client_scope_changes"] = 0
	updated["scope_change_costs"] = 0
	updated["delivery_quality_score"] = 0.0
	updated["client_satisfaction"] = 50.0
	updated["maintenance_active"] = false
	updated["maintenance_days_elapsed"] = 0
	updated["maintenance_monthly_fee"] = int(template.get("maintenance_monthly_fee", 450000))
	updated["maintenance_cost_per_day"] = int(template.get("maintenance_cost_per_day", 65000))
	updated["maintenance_days_until_invoice"] = 30
	updated["maintenance_revenue"] = 0
	updated["contract_penalties"] = 0
	updated["contract_revenue_received"] = 0
	return updated


static func accept_proposal(project: Dictionary) -> Dictionary:
	if str(project.get("industry_id", "")) != "software_house" or str(project.get("stage", "")) != "proposal":
		return {}
	var updated := project.duplicate(true)
	updated["stage"] = "development"
	updated["status"] = "in_progress"
	updated["contract_status"] = "active"
	updated["contract_accepted_day"] = int(updated.get("created_day", 1))
	return updated


static func request_scope_change(project: Dictionary, change_id: String) -> Dictionary:
	if str(project.get("industry_id", "")) != "software_house" or str(project.get("contract_status", "")) != "active":
		return {}
	var changes := {
		"minor": {"fee": 350000, "days": 1, "quality": 1.0},
		"standard": {"fee": 850000, "days": 2, "quality": 2.0},
		"major": {"fee": 1800000, "days": 4, "quality": 3.0}
	}
	if not changes.has(change_id):
		return {}
	var option: Dictionary = changes[change_id]
	var updated := project.duplicate(true)
	updated["contract_value"] = int(updated.get("contract_value", 0)) + int(option["fee"])
	updated["duration_days"] = int(updated.get("duration_days", 1)) + int(option["days"])
	updated["contract_deadline_days"] = int(updated.get("contract_deadline_days", 1)) + int(option["days"])
	updated["contract_days_remaining"] = int(updated.get("contract_days_remaining", 0)) + int(option["days"])
	updated["quality_score"] = clampf(float(updated.get("quality_score", 50.0)) + float(option["quality"]), 30.0, 100.0)
	updated["client_scope_changes"] = int(updated.get("client_scope_changes", 0)) + 1
	updated["scope_change_costs"] = int(updated.get("scope_change_costs", 0)) + int(option["fee"])
	updated["base_completion_revenue"] = int(updated.get("contract_value", 0))
	return {"project": updated, "fee": int(option["fee"]), "days_added": int(option["days"])}


static func advance_project(project: Dictionary, employees: Array, day_number: int) -> Dictionary:
	var updated := project.duplicate(true)
	var stage := str(updated.get("stage", ""))
	if str(updated.get("industry_id", "")) != "software_house" or str(updated.get("contract_status", "")) != "active" or stage != "development":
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
	var speed := 0.85
	var quality := float(updated.get("base_quality", 60.0))
	if count > 0:
		speed = clampf(0.95 + ((productivity / count) - 1.0) * 0.4 + minf(experience / count, 6.0) * 0.025, 0.75, 1.4)
		quality += ((productivity / count) - 1.0) * 16.0 + minf(experience / count, 8.0) * 1.6
	updated["quality_score"] = clampf(quality, 30.0, 98.0)
	updated["elapsed_days"] = int(updated.get("elapsed_days", 0)) + 1
	updated["contract_days_elapsed"] = int(updated.get("contract_days_elapsed", 0)) + 1
	updated["contract_days_remaining"] = maxi(0, int(updated.get("contract_days_remaining", 0)) - 1)
	updated["progress"] = minf(100.0, float(updated.get("progress", 0.0)) + float(updated.get("base_daily_progress", 10.0)) * speed)
	var daily_cost := maxi(0, int(updated.get("daily_operating_cost", 0)))
	updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + daily_cost
	var payments: Array = updated.get("milestone_payments", [0.30, 0.40, 0.30])
	var paid: Array = updated.get("milestones_paid", [])
	var revenue := 0
	var milestone_thresholds := [35.0, 70.0, 100.0]
	for i in range(mini(payments.size(), milestone_thresholds.size())):
		if float(updated["progress"]) >= float(milestone_thresholds[i]) and not paid.has(i):
			var payment := int(round(float(updated.get("contract_value", 0)) * float(payments[i])))
			revenue += payment
			paid.append(i)
	updated["milestones_paid"] = paid
	updated["contract_revenue_received"] = int(updated.get("contract_revenue_received", 0)) + revenue
	if int(updated.get("contract_days_remaining", 0)) == 0 and float(updated.get("progress", 0.0)) < 100.0:
		var penalty := int(round(float(updated.get("contract_value", 0)) * 0.05))
		updated["contract_penalties"] = int(updated.get("contract_penalties", 0)) + penalty
		daily_cost += penalty
		updated["total_operating_costs"] = int(updated.get("total_operating_costs", 0)) + penalty
		updated["contract_deadline_days"] = int(updated.get("contract_deadline_days", 0)) + 3
		updated["contract_days_remaining"] = 3
	if float(updated.get("progress", 0.0)) >= 100.0:
		updated["stage"] = "delivered"
		updated["delivery_quality_score"] = float(updated.get("quality_score", 50.0))
		var satisfaction := clampf(float(updated["delivery_quality_score"]) * 0.75 + 25.0 - float(updated.get("contract_penalties", 0)) / maxf(1.0, float(updated.get("contract_value", 1))) * 100.0, 0.0, 100.0)
		updated["client_satisfaction"] = satisfaction
		updated["contract_status"] = "awaiting_acceptance"
		updated["status"] = "in_progress"
	return {"project": updated, "daily_cost": daily_cost, "revenue": revenue}


static func accept_delivery(project: Dictionary) -> Dictionary:
	if str(project.get("industry_id", "")) != "software_house" or str(project.get("stage", "")) != "delivered":
		return {}
	var updated := project.duplicate(true)
	if float(updated.get("delivery_quality_score", 0.0)) < float(updated.get("acceptance_threshold", 70.0)):
		return {}
	updated["stage"] = "completed"
	updated["status"] = "completed"
	updated["contract_status"] = "accepted"
	updated["completed_day"] = int(updated.get("completed_day", 0))
	updated["maintenance_active"] = true
	updated["completion_revenue"] = maxi(0, int(updated.get("contract_value", 0)) - int(updated.get("contract_revenue_received", 0)) - int(updated.get("contract_penalties", 0)))
	updated["contract_revenue_received"] = int(updated.get("contract_revenue_received", 0)) + int(updated["completion_revenue"])
	return updated


static func advance_maintenance(project: Dictionary) -> Dictionary:
	var updated := project.duplicate(true)
	if str(updated.get("industry_id", "")) != "software_house" or not bool(updated.get("maintenance_active", false)):
		return {"project": updated, "daily_cost": 0, "revenue": 0}
	var cost := maxi(0, int(updated.get("maintenance_cost_per_day", 0)))
	updated["maintenance_days_elapsed"] = int(updated.get("maintenance_days_elapsed", 0)) + 1
	updated["maintenance_days_until_invoice"] = int(updated.get("maintenance_days_until_invoice", 30)) - 1
	var revenue := 0
	if int(updated["maintenance_days_until_invoice"]) <= 0:
		revenue = maxi(0, int(updated.get("maintenance_monthly_fee", 0)))
		updated["maintenance_revenue"] = int(updated.get("maintenance_revenue", 0)) + revenue
		updated["maintenance_days_until_invoice"] = 30
	return {"project": updated, "daily_cost": cost, "revenue": revenue}
