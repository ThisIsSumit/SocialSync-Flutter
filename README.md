# Social Sync

Social Sync is a Flutter app for managing multiple social media accounts from one dashboard.
It helps users connect accounts, schedule posts, and monitor engagement analytics across platforms.

## What this project does

The app provides a unified social media operations workspace with:

- **Dashboard** with connected account summary, upcoming posts, and quick analytics stats.
- **Account management** to connect/disconnect social accounts (Facebook, Twitter, Instagram, LinkedIn).
- **Post scheduling** with account selection, content input, date/time scheduling, and deletion of pending posts.
- **Analytics view** for followers, likes, comments, shares, impressions, and engagement rate.
- **User profile** with basic account details and logout.
- **Support section** for FAQs and support ticket submission.

## Current status

This is a functional frontend app with provider-based state management and REST API integration.

### Important implementation note

- `AuthWrapper` currently returns `HomeScreen` regardless of authentication state.
- A complete `LoginScreen` exists, but it is not currently used as the app entry screen.

If you want login gating enabled, wire `AuthWrapper` to return `LoginScreen` when unauthenticated.

## Tech stack

- **Framework:** Flutter (Material 3)
- **Language:** Dart (SDK `^3.9.2`)
- **State management:** `provider`
- **Networking:** `http` (with `dio` included as dependency)
- **Persistence:** `shared_preferences` (token storage), `flutter_secure_storage` (available dependency)
- **UI/data helpers:** `intl`, `fl_chart`, `table_calendar`, `flutter_svg`, `font_awesome_flutter`

## Architecture overview

The app follows a simple layered approach:

- **Screens (`lib/screens`)**: UI and interaction flows.
- **Providers (`lib/providers`)**: state + async orchestration per feature area.
- **Models (`lib/models`)**: strongly typed data objects.
- **Service (`lib/services/api_service.dart`)**: REST client wrapper.

Main providers:

- `AuthProvider` – signup/login, token load, profile load, logout
- `AccountProvider` – fetch/connect/disconnect social accounts
- `PostProvider` – fetch/schedule/delete posts
- `AnalyticsProvider` – fetch analytics data

## Project structure

```text
lib/
  main.dart
  models/
    analytics.dart
    scheduled_post.dart
    social_account.dart
    user.dart
  providers/
    account_provider.dart
    analytics_provider.dart
    auth_provider.dart
    post_provider.dart
  screens/
    auth/login_screen.dart
    home/home_screen.dart
    dashboard/dashboard_screen.dart.dart
    accounts/accounts_screen.dart
    posts/posts_screen.dart
    analytics/analytics_screen.dart
    profile/profile.dart
    support/support_screen.dart
  services/
    api_service.dart
```

## Backend/API expectations

The frontend expects a REST backend at:

- `http://localhost:8080/api`

Configured in `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'http://localhost:8080/api';
```

Expected endpoints:

- `POST /auth/signup`
- `POST /auth/login`
- `GET /profile`
- `PUT /profile`
- `GET /accounts`
- `POST /accounts`
- `DELETE /accounts/{id}`
- `GET /posts`
- `POST /posts`
- `DELETE /posts/{id}`
- `GET /analytics`
- `POST /support`
- `GET /support/faqs`

## Getting started

### Prerequisites

- Flutter SDK installed
- Dart SDK (via Flutter)
- Android Studio / Xcode / Chrome (depending on target platform)
- Running backend API compatible with the routes above

### 1) Install dependencies

```bash
flutter pub get
```

### 2) Run the app

```bash
flutter run
```

Examples:

```bash
# Run on Chrome
flutter run -d chrome

# List available devices
flutter devices
```

### 3) Run tests

```bash
flutter test
```

## Configuration

### API base URL

If your backend is not on localhost, update:

- `lib/services/api_service.dart` → `ApiService.baseUrl`

For production readiness, consider moving base URL to environment/flavor config instead of hardcoding.

### Auth token handling

- Token is stored in `shared_preferences` under key: `token`
- Token is attached as `Authorization: Bearer <token>` for authenticated requests

## Supported social platforms

Current platform enum/labels used in account connection flows:

- `FACEBOOK`
- `TWITTER`
- `INSTAGRAM`
- `LINKEDIN`

## Known limitations / improvements

- Login screen is implemented but not currently active in app entry flow.
- `dashboard_screen.dart.dart` has a duplicate extension in filename (works if imports match, but should be renamed).
- `flutter_secure_storage` and some UI/data packages are included but not yet fully utilized.
- Error handling is basic (`Exception` + snackbar); production apps should use typed failures and retry strategies.
- No environment-based config for API URLs yet.

## Future enhancements

- Proper auth-gated routing and onboarding.
- Media upload support in scheduled posts.
- Rich analytics charts with trend filtering.
- Notification/reminder system for scheduled posts.
- Offline caching and sync resilience.

## License

No license file is currently included in this repository.
