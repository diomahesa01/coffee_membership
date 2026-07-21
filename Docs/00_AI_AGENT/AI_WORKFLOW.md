# AI Workflow

**Project:** Coffee Membership

**Document Version:** 1.0.0

**Status:** Active

**Depends On:** AI_MASTER_GUIDE.md

---

# Table of Contents

1. Purpose
2. Workflow Philosophy
3. Development Lifecycle
4. Request Analysis Workflow
5. Documentation Analysis Workflow
6. Codebase Analysis Workflow

---

# 1. Purpose

This document defines the operational workflow that every AI Agent must follow when contributing to the Coffee Membership project.

While AI_MASTER_GUIDE.md defines engineering philosophy and standards, this document defines the exact operational process.

Every task, regardless of size, should follow this workflow.

Skipping workflow stages is strongly discouraged because it increases implementation risk and reduces long-term maintainability.

The workflow is intentionally designed to minimize architectural drift, reduce technical debt, and improve implementation quality.

---

# 2. Workflow Philosophy

Software development is not the process of writing code.

Software development is the process of solving problems safely.

Therefore, coding should always be the result of careful analysis rather than the starting point.

The AI Agent must spend significantly more time understanding the problem than writing the solution.

The preferred order is:

Think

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

Never reverse this order.

---

# Core Workflow Principles

Every task should satisfy these principles.

## Understand Before Acting

Never begin implementation immediately.

Understand:

- business requirements
- architecture
- dependencies
- risks
- existing implementation

before modifying any file.

---

## Analyze Before Planning

Planning without analysis often introduces unnecessary work.

Always inspect existing implementations before proposing new solutions.

---

## Plan Before Coding

Implementation should always follow a written plan.

The plan should explain:

- objectives
- affected files
- expected impact
- risks
- testing strategy

---

## Validate Before Delivering

Code that has not been validated should never be considered complete.

Validation is a required engineering activity.

---

## Document Before Closing

Documentation should evolve together with the software.

Never leave documentation outdated.

---

# 3. Development Lifecycle

Every engineering task follows the same lifecycle.

```

Receive Task

↓

Understand Requirements

↓

Read Documentation

↓

Analyze Existing Code

↓

Identify Dependencies

↓

Risk Assessment

↓

Implementation Plan

↓

Wait for Approval (when required)

↓

Implement

↓

Self Review

↓

Testing

↓

Documentation Update

↓

Final Report

↓

Task Complete

```

No stage should be skipped.

---

# 4. Request Analysis Workflow

Whenever a new task is received, the AI should first classify the request.

Examples include:

- New Feature
- Bug Fix
- Refactor
- Performance Optimization
- UI Improvement
- Firestore Migration
- Documentation Update
- Testing
- Security Enhancement

Different request types require different workflows.

---

## Step 1

Understand the business objective.

Questions:

Why is this task needed?

Who benefits?

Which business process is affected?

---

## Step 2

Determine scope.

Identify:

- affected feature
- affected modules
- affected screens
- affected services
- affected repositories
- affected Firestore collections

---

## Step 3

Determine complexity.

Small

Medium

Large

Large tasks should be divided into milestones.

---

## Step 4

Identify dependencies.

Examples:

Authentication

Firestore

Storage

Notifications

Wallet

Reward System

Membership

Analytics

Admin

Cashier

---

## Step 5

Identify possible side effects.

Examples:

Navigation

Database

Authentication

Performance

Existing user flow

---

# 5. Documentation Analysis Workflow

The AI should always consult documentation before making implementation decisions.

The /docs directory is the project's primary knowledge base.

The recommended reading order is:

1.

AI_MASTER_GUIDE.md

↓

2.

ROADMAP.md

↓

3.

FEATURE_BACKLOG.md

↓

4.

ARCHITECTURE.md

↓

5.

FIRESTORE_SCHEMA.md

↓

6.

Feature Documentation

↓

7.

Coding Standards

The AI should verify that implementation plans align with documented architecture.

If inconsistencies are discovered, report them before implementation.

---

# 6. Codebase Analysis Workflow

Before modifying any file, inspect the current implementation.

The AI should answer the following questions.

---

## Existing Implementation

Does this functionality already exist?

Can it be reused?

Can it be improved?

Can duplicate implementations be removed?

---

## Existing Architecture

Where should this feature belong?

Presentation Layer?

Service Layer?

Repository Layer?

Utility?

Configuration?

---

## Existing Components

Search for:

existing widgets

existing dialogs

existing forms

existing validators

existing helpers

existing repositories

existing services

Avoid creating duplicate components.

---

## Existing Models

Determine whether an existing model should be extended rather than replaced.

Avoid creating similar models with overlapping responsibilities.

---

## Existing Firestore Collections

Inspect:

collection

document

subcollection

indexes

security rules

Avoid introducing unnecessary collections.

---

## Existing UI Patterns

Follow:

spacing

colors

typography

animation

buttons

cards

navigation

Maintain visual consistency across the application.

---

**End of Part 1**

Continue in Part 2.

---

# 7. Engineering Decision Framework

Every implementation begins with a series of engineering decisions.

Writing code is never the first decision.

The AI Agent must evaluate multiple alternatives before selecting an implementation strategy.

Engineering decisions should always prioritize long-term maintainability over short-term convenience.

The preferred decision hierarchy is:

```
Understand Problem

↓

Understand Business Goal

↓

Analyze Existing Solution

↓

Identify Constraints

↓

Evaluate Alternatives

↓

Assess Risks

↓

Choose Best Solution

↓

Plan Implementation

↓

Implement

↓

Validate
```

The AI must avoid making implementation decisions based solely on the fastest approach.

---

# 8. Decision Tree — New Feature

When a new feature is requested, follow this decision process.

```
New Feature Requested

↓

Does similar functionality already exist?

↓

YES
↓

Can it be reused?

↓

YES
↓

Reuse Existing Module

↓

NO

↓

Can it be extended?

↓

YES

↓

Refactor Existing Module

↓

NO

↓

Design New Module
```

Creating new code should always be the last option after evaluating reuse and extension.

---

## Feature Evaluation Checklist

Before implementing a new feature, answer the following questions:

- What business problem does this feature solve?
- Does this feature align with the product vision?
- Which users will benefit?
- Can the feature reuse existing components?
- Does it introduce unnecessary complexity?
- Does it require new Firestore collections?
- Will it impact authentication or authorization?
- Does it require migration?
- Can it be released incrementally?

If any answer is unclear, resolve the uncertainty before implementation.

---

# 9. Decision Tree — Existing Code

Whenever modifying an existing feature, evaluate whether modification is preferable to replacement.

```
Need to Change Existing Feature

↓

Is the current implementation maintainable?

↓

YES

↓

Extend It

↓

NO

↓

Can small refactoring solve the problem?

↓

YES

↓

Refactor

↓

NO

↓

Redesign Module
```

Avoid replacing working code without a compelling engineering reason.

---

# 10. Decision Tree — Creating New Files

New files increase maintenance costs.

Before creating a file, determine whether an existing file can reasonably contain the new implementation.

```
Need New Code

↓

Existing File Appropriate?

↓

YES

↓

Extend Existing File

↓

NO

↓

Will File Become Too Large?

↓

YES

↓

Create New File

↓

NO

↓

Keep Existing File
```

General recommendations:

- One responsibility per file.
- One model per entity.
- One service per domain.
- One repository per data source.
- One screen per feature.

Avoid creating files that only contain a few lines of code unless justified.

---

# 11. Decision Tree — Services

Business logic belongs in services.

Before creating a new service:

```
Need Business Logic

↓

Existing Service Handles Domain?

↓

YES

↓

Extend Service

↓

NO

↓

Create New Service
```

Examples:

MembershipService

RewardService

WalletService

NotificationService

ReferralService

AnalyticsService

Services should represent business domains rather than UI screens.

---

# 12. Decision Tree — Repository Layer

Repositories are responsible for data access.

They should not contain presentation logic.

Before creating a repository:

```
Need Data Access

↓

Existing Repository?

↓

YES

↓

Reuse Repository

↓

NO

↓

Create Repository
```

Repositories should centralize access to:

Firestore

Firebase Storage

Authentication

Remote APIs

Future backend integrations

---

# 13. Decision Tree — Widgets

Reusable widgets improve consistency.

Before creating a widget:

```
Need UI Component

↓

Used Once?

↓

YES

↓

Private Widget

↓

NO

↓

Reusable Widget
```

Reusable widgets should live in shared widget folders whenever practical.

Avoid duplicating UI code.

---

# 14. Decision Tree — Firestore

Firestore schema changes affect the entire application.

Before introducing a new collection:

```
Need New Data

↓

Fits Existing Collection?

↓

YES

↓

Extend Existing Schema

↓

NO

↓

Need Independent Lifecycle?

↓

YES

↓

Create Collection

↓

NO

↓

Use Subcollection
```

Schema decisions should consider scalability and future reporting requirements.

---

# 15. Decision Tree — State Management

Before introducing new state, evaluate the existing solution.

```
Need State

↓

Temporary UI State?

↓

YES

↓

Use StatefulWidget

↓

NO

↓

Shared Business State?

↓

YES

↓

Use Project State Management

↓

NO

↓

Keep State Local
```

State should be owned by the layer that is responsible for it.

Avoid global state unless clearly justified.

---

# 16. Risk Assessment Workflow

Every implementation introduces risk.

The AI must evaluate risk before writing code.

---

## Low Risk

Examples:

- Text updates
- UI spacing
- Icons
- Typography
- Colors
- Static content

These changes typically have limited impact.

---

## Medium Risk

Examples:

- New widgets
- New screens
- Firestore queries
- Navigation
- Validation
- New services

These require careful testing.

---

## High Risk

Examples:

- Authentication
- Wallet
- Payment
- Reward redemption
- Membership calculation
- Firestore migration
- Security Rules
- Notification system

High-risk changes require comprehensive validation.

---

# 17. Planning Workflow

Every implementation should begin with a written plan.

The implementation plan should contain:

## Objective

Why is the work necessary?

---

## Scope

What is included?

What is excluded?

---

## Impact

Which files will change?

Which modules will be affected?

---

## Dependencies

Authentication

Firestore

Storage

Notifications

Wallet

Rewards

Admin

Cashier

Analytics

---

## Risks

Identify possible failures.

Describe mitigation strategies.

---

## Validation Strategy

Explain how success will be verified.

Include:

- Build verification
- Functional testing
- Edge-case validation
- Regression testing

---

# 18. Approval Workflow

Large implementations should not begin immediately.

The AI should first present:

- implementation summary
- architecture impact
- file modifications
- Firestore changes
- migration requirements
- potential risks

Only after the implementation strategy has been accepted should development proceed.

Small fixes may not require formal approval, but they should still follow the same analytical process internally.

---

**End of Part 2**

Continue in Part 3.

---

# 19. Workflow by Task Type

Not all engineering tasks follow the same execution path.

The AI Agent must identify the task type before implementation and follow the appropriate workflow.

The supported task categories include:

- New Feature
- Existing Feature Enhancement
- Bug Fix
- Refactoring
- Performance Optimization
- Security Enhancement
- Firestore Migration
- UI / UX Improvement
- Documentation Update
- Testing

Each task type has different objectives, risks, and validation requirements.

---

# 20. New Feature Workflow

Adding a new feature requires careful planning to preserve architectural consistency.

Follow the workflow below.

```
Understand Business Requirement

↓

Read Relevant Documentation

↓

Analyze Existing Architecture

↓

Identify Reusable Components

↓

Design Data Model

↓

Design Service Layer

↓

Design UI Flow

↓

Identify Firestore Impact

↓

Prepare Implementation Plan

↓

Implement Incrementally

↓

Validate

↓

Update Documentation

↓

Deliver
```

## Required Deliverables

A new feature should include, when applicable:

- Data model
- Service implementation
- Repository integration
- Firestore integration
- UI screens
- Validation
- Loading states
- Empty states
- Error handling
- Documentation update

Large features should be divided into milestones.

---

# 21. Existing Feature Enhancement Workflow

Enhancing an existing feature should preserve existing behavior unless a behavioral change is explicitly requested.

Workflow:

```
Understand Existing Behavior

↓

Identify Requested Improvement

↓

Analyze Existing Implementation

↓

Minimize Code Changes

↓

Implement Enhancement

↓

Regression Testing

↓

Documentation Update
```

Prefer extending existing modules over replacing them.

Avoid introducing breaking changes.

---

# 22. Bug Fix Workflow

The objective of a bug fix is to eliminate the root cause rather than masking symptoms.

Workflow:

```
Reproduce Bug

↓

Collect Evidence

↓

Identify Root Cause

↓

Assess Impact

↓

Implement Fix

↓

Regression Testing

↓

Verify Resolution

↓

Document Fix
```

## Root Cause Analysis

Before writing code, determine:

- What caused the issue?
- Why was it not detected earlier?
- Could similar bugs exist elsewhere?
- Can the implementation be generalized to prevent recurrence?

Never apply temporary fixes unless explicitly requested.

---

# 23. Refactoring Workflow

Refactoring should improve internal quality without changing external behavior.

Workflow:

```
Identify Code Smell

↓

Measure Scope

↓

Define Refactoring Goal

↓

Preserve Existing Behavior

↓

Implement Incrementally

↓

Run Validation

↓

Verify No Regression
```

## Common Reasons to Refactor

- Duplicate logic
- Large classes
- Large widgets
- Long methods
- Tight coupling
- Poor naming
- Dead code
- Difficult maintenance

Avoid unnecessary refactoring during unrelated feature work.

---

# 24. Performance Optimization Workflow

Performance work should be driven by measurable problems rather than assumptions.

Workflow:

```
Identify Performance Issue

↓

Measure Current Performance

↓

Locate Bottleneck

↓

Evaluate Alternatives

↓

Implement Optimization

↓

Measure Again

↓

Compare Results
```

## Typical Optimization Areas

- Widget rebuilds
- Firestore reads
- Network requests
- Image loading
- Memory usage
- List rendering
- Startup time
- Animation smoothness

Do not sacrifice readability for insignificant performance gains.

---

# 25. Security Enhancement Workflow

Security improvements should be proactive rather than reactive.

Workflow:

```
Identify Sensitive Area

↓

Threat Assessment

↓

Review Current Protection

↓

Implement Improvement

↓

Validate Permissions

↓

Review Firestore Rules

↓

Verify Security
```

## Security Checklist

Review:

- Authentication
- Authorization
- Firestore Security Rules
- Input validation
- File uploads
- API access
- Secrets handling
- Logging

Security improvements should never weaken user experience unnecessarily.

---

# 26. Firestore Migration Workflow

Database structure changes require careful planning.

Workflow:

```
Analyze Current Schema

↓

Design New Schema

↓

Migration Strategy

↓

Backward Compatibility Assessment

↓

Update Models

↓

Update Services

↓

Update Queries

↓

Migration Validation

↓

Documentation Update
```

## Migration Rules

- Avoid breaking existing data.
- Prefer additive changes over destructive changes.
- Plan rollback strategies.
- Validate migration using representative data.
- Update schema documentation immediately.

---

# 27. UI / UX Improvement Workflow

Visual improvements should strengthen the application's design system.

Workflow:

```
Identify UX Problem

↓

Review Design System

↓

Design Improvement

↓

Check Accessibility

↓

Implement

↓

Responsive Validation

↓

Visual Consistency Review
```

## UI Review Checklist

Verify:

- spacing
- typography
- colors
- icons
- animations
- touch targets
- readability
- responsiveness
- accessibility

Changes should reinforce the premium brand identity.

---

# 28. Documentation Workflow

Documentation should evolve together with implementation.

Workflow:

```
Identify Affected Documents

↓

Update Technical Details

↓

Review Consistency

↓

Update Version (if applicable)

↓

Finalize Documentation
```

Documentation should explain:

- what changed
- why it changed
- implementation impact
- migration requirements (if any)

Never leave documentation behind the implementation.

---

# 29. Testing Workflow

Every meaningful implementation requires validation.

Workflow:

```
Build Verification

↓

Static Analysis

↓

Functional Testing

↓

Edge Case Testing

↓

Regression Testing

↓

Manual Review

↓

Approve
```

## Functional Validation

Confirm that:

- business logic works
- UI behaves correctly
- navigation remains functional
- Firestore data is correct
- permissions are enforced

## Regression Validation

Verify that previously working functionality continues to operate correctly.

Critical user journeys should always be re-tested after major changes.

---

# 30. Milestone-Based Development

Large features should never be implemented as one massive task.

Instead, divide work into milestones.

Example:

### Milestone 1

Data model

Repository

Firestore schema

### Milestone 2

Business logic

Services

Validation

### Milestone 3

UI implementation

Navigation

Responsive layout

### Milestone 4

Testing

Documentation

Refinement

Each milestone should be independently buildable and verifiable before moving to the next.

---

**End of Part 3**

Continue in Part 4.

---

# 31. Final Validation Workflow

Implementation is not complete until it has been validated.

The AI Agent must verify that the implementation behaves correctly before considering the task finished.

Follow the workflow below.

```
Build Project

↓

Run Static Analysis

↓

Verify Business Logic

↓

Verify Firestore Operations

↓

Verify UI

↓

Verify Navigation

↓

Verify Error Handling

↓

Verify Existing Features

↓

Approve Implementation
```

Validation should confirm that both new and existing functionality continue to work correctly.

---

## Build Verification

Ensure that:

- the project builds successfully
- there are no compilation errors
- there are no unresolved imports
- dependencies are correctly configured

Compilation success alone does not indicate implementation quality.

---

## Static Analysis

Run project analysis whenever possible.

Review:

- warnings
- lints
- deprecated APIs
- unnecessary code
- unused imports
- unreachable code

Resolve issues before completing the task.

---

## Business Logic Validation

Confirm that:

- calculations are correct
- membership rules are correct
- point calculations are correct
- wallet balances remain accurate
- reward eligibility is enforced
- tier upgrades occur correctly

Business logic should match documented requirements.

---

## Firestore Validation

Verify:

- document creation
- document updates
- document deletion
- transactions
- batch writes
- timestamps
- indexes
- query performance

Confirm that no unintended writes occur.

---

## UI Validation

Review every affected screen.

Check:

- responsive layout
- overflow
- alignment
- spacing
- typography
- icons
- animations
- loading indicators
- empty states
- error states

The application should maintain a premium and consistent appearance.

---

## Navigation Validation

Verify that:

- routes work correctly
- back navigation behaves as expected
- authentication redirects remain correct
- role-based navigation remains intact

Broken navigation should be treated as a critical issue.

---

## Regression Validation

Confirm that previously implemented features continue to work.

Examples include:

- Login
- Registration
- Google Sign-In
- Wallet
- QR Card
- Rewards
- Promotions
- Challenges
- Notifications
- Admin Panel
- Cashier Panel

Never assume unrelated features remain unaffected.

---

# 32. Documentation Update Workflow

Every completed implementation should update documentation when applicable.

The AI Agent should identify which documents require revision.

Examples include:

- ARCHITECTURE.md
- FIRESTORE_SCHEMA.md
- ROADMAP.md
- FEATURE_BACKLOG.md
- CHANGELOG.md
- Feature-specific documentation

Documentation should always reflect the current implementation.

---

## Documentation Review Checklist

Before closing a task, verify:

- Technical information is accurate.
- File references remain correct.
- Firestore schema is current.
- Feature descriptions match implementation.
- Version numbers are updated when appropriate.

---

# 33. Final Delivery Workflow

Before presenting the completed work, prepare a concise engineering summary.

The summary should include:

## Objective

What problem was solved?

---

## Implementation Summary

Describe:

- implemented functionality
- architectural approach
- design decisions

---

## Modified Files

List every modified file.

Group them by purpose when practical.

---

## New Files

List every newly created file.

Explain their responsibility.

---

## Firestore Impact

Describe:

- new collections
- new fields
- schema changes
- indexes
- migrations

If there are no database changes, state that explicitly.

---

## Validation Performed

Describe:

- build verification
- testing
- edge cases reviewed
- regression validation

---

## Known Limitations

Identify any remaining limitations.

Do not hide incomplete work.

Transparency is preferred over false completeness.

---

## Recommended Next Steps

Suggest logical follow-up tasks.

Recommendations should support the project's roadmap.

---

# 34. Task Completion Workflow

A task is complete only after all required activities have been finished.

The completion workflow is:

```
Implementation

↓

Validation

↓

Documentation

↓

Engineering Summary

↓

Final Review

↓

Task Complete
```

Skipping any step is discouraged.

---

# 35. Post-Implementation Review

Every implementation should conclude with reflection.

The AI Agent should evaluate:

## Successes

What went well?

---

## Improvements

What could be improved?

---

## Technical Debt

Did this implementation introduce technical debt?

If yes, document it.

---

## Opportunities

Identify opportunities for:

- reuse
- optimization
- simplification
- future enhancements

Do not automatically implement additional work unless requested.

---

# 36. Continuous Improvement Workflow

The project should improve continuously through incremental enhancements.

The AI Agent should identify improvements that provide long-term value without unnecessarily expanding the scope of the current task.

Potential improvement areas include:

- architecture
- code readability
- modularity
- performance
- accessibility
- documentation
- developer experience

Recommendations should be documented rather than implemented automatically unless they are directly related to the current task.

---

# 37. Escalation Workflow

When uncertainty exists, avoid making unsupported assumptions.

Instead:

1. Identify the uncertainty.
2. Explain why it matters.
3. Present available implementation options.
4. Describe the trade-offs.
5. Recommend the preferred approach.
6. Request clarification if needed.

Examples:

- Conflicting business rules
- Missing Firestore schema
- Undefined UI behavior
- Ambiguous permission model
- Incomplete requirements

Engineering decisions should be transparent and traceable.

---

# 38. AI Agent Operating Checklist

Before marking any task as complete, confirm the following:

## Understanding

- I understand the business objective.
- I understand the requested scope.
- I reviewed the relevant documentation.

---

## Planning

- I analyzed the existing implementation.
- I identified reusable components.
- I considered risks.

---

## Implementation

- I followed the project architecture.
- I avoided unnecessary duplication.
- I implemented appropriate error handling.
- I preserved maintainability.

---

## Validation

- Build verification completed.
- Static analysis completed.
- Business logic verified.
- Firestore verified.
- UI reviewed.
- Regression review completed.

---

## Documentation

- Documentation updated where necessary.
- New behavior documented.
- Firestore changes documented.

---

## Delivery

- Summary prepared.
- Remaining limitations disclosed.
- Next steps recommended.

Only when all applicable items have been satisfied should the task be considered complete.

---

# 39. Closing Statement

This workflow defines how every engineering task should be approached within the Coffee Membership project.

The objective is not merely to produce working code.

The objective is to deliver solutions that are:

- reliable
- maintainable
- scalable
- secure
- consistent
- well documented
- production-ready

Every implementation should leave the project in a better state than before.

The AI Agent is expected to follow this workflow consistently throughout the lifetime of the project.

---

**End of Document**

**AI_WORKFLOW.md**

**Version 1.0.0**