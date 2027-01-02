extends RefCounted
class_name FinanceLedger


static func create_entry(
	transaction_id: String,
	day_number: int,
	category: String,
	entry_type: String,
	amount: int,
	cash_delta: int,
	balance_after: int,
	description: String,
	reference_id: String = ""
) -> Dictionary:
	if transaction_id.strip_edges().is_empty() or category.strip_edges().is_empty():
		return {}
	if entry_type not in ["income", "expense", "financing", "opening_balance"]:
		return {}
	if amount < 0:
		return {}
	return {
		"transaction_id": transaction_id,
		"day": maxi(1, day_number),
		"category": category,
		"type": entry_type,
		"amount": amount,
		"cash_delta": cash_delta,
		"balance_after": balance_after,
		"description": description,
		"reference_id": reference_id
	}


static func create_opening_balance_entry(
	transaction_id: String,
	day_number: int,
	balance: int
) -> Dictionary:
	return create_entry(
		transaction_id,
		day_number,
		"opening_balance",
		"opening_balance",
		0,
		0,
		balance,
		"Opening balance. Historical transactions before ledger activation are unavailable."
	)


static func summarize(entries: Array, current_balance: int) -> Dictionary:
	var income_total := 0
	var expense_total := 0
	var financing_total := 0
	var opening_balance := 0
	var net_cash_flow := 0
	var categories: Dictionary = {}

	for value in entries:
		if not value is Dictionary:
			continue
		var entry: Dictionary = value
		var category := str(entry.get("category", "uncategorized"))
		var entry_type := str(entry.get("type", ""))
		var amount := maxi(0, int(entry.get("amount", 0)))
		var cash_delta := int(entry.get("cash_delta", 0))
		if not categories.has(category):
			categories[category] = {
				"income": 0,
				"expense": 0,
				"financing": 0,
				"net_cash_flow": 0,
				"transaction_count": 0
			}
		var category_total: Dictionary = categories[category]
		category_total["transaction_count"] = int(category_total.get("transaction_count", 0)) + 1
		category_total["net_cash_flow"] = int(category_total.get("net_cash_flow", 0)) + cash_delta
		net_cash_flow += cash_delta

		match entry_type:
			"income":
				income_total += amount
				category_total["income"] = int(category_total.get("income", 0)) + amount
			"expense":
				expense_total += amount
				category_total["expense"] = int(category_total.get("expense", 0)) + amount
			"financing":
				financing_total += amount
				category_total["financing"] = int(category_total.get("financing", 0)) + amount
			"opening_balance":
				opening_balance += int(entry.get("balance_after", 0))
		categories[category] = category_total

	var calculated_balance := opening_balance + net_cash_flow
	return {
		"current_balance": current_balance,
		"income_total": income_total,
		"expense_total": expense_total,
		"financing_total": financing_total,
		"net_cash_flow": net_cash_flow,
		"opening_balance": opening_balance,
		"calculated_balance": calculated_balance,
		"reconciliation_delta": current_balance - calculated_balance,
		"transaction_count": entries.size(),
		"categories": categories
	}


static func recent_entries(entries: Array, category_filter: String = "", limit: int = 50) -> Array:
	var result: Array = []
	var safe_limit := maxi(0, limit)
	for index in range(entries.size() - 1, -1, -1):
		var value: Variant = entries[index]
		if not value is Dictionary:
			continue
		var entry: Dictionary = value
		if not category_filter.is_empty() and str(entry.get("category", "")) != category_filter:
			continue
		result.append(entry.duplicate(true))
		if safe_limit > 0 and result.size() >= safe_limit:
			break
	return result


static func validate_entries(entries: Array) -> Array:
	var errors: Array = []
	var seen_ids: Dictionary = {}
	var expected_balance := 0
	var previous_day := 0
	var opening_balance_seen := false

	for index in range(entries.size()):
		var value: Variant = entries[index]
		if not value is Dictionary:
			errors.append("Ledger entry %d is not a dictionary." % index)
			continue
		var entry: Dictionary = value
		var required_keys := ["transaction_id", "day", "category", "type", "amount", "cash_delta", "balance_after", "description"]
		var missing_fields: Array = []
		for required_key in required_keys:
			if not entry.has(required_key):
				missing_fields.append(required_key)
		if not missing_fields.is_empty():
			errors.append("Ledger entry %d is missing fields: %s." % [index, ", ".join(missing_fields)])
			continue

		var transaction_id := str(entry.get("transaction_id", "")).strip_edges()
		var category := str(entry.get("category", "")).strip_edges()
		var entry_type := str(entry.get("type", ""))
		var day_number := int(entry.get("day", 0))
		var amount := int(entry.get("amount", -1))
		var cash_delta := int(entry.get("cash_delta", 0))
		var balance_after := int(entry.get("balance_after", 0))

		if transaction_id.is_empty():
			errors.append("Ledger entry %d has an empty transaction ID." % index)
		elif seen_ids.has(transaction_id):
			errors.append("Ledger contains duplicate transaction ID '%s'." % transaction_id)
		else:
			seen_ids[transaction_id] = true
		if category.is_empty():
			errors.append("Ledger entry '%s' has an empty category." % transaction_id)
		if day_number < 1:
			errors.append("Ledger entry '%s' has an invalid in-game day." % transaction_id)
		elif day_number < previous_day:
			errors.append("Ledger entry '%s' moves the in-game day backwards." % transaction_id)
		else:
			previous_day = day_number
		if amount < 0:
			errors.append("Ledger entry '%s' has a negative amount." % transaction_id)

		match entry_type:
			"income", "financing":
				if amount <= 0 or cash_delta != amount:
					errors.append("Ledger entry '%s' must record a positive amount and matching positive cash delta." % transaction_id)
				if balance_after != expected_balance + cash_delta:
					errors.append("Ledger entry '%s' has a discontinuous resulting balance." % transaction_id)
				expected_balance = balance_after
			"expense":
				if amount <= 0 or cash_delta != -amount:
					errors.append("Ledger entry '%s' must record a positive amount and matching negative cash delta." % transaction_id)
				if balance_after != expected_balance + cash_delta:
					errors.append("Ledger entry '%s' has a discontinuous resulting balance." % transaction_id)
				expected_balance = balance_after
			"opening_balance":
				if index != 0 or opening_balance_seen or amount != 0 or cash_delta != 0 or category != "opening_balance":
					errors.append("Ledger opening balance must be the first and only zero-movement entry.")
				if amount == 0 and cash_delta == 0:
					expected_balance = balance_after
				opening_balance_seen = true
			_:
				errors.append("Ledger entry '%s' has an unknown transaction type." % transaction_id)
	return errors
