# Book Library App

## Project Overview

**Book Library App** is a personal book library application built with Flutter. Users create
an account, browse a catalog of real books, and save the ones they like to their own
favorites list. Every account keeps its own data, so the app works as a small personal
library for each reader.

The project was built as a university Flutter project.

## Main Features

- **Login and Sign Up** with form validation (name, email format, password length, password confirmation).
- **User accounts with separate personal data.** Each account has a unique id, and favorites are stored per user.
- **Saved session.** The app remembers who was logged in; Logout asks for confirmation and ends the session.
- **Home page** with a *Recommended Books* grid showing each book's cover, title, author and rating (when available).
- **Favorites management.** Add or remove a book with the heart button; the Favorites page lists the current user's favorites.
- **Dynamic statistics.** Home shows **Total Books** (books in the catalog) and **Favorites** (the user's count); the Favorites tab shows a live badge.
- **Real book data** from the Open Library API, with loading, error and Retry states.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter and Dart | UI and application code |
| `go_router` | Navigation and route protection (redirects to Login when nobody is logged in) |
| `flutter_riverpod` | State management (current user, book catalog, user data) |
| `dio` | HTTP requests to the Open Library API |
| `shared_preferences` | Local storage for accounts, session and favorites |

Development only: `flutter_lints` (code analysis) and `shared_preferences_platform_interface` (fake storage in tests).

## Project Structure

```
lib/
  main.dart, router.dart     App start, theme setup, routes and route guard
  screens/                   Login, Sign Up, Home, Favorites pages
  widgets/                   Reusable UI: book card and cover, statistic card, bottom
                             navigation bar, password field, brand logo, error view
  models/                    Book, UserAccount, UserData (favorites)
  services/                  Open Library API (Dio), local auth storage, user data storage
  providers/                 Riverpod providers: auth, book catalog, user data
  theme/app_theme.dart       Colors and text styles
  utils/validators.dart      Form validation rules
assets/images/               Login illustration
test/                        Unit tests (models, validators, accounts and data separation)
```

## How the App Works

1. **Sign Up / Login.** A new user creates an account on Sign Up, then logs in. Login checks both email and password.
2. **Home.** After login the user sees the statistics and the recommended books. Pages other than Login and Sign Up are protected by the router.
3. **Favorites.** Tapping a heart on any book saves it for the current user. The Favorites tab shows those books.
4. **Separate data.** Accounts are stored as a list, and each user's favorites are stored under their own id. When the user changes (login or logout), the app loads that user's data, so one account never sees another's favorites.
5. **Book data.** `BookApiService` sends one request to Open Library (`/search.json`, fiction subject, 30 books). Results become `Book` objects shared by all users, and covers load from Open Library's cover service. If the request fails, the app shows an error message with a Retry button.

# Book Library App

## Project Overview

**Book Library App** is a personal book library application built with Flutter. Users create
an account, browse a catalog of real books, and save the ones they like to their own
favorites list. Every account keeps its own data, so the app works as a small personal
library for each reader.

The project was built as a university Flutter project.

## Main Features

- **Login and Sign Up** with form validation (name, email format, password length, password confirmation).
- **User accounts with separate personal data.** Each account has a unique id, and favorites are stored per user.
- **Saved session.** The app remembers who was logged in; Logout asks for confirmation and ends the session.
- **Home page** with a *Recommended Books* grid showing each book's cover, title, author and rating (when available).
- **Favorites management.** Add or remove a book with the heart button; the Favorites page lists the current user's favorites.
- **Dynamic statistics.** Home shows **Total Books** (books in the catalog) and **Favorites** (the user's count); the Favorites tab shows a live badge.
- **Real book data** from the Open Library API, with loading, error and Retry states.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter and Dart | UI and application code |
| `go_router` | Navigation and route protection (redirects to Login when nobody is logged in) |
| `flutter_riverpod` | State management (current user, book catalog, user data) |
| `dio` | HTTP requests to the Open Library API |
| `shared_preferences` | Local storage for accounts, session and favorites |

Development only: `flutter_lints` (code analysis) and `shared_preferences_platform_interface` (fake storage in tests).

## Project Structure

```
lib/
  main.dart, router.dart     App start, theme setup, routes and route guard
  screens/                   Login, Sign Up, Home, Favorites pages
  widgets/                   Reusable UI: book card and cover, statistic card, bottom
                             navigation bar, password field, brand logo, error view
  models/                    Book, UserAccount, UserData (favorites)
  services/                  Open Library API (Dio), local auth storage, user data storage
  providers/                 Riverpod providers: auth, book catalog, user data
  theme/app_theme.dart       Colors and text styles
  utils/validators.dart      Form validation rules
assets/images/               Login illustration
test/                        Unit tests (models, validators, accounts and data separation)
```

## How the App Works

1. **Sign Up / Login.** A new user creates an account on Sign Up, then logs in. Login checks both email and password.
2. **Home.** After login the user sees the statistics and the recommended books. Pages other than Login and Sign Up are protected by the router.
3. **Favorites.** Tapping a heart on any book saves it for the current user. The Favorites tab shows those books.
4. **Separate data.** Accounts are stored as a list, and each user's favorites are stored under their own id. When the user changes (login or logout), the app loads that user's data, so one account never sees another's favorites.
5. **Book data.** `BookApiService` sends one request to Open Library (`/search.json`, fiction subject, 30 books). Results become `Book` objects shared by all users, and covers load from Open Library's cover service. If the request fails, the app shows an error message with a Retry button.

## Installation and Running

Clone the repository and run the app:

```bash
git clone YOUR_REPOSITORY_URL
cd book_tracker
flutter pub get
flutter run

# 2. Install dependencies
flutter pub get

# 3. Run the app (an internet connection is required for book data)
flutter run

# Optional: analyze and test
flutter analyze
flutter test
```

In `android/app/src/main/AndroidManifest.xml`, set `android:label="Book Library App"`. For
release builds also add `<uses-permission android:name="android.permission.INTERNET"/>`.

## Screenshots

| Login | Sign Up |
|:---:|:---:|
| _Screenshot to be added_ | _Screenshot to be added_ |

| Home | Favorites |
|:---:|:---:|
| _Screenshot to be added_ | _Screenshot to be added_ |

## Future Development

Four additional pages are planned for a later stage. They are **not** part of the current implementation, which includes only Login, Sign Up, Home and Favorites.

## Known Limitations

- Passwords are stored as plain text in local storage. This is an educational local login, not secure.
- The catalog is a single Open Library request (30 books); a saved favorite that is no longer in the results is not shown.

## Screenshots

| Login | Sign Up |
|:---:|:---:|
| _Screenshot to be added_ | _Screenshot to be added_ |

| Home | Favorites |
|:---:|:---:|
| _Screenshot to be added_ | _Screenshot to be added_ |

## Future Development

Four additional pages are planned for a later stage. They are **not** part of the current implementation, which includes only Login, Sign Up, Home and Favorites.

## Known Limitations

- Passwords are stored as plain text in local storage. This is an educational local login, not secure.
- The catalog is a single Open Library request (30 books); a saved favorite that is no longer in the results is not shown.
