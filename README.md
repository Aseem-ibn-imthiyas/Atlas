
# 🌍 Atlas – Travel Planner & Destination Discovery App

### Discover Destinations. Plan Journeys. Capture Memories.

**Atlas** is a Flutter-based mobile application developed as part of the **CI6330 – Mobile Application Development** module at Kingston University.

The application focuses on the Travel and Tourism domain, providing users with a platform to discover destinations, organize travel plans, manage trip activities, and document their travel experiences through a personal travel journal.

Built using Flutter and Firebase, Atlas incorporates backend integration, CRUD functionality, state management, and offline capabilities to provide a practical and user-friendly travel planning experience.

---

## 📌 Project Information

| Detail | Description |
|---|---|
| Project Name | Atlas |
| Application Type | Travel Planner & Destination Discovery |
| Project Domain | Travel / Tourism |
| Module Code | CI6330 |
| Module Name | Mobile Application Development |
| Assessment | Coursework 2 – Flutter Mobile Application with Backend Integration |
| Academic Year | 2026/2027 |
| University | Kingston University |
| Development Framework | Flutter |
| Programming Language | Dart |
| Backend Platform | Firebase |
| Database | Cloud Firestore |
| Authentication | Firebase Authentication |
| State Management | Riverpod |
| Supported Languages | English and Tamil |
| Version Control | Git & GitHub |

---

## 🎯 Project Overview

Planning a trip involves organizing destinations, travel dates, activities, and personal travel information across different stages of a journey.

Atlas aims to bring these activities together in a single mobile application.

Users can explore destinations, create and manage trips, organize travel itineraries, save places of interest, and maintain a personal journal of their travel experiences.

An important aspect of Atlas is its support for offline functionality. Selected travel management operations remain available when an internet connection is unavailable, with pending Firestore changes synchronized when connectivity is restored.

The application is designed around accessibility, usability, organized travel management, and a consistent mobile user experience.

---

## ✨ Application Features

### 🏠 1. Home Dashboard

- Personalized application dashboard.
- Overview of travel-related information.
- Quick navigation to the main application features.
- Convenient access to trip management and destination discovery.

### 🧭 2. Destination Discovery

- Explore available travel destinations.
- Browse destination information.
- View individual destination details.
- Discover places of interest.

### ✈️ 3. Trip Management

- Create new travel plans.
- View previously created trips.
- Edit existing trip information.
- Delete trips.
- Save and unsave trips.
- Organize trips according to their status.
- View trip details, including destination, travel dates, and descriptions.
- Receive updates through real-time Firestore listeners.

### 🗺️ 4. Trip Itinerary Management

- Organize activities associated with travel plans.
- Add activities to an itinerary.
- View activity information.
- Edit existing activities.
- Manage planned travel activities.

### 📔 5. Travel Journal

- Create personal travel journal entries.
- View recorded experiences.
- Edit existing journal entries.
- Delete journal entries.
- Maintain a record of travel memories.

### 📍 6. Saved Places

- Access saved places of interest.
- Keep track of destinations and locations users want to visit.

### 🔔 7. Notifications

- View application notifications.
- Receive notifications associated with relevant application activities.
- Access notification history.

### ⚙️ 8. Settings & Personalization

- Switch between light and dark themes.
- Change the application language.
- Manage profile information.
- Access application information and policies.
- Manage security and privacy settings.

---

## 🗂️ CRUD Operations

Atlas incorporates Create, Read, Update, and Delete operations for managing application records.

| Operation | Description | Application Functionality |
|---|---|---|
| Create | Add new records | Create trips, journal entries and itinerary activities |
| Read | Retrieve and display records | View trips, destinations, activities and journal entries |
| Update | Modify existing records | Edit trip information, journal entries and activities |
| Delete | Remove existing records | Delete trips, journal entries and other supported records |

These operations allow users to manage their travel information throughout the application.

---

## 🌐 Online & Offline Functionality

Atlas incorporates offline capabilities using Cloud Firestore's offline persistence functionality.

This allows selected application operations to continue when an internet connection is unavailable.

### Offline Capabilities

- Access previously loaded trip information.
- Create trips while offline.
- Edit existing trips while offline.
- Delete trips while offline.
- View locally reflected changes.
- Queue pending Firestore writes for synchronization.

### Online Synchronization

When internet connectivity is restored:

1. Firestore synchronizes pending local changes with the backend.
2. Updated information becomes available through Firestore listeners.
3. The application continues displaying the latest available trip information.
4. Synchronization status can be monitored through the connection status indicator.

### Offline Data Workflow

```text
       User Interaction
              |
              v
       Flutter Application
              |
              v
        Trip Service
              |
              v
       Cloud Firestore
              |
       +------+------+
       |             |
       v             v
   ONLINE          OFFLINE
       |             |
       v             v
   Backend       Local Cache
   Updates       & Pending Writes
       |             |
       |             v
       |       Internet Restored
       |             |
       +-------------+
              |
              v
       Data Synchronization
              |
              v
       Updated Application
```

The offline functionality is implemented for selected data operations. Not every application feature is guaranteed to be available without connectivity.

---

## 🏗️ Application Architecture

Atlas follows a feature-oriented project structure that separates application-level configuration, shared functionality, backend services, and feature-specific user interfaces.

The application uses Riverpod for state management and dedicated service classes for backend operations.

### Architectural Responsibilities

| Layer / Directory | Responsibility |
|---|---|
| `app/` | Application configuration, navigation, themes and localization |
| `core/services/` | Backend communication, authentication and application services |
| `features/` | Feature-specific application functionality and presentation |
| `shared/` | Reusable UI components and widgets |
| `l10n/` | Localization and translation resources |
| `assets/` | Application images and visual resources |

### General Data Flow

```text
       User Interface
              |
              v
       State Management
          (Riverpod)
              |
              v
       Service Layer
              |
              v
       Firebase Services
              |
              v
       Cloud Firestore
              |
              v
       Application Data
              |
              v
       Updated UI
```

This structure supports separation of responsibilities and helps maintain the application as additional features are developed.

---

## 🔥 Backend Integration

Atlas uses Firebase as its backend platform.

### Firebase Authentication

Firebase Authentication provides user authentication functionality.

### Cloud Firestore

Cloud Firestore is used as the application's cloud database for storing and retrieving application records.

The application uses Firebase services through dedicated Dart service classes.

Important service files include:

- `firebase_auth_service.dart`
- `firebase_profile_service.dart`
- `destination_service.dart`
- `trip_service.dart`
- `activity_service.dart`
- `journal_service.dart`
- `notification_service.dart`
- `saved_places_service.dart`
- `sync_status_service.dart`

These services organize backend-related operations and separate data-access responsibilities from the presentation layer.

---

## 🛠️ Technologies & Libraries

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database and real-time data synchronization |
| Riverpod | Application state management |
| Flutter Localization | Application language support |
| Git | Source code version control |
| GitHub | Remote source code repository |
| Android SDK | Android application development and testing |

Additional dependencies are maintained in `pubspec.yaml`.

---

## 🎨 UI/UX Design

Atlas is designed with a focus on simplicity, consistency, and ease of navigation.

### Design Considerations

- User-friendly mobile interfaces.
- Consistent application navigation.
- Reusable custom-developed UI components.
- Appropriate icons and visual elements.
- Light and dark theme support.
- English and Tamil localization.
- Clear information hierarchy.
- Form validation and user feedback.

### Custom Components

Atlas includes reusable components developed specifically for the application, including:

- Animated Navigation Bar.
- Connection Status Badge.

These components help maintain visual consistency and provide reusable functionality across the application.

---

## 🌍 Localization

Atlas currently supports two languages:

| Language | Locale |
|---|---|
| English | `en` |
| Tamil | `ta` |

Localization is implemented using Flutter's internationalization support and ARB translation files.

Relevant files are located in:

```text
lib/
└── l10n/
    ├── app_en.arb
    ├── app_ta.arb
    ├── app_localizations.dart
    ├── app_localizations_en.dart
    └── app_localizations_ta.dart
```

---

## 📂 Project Structure

```text
Atlas/
│
├── android/
│   ├── app/
│   │   └── src/
│   │       ├── debug/
│   │       ├── main/
│   │       │   ├── java/io/flutter/plugins/
│   │       │   ├── kotlin/com/example/atlas/
│   │       │   ├── res/
│   │       │   │   ├── drawable/
│   │       │   │   ├── drawable-v21/
│   │       │   │   ├── mipmap-hdpi/
│   │       │   │   ├── mipmap-mdpi/
│   │       │   │   ├── mipmap-xhdpi/
│   │       │   │   ├── mipmap-xxhdpi/
│   │       │   │   ├── mipmap-xxxhdpi/
│   │       │   │   ├── values/
│   │       │   │   └── values-night/
│   │       │   └── AndroidManifest.xml
│   │       ├── profile/
│   │       └── AndroidManifest.xml
│   ├── gradle/wrapper/
│   ├── app/build.gradle.kts
│   ├── build.gradle.kts
│   ├── google-services.json
│   ├── gradle.properties
│   ├── gradlew
│   ├── gradlew.bat
│   └── settings.gradle.kts
│
├── assets/
│   └── images/
│       ├── atlas_logo.png
│       ├── atlas_onboarding_bg.png
│       ├── Dalada_Maligawa.png
│       ├── Diyaluma_Falls.png
│       ├── Elle.png
│       ├── Galle_Fort.png
│       ├── Horton_Plains.png
│       ├── Journal_Entry.png
│       ├── MessageBox.png
│       ├── Nuwareliya.png
│       ├── Sigiriya.png
│       ├── Unawattuna.png
│       └── Yala_National_Park.png
│
├── firebase-seed/
│   ├── package.json
│   ├── package-lock.json
│   └── seed.js
│
├── lib/
│   ├── app/
│   │   ├── localization/
│   │   │   └── locale_provider.dart
│   │   ├── router/
│   │   │   └── app_router.dart
│   │   ├── theme/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_theme.dart
│   │   │   └── theme_provider.dart
│   │   └── app.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   ├── services/
│   │   │   ├── activity_service.dart
│   │   │   ├── destination_service.dart
│   │   │   ├── firebase_auth_service.dart
│   │   │   ├── firebase_profile_service.dart
│   │   │   ├── journal_service.dart
│   │   │   ├── local_notification_service.dart
│   │   │   ├── local_profile_image_service.dart
│   │   │   ├── notification_service.dart
│   │   │   ├── saved_places_service.dart
│   │   │   ├── sync_status_service.dart
│   │   │   └── trip_service.dart
│   │   └── utils/
│   │
│   ├── features/
│   │   ├── authentication/
│   │   │   ├── presentation/screens/
│   │   │   └── providers/
│   │   ├── explore/presentation/screens/
│   │   ├── home/
│   │   │   ├── data/
│   │   │   ├── presentation/screens/
│   │   │   └── providers/
│   │   ├── journal/
│   │   │   ├── data/
│   │   │   ├── presentation/screens/
│   │   │   └── providers/
│   │   ├── notifications/
│   │   │   ├── data/
│   │   │   └── presentation/screens/
│   │   ├── saved_places/
│   │   │   ├── data/
│   │   │   ├── presentation/screens/
│   │   │   └── providers/
│   │   ├── settings/
│   │   │   ├── data/
│   │   │   ├── presentation/screens/
│   │   │   └── providers/
│   │   ├── trip_itinerary/
│   │   │   ├── data/
│   │   │   └── presentation/screens/
│   │   └── trips/
│   │       └── presentation/screens/
│   │
│   ├── l10n/
│   │   ├── app_en.arb
│   │   ├── app_localizations.dart
│   │   ├── app_localizations_en.dart
│   │   ├── app_localizations_ta.dart
│   │   └── app_ta.arb
│   │
│   ├── shared/widgets/
│   │   ├── animated_navigation_bar.dart
│   │   └── connection_status_badge.dart
│   │
│   ├── firebase_options.dart
│   └── main.dart
│
├── test/
│   └── widget_test.dart
│
├── .gitignore
├── .metadata
├── analysis_options.yaml
├── firebase.json
├── l10n.yaml
├── project-structure.txt
├── pubspec.lock
├── pubspec.yaml
└── README.md
```

---

## 🚀 Installation & Setup

Follow these instructions to run Atlas in your local development environment.

### Prerequisites

Ensure the following tools are installed:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android SDK
- Git
- Firebase project

### 1. Clone the Repository

```bash
git clone https://github.com/Aseem-ibn-imthiyas/Atlas.git
```

### 2. Navigate to the Project

```bash
cd Atlas
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Atlas requires Firebase configuration to connect to its backend.

Install the FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

Configure the application:

```bash
flutterfire configure
```

Select the appropriate Firebase project and configure the required platforms.

Ensure Firebase Authentication and Cloud Firestore are enabled in the Firebase Console.

**Note:** Firebase configuration and security rules must be correctly configured before running the application. Never commit private credentials or service-account keys.

### 5. Generate Localization Files

```bash
flutter gen-l10n
```

### 6. Run the Application

Connect an Android emulator or supported device and execute:

```bash
flutter run
```

---

## 🧪 Testing & Code Analysis

Flutter provides commands for analyzing the source code and executing automated tests.

### Static Code Analysis

```bash
flutter analyze
```

### Run Automated Tests

```bash
flutter test
```

### Offline Functionality Testing

The offline functionality can be evaluated through the following scenarios:

| Test Scenario | Expected Result |
|---|---|
| Open previously loaded trips without internet | Cached trip information remains accessible |
| Create a trip while offline | Trip is locally reflected and queued for synchronization |
| Edit a trip while offline | Updated trip information is locally reflected |
| Delete a trip while offline | Deleted trip is removed from the local trip list |
| Restore internet connectivity | Pending Firestore changes synchronize |
| Restart the application after synchronization | Updated trip information remains available |

These scenarios provide a basis for evaluating offline data handling and synchronization.

---

## 🔐 Security Considerations

Atlas uses Firebase Authentication and Cloud Firestore as part of its backend integration.

The application should be deployed with appropriate Firestore security rules to ensure that:

- Authenticated users can access only their authorized records.
- Users cannot modify another user's private travel information.
- Unauthenticated access is restricted where appropriate.
- Sensitive configuration files and credentials are not exposed in public repositories.

---

## 📦 Building the Release APK

To generate a release APK for Android:

```bash
flutter build apk --release
```

The generated APK is available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Upload the release APK to Google Drive and configure sharing permissions to:

**Anyone with the link – Viewer**

The final download link can be included in the coursework technical report.

---

## 🔗 Repository

**GitHub Repository:**

https://github.com/Aseem-ibn-imthiyas/Atlas

The repository contains the application's source code, project configuration, and development history.

---

## 🎓 Academic Context

This application is developed as an individual coursework submission for:

**Kingston University**

**Module:** CI6330 – Mobile Application Development

**Assessment:** Coursework 2 – Flutter Mobile Application with Backend Integration

**Academic Year:** 2026/2027

The project demonstrates the practical application of Flutter development, backend integration, state management, CRUD functionality, offline data handling, UI/UX design, and software engineering practices.

---

## 👨‍💻 Developer

**Aseem Ibn Imthiyas**

BSc (Hons) Computing Science in Software Engineering

Kingston University

---

## 📜 License

This project was developed for academic purposes as part of the CI6330 Mobile Application Development coursework.

---

<p align="center">

**Atlas – Discover Destinations. Plan Journeys. Capture Memories. 🌍**

</p>
