extends SceneTree

const ProjectSimulation = preload("res://scripts/core/project_simulation.gd")
const SoftwareHouseSimulation = preload("res://scripts/core/software_house_simulation.gd")
const TEMPLATES_PATH := "res://data/projects/industry_project_templates.json"


func _init() -> void:
	var templates: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEMPLATES_PATH))
	var template: Dictionary = {}
	if templates is Array:
		for item in templates:
			if str(item.get("industry_id", "")) == "software_house":
				template = item
	var employees: Array = [
		{"id": "dev_1", "role_id": "software_developer", "productivity": 1.2, "experience_years": 4},
		{"id": "ux_1", "role_id": "ui_ux_designer", "productivity": 1.1, "experience_years": 3}
	]
	var checks := not template.is_empty()
	var project := ProjectSimulation.create_project("sw_project_001", "test_company", template, "Client Portal", 1, ["dev_1", "ux_1"])
	if project.is_empty() or str(project.get("stage", "")) != "proposal":
		checks = false
	var accepted := SoftwareHouseSimulation.accept_proposal(project)
	if accepted.is_empty() or str(accepted.get("contract_status", "")) != "active":
		checks = false
	if not SoftwareHouseSimulation.accept_proposal(accepted).is_empty():
		checks = false
	var scope := SoftwareHouseSimulation.request_scope_change(accepted, "standard")
	if scope.is_empty() or int(scope.get("days_added", 0)) != 2 or int(scope.get("fee", 0)) != 850000:
		checks = false
	else:
		accepted = scope.get("project", accepted)
	var milestone_revenue := 0
	for day in range(1, 30):
		var result: Dictionary = ProjectSimulation.advance_project(accepted, employees, day + 1)
		accepted = result.get("project", accepted)
		milestone_revenue += int(result.get("revenue", 0))
		if str(accepted.get("stage", "")) == "delivered":
			break
	if str(accepted.get("stage", "")) != "delivered":
		checks = false
	if milestone_revenue <= 0 or (accepted.get("milestones_paid", []) as Array).size() != 3:
		checks = false
	var delivery := SoftwareHouseSimulation.accept_delivery(accepted)
	if delivery.is_empty() or str(delivery.get("contract_status", "")) != "accepted":
		checks = false
	if not bool(delivery.get("maintenance_active", false)):
		checks = false
	var maintenance_revenue := 0
	for day in range(30):
		var maintenance: Dictionary = ProjectSimulation.advance_project(delivery, employees, 40 + day)
		delivery = maintenance.get("project", delivery)
		maintenance_revenue += int(maintenance.get("revenue", 0))
		if int(maintenance.get("daily_cost", 0)) <= 0:
			checks = false
	if maintenance_revenue != int(delivery.get("maintenance_monthly_fee", 0)):
		checks = false
	if int(delivery.get("maintenance_days_until_invoice", 0)) != 30:
		checks = false
	if not SoftwareHouseSimulation.request_scope_change(delivery, "minor").is_empty():
		checks = false
	var late_template: Dictionary = template.duplicate(true)
	late_template["deadline_days"] = 1
	late_template["base_daily_progress"] = 1.0
	var late_project := ProjectSimulation.create_project("sw_project_late", "test_company", late_template, "Delayed Client Work", 1, [])
	late_project = SoftwareHouseSimulation.accept_proposal(late_project)
	var late_result: Dictionary = ProjectSimulation.advance_project(late_project, [], 2)
	var delayed: Dictionary = late_result.get("project", late_project)
	if int(delayed.get("contract_penalties", 0)) <= 0 or int(late_result.get("daily_cost", 0)) <= int(delayed.get("daily_operating_cost", 0)):
		checks = false
	if not checks:
		push_error("Software House contract lifecycle smoke tests failed.")
		quit(1)
		return
	print("Software House tests passed: proposal, contract acceptance, scope changes, milestone billing, deadline-aware delivery, client acceptance, and recurring maintenance.")
	quit(0)
