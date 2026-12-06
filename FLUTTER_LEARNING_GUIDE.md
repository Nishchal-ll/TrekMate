# Flutter Beginner Roadmap & Architecture Guide (Celtic Trekking)

Welcome to Flutter! This guide explains **how this app works**, **where every piece of code lives**, and a **step-by-step path to learn Flutter** using this exact project.

---

## 1. Big Picture: How a Flutter App Runs

1. Flutter starts at **`lib/main.dart`** (`main()`), which calls `runApp(const CelticTrekkingApp())`.
2. **`CelticTrekkingApp`** (`lib/app/app.dart`) builds `MaterialApp` — the root widget that provides navigation, Material UI styling, and your theme.
3. Every visual element on screen (text, buttons, images, spacing, scrolling lists) is a **Widget** arranged in a tree.
4. When data changes (e.g., API finishes loading treks, user types in search, or taps `EN / FR`), **`setState(...)`** tells Flutter to rebuild only the changed part of the widget tree.

```text
lib/main.dart
  └── CelticTrekkingApp (lib/app/app.dart)
        ├── AppSession.restoreFromStorage() -> auto-verifies token via GET /api/v1/auth/me
        ├── LandingScreen (lib/features/landing/presentation/landing_screen.dart)
        │     ├── BrandLogo.onDark (assets/images/logo.png)
        │     └── EN / FR Toggle -> AppSession (lib/core/state/app_session.dart)
        ├── LoginScreen & RegisterScreen (lib/features/auth/presentation/)
        │     └── AuthRepository -> ApiClient -> /api/v1/auth/login & /register
        └── MainShell (lib/features/shell/presentation/main_shell.dart)
              ├── Tab 0: HomeScreen -> HomeRepository -> /api/v1/home & /api/v1/treks
              ├── Tab 1: Treks List
              ├── Tab 2: Places Grid
              ├── Tab 3: My Trips
              └── Tab 4: AccountScreen ("My Celtic" + Log out)
                    └── ContactScreen -> ContactRepository -> /api/v1/contact/info & /contact/send
```

---

## 2. Industry-Standard Folder Structure (`Feature-First + Core`)

Real production Flutter apps use **Feature-First** organization so every screen, its data models, and its API repository stay together instead of dumping everything into one giant folder.

```text
demo/
├── pubspec.yaml                       # Dependencies (http) & declared assets (assets/images/)
├── assets/images/                     # Bundled images (logo.png, app_icon.png, nepal_trek.jpg)
├── android/                           # Android Gradle build & manifest configuration
├── test/widget_test.dart              # Automated UI navigation test
└── lib/
    ├── main.dart                      # Entry point (10 lines)
    ├── app/                           # App-wide setup
    │   ├── app.dart                   # MaterialApp, theme, root screen switch
    │   └── theme/
    │       ├── app_colors.dart        # Color tokens (#0B1C3A navy, #2456B5 blue, #F7F9FC bg)
    │       └── app_text_styles.dart   # Reusable TextStyle & BoxShadow tokens
    ├── core/                          # Shared code used by multiple features
    │   ├── constants/
    │   │   ├── api_constants.dart     # Base URL (celtictrekking.com.np) & endpoint paths
    │   │   └── asset_paths.dart       # Image path constants
    │   ├── network/
    │   │   └── api_client.dart        # HTTP GET/POST, headers, timeouts, JSON decoding
    │   ├── state/
    │   │   └── app_session.dart       # Shared user login info & EN/FR language state
    │   └── widgets/
    │       ├── brand_logo.dart        # Reusable Celtic Trekking logo widget
    │       ├── app_bottom_nav.dart    # 5-tab bottom bar
    │       └── trek_card.dart         # Reusable trek card
    └── features/                      # One folder per product feature
        ├── auth/                      # Login, Register & persistent session auth
        │   ├── data/auth_repository.dart
        │   └── presentation/
        │       ├── login_screen.dart
        │       └── register_screen.dart
        ├── landing/                   # Welcome hero & EN/FR switch
        │   └── presentation/
        │       └── landing_screen.dart
        ├── home/                      # Homepage + search + featured hero + treks
        │   ├── data/
        │   │   ├── home_repository.dart
        │   │   └── models/{home_slide,destination_item,trek_item}.dart
        │   └── presentation/
        │       ├── home_screen.dart
        │       └── widgets/{featured_hero_card,destination_card}.dart
        ├── contact/                   # Office info + enquiry form
        │   ├── data/
        │   │   ├── contact_repository.dart
        │   │   └── models/contact_info.dart
        │   └── presentation/contact_screen.dart
        ├── account/                   # "My Celtic" profile, settings & Log out
        │   └── presentation/account_screen.dart
        └── shell/                     # Bottom-navigation tab container
            └── presentation/main_shell.dart
```

### Where Do I Edit Things? (Quick Cheat Sheet)
| What you want to change | Open this file |
|---|---|
| Colors (navy, blue, backgrounds) | `lib/app/theme/app_colors.dart` |
| Font sizes & heading styles | `lib/app/theme/app_text_styles.dart` |
| API domain or endpoint paths | `lib/core/constants/api_constants.dart` |
| Logo sizing / appearance | `lib/core/widgets/brand_logo.dart` |
| Welcome page & Sign-in sheet | `lib/features/landing/presentation/` |
| Homepage layout, hero, search, cards | `lib/features/home/presentation/` |
| Contact info & enquiry form | `lib/features/contact/presentation/contact_screen.dart` |
| Account ("My Celtic") menu items | `lib/features/account/presentation/account_screen.dart` |
| Bottom navigation bar tabs | `lib/core/widgets/app_bottom_nav.dart` & `main_shell.dart` |

---

## 3. Your 6-Step Flutter Learning Path (Using This App)

1. **Step 1 — Dart Basics** (`lib/features/home/data/models/trek_item.dart`):
   Learn `final`, `const`, constructors (`required this.name`), null safety (`String?`, `??`), and `factory TrekItem.fromJson(...)` which turns raw JSON maps from the server into safe Dart objects.
2. **Step 2 — Layout Widgets** (`lib/core/widgets/trek_card.dart`):
   Understand `Container` (box with padding, rounded corners, border), `Column` (vertical stack), `Row` (horizontal strip), `Expanded` (take remaining space), and `Stack` (layer text/badges on top of an image).
3. **Step 3 — `StatelessWidget` vs `StatefulWidget`** (`lib/features/landing/presentation/landing_screen.dart`):
   `BrandLogo` is `StatelessWidget` (fixed display). `LandingScreen` is `StatefulWidget` because tapping `EN / FR` changes state and triggers a rebuild.
4. **Step 4 — Async Data & API Calls** (`lib/core/network/api_client.dart` & `lib/features/home/data/home_repository.dart`):
   Learn `Future<T>`, `async`, `await`, and `try / catch`. Notice how `HomeScreen.initState()` calls `_loadData()`, fetches `/api/v1/home` and `/api/v1/treks` in parallel with `Future.wait(...)`, and falls back gracefully if offline.
5. **Step 5 — Forms & Validation** (`lib/features/contact/presentation/contact_screen.dart`):
   Learn `TextEditingController`, `GlobalKey<FormState>`, `TextFormField(validator: ...)`, and loading spinners while waiting for `POST /api/v1/contact/send`.
6. **Step 6 — Testing & Running** (`test/widget_test.dart`):
   Run `flutter analyze --no-fatal-infos`, `flutter test`, and `flutter run` to see how automated tests verify screen transitions without touching a phone.
