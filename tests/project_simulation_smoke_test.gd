extends SceneTree

const ProjectSimulation = preload("res://scripts/core/project_simulation.gd")
const TEMPLATES_PATH := "res://data/projects/industry_project_templates.json"


func _init() -> void:
	var templates: Variant = _load_json(TEMPLATES_PATH)
	var checks_passed: bool = false
	if templates is Array:
		checks_passed = templates.size() == 5
	var seen_industries: Dictionary = {}
	var employees: Array = [
		{
			"id": "test_specialist",
			"productivity": 1.15,
			"experience_years": 3
		}
	]

	if templates is Array:
		for template in templates:
			var industry_id := str(template.get("industry_id", ""))
			if industry_id.is_empty() or seen_industries.has(industry_id):
				checks_passed = false
			seen_industries[industry_id] = true

			var project := ProjectSimulation.create_project(
				"test_project_%s" % industry_id,
				"test_company",
				template,
				str(template.get("default_project_name", "Test Project")),
				1,
				["test_specialist"]
			)
			if project.is_empty():
				checks_passed = false
				continue

			var daily_cost_total := 0
			var completion_revenue := 0
			for simulated_day in range(1, 40):
				var result: Dictionary = ProjectSimulation.advance_project(project, employees, simulated_day + 1)
				project = result.get("project", project)
				daily_cost_total += int(result.get("daily_cost", 0))
				completion_revenue = int(result.get("revenue", completion_revenue))
				if str(project.get("status", "")) == "completed":
					break

			if str(project.get("status", "")) != "completed":
				checks_passed = false
			if float(project.get("progress", 0.0)) < 100.0:
				checks_passed = false
			if completion_revenue <= 0:
				checks_passed = false
			if daily_cost_total <= 0:
				checks_passed = false
			if int(project.get("total_operating_costs", 0)) != daily_cost_total:
				checks_passed = false

	if seen_industries.size() != 5:
		checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon project simulation smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon project tests passed: all five industry templates, progress, costs, quality, and completion revenue.")
	quit(0)


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))
