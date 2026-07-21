# Folder Structure

Version : 1.0

---

# Purpose

This document defines the official project organization standard for the Coffee Membership platform.

A consistent folder structure is essential for:

- Maintainability
- Scalability
- Readability
- Collaboration
- AI-assisted development
- Faster onboarding
- Easier debugging
- Long-term product evolution

Every engineer and AI Agent must follow this document when creating, modifying, or reorganizing files and directories.

This document serves as the single source of truth for project organization.

---

# Project Organization Philosophy

The Coffee Membership project is organized according to the following principles.

## 1. Separation of Concerns

Each folder should have one clear responsibility.

Examples:

```
models/
```

Contains only data models.

Never place business logic here.

---

```
services/
```

Contains business logic.

Never place UI components here.

---

```
screens/
```

Contains user interface pages.

Never perform direct Firestore operations here.

---

```
widgets/
```

Contains reusable UI components.

Widgets should remain presentation-focused.

---

## 2. Single Responsibility Principle

Every file should have one primary purpose.

Good examples:

```
auth_service.dart

reward_service.dart

wallet_service.dart

membership_service.dart
```

Bad examples:

```
app_service.dart

helper.dart

utils.dart

manager.dart
```

Generic files tend to grow uncontrollably and should be avoided.

---

## 3. Feature-Oriented Thinking

Features should be logically grouped.

Example:

```
Reward

↓

Model

↓

Service

↓

Screen

↓

Widget
```

Instead of scattering related code throughout unrelated folders.

---

## 4. Modular Architecture

The project should evolve as independent modules.

Examples:

```
Authentication

Membership

Wallet

Rewards

Challenges

Promotions

Notifications

Transactions
```

Each module should minimize dependencies on other modules.

---

## 5. High Cohesion

Files inside a folder should be closely related.

Example:

```
reward/

reward_model.dart

reward_service.dart

reward_screen.dart
```

Everything inside the module serves the same business capability.

---

## 6. Low Coupling

Modules should communicate through well-defined interfaces.

Avoid:

```
Screen

↓

Firestore
```

Preferred:

```
Screen

↓

Service

↓

Repository (Future)

↓

Firestore
```

This reduces implementation dependencies.

---

## 7. Business-Driven Organization

Business domains should define project organization.

Examples:

```
Membership

Wallet

Reward

Referral

Promotion

Challenge

Subscription (Future)

Coffee Passport (Future)
```

Business concepts are more stable than implementation details.

---

## 8. Scalability First

Every folder should support future growth.

The architecture should comfortably expand from:

```
30 files

↓

300 files

↓

3000 files
```

Without requiring major reorganization.

---

# Architectural Layers

The project follows a layered architecture.

```
Presentation Layer

↓

Business Layer

↓

Data Layer

↓

Infrastructure Layer
```

Responsibilities should never overlap.

---

## Presentation Layer

Responsible for:

- Screens
- Widgets
- Themes
- Navigation
- Animations
- User Interaction

Presentation should not contain business calculations.

---

## Business Layer

Responsible for:

- Business rules
- Validation
- Workflow
- Loyalty engine
- Membership engine
- Reward processing

Business logic belongs inside services.

---

## Data Layer

Responsible for:

- Models
- Repositories (Future)
- Serialization
- Firestore mapping
- DTO conversion

The data layer should not contain UI code.

---

## Infrastructure Layer

Responsible for:

- Firebase
- Storage
- Messaging
- Cloud Functions
- API integrations
- Local storage

Infrastructure should remain replaceable whenever possible.

---

# Dependency Direction

Dependencies should always flow downward.

```
UI

↓

Service

↓

Repository (Future)

↓

Database
```

Never reverse this dependency.

Forbidden example:

```
Service

↓

Widget
```

Business logic must never depend on UI.

---

# Naming Philosophy

Folder names should be:

- Clear
- Singular when appropriate
- Predictable
- Business-oriented
- Lowercase
- Snake_case if necessary

Good examples:

```
screens

services

models

widgets

membership

transactions
```

Avoid:

```
misc

others

new

backup

temp

helper

random
```

Folder names should communicate intent immediately.

---

# AI Agent Expectations

Before creating a new folder, the AI Agent must ask:

1. Does an appropriate folder already exist?
2. Does this folder represent a business capability?
3. Can the existing structure be extended instead?
4. Will this folder remain useful in the future?
5. Does it follow the architectural layers?

Creating unnecessary folders increases project complexity.

---

# Project Organization Principles

Every engineer and AI Agent should remember:

1. Organize by business capability.
2. Keep responsibilities separated.
3. Avoid generic folders.
4. Prefer modular organization.
5. Keep dependencies one-directional.
6. Design for future growth.
7. Respect architectural boundaries.
8. Maintain consistency across the project.
9. Reduce coupling between modules.
10. Structure is part of software quality.

---

End of Part 1.

---

# Root Directory Structure

The root directory is the highest level of the Coffee Membership project.

Every top-level folder has a clearly defined responsibility.

Only folders with long-term architectural value should exist at the project root.

---

# Root Directory Overview

Recommended structure:

```
coffee_membership/

│
├── lib/
├── assets/
├── docs/
├── test/
├── integration_test/
├── android/
├── ios/
├── web/
├── macos/
├── windows/
├── linux/
├── scripts/
├── tools/
│
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
├── firebase.json
├── firestore.rules
├── firestore.indexes.json
├── README.md
└── CHANGELOG.md
```

The project root should remain clean and easy to navigate.

---

# lib/

Purpose:

Contains the entire Flutter application source code.

Examples:

```
models/

services/

screens/

widgets/

theme/

routes/

utils/
```

Never place documentation or assets inside `lib/`.

---

# assets/

Purpose:

Stores static application resources.

Examples:

```
images/

icons/

fonts/

animations/

lottie/

sounds/
```

Assets should never contain executable code.

---

# docs/

Purpose:

Contains all project documentation.

Examples:

```
Architecture

Business Rules

Roadmap

Design System

AI Instructions

Testing

Release Notes
```

Documentation should evolve together with the source code.

---

# test/

Purpose:

Contains automated unit tests and widget tests.

Examples:

```
service_test.dart

model_test.dart

widget_test.dart
```

Tests should mirror the application structure whenever possible.

---

# integration_test/

Purpose:

Contains end-to-end integration tests.

Examples:

```
login_flow_test.dart

reward_flow_test.dart

transaction_flow_test.dart
```

Integration tests validate complete user journeys.

---

# android/

Purpose:

Contains Android platform-specific configuration and native code.

Examples:

```
AndroidManifest.xml

Gradle

Firebase configuration

Permissions
```

Avoid modifying native files unless platform-specific functionality requires it.

---

# ios/

Purpose:

Contains iOS platform-specific configuration.

Examples:

```
Info.plist

Runner

Firebase

Capabilities
```

Platform-specific changes should remain isolated.

---

# web/

Purpose:

Contains web platform configuration.

Examples:

```
index.html

manifest.json

icons
```

Only web-specific resources belong here.

---

# macOS/

Purpose:

Desktop platform support for macOS.

---

# windows/

Purpose:

Desktop platform support for Windows.

---

# linux/

Purpose:

Desktop platform support for Linux.

---

# scripts/

Purpose:

Stores automation scripts used during development.

Examples:

```
build_release.sh

deploy.sh

generate_icons.sh

backup_firestore.sh
```

Scripts should automate repetitive development tasks.

---

# tools/

Purpose:

Contains internal development utilities.

Examples:

```
migration_tools/

schema_generator/

documentation_tools/

asset_optimizer/
```

Tools assist development but are not shipped with the application.

---

# pubspec.yaml

Purpose:

Defines:

- Dependencies
- Assets
- Fonts
- Flutter configuration

This is the primary project configuration file.

---

# pubspec.lock

Purpose:

Locks dependency versions for reproducible builds.

This file should generally be committed to version control for Flutter applications.

---

# analysis_options.yaml

Purpose:

Defines linting and static analysis rules.

Consistent linting improves code quality across the project.

---

# firebase.json

Purpose:

Stores Firebase project configuration.

Should only be modified when Firebase services are added or reconfigured.

---

# firestore.rules

Purpose:

Defines Firestore security rules.

Security rules should evolve together with application features.

---

# firestore.indexes.json

Purpose:

Defines composite indexes used by Firestore queries.

Indexes should be version controlled.

---

# README.md

Purpose:

Provides an overview of the project.

Typical contents:

- Introduction
- Installation
- Running the project
- Development setup
- Contribution guide

README should always remain up to date.

---

# CHANGELOG.md

Purpose:

Tracks project changes across releases.

Each release should document:

- New features
- Improvements
- Bug fixes
- Breaking changes

Change history should remain permanent.

---

# Root Directory Rules

The project root should remain uncluttered.

Avoid creating folders such as:

```
temp/

backup/

old/

misc/

new/

test123/

sample/
```

Temporary development artifacts should not be committed.

---

# Version Control Considerations

Version-controlled items include:

- Source code
- Documentation
- Configuration
- Assets
- Tests
- Scripts

Generated files, caches, and build artifacts should follow `.gitignore`.

---

# AI Agent Responsibilities

Before creating a new root-level folder, the AI Agent must verify:

1. Is a new root folder truly necessary?
2. Can the content fit within an existing directory?
3. Does the folder have long-term architectural value?
4. Will it remain useful as the project grows?
5. Is it documented?

Root-level changes should be rare and intentional.

---

# Root Structure Principles

Every engineer and AI Agent should remember:

1. Keep the project root clean.
2. Separate source code from assets and documentation.
3. Isolate platform-specific files.
4. Organize tests independently.
5. Version-control important configuration.
6. Avoid temporary folders.
7. Automate repetitive tasks through scripts.
8. Keep documentation alongside development.
9. Minimize unnecessary top-level directories.
10. Project organization reflects engineering quality.

---

End of Part 2.

---

# lib/ Directory Structure

The `lib/` directory contains the entire Flutter application source code.

It is the most important directory in the project.

Every source file must belong to a clearly defined architectural layer.

No source file should exist without a logical home.

---

# Recommended Structure

```
lib/

│
├── config/
├── constants/
├── models/
├── services/
├── repositories/          (Future)
├── providers/             (Future)
├── controllers/           (Future)
├── routes/
├── screens/
├── widgets/
├── theme/
├── utils/
├── extensions/
├── helpers/               (Very Limited)
├── mixins/                (Future)
├── generated/
│
├── firebase_options.dart
└── main.dart
```

The project should evolve without changing this overall structure.

---

# main.dart

Purpose:

Application entry point.

Responsibilities:

- Initialize Flutter
- Initialize Firebase
- Initialize SharedPreferences
- Register services
- Configure routing
- Configure themes
- Launch application

Business logic should never be implemented inside `main.dart`.

---

# firebase_options.dart

Purpose:

Contains Firebase configuration generated by FlutterFire CLI.

This file should never be edited manually.

---

# config/

Purpose:

Application configuration.

Examples:

```
app_config.dart

environment.dart

firebase_config.dart

api_config.dart
```

Configuration should be centralized.

Avoid scattering configuration values throughout the project.

---

# constants/

Purpose:

Contains immutable application constants.

Examples:

```
colors.dart

strings.dart

app_sizes.dart

durations.dart

routes.dart

firestore_keys.dart
```

Constants improve consistency and reduce duplication.

---

# models/

Purpose:

Represents business entities.

Examples:

```
UserModel

RewardModel

PromoModel

ChallengeModel

TransactionModel

MembershipModel
```

Models should contain:

- Fields
- Serialization
- Deserialization
- Equality
- Copy methods

Models should never contain business logic.

---

# services/

Purpose:

Contains business logic.

Examples:

```
AuthService

UserService

RewardService

MembershipService

WalletService

TransactionService

NotificationService
```

Responsibilities:

- Business rules
- Validation
- Firestore interaction
- Workflows
- Data manipulation

Services are the heart of the application.

---

# repositories/ (Future)

Purpose:

Separate data access from business logic.

Example:

```
RewardRepository

UserRepository

WalletRepository
```

Repositories communicate with:

- Firestore
- REST API
- Local Storage

Services should communicate with repositories rather than databases directly.

---

# providers/ (Future)

Purpose:

State management.

Possible technologies:

- Riverpod
- Provider

Responsibilities:

- UI state
- Reactive updates
- Loading state
- Error state

Business calculations should remain inside services.

---

# controllers/ (Future)

Purpose:

Coordinate UI interactions.

Controllers may:

- Handle form logic
- Coordinate multiple services
- Manage complex workflows

Controllers should remain lightweight.

---

# routes/

Purpose:

Defines application navigation.

Examples:

```
app_router.dart

route_names.dart

route_guard.dart
```

Navigation rules should remain centralized.

---

# screens/

Purpose:

Contains application pages.

Examples:

```
login_screen.dart

home_screen.dart

reward_screen.dart

profile_screen.dart
```

Screens should:

- Display UI
- Receive user input
- Call services
- Display results

Screens should not implement business rules.

---

# widgets/

Purpose:

Reusable UI components.

Examples:

```
PromoCard

RewardCard

BalanceCard

MembershipBadge

CustomButton

CustomTextField
```

Widgets should be reusable across multiple screens.

---

# theme/

Purpose:

Centralized visual styling.

Examples:

```
app_theme.dart

colors.dart

typography.dart

button_theme.dart
```

UI consistency begins here.

---

# utils/

Purpose:

Utility functions.

Examples:

```
DateFormatter

CurrencyFormatter

Validators

QRCodeGenerator
```

Utilities should remain stateless.

Avoid placing business logic here.

---

# extensions/

Purpose:

Dart extension methods.

Examples:

```
StringExtension

DateTimeExtension

BuildContextExtension
```

Extensions improve readability without changing business behavior.

---

# helpers/

Purpose:

Very limited usage.

Allowed only when functionality does not belong elsewhere.

Examples:

```
FileHelper

ImageHelper
```

Avoid creating generic helper files.

Most helper logic belongs inside services or utilities.

---

# mixins/ (Future)

Purpose:

Reusable behaviors shared across multiple classes.

Use sparingly.

Composition is generally preferred over mixins.

---

# generated/

Purpose:

Contains automatically generated files.

Examples:

```
json_serializable

freezed

localization

build_runner
```

Never modify generated files manually.

---

# Layer Communication

Allowed dependency flow:

```
Screen

↓

Widget

↓

Service

↓

Repository

↓

Firestore
```

Never reverse this direction.

---

# Forbidden Dependencies

Examples:

❌

```
Model

↓

Widget
```

❌

```
Service

↓

Screen
```

❌

```
Service

↓

BuildContext
```

❌

```
Model

↓

Firestore
```

Business layers should remain independent from presentation.

---

# File Placement Rules

Before creating a new file, ask:

- Is it UI?
- Is it business logic?
- Is it configuration?
- Is it reusable?
- Is it data?
- Is it state?
- Is it infrastructure?

Every file should have one obvious location.

---

# AI Agent Responsibilities

Whenever creating source code, the AI Agent must:

1. Place files in the correct layer.
2. Respect dependency direction.
3. Avoid duplicate implementations.
4. Keep business logic inside services.
5. Keep UI inside screens and widgets.
6. Keep models lightweight.
7. Document significant structural changes.
8. Preserve architectural consistency.

---

# lib/ Structure Principles

Every engineer and AI Agent should remember:

1. `main.dart` only bootstraps the application.
2. Models represent data, not behavior.
3. Services own business logic.
4. Screens display information.
5. Widgets are reusable UI.
6. Configuration is centralized.
7. Constants eliminate duplication.
8. Utilities remain stateless.
9. Dependencies flow downward.
10. The `lib/` directory is the foundation of the entire application.

---

End of Part 3.

---

# Feature Module Organization

As the Coffee Membership platform grows, features should evolve into independent modules.

Each module represents a single business capability and contains all files required to implement that capability.

This approach improves scalability, maintainability, and team collaboration.

---

# Why Feature Modules?

Organizing by business capability provides several advantages:

- Easier navigation
- Reduced coupling
- Better ownership
- Faster onboarding
- Independent development
- Simplified testing
- Future microservice compatibility

Business domains remain more stable than implementation details.

---

# Recommended Module Structure

Example:

```
features/

membership/

reward/

wallet/

promotion/

challenge/

transaction/

notification/

referral/

subscription/ (Future)

coffee_passport/ (Future)

gift_card/ (Future)
```

Each module should encapsulate its own responsibilities.

---

# Internal Module Structure

A mature feature module should follow a consistent layout.

Example:

```
reward/

│
├── models/
├── services/
├── repositories/      (Future)
├── providers/         (Future)
├── screens/
├── widgets/
├── utils/
├── constants/
└── README.md
```

Not every module requires every folder, but the organization pattern should remain consistent.

---

# Module Responsibilities

Each feature module owns:

- Business rules
- UI screens
- Reusable widgets
- Validation logic
- Models
- Services
- Documentation (when applicable)

Avoid spreading one feature across unrelated modules.

---

# Example: Reward Module

```
reward/

├── models/
│   └── reward_model.dart
│
├── services/
│   └── reward_service.dart
│
├── screens/
│   └── reward_screen.dart
│
├── widgets/
│   ├── reward_card.dart
│   ├── reward_tile.dart
│   └── reward_dialog.dart
│
└── README.md
```

All reward-related code should remain within the Reward module.

---

# Example: Wallet Module

```
wallet/

├── models/
│   └── wallet_transaction.dart
│
├── services/
│   └── wallet_service.dart
│
├── screens/
│   └── wallet_screen.dart
│
├── widgets/
│   ├── balance_card.dart
│   └── transaction_item.dart
│
└── README.md
```

Wallet functionality should not depend directly on unrelated modules.

---

# Example: Membership Module

```
membership/

├── models/
├── services/
├── screens/
├── widgets/
├── constants/
└── README.md
```

Membership owns:

- Tier calculation
- Tier benefits
- Membership upgrades
- Membership status

---

# Cross-Module Communication

Modules should communicate through services and well-defined interfaces.

Preferred flow:

```
Reward Module

↓

RewardService

↓

MembershipService

↓

TransactionService
```

Avoid direct UI-to-UI communication between modules.

---

# Shared Components

Common UI elements should remain outside feature modules.

Examples:

```
widgets/

CustomButton

LoadingOverlay

AppCard

EmptyState

ErrorView
```

Only reusable, application-wide components belong in the shared `widgets/` directory.

---

# Shared Utilities

Utilities used across multiple modules should remain centralized.

Examples:

```
utils/

CurrencyFormatter

DateFormatter

Validators

QRCodeGenerator
```

Avoid duplicating utility functions inside feature modules.

---

# Module Independence

Every feature should minimize dependencies on other modules.

A module should be understandable and testable in isolation.

If removing one module breaks unrelated modules, the architecture should be reviewed.

---

# Future Expansion

New modules may include:

```
Subscription

Gift Card

Coffee Passport

Inventory

Reservation

Order Tracking

Store Locator

Coupons

Achievements

AI Recommendation
```

These should follow the same module organization standards.

---

# README for Modules

Large modules should include a `README.md`.

Typical contents:

- Purpose
- Responsibilities
- Public APIs
- Dependencies
- Business rules
- Known limitations

Module documentation improves maintainability.

---

# Splitting Large Modules

When a module becomes too large, split it by responsibility.

Example:

```
transaction/

├── payment/

├── receipt/

├── history/

├── refund/
```

Avoid creating oversized modules that handle multiple business domains.

---

# AI Agent Responsibilities

When creating a new feature, the AI Agent must:

1. Determine the owning business module.
2. Reuse existing modules whenever possible.
3. Avoid duplicating business logic.
4. Keep related files together.
5. Follow the standard internal module structure.
6. Update module documentation if required.
7. Respect module boundaries.
8. Plan for future expansion.

Feature organization is a long-term architectural decision.

---

# Feature Module Principles

Every engineer and AI Agent should remember:

1. Organize around business capabilities.
2. Keep modules cohesive.
3. Minimize inter-module dependencies.
4. Share only truly reusable components.
5. Avoid duplicate implementations.
6. Make modules independently understandable.
7. Document large modules.
8. Design for future growth.
9. Split modules by responsibility, not by file count.
10. A well-structured module is easier to develop, test, and maintain.

---

End of Part 4.

---

# Asset & Resource Organization

The `assets/` directory contains all static resources used by the Coffee Membership platform.

Assets are an essential part of the user experience and should be organized with the same level of discipline as source code.

Poor asset organization leads to duplication, inconsistent branding, larger application size, and difficult maintenance.

---

# Asset Organization Philosophy

Assets should be:

- Clearly categorized.
- Easy to locate.
- Consistently named.
- Optimized for performance.
- Version controlled.
- Reusable whenever possible.

Every asset should have a defined purpose.

---

# Recommended Asset Structure

```
assets/

│
├── images/
├── icons/
├── logos/
├── illustrations/
├── banners/
├── products/
├── rewards/
├── avatars/
├── backgrounds/
├── animations/
├── lottie/
├── sounds/
├── fonts/
├── translations/
└── placeholders/
```

Additional folders may be added only when they represent a long-term business need.

---

# images/

Purpose:

General-purpose images used throughout the application.

Examples:

```
home_header.png

coffee_shop.jpg

membership_card.png
```

Images should not be mixed with icons or illustrations.

---

# icons/

Purpose:

Custom application icons.

Examples:

```
wallet_icon.svg

reward_icon.svg

membership_icon.svg
```

Prefer vector formats (SVG) whenever possible.

---

# logos/

Purpose:

Brand assets.

Examples:

```
logo_primary.png

logo_white.png

logo_dark.png

logo_symbol.svg
```

Brand assets should never be modified without updating the design documentation.

---

# illustrations/

Purpose:

Decorative graphics used in onboarding, empty states, and marketing.

Examples:

```
welcome.svg

empty_reward.svg

offline.svg
```

Illustrations should maintain a consistent visual style.

---

# banners/

Purpose:

Marketing and promotional banners.

Examples:

```
summer_campaign.png

ramadan_banner.png

christmas_sale.jpg
```

Campaign assets should be organized by event or season when appropriate.

---

# products/

Purpose:

Images of menu items.

Example structure:

```
products/

coffee/

tea/

pastry/

dessert/
```

Product images should follow consistent dimensions and naming.

---

# rewards/

Purpose:

Images representing loyalty rewards.

Examples:

```
free_coffee.png

voucher_50k.png

exclusive_mug.jpg
```

Reward images should match entries in the reward catalog.

---

# avatars/

Purpose:

Default profile images and avatar placeholders.

Examples:

```
default_avatar.png

guest_avatar.png

admin_avatar.png
```

User-uploaded avatars should be stored in Firebase Storage, not in assets.

---

# backgrounds/

Purpose:

Background graphics used across the application.

Examples:

```
login_background.jpg

profile_background.png
```

Background images should be optimized to reduce application size.

---

# animations/

Purpose:

Animation resources.

Examples:

```
loading.gif

success_animation.webp
```

Prefer lightweight formats for performance.

---

# lottie/

Purpose:

Lottie animation files.

Examples:

```
success.json

empty_state.json

reward_claimed.json
```

Lottie animations should be preferred over GIFs when suitable.

---

# sounds/

Purpose:

Application sound effects.

Examples:

```
notification.mp3

success.wav

error.wav
```

Audio should be short, compressed, and used sparingly.

---

# fonts/

Purpose:

Custom typography resources.

Examples:

```
Poppins-Regular.ttf

Poppins-Bold.ttf

Montserrat-SemiBold.ttf
```

Fonts should be declared in `pubspec.yaml`.

---

# translations/

Purpose:

Localization resources.

Future examples:

```
en.json

id.json

ja.json
```

Translations should be organized by locale code.

---

# placeholders/

Purpose:

Fallback assets displayed when data is unavailable.

Examples:

```
placeholder_product.png

placeholder_avatar.png

placeholder_banner.png
```

Placeholders improve user experience during loading or error states.

---

# Asset Naming Standards

Use lowercase letters and snake_case.

Good examples:

```
reward_card.png

coffee_latte.jpg

profile_background.webp
```

Avoid:

```
RewardCard.PNG

IMG001.JPG

newBannerFinal2.png

coffee image.png
```

File names should clearly describe their content.

---

# Asset Optimization

Before adding new assets:

- Compress images.
- Resize to appropriate dimensions.
- Remove unnecessary metadata.
- Prefer SVG for icons.
- Prefer WebP where supported.
- Avoid oversized files.

Optimized assets improve application performance and reduce download size.

---

# Asset Reuse

Before adding a new asset, verify:

1. Does a similar asset already exist?
2. Can an existing asset be reused?
3. Is the new asset required?
4. Does it follow branding guidelines?

Avoid duplicate visual resources.

---

# Asset Lifecycle

Every asset should have a lifecycle.

```
Created

↓

Reviewed

↓

Approved

↓

Used

↓

Updated

↓

Deprecated

↓

Removed
```

Unused assets should be removed to reduce application size.

---

# AI Agent Responsibilities

When working with assets, the AI Agent must:

1. Place assets in the correct folder.
2. Follow naming conventions.
3. Avoid duplicate resources.
4. Reference assets through centralized constants when possible.
5. Keep `pubspec.yaml` synchronized.
6. Remove obsolete assets.
7. Preserve branding consistency.
8. Update documentation when asset organization changes.

---

# Asset Organization Principles

Every engineer and AI Agent should remember:

1. Assets are part of the architecture.
2. Organize by purpose, not by file type alone.
3. Use clear and descriptive names.
4. Optimize resources before inclusion.
5. Reuse existing assets whenever possible.
6. Separate brand assets from content assets.
7. Keep localization resources organized.
8. Remove unused resources regularly.
9. Maintain consistency across all platforms.
10. Well-managed assets improve both performance and maintainability.

---

End of Part 5.

---

# Documentation Structure

The `docs/` directory contains all long-term project knowledge.

Documentation is considered part of the software architecture.

Every significant engineering decision, business rule, and development standard should be documented.

The documentation should evolve together with the source code.

---

# Documentation Philosophy

Documentation exists to:

- Preserve project knowledge.
- Support AI-assisted development.
- Accelerate onboarding.
- Reduce implementation ambiguity.
- Standardize engineering practices.
- Improve long-term maintainability.

Undocumented decisions should be considered incomplete.

---

# Recommended Documentation Structure

```
docs/

│
├── 00_AI_AGENT/
├── 01_ARCHITECTURE/
├── 02_PRODUCT/
├── 03_DESIGN/
├── 04_QA/
```

Each directory owns a specific knowledge domain.

---

# 00_AI_AGENT/

Purpose:

Defines how AI Agents should understand, analyze, and contribute to the project.

Files:

```
AI_MASTER_GUIDE.md

AI_WORKFLOW.md

AI_RULES.md

AI_PROMPT_TEMPLATE.md
```

These documents establish the operational contract for AI-assisted development.

---

# 01_ARCHITECTURE/

Purpose:

Documents the technical architecture of the application.

Files:

```
ARCHITECTURE.md

FIRESTORE_SCHEMA.md

API_FLOW.md

FOLDER_STRUCTURE.md
```

These files describe how the application is built and organized.

---

# 02_PRODUCT/

Purpose:

Defines product strategy and business direction.

Files:

```
FEATURE_BACKLOG.md

ROADMAP.md

BUSINESS_RULES.md

CHANGELOG.md
```

Product documentation should reflect current and planned capabilities.

---

# 03_DESIGN/

Purpose:

Maintains the visual identity and user experience guidelines.

Files:

```
DESIGN_SYSTEM.md

UI_COMPONENTS.md

BRAND_GUIDELINE.md
```

Design documentation ensures a consistent interface across the application.

---

# 04_QA/

Purpose:

Documents testing and release processes.

Files:

```
TEST_PLAN.md

RELEASE_CHECKLIST.md

KNOWN_ISSUES.md
```

Quality assurance documentation supports reliable software delivery.

---

# Documentation Ownership

Each document should have a clear purpose and owner.

Examples:

| Directory | Primary Responsibility |
|-----------|------------------------|
| 00_AI_AGENT | AI development guidance |
| 01_ARCHITECTURE | Technical architecture |
| 02_PRODUCT | Business and product planning |
| 03_DESIGN | User interface and branding |
| 04_QA | Testing and release quality |

Responsibilities should not overlap unnecessarily.

---

# Documentation Lifecycle

Every document follows the same lifecycle.

```
Created

↓

Reviewed

↓

Approved

↓

Published

↓

Maintained

↓

Archived (if obsolete)
```

Outdated documentation should be revised or retired.

---

# Documentation Update Rules

Documentation must be updated whenever:

- A new feature is introduced.
- A business rule changes.
- The Firestore schema changes.
- The architecture changes.
- A folder structure changes.
- A public API changes.
- The design system changes.
- The testing strategy changes.

Documentation updates are part of the implementation process.

---

# Versioning

Major documentation changes should include:

- Version number (optional).
- Date of update.
- Summary of changes (through `CHANGELOG.md` when appropriate).

This helps maintain historical context.

---

# Writing Standards

All documentation should:

- Use clear English.
- Follow consistent terminology.
- Prefer Markdown.
- Use headings logically.
- Include diagrams or code blocks where useful.
- Avoid unnecessary repetition.

Clarity is more valuable than verbosity.

---

# Cross-References

Documents should reference related documentation when appropriate.

Examples:

- `ARCHITECTURE.md` ↔ `API_FLOW.md`
- `FIRESTORE_SCHEMA.md` ↔ `BUSINESS_RULES.md`
- `DESIGN_SYSTEM.md` ↔ `UI_COMPONENTS.md`
- `ROADMAP.md` ↔ `FEATURE_BACKLOG.md`

Cross-references help maintain consistency across the documentation set.

---

# AI Agent Responsibilities

Whenever the AI Agent modifies the project, it must determine whether documentation also requires updates.

Minimum checks include:

1. Has the architecture changed?
2. Has the schema changed?
3. Has the business flow changed?
4. Has a new feature been added?
5. Has a folder been introduced or removed?
6. Have business rules changed?
7. Has the UI pattern changed?
8. Has the testing process changed?

If the answer is "yes" to any question, the relevant documentation should be updated before the task is considered complete.

---

# Documentation Quality Checklist

Every document should be:

- Accurate.
- Complete.
- Current.
- Consistent.
- Understandable.
- Actionable.
- Searchable.
- Easy to maintain.

Documentation quality directly affects development quality.

---

# Documentation Principles

Every engineer and AI Agent should remember:

1. Documentation is part of the product.
2. Keep documentation synchronized with code.
3. Avoid undocumented architectural decisions.
4. Write for future contributors.
5. Organize documents by knowledge domain.
6. Maintain a single source of truth.
7. Prefer clarity over complexity.
8. Keep documentation discoverable.
9. Review documentation regularly.
10. Good documentation enables better software.

---

End of Part 6.

---

# File Creation Standards

Creating a new file is an architectural decision.

Every new file increases project complexity and long-term maintenance costs.

Before creating a new file, engineers and AI Agents should determine whether the functionality belongs in an existing file or requires a new one.

The goal is to balance maintainability with simplicity.

---

# File Creation Philosophy

A file should exist because it has a clear responsibility.

Avoid creating files simply to satisfy personal preferences or temporary implementation needs.

Each file should remain purposeful, cohesive, and understandable.

---

# Before Creating a New File

The AI Agent should ask:

1. Does an appropriate file already exist?
2. Can the functionality be added without violating the Single Responsibility Principle?
3. Is the new file reusable?
4. Does it represent a distinct business capability?
5. Will future developers easily understand its purpose?

If the answer to these questions is unclear, reconsider creating the file.

---

# When to Create a New Service

Create a new service when:

- A new business capability is introduced.
- Business rules become independent.
- Workflow complexity increases.
- Responsibilities diverge.

Examples:

```
RewardService

MembershipService

TransactionService

WalletService
```

Avoid creating generic services such as:

```
AppService

GlobalService

MainService

HelperService
```

---

# When to Create a New Model

Create a model when:

- A new Firestore document exists.
- A new business entity is introduced.
- Serialization is required.
- Strong typing improves clarity.

Examples:

```
RewardModel

TransactionModel

MembershipModel
```

Models should remain focused on representing data.

---

# When to Create a New Screen

Create a screen when:

- A new user workflow begins.
- Navigation requires a separate page.
- The interface has a distinct responsibility.

Avoid combining unrelated user journeys into one screen.

---

# When to Create a New Widget

Create a widget when:

- A UI component is reused.
- A screen becomes difficult to read.
- A section has independent behavior.
- Testing benefits from separation.

Good examples:

```
RewardCard

MembershipBadge

WalletBalanceCard

TransactionTile
```

Small reusable widgets improve maintainability.

---

# When to Create a Utility

Utilities should contain:

- Formatting
- Parsing
- Validation
- Conversion
- Pure helper functions

Utilities should never contain business decisions.

---

# When to Create an Extension

Extensions should improve readability.

Examples:

```
DateTimeExtension

StringExtension

BuildContextExtension
```

Extensions should remain lightweight and intuitive.

---

# When to Create Constants

Constants should be extracted when values are:

- Reused
- Immutable
- Shared
- Business-independent

Examples:

```
FirestoreKeys

RouteNames

AppColors

AppDurations
```

Avoid magic strings and hardcoded values.

---

# Splitting Large Files

Large files should be evaluated regularly.

General guidance:

- Around 300–500 lines: review for readability.
- Above 500 lines: consider splitting by responsibility.
- Above 800 lines: splitting is strongly recommended unless there is a clear architectural reason.

File size alone is not the deciding factor; cohesion is more important than line count.

---

# Naming Standards

File names should:

- Be descriptive.
- Use lowercase.
- Use snake_case.
- Match the primary class name.

Examples:

```
reward_service.dart

membership_model.dart

profile_screen.dart

wallet_balance_card.dart
```

Avoid ambiguous names.

---

# One Public Class Per File

Prefer one primary public class per file.

Example:

```
reward_service.dart

↓

RewardService
```

Supporting private classes may exist when appropriate.

---

# File Lifecycle

Every file follows a lifecycle.

```
Created

↓

Reviewed

↓

Refactored

↓

Maintained

↓

Deprecated

↓

Removed
```

Unused files should not remain in the codebase indefinitely.

---

# Refactoring Rules

Refactor a file when:

- Responsibilities increase.
- Readability decreases.
- Reuse opportunities emerge.
- Dependencies become excessive.
- Testing becomes difficult.

Refactoring improves long-term maintainability.

---

# Avoid Duplicate Implementations

Before implementing new functionality, search the project.

Avoid creating:

- Duplicate services.
- Duplicate models.
- Duplicate widgets.
- Duplicate utilities.
- Duplicate constants.

Reusing existing code is preferred over duplication.

---

# AI Agent Responsibilities

Whenever creating or modifying files, the AI Agent must:

1. Search for existing implementations.
2. Reuse before creating.
3. Follow naming conventions.
4. Respect architectural layers.
5. Keep responsibilities focused.
6. Avoid oversized files.
7. Remove obsolete code when appropriate.
8. Update documentation if the structure changes.

Every file should improve the overall quality of the project.

---

# File Creation Principles

Every engineer and AI Agent should remember:

1. Create files with purpose.
2. Reuse before duplicating.
3. Keep responsibilities focused.
4. Split files when cohesion decreases.
5. Use descriptive names.
6. Avoid generic containers.
7. Keep business logic out of UI.
8. Review large files regularly.
9. Remove obsolete code.
10. A well-organized codebase is easier to evolve.

---

End of Part 7.

---

# Folder Governance & AI Agent Contract

This section defines the mandatory standards governing the creation, organization, modification, and maintenance of folders and files throughout the Coffee Membership platform.

Project organization is a long-term architectural asset and must be treated with the same level of importance as source code.

Every engineer and AI Agent must preserve the consistency of the project structure.

---

# Organization Standards

The project structure should always be:

- Predictable
- Consistent
- Scalable
- Modular
- Easy to navigate
- Easy to maintain

Folder organization should never depend on personal preference.

---

# Source of Truth

This document is the authoritative reference for project organization.

Whenever uncertainty exists regarding file placement, this document takes precedence.

If new organizational patterns emerge, they should first be documented before being adopted.

---

# Folder Ownership

Each folder owns a specific responsibility.

Examples:

| Folder | Primary Responsibility |
|----------|------------------------|
| `models/` | Business entities and serialization |
| `services/` | Business logic and workflows |
| `repositories/` | Data access (future) |
| `providers/` | State management (future) |
| `screens/` | Application pages |
| `widgets/` | Reusable UI components |
| `theme/` | Visual styling |
| `utils/` | Stateless utilities |
| `constants/` | Shared immutable values |
| `config/` | Application configuration |
| `docs/` | Project knowledge |

Responsibilities should remain stable over time.

---

# Folder Evolution

As the project grows:

- New business modules may be introduced.
- Existing modules may be expanded.
- Internal structures may become more detailed.

However:

The overall architectural philosophy should remain unchanged.

Evolution should refine the structure rather than replace it.

---

# Structural Change Policy

Major structural changes should occur only when they provide clear long-term benefits.

Examples:

- Introducing Repository Pattern.
- Adding Dependency Injection.
- Migrating to Feature Modules.
- Supporting multiple applications from one codebase.

Structural changes should not be driven by short-term convenience.

---

# Backward Compatibility

Reorganizing folders should minimize disruption.

When moving files:

- Update imports.
- Update documentation.
- Verify build integrity.
- Run automated tests.
- Remove obsolete references.

Broken project organization is considered an architectural defect.

---

# Documentation Synchronization

Whenever the project structure changes, the AI Agent must review and update:

- `ARCHITECTURE.md`
- `FOLDER_STRUCTURE.md`
- `AI_MASTER_GUIDE.md`
- `CHANGELOG.md` (when appropriate)

Project structure and documentation must remain synchronized.

---

# Scalability Expectations

The folder structure should comfortably support:

- Thousands of source files.
- Hundreds of business features.
- Multiple contributors.
- AI-assisted development.
- Future platform expansion.

A well-designed structure should remain understandable regardless of project size.

---

# Engineering Discipline

Good organization requires continuous discipline.

Avoid:

- Temporary folders.
- Experimental folders committed to source control.
- Duplicate business modules.
- Generic "misc" containers.
- Unclear ownership.

Every folder should justify its existence.

---

# AI Agent Responsibilities

Whenever performing development tasks, the AI Agent must:

1. Follow the established folder hierarchy.
2. Respect architectural layers.
3. Create new folders only when necessary.
4. Reuse existing structures whenever possible.
5. Preserve consistency across all modules.
6. Update documentation after structural changes.
7. Avoid introducing ambiguity.
8. Leave the project more organized than before.

Project organization is an active responsibility, not a one-time activity.

---

# Folder Quality Checklist

Before completing any task involving project structure, verify:

- Correct folder placement.
- Clear ownership.
- No duplicate functionality.
- Consistent naming.
- Proper dependency direction.
- Documentation updated.
- No obsolete files.
- No unused folders.

Only after these checks should the task be considered complete.

---

# Common Organizational Anti-Patterns

The following practices are prohibited:

- Creating folders without a defined purpose.
- Mixing UI, business logic, and data models.
- Storing temporary files in the repository.
- Using vague names such as `misc`, `temp`, `backup`, or `others`.
- Duplicating folder hierarchies for similar functionality.
- Ignoring architectural boundaries.

Avoiding these anti-patterns preserves long-term maintainability.

---

# Continuous Improvement

Project organization should improve continuously.

Potential future enhancements include:

- Complete Feature Module Architecture.
- Repository Pattern.
- Dependency Injection.
- Code generation.
- Plugin-based modules.
- Shared packages.
- Monorepo support.

All improvements should strengthen the architecture without reducing clarity.

---

# Final Responsibilities of the AI Agent

Before finishing any implementation, the AI Agent must confirm:

1. All new files are placed correctly.
2. No unnecessary folders were created.
3. Existing structures were reused whenever possible.
4. Responsibilities remain well separated.
5. Naming conventions were followed.
6. Dependencies remain one-directional.
7. Documentation reflects structural changes.
8. The project remains easier to understand than before the implementation.

These responsibilities are mandatory.

---

# Folder Structure Principles

The Coffee Membership platform follows these principles:

1. Organize by business capability.
2. Separate responsibilities clearly.
3. Keep modules cohesive.
4. Minimize coupling.
5. Reuse before creating.
6. Design for scalability.
7. Keep documentation synchronized.
8. Maintain architectural consistency.
9. Continuously improve organization.
10. Treat project structure as part of software quality.

Every structural decision should reinforce these principles.

---

# Final Vision

A well-organized project is easier to understand, easier to maintain, easier to test, and easier to evolve.

The folder structure of the Coffee Membership platform is designed to support:

- long-term product development,
- AI-assisted engineering,
- scalable business growth,
- collaborative development,
- consistent architecture,
- and high engineering standards.

This document serves as the authoritative reference for organizing all files and directories within the project.

---

**End of FOLDER_STRUCTURE.md**