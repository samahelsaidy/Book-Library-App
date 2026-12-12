# Book Library App

## Project Overview

**Book Library App** is a personal book library application built with Flutter. Users can create an account, browse a catalog of real books, and save the books they like to their own favorites list. Each account has its own personal data, making the app a small personal library for every reader.

The project was developed as a university Flutter project.

## Main Features

- **Login and Sign Up:** Create an account and log in with form validation, including email format, password length, and password confirmation.
- **Separate User Accounts:** Each account has a unique ID, and every user's favorites are stored separately.
- **Saved Session:** The app remembers the logged-in user. Logout asks for confirmation and ends the current session.
- **Home Page:** Displays a Recommended Books grid with book covers, titles, authors, and ratings when available.
- **Favorites Management:** Users can add or remove books using the heart button. The Favorites page displays the current user's saved books.
- **Dynamic Statistics:** The Home page displays Total Books and Favorites counts. The Favorites tab also shows a live favorites badge.
- **Real Book Data:** Books are fetched from the Open Library API, with loading, error, and retry states.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter and Dart | User interface and application development |
| `go_router` | Navigation and route protection |
| `flutter_riverpod` | State management |
| `dio` | HTTP requests to the Open Library API |
| `shared_preferences` | Local storage for accounts, sessions, and favorites |

Development and testing dependencies include `flutter_lints` and `shared_preferences_platform_interface`.

## Project Structure

```text
lib/
  main.dart
  router.dart
  screens/       Login, Sign Up, Home, and Favorites pages
  widgets/       Reusable UI components
  models/        Book, UserAccount, and UserData models
  services/      API and local storage services
  providers/     Riverpod providers
  theme/         App colors and text styles
  utils/         Form validation helpers

assets/
  images/        Login illustration

test/            Unit tests
```

## How the App Works

1. **Sign Up / Login:** A new user creates an account and then logs in. Login checks both the email and password.
2. **Home:** After logging in, the user can view the recommended books and personal statistics. Protected pages require authentication.
3. **Favorites:** Tapping the heart button saves a book to the current user's favorites. The Favorites page displays those saved books.
4. **Separate User Data:** Each user's favorites are stored using their unique account ID. When users log in or out, the app loads the corresponding data.
5. **Book Data:** The `BookApiService` fetches 30 fiction books from the Open Library API. The results are converted into Book objects, and covers are loaded from Open Library. If the request fails, the app displays an error message and a Retry button.

## Installation and Running

Clone the repository and run the app:

```bash
git clone YOUR_REPOSITORY_URL
cd book_tracker
flutter pub get
flutter run
```

An internet connection is required to load book data from the Open Library API.

To analyze and test the project:

```bash
flutter analyze
flutter test
```

## Screenshots

| Login | Sign Up |
|---|---|
| Screenshot to be added | Screenshot to be added |

| Home | Favorites |
|---|---|
| Screenshot to be added | Screenshot to be added |

## Future Development

Four additional pages are planned for a later stage. They are not included in the current implementation, which consists of Login, Sign Up, Home, and Favorites.

## Known Limitations

- Passwords are stored as plain text in local storage. This is an educational local login system and is not secure for production use.
- The book catalog uses a single Open Library API request that retrieves 30 books. A saved favorite may not appear if its book is no longer included in the fetched results.
