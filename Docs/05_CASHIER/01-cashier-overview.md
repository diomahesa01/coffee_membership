# Cashier Module Overview

## Role

You are a Senior Flutter Developer, Firebase Architect, and System Analyst.

Before implementing this module, analyze the existing project architecture and integrate this feature without breaking existing functionality.

---

# Overview

This application is designed for a **single coffee shop outlet**.

There is **no multi-branch system**.

Every feature must assume that all operations happen within one physical store.

Do not create architecture for multiple outlets.

Do not prepare synchronization between branches.

Do not create outlet management.

Keep the architecture simple.

---

# User Roles

There are only three user levels:

- Guest
- Member
- Cashier
- Admin

---

# Cashier Responsibilities

Cashier is responsible only for operational activities.

Cashier can:

- Handle customer transactions
- Scan or search members
- Add member points
- Redeem rewards
- Open shift
- Close shift
- View today's transactions
- Void transactions within allowed rules

Cashier cannot:

- Manage products
- Manage users
- Manage settings
- View business analytics
- View financial reports
- Change point rules
- Manage memberships
- Access admin dashboard

---

# General Rules

Keep every implementation simple.

Reuse existing architecture.

Reuse existing Firebase collections.

Reuse existing widgets.

Reuse existing services.

Avoid duplicate code.

Follow existing coding standards.

Do not redesign the application UI.

Always maintain consistency with the current project.