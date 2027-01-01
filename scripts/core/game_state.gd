extends Node

signal state_changed

const Economy = preload("res://scripts/economy/economy_simulation.gd")
const Save = preload("res://scripts/save/save_manager.gd")

const STARTING_CASH := 25_000_000
const RESTAURANT_STARTUP_COST := 8_000_000

var player_name: String = "Alex"
var player_gender: String = "Not set"
var current_day: int = 1
var cash: int = STARTING_CASH

var business_active: bool = false
var business_name: String = ""
var business_type: String = ""

var lifetime_revenue: int = 0
var lifetime_costs: int = 0
var last_daily_revenue: int = 0
var last_daily_costs: int = 0
var last_daily_profit: int = 0


func _ready() -> void:
	_load_game()


func set_player_identity(new_name: String, new_gender: String) -> void:
	var cleaned_name := new_name.strip_edges()
	if not cleaned_name.is_empty():
		player_name = cleaned_name
	player_gender = new_gender
	_save_game()
	state_changed.emit()


func start_restaurant(name: String = "Corner Bistro") -> bool:
	if business_active or cash < RESTAURANT_STARTUP_COST:
		return false

	cash -= RESTAURANT_STARTUP_COST
	business_active = true
	business_name = name
	business_type = "restaurant"
	_save_game()
	state_changed.emit()
	return true


func advance_day() -> void:
	if not business_active:
		return

	current_day += 1
	var result: Dictionary = Economy.calculate_day(business_type, current_day)
	last_daily_revenue = int(result.get("revenue", 0))
	last_daily_costs = int(result.get("costs", 0))
	last_daily_profit = int(result.get("profit", 0))

	lifetime_revenue += last_daily_revenue
	lifetime_costs += last_daily_costs
	cash += last_daily_profit

	_save_game()
	state_changed.emit()


func _save_game() -> void:
	Save.save_data({
		"player_name": player_name,
		"player_gender": player_gender,
		"current_day": current_day,
		"cash": cash,
		"business_active": business_active,
		"business_name": business_name,
		"business_type": business_type,
		"lifetime_revenue": lifetime_revenue,
		"lifetime_costs": lifetime_costs,
		"last_daily_revenue": last_daily_revenue,
		"last_daily_costs": last_daily_costs,
		"last_daily_profit": last_daily_profit
	})


func _load_game() -> void:
	var data: Dictionary = Save.load_data()
	if data.is_empty():
		return

	player_name = str(data.get("player_name", player_name))
	player_gender = str(data.get("player_gender", player_gender))
	current_day = maxi(1, int(data.get("current_day", current_day)))
	cash = int(data.get("cash", cash))
	business_active = bool(data.get("business_active", business_active))
	business_name = str(data.get("business_name", business_name))
	business_type = str(data.get("business_type", business_type))
	lifetime_revenue = int(data.get("lifetime_revenue", lifetime_revenue))
	lifetime_costs = int(data.get("lifetime_costs", lifetime_costs))
	last_daily_revenue = int(data.get("last_daily_revenue", last_daily_revenue))
	last_daily_costs = int(data.get("last_daily_costs", last_daily_costs))
	last_daily_profit = int(data.get("last_daily_profit", last_daily_profit))
