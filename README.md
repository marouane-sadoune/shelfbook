# BookShelf

BookShelf is a Flutter application designed for searching, tracking, and managing personal reading lists. It integrates with the Open Library API to provide real-time search results and showcase monthly trending books.

<!-- <p align="center">
  <img src="assets/screenshots/home.png" width="23%" alt="Home Screen" />
  <img src="assets/screenshots/search.png" width="23%" alt="Search Screen" />
  <img src="assets/screenshots/detail.png" width="23%" alt="Detail Screen" />
  <img src="assets/screenshots/readinglist.png" width="23%" alt="Reading List Screen" />
</p> -->

## Features

- Real-time book search powered by the Open Library API with debounce optimization.
- Monthly trending books fetched dynamically.
- Personal reading list management.
- Persistent local storage using `shared_preferences`.
- Email/password authentication with Firebase Authentication.
- Responsive layout with adaptive grid calculations.

## Architecture & Technology Stack

- Flutter
- Dart
- GetX
- Firebase Authentication
- HTTP
- shared_preferences

## Installation

```bash
git clone https://github.com/rsserenay/flutter-book-shelf-app.git
cd flutter-book-shelf-app
flutter pub get
```

Create a Firebase project and enable the **Email/Password** sign-in provider in
Firebase Authentication. Register the Android and iOS app identifiers, then use
the FlutterFire CLI to configure the native platforms:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

For web, provide the Firebase web app values when running the app:

```bash
flutter run -d chrome --dart-define=FIREBASE_API_KEY=your-api-key --dart-define=FIREBASE_APP_ID=your-app-id --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id --dart-define=FIREBASE_PROJECT_ID=your-project-id
```

`FIREBASE_AUTH_DOMAIN` and `FIREBASE_STORAGE_BUCKET` can also be supplied if
needed. These values are available in Firebase console under Project settings >
Your apps.

Run on Android or iOS with:

```bash
flutter run
```

## Development Notes

This project was developed by me as a personal learning project. AI tools were occasionally used to assist with brainstorming, debugging, documentation, and code review. All implementation, architecture decisions, feature integration, and final code were completed and verified by me.

## License

This project is licensed under the MIT License. See the LICENSE file for details.
