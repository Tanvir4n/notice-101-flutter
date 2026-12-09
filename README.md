# Notice 101

A calm, scannable single-screen student notice board built with Flutter, Riverpod (codegen), Freezed, GoRouter, Dio, and `easy_localization` (English & Bangla).

## How to Run

1. Ensure you have **Flutter (latest stable, Dart 3.4+)** installed and on your `PATH`.
2. Fetch dependencies and generate Freezed / Riverpod / JSON serialization files:

   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

3. Run static analysis and tests:

   ```bash
   flutter analyze
   dart format --output=none --set-exit-if-changed lib test
   flutter test
   ```

4. Launch the app:

   ```bash
   flutter run
   ```

> **Note:** This repository contains the platform-agnostic `lib/`, `test/`, and `assets/` code. If you need platform runner folders (`android/`, `ios/`), run `flutter create .` in the repo root before `flutter run`.

## Features Implemented

- **Single-screen Notice Board**: Unread notices stand out with a `#E6F6FA` tint, `#0891B2` border/dot, bold title, and `New` badge (clear without colour alone). Read notices fade back.
- **In-place Expansion & Optimistic Mark-as-Read**: Tapping an unread notice expands its full body in place and marks it read immediately, decrementing the unread badge at once. Double-taps are guarded by `inFlightIds`.
- **Kind Rollback on Save Failure**: If `POST /notices/{id}/read` or `POST /notices/read-all` fails, the UI rolls back to the previous read state and displays a dark snackbar (`Couldn't mark as read` / `Couldn't mark all as read`) with a **RETRY** action (no raw errors).
- **All Required States**:
  - **Loading**: Pulsing skeleton placeholders during the 5-second mock `GET /notices` delay.
  - **Empty**: Friendly `"No notices yet"` view, plus `"You're all caught up"` when the `Unread` filter has no unread items.
  - **Error**: Friendly `"Couldn't load notices"` view with a **Retry** button.
- **Mock API + Persistent Read State**: `MockNoticesAdapter` (Dio `HttpClientAdapter`) serves `assets/data/notices.json` (12 notices in EN & BN) with in-memory read state, backed by `LocalReadStore` (`SharedPreferences`) so read flags survive app restarts.
- **Demo & Debug Controls**: Tap the tune icon (`⋮`/sliders) in the top-right header to arm deterministic one-shot failures (`Fail next load once`, `Fail next save once`, `Simulate empty response`), toggle Light/Dark mode, or reset persisted read state.
- **Bonus Features Included**:
  - Category filter chips (`Exams`, `Classes`, `General`).
  - Swipe left/right to toggle read/unread with an **UNDO** snackbar.
  - Attachment chip rendered when a notice includes `attachment_url`.

## Key Architectural Decisions

- **Strict Feature Layering**: `lib/features/notices/{domain,data,presentation}`. `noticesRepositoryProvider` is declared in `lib/core/di/app_providers.dart` against the `NoticesRepository` domain interface and overridden in `main.dart`, so `presentation/` never imports `data/`.
- **Dio `HttpClientAdapter` Mock**: Using a custom `HttpClientAdapter` rather than a plain fake class exercises the real `Dio` request/response pipeline (`GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`, `POST /notices/{id}/unread`, `POST /notices/read-all`).
- **ThemeExtension Tokens**: Palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) and spacing/radius values live in `NoticeThemeTokens` (`lib/core/theme/app_theme.dart`) for both Light and Dark themes.
- **Deterministic Debug Switches**: No random errors; one-shot switches make demonstrating Error, Empty, and Rollback states repeatable.

## What Was Cut

- Platform-specific runner directories (`android/`, `ios/`, `web/`) were omitted because Flutter SDK was not installed in the authoring environment (`flutter create .` generates them cleanly).
- Generated `*.freezed.dart` and `*.g.dart` files are not pre-committed; run `build_runner` after `flutter pub get`.
- Opening external attachment URLs uses an in-app snackbar preview rather than `url_launcher` to keep dependencies minimal.

## What I Would Do With More Time

- Run `build_runner`, `flutter analyze`, `flutter test`, and capture device screenshots + a 30-second screen recording on an emulator/device.
- Add golden tests for Light/Dark modes and Bangla (`bn`) RTL/font-size layout verification.
- Wire `url_launcher` for attachment chips with safe URL validation.

## AI Usage Log

All prompts used during development are logged one by one in [docs/ai_prompts.md](docs/ai_prompts.md).
