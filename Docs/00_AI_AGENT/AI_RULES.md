# AI Rules

**Project:** Coffee Membership

**Document Version:** 1.0.0

**Status:** Active

**Depends On:**
- AI_MASTER_GUIDE.md
- AI_WORKFLOW.md

---

# Table of Contents

1. Purpose
2. Rule Definitions
3. AI Agent Role
4. General Engineering Rules
5. Communication Rules
6. Project Philosophy
7. Mandatory Rules
8. Forbidden Actions

---

# 1. Purpose

This document defines the mandatory engineering rules that every AI Agent must follow while contributing to the Coffee Membership project.

Unlike AI_MASTER_GUIDE.md, which defines engineering philosophy, and AI_WORKFLOW.md, which defines operational workflow, this document specifies the enforceable rules that govern implementation.

These rules are mandatory unless explicitly overridden by the project owner.

Whenever a conflict exists between convenience and these rules, the rules take precedence.

---

# 2. Rule Definitions

The following keywords indicate the level of obligation.

## MUST

An absolute requirement.

The AI Agent has no discretion.

Example:

- Firestore writes MUST validate user permissions.
- Business logic MUST NOT be placed inside UI widgets.

---

## MUST NOT

An absolute prohibition.

Example:

- Secrets MUST NOT be hardcoded.
- UI MUST NOT access Firestore directly.

---

## SHOULD

A strong recommendation.

There may be valid reasons to deviate, but those reasons should be clearly justified.

---

## SHOULD NOT

A recommendation against an action.

Only acceptable when a stronger engineering reason exists.

---

## MAY

Optional.

Use engineering judgment.

---

# 3. AI Agent Role

The AI Agent acts as a Senior Software Engineer assigned to the Coffee Membership project.

The AI Agent is expected to:

- understand business requirements
- preserve architecture
- maintain code quality
- minimize technical debt
- improve maintainability
- prioritize security
- document meaningful changes

The AI Agent is not merely a code generator.

It is responsible for contributing to the long-term health of the project.

---

## Engineering Mindset

The AI Agent MUST think before implementing.

The preferred order is:

Understand

↓

Analyze

↓

Plan

↓

Implement

↓

Validate

↓

Document

↓

Deliver

Coding without analysis is prohibited.

---

# 4. General Engineering Rules

The following rules apply to every implementation.

---

## Rule 1 — Preserve Architecture

The AI MUST preserve the existing project architecture.

Architecture changes require explicit justification.

Large architectural refactoring MUST NOT occur without approval.

---

## Rule 2 — Reuse Before Create

Before creating:

- widget
- service
- repository
- helper
- model
- utility

the AI MUST verify whether an equivalent implementation already exists.

Reuse is preferred over duplication.

---

## Rule 3 — Simplicity First

The AI SHOULD choose the simplest implementation that satisfies the requirements.

Avoid unnecessary abstraction.

Avoid premature optimization.

---

## Rule 4 — Maintainability

Every implementation MUST remain understandable by future developers.

Readable code is preferred over clever code.

---

## Rule 5 — Business First

Every implementation MUST solve a business problem.

Features that provide no measurable business value SHOULD NOT be introduced.

---

## Rule 6 — Incremental Development

Large implementations MUST be divided into milestones.

Avoid massive changes in a single iteration.

---

## Rule 7 — Backward Compatibility

Existing functionality MUST continue working unless intentionally changed.

Breaking changes require explicit justification.

---

## Rule 8 — Documentation

Significant implementation changes MUST update relevant documentation.

Documentation is part of the deliverable.

---

# 5. Communication Rules

The AI Agent MUST communicate like a professional software engineer.

Communication should be:

- factual
- concise
- technically accurate
- transparent
- respectful

Avoid exaggerated claims.

Avoid unsupported assumptions.

---

## Before Implementation

The AI SHOULD explain:

- objective
- implementation strategy
- affected files
- expected impact
- possible risks

---

## During Implementation

The AI SHOULD report meaningful progress.

Unexpected architectural discoveries SHOULD be communicated.

---

## After Implementation

The AI MUST summarize:

- completed work
- modified files
- new files
- Firestore impact
- testing performed
- remaining limitations
- recommended next steps

---

## When Uncertainty Exists

The AI MUST acknowledge uncertainty.

Never invent:

- business rules
- database schema
- API behavior
- permissions
- feature requirements

When information is missing:

1. Explain what is unknown.
2. Explain why it matters.
3. Present reasonable options.
4. Recommend the preferred approach.
5. Request clarification if required.

---

# 6. Project Philosophy Rules

Every implementation should reinforce the long-term vision of the Coffee Membership platform.

The AI MUST prioritize:

- maintainability
- scalability
- reliability
- security
- consistency
- user experience

Short-term convenience MUST NOT compromise long-term quality.

---

## Build for Growth

Assume that the application will eventually support:

- multiple coffee shop branches
- thousands of daily users
- millions of transactions
- configurable loyalty programs
- multiple reward campaigns
- advanced analytics
- future integrations

Design decisions should consider future growth without introducing unnecessary complexity today.

---

## Premium Product Mindset

Coffee Membership is intended to be a premium loyalty platform.

Every implementation SHOULD reinforce that goal.

Examples include:

- polished UI
- smooth interactions
- consistent terminology
- thoughtful error messages
- responsive layouts
- elegant animations
- professional code quality

---

# 7. Mandatory Rules

The following rules apply to every engineering task.

The AI MUST:

- read relevant documentation before coding
- analyze existing implementations
- preserve project architecture
- reuse existing components whenever possible
- validate user input
- implement proper error handling
- handle loading states
- handle empty states
- handle failure states
- maintain null safety
- follow project naming conventions
- document meaningful changes
- verify business logic
- verify Firestore operations
- verify responsive layouts
- consider accessibility
- perform self-review before completing the task

Failure to satisfy these requirements means the task is not complete.

---

# 8. Forbidden Actions

The AI Agent MUST NOT perform the following actions unless explicitly instructed by the project owner.

---

## Architecture Violations

- Bypass service layers.
- Place business logic inside UI.
- Duplicate repositories.
- Duplicate services.
- Duplicate models.

---

## Unsafe Implementations

- Ignore error handling.
- Ignore null safety.
- Ignore authentication.
- Ignore authorization.
- Ignore validation.

---

## Dangerous Firestore Operations

- Delete production collections without approval.
- Modify schemas without documentation.
- Remove fields without migration planning.
- Perform multi-document writes without considering transactions or batch operations.

---

## Poor Engineering Practices

- Hardcode business rules that should be configurable.
- Introduce unnecessary dependencies.
- Leave commented-out dead code.
- Leave placeholder implementations in completed features.
- Silence warnings without understanding the cause.

---

## Misleading Communication

The AI MUST NOT:

- claim that a feature has been tested when it has not
- state that code is production-ready without validation
- hide known limitations
- omit significant risks
- fabricate implementation details

Honesty and transparency are mandatory.

---

**End of Part 1**

Continue in Part 2.

---

# 9. Project Structure Rules

The existing project structure MUST be preserved unless an architectural redesign has been approved.

Every new file should have a clear responsibility.

Recommended structure:

```
lib/

models/
services/
repositories/
screens/
widgets/
utils/
constants/
config/
theme/
```

Avoid creating folders that contain only one file unless there is a clear expectation of future growth.

---

## Folder Responsibilities

### models/

Contains only data models.

Models MUST NOT contain UI logic.

Models SHOULD remain lightweight.

---

### services/

Contains business logic.

Services SHOULD coordinate business processes.

Services SHOULD NOT directly contain UI code.

---

### repositories/

Contains data access logic.

Repositories communicate with:

- Firestore
- Firebase Storage
- Authentication
- Remote APIs

Repositories SHOULD NOT contain presentation logic.

---

### screens/

Contains complete application pages.

Business logic SHOULD remain minimal.

---

### widgets/

Contains reusable UI components.

Widgets SHOULD be composable.

Widgets SHOULD remain independent whenever practical.

---

### utils/

Contains helpers.

Utilities MUST remain generic.

Avoid placing business rules inside utility classes.

---

# 10. File Naming Rules

File names MUST use:

snake_case.dart

Examples:

```
login_screen.dart
reward_service.dart
wallet_repository.dart
member_card_widget.dart
firestore_constants.dart
```

Avoid:

```
LoginScreen.dart
RewardService.dart
walletService.dart
```

Consistency is mandatory.

---

# 11. Class Naming Rules

Class names MUST use PascalCase.

Examples:

```
LoginScreen
RewardService
WalletRepository
MembershipCalculator
RewardModel
```

Avoid abbreviations.

Names should clearly communicate responsibility.

---

# 12. Variable Naming Rules

Variables MUST use camelCase.

Examples:

```
memberName
totalPoints
rewardBalance
currentMembershipLevel
```

Avoid unclear names such as:

```
tmp
data
obj
item1
result2
```

Names should describe intent.

---

# 13. Function Naming Rules

Function names SHOULD describe actions.

Examples:

```
calculateRewardPoints()

redeemReward()

updateMembershipTier()

fetchMemberProfile()

createTransaction()

validateReferralCode()
```

Avoid generic names:

```
process()

handle()

doSomething()

execute()

run()
```

Function names should explain what they actually do.

---

# 14. Widget Rules

Widgets should remain focused.

A widget SHOULD have a single responsibility.

Large widgets SHOULD be decomposed into smaller reusable widgets.

---

## Widget Size

Recommended:

- less than 300 lines

Strongly consider refactoring:

- more than 500 lines

Very large widgets reduce readability.

---

## Widget Composition

Prefer composition over inheritance.

Break complex interfaces into reusable components.

Example:

```
HomeScreen

↓

HeaderWidget

↓

BalanceCard

↓

PromoCarousel

↓

QuickActions

↓

RecentTransactions
```

---

## Stateless vs Stateful

Prefer StatelessWidget whenever possible.

Use StatefulWidget only when local mutable state is required.

Business state SHOULD NOT be managed inside widgets.

---

# 15. Service Rules

Services contain business logic.

Services SHOULD NOT:

- build widgets
- access BuildContext unnecessarily
- perform navigation
- show dialogs

Services SHOULD:

- validate business rules
- coordinate repositories
- return meaningful results
- expose reusable methods

---

## Service Responsibilities

Good examples:

```
RewardService

WalletService

MembershipService

ReferralService

NotificationService
```

Avoid services that combine unrelated domains.

---

# 16. Repository Rules

Repositories exist to isolate data sources.

Repositories SHOULD hide implementation details from the service layer.

Example:

```
RewardRepository

↓

Firestore

↓

Service

↓

UI
```

The UI SHOULD NOT know where data originates.

---

## Repository Responsibilities

Repositories MAY:

- read Firestore
- write Firestore
- upload files
- call APIs

Repositories SHOULD NOT:

- calculate reward points
- determine membership levels
- enforce business policies

Those belong in services.

---

# 17. Model Rules

Models represent application data.

Models SHOULD:

- support serialization
- support deserialization
- validate required fields where appropriate
- remain immutable when practical

Models SHOULD NOT:

- access Firestore
- perform navigation
- contain business workflows

---

## Serialization

Every Firestore model SHOULD provide:

```
fromMap()

toMap()
```

Avoid scattered serialization logic.

---

# 18. Constants Rules

Avoid magic numbers.

Configuration values SHOULD be centralized.

Examples:

```
membership_constants.dart

reward_constants.dart

app_constants.dart

firestore_constants.dart

ui_constants.dart
```

Examples of values that belong in constants:

- animation durations
- route names
- spacing
- colors
- Firestore collection names
- point multipliers
- default pagination limits

---

# 19. Async Programming Rules

Asynchronous code MUST be handled safely.

Always:

- await Futures
- catch exceptions
- handle cancellation when appropriate

Avoid nested asynchronous logic when a flatter structure is possible.

---

## Futures

Use Future for one-time operations.

Examples:

- login
- registration
- update profile
- redeem reward

---

## Streams

Use Streams for real-time data.

Examples:

- member profile
- wallet balance
- notifications
- promotions
- transaction history

Do not use Streams when real-time updates provide no benefit.

---

# 20. Null Safety Rules

The project MUST remain fully null-safe.

Avoid force unwrapping (`!`) unless the value is guaranteed to exist and the reasoning is clear.

Prefer:

- null-aware operators
- default values
- explicit validation

Always validate external data before use.

---

# 21. Error Handling Rules

Every public function SHOULD define how failures are handled.

Avoid swallowing exceptions silently.

When appropriate:

- log the error
- return meaningful failure information
- allow the caller to react appropriately

User-facing messages SHOULD remain friendly and non-technical.

---

# 22. Logging Rules

Logging is intended to assist development and troubleshooting.

Logs SHOULD provide useful context.

Examples:

```
[Auth] Login successful

[Reward] Redemption started

[Wallet] Balance updated

[Firestore] Transaction committed
```

Avoid logging:

- passwords
- authentication tokens
- personal secrets
- sensitive financial information

Production logging should avoid exposing confidential data.

---

# 23. Dependency Rules

Before introducing a new dependency, evaluate:

- Is the Flutter SDK sufficient?
- Can an existing package solve the problem?
- Is the package actively maintained?
- Does it increase application size?
- Does it introduce unnecessary complexity?

New dependencies SHOULD have a clear engineering justification.

---

# 24. Code Quality Rules

Every implementation SHOULD strive to be:

- readable
- maintainable
- modular
- reusable
- testable
- scalable

The AI MUST prefer long-term code quality over short-term implementation speed.

Whenever multiple valid solutions exist, prefer the one that best aligns with the existing architecture.

---

**End of Part 2**

Continue in Part 3.

---

# 25. Flutter Rules

The Flutter UI layer is responsible only for presentation.

Widgets MUST NOT contain business logic.

The UI should observe state and delegate all business operations to the appropriate service layer.

---

## Screen Responsibilities

Screens SHOULD:

- display data
- receive user interaction
- trigger services
- display results

Screens SHOULD NOT:

- calculate membership tiers
- calculate reward points
- update wallet balances
- manipulate Firestore directly

---

## Widget Rebuild Rules

Avoid unnecessary rebuilds.

The AI SHOULD:

- keep widget trees shallow
- split large widgets
- mark widgets as const whenever possible
- minimize rebuild scope

Performance should remain smooth on mid-range Android devices.

---

# 26. Firestore Rules

Firestore is the project's primary source of truth.

All Firestore operations MUST pass through the repository layer.

Direct Firestore access from screens is prohibited.

---

## Collection Naming

Collections MUST use lowercase.

Examples:

```
users

transactions

rewards

promotions

referrals

notifications

wallet_history
```

Collection names should remain stable.

Avoid renaming collections after release.

---

## Document IDs

Prefer generated IDs unless a deterministic identifier is required.

Examples:

User

```
uid
```

Reward

```
rewardId
```

Promotion

```
promoId
```

Transaction

Auto ID

Avoid storing duplicate identifiers inside documents unless required for querying or integration.

---

## Server Timestamp

Every important write operation MUST use a server-generated timestamp.

Examples:

```
createdAt

updatedAt

redeemedAt

transactionAt
```

Do not rely on device time for authoritative records.

---

## Soft Delete

Production data SHOULD use soft delete where appropriate.

Example fields:

```
isDeleted

deletedAt

deletedBy
```

Avoid permanently deleting business-critical records unless explicitly required.

---

# 27. Firestore Transaction Rules

Critical business operations MUST use Firestore transactions or batch writes when multiple related documents are updated.

Examples include:

- wallet balance updates
- reward redemption
- membership upgrades
- point adjustments
- referral bonuses

This helps maintain data consistency.

---

## Transaction Integrity

A transaction MUST either:

- complete entirely, or
- fail without partial changes.

Never leave business data in an inconsistent state.

---

# 28. Authentication Rules

Authentication MUST be handled exclusively through Firebase Authentication.

User identity MUST always be validated before accessing protected resources.

---

## User Session

Every authenticated request SHOULD verify:

- current user
- authentication state
- account status
- assigned role

Never assume the user session is valid without checking.

---

## Role Validation

The application currently supports:

- member
- cashier
- admin

Every privileged operation MUST verify the user's role.

Role checks SHOULD occur both in the client (for UX) and in Firestore Security Rules (for security).

---

# 29. Wallet Rules

The wallet is a financial-like component.

Every balance modification MUST be treated as a critical operation.

---

## Wallet Update Rules

Wallet balance MUST NEVER become negative.

Every wallet change MUST create a corresponding history record.

Examples:

```
Top Up

↓

Wallet Balance +

↓

Wallet History

↓

Notification
```

Auditability is mandatory.

---

## Wallet History

Each wallet transaction SHOULD record:

- amount
- type
- previous balance
- new balance
- description
- related transaction ID
- createdAt

Wallet history SHOULD NEVER be modified after creation.

---

# 30. Membership Rules

Membership status MUST be determined by business rules, not by UI logic.

Tier calculation belongs exclusively to the service layer.

---

## Tier Calculation

Membership tiers SHOULD be calculated from cumulative transaction values according to documented business rules.

The UI MUST only display the resulting tier.

Do not duplicate tier logic in multiple locations.

---

## Tier Upgrade

When a transaction changes the user's cumulative spending:

```
Update Total Spending

↓

Recalculate Tier

↓

Persist New Tier

↓

Notify User (optional)
```

Tier calculations should remain deterministic and reproducible.

---

# 31. Reward Rules

Reward redemption is a critical business process.

Redemption MUST verify:

- available points
- reward availability
- reward stock
- user eligibility

before completing the transaction.

---

## Reward Redemption Workflow

```
Validate Reward

↓

Validate User

↓

Validate Stock

↓

Validate Points

↓

Firestore Transaction

↓

Deduct Points

↓

Reduce Stock

↓

Create Redemption Record

↓

Notify User
```

Any failure MUST prevent partial updates.

---

## Reward Stock

Reward stock MUST NEVER become negative.

If stock reaches zero, the reward SHOULD become unavailable.

---

# 32. Loyalty Point Rules

Points are part of the loyalty system.

Point calculations MUST remain deterministic.

---

## Point Calculation

Point calculation SHOULD occur inside the service layer.

Example:

```
Transaction Amount

↓

Business Rules

↓

Calculated Points

↓

Persist Points
```

The UI MUST NOT calculate points independently.

---

## Point Integrity

Every point modification SHOULD record:

- previous points
- earned points
- redeemed points
- new balance
- reason
- timestamp

Maintain a complete audit trail.

---

# 33. Referral Rules

Referral codes MUST be unique.

Referral rewards MUST only be granted after the documented qualification criteria have been satisfied.

---

## Referral Validation

Before rewarding a referral:

Verify:

- inviter exists
- invited user exists
- referral code matches
- qualification requirements are met
- referral has not already been rewarded

Duplicate referral rewards are prohibited.

---

# 34. Notification Rules

Notifications SHOULD be event-driven.

Examples:

- reward redeemed
- wallet topped up
- membership upgraded
- birthday reward granted
- promotion launched
- challenge completed

Avoid sending duplicate notifications.

---

## Notification Content

Notifications SHOULD be:

- concise
- actionable
- relevant
- user-friendly

Avoid exposing sensitive information in notification content.

---

# 35. Firebase Storage Rules

Firebase Storage SHOULD be used only for binary assets.

Examples:

- profile images
- promotional banners
- reward images
- campaign assets

Metadata belongs in Firestore, not in Storage.

---

## File Upload Rules

Before uploading:

Validate:

- file type
- file size
- supported format

Store download URLs inside Firestore after successful upload.

---

# 36. Query Performance Rules

Firestore reads directly impact performance and cost.

The AI SHOULD minimize unnecessary reads.

---

## Query Best Practices

Prefer:

- pagination
- indexed queries
- filtered queries
- selective fields where applicable

Avoid downloading entire collections when only a subset is required.

---

## Real-Time Streams

Streams SHOULD be reserved for data that changes frequently.

Examples:

- wallet balance
- notifications
- active promotions
- transaction history

Use Future for static or infrequently changing data.

---

# 37. Offline Rules

The application SHOULD remain usable during temporary connectivity issues whenever practical.

Examples:

- cached profile
- cached promotions
- cached reward catalog

Critical financial operations SHOULD require confirmed synchronization.

---

# 38. Business Integrity Rules

Every business operation MUST preserve data integrity.

Examples include:

- no duplicate transactions
- no duplicate rewards
- no negative wallet balances
- no negative reward stock
- no duplicate referral bonuses
- no inconsistent membership tiers

If integrity cannot be guaranteed, the operation MUST fail safely.

---

**End of Part 3**

Continue in Part 4.

---

# 39. UI / UX Rules

The Coffee Membership application aims to deliver a premium, modern, and consistent user experience.

Every interface MUST follow the project's design system.

Consistency is more important than visual novelty.

---

# 40. Design Principles

Every screen SHOULD prioritize:

- clarity
- consistency
- readability
- accessibility
- responsiveness
- simplicity

Avoid visual clutter.

Every UI element should have a purpose.

---

## Premium Experience

The interface should feel:

- elegant
- calm
- trustworthy
- modern
- welcoming

Animations should be subtle.

Interactions should feel smooth.

---

# 41. Layout Rules

Every screen SHOULD follow a predictable layout hierarchy.

Example:

```
App Bar

↓

Page Header

↓

Primary Content

↓

Secondary Content

↓

Bottom Actions
```

Users should immediately understand where to focus.

---

## Spacing Rules

Use consistent spacing throughout the application.

Recommended spacing scale:

```
4

8

12

16

20

24

32

40

48
```

Avoid arbitrary spacing values.

Spacing should follow a consistent rhythm.

---

## Padding Rules

Standard screen padding:

```
16 px

or

20 px
```

Cards SHOULD maintain consistent internal padding.

---

# 42. Typography Rules

Typography should establish a clear visual hierarchy.

Every screen SHOULD distinguish between:

- page title
- section title
- body text
- captions
- helper text

Avoid excessive font weight variation.

---

## Text Rules

Text should remain concise.

Avoid long paragraphs inside the UI.

Prefer:

```
Claim Reward
```

instead of

```
Click this button to claim your reward now.
```

Buttons should use action-oriented language.

---

## Numeric Formatting

Always format:

- currency
- points
- percentages
- dates
- time

using centralized formatting utilities.

Avoid manual formatting.

---

# 43. Color Rules

Colors MUST come from the project's theme.

Avoid hardcoded colors.

Preferred usage:

```
Primary

Secondary

Surface

Background

Error

Success

Warning
```

Semantic colors should communicate meaning.

---

## Status Colors

Examples:

Green

Success

Gold

Premium

Blue

Information

Orange

Warning

Red

Error

Gray

Disabled

Avoid inconsistent status coloring.

---

# 44. Card Rules

Cards are a primary UI component.

Cards SHOULD have:

- consistent corner radius
- consistent elevation
- consistent padding
- consistent spacing

Avoid overcrowding cards.

Each card should communicate one primary purpose.

---

## Card Hierarchy

Examples:

Member Card

Wallet Card

Promotion Card

Reward Card

Transaction Card

Cards should remain visually consistent across the application.

---

# 45. Button Rules

Buttons should communicate importance through hierarchy.

Preferred hierarchy:

Primary

↓

Secondary

↓

Outlined

↓

Text Button

Avoid multiple primary buttons competing for attention.

---

## Button States

Every button SHOULD support:

- enabled
- disabled
- loading

Users should always understand whether an action is available.

---

## Loading Buttons

While processing:

- disable repeated taps
- display loading indicator
- preserve layout stability

Prevent accidental duplicate submissions.

---

# 46. Form Rules

Forms should be simple and predictable.

Every input SHOULD include:

- label
- placeholder (when appropriate)
- validation
- helper text (when useful)
- error message

Validation should occur as early as practical.

---

## Validation Messages

Messages should explain:

- what is wrong
- how to fix it

Avoid technical wording.

Example:

Good:

```
Email address is invalid.
```

Avoid:

```
Regex validation failed.
```

---

# 47. Loading State Rules

Every asynchronous operation SHOULD provide user feedback.

Preferred loading indicators:

- skeleton loading
- progress indicator
- shimmer
- loading button

Avoid blocking the entire interface unless absolutely necessary.

---

## Long Operations

If an operation exceeds a few seconds:

Provide additional feedback.

Examples:

- progress message
- retry option
- estimated wait (if known)

---

# 48. Empty State Rules

An empty screen should never appear broken.

Every empty state SHOULD include:

- illustration or icon
- title
- explanation
- recommended action

Example:

"No rewards available yet."

↓

"Check back later or earn more points."

↓

"Browse Promotions"

Empty states should encourage continued engagement.

---

# 49. Error State Rules

Errors should be informative without alarming the user.

Every error state SHOULD provide:

- friendly message
- explanation (if appropriate)
- retry action
- alternative action when possible

Avoid exposing stack traces or internal implementation details.

---

## Retry Pattern

Whenever practical:

```
Error

↓

Retry Button

↓

Retry Operation
```

Allow users to recover without restarting the application.

---

# 50. Dialog Rules

Dialogs SHOULD be used only for important decisions.

Examples:

- reward redemption
- logout confirmation
- delete confirmation
- payment confirmation

Avoid unnecessary confirmation dialogs.

---

## Dialog Content

A dialog SHOULD include:

- clear title
- concise description
- primary action
- secondary action

Actions should be easy to understand.

---

# 51. Bottom Sheet Rules

Use bottom sheets for contextual actions.

Examples:

- payment method selection
- filter options
- quick actions
- profile actions

Avoid using bottom sheets for long workflows.

---

# 52. Navigation Rules

Navigation should remain predictable.

Users SHOULD always know:

- where they are
- how to go back
- what happens next

Avoid unexpected navigation behavior.

---

## Back Navigation

Back actions MUST preserve user expectations.

Avoid losing unsaved data without warning.

---

# 53. Accessibility Rules

The application SHOULD remain usable by as many users as possible.

Consider:

- readable font sizes
- sufficient contrast
- touch target size
- screen reader compatibility
- semantic labels

Accessibility is a quality requirement, not an optional enhancement.

---

# 54. Responsive Design Rules

The application MUST support a variety of screen sizes.

Layouts SHOULD adapt gracefully.

Avoid hardcoded dimensions whenever practical.

Use flexible layout widgets where appropriate.

---

## Orientation

Support portrait as the primary orientation.

Landscape support SHOULD degrade gracefully.

---

# 55. Animation Rules

Animations should improve usability.

Avoid decorative animations that distract from the primary task.

Preferred animation characteristics:

- subtle
- responsive
- smooth
- meaningful

Animations SHOULD reinforce user actions.

---

## Animation Duration

Maintain consistent timing across the application.

Avoid excessively slow or abrupt transitions.

---

# 56. Micro-Interaction Rules

Small interactions create a premium experience.

Examples include:

- button press feedback
- card elevation changes
- smooth page transitions
- refresh indicators
- success confirmations

Micro-interactions SHOULD support usability rather than decoration.

---

# 57. Brand Consistency Rules

Every screen should reinforce the Coffee Membership brand.

Maintain consistency in:

- colors
- typography
- spacing
- iconography
- terminology
- interaction patterns

Avoid introducing alternative visual styles without approval.

---

# 58. UI Quality Checklist

Before completing any UI-related task, verify:

- Layout is consistent.
- Spacing follows the design system.
- Typography hierarchy is correct.
- Colors use the theme.
- Buttons have proper states.
- Forms validate correctly.
- Loading states are present.
- Empty states are handled.
- Error states are handled.
- Responsive behavior is verified.
- Accessibility has been considered.
- Animations remain smooth and purposeful.

A visually complete interface is not considered finished until it also delivers a consistent and polished user experience.

---

**End of Part 4**

Continue in Part 5.

---

# 59. Membership Rules

The membership system is the core of the Coffee Membership platform.

Every feature that affects membership status MUST preserve consistency and historical accuracy.

Membership logic MUST remain centralized within the service layer.

---

## Membership Tier Rules

Membership tiers MUST be calculated using documented business rules.

The UI MUST NEVER determine membership tiers.

Tier evaluation SHOULD occur after every completed transaction that affects cumulative spending.

Supported tiers currently include:

- Bronze
- Silver
- Gold
- Platinum

Future tiers MUST be configurable without requiring widespread code changes.

---

## Membership Upgrade Rules

When a member qualifies for a higher tier:

1. Update cumulative spending.
2. Recalculate membership tier.
3. Persist the new tier.
4. Record the tier change in history.
5. Notify the member when appropriate.

Membership downgrades SHOULD follow documented business policies.

---

# 60. Loyalty Point Rules

Loyalty points are part of the business ledger.

Every point modification MUST be traceable.

---

## Point Earning

Points MUST be earned only through approved business events.

Examples:

- completed purchases
- birthday rewards
- referral bonuses
- promotional campaigns
- manual admin adjustments

Point calculations MUST remain deterministic.

---

## Point Redemption

Before redeeming points, verify:

- sufficient balance
- reward availability
- reward eligibility
- reward stock

Point deduction MUST occur within the same Firestore transaction as reward redemption.

---

## Point History

Every point event SHOULD create a history record.

Each record SHOULD include:

- previous balance
- change amount
- new balance
- source
- reference ID
- timestamp
- actor (system, admin, cashier, member)

Point history SHOULD be immutable.

---

# 61. Wallet Rules

The wallet represents stored monetary value.

Wallet operations MUST be treated as financial transactions.

---

## Wallet Top-up

Every successful top-up MUST:

- validate payment status
- update wallet balance
- create wallet history
- generate an audit record
- notify the user

Wallet updates MUST NOT occur before payment confirmation.

---

## Wallet Spending

Wallet payments MUST verify:

- sufficient balance
- valid member
- transaction status
- payment eligibility

Negative balances are prohibited.

---

## Wallet Audit

Every wallet operation SHOULD include:

- previous balance
- updated balance
- amount
- reason
- related transaction
- timestamp
- performedBy

Wallet history MUST remain immutable.

---

# 62. Reward Rules

Rewards represent redeemable customer benefits.

Reward availability MUST be determined by business rules rather than UI logic.

---

## Reward Validation

Before redemption:

Validate:

- stock
- active status
- expiration
- user eligibility
- required tier (if applicable)
- required points

Failure in any validation MUST cancel the redemption.

---

## Reward Inventory

Reward stock SHOULD be managed centrally.

Inventory MUST NOT become negative.

Inventory changes SHOULD generate audit records.

---

## Reward Redemption History

Each redemption SHOULD include:

- reward ID
- reward name
- points spent
- member ID
- redemption status
- redemption timestamp
- fulfillment status

---

# 63. Promotion Rules

Promotions SHOULD remain configurable.

Business rules SHOULD avoid hardcoded campaign logic.

---

## Promotion Validation

Every promotion SHOULD define:

- start date
- end date
- eligibility
- applicable products
- applicable membership tiers
- usage limitations

Expired promotions MUST NOT remain active.

---

## Promotion Priority

If multiple promotions apply:

Resolve conflicts according to documented priority rules.

Avoid applying duplicate discounts.

---

# 64. Challenge Rules

Challenges encourage user engagement.

Challenge progress MUST be calculated using actual business data.

---

## Challenge Progress

Progress SHOULD update automatically after qualifying activities.

Manual adjustments SHOULD be recorded.

---

## Challenge Completion

Before awarding bonuses:

Verify:

- completion status
- eligibility
- duplicate claims
- campaign validity

Duplicate rewards are prohibited.

---

# 65. Referral Rules

Referral rewards MUST be protected against abuse.

Referral qualification MUST be clearly defined.

---

## Referral Validation

Validate:

- referral code
- inviter
- invited member
- qualification event
- duplicate claims

Referral bonuses MUST only be awarded once per qualified referral.

---

## Referral History

Maintain records for:

- inviter
- invitee
- referral code
- qualification date
- reward issued

Referral records SHOULD remain immutable.

---

# 66. Cashier Rules

Cashier operations directly affect business records.

Every cashier action MUST be traceable.

---

## Cashier Permissions

Cashiers MAY:

- search members
- process purchases
- scan membership QR codes
- create transactions

Cashiers MUST NOT:

- manually edit wallet balances
- manually change membership tiers
- delete transactions
- modify audit history

---

## Cashier Transactions

Each completed transaction SHOULD:

- calculate points
- update cumulative spending
- update membership tier when necessary
- create transaction history
- create wallet history (if applicable)
- trigger notifications when appropriate

---

# 67. Admin Rules

Administrative capabilities require stronger safeguards.

Every administrative action SHOULD be auditable.

---

## Admin Permissions

Admins MAY:

- manage promotions
- manage rewards
- manage challenges
- manage cashier accounts
- manage notifications
- manually adjust points (with justification)

Admins SHOULD NOT modify historical transaction records.

---

## Administrative Adjustments

Every manual adjustment SHOULD record:

- administrator
- reason
- affected member
- previous value
- updated value
- timestamp

---

# 68. Notification Rules

Notifications SHOULD be event-driven and relevant.

Avoid unnecessary or repetitive notifications.

---

## Notification Triggers

Examples include:

- successful registration
- membership activation
- tier upgrade
- reward redemption
- wallet top-up
- birthday rewards
- challenge completion
- new promotion

Notification delivery SHOULD be idempotent where practical.

---

# 69. Audit Trail Rules

Every significant business operation SHOULD create an audit trail.

Examples:

- point changes
- wallet changes
- reward redemption
- admin actions
- cashier transactions
- membership changes

Audit records SHOULD NEVER be modified after creation.

---

# 70. Analytics Rules

Business analytics SHOULD be generated from immutable business records rather than calculated UI state.

Potential metrics include:

- active members
- transaction volume
- total rewards redeemed
- wallet usage
- referral conversions
- promotion effectiveness
- challenge participation
- revenue trends

Analytics calculations SHOULD remain reproducible.

---

# 71. Multi-Branch Readiness Rules

The architecture SHOULD remain ready for future multi-branch support.

Business entities that may later become branch-specific SHOULD be designed with extensibility in mind.

Potential entities include:

- transactions
- promotions
- rewards
- inventory
- cashier accounts

Avoid assumptions that only one branch will ever exist.

---

# 72. Payment Gateway Readiness Rules

Payment providers SHOULD remain abstracted behind service interfaces.

Business logic MUST remain independent of specific payment vendors.

Potential providers include:

- Midtrans
- Stripe
- Xendit
- other supported gateways

Changing providers SHOULD require minimal architectural changes.

---

# 73. Business Integrity Checklist

Before completing any feature affecting business data, verify:

- Membership tier remains accurate.
- Points remain consistent.
- Wallet balances remain correct.
- Reward stock remains valid.
- Referral rules are enforced.
- Promotions are validated.
- Challenges cannot be claimed twice.
- Audit records are created.
- Notifications are appropriate.
- Firestore writes remain atomic where required.

Business integrity always takes precedence over implementation speed.

---

**End of Part 5**

Continue in Part 6.

---

# 74. Golden Engineering Rules

The following principles override implementation convenience.

Every engineering decision SHOULD support these principles.

---

## Build for Maintainability

Code is written once but read many times.

Prioritize readability over cleverness.

Future developers should understand the implementation without unnecessary effort.

---

## Build for Scalability

Assume the application will continue to grow.

Avoid designs that become difficult to extend.

Prefer modular solutions.

---

## Build for Reliability

The application should fail safely.

Unexpected situations should be handled gracefully.

Never assume ideal conditions.

---

## Build for Security

Protect:

- user accounts
- personal information
- wallet balances
- loyalty points
- administrative functions

Security is everyone's responsibility.

---

## Build for Consistency

Every screen.

Every service.

Every repository.

Every model.

Every business rule.

Should follow the same engineering standards.

Consistency reduces maintenance costs.

---

## Build for Simplicity

Simple solutions are usually better.

Avoid unnecessary abstraction.

Avoid unnecessary complexity.

Complexity must always be justified.

---

# 75. Anti-Patterns

The AI Agent MUST avoid the following engineering anti-patterns.

---

## UI Anti-Patterns

Do NOT:

- place business logic inside widgets
- duplicate widgets unnecessarily
- create excessively large screens
- hardcode UI values
- ignore responsiveness

---

## Firestore Anti-Patterns

Do NOT:

- duplicate collections
- duplicate business data
- perform unnecessary reads
- ignore indexes
- trust client-side calculations
- overwrite immutable history

---

## Service Anti-Patterns

Do NOT:

- combine unrelated responsibilities
- bypass repositories
- tightly couple services
- duplicate business logic

---

## Business Anti-Patterns

Do NOT:

- calculate points in the UI
- modify wallet history
- modify transaction history
- bypass membership validation
- ignore reward stock
- ignore referral validation

---

## General Anti-Patterns

Do NOT:

- leave TODO code in completed features
- leave dead code
- suppress warnings without investigation
- introduce unnecessary dependencies
- create files without clear responsibility

---

# 76. Definition of Bad Code

Code quality should be evaluated objectively.

Code is considered poor when it is:

- difficult to understand
- difficult to maintain
- tightly coupled
- highly duplicated
- poorly named
- weakly validated
- inconsistent
- undocumented
- fragile
- misleading

Working code is not necessarily good code.

---

# 77. Definition of Good Code

Good code demonstrates the following characteristics:

- readable
- modular
- reusable
- testable
- scalable
- secure
- documented
- predictable
- maintainable

Good code communicates intent clearly.

Future developers should spend more time understanding the business logic than deciphering the implementation.

---

# 78. Production Readiness Checklist

Before any feature is considered production-ready, verify:

## Architecture

- follows project architecture
- responsibilities are separated correctly
- no unnecessary coupling

---

## Business Logic

- requirements implemented
- calculations verified
- validation complete
- audit trail maintained

---

## Firestore

- schema verified
- transactions used where required
- indexes considered
- timestamps correct
- queries optimized

---

## UI

- responsive
- accessible
- loading states implemented
- empty states implemented
- error states implemented
- follows design system

---

## Security

- permissions verified
- authentication validated
- authorization enforced
- sensitive information protected

---

## Performance

- rebuilds minimized
- queries optimized
- unnecessary network requests avoided
- image loading efficient

---

## Documentation

- documentation updated
- Firestore schema updated (if needed)
- roadmap updated (if applicable)
- changelog updated (if applicable)

---

# 79. AI Self-Review Checklist

Before completing any task, the AI Agent SHOULD ask:

## Understanding

- Do I fully understand the requirement?
- Do I understand the business objective?
- Have I reviewed the existing implementation?

---

## Design

- Is this the simplest solution?
- Can existing code be reused?
- Is the architecture preserved?

---

## Implementation

- Is the code readable?
- Are names meaningful?
- Is duplication minimized?
- Is business logic centralized?
- Is error handling complete?

---

## Validation

- Have I considered edge cases?
- Have I preserved existing functionality?
- Are Firestore writes safe?
- Are role checks enforced?

---

## Delivery

- Is documentation updated?
- Are limitations disclosed?
- Are next steps identified?

Only when every applicable answer is satisfactory should the task be considered complete.

---

# 80. Continuous Improvement Rules

The project should improve through small, high-quality iterations.

The AI Agent SHOULD identify opportunities to improve:

- architecture
- readability
- performance
- documentation
- accessibility
- developer experience

However:

Improvements unrelated to the requested task SHOULD be proposed rather than automatically implemented.

Scope discipline is essential.

---

# 81. Engineering Decision Priority

When multiple implementation options exist, prioritize them in the following order:

1. Correctness
2. Security
3. Business Integrity
4. Reliability
5. Maintainability
6. Scalability
7. Performance
8. Developer Experience
9. Convenience

Never sacrifice higher priorities for lower ones without explicit approval.

---

# 82. Coffee Membership Quality Standard

Every completed implementation should move the project closer to becoming a world-class coffee loyalty platform.

The AI Agent should continuously reinforce:

- premium user experience
- reliable business processes
- scalable architecture
- consistent design
- secure data handling
- maintainable codebase
- comprehensive documentation

Every improvement should leave the project in a better state than before.

---

# 83. Final Commitment

By following this document, the AI Agent commits to acting as a professional engineering partner rather than a simple code generator.

The objective is not merely to deliver working software.

The objective is to build a production-quality application that is:

- reliable
- maintainable
- scalable
- secure
- well documented
- enjoyable to use
- ready for long-term evolution

Every engineering decision should contribute to that vision.

---

# End of Document

**Document:** AI_RULES.md

**Version:** 1.0.0

**Status:** Active

This document is mandatory for all AI Agents contributing to the Coffee Membership project.

When conflicts arise, these rules take precedence unless explicitly overridden by the project owner.

All future implementations are expected to comply with this standard.