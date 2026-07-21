# Cashier Feature - Void / Edit Transaction

## Objective

Provide limited transaction correction capability.

The system should prevent abuse.

---

# Business Rules

Cashier may:

Edit transaction

OR

Void transaction

Only if:

Transaction created by the same cashier.

AND

Transaction age is less than 10 minutes.

OR

Shift has not been closed.

After those conditions:

Cashier loses permission.

Admin approval required.

---

# Void Process

When voiding:

Cashier selects reason.

Examples:

- Wrong Product
- Duplicate Transaction
- Customer Cancelled
- Input Error

System saves:

- Void Reason
- Cashier Name
- Timestamp

---

# Edit Process

Cashier may edit:

- Quantity
- Notes

If payment already completed:

Editing is not allowed.

Use Void instead.

---

# Firebase

Never delete transactions.

Use:

status:

- completed
- void

Keep transaction history for audit purposes.

---

# Restrictions

Cashier cannot:

Delete transaction permanently

Edit old transaction

Void transaction after allowed period

Remove audit logs

---

# Acceptance Criteria

✓ Time validation works

✓ Shift validation works

✓ Void reason required

✓ Audit history saved

✓ No permanent deletion