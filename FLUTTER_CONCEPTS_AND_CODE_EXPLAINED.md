# Flutter Concepts & Code Explained (File-by-File)

This companion guide walks through the actual code written in your **Celtic Trekking** project so you can read any file in `lib/` and understand every keyword.

---

## 1. Entry Point & Root App

### `lib/main.dart`
```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CelticTrekkingApp());
}
```
- `main()` is where Dart starts executing your app.
- `runApp(...)` attaches the root widget (`CelticTrekkingApp`) to the screen.

### `lib/app/app.dart`
- Configures `MaterialApp` (title, Material 3 `ThemeData`, color scheme).
- Uses a `bool _enteredApp` flag:
  - When `false`, renders `LandingScreen`.
  - When the user taps **Explore journeys** or signs in, `setState(() => _enteredApp = true)` switches the screen to `MainShell`.
- `AnnotatedRegion<SystemUiOverlayStyle>` sets Android status bar icon brightness (white icons over the dark Landing photo, dark icons over the light Homepage).

---

## 2. Theme & Core Layer (`lib/app/theme/` & `lib/core/`)

### Design Tokens (`app_colors.dart` & `app_text_styles.dart`)
Instead of repeating `Color(0xFF2456B5)` across 15 files, we define `AppColors.primaryBlue` once. Changing the brand blue in one file updates every button, icon, and link across the entire app.

### Local Assets (`lib/core/constants/asset_paths.dart` & `pubspec.yaml`)
Images inside `assets/images/` only work if `pubspec.yaml` lists `- assets/images/` under `flutter: assets:`. `AssetPaths` keeps string paths in one place (`AssetPaths.logo`, `AssetPaths.heroNepal`) so a typo causes a compile error instead of a broken image at runtime.

### `BrandLogo` (`lib/core/widgets/brand_logo.dart`)
- `BrandLogo.onDark(...)` renders the white-text `AssetPaths.logo` (`assets/images/logo.png`) on the Landing screen's hero photo.
- `BrandLogo.onLight(...)` renders the blue-text `AssetPaths.logoBlue` (`assets/images/logo_blue.png`) directly on the light Homepage header and Sign-in sheet.

### Networking (`api_constants.dart` & `api_client.dart`)
- `ApiConstants.baseUrl` points to `https://celtictrekking.com.np/api/v1`.
- `ApiClient` is a **singleton** (`factory ApiClient() => _instance;`) that attaches standard JSON headers, `Accept-Language: en|fr`, and `Authorization: Bearer <token>` (if signed in).

### App-Wide State (`lib/core/state/app_session.dart`)
- `AppSession` extends `ChangeNotifier` and persists the Bearer `token`, user profile, and `EN`/`FR` locale via `SharedPreferences`.
- On launch, `CelticTrekkingApp` restores the saved token (`restoreFromStorage()`) and validates it against `GET /api/v1/auth/me`.
- When `toggleLocale()` is called, `notifyListeners()` alerts listening widgets (`LandingScreen`, `MainShell`) so UI text and API requests switch between English (`en`) and French (`fr`).

---

## 3. Feature Architecture (`lib/features/`)

Each feature follows a clean two-layer split:
- **`data/`**: Models (`fromJson` parsing directly from API responses) and Repositories (calling `ApiClient`).
- **`presentation/`**: Screens and small sub-widgets that display data, loading indicators, error/retry cards, and handle user taps.

### A. Landing & Auth (`lib/features/landing/` & `lib/features/auth/`)
- **`landing_screen.dart`**: Uses a `Stack` to layer the background hero photo, `BrandLogo.onDark`, `EN / FR` toggle, `SMALL GROUPS · BIG ADVENTURES` pill, and the rounded white card with `Explore journeys` and `Sign in to my account`.
- **`login_screen.dart` ("Welcome back")**: Full-screen sign-in form with `Email address`, `Password` (eye toggle), `Create an account` link, `Continue exploring as a guest`, and `AuthRepository().login(...)`.
- **`register_screen.dart` ("Join the adventure")**: Registration form (`Full name`, `Email address`, `Phone number`, `Password`, `Confirm password`) wired to `POST /api/v1/auth/register`.

### B. Home Feature (`lib/features/home/`)
- **`home_repository.dart`**: Calls `GET /api/v1/home`, `GET /api/v1/destinations`, and `GET /api/v1/treks` strictly from the live API (throwing errors so UI shows a retry prompt when offline instead of fake hardcoded data).
- **`home_screen.dart`**:
  - `RefreshIndicator` enables pull-to-refresh.
  - `ListView` renders the `BrandLogo.onLight` header, swipeable `PageView` of `FeaturedHeroCard` slides, search `TextField` (filtering `_destinations` and `_treks` in memory via `setState`), horizontal `ListView.separated` for destinations (`DestinationCard`), `TrekCard` items, and a Contact banner card.

### C. Shell & Account (`lib/features/shell/` & `lib/features/account/`)
- **`main_shell.dart`**: Uses `IndexedStack` paired with `AppBottomNav` so switching between `Home`, `Treks`, `Places`, `My trips`, and `Account` keeps each tab's scroll position alive.
- **`account_screen.dart`**: Renders the **"My Celtic"** dark navy profile card (`AppSession.userName` / `email`), menu rows (`My enquiries` → `ContactScreen`), and a **Log out** button when signed in that revokes the token via `POST /api/v1/auth/logout` and clears `SharedPreferences`.

### D. Contact Feature (`lib/features/contact/`)
- **`contact_repository.dart`**: Loads office/team info (`GET /api/v1/contact/info`) and sends enquiries (`POST /api/v1/contact/send`).
- **`contact_screen.dart`**: Uses `Form(key: _formKey)` and `TextFormField(validator: ...)` to validate name, email, and message before submitting, displaying an inline green/red status box from `ApiActionResult`.

---

## 4. Essential Dart Syntax Quick Reference

| Syntax | Meaning | Example in this project |
|---|---|---|
| `final` | Assigned once at runtime | `final _repository = HomeRepository();` |
| `const` | Compile-time constant (fast, zero rebuild cost) | `const BrandLogo.onLight(height: 36)` |
| `String?` / `??` | Nullable type / fallback if null | `json['title']?.toString() ?? 'Morocco'` |
| `async` / `await` | Non-blocking asynchronous work | `final info = await _repository.fetchContactInfo();` |
| `if (!mounted) return;` | Prevents `setState` if user already left the screen | Inside `_loadData()` in `home_screen.dart` |
| `=>` | Short one-line function body | `onTap: () => setState(() => _tabIndex = 2)` |
