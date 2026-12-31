# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [6ae2441] - 2026-12-31 15:57:57 IST

- **Progression**: `3e63f2f` --> `e101c65` --> `6ae2441`
- **Old Commit Hash**: `3e63f2f`
- **New Commit Hash**: `6ae2441`
- **Timestamp (IST)**: `2026-12-31 15:57:57 IST`
- **Commit Message**: `school fee management`

### Progression Summary
Added migration 008_school_fees.sql creating the school_fees table for tuition, books, uniform, transport, exam, and other fees with term and academic year fields.
Implemented protected /api/school-fees routes with schoolFeeService.js and schoolFeeController.js supporting academic-year filtering and paid/pending summaries.
Built Flutter school_fee_service.dart and school_fees_screen.dart with summary metrics, term-wise entry form, status toggles, and academic-year history filter.
Added the School Fee Tracker button on the Profile tab inside app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the School fee management prompt.
It requests children's education expense tracking for tuition, books, uniform, transport, and exam fees with term-wise schedules, due dates, payment status, and academic-year history.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'school fee management'.

---

## [3e63f2f] - 2026-12-31 15:44:21 IST

- **Progression**: `71a8c80` --> `ae10e1e` --> `3e63f2f`
- **Old Commit Hash**: `71a8c80`
- **New Commit Hash**: `3e63f2f`
- **Timestamp (IST)**: `2026-12-31 15:44:21 IST`
- **Commit Message**: `grocery management`

### Progression Summary
Added migration 007_grocery_management.sql creating the grocery_items table with quantity, unit_price, total_cost, store, date, and shopping list flags.
Implemented protected /api/groceries routes with groceryService.js and groceryController.js computing monthly limit, total spent, and remaining budget.
Built Flutter grocery_service.dart and grocery_screen.dart with summary metrics, live cost preview, and shopping list/purchased toggles.
Added the Grocery Tracker button on the Profile tab inside app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the Grocery management prompt.
It requests a grocery expense tracker with item name, quantity, unit price, store, purchase date, total cost, shopping lists, and remaining budget.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'grocery management'.

---

## [71a8c80] - 2026-12-31 15:39:00 IST

- **Progression**: `9e1bd24` --> `d763ae4` --> `71a8c80`
- **Old Commit Hash**: `9e1bd24`
- **New Commit Hash**: `71a8c80`
- **Timestamp (IST)**: `2026-12-31 15:39:00 IST`
- **Commit Message**: `fixed bill magement`

### Progression Summary
Added migration 006_fixed_bills.sql creating the fixed_bills table for rent, EB, water, internet, mobile, subscription, and other recurring bills.
Implemented protected /api/bills routes with billService.js and billController.js for listing, creating, toggling payment status, and deleting bills.
Built Flutter bill_service.dart and bills_screen.dart with due day tracking, recurring schedules, reminder toggles, and paid/pending status actions.
Added Manage Fixed Bills on the Profile tab inside app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the Fixed bill management prompt.
It requests recurring household bills including rent, EB, water, internet, mobile recharge, and subscriptions with due dates and reminders.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'fixed bill magement'.

---

## [9e1bd24] - 2026-12-31 15:32:49 IST

- **Progression**: `ce200c6` --> `958e01d` --> `9e1bd24`
- **Old Commit Hash**: `ce200c6`
- **New Commit Hash**: `9e1bd24`
- **Timestamp (IST)**: `2026-12-31 15:32:49 IST`
- **Commit Message**: `expense categories`

### Progression Summary
Added migration 005_expense_categories.sql extending categories with budget_limit and JSONB metadata columns.
Implemented protected /api/categories routes with categoryService.js and categoryController.js auto-seeding 8 default expense categories.
Built Flutter category_service.dart and categories_screen.dart with icons, monthly limits, and add/delete support.
Connected CategoriesScreen directly to the Expenses tab in app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the Expense categories prompt.
It requests customizable categories for groceries, electricity, water, rent, transport, medical, education, and entertainment with icons and limits.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'expense categories'.

---

## [ce200c6] - 2026-12-31 15:26:57 IST

- **Progression**: `10312f0` --> `61fa517` --> `ce200c6`
- **Old Commit Hash**: `10312f0`
- **New Commit Hash**: `ce200c6`
- **Timestamp (IST)**: `2026-12-31 15:26:57 IST`
- **Commit Message**: `income mangagement`

### Progression Summary
Added migration 004_income_management.sql extending income with source_type and is_recurring columns.
Implemented protected CRUD routes at /api/income with incomeService.js and incomeController.js backed by PostgreSQL.
Built Flutter income_service.dart and income_screen.dart supporting salary, business, rental, and additional sources with recurrence and history.
Connected IncomeScreen directly to the Budget tab in app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the Income management prompt.
It requests salary, business, rental, and additional sources with add/edit/delete, monthly recurrence, and PostgreSQL persistence.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'income mangagement'.

---

## [10312f0] - 2026-12-31 15:20:09 IST

- **Progression**: `c056b43` --> `4b226b2` --> `10312f0`
- **Old Commit Hash**: `c056b43`
- **New Commit Hash**: `10312f0`
- **Timestamp (IST)**: `2026-12-31 15:20:09 IST`
- **Commit Message**: `spouse invitation`

### Progression Summary
Added migration 003_invitations.sql to create the invitations table with unique tokens, status, and expiration timestamps.
Implemented protected /api/invitations routes with invitationService.js and invitationController.js using 48-hour secure tokens.
Built Flutter invitation_service.dart and spouse_invite_screen.dart to generate invitation tokens or accept one to join a shared household.
Linked the Invite / Join Spouse button into the Profile tab inside app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the spouse invitation prompt.
It requests secure, expiring invitation tokens allowing a second household member to join and access the shared family budget.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'spouse invitation'.

---

## [c056b43] - 2026-12-31 15:04:15 IST

- **Progression**: `b408db0` --> `d0f4863` --> `c056b43`
- **Old Commit Hash**: `b408db0`
- **New Commit Hash**: `c056b43`
- **Timestamp (IST)**: `2026-12-31 15:04:15 IST`
- **Commit Message**: `family profile mangement`

### Progression Summary
Added migration 002_household_profile.sql extending households with members_count, monthly_income, and JSONB preferences.
Implemented protected GET and PUT /api/household routes with householdService.js and householdController.js backed by PostgreSQL.
Created Flutter household_service.dart and family_profile_screen.dart to view and edit family name, members, income, currency, and reminder preferences.
Connected the Manage Family Profile button into the Profile tab inside app.dart.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__15-00-00.log) records typing the Family profile management prompt.
It asks for a household profile with family name, members, monthly income, preferences saved via PostgreSQL, and a management screen.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'family profile mangement'.

---

## [b408db0] - 2026-12-31 14:57:51 IST

- **Progression**: `c84f901` --> `26e49e3` --> `b408db0`
- **Old Commit Hash**: `c84f901`
- **New Commit Hash**: `b408db0`
- **Timestamp (IST)**: `2026-12-31 14:57:51 IST`
- **Commit Message**: `User authentication`

### Progression Summary
Added secure backend authentication with bcryptjs password hashing, JWT tokens, input validation, and protected routes (/api/auth/logout and /api/auth/me).
Created authMiddleware.js, authService.js, authController.js, and authRoutes.js mounted under /api/auth in the Express backend.
Built Flutter auth_service.dart and auth_screen.dart to connect registration, login, and logout to the API with SharedPreferences session persistence.
Updated app.dart and widget_test.dart to integrate the Onboarding -> Auth -> Main Shell flow and profile logout button.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__14-34-25.log) records typing the User authentication prompt.
It requests registration, login, logout, password hashing, input validation, protected API routes, persistent login sessions, and Flutter API integration.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'User authentication'.

---

## [c84f901] - 2026-12-31 14:49:50 IST

- **Progression**: `8068a40` --> `68f3fb0` --> `c84f901`
- **Old Commit Hash**: `8068a40`
- **New Commit Hash**: `c84f901`
- **Timestamp (IST)**: `2026-12-31 14:49:50 IST`
- **Commit Message**: `navigation and onboarding`

### Progression Summary
Added a four-step onboarding flow in onboarding_screen.dart covering Monthly Budget, Household Expenses, Smart Savings, and Festival Planning.
Included animated page indicators, Skip, Next, and Get Started controls, persisted locally via SharedPreferences.
Updated app.dart with functional 5-tab navigation for Home, Budget, Expenses, Goals, and Profile inside ResponsiveShell.
Updated widget_test.dart to verify both the onboarding flow and all five navigation destinations.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__14-34-25.log) records typing the navigation and onboarding prompt.
It requests an onboarding flow for monthly budget, household expenses, savings, and festival planning plus 5-tab bottom navigation.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'navigation and onboarding'.

---

## [8068a40] - 2026-12-31 14:42:57 IST

- **Progression**: `aa902f5` --> `54bf994` --> `8068a40`
- **Old Commit Hash**: `aa902f5`
- **New Commit Hash**: `8068a40`
- **Timestamp (IST)**: `2026-12-31 14:42:57 IST`
- **Commit Message**: `UI design system`

### Progression Summary
Created a modern Material 3 design system for Budget Heaven with purple and gold accents and custom typography.
Added light and dark themes in app_theme.dart with consistent surface, card, input field, and navigation bar styling.
Built reusable BudgetCard, PrimaryButton, SecondaryButton, AppTextField, and ResponsiveShell widgets inside lib/widgets/.
Updated app.dart and dashboard_screen.dart with a theme toggle and responsive mobile/web layout using NavigationBar and NavigationRail.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__14-34-25.log) records typing the UI design system prompt for Budget Heaven.
It asks for purple and gold accents, typography, reusable cards, buttons, form fields, navigation, light/dark themes, and responsive layout.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'UI design system'.

---

## [aa902f5] - 2026-12-31 13:25:49 IST

- **Progression**: `def87c1` --> `f5eb5a1` --> `aa902f5`
- **Old Commit Hash**: `def87c1`
- **New Commit Hash**: `aa902f5`
- **Timestamp (IST)**: `2026-12-31 13:25:49 IST`
- **Commit Message**: `postgre sql database`

### Progression Summary
Added PostgreSQL support to the backend by installing the pg package and configuring database environment variables.
Created a reusable connection pool and connectivity check helper in src/config/database.js and src/db/testConnection.js.
Added a transactional SQL migration runner and initial schema creating households, users, categories, income, expenses, and budgets tables.
Included primary keys, foreign keys, and timestamps across all tables along with migrate and db:test npm scripts.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__13-05-57.log) shows the user typing the PostgreSQL database prompt.
It requests environment variables, a migration system, and tables for household, user, income, expense, category, and budget with keys and timestamps.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'postgre sql database'.

---

## [def87c1] - 2026-12-31 12:52:59 IST

- **Progression**: `523fd8e` --> `c727849` --> `def87c1`
- **Old Commit Hash**: `523fd8e`
- **New Commit Hash**: `def87c1`
- **Timestamp (IST)**: `2026-12-31 12:52:59 IST`
- **Commit Message**: `backend architecture`

### Progression Summary
Built a modular Node.js and Express backend inside the backend/ folder for Budget Heaven.
Added separated layers for environment config, middleware, services, controllers, and routes.
Included request logging, 404 handling, centralized error handling, helmet, and CORS support.
Added a GET /api/health endpoint, installed dependencies, and verified the API responds locally with HTTP 200.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__12-13-02.log) captures the prompt requesting a modular Node.js Express backend with a health-check API.
It also records the user completing GitHub authentication in Microsoft Edge for the earlier push.
Finally, the user ran git add . and invoked /commit-progression-changelog-builder with the commit message 'backend architecture'.

---

## [523fd8e] - 2026-12-31 12:26:03 IST

- **Progression**: `783c8a9` --> `523fd8e`
- **Old Commit Hash**: `783c8a9`
- **New Commit Hash**: `523fd8e`
- **Timestamp (IST)**: `2026-12-31 12:26:03 IST`
- **Commit Message**: `project intialization`

### Progression Summary
Initialized the Budget Heaven Flutter app inside Source-Code while keeping the existing template setup and folder layout.
Updated package metadata, Android manifest label, and web index and manifest entries to Budget Heaven.
Replaced the starter app shell with BudgetHeavenApp, a clean four-tab navigation layout, and a welcome dashboard screen.
Updated widget tests to verify the new Budget Heaven app shell and navigation labels.

### Keylogger Report
The latest keylogger log (setup/keylogger/Windows/logs/2026-12-31__12-13-02.log) shows the user registering the commit builder skill first.
It then records typing the project initialization prompt for Budget Heaven, covering Android, web, metadata, dependencies, and clean architecture.
Finally, the user staged all changes with git add . and invoked /commit-progression-changelog-builder with the message 'project intialization'.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
