# E-Commerce Flutter App - Feature Implementation Plan

## Overview
This document outlines the implementation plan for adding search, voice search, reviews, favorites, and product recommendations to the StoreHive e-commerce Flutter application.

## Current Architecture

### Project Structure
```
lib/
├── controllers/      # State management (ChangeNotifier)
├── core/            # API config, utilities
├── models/          # Data models (Hive-compatible)
├── services/        # API request handlers
└── views/           # UI components & pages
```

### Existing Models
- **Product**: `name`, `brand`, `description`, `categoryId`, `price`, `image`, `quantity`
- **Category**: `id`, `name`, `parentId`, `description`, `icon`, `children` (hierarchical)
- **Review**: `id`, `productId`, `userId`, `rating`, `comment`, `reviewDate`, `userName`, `userAvatar`
- **Cart**: Already implemented with Hive persistence via `CartNotifier`

### Existing Dependencies
- `flutter_rating_bar: ^4.0.1` - For star ratings
- `dio: ^5.1.2` - HTTP client
- `hive` + `hive_flutter` - Local storage
- `provider: ^6.0.5` - State management
- `cached_network_image: ^3.4.1` - Image loading

---

## Phase 1: Dependencies & Core Infrastructure

### 1.1 Add Required Dependencies
Update `pubspec.yaml`:

```yaml
dependencies:
  # Existing dependencies...
  
  # NEW: Voice search
  speech_to_text: ^6.6.0
  
  # NEW: Permission handling for microphone
  permission_handler: ^11.3.0
```

Run after adding:
```bash
flutter pub get
```

### 1.2 Android Permissions
Update `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

### 1.3 iOS Permissions
Update `ios/Runner/Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access for voice search</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>This app needs speech recognition for voice search</string>
```

---

## Phase 2: Controllers (State Management)

### 2.1 SearchNotifier
**File**: `lib/controllers/search_notifier.dart`

**Responsibilities**:
- Text search with debouncing
- Voice search integration
- Search history persistence
- Filter state (category, price range, sort)

**Public API**:
```dart
class SearchNotifier extends ChangeNotifier {
  List<Product> searchResults = [];
  List<String> searchHistory = [];
  bool isListening = false;
  String searchQuery = '';
  
  // Search
  Future<void> search(String query);
  Future<void> voiceSearch();
  void clearSearch();
  
  // History
  void addToHistory(String query);
  void clearHistory();
  void removeFromHistory(String query);
  
  // Filters
  void setCategoryFilter(int? categoryId);
  void setPriceRange(double min, double max);
  void setSortOrder(SortOrder order);
}
```

### 2.2 FavoritesNotifier
**File**: `lib/controllers/favorites_notifier.dart`

**Responsibilities**:
- Manage wishlist items
- Persist to Hive
- Check if product is favorited

**Public API**:
```dart
class FavoritesNotifier extends ChangeNotifier {
  List<Product> favoriteProducts = [];
  
  // Actions
  void toggleFavorite(Product product);
  void addToFavorites(Product product);
  void removeFromFavorites(int productId);
  void clearFavorites();
  
  // Queries
  bool isFavorite(int productId);
  
  // Persistence
  Future<void> loadFavorites();
  Future<void> saveFavorites();
}
```

### 2.3 RecommendationsNotifier
**File**: `lib/controllers/recommendations_notifier.dart`

**Responsibilities**:
- Fetch related products by category
- Track viewed products for "recently viewed"
- Compute "you may also like" suggestions

**Public API**:
```dart
class RecommendationsNotifier extends ChangeNotifier {
  List<Product> relatedProducts = [];
  List<Product> recentlyViewed = [];
  List<Product> recommendedForYou = [];
  
  // Load recommendations
  Future<void> loadRelatedProducts(int categoryId, {int limit = 10});
  Future<void> loadRecentlyViewed();
  
  // Track user behavior
  void recordProductView(Product product);
  
  // Clear history
  void clearRecentlyViewed();
}
```

---

## Phase 3: Service Layer Updates

### 3.1 Request Service Enhancements
**File**: `lib/services/request.dart`

Add new endpoints:
```dart
// Search
Future<Response> searchProducts(String query, {Map<String, dynamic>? filters});

// Reviews
Future<Response> getProductReviews(int productId);
Future<Response> addReview(int productId, Map<String, dynamic> reviewData);

// Recommendations
Future<Response> getRecommendations(int productId);
```

---

## Phase 4: UI Components

### 4.1 Search Components

#### SearchBar Widget
**File**: `lib/views/components/search/search_bar.dart`

Features:
- Text input with clear button
- Voice search button (microphone icon)
- Search suggestions dropdown
- Recent searches display
- Debounced search (500ms delay)

**Implementation Notes**:
- Use `speech_to_text` package for voice input
- Integrate with `SearchNotifier`
- Show listening state animation

#### SearchResultsPage
**File**: `lib/views/pages/search_results_page.dart`

Features:
- Grid/list toggle for results
- Filter chips (category, price, rating)
- Sort dropdown (relevance, price low/high, rating)
- Empty state with suggestions
- Loading shimmer

### 4.2 Category Components

#### CategoryFilter
**File**: `lib/views/components/category/category_filter.dart`

Features:
- Horizontal scrollable parent categories
- Expandable subcategory sections
- Multi-select support
- Clear all filters button
- Active filter count badge

#### CategoryDetail (Enhancements)
**File**: `lib/views/components/category/category_detail.dart`

Add:
- Filter bottom sheet
- Sort options
- Product count display
- Subcategory tabs if applicable

### 4.3 Review Components

#### ReviewSection
**File**: `lib/views/components/reviews/review_section.dart`

Features:
- Average rating display (big star rating)
- Rating distribution bars (5★, 4★, 3★, 2★, 1★)
- Review count
- Sort options (newest, highest, lowest)
- Review list with pagination

#### ReviewCard
**File**: `lib/views/components/reviews/review_card.dart`

Features:
- User avatar and name
- Star rating
- Review date (relative: "2 days ago")
- Review text
- Verified purchase badge

#### AddReviewDialog
**File**: `lib/views/components/reviews/add_review_dialog.dart`

Features:
- Interactive star rating input
- Comment text field
- Submit button
- Validation (rating required, min comment length)

### 4.4 Favorites Components

#### FavoriteButton
**File**: `lib/views/components/favorites/favorite_button.dart`

Features:
- Heart icon toggle (outlined/filled)
- Animation on toggle
- Size variants (small for cards, large for detail)
- Snackbar confirmation on add/remove

#### FavoritesPage
**File**: `lib/views/pages/favorites_page.dart`

Features:
- Grid of favorited products
- Swipe to remove (flutter_slidable)
- Empty state illustration
- Move to cart action
- Clear all button

### 4.5 Recommendation Components

#### ProductRecommendations
**File**: `lib/views/components/recommendations/product_recommendations.dart`

Features:
- Horizontal scrollable list
- "Related Products" / "You May Also Like" header
- Product cards (mini version)
- "See All" navigation

#### RecentlyViewedStrip
**File**: `lib/views/components/recommendations/recently_viewed_strip.dart`

Features:
- Horizontal scroll
- Circular thumbnail images
- Product name below image
- "Clear History" option

### 4.6 Product Card Updates
**File**: `lib/views/components/deal/product_card.dart`

Add to existing card:
- Star rating display (bottom left)
- Review count (next to stars)
- Favorite button (top right corner)
- Quick add to cart button

---

## Phase 5: Integration Points

### 5.1 ProductDetailPage Updates
**File**: `lib/views/components/products/product_detail.dart`

Integrate:
- Add `FavoriteButton` to app bar
- Add `ReviewSection` in scrollable content
- Add `ProductRecommendations` at bottom
- Call `recordProductView()` on load

### 5.2 HomePage Updates
**File**: `lib/views/nav-pages/home_page.dart`

Integrate:
- Add `SearchBar` to app bar
- Add `RecentlyViewedStrip` if history exists
- Add `CategoryFilter` as horizontal scroll

### 5.3 Navigation Updates
**File**: `lib/views/start_page.dart`

Add:
- Favorites tab to bottom navigation
- Badge on favorites showing count

### 5.4 Provider Registration
**File**: `lib/main.dart`

Add providers:
```dart
ChangeNotifierProvider(create: (_) => SearchNotifier()),
ChangeNotifierProvider(create: (_) => FavoritesNotifier()..loadFavorites()),
ChangeNotifierProvider(create: (_) => RecommendationsNotifier()),
```

---

## Phase 6: Server API Requirements

### Required Endpoints

#### Search
```
GET /api/products/search?q={query}&category={id}&min_price={n}&max_price={n}&sort={field}&order={asc|desc}
```

#### Reviews
```
GET /api/products/{id}/reviews
POST /api/products/{id}/reviews
DELETE /api/reviews/{id}
```

#### Recommendations
```
GET /api/products/{id}/related
GET /api/recommendations/for-you
```

---

## Implementation Order

### Week 1: Foundation
1. Add dependencies & permissions
2. Create `FavoritesNotifier` + Hive integration
3. Create `FavoriteButton` widget
4. Create `FavoritesPage`

### Week 2: Search
1. Create `SearchNotifier`
2. Implement `SearchBar` with debouncing
3. Integrate `speech_to_text` for voice search
4. Create `SearchResultsPage`

### Week 3: Reviews
1. Add review API endpoints to request service
2. Create `ReviewSection` widget
3. Create `ReviewCard` widget
4. Create `AddReviewDialog`

### Week 4: Recommendations & Polish
1. Create `RecommendationsNotifier`
2. Create `ProductRecommendations` widget
3. Create `RecentlyViewedStrip` widget
4. Update `ProductCard` with rating & favorite
5. Integration testing & bug fixes

---

## Testing Checklist

### Search
- [ ] Text search returns results
- [ ] Debouncing prevents excessive API calls
- [ ] Voice search captures speech correctly
- [ ] Search history persists
- [ ] Filters apply correctly
- [ ] Empty state displays properly

### Favorites
- [ ] Toggle favorite adds/removes product
- [ ] Favorites persist after app restart
- [ ] FavoritesPage displays all favorited items
- [ ] Swipe to remove works
- [ ] Badge count updates in real-time

### Reviews
- [ ] Reviews load for product
- [ ] Average rating calculates correctly
- [ ] Add review validates input
- [ ] New review appears after submission
- [ ] Rating distribution displays correctly

### Recommendations
- [ ] Related products load by category
- [ ] Recently viewed tracks product views
- [ ] Recommendations refresh on product change
- [ ] Horizontal scroll works smoothly

---

## Notes

### Voice Search Considerations
- Handle permission denied gracefully
- Show listening animation feedback
- Support multiple languages if needed
- Fallback to keyboard input

### Performance
- Use `CachedNetworkImage` for all product images
- Debounce search input (500ms)
- Paginate review lists (10 per page)
- Limit recently viewed to 20 items

### UX Guidelines
- Show loading shimmer during searches
- Use micro-animations for favorites toggle
- Display empty states with illustrations
- Provide clear feedback for voice search
