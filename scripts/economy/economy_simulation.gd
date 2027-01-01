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
	daily_rent: int
) -> Dictionary:
	if business_type != "restaurant":
		return {
			"revenue": 0,
			"operating_costs": 0,
			"rent": daily_rent,
			"costs": daily_rent,
			"profit": -daily_rent
		}

	var demand_cycle := 0.90 + float(day_number % 5) * 0.05
	var safe_demand := clampf(location_demand, 0.60, 1.80)
	var revenue := int(round(float(base_revenue) * safe_demand * demand_cycle))
	var total_costs := base_operating_costs + daily_rent
	return {
		"revenue": revenue,
		"operating_costs": base_operating_costs,
		"rent": daily_rent,
		"costs": total_costs,
		"profit": revenue - total_costs
	}
