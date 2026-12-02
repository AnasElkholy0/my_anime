# MyAnime

MyAnime is a dark, anime-inspired Flutter app backed by the public [Kitsu API](https://kitsu.app/api/edge). It demonstrates resilient JSON parsing, paginated browsing and search, local multi-account sign-in, and account-specific favourites.

## Features

- Login, sign-up, remembered sessions, multiple local accounts, and logout.
- Discover and search anime with Kitsu `filter[text]`, a 20-item page size, and lazy pagination.
- Upcoming filter to inspect entries with missing ratings and artwork.
- Per-account favourites stored as anime IDs and loaded in one bulk Kitsu request.
- Dark responsive layouts, image fallbacks, loading, retry, and empty states.
- Pull-to-refresh and pagination retry behavior.

## Screenshots

Screenshots below were captured from the release APK running on the Android emulator.

| Login | Home | Upcoming fallback |
|---|---|---|
| ![Login screen](screenshots/login.png) | ![Home screen](screenshots/home.png) | ![Upcoming ratings](screenshots/upcoming.png) |

| Missing-poster fallback | Favourites | No search results |
|---|---|---|
| ![Missing-poster fallback](screenshots/upcoming-missing-poster.png) | ![Favourites screen](screenshots/favourites.png) | ![No search results](screenshots/no-results.png) |

The two local accounts have separate lists: the first account shows MASHLE, and the second shows Cowboy Bebop.

| First account | Second account |
|---|---|
| ![First account favourites](screenshots/favourites.png) | ![Second account favourites](screenshots/favourites-second-account.png) |

| Offline error and retry |
|---|
| ![Offline error screen](screenshots/offline-error.png) |

## Technology

- Flutter and Dart
- Dio for HTTP
- GoRouter for route handling and authentication redirects
- SharedPreferences for educational local account/session/favourite storage
- Kitsu JSON:API

The app uses Flutter `setState`, callbacks, GoRouter, and reloads from local storage. It does not use Provider, Riverpod, Bloc, GetX, or another state-management package.

## Project layout

```text
lib/
├── main.dart
├── app/
│   └── app.dart
├── core/api/
│   └── api_client.dart
├── core/errors/
│   └── api_exception.dart
├── models/
│   └── anime.dart
├── pages/
│   ├── login_page.dart
│   ├── home_page.dart
│   └── favourites_page.dart
├── services/
│   ├── anime_service.dart
│   ├── auth_service.dart
│   └── favourites_service.dart
├── widgets/
│   ├── anime_card.dart
│   ├── anime_grid.dart
│   └── app_drawer.dart
└── router.dart
```

Pages own presentation and local UI state. Services handle Kitsu requests and preferences. `ApiClient` is the single place for Dio configuration and network error translation. `Anime.fromJson` converts each JSON:API resource into a safe model.

## Kitsu networking

`lib/core/api/api_client.dart` owns the Kitsu base URL, timeouts, JSON:API headers, and the shared Dio instance. Anime requests ask for only `id`, `canonicalTitle`, `description`, `averageRating`, `posterImage`, and `episodeCount` using `fields[anime]`.

The model reads `canonicalTitle` and treats optional or malformed values safely. Ratings remain strings, episode counts use a numeric type, missing ratings display as `N/A`, missing images show a poster icon, and blank descriptions display `No description`. A malformed record is skipped without failing the remaining items on the page. Kitsu calls its image field `posterImage` (the task brief also calls this `coverImage`).

The client extracts `errors[0].detail` where available. It handles HTTP errors including 400 and 406, connection failures, timeouts, and unexpected response shapes. The verified invalid request `page[limit]=25` returns HTTP 400 and the message `Limit exceeds maximum page size of 20.` The offline state shows a clear message and Retry action.

### Pagination and search

The Home screen requests 20 anime at a time and reads `links.next` to find the next offset. It avoids duplicate requests per search generation and page, shows a footer spinner, supports pull-to-refresh from page one, and keeps a failed later page available for retry. A later-page failure appears in a SnackBar and at the grid footer.

Search sends `filter[text]`, uses `meta.count` for the empty-result state, and preserves the same pagination flow. The verified `naruto` query returned 31 matches, 20 on its first page, and a non-null `links.next`; scrolling therefore continues through the matching result set. When `meta.count` is zero, the app displays `No results for "search query"`. Clearing search restores the full list.

The Upcoming filter requests `filter[status]=upcoming`. A live API check returned 81 items across its pages; null ratings, missing poster URLs, and empty descriptions occurred in the real response. The grid showed `N/A` and poster placeholders without crashing.

### Favourites

Each account stores favourite anime IDs under its own SharedPreferences key. Home hearts update immediately after a toggle. The Favourites page sends a single request with `filter[id]=id1,id2,...` and sparse fields, then renders the returned anime. An empty ID list does not send a request. Removing an item updates the page immediately and persists the change.

## Local authentication note

Sign-up checks for a non-empty username and a password of at least six characters. Multiple accounts can exist on one device, and the app remembers the active username across restarts. GoRouter redirects signed-out users to Login and signed-in users away from Login. Each account has its own favourite list.

This is an educational local-authentication exercise only. Passwords are stored in SharedPreferences and are not protected. Do not use this approach for production authentication or sensitive data.

## Part C: navigation and state answers

Home and Favourites are ordinary GoRouter pages; the app does not use `ShellRoute`. Home logs `Home: initState` when a new instance is created. Home opens Favourites with `context.push`, waits for the route to return, and reloads favourite IDs from storage.

1. **In Test 1, why did Home’s heart update? What did the console show?**

   `context.go("/fav")` replaced the current location, so returning with `context.go("/home")` built Home again. The new Home instance read the updated IDs from SharedPreferences and rendered the empty heart. The console printed `Home: initState` again. The previous Home instance was disposed.

2. **In Test 2, why was the heart still filled? What did the console show?**

   `context.push("/fav")` kept the original Home route underneath Favourites. Removing the ID updated storage and the Favourites page, but the covered Home state did not automatically know about that write. The console did not print `Home: initState` when popping back. Home’s in-memory favourite set was an old copy.

3. **Which screen had the correct favourites in Test 2?**

   Favourites had the correct list because it was updated from the persisted IDs. Home was showing its older in-memory set. The stored IDs were correct; the stale value was only in the still-mounted Home widget.

4. **How was Test 2 fixed with the allowed tools? What was hard or ugly?**

   Home awaits the pushed Favourites route, checks `mounted`, and reloads the current account’s favourite IDs after the pop. The heart then reflects the saved list without a state package. This works for this two-screen flow, but every route that can change favourites needs a careful callback or reload path.

5. **Would this work well if ten screens showed favourites? Why?**

   Not very well. Each screen would need its own callback, return-value, or reload wiring, and missing one path could leave another stale copy. As the number of screens grows, keeping every local copy in sync becomes repetitive and harder to reason about. A shared state solution may be appropriate in a larger app, but this assignment intentionally avoids one.

## Release APK (A6)

The submission APK is [`release/MyAnime-release.apk`](release/MyAnime-release.apk). It was built with `flutter build apk --release`, installed on the Pixel 7 emulator, relaunched after a restart, and observed loading anime from Kitsu. Flutter also leaves its standard build output at `build/app/outputs/flutter-apk/app-release.apk`.

The starter project’s `android/app/src/debug/AndroidManifest.xml` declared `android.permission.INTERNET`, while the main manifest did not. Debug builds merge the debug manifest and therefore had network access; the release build does not use that debug-only declaration. The permission is now in `android/app/src/main/AndroidManifest.xml`, so release builds can access Kitsu too.

## Demonstration recording

The release demo video is [`myanime-demo.mp4`](myanime-demo.mp4) (about 1 minute 59 seconds). It shows the no-results query, Upcoming data with null ratings and missing-poster placeholders, no-internet error and Retry, and account-specific favourite lists.

## Run the app

Requirements: Flutter with Dart 3.13.1 or newer (verified with Flutter 3.47.9) and an Android emulator or device for Android builds.

```bash
flutter pub get
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

The APK output is `build/app/outputs/flutter-apk/app-release.apk`.

## Verification performed

- Kitsu requests for upcoming anime, `page[limit]=25`, search, bulk IDs, and the incorrect `Accept` header were checked against live responses.
- `flutter analyze` completed with no issues.
- `flutter test` passed the null/missing-field model test.
- `flutter build apk --release` succeeded; the APK was installed and launched on the Android emulator and displayed live Kitsu results.
- Offline Retry, search empty state, upcoming fallbacks, account-specific favourites, and screenshots were checked on the emulator.
