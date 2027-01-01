extends RefCounted
class_name IndustryCatalog

const STARTING_INDUSTRIES_PATH := "res://data/industries/starting_industries.json"


static func load_starting_industries(path: String = STARTING_INDUSTRIES_PATH) -> Array:
	if not FileAccess.file_exists(path):
		push_warning("Starting industry catalog was not found: %s" % path)
		return []

	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Array:
		push_warning("Starting industry catalog must contain a JSON array.")
		return []

	return parsed.duplicate(true)


static func get_industry(catalog: Array, industry_id: String) -> Dictionary:
	for entry in catalog:
		if entry is Dictionary and str(entry.get("id", "")) == industry_id:
			return entry.duplicate(true)
	return {}


static func validate_catalog(catalog: Array) -> Array:
	var errors: Array = []
	if catalog.is_empty():
		errors.append("Starting industry catalog is empty.")
		return errors

	var seen_ids: Dictionary = {}
	for index in range(catalog.size()):
		var entry: Variant = catalog[index]
		if not entry is Dictionary:
			errors.append("Industry entry %d must be an object." % index)
			continue

		var industry_id := str(entry.get("id", "")).strip_edges()
		if industry_id.is_empty():
			errors.append("Industry entry %d has no id." % index)
		elif seen_ids.has(industry_id):
			errors.append("Duplicate industry id: %s." % industry_id)
		else:
			seen_ids[industry_id] = true

		for required_key in ["name", "description", "office_type", "starter_project_template"]:
			if str(entry.get(required_key, "")).strip_edges().is_empty():
				errors.append("Industry '%s' is missing '%s'." % [industry_id, required_key])

		if int(entry.get("starting_cash", 0)) <= 0:
			errors.append("Industry '%s' must have positive starting_cash." % industry_id)

		var roles: Variant = entry.get("available_roles", null)
		if not roles is Array or roles.is_empty():
			errors.append("Industry '%s' must define available_roles." % industry_id)

		var revenue_streams: Variant = entry.get("revenue_streams", null)
		if not revenue_streams is Array or revenue_streams.is_empty():
			errors.append("Industry '%s' must define revenue_streams." % industry_id)

	return errors
