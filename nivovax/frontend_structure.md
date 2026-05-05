# Nivovax Frontend Structure (Flutter)

```
lib/
├── main.dart                     # App entry point
├── app.dart                      # Root widget
│
├── core/                         # Core functionality
│   ├── constants/                # App constants
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart
│   │   ├── app_assets.dart
│   │   └── api_constants.dart
│   │
│   ├── theme/                    # App theme
│   │   ├── app_theme.dart
│   │   ├── light_theme.dart
│   │   ├── dark_theme.dart
│   │   └── text_styles.dart
│   │
│   ├── utils/                    # Utilities
│   │   ├── logger.dart
│   │   validators.dart
│   │   formatters.dart
│   │   └── extensions.dart
│   │
│   ├── network/                  # Network layer
│   │   ├── api_client.dart       # HTTP client
│   │   ├── api_endpoints.dart    # API endpoints
│   │   ├── api_exception.dart    # Exception handling
│   │   └── interceptors.dart     # Request/Response interceptors
│   │
│   └── config/                   # Configuration
│       ├── app_config.dart
│       └── env_config.dart
│
├── data/                         # Data layer
│   ├── models/                   # Data models
│   │   ├── user_model.dart
│   │   ├── book_model.dart
│   │   ├── ai_message_model.dart
│   │   ├── recommendation_model.dart
│   │   └── memory_model.dart
│   │
│   ├── repositories/             # Repository implementations
│   │   ├── auth_repository.dart
│   │   ├── user_repository.dart
│   │   ├── book_repository.dart
│   │   ├── ai_repository.dart
│   │   └── recommendation_repository.dart
│   │
│   └── datasources/              # Data sources
│       ├── remote/               # Remote data sources
│       │   ├── auth_remote_ds.dart
│       │   ├── user_remote_ds.dart
│       │   ├── book_remote_ds.dart
│       │   └── ai_remote_ds.dart
│       │
│       └── local/                # Local data sources
│           ├── auth_local_ds.dart
│           ├── user_local_ds.dart
│           └── cache_local_ds.dart
│
├── domain/                       # Domain layer
│   ├── entities/                 # Domain entities
│   │   ├── user.dart
│   │   ├── book.dart
│   │   ├── ai_message.dart
│   │   └── recommendation.dart
│   │
│   ├── repositories/             # Repository interfaces
│   │   ├── auth_repository.dart
│   │   ├── user_repository.dart
│   │   ├── book_repository.dart
│   │   ├── ai_repository.dart
│   │   └── recommendation_repository.dart
│   │
│   └── usecases/                 # Use cases
│       ├── auth/
│       │   ├── login_usecase.dart
│       │   ├── register_usecase.dart
│       │   └── logout_usecase.dart
│       │
│       ├── user/
│       │   ├── get_profile_usecase.dart
│       │   ├── update_profile_usecase.dart
│       │   └── get_reading_history_usecase.dart
│       │
│       ├── book/
│       │   ├── get_books_usecase.dart
│       │   ├── get_book_detail_usecase.dart
│       │   └── save_book_usecase.dart
│       │
│       ├── ai/
│       │   ├── chat_usecase.dart
│       │   ├── get_recommendations_usecase.dart
│       │   └── analyze_sentiment_usecase.dart
│       │
│       └── memory/
│           ├── save_memory_usecase.dart
│           └── get_memories_usecase.dart
│
├── presentation/                 # Presentation layer
│   ├── providers/                # State management (Riverpod/Provider)
│   │   ├── auth_provider.dart
│   │   ├── user_provider.dart
│   │   ├── book_provider.dart
│   │   ├── ai_provider.dart
│   │   └── recommendation_provider.dart
│   │
│   ├── screens/                  # Screens
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   └── forgot_password_screen.dart
│   │   │
│   │   ├── main/
│   │   │   ├── home_screen.dart
│   │   │   ├── explore_screen.dart
│   │   │   ├── library_screen.dart
│   │   │   └── profile_screen.dart
│   │   │
│   │   ├── book/
│   │   │   ├── book_detail_screen.dart
│   │   │   ├── book_reader_screen.dart
│   │   │   └── book_list_screen.dart
│   │   │
│   │   ├── ai/
│   │   │   ├── chat_screen.dart
│   │   │   ├── recommendations_screen.dart
│   │   │   └── ai_analytics_screen.dart
│   │   │
│   │   └── settings/
│   │       ├── settings_screen.dart
│   │       └── support_screen.dart
│   │
│   ├── widgets/                  # Reusable widgets
│   │   ├── common/
│   │   │   ├── custom_button.dart
│   │   │   ├── custom_textfield.dart
│   │   │   ├── loading_widget.dart
│   │   │   └── error_widget.dart
│   │   │
│   │   ├── book/
│   │   │   ├── book_card.dart
│   │   │   └── book_list_tile.dart
│   │   │
│   │   └── ai/
│   │       ├── chat_bubble.dart
│   │       └── ai_recommendation_card.dart
│   │
│   └── routes/                   # Navigation
│       ├── app_router.dart       # Router configuration
│       └── route_names.dart      # Route constants
│
└── l10n/                         # Internationalization
    ├── app_en.arb
    ├── app_tr.arb
    └── app_localizations.dart
```

## Katman Görevleri

### 1. **core/ (Infrastructure)**
- Constants, theme, utilities
- Network client ve API configuration
- App-wide settings

### 2. **data/ (Data Layer)**
- API calls, local storage
- Repository implementations
- Data transformation

### 3. **domain/ (Business Logic Layer)**
- Business entities
- Repository interfaces
- Use cases (business operations)

### 4. **presentation/ (UI Layer)**
- Screens, widgets
- State management
- Navigation
