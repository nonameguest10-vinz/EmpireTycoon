extends RefCounted
class_name CompanyModel

const SCHEMA_VERSION := 1


static func create_startup(
	company_id: String,
	company_name: String,
	industry: Dictionary,
	founder_character_id: String,
	founding_day: int = 1
) -> Dictionary:
	if company_id.strip_edges().is_empty():
		return {}
	if company_name.strip_edges().is_empty():
		return {}
	if industry.is_empty() or str(industry.get("id", "")).is_empty():
		return {}
	if founder_character_id.strip_edges().is_empty():
		return {}

	return {
		"schema_version": SCHEMA_VERSION,
		"company_id": company_id,
		"name": company_name.strip_edges(),
		"industry_id": str(industry.get("id", "")),
		"status": "active",
		"founded_day": maxi(1, founding_day),
		"cash": maxi(0, int(industry.get("starting_cash", 0))),
		"reputation": 5.0,
		"valuation": 0,
		"employee_ids": [],
		"project_ids": [],
		"property_ids": [],
		"ownership": [
			{
				"owner_type": "character",
				"owner_id": founder_character_id,
				"share_percent": 100.0
			}
		],
		"management_appointments": [
			{
				"character_id": founder_character_id,
				"role": "founder_ceo",
				"authority": "full_company"
			}
		]
	}


static func validate_company(company: Dictionary) -> Array:
	var errors: Array = []
	for required_key in ["company_id", "name", "industry_id", "status"]:
		if str(company.get(required_key, "")).strip_edges().is_empty():
			errors.append("Company is missing '%s'." % required_key)

	if int(company.get("cash", -1)) < 0:
		errors.append("Company cash must not be negative.")

	var ownership: Variant = company.get("ownership", null)
	if not ownership is Array or ownership.is_empty():
		errors.append("Company must have at least one ownership record.")
	else:
		var total_shares := 0.0
		for owner in ownership:
			if owner is Dictionary:
				total_shares += maxf(0.0, float(owner.get("share_percent", 0.0)))
		if absf(total_shares - 100.0) > 0.01:
			errors.append("Company ownership must total 100 percent.")

	for collection_key in ["employee_ids", "project_ids", "property_ids", "management_appointments"]:
		if not company.get(collection_key, null) is Array:
			errors.append("Company '%s' must be an array." % collection_key)

	return errors
