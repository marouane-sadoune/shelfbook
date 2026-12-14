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
- Responsive layout with adaptive grid calculations.

## Architecture & Technology Stack

- Flutter
- Dart
- GetX
- HTTP
- shared_preferences

## Installation

```bash
git clone https://github.com/rsserenay/flutter-book-shelf-app.git
cd flutter-book-shelf-app
flutter pub get
flutter run
```

## Development Notes

This project was developed by me as a personal learning project. AI tools were occasionally used to assist with brainstorming, debugging, documentation, and code review. All implementation, architecture decisions, feature integration, and final code were completed and verified by me.

## License

This project is licensed under the MIT License. See the LICENSE file for details.
