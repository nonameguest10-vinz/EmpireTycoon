extends Node

signal state_changed

const Economy = preload("res://scripts/economy/economy_simulation.gd")
const Save = preload("res://scripts/save/save_manager.gd")

const PROPERTY_DATA_PATH := "res://data/properties/nova_city_properties.json"
const BUSINESS_DATA_PATH := "res://data/businesses/restaurant_basic.json"
const EMPLOYEE_DATA_PATH := "res://data/employees/starter_candidates.json"
const STARTING_CASH := 25000000
const RESTAURANT_STARTUP_COST := 4500000

var player_name: String = "Alex"
var player_gender: String = "Not set"
var current_day: int = 1
var cash: int = STARTING_CASH

var property_catalog: Array = []
var restaurant_definition: Dictionary = {}
var employee_catalog: Array = []
var available_candidate_ids: Array = []
var hired_employees: Array = []
var rented_property_id: String = ""

var business_active: bool = false
var business_name: String = ""
var business_type: String = ""

var business_base_daily_revenue: int = 1350000
var business_base_daily_costs: int = 600000
var business_location_demand: float = 1.0

var lifetime_revenue: int = 0
var lifetime_costs: int = 0
var business_days_operated: int = 0
var business_reputation: float = 5.0

var last_daily_revenue: int = 0
var last_daily_costs: int = 0
var last_daily_rent: int = 0
var last_daily_salary_cost: int = 0
var last_daily_profit: int = 0


func _ready() -> void:
	_load_catalogs()
	_load_game()


func _load_catalogs() -> void:
	property_catalog.clear()
	if FileAccess.file_exists(PROPERTY_DATA_PATH):
		var property_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROPERTY_DATA_PATH))
		if property_data is Array:
			property_catalog = property_data
		else:
			push_warning("Property catalog is invalid; the city will have no rentable locations.")

	restaurant_definition.clear()
	if FileAccess.file_exists(BUSINESS_DATA_PATH):
		var business_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUSINESS_DATA_PATH))
		if business_data is Dictionary:
			restaurant_definition = business_data

	employee_catalog.clear()
	available_candidate_ids.clear()
	if FileAccess.file_exists(EMPLOYEE_DATA_PATH):
		var employee_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(EMPLOYEE_DATA_PATH))
		if employee_data is Array:
			employee_catalog = employee_data
			for candidate in employee_catalog:
				available_candidate_ids.append(str(candidate.get("id", "")))


func get_property(property_id: String) -> Dictionary:
	for property_data in property_catalog:
		if str(property_data.get("id", "")) == property_id:
			return property_data.duplicate(true)
	return {}


func get_rented_property() -> Dictionary:
	return get_property(rented_property_id)


func rent_property(property_id: String) -> bool:
	if business_active or not rented_property_id.is_empty():
		return false

	var property_data := get_property(property_id)
	if property_data.is_empty():
		return false

	var deposit := int(property_data.get("deposit", 0))
	if deposit <= 0 or cash < deposit:
		return false

	cash -= deposit
	rented_property_id = property_id
	_save_game()
	state_changed.emit()
	return true


func start_restaurant(name: String = "") -> bool:
	if business_active or rented_property_id.is_empty():
		return false

	var property_data := get_rented_property()
	if property_data.is_empty():
		return false

	var startup_cost := int(property_data.get(
		"business_startup_cost",
		restaurant_definition.get("startup_cost", RESTAURANT_STARTUP_COST)
	))
	if cash < startup_cost:
		return false

	cash -= startup_cost
	business_active = true
	business_type = str(restaurant_definition.get("type", "restaurant"))
	business_name = name.strip_edges()
	if business_name.is_empty():
		business_name = str(property_data.get("default_business_name", "Corner Bistro"))

	business_base_daily_revenue = int(restaurant_definition.get("base_daily_revenue", 1350000))
	business_base_daily_costs = int(restaurant_definition.get("base_daily_costs", 600000))
	business_location_demand = float(property_data.get("demand_multiplier", 1.0))
	_save_game()
	state_changed.emit()
	return true


func get_employee_capacity() -> int:
	return maxi(0, int(restaurant_definition.get("employee_capacity", 5)))


func _get_employee_candidate(candidate_id: String) -> Dictionary:
	for candidate in employee_catalog:
		if str(candidate.get("id", "")) == candidate_id:
			return candidate.duplicate(true)
	return {}


func get_available_candidates() -> Array:
	var candidates: Array = []
	for candidate_id in available_candidate_ids:
		var candidate := _get_employee_candidate(str(candidate_id))
		if not candidate.is_empty():
			candidates.append(candidate)
	return candidates


func can_hire_employee(candidate_id: String) -> bool:
	if not business_active:
		return false
	if hired_employees.size() >= get_employee_capacity():
		return false
	if not available_candidate_ids.has(candidate_id):
		return false

	var candidate := _get_employee_candidate(candidate_id)
	if candidate.is_empty():
		return false
	return cash >= int(candidate.get("hiring_fee", 0))


func hire_employee(candidate_id: String) -> bool:
	if not can_hire_employee(candidate_id):
		return false

	var candidate := _get_employee_candidate(candidate_id)
	var hiring_fee := int(candidate.get("hiring_fee", 0))
	cash -= hiring_fee
	candidate["hired_day"] = current_day
	hired_employees.append(candidate)
	available_candidate_ids.erase(candidate_id)
	_save_game()
	state_changed.emit()
	return true


func get_daily_salary_cost() -> int:
	var total := 0
	for employee in hired_employees:
		total += maxi(0, int(employee.get("salary_per_day", 0)))
	return total


func get_staff_productivity_multiplier() -> float:
	var productivity_total := 0.0
	for employee in hired_employees:
		productivity_total += maxf(0.0, float(employee.get("productivity", 1.0)))
	return 1.0 + minf(0.25, productivity_total * 0.035)


func advance_day() -> void:
	if not business_active:
		return

	current_day += 1
	var property_data := get_rented_property()
	last_daily_rent = int(property_data.get("daily_rent", 0))
	last_daily_salary_cost = get_daily_salary_cost()
	var result: Dictionary = Economy.calculate_day(
		business_type,
		current_day,
		business_location_demand,
		business_base_daily_revenue,
		business_base_daily_costs,
		last_daily_rent,
		last_daily_salary_cost,
		get_staff_productivity_multiplier()
	)

	last_daily_revenue = int(result.get("revenue", 0))
	last_daily_costs = int(result.get("costs", 0))
	last_daily_profit = int(result.get("profit", 0))
	lifetime_revenue += last_daily_revenue
	lifetime_costs += last_daily_costs
	business_days_operated += 1
	cash += last_daily_profit

	if last_daily_profit > 0:
		business_reputation = minf(100.0, business_reputation + 0.15)
	else:
		business_reputation = maxf(0.0, business_reputation - 0.10)

	_save_game()
	state_changed.emit()


func _save_game() -> void:
	var save_data := {
		"save_version": 3,
		"player_name": player_name,
		"player_gender": player_gender,
		"current_day": current_day,
		"cash": cash,
		"rented_property_id": rented_property_id,
		"business_active": business_active,
		"business_name": business_name,
		"business_type": business_type,
		"business_base_daily_revenue": business_base_daily_revenue,
		"business_base_daily_costs": business_base_daily_costs,
		"business_location_demand": business_location_demand,
		"lifetime_revenue": lifetime_revenue,
		"lifetime_costs": lifetime_costs,
		"business_days_operated": business_days_operated,
		"business_reputation": business_reputation,
		"last_daily_revenue": last_daily_revenue,
		"last_daily_costs": last_daily_costs,
		"last_daily_rent": last_daily_rent,
		"last_daily_salary_cost": last_daily_salary_cost,
		"last_daily_profit": last_daily_profit,
		"hired_employees": hired_employees,
		"available_candidate_ids": available_candidate_ids
	}
	if not Save.save_data(save_data):
		push_warning("Game progress could not be saved.")


func _load_game() -> void:
	var data: Dictionary = Save.load_data()
	if data.is_empty():
		return

	player_name = str(data.get("player_name", player_name))
	player_gender = str(data.get("player_gender", player_gender))
	current_day = maxi(1, int(data.get("current_day", current_day)))
	cash = int(data.get("cash", cash))
	rented_property_id = str(data.get("rented_property_id", ""))

	business_active = bool(data.get("business_active", business_active))
	business_name = str(data.get("business_name", business_name))
	business_type = str(data.get("business_type", business_type))

	# Migrate prototype 0.1.0 saves, which had a restaurant but no property ID.
	if business_active and rented_property_id.is_empty() and not get_property("cedar_shop").is_empty():
		rented_property_id = "cedar_shop"

	if not rented_property_id.is_empty() and get_property(rented_property_id).is_empty():
		rented_property_id = ""

	business_base_daily_revenue = int(data.get("business_base_daily_revenue", business_base_daily_revenue))
	business_base_daily_costs = int(data.get("business_base_daily_costs", business_base_daily_costs))
	business_location_demand = float(data.get("business_location_demand", business_location_demand))
	lifetime_revenue = int(data.get("lifetime_revenue", lifetime_revenue))
	lifetime_costs = int(data.get("lifetime_costs", lifetime_costs))
	business_days_operated = int(data.get("business_days_operated", business_days_operated))
	business_reputation = clampf(float(data.get("business_reputation", business_reputation)), 0.0, 100.0)
	last_daily_revenue = int(data.get("last_daily_revenue", last_daily_revenue))
	last_daily_costs = int(data.get("last_daily_costs", last_daily_costs))
	last_daily_rent = int(data.get("last_daily_rent", last_daily_rent))
	last_daily_salary_cost = int(data.get("last_daily_salary_cost", 0))
	last_daily_profit = int(data.get("last_daily_profit", last_daily_profit))

	var loaded_hired_employees: Variant = data.get("hired_employees", [])
	if loaded_hired_employees is Array:
		hired_employees = loaded_hired_employees

	var loaded_candidate_ids: Variant = data.get("available_candidate_ids", null)
	if loaded_candidate_ids is Array:
		available_candidate_ids = loaded_candidate_ids
