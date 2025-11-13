# EGG Stock - Flutter Mobile Application Development Requirements Document

## Project Overview

### Application Name
**EGG Stock** - Korean Stock RS (Relative Strength) Screener

### Bundle ID
- Android: `com.eggsoft.eggstock`
- iOS: `com.eggsoft.eggstock`

### Project Description
A Flutter mobile application that displays Korean stock market data with RS (Relative Strength) scores based on William O'Neil's methodology. The app helps investors identify stocks with strong price momentum through filtering and analysis features.

---

## Technical Background

### RS (Relative Strength) Score Calculation
Based on **William O'Neil's Investor's Business Daily methodology**:

```
RS Score Formula:
- Q4 (Recent 3 months): 40% weight
- Q3 (3-6 months ago): 20% weight
- Q2 (6-9 months ago): 20% weight
- Q1 (9-12 months ago): 20% weight

RS Raw = (Q1 × 0.2) + (Q2 × 0.2) + (Q3 × 0.2) + (Q4 × 0.4)

RS Score: Percentile rank from 1 (lowest) to 99 (highest)
```

**Important Rule**: Do NOT filter out extreme volatility stocks (>500% return). Include all stocks in RS calculation. Provide flags for users to make their own judgment.

### Data Source
- **Market**: Korean Stock Market (KOSPI, KOSDAQ, KONEX)
- **Total Stocks**: ~2,700 stocks
- **Data Collection**: Python backend using `pykrx` library
- **Update Frequency**: Daily (to be determined by client)

---

## Data Structure

### Stock Model
```json
{
  "ticker": "005930",
  "name": "삼성전자",
  "market": "KOSPI",
  "sector": "통신 및 방송 장비 제조업",
  "industry": "통신 및 방송 장비 제조업",
  
  "price": 76200,
  "change_rate": 1.50,
  
  "rs_score": 87,
  "rank": 85,
  "percentile": 3.2,
  "q1_return": 15.30,
  "q2_return": 8.50,
  "q3_return": 12.20,
  "q4_return": -2.10,
  "total_return_12m": 35.80,
  
  "market_cap": 607354,
  "is_etf": false,
  "is_spac": false,
  "current_volume": 6360384,
  "avg_volume": 5200000,
  "volume_surge": 1.22,
  "avg_trading_value": 5500,
  
  "positive_quarters": 3,
  "recent_momentum": false,
  "momentum_quality": "fair",
  "has_extreme_volatility": false,
  
  "data_days": 245,
  "updated_at": "2024-11-13"
}
```

### Metadata Model
```json
{
  "updated_at": "2024-11-13 15:30:00",
  "total_count": 2681,
  "rs_90_plus": 260,
  "rs_80_plus": 534,
  "rs_70_plus": 808,
  "healthy_rs_90": 183,
  "etf_count": 0,
  "spac_count": 63,
  "volume_surge_2x": 129,
  "kospi_count": 840,
  "kosdaq_count": 1727,
  "has_market_cap": 2681
}
```

---

## Application Architecture

### Tech Stack
- **Framework**: Flutter (latest stable version)
- **State Management**: Riverpod
- **Backend**: Firebase Firestore
- **Architecture Pattern**: MVVM (Model-View-ViewModel)

### Folder Structure
```
lib/
├── main.dart
├── models/
│   ├── stock.dart
│   ├── rs_filter.dart
│   └── rs_metadata.dart
├── services/
│   ├── firebase_service.dart
│   └── filter_service.dart
├── providers/
│   ├── stock_provider.dart
│   ├── filter_provider.dart
│   └── search_provider.dart
├── screens/
│   ├── home/
│   │   ├── home_screen.dart
│   │   └── widgets/
│   ├── search/
│   │   ├── search_screen.dart
│   │   └── widgets/
│   └── detail/
│       ├── detail_screen.dart
│       └── widgets/
├── widgets/
│   ├── loading_indicator.dart
│   ├── error_widget.dart
│   └── empty_state.dart
├── utils/
│   ├── constants.dart
│   ├── formatters.dart
│   └── theme.dart
└── config/
    └── firebase_config.dart
```

---

## Screen Specifications

### 1. Home Screen (메인 화면)

**Purpose**: Display filtered list of stocks sorted by RS score

**Features**:
- Stock list with key information
- Quick filter chips (RS 90+, RS 80+, etc.)
- Pull-to-refresh
- Tap to navigate to detail screen
- Search icon → Navigate to Search Screen
- Filter icon → Open filter dialog

**Stock List Item Display**:
- Stock name (Korean)
- Ticker code
- Market badge (KOSPI/KOSDAQ)
- RS Score (large, prominent)
- Current price
- Change rate (with color: red for positive, blue for negative)
- Q4 return percentage
- Momentum quality indicator

**Default Filter**:
- RS Score: 70-99
- Exclude ETF: true
- Exclude SPAC: true
- Sort: RS Score descending

### 2. Search Screen (검색 화면)

**Purpose**: Search stocks by name or ticker code

**Features**:
- Search input field
- Real-time search results
- Recent searches (optional)
- Search results display same format as Home Screen
- Tap to navigate to detail screen

**Search Logic**:
- Search by stock name (Korean, partial match)
- Search by ticker code (exact or partial match)
- Case-insensitive

### 3. Detail Screen (종목 상세 화면)

**Purpose**: Display comprehensive information about a single stock

**Sections**:

1. **Header**
   - Stock name (large)
   - Ticker code
   - Market badge
   - Current price (large)
   - Change rate with arrow

2. **RS Information Card**
   - RS Score (very prominent, with color gradient)
   - Rank (e.g., "#85 / 2,681")
   - Percentile (e.g., "Top 3.2%")

3. **Quarterly Returns Table**
   ```
   Period          Return      Bar Chart
   Q4 (Recent 3M)  -2.10%     [Visual bar]
   Q3 (3-6M)       12.20%     [Visual bar]
   Q2 (6-9M)       8.50%      [Visual bar]
   Q1 (9-12M)      15.30%     [Visual bar]
   12M Total       35.80%     [Visual bar]
   ```

4. **Company Information Card**
   - Market: KOSPI/KOSDAQ
   - Sector: 통신 및 방송 장비 제조업
   - Market Cap: 607,354억원

5. **Trading Information Card**
   - Average Volume (20D)
   - Volume Surge: 1.22x
   - Average Trading Value: 5,500억원

6. **Momentum Quality Card**
   - Positive Quarters: 3/4
   - Recent Momentum: ✓ / ✗
   - Momentum Quality: Excellent / Good / Fair / Poor
   - Extreme Volatility Warning (if applicable)

---

## Filter Specifications

### Filter Dialog (Bottom Sheet or Full Screen)

**Filter Options**:

1. **RS Score Range**
   - Min: 1-99 (default: 70)
   - Max: 1-99 (default: 99)
   - UI: Dual range slider

2. **Market Capitalization**
   - Min: 0-1000000 (in 억원)
   - Max: 0-1000000 (in 억원)
   - UI: Text input or slider

3. **Exclude Options** (Checkboxes)
   - [ ] Exclude ETF/ETN
   - [ ] Exclude SPAC
   - [ ] Exclude Extreme Volatility

4. **Sector Filter**
   - Dropdown or searchable list
   - Options: 반도체 제조업, 의약품 제조업, etc.
   - "All Sectors" option

5. **Volume Surge**
   - Min: 0-10x
   - UI: Slider
   - "No filter" option

6. **Momentum Quality**
   - [ ] Recent Momentum Only (Q4 > 0)
   - Min Positive Quarters: 0-4
   - UI: Dropdown

7. **Market Selection** (Chips)
   - [ ] KOSPI
   - [ ] KOSDAQ
   - [ ] KONEX

**Filter Actions**:
- Apply Button
- Reset Button
- Cancel Button

### Filter Model (Dart)
```dart
class RSFilter {
  final bool excludeEtf;
  final double? minMarketCap;
  final double? maxMarketCap;
  final int minRsScore;
  final int maxRsScore;
  final String? sector;
  final double? minVolumeSurge;
  final int? minPositiveQuarters;
  final bool onlyRecentMomentum;
  final bool excludeExtremeVolatility;
  final List<String> selectedMarkets; // ['KOSPI', 'KOSDAQ', 'KONEX']
  
  RSFilter({
    this.excludeEtf = true,
    this.minMarketCap,
    this.maxMarketCap,
    this.minRsScore = 70,
    this.maxRsScore = 99,
    this.sector,
    this.minVolumeSurge,
    this.minPositiveQuarters,
    this.onlyRecentMomentum = false,
    this.excludeExtremeVolatility = false,
    this.selectedMarkets = const ['KOSPI', 'KOSDAQ'],
  });
}
```

---

## Firebase Integration

### Firestore Structure

**Collection: `stocks`**
- Document ID: ticker code (e.g., "005930")
- Document fields: All Stock model fields

**Collection: `metadata`**
- Document ID: "rs_scores"
- Document fields: All Metadata model fields

### Firebase Service Requirements

```dart
class FirebaseService {
  // Fetch all stocks (with pagination if needed)
  Future<List<Stock>> fetchAllStocks();
  
  // Fetch single stock by ticker
  Future<Stock?> fetchStock(String ticker);
  
  // Fetch metadata
  Future<Map<String, dynamic>> fetchMetadata();
  
  // Error handling
  // - Implement proper try-catch
  // - Return user-friendly error messages
}
```

### Caching Strategy
- Cache all stocks data locally after first fetch
- Implement pull-to-refresh to update data
- Show cached data while fetching new data
- Cache expiry: 24 hours (configurable)

---

## Development Phases

## Phase 1: Project Setup & Data Models (3-4 days)

### Deliverables
1. **Flutter Project Setup**
   - Create Flutter project with bundle ID `com.eggsoft.eggstock`
   - Setup folder structure as specified
   - Add required dependencies:
     ```yaml
     dependencies:
       flutter_riverpod: ^2.4.0
       firebase_core: ^2.24.0
       cloud_firestore: ^4.13.0
       freezed_annotation: ^2.4.0
       json_annotation: ^4.8.0
     
     dev_dependencies:
       build_runner: ^2.4.0
       freezed: ^2.4.0
       json_serializable: ^6.7.0
     ```

2. **Data Models Implementation**
   - `Stock` model with all fields
   - `RSFilter` model with copyWith method
   - `RSMetadata` model
   - JSON serialization/deserialization
   - Unit tests for models

3. **Firebase Setup**
   - Configure Firebase for Android and iOS
   - Setup Firestore rules (read-only for now)
   - Create `firebase_config.dart`

4. **Theme & Constants**
   - Define app color scheme
   - Create constants file (API endpoints, strings, etc.)
   - Setup app-wide theme

### Acceptance Criteria
- [ ] Project compiles without errors
- [ ] All models have proper fromJson/toJson methods
- [ ] Firebase connection works (test with dummy data)
- [ ] Theme is applied consistently

---

## Phase 2: Firebase Service & State Management (4-5 days)

### Deliverables
1. **Firebase Service**
   - Implement `FirebaseService` class
   - `fetchAllStocks()` method with error handling
   - `fetchStock(ticker)` method
   - `fetchMetadata()` method
   - Connection error handling
   - Loading state management

2. **Filter Service**
   - Implement `FilterService.applyFilter()` static method
   - Implement all filter logic as specified:
     - ETF/SPAC exclusion
     - Market cap range
     - RS score range
     - Sector filtering
     - Volume surge filtering
     - Momentum quality filtering
     - Extreme volatility filtering
     - Market selection (KOSPI/KOSDAQ/KONEX)
   - Search functionality `searchStocks()`
   - Unit tests for filter logic

3. **Riverpod Providers**
   - `firebaseServiceProvider`
   - `allStocksProvider` (FutureProvider)
   - `currentFilterProvider` (StateProvider)
   - `filteredStocksProvider` (Provider with filter applied)
   - `searchQueryProvider` (StateProvider)
   - `searchResultsProvider` (Provider with search results)
   - `metadataProvider` (FutureProvider)

4. **Common Widgets**
   - `LoadingIndicator` widget
   - `ErrorWidget` with retry button
   - `EmptyState` widget

### Acceptance Criteria
- [ ] Can fetch real data from Firebase
- [ ] Filter logic works correctly (write tests)
- [ ] Providers update UI reactively
- [ ] Error states are handled gracefully
- [ ] Loading states are displayed properly

---

## Phase 3: Home & Search Screens (5-6 days)

### Deliverables
1. **Home Screen**
   - AppBar with title, search icon, filter icon
   - Stock list with ListView.builder
   - `StockListItem` widget with all required information:
     - Stock name, ticker
     - Market badge (styled chip)
     - RS score (large, colored by range: 90+: green, 80-89: blue, 70-79: gray)
     - Price with formatting (add comma separators)
     - Change rate with color (red: positive, blue: negative)
     - Q4 return with percentage
     - Momentum quality badge
   - Pull-to-refresh functionality
   - Navigation to Search Screen
   - Navigation to Detail Screen on tap
   - Filter dialog (bottom sheet)
   - Empty state when no results

2. **Filter Dialog**
   - All filter options as specified:
     - RS score range slider
     - Market cap input fields
     - Checkbox toggles (exclude ETF, SPAC, extreme volatility)
     - Sector dropdown/searchable list
     - Volume surge slider
     - Momentum quality options
     - Market selection chips
   - Apply/Reset/Cancel buttons
   - Save filter state in provider
   - Show result count preview

3. **Search Screen**
   - Search input field with auto-focus
   - Real-time search results
   - Search by name (Korean, case-insensitive)
   - Search by ticker code
   - Display results in same format as Home Screen
   - Empty state for no results
   - Back button navigation

4. **Formatters Utility**
   - Number formatting (add commas, K/M/B suffixes)
   - Percentage formatting
   - Date formatting
   - Korean won formatting (억원)

### Acceptance Criteria
- [ ] Home screen displays stock list correctly
- [ ] Filter dialog works and updates list
- [ ] Search returns correct results
- [ ] All formatting looks professional
- [ ] Navigation works smoothly
- [ ] Pull-to-refresh updates data
- [ ] Performance is smooth (60fps) with 2000+ stocks

---

## Phase 4: Detail Screen & Polish (4-5 days)

### Deliverables
1. **Detail Screen**
   - Header section with stock name, ticker, price, change rate
   - RS Information Card:
     - Large RS score with color gradient background
     - Rank display (e.g., "#85 / 2,681")
     - Percentile display (e.g., "Top 3.2%")
   - Quarterly Returns Card:
     - Table with period, return percentage
     - Horizontal bar chart visualization
     - Color coding (green for positive, red for negative)
   - Company Information Card:
     - Market, Sector, Market Cap
     - Clean card layout
   - Trading Information Card:
     - Average Volume, Volume Surge, Trading Value
   - Momentum Quality Card:
     - Positive quarters indicator (e.g., 3/4 with visual)
     - Recent momentum badge (✓ or ✗)
     - Momentum quality badge (Excellent/Good/Fair/Poor with colors)
     - Extreme volatility warning (if applicable, with warning icon)
   - Responsive layout for different screen sizes
   - Loading state while fetching data
   - Error state with retry button
   - Back button with result

2. **Detail Screen Widgets**
   - `RSScoreCard` widget
   - `QuarterReturnTable` widget with bar chart
   - `CompanyInfoCard` widget
   - `TradingInfoCard` widget
   - `MomentumQualityCard` widget

3. **UI Polish**
   - Consistent spacing and padding
   - Professional color scheme
   - Smooth animations (Hero animation for navigation)
   - Loading skeletons
   - Haptic feedback on interactions
   - Dark mode support (optional but recommended)

4. **Performance Optimization**
   - Lazy loading for stock list
   - Image/icon caching
   - Minimize rebuilds with proper Riverpod usage
   - Profile and optimize hot paths

5. **Testing**
   - Widget tests for critical components
   - Integration tests for main user flows
   - Test with sample Firebase data

6. **Documentation**
   - README with setup instructions
   - Code comments for complex logic
   - Firebase setup documentation

### Acceptance Criteria
- [ ] Detail screen displays all information correctly
- [ ] Bar charts are visually appealing
- [ ] UI is polished and professional
- [ ] No performance issues
- [ ] App works on both Android and iOS
- [ ] All tests pass
- [ ] Documentation is complete

---

## Design Guidelines

### Color Scheme
- **RS Score Colors**:
  - 90-99: Green (#4CAF50)
  - 80-89: Blue (#2196F3)
  - 70-79: Gray (#9E9E9E)
  - Below 70: Light Gray (#BDBDBD)

- **Change Rate Colors**:
  - Positive: Red (#F44336) - Korean convention
  - Negative: Blue (#2196F3) - Korean convention

- **Momentum Quality Colors**:
  - Excellent: Green (#4CAF50)
  - Good: Light Green (#8BC34A)
  - Fair: Orange (#FF9800)
  - Poor: Gray (#9E9E9E)

### Typography
- Stock Name: Bold, 16-18sp
- RS Score: Bold, 24-28sp
- Price: Medium, 18-20sp
- Secondary Text: Regular, 14sp

### Spacing
- Card padding: 16dp
- List item padding: 12dp vertical, 16dp horizontal
- Section spacing: 16dp

---

## Data Upload Instructions (For Backend)

The developer should expect data to be uploaded to Firebase Firestore with the following structure:

### Upload Script (Python - Reference)
```python
import json
import firebase_admin
from firebase_admin import credentials, firestore

# Initialize Firebase
cred = credentials.Certificate('serviceAccountKey.json')
firebase_admin.initialize_app(cred)
db = firestore.client()

# Load data
with open('rs_scores_complete.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

# Upload metadata
metadata_ref = db.collection('metadata').document('rs_scores')
metadata_ref.set(data['metadata'])

# Upload stocks (batch)
batch = db.batch()
for i, stock in enumerate(data['stocks']):
    doc_ref = db.collection('stocks').document(stock['ticker'])
    batch.set(doc_ref, stock)
    
    if (i + 1) % 500 == 0:
        batch.commit()
        batch = db.batch()
        print(f'Uploaded {i + 1} stocks')

batch.commit()
print('Upload complete!')
```

### Firestore Indexes Required
```
Collection: stocks
- rs_score (Descending)
- name (Ascending) + rs_score (Descending) [Composite]
- sector (Ascending) + rs_score (Descending) [Composite]
```

---

## Error Handling Requirements

### Network Errors
- Display user-friendly message: "Unable to connect. Please check your internet connection."
- Provide retry button
- Show cached data if available

### Data Errors
- Handle missing fields gracefully with default values
- Log errors for debugging
- Display: "Something went wrong. Please try again."

### Empty States
- No search results: "No stocks found matching '[query]'"
- No filter results: "No stocks match your filter criteria. Try adjusting your filters."
- No data: "Unable to load stock data. Please try again."

---

## Testing Requirements

### Unit Tests
- Model serialization/deserialization
- Filter logic (all conditions)
- Search logic
- Formatters

### Widget Tests
- StockListItem renders correctly
- Filter dialog updates state
- Search results update

### Integration Tests
- Home screen → Detail screen flow
- Search → Detail screen flow
- Filter → Apply → See results flow

### Test Coverage Target
- Minimum 70% code coverage
- 100% coverage for business logic (FilterService)

---

## Performance Requirements

- **Initial Load**: < 3 seconds
- **Filter Application**: < 500ms
- **Search Response**: < 200ms (real-time)
- **Screen Navigation**: Smooth 60fps animations
- **List Scrolling**: 60fps with 2000+ items

---

## Deliverables Summary

### Code
- Complete Flutter application source code
- All screens fully functional
- All features implemented as specified

### Documentation
- README.md with setup instructions
- Firebase configuration guide
- API documentation (if applicable)
- Code comments for complex logic

### Testing
- Unit tests with >70% coverage
- Widget tests for critical components
- Integration tests for main flows
- Test report

### Build
- Debug APK for Android testing
- Release APK (unsigned) for Android
- iOS build instructions (if Mac available)

---

## Timeline Summary

- **Phase 1**: 3-4 days
- **Phase 2**: 4-5 days
- **Phase 3**: 5-6 days
- **Phase 4**: 4-5 days

**Total Estimated Time**: 16-20 days

---

## Important Notes for Developer

1. **RS Score Rule**: Do NOT filter out stocks with extreme volatility during RS calculation. Include ALL stocks. Only provide flags (`has_extreme_volatility`) for user judgment.

2. **Korean Language**: All stock names and sectors are in Korean (UTF-8). Ensure proper encoding.

3. **Number Formatting**: Follow Korean conventions:
   - 1,000,000 = "100만"
   - 100,000,000 = "1억"
   - Use Korean won symbol (₩) or "원"

4. **Color Convention**: In Korean stock market:
   - RED = Positive (price increase)
   - BLUE = Negative (price decrease)

5. **Firebase Costs**: Implement efficient queries to minimize reads. Use caching aggressively.

6. **Offline Support**: App should work with cached data when offline.

7. **Data Update**: Data is expected to be updated daily. Implement a "Last Updated" display using `metadata.updated_at`.

8. **Riverpod Best Practices**: 
   - Use proper provider types (StateProvider, FutureProvider, Provider)
   - Minimize rebuilds with proper selectors
   - Use `ref.watch` in build methods, `ref.read` in callbacks

9. **Code Quality**:
   - Follow Flutter style guide
   - Use meaningful variable names
   - Add comments for complex logic
   - No hardcoded strings (use constants or localization)

10. **Testing**: Write tests as you develop, not at the end.

---

## Questions for Clarification

If you have questions during development, please clarify:

1. Firebase project credentials and configuration
2. App icon and splash screen assets
3. App store listing information (descriptions, screenshots)
4. Additional features or changes to specification
5. Design mockups or style preferences
6. Target minimum Android/iOS versions

---

## Contact & Support

For questions regarding this specification or RS calculation methodology, please contact the project owner.

---

**END OF DOCUMENT**