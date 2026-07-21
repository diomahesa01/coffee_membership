# Firestore Schema Documentation

Version: 1.0

Project: Coffee Membership

Database: Cloud Firestore

Status: Active

---

# Purpose

This document defines the official Cloud Firestore database schema for the Coffee Membership platform.

It serves as the single source of truth for all persistent data stored within the application.

Every collection, document, field, relationship, validation rule, and ownership model must follow the standards defined in this document.

Whenever implementation differs from this specification, the implementation must be reviewed and either corrected or the documentation updated if the architectural decision has intentionally changed.

---

# Database Philosophy

The Coffee Membership platform uses Google Cloud Firestore as its primary operational database.

Firestore was selected because it provides:

- Real-time synchronization
- Offline persistence
- Horizontal scalability
- Managed infrastructure
- Tight integration with Firebase Authentication
- Flexible NoSQL document model

The database is designed around business capabilities rather than technical implementation details.

Collections represent business domains, not UI screens.

Examples:

Correct:

- users
- rewards
- transactions
- memberships
- promotions

Incorrect:

- home_screen
- reward_page
- dashboard_data
- menu_screen

The database should reflect the business, not the application layout.

---

# Database Design Principles

Every collection and document should follow these principles.

## Business-Oriented Design

Collections represent business entities.

Each collection should have a clear business purpose.

Example:

users

Represents customer identity.

transactions

Represents financial activity.

rewards

Represents redeemable benefits.

Avoid collections whose purpose is unclear or temporary.

---

## Single Source of Truth

Every piece of business data should have exactly one authoritative location.

Examples:

Wallet balance

Stored only inside the user document.

Membership tier

Stored only inside the user profile.

Reward stock

Stored only inside the rewards collection.

Avoid storing the same business value in multiple locations unless deliberate denormalization is required for performance.

---

## Document Ownership

Every document must have a clearly defined owner.

Examples:

User document

Owner:

Authenticated member

Promotion document

Owner:

Administrator

Transaction document

Owner:

System

Ownership determines who may create, update, or delete a document.

---

## Immutable Historical Records

Historical business records should never be silently modified.

Examples:

Transactions

Wallet history

Point history

Reward redemption history

Membership history

Corrections should create new records rather than rewriting historical data whenever practical.

This preserves traceability and auditability.

---

## Predictable Structure

Documents within the same collection should follow the same structure.

Avoid optional fields that appear inconsistently without documented justification.

Every field should have:

- Name
- Type
- Description
- Default value
- Required status
- Validation rules

---

# Firestore Data Model

Cloud Firestore stores information using:

```
Database

↓

Collection

↓

Document

↓

Field

↓

Value
```

Example:

```
users

↓

user_uid

↓

name

↓

"John Doe"
```

Nested subcollections may be used when they improve logical organization or query performance.

---

# Collection Naming Convention

Collection names must:

- Use lowercase letters.
- Use plural nouns.
- Use snake_case only when necessary.
- Remain descriptive.
- Represent business entities.

Correct examples:

```
users

transactions

wallet_transactions

point_transactions

rewards

reward_redemptions

promotions

notifications
```

Incorrect examples:

```
User

RewardList

Data

Temp

Table1

NewCollection

TestData
```

Collection names should remain stable over time.

Renaming collections should be avoided unless absolutely necessary.

---

# Document ID Strategy

Document identifiers should follow consistent rules.

User documents:

Use Firebase Authentication UID.

Example:

```
users/{uid}
```

Business documents:

Use Firestore auto-generated document IDs unless a deterministic identifier provides clear business value.

Avoid sequential IDs.

Avoid exposing internal implementation details through document IDs.

---

# Field Naming Convention

Field names must:

- Use lowerCamelCase.
- Be descriptive.
- Avoid abbreviations.
- Avoid unnecessary prefixes.

Correct:

```
displayName

phoneNumber

walletBalance

membershipTier

totalTransactions

createdAt

updatedAt
```

Incorrect:

```
nm

usr

bal

lvl

ts

flag1
```

Field names should communicate business meaning clearly.

---

# Timestamp Standards

Every document should include timestamp metadata whenever appropriate.

Standard fields:

```
createdAt

updatedAt
```

Optional fields:

```
deletedAt

lastLoginAt

lastTransactionAt

redeemedAt

completedAt
```

Timestamps should use Firestore Timestamp values rather than formatted strings.

Server-generated timestamps are preferred whenever possible.

---

# Soft Delete Policy

Business-critical documents should not be permanently deleted immediately.

Instead, use a soft delete strategy where appropriate.

Example fields:

```
isDeleted

deletedAt

deletedBy
```

Soft deletion allows:

- Recovery
- Audit trails
- Historical reporting
- Safer operations

Permanent deletion should be reserved for exceptional cases.

---

# Status Fields

Business objects should expose explicit status values.

Examples:

Reward

```
active

inactive

outOfStock
```

Transaction

```
pending

completed

cancelled

failed

refunded
```

Membership

```
inactive

active

expired

suspended
```

Status values should be documented and standardized.

Avoid ambiguous boolean flags when multiple states are possible.

---

# Nullability Policy

Every field should explicitly define whether it may be null.

Avoid relying on implicit assumptions.

Preferred order:

Required field

↓

Default value

↓

Nullable only when necessary

Example:

```
walletBalance

Default:

0

Never null
```

Instead of:

```
walletBalance

null
```

Predictable schemas reduce application errors.

---

# Data Ownership Philosophy

Every business field should have one responsible owner.

Example:

walletBalance

Updated only by:

WalletService

membershipTier

Updated only by:

MembershipService

rewardStock

Updated only by:

RewardService

Centralized ownership prevents inconsistent business logic.

---

# Audit Philosophy

Every critical business operation should be traceable.

Examples:

- Wallet updates
- Point additions
- Reward redemption
- Membership upgrades
- Transactions
- Referral bonuses

Auditability is a core design requirement.

Historical data should explain:

- What happened
- When it happened
- Who initiated it
- Which business process performed it

---

# Documentation Policy

Whenever a collection or field changes:

The following should also be updated:

- FIRESTORE_SCHEMA.md
- BUSINESS_RULES.md (if applicable)
- API_FLOW.md (if affected)
- CHANGELOG.md

Documentation must evolve together with the database.

---

# Database Principles Summary

Every engineer and AI Agent must follow these principles.

1. Collections represent business domains.
2. Every document has a clear owner.
3. Every business value has one source of truth.
4. Historical records are preserved.
5. Naming conventions are consistent.
6. Timestamps are standardized.
7. Status values are explicit.
8. Soft deletion is preferred for critical data.
9. Schema changes require documentation updates.
10. Database design prioritizes long-term maintainability over short-term convenience.

---

End of Part 1.

---

# Database Overview

The Coffee Membership platform organizes data into business-oriented collections.

Each collection represents a specific business capability.

The database is intentionally modular so that future features can be added without restructuring existing collections.

Collections should remain cohesive, with each one owning a clearly defined responsibility.

---

# High-Level Database Structure

```
Cloud Firestore

├── users
│
├── transactions
│
├── wallet_transactions
│
├── point_transactions
│
├── memberships
│
├── membership_history
│
├── rewards
│
├── reward_redemptions
│
├── promotions
│
├── challenges
│
├── challenge_progress
│
├── referrals
│
├── notifications
│
├── app_settings
│
├── audit_logs
│
└── feature_flags
```

Future collections should extend this hierarchy without breaking existing structures.

---

# Collection Responsibilities

Each collection has one primary responsibility.

| Collection | Primary Responsibility |
|------------|------------------------|
| users | Customer identity and profile |
| transactions | Purchase history |
| wallet_transactions | Wallet balance history |
| point_transactions | Loyalty point history |
| memberships | Membership information |
| membership_history | Tier changes and membership events |
| rewards | Reward catalog |
| reward_redemptions | Reward redemption records |
| promotions | Marketing promotions |
| challenges | Customer challenges |
| challenge_progress | User progress toward challenges |
| referrals | Referral relationships |
| notifications | User notifications |
| app_settings | Global application configuration |
| audit_logs | Administrative audit trail |
| feature_flags | Feature activation and rollout |

Every collection should have a single, well-defined business purpose.

---

# Core Business Domain

The primary business entity is the user.

Most business activities originate from a user.

```
User

├── Membership

├── Wallet

├── Loyalty Points

├── Transactions

├── Rewards

├── Challenges

├── Referrals

└── Notifications
```

The `users` collection acts as the central domain of the application.

---

# Business Relationships

Business entities interact through clearly defined relationships.

```
User

↓

Transaction

↓

Wallet Update

↓

Point Calculation

↓

Membership Evaluation

↓

Reward Eligibility

↓

Notification
```

This sequence represents a typical purchase workflow.

Each step is handled by a dedicated service.

---

# Collection Categories

Collections are grouped into functional categories.

---

## Identity Collections

Responsible for customer identity.

Collections:

- users
- memberships

---

## Financial Collections

Responsible for monetary activity.

Collections:

- transactions
- wallet_transactions

---

## Loyalty Collections

Responsible for customer engagement.

Collections:

- point_transactions
- rewards
- reward_redemptions
- challenges
- challenge_progress
- referrals

---

## Marketing Collections

Responsible for campaigns.

Collections:

- promotions
- notifications

---

## System Collections

Responsible for application infrastructure.

Collections:

- app_settings
- audit_logs
- feature_flags

Grouping collections by responsibility improves maintainability.

---

# Collection Ownership

Every collection has a business owner.

| Collection | Owner Service |
|------------|---------------|
| users | UserService |
| memberships | MembershipService |
| transactions | TransactionService |
| wallet_transactions | WalletService |
| point_transactions | LoyaltyService |
| rewards | RewardService |
| reward_redemptions | RewardService |
| promotions | PromotionService |
| challenges | ChallengeService |
| challenge_progress | ChallengeService |
| referrals | ReferralService |
| notifications | NotificationService |
| app_settings | AdminService |
| audit_logs | System |
| feature_flags | AdminService |

No collection should be updated by unrelated services.

---

# Read and Write Responsibility

Each collection defines clear ownership for reading and writing.

Example:

```
users

Read:
- Member
- Admin
- Cashier (limited)

Write:
- UserService
- AuthService
```

Another example:

```
transactions

Read:
- Owner
- Cashier
- Admin

Write:
- TransactionService
```

Permissions are enforced through Firestore Security Rules and business services.

---

# Document Lifecycle

Every document follows a predictable lifecycle.

```
Created

↓

Validated

↓

Stored

↓

Read

↓

Updated

↓

Archived

↓

Deleted (optional)
```

Not every document reaches the deletion stage.

Business history should generally be preserved.

---

# Parent Collections vs Subcollections

The project prefers top-level collections for business entities.

Preferred:

```
users

transactions

wallet_transactions

reward_redemptions
```

Use subcollections only when ownership is tightly coupled.

Example:

```
users

↓

{uid}

↓

devices

↓

{deviceId}
```

Avoid deeply nested collection hierarchies.

As a guideline, nesting should rarely exceed two levels.

---

# Cross-Collection References

Documents should reference related entities using identifiers.

Example:

```
transaction

↓

userId

↓

rewardId

↓

promotionId
```

Avoid embedding large amounts of duplicated business data.

References improve consistency.

---

# Derived Data

Some values are computed from historical records.

Examples:

- Lifetime spending
- Total rewards redeemed
- Total completed challenges

When stored for performance reasons, derived values must clearly identify their source of truth.

Business services are responsible for keeping derived values synchronized.

---

# Global Configuration

Application-wide configuration belongs in dedicated collections.

Examples:

```
app_settings

↓

pointConversionRate

↓

membershipThresholds

↓

maintenanceMode

↓

minimumTopUp
```

Configuration values should never be hardcoded throughout the application.

---

# Feature Flags

Feature flags allow controlled feature rollout.

Example:

```
feature_flags

↓

subscriptionEnabled

↓

walletEnabled

↓

aiRecommendationEnabled

↓

digitalStampEnabled
```

Feature flags allow experimentation without requiring application redeployment.

---

# Audit Logging

Administrative actions should be traceable.

Examples:

- Reward created
- Promotion updated
- Membership manually adjusted
- Wallet corrected
- Notification broadcast

Audit logs improve accountability and operational transparency.

---

# Future Collection Expansion

Potential future collections include:

- subscriptions
- orders
- inventory
- menu_items
- payment_methods
- payment_transactions
- outlets
- employees
- analytics
- reports
- crm_campaigns
- customer_segments

New collections should align with the existing architectural principles.

---

# Database Overview Principles

Every engineer and AI Agent should remember:

1. Collections represent business capabilities.
2. Every collection has one owner.
3. Business workflows span multiple collections through services.
4. Prefer top-level collections unless ownership requires nesting.
5. References are preferred over unnecessary duplication.
6. Derived data must have a documented source of truth.
7. Global configuration belongs in dedicated collections.
8. Feature flags enable safe feature rollout.
9. Audit logging is mandatory for administrative operations.
10. Database growth should be modular and predictable.

---

End of Part 2.

---

# Users Collection

The `users` collection is the central entity of the Coffee Membership platform.

Every authenticated person who uses the application has exactly one corresponding document in this collection.

This collection serves as the primary source of truth for customer identity, membership status, wallet information, loyalty status, and user preferences.

Almost every business process references the `users` collection.

Therefore, schema consistency is critical.

---

# Collection Path

```
users/{uid}
```

The document ID must always match the Firebase Authentication UID.

Example:

```
users/

↓

8AJf2HskL91Kjsa8dk2

↓

{
    ...
}
```

Never generate custom document IDs for user documents.

---

# User Document Structure

Each user document is divided into logical sections.

```
users/{uid}

├── Identity
├── Authentication
├── Membership
├── Wallet
├── Loyalty
├── Referral
├── Statistics
├── Preferences
├── Device
├── Metadata
```

Grouping fields logically improves readability and long-term maintenance.

---

# Identity Information

These fields identify the customer.

| Field | Type | Required | Default | Description |
|--------|------|----------|----------|-------------|
| displayName | String | Yes | "" | Full customer name |
| email | String | Yes | "" | Primary email address |
| phoneNumber | String | No | "" | Mobile phone number |
| dateOfBirth | Timestamp | No | null | Birthday for rewards |
| photoUrl | String | No | "" | Profile image URL |
| gender | String | No | "" | Optional demographic information |

Rules:

- Email must be unique.
- Display name cannot be empty.
- Birthday may be updated by the user.
- Phone number should follow international formatting.

---

# Authentication Information

Authentication fields synchronize with Firebase Authentication.

| Field | Type |
|--------|------|
| uid | String |
| provider | String |
| emailVerified | Boolean |
| lastLoginAt | Timestamp |
| accountStatus | String |

Allowed accountStatus values:

```
active

inactive

suspended

deleted
```

The application must never rely solely on local authentication state.

Account status should always be validated when necessary.

---

# Role Information

Every user belongs to exactly one primary role.

| Field | Type |
|--------|------|
| role | String |

Allowed values:

```
member

cashier

admin

super_admin (future)
```

Role changes should be restricted to authorized administrators.

---

# Membership Information

Membership data determines loyalty benefits.

| Field | Type |
|--------|------|
| membershipTier | String |
| membershipActive | Boolean |
| membershipActivatedAt | Timestamp |
| membershipExpiredAt | Timestamp |

Allowed tiers:

```
bronze

silver

gold

platinum
```

Future tiers may be introduced without changing document structure.

---

# Wallet Information

Wallet represents stored customer balance.

| Field | Type |
|--------|------|
| walletBalance | Number |
| walletCurrency | String |
| walletUpdatedAt | Timestamp |

Rules:

- Never negative.
- Updated only through WalletService.
- Every balance modification must create a wallet transaction record.

The wallet balance stored here represents the current balance only.

Historical changes belong in the `wallet_transactions` collection.

---

# Loyalty Information

These fields summarize loyalty status.

| Field | Type |
|--------|------|
| loyaltyPoints | Number |
| lifetimePoints | Number |
| totalRewardRedemptions | Number |

Rules:

- loyaltyPoints represents currently available points.
- lifetimePoints never decreases.
- Reward redemption decreases only loyaltyPoints.

Point history is stored separately.

---

# Referral Information

Referral data supports customer acquisition.

| Field | Type |
|--------|------|
| referralCode | String |
| referredBy | String |
| successfulReferrals | Number |

Rules:

- Referral codes must be unique.
- Referral codes are generated once.
- Referral codes should never change.
- Referral rewards are handled by ReferralService.

---

# Statistics

Business statistics support analytics.

| Field | Type |
|--------|------|
| lifetimeSpending | Number |
| totalOrders | Number |
| averageOrderValue | Number |
| lastTransactionAt | Timestamp |

These values are derived from transaction history.

Services are responsible for maintaining consistency.

---

# Preferences

User-specific application preferences.

| Field | Type |
|--------|------|
| preferredLanguage | String |
| notificationEnabled | Boolean |
| darkMode | Boolean |
| marketingConsent | Boolean |

Preferences affect application behavior but not business rules.

---

# Device Information

Used for push notification delivery.

| Field | Type |
|--------|------|
| fcmToken | String |
| devicePlatform | String |
| appVersion | String |

FCM tokens should be updated whenever the device token changes.

---

# Metadata

Every document should contain metadata.

| Field | Type |
|--------|------|
| createdAt | Timestamp |
| updatedAt | Timestamp |
| createdBy | String |
| updatedBy | String |

Metadata improves traceability.

---

# Derived Fields

Some fields summarize historical information.

Examples:

- lifetimeSpending
- loyaltyPoints
- membershipTier
- totalOrders

These values are derived.

The underlying historical records remain the authoritative source.

---

# Fields That Must Never Be Edited Directly

The following fields are controlled exclusively by business services:

```
walletBalance

loyaltyPoints

membershipTier

lifetimeSpending

totalOrders

successfulReferrals
```

UI components must never update these fields directly.

---

# Firestore Index Recommendations

Frequently queried fields should be indexed.

Recommended indexes:

```
email

phoneNumber

role

membershipTier

referralCode

accountStatus

createdAt

lastLoginAt
```

Composite indexes will be documented later in this specification.

---

# Security Ownership

| Field Group | Editable By |
|-------------|-------------|
| Identity | User |
| Preferences | User |
| Device | System |
| Wallet | WalletService |
| Loyalty | LoyaltyService |
| Membership | MembershipService |
| Role | Admin |
| Metadata | System |

Ownership must be enforced through Firestore Security Rules and service-layer validation.

---

# Example User Document

```json
{
  "uid": "8AJf2HskL91Kjsa8dk2",
  "displayName": "John Doe",
  "email": "john@example.com",
  "phoneNumber": "+628123456789",
  "role": "member",
  "membershipTier": "silver",
  "membershipActive": true,
  "walletBalance": 150000,
  "walletCurrency": "IDR",
  "loyaltyPoints": 275,
  "lifetimePoints": 840,
  "referralCode": "JOHN2026",
  "successfulReferrals": 3,
  "lifetimeSpending": 2850000,
  "totalOrders": 41,
  "notificationEnabled": true,
  "darkMode": false,
  "fcmToken": "...",
  "createdAt": "...",
  "updatedAt": "..."
}
```

This example is illustrative and may evolve as new business capabilities are introduced.

---

# Users Collection Principles

Every engineer and AI Agent should remember:

1. One authenticated user equals one document.
2. UID must match Firebase Authentication UID.
3. Business-owned fields are updated only through their respective services.
4. Historical records are stored outside the user document.
5. Derived fields must remain synchronized with their source data.
6. User preferences are separate from business state.
7. Metadata is mandatory.
8. Security rules must enforce field ownership.
9. Document structure should remain stable over time.
10. The `users` collection is the primary identity source for the entire platform.

---

End of Part 3.

---

# Financial & Transaction Collections

Financial operations are the backbone of the Coffee Membership platform.

Every purchase, wallet operation, point adjustment, refund, and payment event must be recorded in dedicated collections.

Financial records are immutable.

Corrections should generate compensating records instead of modifying historical data whenever possible.

These collections provide the foundation for:

- Wallet
- Loyalty Points
- Membership Tier
- Reporting
- Analytics
- Audit Trail

---

# Transaction Flow

Every completed purchase follows the same business workflow.

```
Customer Purchase

↓

Transaction Created

↓

Payment Verified

↓

Wallet Updated (if applicable)

↓

Points Calculated

↓

Membership Evaluated

↓

Reward Eligibility Updated

↓

Notification Sent

↓

Analytics Updated
```

Every step should be handled by dedicated business services.

---

# Transactions Collection

Collection Path

```
transactions/{transactionId}
```

Each completed purchase creates exactly one transaction document.

---

## Purpose

Stores all customer purchase history.

This collection represents the official record of every order processed by the business.

---

## Main Fields

| Field | Type | Required | Description |
|--------|------|----------|-------------|
| transactionId | String | Yes | Firestore document ID |
| userId | String | Yes | Customer UID |
| cashierId | String | No | Cashier UID |
| outletId | String | No | Store location |
| orderNumber | String | Yes | Human-readable transaction number |
| paymentMethod | String | Yes | Payment method |
| paymentStatus | String | Yes | Payment result |
| orderStatus | String | Yes | Order lifecycle |
| subtotal | Number | Yes | Item subtotal |
| discount | Number | Yes | Promotion discount |
| tax | Number | Yes | Tax amount |
| serviceCharge | Number | Yes | Service fee |
| grandTotal | Number | Yes | Final payable amount |
| earnedPoints | Number | Yes | Points earned |
| membershipTierAtPurchase | String | Yes | Tier snapshot |
| promotionId | String | No | Applied promotion |
| createdAt | Timestamp | Yes | Creation timestamp |
| updatedAt | Timestamp | Yes | Last update |

---

# Allowed Payment Methods

```
cash

wallet

credit_card

debit_card

qris

bank_transfer

subscription (future)
```

New payment methods should not require schema changes.

---

# Payment Status

Allowed values:

```
pending

paid

failed

expired

refunded

partially_refunded
```

Never use Boolean values for payment status.

---

# Order Status

Allowed values:

```
created

confirmed

preparing

ready

completed

cancelled
```

Order status represents operational progress.

Payment status represents financial progress.

These are independent concepts.

---

# Line Items

Purchased products should be stored as an array.

Example:

```json
[
  {
    "menuId": "...",
    "menuName": "Cappuccino",
    "quantity": 2,
    "unitPrice": 35000,
    "subtotal": 70000
  }
]
```

Product snapshots preserve historical accuracy.

Menu price changes must not affect historical transactions.

---

# Wallet Transactions Collection

Collection Path

```
wallet_transactions/{walletTransactionId}
```

---

## Purpose

Records every wallet balance movement.

Wallet balance itself is stored inside the user document.

History belongs here.

---

## Fields

| Field | Type |
|--------|------|
| walletTransactionId | String |
| userId | String |
| type | String |
| amount | Number |
| balanceBefore | Number |
| balanceAfter | Number |
| referenceId | String |
| description | String |
| createdAt | Timestamp |

---

# Wallet Transaction Types

Allowed values:

```
top_up

payment

refund

manual_adjustment

bonus

correction
```

Every wallet balance modification must generate exactly one wallet transaction.

---

# Point Transactions Collection

Collection Path

```
point_transactions/{pointTransactionId}
```

---

## Purpose

Maintains a complete history of loyalty point movements.

Current available points remain inside the user document.

History belongs here.

---

## Fields

| Field | Type |
|--------|------|
| pointTransactionId | String |
| userId | String |
| type | String |
| points | Number |
| balanceBefore | Number |
| balanceAfter | Number |
| referenceId | String |
| description | String |
| createdAt | Timestamp |

---

# Point Transaction Types

```
earned

redeemed

expired

manual_bonus

birthday_bonus

referral_bonus

challenge_bonus

adjustment
```

Each point event must create exactly one record.

---

# Payment Transactions (Future)

Future payment gateway integrations should use a dedicated collection.

```
payment_transactions/{paymentId}
```

Purpose:

- Midtrans
- Stripe
- Xendit
- QRIS
- Payment reconciliation

Keeping gateway data separate simplifies maintenance.

---

# Refund Strategy

Refunds should never modify original transactions.

Instead:

```
Original Transaction

↓

Refund Record

↓

Wallet Adjustment

↓

Point Adjustment

↓

Audit Log
```

Historical integrity is preserved.

---

# Membership Calculation

Membership tiers should always be calculated from completed spending.

Source:

```
transactions

↓

completed

↓

grandTotal

↓

MembershipService
```

Do not calculate membership using wallet balance.

---

# Analytics

The transactions collection is the primary source for:

- Daily revenue
- Monthly revenue
- Best-selling products
- Customer lifetime value
- Average order value
- Repeat customer rate

Avoid storing duplicate analytics data unnecessarily.

---

# Required Firestore Indexes

Recommended indexes include:

Single-field:

```
userId

cashierId

paymentStatus

orderStatus

createdAt

paymentMethod
```

Composite:

```
userId + createdAt

paymentStatus + createdAt

orderStatus + createdAt

cashierId + createdAt
```

Additional indexes may be introduced as reporting needs evolve.

---

# Security Ownership

| Collection | Owner |
|------------|-------|
| transactions | TransactionService |
| wallet_transactions | WalletService |
| point_transactions | LoyaltyService |
| payment_transactions | PaymentGatewayService |

Only business services may write financial records.

Clients must never write financial collections directly.

---

# Financial Integrity Rules

The following principles are mandatory.

1. Every purchase creates one transaction.
2. Every wallet change creates one wallet transaction.
3. Every point movement creates one point transaction.
4. Historical financial records are immutable.
5. Refunds create new records instead of modifying existing ones.
6. Wallet balance is derived from wallet history.
7. Loyalty points are derived from point history.
8. Membership is derived from completed transactions.
9. Financial operations should be auditable.
10. Business services exclusively own financial updates.

---

# Example Transaction Document

```json
{
  "transactionId": "TRX202600001",
  "userId": "uid123",
  "cashierId": "cashier01",
  "paymentMethod": "qris",
  "paymentStatus": "paid",
  "orderStatus": "completed",
  "subtotal": 75000,
  "discount": 5000,
  "tax": 7000,
  "serviceCharge": 3000,
  "grandTotal": 80000,
  "earnedPoints": 8,
  "membershipTierAtPurchase": "silver",
  "createdAt": "...",
  "updatedAt": "..."
}
```

This structure may be extended while preserving backward compatibility.

---

End of Part 4.

---

# Loyalty Ecosystem Collections

The Coffee Membership platform is built around long-term customer engagement.

The loyalty system extends beyond simple point accumulation.

It includes:

- Membership tiers
- Rewards
- Reward redemption
- Challenges
- Challenge progress
- Referrals
- Digital campaigns
- Future subscriptions
- Future achievements
- Future digital stamp cards

Each capability has its own collection and business ownership.

---

# Loyalty Data Flow

```
Customer Activity

↓

Transaction

↓

Point Calculation

↓

Membership Evaluation

↓

Challenge Progress

↓

Referral Validation

↓

Reward Eligibility

↓

Notification

↓

Analytics
```

Each step is processed independently through dedicated business services.

---

# Memberships Collection

Collection Path

```
memberships/{membershipId}
```

---

## Purpose

Stores the membership configuration assigned to each customer.

Current membership status remains easily accessible without recalculating historical transactions.

---

## Fields

| Field | Type |
|--------|------|
| membershipId | String |
| userId | String |
| tier | String |
| activatedAt | Timestamp |
| expiresAt | Timestamp |
| lifetimeSpend | Number |
| currentBenefitVersion | Number |
| createdAt | Timestamp |
| updatedAt | Timestamp |

---

# Membership History Collection

Collection Path

```
membership_history/{historyId}
```

Purpose:

Maintain every membership tier change.

Example events:

- Bronze → Silver
- Silver → Gold
- Gold → Platinum
- Manual adjustment
- Tier expiration

Membership history should never be deleted.

---

# Rewards Collection

Collection Path

```
rewards/{rewardId}
```

Purpose:

Stores every redeemable reward offered by the business.

---

## Fields

| Field | Type |
|--------|------|
| rewardId | String |
| title | String |
| description | String |
| category | String |
| requiredPoints | Number |
| stock | Number |
| imageUrl | String |
| active | Boolean |
| validFrom | Timestamp |
| validUntil | Timestamp |
| createdAt | Timestamp |
| updatedAt | Timestamp |

---

# Reward Categories

Suggested categories:

```
drink

food

voucher

discount

merchandise

exclusive

subscription

limited_edition
```

Categories may expand over time.

---

# Reward Redemptions Collection

Collection Path

```
reward_redemptions/{redemptionId}
```

Purpose:

Stores every reward claimed by customers.

---

## Fields

| Field | Type |
|--------|------|
| redemptionId | String |
| rewardId | String |
| userId | String |
| pointsUsed | Number |
| redemptionStatus | String |
| redeemedAt | Timestamp |
| claimedAt | Timestamp |
| expiredAt | Timestamp |

---

# Redemption Status

Allowed values:

```
pending

approved

claimed

expired

cancelled
```

Redemption history is immutable.

---

# Challenges Collection

Collection Path

```
challenges/{challengeId}
```

Purpose:

Defines active customer missions.

---

## Fields

| Field | Type |
|--------|------|
| challengeId | String |
| title | String |
| description | String |
| challengeType | String |
| targetValue | Number |
| rewardPoints | Number |
| active | Boolean |
| startDate | Timestamp |
| endDate | Timestamp |

---

# Challenge Types

Examples:

```
purchase_count

purchase_amount

daily_visit

weekly_visit

monthly_visit

referral

drink_category

seasonal

custom
```

Challenge types should remain configurable.

---

# Challenge Progress Collection

Collection Path

```
challenge_progress/{progressId}
```

Purpose:

Tracks each user's progress toward active challenges.

---

## Fields

| Field | Type |
|--------|------|
| progressId | String |
| challengeId | String |
| userId | String |
| progressValue | Number |
| completed | Boolean |
| rewardGranted | Boolean |
| updatedAt | Timestamp |

Progress should update automatically after qualifying customer actions.

---

# Referrals Collection

Collection Path

```
referrals/{referralId}
```

Purpose:

Tracks customer referral relationships.

---

## Fields

| Field | Type |
|--------|------|
| referralId | String |
| referrerId | String |
| referredUserId | String |
| referralCode | String |
| referralStatus | String |
| rewardGranted | Boolean |
| createdAt | Timestamp |

---

# Referral Status

```
registered

qualified

rewarded

expired

cancelled
```

Referral qualification rules belong to ReferralService.

---

# Future Subscription Collection

Collection Path

```
subscriptions/{subscriptionId}
```

Purpose:

Supports premium membership plans.

Potential examples:

- Unlimited Brew
- Monthly Coffee Pass
- VIP Membership
- Premium Rewards

---

## Suggested Fields

- subscriptionType
- billingCycle
- price
- nextBillingDate
- paymentMethod
- status

This collection is reserved for future expansion.

---

# Future Digital Stamp Collection

Collection Path

```
digital_stamps/{stampId}
```

Purpose:

Implements traditional coffee stamp cards digitally.

Example:

```
Buy 10 Coffees

↓

Get 1 Free
```

Suggested fields:

- currentStamp
- requiredStamp
- rewardId
- completed

---

# Future Achievement Collection

Collection Path

```
achievements/{achievementId}
```

Purpose:

Gamification.

Examples:

- Coffee Explorer
- Early Bird
- Weekend Lover
- Gold Collector
- Referral Master

Achievements increase long-term engagement.

---

# Loyalty Relationships

```
User

↓

Membership

↓

Transaction

↓

Point

↓

Challenge

↓

Reward

↓

Redemption

↓

Notification
```

Every loyalty feature ultimately traces back to verified customer activity.

---

# Loyalty Service Ownership

| Collection | Owner Service |
|------------|---------------|
| memberships | MembershipService |
| membership_history | MembershipService |
| rewards | RewardService |
| reward_redemptions | RewardService |
| challenges | ChallengeService |
| challenge_progress | ChallengeService |
| referrals | ReferralService |
| subscriptions | SubscriptionService (Future) |
| digital_stamps | StampService (Future) |
| achievements | AchievementService (Future) |

Business ownership must remain centralized.

---

# Loyalty Integrity Rules

Every engineer and AI Agent should follow these principles.

1. Rewards never modify points directly.
2. Point deduction occurs only through LoyaltyService.
3. Membership tiers are determined by business rules.
4. Challenge completion must be verifiable.
5. Referral rewards require qualification.
6. Redemption history is immutable.
7. Subscription billing remains independent from wallet balance.
8. Gamification features should remain modular.
9. Loyalty collections should remain loosely coupled.
10. Future loyalty features must integrate without restructuring existing collections.

---

# Future Expansion

The current schema intentionally leaves room for future capabilities.

Examples include:

- AI-powered personalized rewards
- Dynamic campaigns
- Customer segmentation
- Tier-exclusive offers
- Limited-time events
- Geo-based promotions
- Partner rewards
- Coffee passport
- Seasonal loyalty programs
- Multi-brand ecosystem

Future features should extend the existing schema rather than replacing it.

---

End of Part 5.

---

# Administration & System Collections

The Coffee Membership platform requires dedicated collections to support business operations, administration, application configuration, and future scalability.

Administrative collections are not customer-facing.

They exist to support internal operations, feature management, reporting, and platform governance.

Only authorized administrative roles may modify these collections.

---

# Administrative Domain

```
Admin

↓

Promotions

↓

Notifications

↓

App Settings

↓

Feature Flags

↓

Audit Logs

↓

System Configuration
```

These collections are maintained independently from customer data.

---

# Promotions Collection

Collection Path

```
promotions/{promotionId}
```

Purpose:

Stores all promotional campaigns created by administrators.

---

## Fields

| Field | Type |
|--------|------|
| promotionId | String |
| title | String |
| description | String |
| category | String |
| bannerImage | String |
| discountType | String |
| discountValue | Number |
| minimumPurchase | Number |
| maximumDiscount | Number |
| active | Boolean |
| priority | Number |
| validFrom | Timestamp |
| validUntil | Timestamp |
| createdBy | String |
| createdAt | Timestamp |
| updatedAt | Timestamp |

---

# Promotion Categories

Suggested categories:

```
seasonal

holiday

birthday

flash_sale

new_menu

member_only

cashback

bundle

event

partner
```

Categories remain configurable.

---

# Notification Collection

Collection Path

```
notifications/{notificationId}
```

Purpose:

Stores push notifications, in-app notifications, and future scheduled campaigns.

---

## Fields

| Field | Type |
|--------|------|
| notificationId | String |
| title | String |
| body | String |
| imageUrl | String |
| targetType | String |
| targetId | String |
| scheduleAt | Timestamp |
| sentAt | Timestamp |
| deliveryStatus | String |
| createdBy | String |
| createdAt | Timestamp |

---

# Notification Target Types

```
all_users

members

cashiers

admins

membership_tier

specific_user

customer_segment
```

Future customer segmentation should not require schema redesign.

---

# Delivery Status

```
draft

scheduled

sending

sent

failed

cancelled
```

Notifications should remain traceable after delivery.

---

# App Settings Collection

Collection Path

```
app_settings/{settingId}
```

Purpose:

Stores application-wide business configuration.

Application behavior should be configurable without modifying source code.

---

## Example Settings

```
pointConversionRate

minimumTopUp

maximumWalletBalance

maintenanceMode

rewardExpiryDays

birthdayBonus

referralBonus

defaultMembershipTier
```

---

# Suggested Document Structure

```json
{
  "key": "pointConversionRate",
  "value": 10000,
  "description": "1 point for every Rp10.000",
  "updatedBy": "...",
  "updatedAt": "..."
}
```

Every configuration change should be logged.

---

# Feature Flags Collection

Collection Path

```
feature_flags/{featureId}
```

Purpose:

Controls gradual rollout of new functionality.

---

## Fields

| Field | Type |
|--------|------|
| featureId | String |
| featureName | String |
| enabled | Boolean |
| rolloutPercentage | Number |
| minimumAppVersion | String |
| createdAt | Timestamp |
| updatedAt | Timestamp |

---

# Example Features

```
wallet

subscription

digital_stamp

ai_recommendation

coffee_passport

dynamic_pricing

gift_card

voice_order

offline_mode
```

Feature flags reduce deployment risk.

---

# Audit Logs Collection

Collection Path

```
audit_logs/{logId}
```

Purpose:

Provides a permanent record of administrative and system actions.

Audit logs should never be modified after creation.

---

## Fields

| Field | Type |
|--------|------|
| logId | String |
| actorId | String |
| actorRole | String |
| action | String |
| resourceType | String |
| resourceId | String |
| previousValue | Map |
| newValue | Map |
| ipAddress | String |
| deviceInfo | String |
| createdAt | Timestamp |

---

# Example Audit Events

Examples include:

- Promotion created
- Promotion edited
- Reward deleted
- Reward stock updated
- Membership manually upgraded
- Wallet manually adjusted
- User suspended
- Feature enabled
- Maintenance mode activated

Every significant administrative action should create an audit log.

---

# System Configuration Collection

Collection Path

```
system_config/{configId}
```

Purpose:

Stores operational configuration used by backend services.

Examples:

```
latest_app_version

minimum_supported_version

api_timeout

maintenance_message

firebase_region

scheduled_jobs
```

These values are managed by system administrators.

---

# Future Analytics Collection

Collection Path

```
analytics/{analyticsId}
```

Purpose:

Stores precomputed business metrics when required for dashboard performance.

Possible metrics:

- Daily revenue
- Monthly revenue
- Active members
- Reward redemption rate
- Retention rate
- Average spending
- New registrations

Raw business data remains the authoritative source.

---

# Future Customer Segments Collection

Collection Path

```
customer_segments/{segmentId}
```

Purpose:

Groups customers dynamically for targeted marketing.

Examples:

```
High Value

Inactive

New Member

Gold Members

Birthday This Month

Frequent Buyers

Coffee Lovers

Weekend Visitors
```

Segments enable personalized campaigns.

---

# Administration Ownership

| Collection | Owner Service |
|------------|---------------|
| promotions | PromotionService |
| notifications | NotificationService |
| app_settings | AdminService |
| feature_flags | AdminService |
| audit_logs | System |
| system_config | System |
| analytics | AnalyticsService |
| customer_segments | CRMService |

Business ownership must remain explicit.

---

# Security Rules

Administrative collections require elevated permissions.

| Role | Read | Write |
|------|------|-------|
| Member | Limited | No |
| Cashier | Limited | No |
| Admin | Yes | Yes |
| Super Admin | Full | Full |
| System | Full | Full |

Sensitive collections should never be writable by client applications directly.

---

# Configuration Principles

Application behavior should be configurable.

Avoid hardcoding values such as:

- Point conversion
- Membership thresholds
- Reward expiry
- Maintenance mode
- Referral bonus
- Birthday bonus
- Wallet limits

Configuration belongs in Firestore.

---

# Audit Principles

Every administrative operation should answer:

- Who performed the action?
- What changed?
- When did it happen?
- Which resource was affected?
- What was the previous value?
- What is the new value?

Auditability is a mandatory business requirement.

---

# Administration Principles

Every engineer and AI Agent should remember:

1. Administrative data is separate from customer data.
2. Configuration should be data-driven.
3. Feature rollout should use feature flags.
4. Promotions are managed independently.
5. Notifications are fully traceable.
6. Audit logs are immutable.
7. System configuration belongs in dedicated collections.
8. Analytics should derive from operational data.
9. Customer segmentation should remain modular.
10. Administrative operations require strict access control.

---

End of Part 6.

---

# Data Relationships & Consistency Strategy

The Coffee Membership platform consists of multiple independent business collections.

Although these collections are stored separately, they are logically connected through well-defined relationships.

Maintaining consistency across these collections is one of the primary responsibilities of the business service layer.

Firestore does not enforce relational integrity.

Therefore, application services must enforce business consistency.

---

# Relationship Philosophy

The platform follows a reference-based architecture.

Collections should reference related documents using identifiers rather than embedding large amounts of duplicated data.

Preferred:

```
transaction

↓

userId

↓

rewardId

↓

promotionId
```

Avoid embedding complete user or reward objects inside transaction documents.

---

# Relationship Overview

```
User
│
├──────────────┐
│              │
│              ▼
│        Membership
│
│
├──────────────┐
│              ▼
│        Transaction
│              │
│              ├──────────────► Wallet Transaction
│              │
│              ├──────────────► Point Transaction
│              │
│              ├──────────────► Membership Evaluation
│              │
│              ├──────────────► Challenge Progress
│              │
│              └──────────────► Notification
│
├──────────────► Reward Redemption
│
├──────────────► Referral
│
└──────────────► Challenge Progress
```

Every relationship originates from a verified business event.

---

# Primary Relationships

The following relationships define the core business model.

| Parent | Child | Relationship |
|---------|-------|--------------|
| User | Transactions | One-to-many |
| User | Wallet Transactions | One-to-many |
| User | Point Transactions | One-to-many |
| User | Membership History | One-to-many |
| User | Reward Redemptions | One-to-many |
| User | Challenge Progress | One-to-many |
| User | Notifications | One-to-many |
| User | Referrals | One-to-many |

The `users` collection is the central aggregate root.

---

# Foreign Key Strategy

Firestore has no foreign key constraints.

Instead, related documents reference each other using IDs.

Example:

```json
{
  "userId": "uid123",
  "rewardId": "reward001",
  "promotionId": "promo2026"
}
```

Referenced documents must exist before references are created.

Business services are responsible for validation.

---

# Source of Truth

Every business value has exactly one authoritative source.

Examples:

| Business Value | Source of Truth |
|----------------|-----------------|
| Wallet Balance | users.walletBalance |
| Wallet History | wallet_transactions |
| Loyalty Points | users.loyaltyPoints |
| Point History | point_transactions |
| Membership Tier | users.membershipTier |
| Membership Events | membership_history |
| Reward Stock | rewards.stock |
| Transaction History | transactions |

Duplicate ownership is prohibited.

---

# Denormalization Strategy

Firestore favors selective denormalization for performance.

Only duplicate data when:

- It significantly improves read performance.
- It avoids expensive client-side joins.
- It does not become the primary source of truth.

Example:

Transaction snapshot:

```json
{
  "userId": "...",
  "membershipTierAtPurchase": "gold",
  "customerName": "John Doe"
}
```

These fields preserve historical context even if the user's profile changes later.

---

# Snapshot Fields

Certain business values should be copied into historical records.

Examples include:

- Membership tier at purchase
- Promotion title
- Product price
- Reward title
- Cashier name

Snapshots preserve historical accuracy.

---

# Transactional Consistency

Multiple related updates should execute atomically whenever required.

Example:

```
Transaction Created

↓

Wallet Updated

↓

Points Added

↓

Membership Evaluated

↓

History Recorded
```

If one critical operation fails, the entire business process should fail.

Firestore Transactions should be used when strong consistency is required.

---

# WriteBatch Strategy

Use Firestore WriteBatch when:

- Multiple independent documents are created together.
- No document values depend on each other during execution.

Example:

```
Create Notification

+

Create Audit Log

+

Create Challenge Progress
```

All writes should succeed together.

---

# Firestore Transaction Strategy

Use Firestore Transactions when reading and writing dependent data.

Example:

```
Read Current Wallet Balance

↓

Calculate New Balance

↓

Update Wallet

↓

Create Wallet Transaction
```

Transactions prevent race conditions.

---

# Optimistic Updates

UI may temporarily display optimistic results.

However:

Business confirmation should always come from Firestore.

Example:

```
Show Loading

↓

Display Pending

↓

Firestore Success

↓

Update UI
```

Never assume writes always succeed.

---

# Event Ordering

Business events should occur in predictable order.

Purchase example:

```
Payment

↓

Transaction

↓

Wallet

↓

Points

↓

Membership

↓

Challenge

↓

Notification

↓

Analytics
```

Changing event order may produce inconsistent business state.

---

# Cascading Operations

Some events trigger additional business actions.

Example:

```
Reward Redeemed

↓

Point Deduction

↓

Point History

↓

Reward Redemption

↓

Notification

↓

Analytics
```

These cascades belong inside business services.

---

# Duplicate Prevention

Services should prevent duplicate processing.

Examples:

- Double payment
- Double reward claim
- Duplicate referral reward
- Duplicate birthday bonus

Idempotent operations are preferred.

---

# Conflict Resolution

If conflicting writes occur:

Priority:

```
Firestore Transaction

↓

Latest Verified State

↓

Business Rules

↓

Retry
```

Never silently overwrite critical business data.

---

# Consistency Monitoring

Business services should periodically verify consistency.

Examples:

- Wallet balance equals wallet history.
- Loyalty points equal point history.
- Membership tier matches lifetime spending.
- Reward stock never negative.
- Challenge progress never exceeds target.

Detected inconsistencies should be logged.

---

# Relationship Principles

Every engineer and AI Agent should remember:

1. Collections communicate through references.
2. Every business value has one source of truth.
3. Historical records use snapshots when appropriate.
4. Strong consistency requires Firestore Transactions.
5. Independent writes should use WriteBatch.
6. Event ordering must remain predictable.
7. Cascading operations belong in business services.
8. Idempotency prevents duplicate processing.
9. Denormalization is intentional, not accidental.
10. Business consistency is more important than implementation convenience.

---

End of Part 7.

---

# Firestore Security Strategy

Security is a fundamental architectural requirement of the Coffee Membership platform.

Cloud Firestore Security Rules are the first layer of defense against unauthorized access.

Business services provide the second layer of validation.

The client application should never be considered trusted.

Every read and write request must be explicitly authorized.

---

# Security Philosophy

The platform follows the principle of least privilege.

Every authenticated user should receive only the minimum permissions necessary to perform their role.

No role should receive unrestricted database access.

Security rules should deny access by default and allow only explicitly permitted operations.

---

# Security Layers

```
Flutter Client

↓

Firebase Authentication

↓

Firestore Security Rules

↓

Business Services

↓

Cloud Firestore
```

Security should never depend solely on client-side validation.

---

# User Roles

The platform currently defines the following roles.

```
member

cashier

admin

super_admin (future)

system
```

Each role has different responsibilities and permissions.

---

# Access Matrix

| Collection | Member | Cashier | Admin | Super Admin | System |
|------------|--------|---------|-------|-------------|--------|
| users | Own | Limited | Yes | Full | Full |
| transactions | Own | Assigned | Full | Full | Full |
| wallet_transactions | Own | No | Read | Full | Full |
| point_transactions | Own | No | Read | Full | Full |
| memberships | Own | Read | Full | Full | Full |
| membership_history | Own | Read | Full | Full | Full |
| rewards | Read | Read | Full | Full | Full |
| reward_redemptions | Own | Read | Full | Full | Full |
| promotions | Read | Read | Full | Full | Full |
| challenges | Read | Read | Full | Full | Full |
| challenge_progress | Own | Read | Full | Full | Full |
| referrals | Own | Read | Full | Full | Full |
| notifications | Own | No | Full | Full | Full |
| app_settings | Read | Read | Full | Full | Full |
| feature_flags | Read | Read | Full | Full | Full |
| audit_logs | No | No | Read | Full | Full |

This matrix serves as the reference for Firestore Security Rules.

---

# User Document Protection

Members may edit only a limited set of profile fields.

Allowed:

- displayName
- phoneNumber
- dateOfBirth
- photoUrl
- preferredLanguage
- notificationEnabled
- darkMode
- marketingConsent

Protected fields include:

- role
- walletBalance
- loyaltyPoints
- lifetimePoints
- membershipTier
- lifetimeSpending
- successfulReferrals
- accountStatus

Protected fields may only be updated through authorized services.

---

# Financial Data Protection

The following collections must never be writable directly by client applications.

```
transactions

wallet_transactions

point_transactions

payment_transactions
```

Financial records are created only through server-side business logic or trusted service workflows.

Clients may read only data they are authorized to access.

---

# Administrative Protection

Administrative collections include:

- promotions
- app_settings
- feature_flags
- audit_logs
- system_config

Only administrators or system services may modify these collections.

Members must never have write access.

---

# Reward Protection

Reward stock is a business-controlled resource.

Clients must never:

- reduce stock,
- increase stock,
- create rewards,
- delete rewards.

Reward inventory changes occur only through RewardService.

---

# Membership Protection

Membership tier changes must occur only through MembershipService or authorized administrators.

Clients must never update:

- membershipTier
- membershipActive
- lifetimeSpend

Membership upgrades and downgrades are business events.

---

# Wallet Protection

Wallet balance must never be editable by clients.

Every wallet modification requires:

1. Business validation.
2. Wallet history creation.
3. Audit logging (when applicable).

The balance stored in the user document is not the source of truth for history.

---

# Loyalty Point Protection

Point updates must always:

- validate business rules,
- create a point transaction,
- update current balance,
- preserve history.

Clients must never add or remove points directly.

---

# Notification Protection

Members may:

- read their own notifications,
- mark notifications as read (if implemented).

Members must not:

- create notifications,
- delete notifications,
- broadcast messages.

Notification creation belongs to NotificationService.

---

# Feature Flag Protection

Feature flags affect application behavior.

Only administrators may:

- enable features,
- disable features,
- change rollout percentages.

Clients may read feature flags but must never modify them.

---

# Audit Log Protection

Audit logs are immutable.

Rules:

- Never update.
- Never delete.
- Only append.

Audit history is permanent.

---

# Validation Rules

Security Rules should validate:

- Authentication state.
- User role.
- Document ownership.
- Allowed field updates.
- Required field presence.
- Data types (where practical).
- Resource existence (when required).

Business validation that cannot be expressed in Security Rules belongs in the service layer.

---

# Common Attack Scenarios

The platform should prevent attacks such as:

- Changing user role.
- Editing wallet balance.
- Granting loyalty points.
- Redeeming rewards without sufficient points.
- Reading another user's private data.
- Creating fake transactions.
- Modifying audit logs.
- Replaying duplicate reward claims.

Security Rules and business services should work together to mitigate these risks.

---

# Server-Owned Operations

The following operations should be considered server-owned.

- Wallet updates.
- Loyalty calculations.
- Membership evaluation.
- Referral rewards.
- Reward redemption.
- Analytics aggregation.
- Audit logging.
- Scheduled jobs.

Clients may request these actions but should not execute them directly.

---

# Security Principles

Every engineer and AI Agent should remember:

1. Deny by default.
2. Grant the minimum required access.
3. Validate ownership.
4. Protect financial data.
5. Protect business-controlled fields.
6. Separate authentication from authorization.
7. Never trust the client.
8. Preserve audit integrity.
9. Keep sensitive operations inside business services.
10. Treat Firestore Security Rules and service-layer validation as complementary layers of defense.

---

End of Part 8.

---

# Database Evolution & Migration Strategy

The Coffee Membership platform is expected to evolve continuously.

New business requirements, customer experiences, integrations, and services will be introduced over time.

The Firestore schema must therefore be designed for long-term evolution without disrupting existing data or application behavior.

Backward compatibility should always be prioritized.

---

# Evolution Philosophy

The database is a living system.

Changes should be incremental rather than disruptive.

Existing applications must continue to function whenever possible after schema updates.

New features should extend the schema instead of replacing existing structures.

---

# Schema Versioning

Each document may optionally include a schema version.

Example:

```json
{
  "schemaVersion": 1
}
```

Future migrations may increase this value.

Example:

```
Version 1

↓

Version 2

↓

Version 3
```

Business services should remain compatible with older versions during migration periods.

---

# Backward Compatibility

Never remove existing fields immediately.

Instead:

```
Old Field

↓

Deprecated

↓

Migration

↓

Replacement

↓

Removal (Future)
```

This minimizes disruption for deployed applications.

---

# Field Deprecation Policy

When a field becomes obsolete:

1. Mark it as deprecated in documentation.
2. Stop using it in new code.
3. Migrate existing data.
4. Monitor production.
5. Remove only after confirmation.

Deprecated fields should remain readable until migration completes.

---

# Collection Evolution

Existing collections should remain stable.

New business capabilities should normally introduce new collections rather than restructuring existing ones.

Preferred:

```
users

transactions

subscriptions

coffee_passports

gift_cards
```

Avoid placing unrelated business concepts into existing collections.

---

# Adding New Fields

New optional fields may be introduced safely.

Example:

```
Before

displayName

phoneNumber

↓

After

displayName

phoneNumber

preferredStore

favoriteDrink

marketingConsent
```

Older application versions should ignore unknown fields gracefully.

---

# Removing Fields

Field removal is the final step of a migration.

Before removal:

- Verify migration completion.
- Verify production stability.
- Verify application compatibility.

Never delete fields simply because they are no longer actively used.

---

# Document Growth

Firestore documents have size limits.

Avoid creating documents that continuously grow.

Example:

Avoid:

```
user

↓

transactionHistory[]

↓

10000 items
```

Preferred:

```
users

↓

transactions
```

Collections scale better than ever-growing arrays.

---

# Large Data Strategy

Use dedicated collections for:

- Transactions
- Notifications
- Audit Logs
- Wallet History
- Point History
- Analytics

Large datasets should never accumulate inside user documents.

---

# Future Business Modules

The architecture intentionally reserves space for future modules.

Potential additions include:

```
Gift Cards

Subscriptions

Coffee Passport

Partner Rewards

Digital Coupons

Corporate Accounts

Store Inventory

Table Reservations

Delivery Integration

AI Recommendations

CRM

Marketing Automation
```

Each module should remain independent.

---

# Multi-Outlet Expansion

Current versions may support a single business location.

Future expansion should support:

```
Outlet

↓

Branch

↓

Region

↓

Country
```

Collections should include optional identifiers such as:

```
outletId

branchId

regionId
```

Future scaling should not require schema redesign.

---

# Internationalization

Future deployments may require:

- Multiple currencies.
- Multiple languages.
- Regional pricing.
- Local taxation.
- Regional promotions.

Business values should remain configurable.

Avoid assumptions tied to a single market.

---

# Migration Strategy

Schema migrations should follow predictable stages.

```
Planning

↓

Development

↓

Testing

↓

Migration Script

↓

Production Deployment

↓

Monitoring

↓

Cleanup
```

Migration should never occur directly in production without validation.

---

# Migration Principles

Migration scripts should be:

- Idempotent.
- Resumable.
- Logged.
- Safe to retry.

Scripts should skip already migrated documents.

---

# Data Integrity Verification

After every migration:

Verify:

- Document count.
- Required fields.
- Relationship consistency.
- Financial consistency.
- Membership consistency.
- Reward consistency.

Unexpected differences should generate reports.

---

# Legacy Support

Business services should temporarily support legacy documents during transition periods.

Example:

```
Old Schema

↓

Adapter

↓

New Business Logic
```

Compatibility layers simplify gradual migrations.

---

# Documentation Requirements

Every schema change should update:

- ARCHITECTURE.md
- FIRESTORE_SCHEMA.md
- CHANGELOG.md
- API_FLOW.md (if affected)

Documentation is part of the implementation.

---

# Evolution Principles

Every engineer and AI Agent should remember:

1. Extend before replacing.
2. Preserve backward compatibility.
3. Version documents when necessary.
4. Prefer new collections over unrelated modifications.
5. Deprecate before deleting.
6. Keep migrations repeatable and idempotent.
7. Validate data after every migration.
8. Plan for multi-outlet and international growth.
9. Update documentation with every schema change.
10. Design today's schema with tomorrow's features in mind.

---

# Long-Term Vision

The database should be capable of supporting future business growth without requiring a complete redesign.

The target architecture should comfortably accommodate:

- Millions of users.
- Multiple outlets.
- Multiple brands.
- Multiple countries.
- AI-powered personalization.
- Enterprise analytics.
- Advanced loyalty programs.
- External integrations.
- Continuous feature expansion.

Scalability should be considered a core architectural requirement rather than a future enhancement.

---

End of Part 9.

---

# Firestore Design Standards

This section defines the mandatory standards that every engineer and AI Agent must follow when extending or modifying the Firestore database.

The objective is to maintain a scalable, secure, and maintainable database architecture throughout the lifetime of the Coffee Membership platform.

These standards apply to every existing and future collection.

---

# Naming Convention

Collection names must use:

- lowercase
- snake_case
- plural nouns

Examples:

```
users

transactions

wallet_transactions

point_transactions

reward_redemptions

challenge_progress

feature_flags
```

Avoid:

```
Users

User

RewardHistory

WalletHistory

MyCollection
```

Consistency improves maintainability.

---

# Document Naming

Document IDs should be:

- generated automatically whenever possible
- immutable
- unique

Human-readable identifiers may be stored separately.

Example:

```
Document ID

aBc123xyz

↓

orderNumber

TRX-2026-000145
```

Business identifiers are not replacements for document IDs.

---

# Field Naming

Field names must use:

```
camelCase
```

Examples:

```
displayName

walletBalance

membershipTier

rewardPoints

createdAt

updatedAt
```

Avoid abbreviations unless widely accepted.

---

# Timestamp Convention

Every business document should include:

```
createdAt

updatedAt
```

Additional timestamps may be added when required.

Examples:

```
redeemedAt

paidAt

completedAt

expiredAt

deletedAt
```

All timestamps should use Firestore Timestamp.

---

# Status Fields

Avoid Boolean flags when representing business workflows.

Preferred:

```
paymentStatus

↓

pending

paid

failed

refunded
```

Instead of:

```
isPaid = true
```

Status values scale better as business rules evolve.

---

# Soft Delete Strategy

Business data should rarely be physically deleted.

Preferred:

```
active

deletedAt

deletedBy

deletionReason
```

Soft deletion preserves history and simplifies recovery.

---

# Ownership

Every collection should have a clearly defined owner.

Example:

| Collection | Owner |
|------------|-------|
| users | UserService |
| transactions | TransactionService |
| rewards | RewardService |
| promotions | PromotionService |

Business ownership should never be ambiguous.

---

# Single Responsibility

Each collection should represent exactly one business concept.

Good example:

```
transactions

wallet_transactions

point_transactions
```

Poor example:

```
history
```

Ambiguous collections create maintenance problems.

---

# Document Size

Avoid storing excessive data inside a single document.

Large lists belong in subcollections or separate collections.

Example:

Good:

```
users

↓

transactions
```

Bad:

```
users

↓

transactions[]

5000 items
```

Firestore performs better with normalized collection structures.

---

# Business Logic Separation

Collections store data.

Business rules belong in services.

Avoid implementing business calculations inside UI code.

Preferred architecture:

```
UI

↓

Service

↓

Repository (future)

↓

Firestore
```

The database should never become the place where business logic is duplicated.

---

# Required Metadata

Every important document should include metadata where applicable.

Suggested fields:

```
createdBy

updatedBy

createdAt

updatedAt

schemaVersion
```

Metadata improves traceability.

---

# Future Compatibility

Every new collection should answer these questions before implementation:

- Who owns this data?
- What business problem does it solve?
- What is the source of truth?
- Can it scale?
- Is it secure?
- Can it evolve?
- Does it duplicate another collection?
- Is historical data preserved?
- Does it require indexes?
- Does it require audit logging?

If these questions cannot be answered clearly, the design should be reviewed.

---

# AI Agent Responsibilities

Whenever the AI Agent introduces a new Firestore collection, it must:

1. Update `FIRESTORE_SCHEMA.md`.
2. Update `ARCHITECTURE.md` if architecture changes.
3. Update `CHANGELOG.md`.
4. Review Firestore Security Rules impact.
5. Identify required indexes.
6. Define ownership.
7. Define source of truth.
8. Define relationships.
9. Preserve backward compatibility.
10. Avoid introducing technical debt.

Documentation is considered part of the implementation.

---

# Firestore Review Checklist

Before creating or modifying any collection, verify:

- Collection naming follows standards.
- Field names use camelCase.
- Timestamps are included.
- Ownership is defined.
- Security impact is evaluated.
- Relationships are documented.
- Source of truth is identified.
- Required indexes are known.
- Business logic remains inside services.
- Documentation is updated.

No Firestore change should be merged without completing this checklist.

---

# Firestore Principles

The Coffee Membership platform follows these guiding principles:

1. Security first.
2. Simplicity over cleverness.
3. Scalability by design.
4. One source of truth.
5. Immutable financial history.
6. Explicit ownership.
7. Configuration over hardcoding.
8. Backward compatibility.
9. Documentation-driven development.
10. Continuous evolution without disruption.

These principles are mandatory for all future development.

---

---

# Phase 2 Collections

The following collections were introduced during Phase 2 — Core Platform.

These collections support wallet management, coupon campaigns, loyalty tier progression, digital stamp cards, and membership history tracking.

---

# Coupons Collection

Collection Path:
```
coupons/{couponId}
```

## Purpose

Stores promotional coupon definitions.

Each coupon represents a discount offer that customers can apply to their purchases.

## Fields

| Field | Type | Required | Description |
|--------|------|----------|-------------|
| code | String | Yes | Unique coupon code |
| title | String | Yes | Display name |
| description | String | Yes | Coupon details |
| type | String | Yes | `fixed` or `percentage` |
| discountValue | Number | Yes | Discount amount or percentage |
| productId | String | No | Specific product restriction |
| minPurchase | Number | Yes | Minimum order value |
| startDate | Timestamp | Yes | Campaign start |
| endDate | Timestamp | Yes | Campaign end |
| isActive | Boolean | Yes | Visibility toggle |
| maxUsage | Number | Yes | Total usage limit |
| currentUsage | Number | Yes | Times used |
| createdAt | Timestamp | Yes | Creation timestamp |

---

# Stamp Cards Collection

Collection Path:
```
stamp_cards/{stampCardId}
```

## Purpose

Tracks digital stamp collection for each customer.

Customers earn stamps with purchases and receive a free reward after collecting 8 stamps.

## Fields

| Field | Type | Required | Description |
|--------|------|----------|-------------|
| userId | String | Yes | Customer UID |
| totalStamps | Number | Yes | Lifetime stamps accumulated |
| maxStamps | Number | Yes | Stamps needed for free reward (default: 8) |
| currentStamps | Number | Yes | Current progress |
| freeRewardClaimed | Number | Yes | Total rewards claimed |
| lastStampAt | Timestamp | No | Last stamp timestamp |
| createdAt | Timestamp | Yes | Creation timestamp |

---

# Membership History Collection

Collection Path:
```
membership_history/{historyId}
```

## Purpose

Records every membership tier change.

Provides an audit trail for tier upgrades and downgrades.

## Fields

| Field | Type | Required | Description |
|--------|------|----------|-------------|
| userId | String | Yes | Customer UID |
| oldTier | String | Yes | Previous tier |
| newTier | String | Yes | New tier |
| totalSpending | Number | Yes | Spending at change time |
| changedAt | Timestamp | Yes | Change timestamp |

---

# Audit Logs Collection

Collection Path:
```
audit_logs/{logId}
```

## Purpose

Records administrative actions for accountability and traceability.

## Fields

| Field | Type | Required | Description |
|--------|------|----------|-------------|
| action | String | Yes | Action description |
| targetUid | String | Yes | Affected user |
| adminUid | String | Yes | Admin who performed action |
| changes | Map | No | Details of changes |
| timestamp | Timestamp | Yes | Action timestamp |

---

# Final Vision

The Firestore database is not merely a storage layer.

It is the operational backbone of the Coffee Membership platform.

A well-designed schema enables:

- reliable financial processing,
- robust loyalty management,
- secure administration,
- scalable architecture,
- maintainable code,
- future integrations,
- AI-driven personalization,
- and sustainable long-term growth.

Every change to the database should strengthen these goals rather than compromise them.

This document serves as the authoritative reference for all Firestore design decisions across the project.

---

**End of FIRESTORE_SCHEMA.md**