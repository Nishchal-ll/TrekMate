# Celtic Trekking Mobile App

Official Flutter mobile application for **Celtic Trekking Adventure**, built with a clean **Feature-First architecture** and connected live to the Celtic Trekking REST API.

---
![Visuals](https://github.com/Nishchal-ll/TrekMate/blob/main/img.png)

## Features

- **Bilingual Experience (`EN / FR`)**: Switch between English and French from the Landing screen, Home globe icon, or Account Language screen (`LanguageScreen`), persisted locally via `SharedPreferences` and passed to API requests (`Accept-Language` & `locale`).
- **Authentication & Persistent Session**: Sign in, create an account, restore authenticated sessions across restarts (`GET /api/v1/auth/me`), and sign out cleanly from Account settings.
- **Home Discovery**: Auto-sliding hero carousel, destination shortcuts, featured treks, traveller quotes, and disk-cached imagery (`cached_network_image` with URL percent-encoding and fallback loading).
- **Explore Treks & Circuit Details**: Live trek search, destination filtering, fixed-departure filters, and multi-tab detail views:
  - **Overview**: Hero banner, full-screen swipeable gallery, circuit metrics (`Duration`, `Max altitude`, `Difficulty`), and overview summary.
  - **Itinerary**: Numbered day-by-day trail schedule from live circuit timelines.
  - **Route & Altitude**: Custom-drawn schematic waypoint map (`map_waypoints`) and elevation profile area chart (`elevation_profile`).
  - **Photos**: Lead banner image and responsive 2-column trail gallery.
- **Booking Flow & My Trips**: Fixed departure and private date requests (`ChooseDatesScreen`), booking summaries (`BookingSummaryScreen`), upcoming/past bookings list, and cancellation support.
- **Account & Info Portal**: Profile editing, avatar photo upload (`image_picker`), password change, enquiries/messages, public & trekker reviews, agency story, FAQs, and legal notice.

---

## Project Structure

```text
lib/
├── main.dart                  # Application entry point
├── app/
│   ├── app.dart               # Root CelticTrekkingApp & persistent session bootstrap
│   └── theme/                 # AppColors and AppTextStyles design tokens
├── core/
│   ├── constants/             # ApiConstants (URL normalization) & AssetPaths
│   ├── network/               # ApiClient (HTTP, bearer auth, multipart upload)
│   ├── state/                 # AppSession (SharedPreferences persistence & locale state)
│   └── widgets/               # Shared UI widgets (AppButtons, AppNetworkImage, BrandLogo, TrekCard)
└── features/
    ├── landing/               # Welcome hero screen & EN/FR toggle
    ├── auth/                  # Login & Register flows
    ├── home/                  # HomeScreen, DestinationsScreen & cards
    ├── treks/                 # ExploreTreks, SearchFilters & 4-tab TrekDetail
    ├── bookings/              # ChooseDates, BookingSummary & MyTrips
    ├── reviews/               # Public stories & user review submission
    ├── contact/               # Contact form & user enquiries history
    ├── info/                  # Agency info, FAQs & Terms/Legal views
    ├── account/               # Account hub, EditProfile, ChangePassword & LanguageScreen
    └── shell/                 # Bottom navigation shell (MainShell)
```

---

## Getting Started

1. **Install dependencies**
   ```bash
   flutter pub get
   ```
2. **Run the app**
   ```bash
   flutter run
   ```
3. **Run static checks & tests**
   ```bash
   flutter analyze --no-fatal-infos
   flutter test
   ```

---

## Tech Stack

- **Flutter & Dart** (`sdk: ^3.13.3`)
- **HTTP & Caching**: `http`, `cached_network_image`
- **Local Storage & Media**: `shared_preferences`, `image_picker`

---

## Author

- **Nishchal Acharya** - [Portfolio & Projects](https://www.acharyanishchal.com.np)
