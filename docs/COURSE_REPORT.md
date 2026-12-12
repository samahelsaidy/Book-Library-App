# Course compliance report

How this was checked: I read the code of the Section 4-9 repositories and searched
them for each concept. I did NOT have Sections 1-3, so anything I could not find in
Sections 4-9 is marked "not verified" instead of guessing a section number.

## A. Concepts from the course

| Concept | Section (verified in repo) | Where in Book Library App |
|---|---|---|
| StatefulWidget, setState, initState/dispose | 4 | `PasswordField`, `login_page`, `signup_page` |
| Disposing controllers | 4, 5 | `login_page`, `signup_page` |
| MaterialApp.router, GoRouter, context.go | 4, 5 | `main.dart`, `router.dart` |
| `redirect` route guard | 5 | `router.dart` |
| Navigator.pop (dialog result) | 4 | logout dialog in `home_page.dart` |
| Form, GlobalKey<FormState>, TextFormField, validators, obscureText | 5 | `login_page`, `signup_page`, `password_field` |
| Keys (`ValueKey`) | 5 | grid items in `home_page`, `favorites_page` |
| SnackBar | 5, 6 | login/sign-up errors, save errors |
| SharedPreferences (`SharedPreferencesAsync`) | 6 | `auth_service`, `user_data_service` |
| Dio, BaseOptions, GET with queryParameters, DioException | 6, 7 | `book_provider.dart`, `book_api_service.dart` |
| Model class with `fromJson` / `toJson` | 6, 7, 9 | `models/` |
| Custom exception (`ApiException`) | 7 | `services/api_exception.dart`, `AuthException` |
| Loading / error / data states, Retry | 7, 9 | `Home`, `Favorites`, `error_view.dart` |
| Image.network | 7 | `BookCover` in `book_card.dart` |
| Layers: model / service / provider / UI | 7, 9 | whole `lib/` |
| ProviderScope, Provider, FutureProvider | 8, 9 | `main.dart`, `book_provider.dart` |
| Notifier / NotifierProvider | 8, 9 | `auth_provider.dart` |
| AsyncNotifier, AsyncValue `.when` | 9 | `user_data_provider.dart`, screens |
| ref.watch, ref.read, ref.invalidate | 8, 9 | providers and screens |
| A provider that watches another provider | 9 (`ChatNotifier` watches `selectedModelProvider`) | `UserDataNotifier.build` watches `authProvider` |
| `ref.mounted` after `await` | 9 | `user_data_provider.dart` |
| Row, Column, Stack, Card, GridView, ListView, Container, Image.asset, ThemeData | seen in repos 6-9 but taught earlier: **not verified** (likely 1-3) | all screens, `app_theme.dart` |

## B. Concepts outside the course (not found in Sections 4-9)

| Concept | Where | Why / simple explanation | Required? |
|---|---|---|---|
| Provider override at start: `overrideWithValue` | `main.dart`, `initialUserProvider` | Lets `main()` pass the saved login to Riverpod before the first screen. | Optional (could be loaded another way) |
| `retry: (count, error) => null` | `booksProvider` | Riverpod 3 retries failed providers by itself. This turns it off so the Retry button shows at once. | Needed for a clean error state |
| `jsonEncode` / `jsonDecode` (dart:convert) | `auth_service`, `user_data_service` | SharedPreferences stores text; we turn lists/maps into JSON text and back. (Section 6 teaches JSON and Map, but I did not find these two functions.) | Essential |
| Unique id from time `DateTime.now().microsecondsSinceEpoch` | `AuthService.register` | Simplest way to get a different id per account. | Essential |
| Plain-text password storage | `UserAccount` | Simplest local approach. **Not secure.** Hashing needs a package outside the course. | Limitation, see README |
| `RegExp` for email format | `utils/validators.dart` | Checks `text@text.text`. | Essential |
| Immutable model + `copyWith`, collection `for`, spread `...` | `models/user_data.dart`, providers | Riverpod needs a NEW object to notice a change. | Essential for Riverpod state |
| Derived `Provider` | `currentUserDataProvider` | A plain (non-async) view of the user's data; computed from another provider. | Essential |
| `PopScope` | `favorites_page.dart` | Android Back goes to Home instead of closing the app. | Optional |
| `CustomScrollView` + Slivers | `home_page.dart` | Lets the whole Home page scroll (stats + grid). | Optional (nicer scrolling) |
| `NavigationBar`, `Badge` | `bottom_nav_bar.dart` | Home/Favorites tabs with favorite count. | Optional |
| Open Library API, covers URL | `book_api_service.dart`, `Book.coverUrl` | The real catalog source. | Essential (requirement) |
| `ProviderContainer`, in-memory storage in tests | `test/` | Tests without a device. | Optional (testing) |
| Generated PNG illustration | `assets/images/login_books.png` | Login image, drawn to follow the reference design. | Optional (decoration) |

## C. Packages

| Package | Purpose | Course? |
|---|---|---|
| flutter_riverpod | State management | Yes (8, 9) |
| go_router | Navigation + guard | Yes (4, 5) |
| dio | HTTP requests | Yes (6, 7, 9) |
| shared_preferences | Local storage | Yes (6) |
| cupertino_icons | Default icon font from `flutter create` | Default |
| flutter_lints | Analyzer rules | Used in the course repos |
| shared_preferences_platform_interface (dev only) | Fake storage for tests | **Independent** |

## D. Learning notes
- **Why `userDataProvider` watches `authProvider`:** the provider's `build()` runs
  again every time the user changes, so it always holds the current user's data.
- **Why the book has no `isFavorite`:** the catalog is shared by everyone; a
  favorite belongs to a user, so it is stored per user as a set of book ids.
- **Why a failed API call shows Retry:** the service turns `DioException` into an
  `ApiException` with a readable message; `.when(error:)` shows it with a Retry
  button that calls `ref.invalidate(booksProvider)`.
- **Why update the UI before saving:** the heart changes instantly; if saving
  fails the old value is restored and a SnackBar is shown.
