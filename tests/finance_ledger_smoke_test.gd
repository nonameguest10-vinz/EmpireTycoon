extends SceneTree

const FinanceLedger = preload("res://scripts/economy/finance_ledger.gd")


func _init() -> void:
	var entries: Array = [
		FinanceLedger.create_entry("FIN-000001", 1, "founder_funding", "financing", 1000, 1000, 1000, "Initial capital"),
		FinanceLedger.create_entry("FIN-000002", 1, "office_setup", "expense", 200, -200, 800, "Office setup"),
		FinanceLedger.create_entry("FIN-000003", 2, "project_revenue", "income", 300, 300, 1100, "Project revenue"),
		FinanceLedger.create_entry("FIN-000004", 2, "payroll", "expense", 300, -300, 800, "Payroll")
	]
	var checks_passed := FinanceLedger.validate_entries(entries).is_empty()
	var summary := FinanceLedger.summarize(entries, 800)
	if int(summary.get("financing_total", 0)) != 1000:
		checks_passed = false
	if int(summary.get("income_total", 0)) != 300:
		checks_passed = false
	if int(summary.get("expense_total", 0)) != 500:
		checks_passed = false
	if int(summary.get("net_cash_flow", 0)) != 800:
		checks_passed = false
	if int(summary.get("reconciliation_delta", 1)) != 0:
		checks_passed = false
	if int(summary.get("transaction_count", 0)) != 4:
		checks_passed = false

	var categories: Dictionary = summary.get("categories", {})
	if not categories.has("payroll") or int(categories["payroll"].get("expense", 0)) != 300:
		checks_passed = false
	var recent := FinanceLedger.recent_entries(entries, "", 2)
	if recent.size() != 2 or str(recent[0].get("transaction_id", "")) != "FIN-000004":
		checks_passed = false
	var payroll_only := FinanceLedger.recent_entries(entries, "payroll", 10)
	if payroll_only.size() != 1 or str(payroll_only[0].get("category", "")) != "payroll":
		checks_passed = false

	var duplicate_entries: Array = entries.duplicate(true)
	duplicate_entries.append(entries[0].duplicate(true))
	if FinanceLedger.validate_entries(duplicate_entries).is_empty():
		checks_passed = false

	var wrong_cash_delta: Array = entries.duplicate(true)
	wrong_cash_delta[1]["cash_delta"] = 200
	if FinanceLedger.validate_entries(wrong_cash_delta).is_empty():
		checks_passed = false

	var discontinuous_balance: Array = entries.duplicate(true)
	discontinuous_balance[2]["balance_after"] = 1200
	if FinanceLedger.validate_entries(discontinuous_balance).is_empty():
		checks_passed = false

	var backwards_day: Array = entries.duplicate(true)
	backwards_day[3]["day"] = 1
	if FinanceLedger.validate_entries(backwards_day).is_empty():
		checks_passed = false

	var opening_entry: Dictionary = FinanceLedger.create_opening_balance_entry("FIN-OPEN", 3, 2500)
	if not opening_entry.has("balance_after"):
		checks_passed = false
	var opening_history: Array = [
		opening_entry,
		FinanceLedger.create_entry("FIN-OPEN-000002", 3, "project_revenue", "income", 500, 500, 3000, "Post-migration income")
	]
	if not FinanceLedger.validate_entries(opening_history).is_empty():
		checks_passed = false
	opening_history.append(FinanceLedger.create_opening_balance_entry("FIN-OPEN-000003", 4, 3000))
	if FinanceLedger.validate_entries(opening_history).is_empty():
		checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon finance ledger smoke tests failed.")
		quit(1)
		return

	print("Empire Tycoon finance ledger tests passed: transaction sign and balance-chain validation, category totals, net cash reconciliation, filters, and opening balances.")
	quit(0)
