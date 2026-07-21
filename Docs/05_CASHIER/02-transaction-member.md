# Cashier Feature - Transaction & Member

## Objective

Implement a simple cashier transaction flow integrated with the membership system.

This application serves only one outlet.

---

# Business Flow

Cashier creates a transaction.

Before payment:

- Search member
OR
- Scan member QR Code

If member exists:

Display:

- Member Name
- Membership Status
- Current Points
- Available Rewards

---

# Transaction Flow

Cashier inputs:

- Products
- Quantity
- Notes (optional)

System automatically calculates:

- Subtotal
- Discount
- Membership Discount
- Voucher
- Tax
- Grand Total

---

# Payment

Supported payment methods:

- Cash
- QRIS
- Debit Card
- Credit Card
- E-Wallet

After successful payment:

System automatically:

- Save transaction
- Generate invoice
- Add membership points
- Save point history
- Save transaction history

No manual point calculation.

Everything must be automatic.

---

# Reward Redemption

Cashier can redeem customer rewards.

Requirements:

- Validate available points
- Deduct points automatically
- Save redemption history
- Update member points
- Show remaining points

Since this application has only one outlet:

Do not validate branch ownership.

All rewards belong to this outlet.

---

# UI Requirements

Transaction page should be fast.

Minimal input.

Large buttons.

Easy to operate.

Optimized for tablet and smartphone.

---

# Acceptance Criteria

The feature is complete if:

✓ Member can be searched
✓ QR Scan works
✓ Points added automatically
✓ Rewards redeemed correctly
✓ Transaction saved successfully
✓ Firebase updated correctly
✓ Receipt generated