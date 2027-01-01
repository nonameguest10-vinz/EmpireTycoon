extends RefCounted
class_name EconomySimulation

# The first economy model is intentionally transparent and deterministic.
# Balance values are placeholders and should be tuned after device playtesting.

static func calculate_day(
	business_type: String,
	day_number: int,
	location_demand: float,
	base_revenue: int,
	base_operating_costs: int,
	daily_rent: int,
	employee_salary_costs: int,
	staff_productivity_multiplier: float
) -> Dictionary:
	if business_type != "restaurant":
		var fallback_costs := daily_rent + employee_salary_costs
		return {
			"revenue": 0,
			"operating_costs": base_operating_costs + employee_salary_costs,
			"rent": daily_rent,
			"salary_costs": employee_salary_costs,
			"costs": base_operating_costs + fallback_costs,
			"profit": -(base_operating_costs + fallback_costs)
		}

	var demand_cycle := 0.90 + float(day_number % 5) * 0.05
	var safe_demand := clampf(location_demand, 0.60, 1.80)
	var safe_productivity := clampf(staff_productivity_multiplier, 1.0, 1.5)
	var revenue := int(round(float(base_revenue) * safe_demand * demand_cycle * safe_productivity))
	var operating_costs := base_operating_costs + employee_salary_costs
	var total_costs := operating_costs + daily_rent
	return {
		"revenue": revenue,
		"operating_costs": operating_costs,
		"rent": daily_rent,
		"salary_costs": employee_salary_costs,
		"costs": total_costs,
		"profit": revenue - total_costs
	}
