extends RefCounted
class_name CareerProgression


const CAREER_TIERS := [
	{
		"id": "beginner",
		"name": "Beginner",
		"min_revenue": 0,
		"min_reputation": 0.0,
		"min_employees": 0,
		"min_completed_projects": 0,
		"description": "You are preparing your first company for the market."
	},
	{
		"id": "small_entrepreneur",
		"name": "Small Entrepreneur",
		"min_revenue": 3000000,
		"min_reputation": 5.0,
		"min_employees": 1,
		"min_completed_projects": 1,
		"description": "Your startup has completed its first commercial milestone."
	},
	{
		"id": "established_owner",
		"name": "Established Owner",
		"min_revenue": 10000000,
		"min_reputation": 15.0,
		"min_employees": 2,
		"min_completed_projects": 2,
		"description": "Your company has repeatable delivery and a growing team."
	},
	{
		"id": "business_executive",
		"name": "Business Executive",
		"min_revenue": 30000000,
		"min_reputation": 30.0,
		"min_employees": 3,
		"min_completed_projects": 3,
		"description": "You are leading a sizeable company with multiple successful deliveries."
	},
	{
		"id": "business_tycoon",
		"name": "Business Tycoon",
		"min_revenue": 80000000,
		"min_reputation": 50.0,
		"min_employees": 5,
		"min_completed_projects": 5,
		"description": "Your operation has meaningful scale and market trust."
	},
	{
		"id": "industrial_magnate",
		"name": "Industrial Magnate",
		"min_revenue": 200000000,
		"min_reputation": 70.0,
		"min_employees": 10,
		"min_completed_projects": 8,
		"description": "You are building a major multi-business operation."
	},
	{
		"id": "conglomerate_owner",
		"name": "Conglomerate Owner",
		"min_revenue": 500000000,
		"min_reputation": 85.0,
		"min_employees": 20,
		"min_completed_projects": 12,
		"description": "Your business group has reached conglomerate scale."
	}
]


static func get_profile(
	lifetime_revenue: int,
	reputation: float,
	employee_count: int,
	completed_project_count: int
) -> Dictionary:
	var safe_revenue := maxi(0, lifetime_revenue)
	var safe_reputation := clampf(reputation, 0.0, 100.0)
	var safe_employees := maxi(0, employee_count)
	var safe_projects := maxi(0, completed_project_count)
	var current_index := 0
	for index in range(CAREER_TIERS.size()):
		if _meets_tier(CAREER_TIERS[index], safe_revenue, safe_reputation, safe_employees, safe_projects):
			current_index = index

	var current_tier: Dictionary = CAREER_TIERS[current_index].duplicate(true)
	var next_tier: Dictionary = {}
	var progress := 1.0
	var requirements: Array = []
	if current_index + 1 < CAREER_TIERS.size():
		next_tier = CAREER_TIERS[current_index + 1].duplicate(true)
		var revenue_target := int(next_tier.get("min_revenue", 0))
		var reputation_target := float(next_tier.get("min_reputation", 0.0))
		var employee_target := int(next_tier.get("min_employees", 0))
		var project_target := int(next_tier.get("min_completed_projects", 0))
		var factors := [
			_minimum_ratio(safe_revenue, revenue_target),
			_minimum_ratio(safe_reputation, reputation_target),
			_minimum_ratio(safe_employees, employee_target),
			_minimum_ratio(safe_projects, project_target)
		]
		var total := 0.0
		for factor in factors:
			total += float(factor)
		progress = clampf(total / float(factors.size()), 0.0, 1.0)
		requirements = [
			{"label": "Lifetime revenue", "current": safe_revenue, "target": revenue_target, "met": safe_revenue >= revenue_target},
			{"label": "Company reputation", "current": int(round(safe_reputation)), "target": int(round(reputation_target)), "met": safe_reputation >= reputation_target},
			{"label": "Active employees", "current": safe_employees, "target": employee_target, "met": safe_employees >= employee_target},
			{"label": "Completed projects", "current": safe_projects, "target": project_target, "met": safe_projects >= project_target}
		]
	return {
		"current_tier": current_tier,
		"next_tier": next_tier,
		"tier_index": current_index,
		"tier_count": CAREER_TIERS.size(),
		"progress_to_next": progress,
		"requirements": requirements
	}


static func _meets_tier(
	tier: Dictionary,
	revenue: int,
	reputation: float,
	employees: int,
	completed_projects: int
) -> bool:
	return (
		revenue >= int(tier.get("min_revenue", 0))
		and reputation >= float(tier.get("min_reputation", 0.0))
		and employees >= int(tier.get("min_employees", 0))
		and completed_projects >= int(tier.get("min_completed_projects", 0))
	)


static func _minimum_ratio(current: float, target: float) -> float:
	if target <= 0.0:
		return 1.0
	return clampf(current / target, 0.0, 1.0)
