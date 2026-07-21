# API FLOW
## Coffee Membership Application

Version : 1.0

Status : Living Documentation

---

# Purpose

This document defines how every layer inside the Coffee Membership application communicates.

Although the project currently uses Firebase directly rather than a traditional REST API, every interaction between UI, Services, Firestore, Firebase Authentication, Cloud Storage, Cloud Messaging, and future external services is treated as an API flow.

The objective is to ensure that every business operation follows a predictable, maintainable, secure, and scalable execution path.

This document is the authoritative reference for all service communication throughout the project.

---

# API Design Philosophy

The application follows a layered architecture.

```
Presentation Layer

↓

Business Service Layer

↓

Repository Layer (Future)

↓

Firebase Services

↓

Cloud Firestore

↓

Infrastructure
```

Each layer has clearly defined responsibilities.

A layer should never bypass another layer without explicit architectural justification.

---

# Core Principles

Every API flow should follow these principles.

1. Single Responsibility
2. One Source of Truth
3. Explicit Ownership
4. Stateless Service Communication
5. Secure by Default
6. Fail Gracefully
7. Retry Only When Safe
8. Idempotent Operations
9. Event-Driven Thinking
10. Documentation-Driven Development

Every new service introduced into the project must comply with these principles.

---

# Service Communication Rules

The Presentation Layer (Flutter UI) must never communicate directly with Firebase services.

Allowed communication:

```
Screen

↓

Controller (Future)

↓

Service

↓

Repository (Future)

↓

Firebase
```

Current project structure:

```
Screen

↓

Service

↓

Firebase
```

When Repository and Controller layers are introduced in the future, business logic should migrate without affecting UI behavior.

---

# Layer Responsibilities

## Presentation Layer

Responsible for:

- Rendering UI
- Receiving user interaction
- Showing loading state
- Displaying success messages
- Displaying error messages
- Navigation

The Presentation Layer must never contain business calculations.

---

## Business Service Layer

Responsible for:

- Business rules
- Validation
- Firestore communication
- Authentication
- Transaction orchestration
- Financial processing
- Membership calculation
- Reward processing
- Notification triggering

Every business process belongs here.

---

## Repository Layer (Future)

Purpose:

Abstract Firebase implementation details from business services.

Future responsibilities:

- Data mapping
- Query optimization
- Local cache
- Offline synchronization
- Multiple backend support

Current implementation communicates directly through Services.

---

## Infrastructure Layer

Responsible for:

- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Firebase Messaging
- Cloud Functions (Future)
- Payment Gateway (Future)

Infrastructure should remain implementation-specific.

Business logic should never depend on Firebase-specific behavior.

---

# High-Level Communication Diagram

```
Flutter UI

↓

Business Services

↓

Firebase SDK

↓

Cloud Firestore

↓

Firebase Cloud Services
```

Future architecture:

```
Flutter UI

↓

Controller

↓

Service

↓

Repository

↓

Firebase

↓

Cloud Services
```

The architecture should evolve without changing business behavior.

---

# API Ownership

Each business domain owns its own service.

Examples:

| Domain | Owner |
|---------|-------|
| Authentication | AuthService |
| User Profile | UserService |
| Wallet | WalletService (Future) |
| Loyalty | LoyaltyService (Future) |
| Membership | MembershipService (Future) |
| Rewards | RewardService |
| Challenges | ChallengeService |
| Notifications | NotificationService |
| Promotions | PromotionService |
| Transactions | TransactionService |
| Administration | AdminService |

Ownership must remain explicit.

Services should not become "God Objects."

---

# Service Dependency Rules

Allowed:

```
RewardService

↓

TransactionService

↓

UserService
```

Avoid:

```
RewardService

↓

NotificationService

↓

RewardService
```

Circular dependencies are prohibited.

---

# Request Lifecycle

Every business request follows the same lifecycle.

```
User Action

↓

Input Validation

↓

Business Validation

↓

Authorization

↓

Database Operation

↓

Business Processing

↓

Response Generation

↓

UI Update
```

Skipping steps should be avoided.

---

# Response Philosophy

Every service method should return a predictable result.

Preferred pattern:

```
Success

↓

Data

↓

Message

↓

Metadata
```

Failure pattern:

```
Success = false

↓

Error Code

↓

Message

↓

Optional Details
```

Avoid throwing uncaught exceptions into the UI layer.

---

# Business Events

The application is event-driven.

Examples:

```
Transaction Completed

↓

Points Awarded

↓

Membership Evaluated

↓

Reward Eligibility Updated

↓

Notification Sent
```

Each business event may trigger additional processes.

Business events should remain deterministic.

---

# Asynchronous Processing

Most Firebase operations are asynchronous.

Services should:

- await all asynchronous operations,
- handle exceptions,
- avoid race conditions,
- avoid nested callback chains.

Prefer readable async/await syntax.

---

# API Flow Categories

Business flows are grouped into several categories.

1. Authentication
2. Customer Operations
3. Cashier Operations
4. Administrative Operations
5. Financial Operations
6. Loyalty Operations
7. Notification Operations
8. Background Processing

Each category will be documented separately in the following sections.

---

# AI Agent Responsibilities

Whenever a new feature introduces a new business flow, the AI Agent must:

1. Update this document.
2. Identify the service owner.
3. Define request lifecycle.
4. Define validation rules.
5. Define business events.
6. Define failure scenarios.
7. Define security considerations.
8. Preserve backward compatibility.

API documentation is considered part of the implementation.

---

# Guiding Principles

The API layer exists to enforce business consistency.

UI should never make business decisions.

Services should never bypass validation.

Infrastructure should never dictate business rules.

Every business operation must have a clear owner, a predictable lifecycle, and documented responsibilities.

This philosophy applies to all existing and future application features.

---

End of Part 1.

---

# Authentication Flow

Authentication is the entry point into the Coffee Membership ecosystem.

Authentication consists of several coordinated processes rather than a single login request.

Authentication must always be handled through AuthService.

The UI must never communicate directly with Firebase Authentication.

---

# Authentication Responsibilities

AuthService is responsible for:

- User registration
- Email login
- Google Sign-In
- Password reset
- Session validation
- Logout
- User document initialization
- Role verification
- Account status validation
- Token refresh
- Authentication event broadcasting

Authentication should remain isolated from unrelated business logic.

---

# Supported Authentication Methods

Current methods:

```
Email + Password

Google Sign-In
```

Future methods:

```
Apple Sign-In

Phone OTP

Magic Link

Passkey Authentication

Corporate Login
```

Adding authentication providers should not require changes to business flows.

---

# Login Flow

```
User

↓

Login Screen

↓

Input Validation

↓

AuthService.login()

↓

Firebase Authentication

↓

Authentication Success

↓

Load User Profile

↓

Validate Account Status

↓

Validate User Role

↓

Update Session

↓

Update FCM Token

↓

Navigate by Role
```

Each step should complete successfully before continuing.

---

# Registration Flow

```
User

↓

Register Screen

↓

Input Validation

↓

Duplicate Email Check

↓

Duplicate Username Check

↓

AuthService.register()

↓

Firebase Authentication

↓

Create User Document

↓

Generate Referral Code

↓

Initialize Membership

↓

Initialize Wallet

↓

Initialize Loyalty

↓

Store Metadata

↓

Navigate to Home
```

Registration is complete only after the Firestore user document has been created successfully.

---

# Password Reset Flow

```
Forgot Password Screen

↓

Email Validation

↓

Firebase Auth

↓

Password Reset Email

↓

Success Message
```

No user data should be modified during password reset.

---

# Google Sign-In Flow

```
Google Login

↓

Google Authentication

↓

Firebase Authentication

↓

Existing User?

├── Yes

│     ↓

│ Load User Profile

│

└── No

      ↓

Create User Document

↓

Initialize Account

↓

Navigate
```

Google accounts should follow the same initialization process as email registrations.

---

# User Initialization

New users require default business values.

Initialize:

```
Wallet Balance

↓

Loyalty Points

↓

Membership Tier

↓

Referral Code

↓

Referral Count

↓

Lifetime Spending

↓

Notification Preferences

↓

Application Settings
```

Initialization should be centralized.

---

# Account Status Validation

Before allowing access:

Verify:

```
Account Exists

↓

Account Active

↓

Email Verified (Optional)

↓

Role Exists

↓

Profile Complete
```

Blocked accounts must never reach the application dashboard.

---

# Role-Based Routing

After successful authentication:

```
Role

↓

Member

↓

Main Navigation
```

```
Role

↓

Cashier

↓

Cashier Dashboard
```

```
Role

↓

Admin

↓

Admin Dashboard
```

Future:

```
Super Admin

↓

Back Office
```

Routing decisions belong to AuthService or AppRouter.

---

# Session Management

Session lifecycle:

```
Login

↓

Session Created

↓

Session Restored

↓

Token Refresh

↓

Logout

↓

Session Destroyed
```

The application should restore sessions automatically whenever possible.

---

# Authentication State Listener

The application should observe authentication changes continuously.

Example:

```
App Launch

↓

Firebase Auth Listener

↓

Authenticated?

├── Yes

│

│ Load Profile

│

└── No

↓

Guest Screen
```

Navigation should react automatically to authentication state.

---

# FCM Token Registration

After login:

```
Authenticated

↓

Retrieve Device Token

↓

Store Token

↓

Update Last Login

↓

Continue
```

The latest device token should always be associated with the authenticated user.

---

# Last Login Tracking

Successful authentication should update:

```
lastLoginAt

lastLoginDevice

lastLoginPlatform

lastAppVersion
```

These values support analytics and security monitoring.

---

# Logout Flow

```
Logout Requested

↓

Confirmation Dialog

↓

Remove Local Cache

↓

Remove Session

↓

Firebase Sign Out

↓

Clear Navigation

↓

Guest Screen
```

Logout should completely clear authenticated state.

---

# Authentication Errors

Expected failures include:

- Invalid credentials
- Network unavailable
- User not found
- Wrong password
- Disabled account
- Too many requests
- Token expired
- Session invalid
- Firebase unavailable

Each failure should generate user-friendly messages.

---

# Security Validation

Authentication should verify:

- User identity
- Account status
- Role assignment
- Session validity
- Device token
- Required profile fields

Authentication alone does not authorize business actions.

Authorization belongs to business services.

---

# Authentication Events

Authentication may trigger business events.

Examples:

```
First Login

↓

Welcome Notification

↓

Analytics Event
```

```
Successful Login

↓

Update Last Login

↓

Refresh Token

↓

Sync Profile
```

```
Logout

↓

Remove Session

↓

Clear Cache
```

Business events should remain independent from UI.

---

# AI Agent Responsibilities

Whenever authentication changes:

The AI Agent must:

1. Preserve existing authentication providers.
2. Maintain role-based routing.
3. Keep initialization centralized.
4. Avoid duplicate initialization.
5. Validate account status.
6. Update session handling.
7. Maintain FCM registration.
8. Update this document.

Authentication changes should never introduce breaking changes.

---

# Authentication Principles

Every engineer and AI Agent should remember:

1. Authentication identifies the user.
2. Authorization grants permissions.
3. Every authenticated user must have a Firestore profile.
4. Initialization occurs exactly once.
5. Sessions should restore automatically.
6. Roles determine navigation.
7. Authentication must remain provider-independent.
8. Business logic belongs outside the UI.
9. Security validation continues after login.
10. Authentication is the gateway to every other business flow.

---

End of Part 2.

---

# Customer Business Flow

The customer journey is the core business flow of the Coffee Membership platform.

Every customer interaction should pass through clearly defined business services.

The application should guide customers through a seamless, predictable, and secure experience while maintaining data consistency.

---

# Customer Journey Overview

```
App Launch

↓

Authentication

↓

Home Dashboard

↓

Browse Features

↓

Perform Business Actions

↓

Receive Rewards

↓

Track Progress

↓

Return Regularly
```

Customer engagement is a continuous lifecycle rather than isolated actions.

---

# Home Dashboard Flow

Purpose:

Provide customers with a personalized overview immediately after login.

```
Login Success

↓

Load User Profile

↓

Load Membership

↓

Load Wallet

↓

Load Loyalty Points

↓

Load Promotions

↓

Load Active Challenges

↓

Load Notifications

↓

Render Dashboard
```

Dashboard data should load asynchronously.

Independent widgets should not block each other.

---

# Membership Information Flow

```
Dashboard

↓

Membership Card

↓

Membership Service

↓

Current Tier

↓

Lifetime Spending

↓

Benefits

↓

Progress to Next Tier
```

Membership information should always reflect the latest verified business state.

---

# Wallet Flow

Wallet operations follow a dedicated business lifecycle.

```
Wallet Screen

↓

WalletService

↓

Load Balance

↓

Load History

↓

Display Transactions
```

Future top-up flow:

```
Top Up

↓

Payment Gateway

↓

Payment Verification

↓

Wallet Updated

↓

Wallet History Created

↓

Notification
```

Wallet balance must always match wallet history.

---

# Loyalty Point Flow

```
Open Loyalty Page

↓

Load Current Points

↓

Load Point History

↓

Display Available Rewards

↓

Display Upcoming Benefits
```

Point balance should never be calculated inside the UI.

---

# Transaction Flow

Customer purchase lifecycle:

```
Browse Menu

↓

Select Product

↓

Shopping Cart

↓

Order Validation

↓

Select Payment

↓

Process Payment

↓

Transaction Created

↓

Points Awarded

↓

Membership Evaluation

↓

Challenge Progress Updated

↓

Notification

↓

History Updated
```

Every completed purchase becomes the foundation for future loyalty features.

---

# Shopping Cart Flow

```
Select Product

↓

Add To Cart

↓

Update Quantity

↓

Apply Promotion

↓

Calculate Totals

↓

Checkout
```

Price calculations belong to TransactionService.

The UI only displays calculated values.

---

# Promotion Flow

```
Load Promotions

↓

Validate Active Period

↓

Validate Eligibility

↓

Display Promotion

↓

Customer Applies Promotion

↓

Promotion Validation

↓

Discount Calculation
```

Promotion validation belongs entirely to PromotionService.

---

# Reward Redemption Flow

```
Open Reward Catalog

↓

Load Rewards

↓

Select Reward

↓

Validate Points

↓

Validate Stock

↓

Redeem Reward

↓

Deduct Points

↓

Create Redemption Record

↓

Notify Customer
```

Reward stock should never become negative.

---

# Challenge Flow

```
Customer Activity

↓

ChallengeService

↓

Evaluate Active Challenges

↓

Update Progress

↓

Target Achieved?

├── No

│

│ Update Progress

│

└── Yes

↓

Grant Reward

↓

Create Point Transaction

↓

Send Notification
```

Challenge rewards must only be granted once.

---

# Referral Flow

```
Generate Referral Code

↓

Customer Shares Code

↓

New Registration

↓

Referral Validation

↓

Qualification Check

↓

Referral Reward

↓

Notification
```

Referral bonuses should never be granted before qualification.

---

# QR Membership Flow

```
Open QR Card

↓

Generate QR

↓

Encode Member Identifier

↓

Display QR

↓

Cashier Scan

↓

Validate Member

↓

Load Customer Profile
```

QR codes should never expose sensitive customer information.

Only secure identifiers should be encoded.

---

# Order History Flow

```
History Screen

↓

TransactionService

↓

Load Transactions

↓

Pagination

↓

Display History

↓

Open Detail
```

Historical data should remain immutable.

---

# Notification Flow

```
Open Notification Center

↓

NotificationService

↓

Load Notifications

↓

Display

↓

Mark As Read (Future)
```

Notifications should be synchronized across devices.

---

# Profile Management Flow

```
Profile Screen

↓

Load User Data

↓

Edit Allowed Fields

↓

Validate Input

↓

Update Profile

↓

Refresh UI
```

Protected fields must never be editable.

Examples:

- walletBalance
- loyaltyPoints
- membershipTier
- role
- accountStatus

---

# Customer Settings Flow

Future settings include:

```
Language

↓

Theme

↓

Notification Preference

↓

Marketing Consent

↓

Privacy Settings

↓

Connected Accounts
```

Preferences belong to UserService.

---

# Customer Business Events

Typical customer actions trigger business events.

Examples:

Purchase Completed

```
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

Reward Redeemed

```
Reward

↓

Point Deduction

↓

History

↓

Notification
```

Referral Completed

```
Referral

↓

Validation

↓

Bonus

↓

Notification
```

Business events should execute in deterministic order.

---

# Loading Strategy

Customer screens should prioritize perceived performance.

Recommended order:

```
Profile

↓

Membership

↓

Wallet

↓

Promotions

↓

Challenges

↓

Notifications
```

Non-critical widgets may continue loading after the dashboard appears.

---

# Failure Handling

Possible failures include:

- Network timeout
- Firestore unavailable
- Reward out of stock
- Promotion expired
- Insufficient points
- Payment failure
- Duplicate transaction
- Session expired

Services should return recoverable errors whenever possible.

---

# AI Agent Responsibilities

Whenever customer functionality changes, the AI Agent must:

1. Preserve business event order.
2. Keep calculations inside services.
3. Prevent duplicate processing.
4. Maintain historical records.
5. Protect financial integrity.
6. Preserve reward consistency.
7. Update documentation.
8. Maintain backward compatibility.

Customer flows should remain predictable and auditable.

---

# Customer Experience Principles

Every engineer and AI Agent should remember:

1. Customer actions trigger business events.
2. UI displays state but does not own business logic.
3. Financial data is immutable.
4. Loyalty is calculated, not manually assigned.
5. Every purchase contributes to long-term engagement.
6. Historical records are permanent.
7. Loading should feel responsive.
8. Failures should be recoverable.
9. Security continues after authentication.
10. Customer experience is the primary product of the platform.

---

End of Part 3.

---

# Cashier & Administrative Business Flow

The Coffee Membership platform supports multiple operational roles.

Each role has distinct responsibilities, permissions, and business workflows.

Operational roles must follow strict authorization rules and must never perform actions outside their assigned permissions.

---

# Operational Roles

Current roles:

```
Member

Cashier

Admin
```

Future roles:

```
Supervisor

Store Manager

Regional Manager

Finance

Marketing

Customer Support

Super Admin
```

Role permissions should remain configurable rather than hardcoded.

---

# Cashier Dashboard Flow

```
Cashier Login

↓

Role Verification

↓

Load Dashboard

↓

Load Today's Summary

↓

Ready For Transaction
```

Dashboard information may include:

- Today's transaction count
- Total sales
- Loyalty points issued
- Active members served
- Pending orders (future)

---

# Member Search Flow

Cashiers must identify customers before processing membership benefits.

```
Search Member

↓

Input

↓

SearchService

↓

Firestore Query

↓

Matching Results

↓

Select Member

↓

Load Member Profile
```

Supported search methods:

- QR Code
- Email
- Phone Number
- Referral Code
- Membership Number (future)

Search results should return only authorized customer information.

---

# QR Scan Flow

```
Open Scanner

↓

Scan QR

↓

Decode Identifier

↓

Validate Member

↓

Load Customer

↓

Display Profile

↓

Continue Transaction
```

QR validation should reject invalid or expired identifiers.

---

# Transaction Processing Flow

```
Customer Identified

↓

Build Cart

↓

Validate Items

↓

Apply Promotion

↓

Calculate Total

↓

Select Payment

↓

Process Payment

↓

Create Transaction

↓

Award Loyalty Points

↓

Update Membership

↓

Update Challenge Progress

↓

Generate Receipt

↓

Notify Customer
```

Every completed transaction must produce a complete audit trail.

---

# Payment Processing Flow

Current supported methods:

```
Cash

QR Payment

Card
```

Future methods:

```
Midtrans

Stripe

Apple Pay

Google Pay

Digital Wallet

Store Credit
```

Payment verification must occur before transaction completion.

---

# Receipt Generation Flow

```
Transaction Completed

↓

Generate Receipt

↓

Store Transaction

↓

Display Receipt

↓

Print (Future)

↓

Email Receipt (Future)

↓

Download PDF (Future)
```

Receipt generation should never alter financial records.

---

# Refund Flow (Future)

```
Select Transaction

↓

Verify Eligibility

↓

Manager Approval

↓

Reverse Financial Effects

↓

Adjust Loyalty

↓

Create Refund Record

↓

Notify Customer
```

Refunds should never delete the original transaction.

A separate refund record must always be created.

---

# Admin Dashboard Flow

```
Admin Login

↓

Role Verification

↓

Load Dashboard

↓

Load Statistics

↓

Display Analytics
```

Dashboard widgets may include:

- Total Members
- Total Revenue
- Active Promotions
- Active Challenges
- Reward Redemptions
- Wallet Balance Summary
- Loyalty Points Issued

---

# Member Management Flow

```
Open Members

↓

Load Users

↓

Search

↓

Filter

↓

View Detail

↓

Edit Allowed Fields

↓

Save Changes
```

Admins must never edit calculated business values manually unless explicitly authorized.

Examples:

- Lifetime Spending
- Membership Tier
- Wallet Balance
- Loyalty Points

Such changes should create audit logs.

---

# Promotion Management Flow

```
Create Promotion

↓

Validate Data

↓

Save Promotion

↓

Activate

↓

Display To Customers
```

Editing promotions should preserve historical transaction integrity.

Expired promotions must remain available for reporting.

---

# Reward Management Flow

```
Create Reward

↓

Configure Rules

↓

Define Stock

↓

Publish Reward

↓

Available To Members
```

Stock changes should be tracked in history.

---

# Challenge Management Flow

```
Create Challenge

↓

Define Target

↓

Define Reward

↓

Schedule

↓

Activate

↓

Monitor Progress
```

Challenges should never retroactively reward completed activities unless explicitly configured.

---

# Notification Broadcast Flow

```
Create Notification

↓

Choose Audience

↓

Validate Content

↓

Schedule / Send

↓

Firebase Messaging

↓

Delivery Report (Future)
```

Broadcast history should remain permanently available.

---

# Administrative Configuration Flow

Future configuration modules:

```
Membership Rules

↓

Wallet Rules

↓

Point Rules

↓

Referral Rules

↓

Subscription Rules

↓

Tax Rules

↓

Store Settings

↓

Feature Flags
```

Configuration should be data-driven whenever possible.

---

# Audit Logging

Administrative actions must generate audit events.

Examples:

```
Reward Updated

↓

Audit Log
```

```
Promotion Deleted

↓

Audit Log
```

```
Manual Point Adjustment

↓

Audit Log
```

Every administrative action affecting business data should be traceable.

---

# Operational Failure Handling

Possible failures include:

- Member not found
- QR invalid
- Duplicate payment
- Network interruption
- Firestore unavailable
- Promotion expired
- Reward unavailable
- Permission denied

Operational failures should never corrupt business data.

---

# AI Agent Responsibilities

Whenever cashier or admin functionality changes, the AI Agent must:

1. Preserve role-based authorization.
2. Protect financial integrity.
3. Generate audit logs where required.
4. Keep business logic inside services.
5. Prevent duplicate transactions.
6. Maintain immutable financial history.
7. Update documentation.
8. Preserve backward compatibility.

---

# Operational Principles

Every engineer and AI Agent should remember:

1. Cashiers execute business operations.
2. Admins configure and supervise the platform.
3. Authorization is role-dependent.
4. Financial history is immutable.
5. Administrative actions must be auditable.
6. Configuration should be data-driven.
7. Operational failures must be recoverable.
8. Historical records are permanent.
9. Business rules belong to services.
10. Operational consistency is critical to platform reliability.

---

End of Part 4.

---

# Financial & Loyalty Processing Flow

Financial processing and loyalty processing form the core business engine of the Coffee Membership platform.

Every completed purchase should trigger a predictable sequence of business events.

Financial integrity always has higher priority than customer convenience.

Business events must execute in a deterministic and auditable order.

---

# Business Event Pipeline

A successful transaction should trigger the following sequence.

```
Payment Verified

↓

Transaction Created

↓

Wallet Updated (if applicable)

↓

Point Transaction Created

↓

Reward Points Updated

↓

Membership Evaluation

↓

Challenge Evaluation

↓

Referral Evaluation

↓

Coupon Evaluation (Future)

↓

Achievement Evaluation (Future)

↓

Analytics Event

↓

Notification

↓

Dashboard Refresh
```

Each step depends on the successful completion of previous critical operations.

---

# Financial Processing Flow

Financial operations should follow this lifecycle.

```
Customer Payment

↓

Validate Payment

↓

Generate Transaction

↓

Persist Financial Record

↓

Update Related Business Modules

↓

Generate Receipt

↓

Notify Customer
```

Financial history should never be modified after completion.

---

# Wallet Processing

Wallet transactions should be immutable.

Every balance change requires a history record.

```
Wallet Action

↓

Wallet Validation

↓

Create Wallet Transaction

↓

Update Balance

↓

Generate Audit Record

↓

Notify Customer
```

Balance should never be calculated from UI state.

The source of truth is Firestore.

---

# Point Award Flow

```
Completed Purchase

↓

Transaction Amount

↓

Point Calculation Rule

↓

Create Point Transaction

↓

Update Customer Balance

↓

Update Dashboard

↓

Notification
```

Point calculation rules should remain configurable.

Avoid hardcoding conversion values.

---

# Membership Evaluation Flow

Every qualifying transaction should evaluate membership status.

```
Transaction Completed

↓

Load Lifetime Spending

↓

Calculate New Tier

↓

Tier Changed?

├── No

│

│ Finish

│

└── Yes

↓

Update Membership

↓

Grant Benefits

↓

Notify Customer
```

Membership evaluation should be automatic.

---

# Tier Upgrade Flow

```
Eligible Spending

↓

MembershipService

↓

Upgrade Tier

↓

Activate Benefits

↓

Create History

↓

Notification
```

Tier upgrades should never require manual intervention.

---

# Tier Downgrade Flow (Future)

If business rules allow tier expiration:

```
Evaluate Membership Period

↓

Eligibility Lost

↓

Downgrade Tier

↓

Update Benefits

↓

Notify Customer
```

Downgrades should be transparent to customers.

---

# Reward Redemption Pipeline

```
Reward Selected

↓

Validate Reward

↓

Validate Stock

↓

Validate Points

↓

Reserve Reward (Future)

↓

Deduct Points

↓

Create Redemption Record

↓

Reduce Inventory

↓

Notify Customer
```

Reward redemption must be atomic.

---

# Referral Processing

Referral rewards should be event-driven.

```
Referral Registration

↓

Qualification Check

↓

Business Rules

↓

Reward Referrer

↓

Reward New Customer

↓

History

↓

Notification
```

Referral abuse prevention belongs inside ReferralService.

---

# Challenge Processing

```
Business Event

↓

Active Challenge?

↓

Evaluate Progress

↓

Update Progress

↓

Target Achieved?

├── No

│

│ Continue

│

└── Yes

↓

Grant Reward

↓

History

↓

Notification
```

Challenge rewards should never be duplicated.

---

# Subscription Processing (Future)

Future subscription flow:

```
Subscription Purchase

↓

Payment

↓

Subscription Activated

↓

Membership Benefits

↓

Monthly Renewal

↓

Expiration

↓

Notification
```

Subscription logic should remain independent from loyalty points.

---

# Coupon Processing (Future)

```
Customer Checkout

↓

Load Coupons

↓

Validate Coupon

↓

Eligibility

↓

Apply Discount

↓

Create Usage History

↓

Complete Transaction
```

Coupons should always maintain redemption history.

---

# Gift Card Processing (Future)

```
Gift Card Purchase

↓

Activation

↓

Balance

↓

Usage

↓

History

↓

Expiration
```

Gift cards should behave similarly to wallet transactions.

---

# Coffee Passport Flow (Future)

```
Purchase Coffee

↓

Passport Stamp

↓

Progress

↓

Reward Threshold

↓

Grant Reward
```

Passport progression should remain immutable.

---

# Achievement System (Future)

```
Customer Activity

↓

Achievement Engine

↓

Unlock Achievement

↓

Badge Granted

↓

Notification
```

Achievements should not directly affect financial data.

---

# Analytics Event Flow

Every significant business event should generate analytics.

Examples:

```
Transaction

↓

Analytics
```

```
Reward Redemption

↓

Analytics
```

```
Tier Upgrade

↓

Analytics
```

Analytics collection should never affect user experience.

---

# Notification Trigger Flow

Business events trigger notifications.

Examples:

```
Tier Upgrade

↓

Push Notification
```

```
Reward Redeemed

↓

Notification
```

```
Wallet Top-up

↓

Notification
```

Notification failures must not roll back financial operations.

---

# Event Ordering

Recommended execution order.

```
Financial

↓

Loyalty

↓

Membership

↓

Challenge

↓

Referral

↓

Analytics

↓

Notification
```

Financial operations should always execute first.

---

# Atomic Operations

Critical business events should use Firestore Transactions or Batched Writes where appropriate.

Examples:

- Reward redemption
- Wallet deduction
- Point deduction
- Membership update
- Inventory reduction

Partial success is unacceptable for financial operations.

---

# Failure Recovery

Possible failures:

- Payment timeout
- Duplicate payment
- Point calculation failure
- Inventory conflict
- Membership update failure
- Notification failure
- Analytics failure

Critical failures should stop the transaction.

Non-critical failures should be retried asynchronously where safe.

---

# AI Agent Responsibilities

Whenever financial or loyalty features are modified, the AI Agent must:

1. Preserve transaction integrity.
2. Prevent duplicate processing.
3. Maintain immutable histories.
4. Ensure deterministic event ordering.
5. Separate financial logic from loyalty logic.
6. Keep business calculations centralized.
7. Document all new business events.
8. Maintain backward compatibility.

---

# Financial Processing Principles

Every engineer and AI Agent should remember:

1. Financial integrity has the highest priority.
2. Every balance change creates a history record.
3. Every point adjustment is traceable.
4. Loyalty events follow financial events.
5. Membership is evaluated automatically.
6. Reward redemption must be atomic.
7. Notifications are secondary to financial processing.
8. Analytics should never block transactions.
9. Historical records are immutable.
10. Every business event must be deterministic and auditable.

---

End of Part 5.

---

# Background Services & External Integration Flow

The Coffee Membership platform relies on several background services and external integrations to provide a modern, reliable, and scalable customer experience.

Background processes should execute independently from the user interface whenever possible.

The failure of a non-critical background service must not interrupt the primary business transaction.

---

# Background Processing Philosophy

Background services exist to improve:

- Performance
- Reliability
- User Experience
- Automation
- Monitoring
- Analytics
- Scalability

Background operations should remain asynchronous whenever appropriate.

---

# Background Service Categories

Current services:

```
Firebase Cloud Messaging

Local Notifications

Firestore Streams
```

Future services:

```
Cloud Functions

Payment Gateway

Email Service

SMS Gateway

Analytics

Crash Reporting

AI Recommendation Engine

Inventory Synchronization

Scheduled Jobs

Data Backup

Webhook Processing
```

Each background service should have a clearly defined responsibility.

---

# Push Notification Flow

```
Business Event

↓

NotificationService

↓

Build Notification

↓

Firebase Cloud Messaging

↓

Device

↓

Local Notification

↓

Customer Interaction
```

Notification delivery should not affect business transaction success.

---

# Local Notification Flow

```
Application Event

↓

NotificationService

↓

Schedule Notification

↓

Operating System

↓

Notification Display
```

Local notifications should support:

- Reward reminders
- Birthday reminders
- Membership expiration
- Subscription renewal
- Challenge deadline
- Promotional campaigns

---

# Firebase Cloud Messaging Flow

```
Application Login

↓

Retrieve Device Token

↓

Save Token

↓

Customer Activity

↓

FCM Targeting

↓

Push Notification

↓

Open Application
```

Device tokens should always remain synchronized with the authenticated account.

---

# Cloud Firestore Stream Flow

```
Firestore Update

↓

Stream Listener

↓

Business Service

↓

UI Refresh
```

Streams should be preferred for:

- Wallet balance
- Loyalty points
- Membership tier
- Notifications
- Promotions
- Active challenges

Real-time updates improve user engagement.

---

# Firebase Storage Flow

Future image upload lifecycle:

```
Select Image

↓

Validate File

↓

Compress Image

↓

Upload

↓

Retrieve URL

↓

Update Firestore

↓

Refresh Profile
```

The download URL becomes the source of truth.

---

# Payment Gateway Flow

Future payment integration:

```
Customer Checkout

↓

TransactionService

↓

Payment Gateway

↓

Customer Payment

↓

Gateway Callback

↓

Verify Signature

↓

Update Transaction

↓

Trigger Loyalty Pipeline
```

Payment verification should always originate from trusted gateway callbacks.

---

# Webhook Processing Flow

Future integrations may use webhooks.

```
External System

↓

Webhook Endpoint

↓

Signature Validation

↓

Business Validation

↓

Process Event

↓

Store History

↓

Notification
```

Webhook requests must always be authenticated.

---

# Scheduled Job Flow

Scheduled automation examples:

```
Every Day

↓

Birthday Reward

↓

Grant Points

↓

Notification
```

```
Every Midnight

↓

Membership Evaluation

↓

Tier Expiration

↓

Notification
```

```
Weekly

↓

Promotion Cleanup

↓

Analytics

↓

Backup
```

Scheduled jobs should be idempotent and repeatable.

---

# Cloud Functions Flow (Future)

Cloud Functions should execute server-side business logic.

Examples:

```
Transaction Created

↓

Cloud Function

↓

Analytics

↓

Email

↓

CRM Sync
```

Server-side logic should be used whenever trust or security is critical.

---

# Email Service Flow

Future email events:

```
Registration

↓

Welcome Email
```

```
Password Reset

↓

Reset Email
```

```
Reward Redeemed

↓

Confirmation Email
```

Email delivery failures should not interrupt business operations.

---

# SMS Gateway Flow (Future)

Possible SMS events:

```
OTP Verification

↓

SMS Gateway
```

```
Subscription Reminder

↓

SMS
```

SMS should only be used for important business communications.

---

# Analytics Flow

Business events generate analytics.

Examples:

```
Login

↓

Analytics
```

```
Purchase

↓

Analytics
```

```
Reward Redemption

↓

Analytics
```

Analytics processing should be asynchronous.

---

# Crash Reporting Flow

Future crash monitoring:

```
Unexpected Error

↓

Crash Reporter

↓

Stack Trace

↓

Monitoring Dashboard
```

Crash reports should never expose sensitive customer information.

---

# Inventory Synchronization (Future)

```
Inventory Changed

↓

Inventory Service

↓

Product Availability

↓

Update Menu

↓

Customer View
```

Inventory synchronization should prevent customers from ordering unavailable products.

---

# AI Recommendation Flow (Future)

```
Customer Activity

↓

Analytics Engine

↓

Behavior Analysis

↓

Recommendation Engine

↓

Personalized Promotion

↓

Customer Dashboard
```

Recommendation logic should remain independent from transaction processing.

---

# Third-Party Integration Principles

External systems should never become the source of truth.

Preferred ownership:

```
Application

↓

External Service
```

Avoid:

```
External Service

↓

Application
```

The Coffee Membership platform always owns its own business data.

---

# Retry Strategy

Background services may retry failed operations when safe.

Examples:

- Push notification
- Email delivery
- Analytics upload
- Image upload
- Cloud synchronization

Critical financial operations should never rely on automatic retries without proper safeguards.

---

# Failure Isolation

Failures should remain isolated.

Example:

```
Transaction Success

↓

Notification Failed

↓

Retry Notification

↓

Transaction Remains Valid
```

Business success should not depend on notification success.

---

# AI Agent Responsibilities

Whenever a new external integration is introduced, the AI Agent must:

1. Define service ownership.
2. Define failure handling.
3. Define retry strategy.
4. Define authentication method.
5. Protect sensitive data.
6. Update API flow documentation.
7. Preserve backward compatibility.
8. Ensure business transactions remain independent from external failures.

---

# Integration Principles

Every engineer and AI Agent should remember:

1. External systems are collaborators, not owners.
2. Background jobs should be asynchronous.
3. Notifications are non-blocking.
4. Scheduled jobs must be idempotent.
5. Cloud Functions execute trusted server-side logic.
6. Webhooks require authentication.
7. Analytics should never affect user experience.
8. Retry only when safe.
9. Failures should remain isolated.
10. Customer-facing operations always have priority over background processing.

---

End of Part 6.

---

# Error Handling, Retry, Idempotency & Offline Strategy

Modern applications must be designed for failure.

Network interruptions, temporary service outages, user mistakes, and concurrent operations are expected conditions rather than exceptional events.

The Coffee Membership platform must remain reliable even when individual components fail.

---

# Failure Philosophy

Failures should be:

- Expected
- Detectable
- Recoverable
- Observable
- Documented

Applications should never assume perfect network conditions.

---

# Error Categories

Business errors

Examples:

- Insufficient points
- Reward unavailable
- Membership expired
- Invalid referral

System errors

Examples:

- Firestore unavailable
- Firebase timeout
- Network offline
- Storage failure

Security errors

Examples:

- Permission denied
- Invalid token
- Unauthorized access

External errors

Examples:

- Payment gateway timeout
- Webhook failure
- Email failure
- Push notification failure

Each category requires a different handling strategy.

---

# Error Flow

```
Business Operation

↓

Validation

↓

Operation

↓

Success?

├── Yes

│

│ Continue

│

└── No

↓

Error Classification

↓

Recovery Strategy

↓

User Feedback

↓

Logging

↓

Monitoring
```

Every error should produce actionable information for both the user and developers.

---

# User-Friendly Errors

Users should receive clear, understandable messages.

Examples:

Good:

```
Unable to connect.

Please check your internet connection and try again.
```

Bad:

```
FirebaseException (permission-denied)
```

Internal implementation details should never be exposed to users.

---

# Retry Strategy

Retry only when the operation is safe.

Recommended retry candidates:

- Notification delivery
- Analytics upload
- Image upload
- Read operations
- Non-critical synchronization

Avoid automatic retries for:

- Payment processing
- Wallet deduction
- Point deduction
- Reward redemption

Financial operations require explicit validation.

---

# Exponential Backoff

Repeated retries should use exponential backoff.

Example:

```
Attempt 1

↓

1 second

↓

Attempt 2

↓

2 seconds

↓

Attempt 3

↓

4 seconds

↓

Attempt 4

↓

8 seconds
```

Aggressive retry loops should be avoided.

---

# Idempotency

Critical operations must be idempotent.

Executing the same request multiple times should not produce multiple business results.

Examples:

```
Payment

↓

Duplicate Request

↓

One Transaction
```

```
Reward Redemption

↓

Duplicate Request

↓

One Redemption
```

Idempotency protects financial integrity.

---

# Duplicate Submission Prevention

The UI should prevent repeated submissions.

Recommended approach:

```
User Presses Button

↓

Disable Button

↓

Loading Indicator

↓

Operation Completed

↓

Enable Button
```

Business services should still validate duplicate requests independently.

---

# Race Condition Prevention

Concurrent operations should be controlled.

Examples:

```
Two Devices

↓

Same Wallet

↓

Firestore Transaction

↓

Consistent Balance
```

Critical financial updates should use Firestore Transactions or Batched Writes.

---

# Offline Strategy

The application should remain partially usable without internet access.

Possible offline capabilities:

- Cached profile
- Cached promotions
- Cached rewards
- Cached history
- Cached membership card

Operations requiring server validation should remain unavailable.

---

# Offline Synchronization (Future)

```
Offline Action

↓

Local Queue

↓

Network Restored

↓

Synchronization

↓

Conflict Resolution

↓

Success
```

Synchronization should preserve business consistency.

---

# Conflict Resolution

When conflicts occur:

Preferred order:

```
Server Truth

↓

Merge Rules

↓

Client Update
```

The server remains the authoritative source of truth.

---

# Loading States

Every asynchronous operation should expose a clear state.

Recommended states:

```
Idle

↓

Loading

↓

Success

↓

Error
```

The UI should never appear frozen.

---

# Timeout Strategy

Long-running operations should define timeouts.

Examples:

- Authentication
- Image upload
- Payment request
- Cloud Function
- Storage upload

Users should receive clear timeout feedback.

---

# Logging Strategy

Errors should be logged with sufficient context.

Include:

- Timestamp
- User ID (if available)
- Operation
- Service
- Error code
- Stack trace (development only)

Sensitive data must never be logged.

---

# Monitoring

Future monitoring may include:

- Crash Reporting
- Analytics
- Error Dashboard
- Performance Monitoring
- Uptime Monitoring

Operational visibility is essential for long-term maintenance.

---

# Recovery Strategy

Possible recovery actions:

- Retry
- Refresh token
- Re-authenticate
- Restore cache
- Reload data
- Manual retry

Applications should guide users toward recovery whenever possible.

---

# Financial Failure Handling

Financial failures require the highest level of protection.

Recommended sequence:

```
Validation

↓

Firestore Transaction

↓

Commit

↓

Business Events

↓

Notification
```

Never notify success before financial confirmation.

---

# External Service Failure

Example:

```
Transaction Completed

↓

Analytics Failed

↓

Retry Later

↓

Transaction Remains Valid
```

External failures should remain isolated from business success.

---

# AI Agent Responsibilities

Whenever a new feature is introduced, the AI Agent must define:

1. Expected failures.
2. Retry policy.
3. Timeout behavior.
4. Offline behavior.
5. Logging requirements.
6. Monitoring strategy.
7. Recovery strategy.
8. Idempotency considerations.

Robustness is part of implementation, not an optional enhancement.

---

# Reliability Principles

Every engineer and AI Agent should remember:

1. Failures are expected.
2. Financial operations are never automatically retried.
3. Critical operations must be idempotent.
4. Offline mode should degrade gracefully.
5. Users deserve understandable error messages.
6. External services are unreliable by nature.
7. Logging enables debugging.
8. Monitoring enables continuous improvement.
9. Recovery should be user-friendly.
10. Reliability is a core product feature.

---

End of Part 7.

---

# API Development Standards & AI Agent Contract

This section defines the mandatory standards that govern how all current and future business flows are designed, implemented, and documented.

Every engineer and AI Agent working on the Coffee Membership platform must follow these standards to preserve consistency, maintainability, scalability, and long-term product quality.

These standards apply regardless of project size or feature complexity.

---

# API Design Standards

Every new business flow should satisfy the following questions before implementation:

- What business problem does it solve?
- Which service owns the flow?
- What is the source of truth?
- Which business events are triggered?
- What validations are required?
- What happens if the operation fails?
- Is the operation idempotent?
- Does it affect financial data?
- Does it require audit logging?
- Does it require documentation updates?

If these questions cannot be answered clearly, the implementation should be reconsidered.

---

# Business Flow Lifecycle

Every business flow should follow the same lifecycle.

```
User Action

↓

Input Validation

↓

Authorization

↓

Business Validation

↓

Business Processing

↓

Database Operation

↓

Business Events

↓

Response Generation

↓

UI Update

↓

Background Processing
```

Maintaining a consistent lifecycle improves readability and reduces implementation errors.

---

# Service Ownership Rules

Each business capability must have a single owning service.

Examples:

| Business Capability | Owner Service |
|---------------------|---------------|
| Authentication | AuthService |
| User Profile | UserService |
| Transactions | TransactionService |
| Wallet | WalletService (Future) |
| Loyalty | LoyaltyService (Future) |
| Membership | MembershipService (Future) |
| Rewards | RewardService |
| Challenges | ChallengeService |
| Promotions | PromotionService |
| Notifications | NotificationService |
| Administration | AdminService |

Avoid creating services that handle unrelated business domains.

---

# Request & Response Standards

All service methods should return predictable results.

Preferred response structure:

```text
success
data
message
metadata
```

Error responses should include:

```text
success = false
errorCode
message
details (optional)
```

The UI should never parse exception messages directly.

---

# Business Event Standards

Every significant business action should emit well-defined events.

Examples:

```
Transaction Completed
↓

Points Awarded
↓

Membership Evaluated
↓

Analytics Recorded
↓

Notification Sent
```

Events should be deterministic, ordered, and documented.

---

# Documentation Requirements

Whenever a new API flow or business process is added, the AI Agent must update the relevant documentation.

Minimum required updates:

- `ARCHITECTURE.md` (if architecture changes)
- `FIRESTORE_SCHEMA.md` (if schema changes)
- `API_FLOW.md` (new or updated flow)
- `CHANGELOG.md` (feature summary)

Documentation is part of the implementation and should never be postponed.

---

# Security Requirements

Every new flow must consider:

- Authentication
- Authorization
- Input validation
- Data ownership
- Sensitive information handling
- Audit logging (where applicable)

Security must be designed into the flow rather than added afterward.

---

# Performance Considerations

Business flows should:

- Minimize unnecessary database reads.
- Avoid redundant writes.
- Batch operations where appropriate.
- Use Firestore Transactions for critical updates.
- Prefer asynchronous processing for non-critical work.

Performance optimizations must never compromise data integrity.

---

# Scalability Principles

New flows should be designed with future growth in mind.

Consider:

- Multiple outlets
- Multiple regions
- Increased transaction volume
- Additional user roles
- New loyalty modules
- Third-party integrations

Avoid assumptions that limit future expansion.

---

# AI Agent Development Checklist

Before completing any implementation, the AI Agent must verify:

- Business problem is clearly defined.
- Correct service ownership.
- Validation rules implemented.
- Error handling defined.
- Retry policy considered.
- Idempotency evaluated.
- Audit logging added if required.
- Security reviewed.
- Documentation updated.
- Backward compatibility preserved.

No feature should be considered complete until this checklist is satisfied.

---

# Common Anti-Patterns

The following practices are prohibited:

- Business logic inside UI widgets.
- Direct Firestore access from screens.
- Circular service dependencies.
- Hardcoded business rules.
- Duplicate financial processing.
- Silent error handling.
- Untracked manual data changes.
- Undocumented schema modifications.

Avoiding these anti-patterns keeps the codebase maintainable.

---

# Continuous Improvement

The API layer should evolve continuously.

Improvements may include:

- Repository layer introduction.
- Dependency injection.
- Background job queue.
- Event bus architecture.
- Cloud Functions migration.
- Enhanced caching.
- Offline synchronization.
- Advanced monitoring.

Evolution should strengthen the architecture without disrupting existing behavior.

---

# Final Responsibilities of the AI Agent

When implementing any new feature, the AI Agent must:

1. Understand the business objective.
2. Follow the established architecture.
3. Respect service ownership.
4. Protect financial integrity.
5. Maintain deterministic business flows.
6. Keep UI free of business logic.
7. Design for scalability.
8. Handle failures gracefully.
9. Update all affected documentation.
10. Leave the project in a better state than before.

These responsibilities are mandatory.

---

# API Flow Principles

The Coffee Membership platform follows these principles:

1. Business-first architecture.
2. Clear service ownership.
3. Predictable request lifecycle.
4. Immutable financial history.
5. Event-driven processing.
6. Secure-by-design.
7. Robust error handling.
8. Scalable integration patterns.
9. Documentation-driven development.
10. Continuous evolution with backward compatibility.

Every new business flow must reinforce these principles.

---

# Final Vision

The API layer is more than a communication mechanism.

It is the orchestration engine that connects user interactions, business rules, financial processing, loyalty programs, notifications, analytics, and future integrations into one cohesive platform.

A well-designed API flow enables:

- consistent customer experiences,
- reliable operational processes,
- maintainable code,
- scalable architecture,
- secure data handling,
- efficient integrations,
- and rapid feature expansion.

This document serves as the authoritative reference for designing and evolving all business flows within the Coffee Membership platform.

---

**End of API_FLOW.md**