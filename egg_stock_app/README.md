# EGG Stock - Korean Stock RS Screener

A Flutter mobile application for screening Korean stocks based on Relative Strength (RS) scores following William O'Neil's methodology.

## Project Information

- **Bundle ID**: `com.eggsoft.eggstock`
- **Platforms**: Android, iOS
- **Framework**: Flutter
- **State Management**: Riverpod
- **Backend**: Firebase Firestore

## Phase 1 - Completed ✓

Phase 1 focuses on project setup, data models, and foundational architecture.

### Deliverables

1. ✓ **Project Setup**
   - Flutter project structure
   - Required dependencies installed
   - Modular folder structure for scalability

2. ✓ **Data Models**
   - `Stock` model with all fields
   - `RSFilter` model with filtering options
   - `RSMetadata` model for aggregate data
   - Freezed annotations for immutability and copyWith
   - JSON serialization support

3. ✓ **Firebase Setup**
   - Firebase configuration for all platforms
   - Firestore initialization and settings
   - Collection references setup

4. ✓ **Theme & UI Foundation**
   - Light and dark theme support
   - Color scheme matching Korean stock conventions
   - Typography system
   - Common UI widgets (Loading, Error, Empty states)

5. ✓ **Utilities**
   - Constants file with app-wide values
   - Formatters for numbers, percentages, Korean won
   - Helper functions for consistent formatting

## Setup Instructions

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Firebase project setup (already configured)

### Installation

1. **Clone and navigate to the project**:
   ```bash
   cd egg_stock_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate code (Freezed and JSON serialization)**:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

   This command generates the following files:
   - `*.freezed.dart` - Freezed generated code for immutable models
   - `*.g.dart` - JSON serialization code

4. **Run the app**:
   ```bash
   flutter run
   ```

### Project Structure

```
lib/
├── main.dart                    # App entry point with Firebase initialization
├── models/                      # Data models
│   ├── stock.dart              # Stock model with RS data
│   ├── rs_filter.dart          # Filter model
│   └── rs_metadata.dart        # Metadata model
├── services/                    # Business logic services (Phase 2)
│   ├── firebase_service.dart   # Firestore data access
│   └── filter_service.dart     # Filtering logic
├── providers/                   # Riverpod providers (Phase 2)
│   ├── stock_provider.dart
│   ├── filter_provider.dart
│   └── search_provider.dart
├── screens/                     # UI screens
│   ├── home/                   # Home screen (Phase 3)
│   ├── search/                 # Search screen (Phase 3)
│   └── detail/                 # Detail screen (Phase 4)
├── widgets/                     # Reusable widgets
│   ├── loading_indicator.dart  # Loading states
│   ├── error_widget.dart       # Error displays
│   └── empty_state.dart        # Empty states
├── utils/                       # Utilities
│   ├── constants.dart          # App constants
│   ├── formatters.dart         # Formatting functions
│   └── theme.dart              # Theme configuration
└── config/                      # Configuration
    └── firebase_config.dart    # Firebase setup
```

## Data Models

### Stock Model

Contains comprehensive stock information including:
- Basic info (ticker, name, market, sector)
- Price data (current price, change rate)
- RS scores (Q1-Q4 returns, total return)
- Trading data (volume, market cap)
- Momentum indicators

Example:
```dart
Stock samsung = Stock(
  ticker: '005930',
  name: '삼성전자',
  market: 'KOSPI',
  rsScore: 87,
  price: 76200,
  changeRate: 1.50,
  // ... other fields
);
```

### RSFilter Model

Flexible filtering options:
- RS score range (min/max)
- Market cap range
- Sector filtering
- Volume surge threshold
- Momentum quality filters
- Market selection (KOSPI/KOSDAQ/KONEX)

Example:
```dart
RSFilter filter = RSFilter(
  minRsScore: 90,
  maxRsScore: 99,
  excludeEtf: true,
  onlyRecentMomentum: true,
);
```

### RSMetadata Model

Aggregate statistics:
- Total stock count
- RS score distribution (90+, 80+, 70+)
- Market counts (KOSPI, KOSDAQ)
- Update timestamp

## Key Features

### Modular Architecture

The codebase is designed for easy expansion:

1. **Separation of Concerns**
   - Models: Data structures
   - Services: Business logic
   - Providers: State management
   - Screens: UI components
   - Widgets: Reusable UI pieces

2. **Code Generation**
   - Freezed for immutable models
   - JSON serialization for Firebase integration
   - Reduces boilerplate

3. **Utilities**
   - Centralized constants
   - Consistent formatting
   - Reusable helper functions

### Korean Market Conventions

Following Korean stock market standards:
- **Red**: Price increase (positive)
- **Blue**: Price decrease (negative)
- **Korean won formatting**: Using 억원 (100 million won) units
- **Korean language**: UI and labels in Korean

### Theme System

- Light and dark theme support
- Consistent color scheme:
  - RS 90+: Green (#4CAF50)
  - RS 80-89: Blue (#2196F3)
  - RS 70-79: Gray (#9E9E9E)
- Typography following Material Design guidelines
- Responsive to system theme

## Firebase Configuration

The app is configured to use Firebase Firestore with:

- **Project ID**: `eggstock-7e57f`
- **Collections**:
  - `stocks`: Individual stock data (document ID = ticker)
  - `metadata`: Aggregate statistics (document ID = 'rs_scores')

### Firestore Structure

```
stocks/
├── 005930/          (Samsung Electronics)
│   ├── ticker: "005930"
│   ├── name: "삼성전자"
│   ├── rsScore: 87
│   └── ... other fields
└── ...

metadata/
└── rs_scores/
    ├── updatedAt: "2024-11-13 15:30:00"
    ├── totalCount: 2681
    └── ... other stats
```

## Next Steps (Phase 2)

Phase 2 will implement:
- [ ] Firebase service for data fetching
- [ ] Filter service for applying filters
- [ ] Riverpod providers for state management
- [ ] Unit tests for business logic
- [ ] Error handling and loading states

## Development Guidelines

### Code Quality

- Use meaningful variable names
- Add comments for complex logic
- Follow Dart style guide
- Keep functions small and focused
- Write tests for business logic

### Best Practices

- Use `const` constructors where possible
- Leverage Freezed for immutability
- Keep widgets small and composable
- Use Riverpod providers for state
- Handle errors gracefully

### Git Workflow

- Create feature branches
- Write descriptive commit messages
- Test before committing
- Keep commits focused and atomic

## Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/models/stock_test.dart
```

### Test Coverage

Target: 70% minimum code coverage
- 100% coverage for models
- 100% coverage for business logic (FilterService)
- Widget tests for critical UI components

## Build Commands

### Development Build

```bash
# Android
flutter build apk --debug

# iOS (requires Mac)
flutter build ios --debug
```

### Release Build

```bash
# Android
flutter build apk --release

# iOS (requires Mac)
flutter build ios --release
```

## Troubleshooting

### Common Issues

1. **Code generation fails**:
   ```bash
   flutter clean
   flutter pub get
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

2. **Firebase not working**:
   - Check `firebase_options.dart` exists
   - Verify Firebase project setup
   - Ensure google-services.json (Android) and GoogleService-Info.plist (iOS) are in place

3. **Theme not applying**:
   - Hot restart the app (not hot reload)
   - Check theme is imported in main.dart

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Firebase for Flutter](https://firebase.flutter.dev/)
- [Freezed Package](https://pub.dev/packages/freezed)

## License

Private project for EGG Stock application.

## Contact

For questions or issues, please contact the project maintainer.

---

**Phase 1 Status**: ✓ Completed
**Last Updated**: 2025-01-13
