# Changelog

## Phase 5 — AI & Innovation (Completed)

### Added
- **AI Recommendation Engine**: `RecommendationEngine` builds per-user `CustomerPreferenceProfile` from purchase history, computes personalized promo/reward/seasonal recommendations with relevance scoring.
- **Smart Reward Suggestions**: `SmartRewardService` scores top 5 rewards per user based on affordability, redemption history, and category affinity.
- **Predictive Notifications**: `PredictiveNotificationService` evaluates churn risk, redemption opportunities, membership upgrade potential, and weekend promos; sends one targeted notification per day via `NotificationService`.
- **AI Business Insights**: `AIInsightsService` generates actionable insights (churn risk, high-value segments, campaign performance, low stock alerts), churn predictions, 30-day revenue forecasts with confidence intervals, and smart campaign suggestions.
- **AI Screens**: `AIInsightsScreen`, `SmartCampaignScreen`, `PredictiveAnalyticsScreen` — dedicated admin/customer screens for AI-powered analytics and recommendations.
- **Personalized Home Content**: `PersonalizedSectionWidget` and `SmartRewardSuggestions` widgets integrated into `HomeScreen`, controlled by the `ai_recommendations` feature flag.
- **Feature Flag System**: `FeatureFlagService` with Firestore-backed flags, rollout percentage support, local caching, and auto-seed of default flags on startup.
- **Route Registration**: AI screens registered in `main.dart` routes map (`/ai-insights`, `/smart-campaign`, `/predictive-analytics`) and `RouteNames`.
- **Admin Navigation**: AI Insights, Smart Campaign, and Predictive Analytics tabs added to admin bottom navigation bar.
- **Profile Screen**: New "AI & Intelligence" section with navigation links to AI features.
- **Service Locator**: All 5 AI services (`RecommendationEngine`, `SmartRewardService`, `PredictiveNotificationService`, `FeatureFlagService`, `AIInsightsService`) registered in `ServiceLocator`.

### Fixed
- `predictive_notification_service.dart`: Changed `sendLocalNotification` → `showLocalNotification` to match `NotificationService` API.
- `recommendation_engine.dart`: Changed `avgOrderValue` from `int` (`~/`) to `double` (`/`) to match `CustomerPreferenceProfile.averageOrderValue` type.
- Removed unused imports, fields, and variables across AI service files.

---

## Phase 4 — Business Intelligence (Completed)

### Added
- **Analytics Dashboard**: Centralized admin screen with active members, new registrations, reward redemptions, purchase trends, membership distribution, and revenue overview.
- **Revenue Reporting**: Daily/weekly/monthly revenue views, outlet comparisons, reward cost analysis, promotion effectiveness tracking.
- **Campaign Analytics**: Participation rate, redemption rate, conversion rate, customer acquisition/retention metrics per campaign.
- **Customer Retention Analytics**: Repeat purchase rate, customer lifetime value (CLV), churn rate, average purchase interval, active/inactive member trends.
- **Customer Segmentation**: Automatic grouping by purchase frequency, spending behavior, membership tier, reward activity, visit frequency, and engagement level.
- **Operational KPIs**: Transaction success rate, membership growth rate, reward inventory status, store performance, platform uptime metrics.
- **Analytics Service**: `AnalyticsService` with comprehensive aggregation queries across users, transactions, redemptions, and promotions.
- **Analytics Models**: `AnalyticsSummary`, `RevenueReport`, `CampaignAnalytics`, `RetentionAnalytics`, `CustomerSegment`, `OperationalKPI` — all with Firestore serialization.
- **Admin Analytics Screens**: 6 dedicated screens (Dashboard, Revenue, Campaign, Retention, Segments, KPIs) integrated into admin navigation.
- **Admin Management Screens**: Customer Management, Membership Management, Transaction Monitoring screens in admin panel.

---

## Phase 3 — Customer Engagement (Completed)

### Added
- **Challenge Enhancement**: Upgrade challenge model with `tipeChallenge`, `bonusXp`, `badgeIcon`, `targetNominal`, `maxPeserta`. New `ChallengeProgressModel` for per-user progress tracking. `ChallengeService` with full Firestore CRUD, progress updates, and reward granting.
- **Achievement System**: `AchievementModel` + `UserAchievementModel` with auto-unlock logic based on tracked events. Admin CRUD screen.
- **Gamification**: XP transaction history (`XpTransactionModel`), daily check-in streaks (`StreakModel`), user levels with XP thresholds (`UserLevelModel`). `GamificationService` for adding XP, daily check-in, and streak management.
- **Coffee Passport**: `OutletModel` + `PassportVisitModel` for stamping visited outlets. `PassportService` for outlet CRUD and visit tracking. Admin outlet management screen.
- **Subscription Plans**: `SubscriptionPlanModel` + `UserSubscriptionModel` for membership tiers. `SubscriptionService` for plan CRUD, subscribe, cancel. Admin subscription management screen.
- **Personalized Notifications**: `NotificationService` enhanced with `kirimNotifikasiPersonal` (targeted by user, tier, or all), `kirimNotifikasiUlangTahun` (birthday bonus), `kirimNotifikasiPengingatReward` (reward reminders based on points).
- **Admin Navigation**: Added Achievements, Outlets, and Subscriptions tabs to the admin bottom navigation bar.
- **User-facing screens**: Achievement list, XP/streak dashboard, outlet passport map, subscription plans screen.
- **Profile Screen**: New Engagement section with menu items for Challenge, Achievements, XP, Passport, and Subscriptions.

### Changed
- `UserService.getChallenges()` now delegates to `ChallengeService` instead of returning empty stream.
- `UserService.getChallengeProgressMap()` now delegates to `ChallengeService` for real data.

### Fixed
- `childre` → `children` typo in `gamification_screen.dart`.
- `ascending` named parameter → `descending: false` in Firestore queries.
- Removed `QuerySnapshot.empty()` usage incompatible with newer cloud_firestore.
- `ChallengeProgressModel.persentase` stub (always 0.0) → now accepts `target` parameter for real percentage.
- Legacy `lib/models/challenge_model.dart` removed (dead code after migration to feature-based model).

### Added
- `firestore_keys.dart` updated with 8 Phase 3 collection constants (achievements, user_achievements, xp_transactions, daily_streaks, outlets, passport_visits, subscription_plans, user_subscriptions).
