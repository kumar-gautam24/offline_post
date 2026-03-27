# Offline Posts

A production-ready, **offline-first** Flutter application that fetches posts from the [JSONPlaceholder](https://jsonplaceholder.typicode.com) API and caches them locally using Hive, so users always have content — even without an internet connection.

---

## ✨ Features

| Feature | Description |
|---|---|
| **Offline-First** | Fetches from the network first; silently falls back to the local Hive cache when offline. |
| **Automatic Recovery** | Listens for connectivity changes and auto-refreshes when the network is restored. |
| **Infinite Scroll Pagination** | Loads posts page-by-page (10 per page) as the user scrolls past 80 % of the list. |
| **Pull-to-Refresh** | Swipe down to force a fresh fetch from the API. |
| **User Filtering** | Horizontal filter chip bar lets users filter posts by `userId`. |
| **Shimmer Loading** | Elegant skeleton placeholders while posts are being loaded. |
| **Hero Animations** | Smooth title transition between the list and detail screens. |
| **Offline Badge & Snackbar** | Visual indicators in the app bar and via snackbar when viewing cached data. |
| **Error Handling** | Full-screen error view with retry button; inline retry for pagination failures. |

---

## 🏗️ Architecture

The project follows **Clean Architecture** with a clear separation of concerns across four layers:

```
lib/
├── app/                        # Application root & DI
│   ├── app.dart                # Root MaterialApp widget
│   └── di/
│       └── injection_container.dart  # GetIt service locator setup
│
├── core/                       # Shared infrastructure
│   ├── constants/              # API URLs, timeouts, cache keys
│   ├── errors/                 # Exception & Failure types
│   ├── network/                # Dio client, NetworkInfo (connectivity)
│   ├── theme/                  # AppColors, AppTextStyles, AppTheme
│   └── utils/                  # Dart & BuildContext extensions
│
├── data/                       # Data layer (repositories & data sources)
│   ├── datasources/
│   │   ├── post_remote_data_source.dart   # Retrofit API client
│   │   └── post_local_data_source.dart    # Hive cache
│   ├── models/
│   │   └── post_model.dart     # Freezed data model (JSON ↔ Entity)
│   └── repositories/
│       └── post_repository_impl.dart      # Offline-first repository
│
├── domain/                     # Domain layer (pure Dart, no Flutter)
│   ├── entities/
│   │   └── post.dart           # Post entity (Equatable)
│   ├── repositories/
│   │   └── post_repository.dart  # Repository contract
│   └── usecases/
│       └── get_posts_usecase.dart  # GetPostsUseCase
│
├── presentation/               # UI layer
│   └── features/posts/
│       ├── bloc/               # PostBloc, Events, State
│       ├── screens/            # PostListScreen, PostDetailScreen
│       └── widgets/            # PostCard, PostShimmer, ErrorView
│
└── main.dart                   # Entry point
```

### Data Flow

```
UI (BLoC event) → UseCase → Repository → Remote DataSource (Dio/Retrofit)
                                       ↘ Local DataSource (Hive) — fallback
```

1. **Online** — Fetches from the remote API, caches the response in Hive, and returns the data.
2. **Offline** — Catches `DioException` / network errors, returns the full Hive cache with `hasReachedMax = true`.
3. **Recovery** — `NetworkInfo` listens to `connectivity_plus` stream (debounced 2s), triggers `RefreshPosts` when back online.

---

## 🛠️ Tech Stack

| Category | Package |
|---|---|
| **State Management** | `flutter_bloc`, `bloc_concurrency` |
| **Networking** | `dio`, `retrofit` |
| **Local Storage** | `hive`, `hive_flutter` |
| **Dependency Injection** | `get_it` |
| **Data Classes** | `freezed`, `json_serializable` |
| **Functional Programming** | `dartz` (Either type for error handling) |
| **Connectivity** | `connectivity_plus`, `rxdart` |
| **UI** | `shimmer`, `google_fonts` (Inter), `cached_network_image` |
| **Value Equality** | `equatable` |
| **Testing** | `mocktail`, `bloc_test` |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `^3.11.3`
- Dart SDK (bundled with Flutter)

### Installation

```bash
# Clone the repo
git clone <repo-url>
cd offline_post

# Install dependencies
flutter pub get

# Run code generation (Freezed, Retrofit, JSON serializable)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

---

## 📁 Key Design Decisions

- **Offline-first repository** — The `PostRepositoryImpl` always attempts a network call first. On any exception, it returns cached data instead of surfacing errors, providing a seamless user experience.
- **Droppable & Restartable event transformers** — `FetchPosts` uses `droppable()` to ignore duplicate scroll events; `RefreshPosts` uses `restartable()` to cancel in-flight refreshes.
- **Debounced connectivity** — Network status changes are debounced by 2 seconds via RxDart to prevent rapid toggling and false positives.
- **Google Fonts offline** — Runtime fetching is disabled (`GoogleFonts.config.allowRuntimeFetching = false`) with fonts bundled as assets to ensure they work offline.
- **Hive keyed storage** — Posts are stored as JSON maps keyed by `post.id`, preventing duplicates across paginated fetches.

---

## 🧪 Testing

```bash
# Run all unit / widget tests
flutter test

# Run with coverage
flutter test --coverage
```

Testing stack includes `mocktail` for mocking and `bloc_test` for BLoC-specific assertions.

---

## 📄 License

This project is for educational / demonstration purposes.
