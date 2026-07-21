# Cashier Feature - Shift Management

## Objective

Implement daily cashier shift management.

Only one outlet exists.

There is no need for branch-level reporting.

---

# Open Shift

Before serving customers:

Cashier must open shift.

Required input:

- Initial Cash Amount

System stores:

- Cashier Name
- Date
- Time
- Initial Cash

Only one active shift is allowed.

---

# During Shift

System records automatically:

- Cash Sales
- QRIS Sales
- Debit Sales
- Credit Card Sales
- E-Wallet Sales

Cashier does not input reports manually.

---

# Close Shift

When closing shift:

System automatically calculates:

- Total Sales
- Cash Sales
- Non-Cash Sales
- Expected Cash Balance

Cashier enters:

- Physical Cash Amount

System calculates:

Difference

Example:

Expected Cash

Rp 2.500.000

Physical Cash

Rp 2.450.000

Difference

- Rp 50.000

Save this information.

---

# Shift Report

Generate:

- Opening Cash
- Closing Cash
- Cash Sales
- Non Cash Sales
- Total Transactions
- Difference
- Shift Duration

---

# Restrictions

Cashier cannot edit closed shifts.

Only admin may reopen closed shifts.

---

# Acceptance Criteria

✓ Shift can be opened

✓ Only one shift active

✓ Sales counted automatically

✓ Shift closes correctly

✓ Difference calculated automatically

✓ Report generated