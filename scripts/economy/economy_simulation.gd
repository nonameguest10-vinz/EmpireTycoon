extends RefCounted
class_name EconomySimulation

# A small deterministic model for the first playable slice.
# These values are placeholders and will be balanced through playtesting.

static func calculate_day(business_type: String, day_number: int) -> Dictionary:
	var base_revenue := 0
	var base_costs := 0

	match business_type:
		"restaurant":
			base_revenue = 1_250_000
			base_costs = 650_000
		"game_studio":
			base_revenue = 0
			base_costs = 400_000
		"advertising_agency":
			base_revenue = 900_000
			base_costs = 450_000
		_:
			return {
				"revenue": 0,
				"costs": 0,
				"profit": 0
			}

	# A gentle five-day demand cycle makes daily results feel less static.
	var demand_multiplier := 0.90 + float(day_number % 5) * 0.05
	var revenue := int(round(float(base_revenue) * demand_multiplier))
	var costs := base_costs
	return {
		"revenue": revenue,
		"costs": costs,
		"profit": revenue - costs
	}
