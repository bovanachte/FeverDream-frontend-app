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
| Bluetooth | flutter_blue_plus |
| Backend API | FastAPI (REST) at `https://tbc-fever-dream.com/api/v1` |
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

The API base URL is configured in `lib/config/api_config.dart`:

```dart
const String kBackendBaseUrl = 'https://tbc-fever-dream.com/api/v1';
```

For local development, swap this for your machine's address (see the commented options in that file).

## Project Structure

```
lib/
├── config/         # API base URL and environment config
├── models/         # Data models (Child, Sensor, TemperatureReading, …)
├── pages/          # Full screens (fever monitor, child profile, chatbot, …)
├── services/       # NotificationService (FCM + local notifications)
├── theme/          # ThemeNotifier, TemperatureUnitNotifier, FontSizeNotifier
└── widgets/        # Reusable UI components (PatientCard, TemperatureChart, …)
```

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
