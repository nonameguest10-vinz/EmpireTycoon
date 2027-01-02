extends SceneTree

const ProjectSimulation = preload("res://scripts/core/project_simulation.gd")
const AIAndAutomationSimulation = preload("res://scripts/core/ai_automation_simulation.gd")
const TEMPLATES_PATH := "res://data/projects/industry_project_templates.json"


func _init() -> void:
	var templates: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEMPLATES_PATH))
	var template: Dictionary = {}
	if templates is Array:
		for item in templates:
			if str(item.get("industry_id", "")) == "ai_automation":
				template = item
	var employees: Array = [
		{"id": "ai_1", "role_id": "ai_engineer", "productivity": 1.2, "experience_years": 4},
		{"id": "automation_1", "role_id": "automation_developer", "productivity": 1.15, "experience_years": 3}
	]
	var checks := not template.is_empty()
	var project := ProjectSimulation.create_project("ai_project_001", "test_company", template, "Invoice Automation", 1, ["ai_1", "automation_1"])
	if project.is_empty() or str(project.get("stage", "")) != "discovery":
		checks = false
	var invalid := AIAndAutomationSimulation.initialize_project({"industry_id":"software_house"}, template)
	if not invalid.is_empty():
		checks = false
	var daily_cost_total := 0
	var implementation_revenue := 0
	for day in range(1, 40):
		var pipeline_result: Dictionary = ProjectSimulation.advance_project(project, employees, day + 1)
		project = pipeline_result.get("project", project)
		daily_cost_total += int(pipeline_result.get("daily_cost", 0))
		implementation_revenue += int(pipeline_result.get("revenue", 0))
		if str(project.get("status", "")) == "completed":
			break
	if str(project.get("stage", "")) != "deployed" or str(project.get("status", "")) != "completed":
		checks = false
	if float(project.get("accuracy_score", 0.0)) < float(project.get("target_accuracy", 0.0)):
		checks = false
	if int(project.get("validation_attempts", 0)) < 2 or not bool(project.get("rework_required", false)):
		checks = false
	if float(project.get("data_readiness_score", 0.0)) < float(project.get("data_readiness_threshold", 0.0)):
		checks = false
	if int(project.get("compute_cost_total", 0)) <= 0 or daily_cost_total <= int(project.get("compute_cost_total", 0)):
		checks = false
	if implementation_revenue != int(project.get("implementation_fee", 0)):
		checks = false
	if not bool(project.get("subscription_active", false)):
		checks = false
	if (project.get("phase_history", []) as Array).size() < 4:
		checks = false
	var subscription_revenue := 0
	for day in range(30):
		var subscription_result: Dictionary = ProjectSimulation.advance_project(project, employees, 50 + day)
		project = subscription_result.get("project", project)
		subscription_revenue += int(subscription_result.get("revenue", 0))
		if int(subscription_result.get("daily_cost", 0)) <= 0:
			checks = false
	if subscription_revenue != int(project.get("subscription_monthly_fee", 0)):
		checks = false
	if int(project.get("subscription_days_until_invoice", 0)) != 30:
		checks = false
	if not checks:
		push_error("AI & Automation pipeline smoke tests failed.")
		quit(1)
		return
	print("AI & Automation tests passed: use-case discovery, data readiness, prototype, accuracy validation, deployment, compute costs, implementation fee, and recurring subscription.")
	quit(0)
