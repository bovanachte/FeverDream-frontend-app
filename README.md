# Fever Dream — Frontend
### Team 43 - Triple Byte Collective
Flutter mobile app for monitoring children's fever and health via IoT sensors.

## Features

- **Fever Monitor** — Real-time temperature dashboard with trend indicators for all linked children
- **IoT Sensor Integration** — Bluetooth sensor pairing, placement configuration, and continuous monitoring
- **Manual Temperature Logging** — Record temperatures manually with measurement type, time, and optional notes
- **AI Chatbot** — Conversational assistant for fever-related guidance and symptom questions
- **Push Notifications** — FCM alerts when a child's temperature crosses configurable thresholds
- **Multi-child & Multi-parent** — Link multiple children per account; children can be shared across parent profiles
- **Temperature History** — Interactive chart with selectable time ranges (1 h → 7 d)
- **PDF Reports** — Export a child's health summary as a PDF
- **Customisable Settings** — Alert thresholds, quiet hours, °C/°F toggle, dark/light/system theme, font size
- **Help & Guidance** — Curated articles and expandable FAQs

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart ≥ 3.10) |
| Authentication | Firebase Auth |
| Push notifications | Firebase Cloud Messaging + flutter_local_notifications |
| Backend API | FastAPI (REST) at `https://tbc-fever-dream.com/api/v1` |
| Companion API | FastAPI (REST) at `https://tbc-fever-dream.com/companion/api/v1` |
| Local persistence | shared_preferences |
| Charts | fl_chart |
| PDF export | pdf + printing |

## Getting Started

### Prerequisites

- Flutter SDK — [install guide](https://docs.flutter.dev/get-started/install)
- A connected Android or iOS device / emulator
- Access to the FeverDream backend (see backend repo)

### Setup

```bash
git clone <this-repo>
cd frontend-app
flutter pub get
```

Place your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the appropriate platform directories. These are not committed to the repository.

### Running

```bash
# Debug
flutter run

# Release build (Android)
flutter build apk --release

# Release build (iOS)
flutter build ipa --release
```

### Backend URL

The API base URLs are configured in `lib/api/config.dart`:

```dart
const String kBackendBaseUrl = 'https://tbc-fever-dream.com/api/v1';
const String kCompanionBaseUrl = 'https://tbc-fever-dream.com/companion/api/v1';
```

Change these for local development as needed.

## Project Structure

```
lib/
├── api/                        # HTTP API clients (one class per backend domain)
│   ├── config.dart             # Base URLs, timeout, auth header helper
│   ├── child_api.dart
│   ├── parent_api.dart
│   ├── temperature_api.dart
│   ├── sensor_api.dart
│   ├── event_api.dart
│   ├── settings_api.dart
│   └── chatbot_api.dart
│
├── models/                     # Data models with fromJson/toJson
│   ├── child/                  # Child, ChildEvent, ChildRequest, ChildSummary
│   ├── fever/                  # FeverProfile, LastWeekFever, MedicationEffectiveness
│   ├── parent/                 # ParentProfile, ParentSettings, ParentProfileRequest
│   ├── sensor/                 # Sensor, TemperatureReading, TemperatureRequest, MeasurementType
│   └── chat/                   # ChatMessage, EventType
│
├── pages/                      # Full screens, organised by user flow
│   ├── auth/                   # Login, signup, onboarding, password reset, parent profile creation
│   ├── monitoring/             # Fever monitor dashboard, manual temperature entry, event logging
│   ├── child/                  # Add/edit/link child profiles
│   ├── sensor/                 # Sensor scanning, pairing, placement, detail view
│   ├── parent/                 # Parent profile management
│   ├── chat/                   # AI chatbot screen
│   ├── help/                   # Help articles and FAQs
│   └── settings/               # App-wide settings
│
├── services/
│   └── notification_service.dart  # FCM token lifecycle, foreground/background handlers, quiet hours
│
├── theme/                      # Runtime-switchable theme system
│   ├── app_colors.dart         # Theme extension — use AppColors.of(context) everywhere
│   ├── app_theme.dart          # ThemeData builders (light & dark, Material 3)
│   ├── theme_notifier.dart     # Light/dark/system toggle (persisted)
│   ├── color_palette_notifier.dart
│   ├── temperature_unit_notifier.dart  # °C/°F toggle (persisted)
│   └── font_size_notifier.dart
│
├── utils/
│   ├── child_pdf_report.dart   # PDF health summary generation
│   ├── navigation_utils.dart
│   ├── profile_utils.dart
│   └── time_picker_utils.dart
│
├── widgets/                    # Reusable UI components
│   ├── common/                 # Generic: buttons, fields, chips, cards, rows
│   ├── child/                  # Patient cards, profile sections, child tags
│   ├── fever/                  # Temperature chart, event rows, fever alert dialog
│   └── chat/                   # Message bubbles, suggestion chips
│
├── home.dart                   # 4-tab shell (Fever Monitor, Help, Chatbot, Profile)
└── main.dart                   # App entry point — Firebase init, auth gate, theme wiring
```

## Architecture Notes

**API layer** — Each API class accepts an injectable `http.Client`, making every request testable without network access. Auth tokens are fetched from Firebase and attached automatically via `authHeaders()` in `config.dart`.

**State management** — No external state management library. Global mutable state uses `ValueNotifier` singletons persisted to `SharedPreferences`. The root widget listens to all notifiers via `Listenable.merge` + `AnimatedBuilder`.

**Theme** — All colours flow through `AppColors.of(context)` (a `ThemeExtension`). No hardcoded colour values in widgets.

**Timestamps** — All timestamps from the backend are normalised to UTC before parsing. The `_parseTimestamp` helper in temperature and event models handles the varying formats the backend may send (`Z`, `+00:00`, `+00`, or naive).

## Running Tests

```bash
flutter test
```

Tests live in `test/` and mirror the `lib/` structure:

```
test/
├── api/            # HTTP layer tests using MockHttpClient
├── models/         # fromJson / toJson unit tests
└── helpers/
    └── mock_http.dart  # Shared MockHttpClient and response helpers
```

No Firebase initialisation is required to run tests: `authHeaders()` safely no-ops when Firebase is not available.

## Android Notification Icon

The notification tray icon is `@drawable/ic_stat_device_thermostat`. Source PNGs must be placed in:

```
android/app/src/main/res/
├── drawable-mdpi/ic_stat_device_thermostat.png      (24×24)
├── drawable-hdpi/ic_stat_device_thermostat.png      (36×36)
├── drawable-xhdpi/ic_stat_device_thermostat.png     (48×48)
├── drawable-xxhdpi/ic_stat_device_thermostat.png    (72×72)
└── drawable-xxxhdpi/ic_stat_device_thermostat.png   (96×96)
```

The icon must be a white monochrome PNG on a transparent background.
