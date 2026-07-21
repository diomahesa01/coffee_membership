# Coffee Membership Application Architecture

Version: 1.0.0

---

# Overview

This document defines the official software architecture for the Coffee Membership platform.

Its purpose is to establish a single source of truth for how the application is organized, how different components communicate, and how future development should be performed.

Every developer and AI coding agent working on this project MUST follow the architectural principles described in this document.

Whenever the implementation differs from this documentation, the source code should be analyzed first, and any inconsistency must be reported before changes are made.

Architecture decisions should never be changed without a clear technical justification.

---

# Vision

Coffee Membership is not intended to be a simple coffee shop application.

The long-term vision is to become a complete digital customer engagement platform that combines:

- Membership Management
- Loyalty Program
- Digital Wallet
- Rewards System
- Promotions
- Challenges & Gamification
- Referral Program
- Customer Analytics
- Push Notifications
- Multi-role Operations
- Future Payment Integration
- Future Subscription Services

The architecture must therefore support continuous growth without requiring major rewrites.

Every module should be designed to evolve independently while remaining part of a coherent ecosystem.

---

# Primary Objectives

The architecture has six primary objectives.

## 1. Scalability

The application must support continuous feature expansion without degrading maintainability.

New modules should integrate into the existing architecture rather than forcing architectural redesign.

---

## 2. Maintainability

Every file should have a clear responsibility.

Developers must be able to understand, modify, and extend the codebase with minimal effort.

Business logic should be centralized and easy to locate.

---

## 3. Reliability

Critical operations such as authentication, wallet updates, membership progression, reward redemption, and transaction processing must produce consistent and predictable results.

The system should minimize opportunities for inconsistent or corrupted data.

---

## 4. Performance

The application should minimize unnecessary widget rebuilds, redundant Firestore reads, duplicated computations, and excessive network requests.

Performance optimization should be considered during design rather than after implementation.

---

## 5. Security

Sensitive operations must always be validated.

Authentication, authorization, role management, Firestore Security Rules, and business validation should work together to protect system integrity.

The client application should never be considered a trusted source of business truth.

---

## 6. User Experience

Technical decisions should improve—not compromise—the user experience.

Users should experience:

- fast interactions,
- responsive interfaces,
- predictable behavior,
- meaningful feedback,
- graceful error handling,
- and consistent navigation throughout the application.

---

# Architectural Philosophy

The Coffee Membership platform follows several core engineering philosophies.

These philosophies guide every architectural decision.

## Separation of Concerns

Each layer has one primary responsibility.

Business logic must remain separate from presentation logic.

Database access must remain separate from business rules.

Navigation should remain independent from feature implementation.

This separation reduces complexity and improves long-term maintainability.

---

## Modular Design

Every feature should exist as an independent module whenever practical.

Examples include:

- Authentication
- Membership
- Wallet
- Rewards
- Promotions
- Challenges
- Referral
- Transactions
- Notifications
- Administration

Modules should communicate through clearly defined services rather than directly depending on each other's implementation.

---

## Reusability

Common functionality should be implemented once and reused throughout the application.

Examples include:

- reusable widgets,
- validation utilities,
- formatting helpers,
- Firestore repositories,
- notification handlers,
- dialog components,
- loading indicators,
- error handling mechanisms.

Duplication should always be avoided.

---

## Consistency

Every screen, service, repository, widget, and model should follow the same engineering standards.

Consistency reduces cognitive load for developers and improves maintainability.

---

## Simplicity

Whenever multiple valid solutions exist, choose the simplest implementation that satisfies the business requirements while remaining scalable.

Avoid unnecessary abstractions.

Avoid premature optimization.

Prefer readable code over clever code.

---

# Architectural Scope

This document defines the architecture for the entire Coffee Membership platform, including:

- Flutter Application
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Firebase Cloud Messaging
- Local Notifications
- Shared Preferences
- Future Cloud Functions
- Future Payment Gateway Integration
- Future Analytics Services

Additional architecture documents provide more detailed specifications for individual areas of the project.

---

# Related Documents

This document should be read together with:

- FIRESTORE_SCHEMA.md
- API_FLOW.md
- FOLDER_STRUCTURE.md
- BUSINESS_RULES.md
- DESIGN_SYSTEM.md
- AI_MASTER_GUIDE.md
- AI_WORKFLOW.md
- AI_RULES.md

Together, these documents define the complete engineering foundation of the Coffee Membership project.

---

End of Part 1.

---

# Application Architecture Layers

The Coffee Membership platform is organized into multiple architectural layers.

Each layer has a single responsibility and communicates only with the layers it is intended to interact with.

This layered architecture improves:

- Maintainability
- Scalability
- Readability
- Testability
- Reusability
- Reliability

Every feature developed for this project MUST follow this layered architecture.

---

# High-Level Architecture

The application follows the architecture below.

```
┌──────────────────────────────────────────────┐
│                 User Interface               │
└──────────────────────────────────────────────┘
                    │
                    ▼
┌──────────────────────────────────────────────┐
│          Presentation Layer (Screens)        │
└──────────────────────────────────────────────┘
                    │
                    ▼
┌──────────────────────────────────────────────┐
│          Reusable Widget Layer               │
└──────────────────────────────────────────────┘
                    │
                    ▼
┌──────────────────────────────────────────────┐
│           Service / Business Layer           │
└──────────────────────────────────────────────┘
                    │
                    ▼
┌──────────────────────────────────────────────┐
│             Data Access Layer                │
│      (Firestore / Firebase Services)         │
└──────────────────────────────────────────────┘
                    │
                    ▼
┌──────────────────────────────────────────────┐
│              Firebase Platform               │
└──────────────────────────────────────────────┘
```

Each layer has a clearly defined responsibility.

Business logic must never bypass the architecture.

---

# Layer 1 — Presentation Layer

Location:

```
lib/screens/
```

Purpose:

The Presentation Layer is responsible only for displaying information and collecting user input.

Responsibilities include:

- rendering UI
- displaying data
- receiving user interaction
- navigation
- displaying dialogs
- displaying loading indicators
- displaying error messages

Screens SHOULD NOT:

- calculate loyalty points
- calculate wallet balances
- update membership levels
- contain Firestore queries
- contain business rules

Presentation should remain as lightweight as possible.

---

# Layer 2 — Reusable Widget Layer

Location:

```
lib/widgets/
lib/screens/**/components/
```

Purpose:

Reusable widgets provide modular UI components that can be shared across multiple screens.

Examples:

- Promo Carousel
- Membership Card
- Point Summary Card
- Balance Card
- Transaction Tile
- Reward Card
- Empty State Widget
- Error Widget
- Loading Widget

Widgets should:

- remain stateless whenever possible
- receive data via parameters
- avoid direct Firestore access
- avoid business calculations

Widgets should be reusable building blocks.

---

# Layer 3 — Service / Business Layer

Location:

```
lib/services/
```

Purpose:

The Service Layer contains the application's business logic.

Examples include:

- Authentication
- Membership calculation
- Wallet management
- Reward redemption
- Referral processing
- Transaction processing
- Notification handling

Business rules belong here.

Typical responsibilities:

- validation
- calculations
- workflow execution
- permission checking
- coordination between multiple Firebase services

Services may communicate with:

- Firebase
- Storage
- Authentication
- Notification Service

Services should never depend on UI widgets.

---

# Layer 4 — Data Access Layer

Current implementation uses Firebase services directly.

Future versions may introduce dedicated repositories.

Responsibilities include:

- Firestore reads
- Firestore writes
- Storage uploads
- Storage downloads
- Authentication requests
- Cloud Function calls

Business calculations should not be implemented inside this layer.

This layer is responsible only for interacting with backend services.

---

# Layer 5 — Firebase Platform

The Firebase Platform is the backend foundation of the application.

Services include:

- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Firebase Cloud Messaging
- Future Cloud Functions

Firebase is considered the single source of truth for persistent application data.

Client-side state should always synchronize with Firebase whenever appropriate.

---

# Layer Communication Rules

Communication between layers must follow this order:

Presentation

↓

Widget

↓

Service

↓

Data Access

↓

Firebase

Reverse communication occurs only through returned data or streams.

Skipping layers should be avoided.

Example:

Correct:

Screen

↓

UserService

↓

Firestore

Incorrect:

Screen

↓

Firestore

Reason:

Direct database access from screens increases coupling and makes future maintenance more difficult.

---

# Dependency Direction

Dependencies should always point downward.

Example:

```
Screen
    ↓
Widget
    ↓
Service
    ↓
Firebase
```

Never allow:

Firebase

↓

Screen

or

Widget

↓

Business Logic

Every dependency should have a clear direction.

---

# Layer Responsibility Matrix

| Layer | Primary Responsibility | Must NOT Do |
|--------|------------------------|-------------|
| Presentation | Display UI & handle user interaction | Business logic, Firestore queries |
| Widget | Reusable UI components | Business calculations |
| Service | Business rules & workflows | Render UI |
| Data Access | Read/write backend data | Business calculations |
| Firebase | Persistent storage & authentication | UI responsibilities |

Every file should clearly belong to one architectural layer.

If a file appears to have multiple unrelated responsibilities, it should be refactored.

---

# Architectural Principles for New Features

Every new feature must respect the existing layer boundaries.

Before implementing a feature, determine:

1. Which screen will present the feature?
2. Which reusable widgets can be reused?
3. Which service owns the business logic?
4. Which Firebase collections are involved?
5. Which backend operations are required?

Design should begin with architecture, not code.

---

End of Part 2.

---

# Feature Module Architecture

The Coffee Membership platform is organized into independent feature modules.

Each module represents a specific business capability.

Modules should remain loosely coupled and highly cohesive.

A module should own its own business logic while collaborating with other modules only through clearly defined interfaces and services.

The goal is to allow the application to continue growing without creating unnecessary dependencies.

---

# Core Feature Modules

The following modules form the foundation of the Coffee Membership platform.

---

## Authentication Module

Purpose:

Manage user authentication and identity.

Responsibilities:

- Email & Password Login
- Google Sign-In
- User Registration
- Password Reset
- Session Management
- Authentication State

Primary Services:

- AuthService

Primary Firebase Services:

- Firebase Authentication
- Firestore User Document

The Authentication Module should never contain business logic related to rewards, memberships, or transactions.

---

## User Module

Purpose:

Manage user profile information.

Responsibilities:

- Profile Information
- Phone Number
- Birthday
- Membership Status
- Referral Code
- Preferences
- Account Settings

Primary Services:

- UserService

The User Module acts as the central identity module for the application.

---

## Membership Module

Purpose:

Manage the customer's membership lifecycle.

Responsibilities:

- Membership Activation
- Membership Tier
- Tier Upgrade
- Tier Benefits
- Membership Status
- Lifetime Spending
- Member Eligibility

The Membership Module determines customer status but does not process payments.

---

## Wallet Module

Purpose:

Manage customer wallet balances.

Responsibilities:

- Wallet Balance
- Top Up
- Payment Deduction
- Wallet History
- Transaction Validation

Important Principle:

Wallet balances must always be consistent.

Every balance change must produce a transaction record.

Wallet updates should never occur without an audit trail.

---

## Loyalty Point Module

Purpose:

Manage loyalty point accumulation and redemption.

Responsibilities:

- Point Calculation
- Point Addition
- Point Deduction
- Point History
- Promotional Bonus
- Birthday Bonus

Important Principle:

Point calculation rules should exist in one place only.

No screen should calculate loyalty points independently.

---

## Reward Module

Purpose:

Manage rewards available to members.

Responsibilities:

- Reward Catalog
- Point Redemption
- Reward Availability
- Reward Stock
- Redemption History

Reward validation belongs to this module.

Inventory management should remain centralized.

---

## Promotion Module

Purpose:

Manage promotional campaigns.

Responsibilities:

- Active Promotions
- Upcoming Promotions
- Seasonal Campaigns
- Promotion Categories
- Promotion Visibility

Promotions should never directly modify wallet balances or loyalty points.

Instead, promotions should trigger business rules handled by appropriate services.

---

## Challenge Module

Purpose:

Increase customer engagement through gamification.

Responsibilities:

- Active Challenges
- Progress Tracking
- Completion Detection
- Bonus Distribution
- Challenge History

Challenge progress should always be computed from verified user activity.

---

## Referral Module

Purpose:

Encourage customer acquisition.

Responsibilities:

- Referral Codes
- Referral Validation
- Referral Rewards
- Referral Statistics

Referral rewards must only be granted after successful verification.

Duplicate referral rewards must never occur.

---

## Transaction Module

Purpose:

Record all financial and business transactions.

Responsibilities:

- Purchases
- Wallet Transactions
- Point Transactions
- Membership Updates
- Reward Redemption
- Transaction History

The Transaction Module acts as the historical record of customer activity.

Historical records should never be silently modified.

---

## Notification Module

Purpose:

Deliver user notifications.

Responsibilities:

- Push Notifications
- Local Notifications
- Promotional Messages
- Reward Alerts
- Birthday Messages
- Transaction Updates

Notification delivery should remain independent from business logic.

Business modules trigger notifications but should not manage notification delivery directly.

---

## Administration Module

Purpose:

Provide operational tools for administrators.

Responsibilities:

- User Management
- Reward Management
- Promotion Management
- Challenge Management
- Analytics
- Broadcast Notifications
- Operational Reports

Administrative functionality should never bypass business validation.

Administrators use the same business services as other modules whenever possible.

---

## Cashier Module

Purpose:

Support in-store operations.

Responsibilities:

- Member Search
- QR Scan
- Transaction Processing
- Payment Confirmation
- Receipt Generation
- Customer Lookup

Cashier operations should always validate customer data before processing transactions.

---

# Module Independence

Each module should be independently maintainable.

Modules may communicate only through services or defined interfaces.

Avoid direct module-to-module dependencies.

Preferred communication:

```
Membership Module
        │
        ▼
Membership Service
        │
        ▼
Wallet Service
```

Avoid:

```
Membership Screen

↓

Wallet Screen

↓

Reward Screen
```

UI modules should not coordinate business workflows.

---

# Shared Components

Some components are shared across multiple modules.

Examples include:

- Authentication State
- User Session
- Error Handling
- Dialog Components
- Loading Indicators
- Date Formatting
- Currency Formatting
- Validators
- Firestore Constants
- Theme Constants

Shared components should remain generic.

They must not contain module-specific business logic.

---

# Feature Ownership

Every feature must have a clearly defined owner.

Example:

| Feature | Owner Module |
|----------|--------------|
| Login | Authentication |
| User Profile | User |
| Membership Tier | Membership |
| Wallet Balance | Wallet |
| Loyalty Points | Loyalty Point |
| Reward Redemption | Reward |
| Promotions | Promotion |
| Challenges | Challenge |
| Referral Code | Referral |
| Purchase History | Transaction |
| Push Notifications | Notification |
| Admin Dashboard | Administration |
| POS Transaction | Cashier |

Business responsibilities should never overlap unnecessarily.

---

# Architectural Rules for New Modules

Before creating a new module, verify:

- Can the feature be added to an existing module?
- Does it represent a distinct business capability?
- Does it introduce unnecessary coupling?
- Does it improve long-term maintainability?
- Can it evolve independently?

New modules should only be created when they provide meaningful architectural separation.

---

End of Part 3.

---

# Data Flow Architecture

A consistent data flow is essential for maintaining a reliable, scalable, and predictable application.

Every feature in the Coffee Membership platform must follow the same data flow principles.

The objective is to ensure that information always moves through well-defined layers rather than jumping directly between unrelated components.

Consistent data flow reduces bugs, simplifies debugging, and improves long-term maintainability.

---

# General Data Flow

Every user interaction should follow this sequence.

```
User Action
      │
      ▼
Screen
      │
      ▼
Service
      │
      ▼
Firebase
      │
      ▼
Service
      │
      ▼
Screen
      │
      ▼
Updated UI
```

The Screen initiates an action.

The Service performs validation and business processing.

Firebase stores or retrieves persistent data.

The Service transforms the returned data if necessary.

Finally, the Screen updates the user interface.

---

# Read Flow

Data retrieval should follow this process.

```
Firestore
      │
      ▼
Service
      │
      ▼
Model
      │
      ▼
Screen
      │
      ▼
Widget
```

Responsibilities:

Firestore

- Stores raw application data.

Service

- Retrieves documents.
- Validates data.
- Handles exceptions.
- Converts documents into application models.

Model

- Represents structured application data.

Screen

- Requests data.
- Displays loading state.
- Displays error state.
- Passes data to widgets.

Widget

- Displays data only.

Widgets should never perform database queries.

---

# Write Flow

Every write operation should follow this sequence.

```
User Input
      │
      ▼
Validation
      │
      ▼
Business Logic
      │
      ▼
Firestore Write
      │
      ▼
Success / Failure
      │
      ▼
UI Feedback
```

Validation always happens before writing data.

Business rules are evaluated before data is saved.

User feedback is shown only after the operation completes.

---

# Business Rule Flow

Business rules should always execute inside services.

Example:

Customer completes a purchase.

```
Purchase Request

↓

Transaction Service

↓

Validate Member

↓

Calculate Total

↓

Calculate Loyalty Points

↓

Update Wallet

↓

Update Membership

↓

Save Transaction

↓

Send Notification

↓

Return Result
```

The Screen only receives the final result.

It should not perform any of these calculations itself.

---

# Real-Time Data Flow

Firestore Streams are used for features requiring live updates.

Examples:

- Membership information
- Wallet balance
- Loyalty points
- Promotions
- Notifications
- Reward availability

Recommended flow:

```
Firestore Stream

↓

Service

↓

Stream<Model>

↓

StreamBuilder

↓

Widget
```

The StreamBuilder should subscribe to streams exposed by services rather than constructing Firestore queries directly.

---

# Form Submission Flow

Every form should follow the same processing sequence.

```
User Input

↓

Local Validation

↓

Service Validation

↓

Business Validation

↓

Firestore

↓

Success Response

↓

Navigation / UI Update
```

Validation layers:

Local Validation

Examples:

- Required fields
- Email format
- Phone format
- Password length

Service Validation

Examples:

- Existing account
- Duplicate referral code
- Membership status

Business Validation

Examples:

- Enough loyalty points
- Wallet balance available
- Reward stock available
- Membership eligibility

Each validation layer has a different responsibility.

---

# Authentication Flow

Authentication follows a dedicated flow.

```
User Login

↓

Firebase Authentication

↓

Retrieve User Document

↓

Determine User Role

↓

Load User Profile

↓

Navigate

↓

Application Ready
```

Role determination must always happen after authentication succeeds.

Screens must never assume user roles.

---

# Error Flow

Every operation should provide a predictable error flow.

```
Operation

↓

Exception

↓

Service

↓

Standardized Error

↓

Screen

↓

User-Friendly Message
```

Raw exceptions should never be displayed directly to users.

Technical details should be logged internally.

Users should receive clear, actionable messages.

---

# Offline Flow

When the network is unavailable:

```
User Action

↓

Connectivity Check

↓

Cached Data (if available)

↓

Offline Message

↓

Retry Mechanism
```

Features should fail gracefully.

The application should never crash because connectivity is temporarily unavailable.

---

# Notification Flow

Business modules do not send notifications directly.

Recommended flow:

```
Reward Service

↓

Notification Service

↓

Firebase Messaging

↓

Device

↓

Local Notification
```

This keeps notification logic centralized.

---

# Navigation Flow

Navigation should occur only after successful completion of business operations.

Example:

```
Redeem Reward

↓

Validation

↓

Firestore Update

↓

Success

↓

Show Snackbar

↓

Navigate
```

Navigation should never occur before data consistency is confirmed.

---

# Approved Data Flow Pattern

Every new feature should follow this architecture.

```
User

↓

Screen

↓

Service

↓

Firebase

↓

Service

↓

Screen

↓

Reusable Widgets
```

This pattern ensures:

- Consistent architecture
- Easier debugging
- Better scalability
- Better testing
- Cleaner separation of concerns

---

# Anti-Patterns

The following data flows are prohibited.

❌ Screen → Firestore → Screen

❌ Widget → Firestore

❌ Widget → Business Logic

❌ Screen → Multiple Services → Firestore (without coordination)

❌ Firestore → UI (without Service layer)

❌ Business calculations inside Widgets

❌ Navigation before business validation

If one of these patterns is encountered, it should be considered technical debt and scheduled for refactoring.

---

# Data Flow Principles

Every engineer and AI Agent must remember the following principles:

1. Data flows downward through the architecture.
2. Business logic belongs in services.
3. Widgets display data only.
4. Screens coordinate user interaction.
5. Firebase stores persistent state.
6. Validation always precedes persistence.
7. Business rules are centralized.
8. User feedback must be predictable.
9. Every operation should have clear success and failure paths.
10. Architecture consistency is more important than implementation shortcuts.

---

End of Part 4.

---

# State Management Strategy

State management defines how application data is created, updated, shared, and synchronized across the Coffee Membership platform.

A consistent state management strategy is essential for maintaining predictable application behavior, minimizing unnecessary UI rebuilds, and ensuring that business data remains synchronized with Firebase.

The project currently uses Flutter's native state management combined with Firestore Streams.

This approach is considered appropriate for the current scale of the application.

Future migrations to more advanced state management solutions should only occur when justified by application complexity.

---

# State Management Philosophy

The project follows these principles:

- Keep state as local as possible.
- Share state only when necessary.
- Prefer real-time data from Firestore over duplicated local state.
- Avoid unnecessary global state.
- Keep UI state separate from business state.
- Business services should remain the source of truth for business operations.
- Firebase remains the source of truth for persistent data.

---

# Types of State

The Coffee Membership platform distinguishes several categories of state.

Understanding these categories helps determine the correct implementation approach.

---

## UI State

UI State affects only a single screen or widget.

Examples:

- Selected tab
- Current page
- Search keyword
- TextField values
- Loading animation
- Dialog visibility
- Expansion tile state

Recommended approach:

- setState()
- ValueNotifier
- TextEditingController

UI State should never be stored in Firestore.

---

## Screen State

Screen State represents data required by one screen.

Examples:

- Product list
- Current transaction
- Selected reward
- Current challenge
- Current profile

Recommended approach:

- FutureBuilder
- StreamBuilder
- Local variables
- StatefulWidget

Screen State should remain isolated.

---

## Business State

Business State affects application logic.

Examples:

- Wallet balance
- Membership level
- Loyalty points
- Referral statistics
- Active subscription
- User permissions

Business State should always originate from services.

Business calculations must never occur directly inside widgets.

---

## Persistent State

Persistent State is stored permanently.

Examples:

- User profile
- Transactions
- Rewards
- Promotions
- Membership
- Wallet
- Challenges

Persistent State belongs to Firebase.

The application should never maintain duplicate persistent data unnecessarily.

---

# Current Recommended State Management

For the current architecture:

## setState()

Use only for:

- Local widget updates
- Temporary UI changes
- Animations
- Simple forms

Do NOT use setState for:

- Firestore synchronization
- Shared business state
- Authentication
- Membership calculations

---

## StreamBuilder

Preferred for:

- Wallet balance
- Loyalty points
- Membership data
- Notifications
- Promotions
- Rewards
- User profile

Advantages:

- Automatic updates
- Minimal synchronization code
- Native Firestore integration

Avoid deeply nested StreamBuilders.

---

## FutureBuilder

Preferred for:

- One-time data loading
- Configuration screens
- Initial setup
- Static content
- Reports

Do not repeatedly trigger expensive Future operations during rebuilds.

---

## Service-Based State

Business services should expose methods or streams that screens consume.

Preferred pattern:

```
Screen
      │
      ▼
Service
      │
      ▼
Firestore
```

Avoid:

```
Screen

↓

Firestore

↓

Screen
```

Services remain responsible for business workflows.

---

# State Ownership

Every piece of state must have one clear owner.

Examples:

| State | Owner |
|--------|-------|
| Wallet Balance | Wallet Service |
| Loyalty Points | User Service |
| Membership Tier | User Service |
| Promotions | Admin Service |
| Challenges | Admin Service |
| Notifications | Notification Service |
| Transaction History | Kasir Service |

Multiple services should not own the same business state.

---

# State Synchronization

Synchronization should follow this sequence.

```
Firestore

↓

Service

↓

Model

↓

Screen

↓

Widget
```

Synchronization should never bypass services.

Whenever Firestore updates, the UI should react automatically through streams whenever practical.

---

# Avoiding Duplicate State

Duplicate state introduces inconsistency.

Avoid situations such as:

- Wallet balance stored in multiple variables.
- Membership level calculated in several screens.
- Loyalty points manually synchronized.
- Reward stock cached indefinitely.

Always retrieve business data from its authoritative source.

---

# Temporary Cache

Temporary caching may be used for:

- Images
- Static configuration
- Recently loaded data
- User preferences

Cache should never replace Firestore as the authoritative data source.

Cache invalidation strategies should be clearly defined.

---

# Loading State

Every asynchronous operation should expose a loading state.

Typical flow:

```
Idle

↓

Loading

↓

Success

↓

Completed
```

or

```
Idle

↓

Loading

↓

Error

↓

Retry
```

Users should always understand what the application is doing.

---

# Error State

Every screen should define an explicit error state.

Examples:

- Connection failed
- Authentication expired
- Permission denied
- Reward unavailable
- Wallet update failed

Error states should provide:

- Clear explanation
- Retry option
- Appropriate logging

Raw exception messages should never be displayed.

---

# Empty State

An empty result is not an error.

Examples:

- No rewards available.
- No transactions yet.
- No notifications.
- No promotions.

Every empty state should include:

- Friendly message
- Helpful illustration (when applicable)
- Suggested next action

---

# State Lifecycle

Every business state follows this lifecycle.

```
Created

↓

Loaded

↓

Displayed

↓

Updated

↓

Persisted

↓

Disposed
```

Resources such as controllers, streams, and listeners must always be properly disposed to avoid memory leaks.

---

# Future Evolution

As the Coffee Membership platform grows, the architecture may evolve toward dedicated state management solutions.

Possible future options include:

- Provider
- Riverpod
- Bloc
- Cubit

Migration should only occur when:

- Business complexity increases significantly.
- Shared application state becomes difficult to maintain.
- Performance profiling indicates current limitations.
- Team productivity benefits from centralized state management.

The current architecture should remain compatible with future migration paths.

---

# State Management Principles

Every engineer and AI Agent should follow these principles:

1. Keep state local whenever possible.
2. Do not duplicate business state.
3. Firebase is the source of truth.
4. Services own business state.
5. Widgets only consume state.
6. Synchronize through services.
7. Dispose resources properly.
8. Every async operation needs loading, success, error, and retry handling.
9. Prefer predictable state transitions.
10. Optimize for maintainability over unnecessary complexity.

---

End of Part 5.

---

# Navigation Architecture

Navigation is the mechanism that connects every feature within the Coffee Membership platform.

A consistent navigation architecture ensures that users always experience predictable application behavior while keeping the codebase maintainable.

Navigation decisions should never be scattered across the application.

All navigation must respect authentication state, user roles, and business workflows.

---

# Navigation Principles

Every navigation flow must satisfy the following principles.

- Predictable
- Consistent
- Secure
- Easy to maintain
- Easy to extend
- Independent from business logic

Navigation should only control screen transitions.

Business operations should always be completed before navigation occurs.

---

# Primary Navigation Structure

The application is divided into four primary navigation groups.

```
Application

├── Guest Navigation
├── Member Navigation
├── Cashier Navigation
└── Admin Navigation
```

Each group represents an independent user journey.

---

# Application Entry Flow

Every application launch follows the same sequence.

```
Application Start

↓

Splash Screen

↓

Firebase Initialization

↓

Authentication Check

↓

Onboarding Check

↓

Role Validation

↓

Destination Screen
```

This flow guarantees that every user reaches the correct application state.

---

# Guest Navigation

Unauthenticated users enter the Guest Flow.

```
Guest

↓

Guest Screen

↓

Login

↓

Register

↓

Forgot Password

↓

Authentication

↓

Member Flow
```

Guests must never access protected member functionality.

---

# Member Navigation

Authenticated members use the primary application navigation.

```
Main Navigation

├── Home
├── Order History
├── QR Card
├── Rewards
└── Profile
```

Additional screens may be opened from these primary destinations.

Examples:

- Promotions
- Challenges
- Referral
- Notifications
- Wallet Top-Up
- Membership Activation

---

# Cashier Navigation

Cashier users have a dedicated operational flow.

```
Cashier Dashboard

├── Search Member
├── Scan QR
├── Process Transaction
└── Transaction History
```

Cashier screens should remain isolated from customer navigation.

---

# Admin Navigation

Administrative users follow an independent navigation hierarchy.

```
Admin Dashboard

├── Statistics
├── Members
├── Promotions
├── Challenges
├── Rewards
├── Cashiers
└── Notifications
```

Administrative navigation should not be mixed with customer-facing screens.

---

# Bottom Navigation

Bottom Navigation represents the primary entry points for members.

Rules:

- Maximum of five primary tabs.
- Each tab should represent a major feature.
- Avoid placing secondary actions in the bottom bar.
- Preserve navigation state whenever possible.

Current tabs:

- Home
- Order History
- QR Card
- Rewards
- Profile

Future features should be accessed from within these sections rather than increasing the number of tabs.

---

# Navigation Ownership

Each screen should have one clear owner.

Examples:

| Screen | Owner Module |
|----------|--------------|
| Login | Authentication |
| Register | Authentication |
| Home | Member |
| QR Card | Membership |
| Rewards | Reward |
| Promotions | Promotion |
| Challenges | Challenge |
| Referral | Referral |
| Wallet | Wallet |
| Notification | Notification |
| Admin Dashboard | Administration |
| Cashier Dashboard | Cashier |

Ownership prevents duplicate implementations.

---

# Navigation Rules

Navigation should always follow these principles.

## Authentication First

Protected screens require authentication.

Never navigate to protected content before authentication succeeds.

---

## Role Validation

Role validation occurs immediately after authentication.

```
Authenticated User

↓

Read User Role

↓

Admin

or

Cashier

or

Member

↓

Navigate
```

Never trust locally cached roles without verification.

---

## Business Validation Before Navigation

Operations such as:

- Reward Redemption
- Wallet Payment
- Membership Activation
- Transaction Processing

must complete successfully before navigating to confirmation screens.

Incorrect:

```
Navigate

↓

Execute Business Logic
```

Correct:

```
Business Logic

↓

Success

↓

Navigate
```

---

# Navigation State Preservation

Whenever practical, preserve the user's context.

Examples:

- Selected bottom navigation tab.
- Scroll position.
- Active filters.
- Search queries.
- Current form values.

Avoid unnecessary resets during normal navigation.

---

# Deep Navigation

For secondary screens:

Preferred:

```
Home

↓

Reward List

↓

Reward Detail

↓

Redeem
```

Avoid excessive navigation depth.

As a general guideline, users should rarely navigate more than four levels deep.

---

# Back Navigation

The Back action should always behave predictably.

Examples:

After Login

Do not return to Login when pressing Back.

After Logout

Remove authenticated screens from the navigation stack.

After Successful Payment

Return to an appropriate screen rather than repeating the payment flow.

Navigation history should reflect the user's journey.

---

# Dialog Navigation

Dialogs should never replace screens.

Use dialogs for:

- Confirmation
- Warning
- Error
- Success
- Quick selection

Complex workflows should use dedicated screens.

---

# Route Naming

Every route should have a meaningful name.

Examples:

Correct:

```
/login

/home

/rewards

/profile

/admin/dashboard

/kasir/transaksi
```

Avoid ambiguous names.

Incorrect:

```
/page1

/test

/newscreen

/demo
```

Route names should clearly describe their purpose.

---

# Future Navigation Growth

Future modules should integrate without changing the primary navigation architecture.

Examples:

- Subscription
- AI Recommendation
- Digital Stamp Card
- Event Registration
- Coffee Ordering
- Inventory
- Corporate Membership

These features should be added as feature flows rather than modifying the overall navigation philosophy.

---

# Navigation Anti-Patterns

The following practices are prohibited.

❌ Navigation before business validation.

❌ Navigation directly from services.

❌ Role checking inside every screen.

❌ Deeply nested navigation.

❌ Duplicate routes.

❌ Circular navigation flows.

❌ Authentication bypass.

❌ Mixing admin and member navigation.

❌ Using dialogs as replacement for screens.

These practices increase technical debt and reduce maintainability.

---

# Navigation Principles Summary

Every engineer and AI Agent should remember:

1. Navigation controls screen transitions only.
2. Business logic belongs to services.
3. Authentication precedes navigation.
4. Role validation precedes navigation.
5. Preserve user context.
6. Keep navigation shallow.
7. Route names must be meaningful.
8. Remove invalid routes from the stack.
9. Never bypass authentication.
10. Navigation should always support a predictable user journey.

---

End of Part 6.

---

# Dependency Management & Architectural Boundaries

As the Coffee Membership platform grows, controlling dependencies becomes one of the most important aspects of maintaining a healthy architecture.

Poor dependency management results in:

- Tight coupling
- Circular dependencies
- Difficult testing
- Fragile code
- Large refactoring efforts
- Reduced scalability

Every engineer and AI Agent must understand and respect dependency boundaries.

---

# Dependency Philosophy

Dependencies should always move toward lower architectural layers.

The dependency graph must remain simple, predictable, and acyclic.

Every module should depend only on what it genuinely needs.

Adding a dependency is an architectural decision, not merely an implementation detail.

---

# Allowed Dependency Direction

The application follows a top-down dependency model.

```
Screens
    │
    ▼
Reusable Widgets
    │
    ▼
Services
    │
    ▼
Firebase APIs
```

Dependencies must always flow downward.

Lower layers must never depend on upper layers.

---

# Layer Dependency Matrix

| Layer | May Depend On | Must NOT Depend On |
|--------|---------------|--------------------|
| Screens | Widgets, Services | Firebase APIs, Other Screens |
| Widgets | Flutter SDK | Screens, Services, Firebase |
| Services | Firebase APIs, Utility Classes | Screens, Widgets |
| Models | Dart SDK | Services, Screens |
| Firebase Layer | Firebase SDK | UI Components |

Every dependency outside this matrix should be reviewed.

---

# Module Independence

Business modules should remain independent whenever possible.

Example:

Correct:

```
Reward Service

↓

User Service

↓

Firestore
```

Incorrect:

```
Reward Screen

↓

Wallet Screen

↓

Membership Screen

↓

Firestore
```

Modules should communicate through services rather than through UI components.

---

# Shared Services

Some services provide functionality used across multiple modules.

Examples:

- AuthService
- UserService
- NotificationService

These are considered shared infrastructure services.

Shared services should expose clear, stable interfaces.

They should avoid feature-specific behavior whenever possible.

---

# Feature-Specific Services

Each business capability should own its own service.

Examples:

- WalletService
- RewardService
- MembershipService
- ReferralService
- ChallengeService
- TransactionService

These services encapsulate business rules for their respective domains.

Business logic should not be duplicated across services.

---

# Avoiding Circular Dependencies

Circular dependencies are prohibited.

Incorrect example:

```
RewardService

↓

WalletService

↓

MembershipService

↓

RewardService
```

Instead, extract shared logic into an independent service or utility.

Correct example:

```
RewardService

↓

TransactionService

↓

Firestore
```

Each service should have a clear responsibility.

---

# Service Communication

When multiple services need to collaborate, designate one service as the workflow coordinator.

Example:

```
TransactionService

├── WalletService
├── MembershipService
├── RewardService
└── NotificationService
```

The coordinator manages the overall workflow.

Individual services remain focused on their own responsibilities.

---

# Utility Layer

Utility classes provide reusable, stateless functionality.

Examples:

- Date formatting
- Currency formatting
- Validators
- Extensions
- Constants
- Helper methods

Utility classes must never:

- Access Firestore
- Modify business state
- Navigate between screens
- Trigger business workflows

Utilities should remain pure functions whenever possible.

---

# Constants & Configuration

Application-wide constants should be centralized.

Examples:

- Membership thresholds
- Point conversion rates
- Default pagination size
- Date formats
- Currency formats
- Theme constants

Avoid scattering configuration values throughout the codebase.

---

# External Dependencies

The project relies on several external packages.

Examples:

- Firebase
- Google Sign-In
- QR Generator
- QR Scanner
- Local Notifications
- Shared Preferences

When introducing a new dependency:

1. Justify its necessity.
2. Prefer actively maintained packages.
3. Evaluate community adoption.
4. Review licensing.
5. Assess long-term maintenance.
6. Minimize package overlap.

Avoid adding packages that duplicate existing functionality.

---

# Dependency Injection Readiness

The current architecture allows services to be instantiated directly.

Future versions may adopt Dependency Injection frameworks if complexity increases.

Potential future options include:

- Provider
- Riverpod
- GetIt

Migration should preserve existing service boundaries.

Business logic should remain independent of the dependency injection mechanism.

---

# Cross-Cutting Concerns

Certain responsibilities affect multiple modules.

Examples:

- Authentication
- Logging
- Error handling
- Analytics
- Notifications
- Security
- Configuration

These concerns should be centralized rather than implemented independently in each feature module.

---

# Architectural Boundaries

Respect the ownership of each layer.

Examples:

Screen

✔ Display data

✘ Query Firestore directly

---

Widget

✔ Render UI

✘ Execute business logic

---

Service

✔ Execute business workflows

✘ Render UI

---

Model

✔ Represent structured data

✘ Perform network operations

---

Firebase

✔ Persist data

✘ Control application navigation

Violating these boundaries introduces unnecessary coupling.

---

# Dependency Review Checklist

Before introducing a new dependency, verify:

- Is this dependency necessary?
- Does it respect architectural boundaries?
- Can existing services be reused?
- Will it introduce circular dependencies?
- Is ownership clearly defined?
- Does it improve maintainability?
- Does it increase long-term scalability?
- Is the dependency documented?

Every new dependency should pass this review.

---

# Dependency Anti-Patterns

The following practices are prohibited.

❌ Circular dependencies.

❌ Business logic inside widgets.

❌ Firestore access inside screens.

❌ Service-to-service coupling without clear ownership.

❌ Utility classes containing business logic.

❌ Duplicate business rules across modules.

❌ Hardcoded configuration values.

❌ Excessive external package usage.

❌ Hidden dependencies.

❌ Architecture that depends on implementation details.

These anti-patterns increase technical debt and reduce long-term maintainability.

---

# Dependency Principles Summary

Every engineer and AI Agent should remember:

1. Dependencies flow downward.
2. Keep modules independent.
3. Avoid circular dependencies.
4. Centralize shared concerns.
5. Respect ownership boundaries.
6. Reuse before creating new abstractions.
7. Keep utilities stateless.
8. Document new dependencies.
9. Minimize external packages.
10. Protect architectural integrity above implementation convenience.

---

End of Part 7.

---

# Scalability Strategy

The Coffee Membership platform is designed as a long-term digital loyalty ecosystem rather than a single-purpose mobile application.

Every architectural decision should support future growth while minimizing disruption to existing features.

Scalability is not limited to handling more users.

It also includes:

- More features
- More business rules
- More modules
- More developers
- More outlets
- More data
- More integrations
- More deployment targets

The architecture should evolve without requiring major rewrites.

---

# Scalability Objectives

The platform should be capable of supporting future expansion in the following areas.

Business Growth

- Additional coffee outlets
- Franchise management
- Multi-brand support
- Corporate membership
- Business partnerships

Product Growth

- Subscription plans
- AI recommendations
- Personalized promotions
- Digital stamp cards
- Event registration
- Mobile ordering
- Table reservation

Technical Growth

- Cloud Functions
- Analytics platform
- Payment gateways
- External APIs
- Data warehouse
- Monitoring systems

Team Growth

- Multiple developers
- Dedicated frontend team
- Dedicated backend team
- QA engineers
- DevOps engineers

The architecture must remain understandable as the team expands.

---

# Modular Expansion

Future features should be added as independent modules.

Examples of future modules:

- Subscription Module
- AI Recommendation Module
- Inventory Module
- Order Management Module
- Event Module
- CRM Module
- Multi-Outlet Module
- Reporting Module
- Campaign Automation Module
- Gift Card Module

Existing modules should not be modified unnecessarily to accommodate new functionality.

Prefer extension over modification.

---

# Backend Evolution

The current backend is Firebase-based.

Future backend architecture may include:

```
Flutter

↓

Firebase Authentication

↓

Cloud Firestore

↓

Cloud Functions

↓

External APIs

↓

Third-Party Services
```

Potential future integrations include:

- Payment Gateway
- Email Service
- SMS Gateway
- WhatsApp Business API
- ERP Systems
- CRM Platforms
- BI Dashboards

The application should isolate external integrations behind service abstractions.

---

# Multi-Outlet Readiness

The architecture should support multiple coffee shop locations.

Future capabilities include:

- Outlet management
- Branch-specific promotions
- Branch inventory
- Branch cashiers
- Branch analytics
- Branch managers

Business data should be associated with outlet identifiers where appropriate.

---

# Multi-Role Expansion

Current roles include:

- Member
- Cashier
- Admin

Future roles may include:

- Store Manager
- Regional Manager
- Franchise Owner
- Customer Support
- Marketing
- Finance
- Super Administrator

Role validation should remain flexible enough to support additional permissions.

---

# Database Growth Strategy

Firestore collections should be designed for expansion.

Future collections may include:

- subscriptions
- inventory
- orders
- payments
- analytics
- audit_logs
- events
- campaigns
- outlets
- staff

Collection naming should remain consistent.

Relationships should remain well documented.

---

# Service Growth Strategy

As business complexity increases, services should remain focused.

Preferred evolution:

```
Small Services

↓

Well-Defined Responsibilities

↓

Workflow Coordination

↓

Independent Testing
```

Avoid creating large "God Services" responsible for unrelated business logic.

---

# UI Scalability

Future UI growth should prioritize:

- Reusable widgets
- Shared design components
- Responsive layouts
- Accessibility
- Theme consistency
- Animation consistency

The design system should evolve alongside the application.

---

# Performance Scalability

As the user base grows, performance considerations become increasingly important.

Future optimizations may include:

- Pagination
- Lazy loading
- Firestore query optimization
- Image caching
- Background synchronization
- Offline caching
- Selective data loading

Performance improvements should be guided by profiling rather than assumptions.

---

# Development Scalability

As more developers contribute to the project:

- Coding standards become mandatory.
- Documentation must remain current.
- Pull requests should remain focused.
- Architectural reviews become increasingly valuable.

Consistency is more important than individual coding style.

---

# Testing Scalability

Testing strategy should grow alongside the application.

Recommended progression:

Phase 1

- Manual testing

Phase 2

- Unit testing

Phase 3

- Widget testing

Phase 4

- Integration testing

Phase 5

- Automated regression testing

Testing should expand as business risk increases.

---

# Deployment Scalability

The project should support future deployment pipelines.

Potential future improvements include:

- CI/CD
- Automated testing
- Automated code analysis
- Automated versioning
- Automated release notes
- Staged deployments

Deployment automation should reduce human error.

---

# Documentation Scalability

Documentation is part of the architecture.

Every significant architectural change should update:

- Architecture documentation
- Firestore schema
- Business rules
- API flows
- Feature backlog
- Release notes

Documentation and implementation must evolve together.

---

# Migration Strategy

Architectural improvements should be introduced gradually.

Avoid large-scale rewrites whenever possible.

Preferred approach:

```
Current Architecture

↓

Incremental Improvement

↓

Module Refactoring

↓

Architecture Evolution
```

Small, well-planned improvements are preferable to disruptive rewrites.

---

# Scalability Anti-Patterns

The following practices reduce long-term scalability.

❌ Monolithic services.

❌ Oversized widgets.

❌ Business logic duplication.

❌ Hardcoded business rules.

❌ Feature-specific utilities.

❌ Tight module coupling.

❌ Large, unrelated pull requests.

❌ Unplanned database changes.

❌ Undocumented architectural decisions.

❌ Premature optimization without evidence.

These practices increase maintenance costs and reduce the system's ability to evolve.

---

# Scalability Principles

Every engineer and AI Agent should follow these principles.

1. Design for growth.
2. Prefer extension over modification.
3. Keep modules independent.
4. Avoid monolithic implementations.
5. Scale documentation together with code.
6. Introduce improvements incrementally.
7. Optimize only after measurement.
8. Protect architectural consistency.
9. Consider future business requirements.
10. Build software that remains maintainable for years.

---

End of Part 8.

---

# Architectural Decision Framework

Architecture is not only about structure.

It is also about making consistent decisions.

Every new feature, refactoring effort, database change, or integration should follow a structured decision-making process.

This framework ensures that architectural integrity is maintained as the Coffee Membership platform evolves.

---

# Core Decision Principles

Before implementing any change, evaluate it against these principles.

1. Simplicity
2. Maintainability
3. Scalability
4. Security
5. Consistency
6. Testability
7. Performance
8. User Experience

No single principle should dominate all others.

Architectural decisions should balance these concerns.

---

# Decision Process

Every implementation should follow this sequence.

```
Understand Requirement

↓

Analyze Existing Architecture

↓

Identify Impact

↓

Select Best Approach

↓

Implement

↓

Validate

↓

Document
```

Skipping analysis often leads to technical debt.

---

# Feature Evaluation Checklist

Before creating a new feature, answer the following questions.

- What business problem does this feature solve?
- Which module owns this feature?
- Does a similar feature already exist?
- Can an existing service be reused?
- Will new Firestore collections be required?
- Does this feature require new permissions?
- Does it affect existing business rules?
- Does it introduce new dependencies?
- Does it require documentation updates?

If any answer is unclear, pause implementation and clarify the design first.

---

# Refactoring Guidelines

Refactoring should improve the system without changing expected behavior.

Acceptable reasons for refactoring include:

- Reducing duplication
- Improving readability
- Simplifying architecture
- Improving performance (when measured)
- Increasing testability
- Strengthening security

Avoid refactoring solely for stylistic preferences.

---

# Introducing New Modules

Create a new module only when:

- It represents a distinct business capability.
- It has independent business rules.
- It is expected to evolve separately.
- Reusing an existing module would reduce clarity.

Do not create modules for minor UI differences.

---

# Modifying Existing Modules

When extending an existing module:

1. Preserve backward compatibility whenever possible.
2. Avoid breaking existing APIs.
3. Reuse existing models.
4. Extend services rather than duplicating logic.
5. Keep responsibilities focused.

Small extensions are preferable to large rewrites.

---

# Database Change Policy

Database modifications require careful review.

Before changing Firestore:

- Verify schema consistency.
- Evaluate migration impact.
- Preserve existing data.
- Update documentation.
- Consider indexing requirements.
- Review security implications.

Never make undocumented schema changes.

---

# External Integration Policy

Before integrating third-party services:

- Confirm the business need.
- Evaluate reliability.
- Assess maintenance status.
- Review licensing.
- Verify security.
- Isolate integration behind a service layer.

Direct dependency on external APIs from UI code is prohibited.

---

# Performance Decision Framework

Before optimizing:

1. Measure current performance.
2. Identify the bottleneck.
3. Select the smallest effective improvement.
4. Validate the results.

Avoid premature optimization.

---

# Security Decision Framework

Every new feature should answer:

- Does it expose sensitive data?
- Does it require authentication?
- Does it require authorization?
- Can input be manipulated?
- Are Firestore rules sufficient?
- Should operations be logged?

Security should be considered from the beginning, not added later.

---

# User Experience Evaluation

Every feature should improve at least one aspect of the user experience.

Examples:

- Faster completion
- Fewer steps
- Better feedback
- Clearer messaging
- Improved accessibility
- Reduced cognitive load

Complex implementations that do not improve the user experience should be reconsidered.

---

# Documentation Requirement

Architectural changes should be reflected in documentation.

Update, when applicable:

- ARCHITECTURE.md
- FIRESTORE_SCHEMA.md
- API_FLOW.md
- BUSINESS_RULES.md
- FEATURE_BACKLOG.md
- CHANGELOG.md

Documentation is part of the implementation.

---

# Decision Anti-Patterns

Avoid the following behaviors.

❌ Implementing before understanding requirements.

❌ Creating duplicate features.

❌ Ignoring existing architecture.

❌ Making undocumented database changes.

❌ Introducing unnecessary dependencies.

❌ Optimizing without evidence.

❌ Refactoring without clear benefit.

❌ Choosing convenience over maintainability.

These behaviors increase technical debt and reduce project quality.

---

# Decision Principles Summary

Every engineer and AI Agent should remember:

1. Understand before implementing.
2. Reuse before creating.
3. Extend before replacing.
4. Measure before optimizing.
5. Secure before deploying.
6. Document before closing a task.
7. Prefer incremental improvements.
8. Protect architectural consistency.
9. Consider long-term impact.
10. Make decisions that future contributors can understand.

---

End of Part 9.

---

# Architecture Governance

The architecture of the Coffee Membership platform is a long-term strategic asset.

It defines how the system is structured, how components interact, and how future development should proceed.

Every engineer and AI Agent contributing to this project is responsible for preserving architectural consistency.

Architecture is not optional guidance.

It is the foundation upon which all implementation decisions are made.

---

# Source of Truth

The following documents collectively define the architecture of the Coffee Membership platform.

Primary documents:

- ARCHITECTURE.md
- FIRESTORE_SCHEMA.md
- API_FLOW.md
- FOLDER_STRUCTURE.md

Supporting documents:

- BUSINESS_RULES.md
- FEATURE_BACKLOG.md
- ROADMAP.md
- DESIGN_SYSTEM.md
- TEST_PLAN.md

When implementation conflicts with documentation:

1. Review the documentation.
2. Determine whether the documentation is outdated.
3. Update the documentation if the architecture has intentionally evolved.
4. Never silently diverge from documented architecture.

Documentation and implementation must remain synchronized.

---

# Architecture Compliance

Every implementation should comply with the architectural principles defined in this repository.

Before completing any task, verify:

- Layer boundaries are respected.
- Business logic remains inside services.
- Navigation follows approved patterns.
- State management follows project standards.
- Firestore access occurs only through services.
- Module ownership is preserved.
- Documentation is updated when necessary.

Architectural compliance is considered part of the definition of done.

---

# Code Review Expectations

Every code review should evaluate more than code correctness.

Reviewers should verify:

- Architectural consistency
- Readability
- Maintainability
- Reusability
- Security
- Performance
- Testability
- Documentation impact

Code that functions correctly but violates architectural principles should be revised before acceptance.

---

# AI Agent Responsibilities

When acting on this repository, the AI Agent must:

- Read relevant documentation before implementation.
- Reuse existing modules whenever appropriate.
- Avoid unnecessary abstractions.
- Preserve backward compatibility where practical.
- Explain significant architectural decisions.
- Keep implementations focused and incremental.
- Prefer maintainability over cleverness.
- Update documentation when architecture changes.

The AI Agent should behave as a senior software engineer who values long-term project health.

---

# Human Developer Responsibilities

Human contributors should:

- Keep documentation current.
- Review AI-generated code critically.
- Reject implementations that introduce unnecessary complexity.
- Protect architectural boundaries.
- Record major design decisions.
- Encourage consistency across the project.

Architecture is a shared responsibility.

---

# Definition of Done (Architecture)

A task is considered architecturally complete only when:

- Functional requirements are implemented.
- Business rules are respected.
- Error handling is complete.
- Logging is appropriate.
- Security considerations are addressed.
- No prohibited architectural patterns are introduced.
- Documentation is updated if required.
- Existing functionality remains unaffected.

Completing code alone is not sufficient.

---

# Architecture Evolution

Architecture should evolve intentionally.

When changes become necessary:

1. Identify the problem.
2. Evaluate alternative solutions.
3. Assess long-term impact.
4. Update documentation.
5. Implement incrementally.
6. Validate results.

Large architectural rewrites should be avoided unless there is a compelling business or technical justification.

---

# Measuring Architectural Health

The long-term health of the project can be evaluated using indicators such as:

- Low code duplication
- Clear module ownership
- Minimal circular dependencies
- Predictable data flow
- Consistent navigation
- Stable business services
- Well-documented changes
- High testability
- Low regression rate
- Ease of onboarding new contributors

These indicators should improve over time.

---

# Continuous Improvement

Architecture is never truly finished.

The team should regularly:

- Review architectural decisions.
- Remove technical debt.
- Simplify overly complex implementations.
- Improve documentation.
- Modernize tooling when justified.
- Strengthen automated testing.
- Improve development workflows.

Continuous improvement should be incremental and evidence-based.

---

# Guiding Philosophy

The Coffee Membership platform is intended to become a professional, scalable, and maintainable software product.

Every contribution should support that vision.

Short-term convenience must never compromise long-term quality.

The best architecture is not the most complex.

The best architecture is the one that remains understandable, adaptable, and reliable as the product grows.

---

# Final Principles

Every engineer and AI Agent should remember these principles throughout the life of the project.

1. Build with purpose.
2. Preserve consistency.
3. Respect module ownership.
4. Keep business logic centralized.
5. Prefer simplicity.
6. Design for future growth.
7. Document meaningful changes.
8. Improve incrementally.
9. Protect maintainability.
10. Treat architecture as a product, not a document.

---

# End of Document

This document serves as the official architectural reference for the Coffee Membership platform.

All future development should align with the principles and standards defined herein.

End of ARCHITECTURE.md.