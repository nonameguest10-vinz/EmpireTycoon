extends RefCounted
class_name OpportunityService


static func generate_opportunities(
	templates: Array,
	industry_id: String,
	day_number: int,
	reputation: float,
	completed_projects: int,
	existing_opportunities: Array,
	has_active_project: bool
) -> Array:
	var pending_templates: Dictionary = {}
	for value in existing_opportunities:
		if not value is Dictionary:
			continue
		var existing: Dictionary = value
		if str(existing.get("status", "")) == "pending" and int(existing.get("expires_day", 0)) >= day_number:
			pending_templates[str(existing.get("template_id", ""))] = true

	var generated: Array = []
	for value in templates:
		if not value is Dictionary:
			continue
		var template: Dictionary = value
		var template_id := str(template.get("id", ""))
		if template_id.is_empty() or pending_templates.has(template_id):
			continue
		var industries: Variant = template.get("industries", [])
		if not industries is Array or not industries.has(industry_id):
			continue
		if reputation < float(template.get("minimum_reputation", 0.0)):
			continue
		if completed_projects < int(template.get("minimum_completed_projects", 0)):
			continue
		if bool(template.get("requires_no_active_project", false)) and has_active_project:
			continue

		var opportunity := template.duplicate(true)
		opportunity["opportunity_id"] = "OPP-%s-%03d" % [template_id.to_upper(), maxi(1, day_number)]
		opportunity["template_id"] = template_id
		opportunity["created_day"] = maxi(1, day_number)
		opportunity["expires_day"] = maxi(1, day_number) + maxi(1, int(template.get("duration_days", 5)))
		opportunity["status"] = "pending"
		generated.append(opportunity)
	return generated


static func get_pending_opportunities(opportunities: Array, current_day: int) -> Array:
	var result: Array = []
	for value in opportunities:
		if not value is Dictionary:
			continue
		var opportunity: Dictionary = value
		if str(opportunity.get("status", "")) != "pending":
			continue
		if int(opportunity.get("expires_day", 0)) < current_day:
			continue
		result.append(opportunity.duplicate(true))
	return result


static func find_opportunity(opportunities: Array, opportunity_id: String) -> Dictionary:
	for value in opportunities:
		if not value is Dictionary:
			continue
		var opportunity: Dictionary = value
		if str(opportunity.get("opportunity_id", "")) == opportunity_id:
			return opportunity.duplicate(true)
	return {}
