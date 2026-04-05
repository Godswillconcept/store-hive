import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import '../models/product.dart';
import '../services/api/product_api_service.dart';

enum SortOrder {
  relevance,
  priceLowToHigh,
  priceHighToLow,
  rating,
  newest,
}

class SearchNotifier extends ChangeNotifier {
  // Search results
  List<Product> searchResults = [];
  List<Product> filteredResults = [];

  // Search state
  bool isLoading = false;
  bool isListening = false;
  String? error;
  String searchQuery = '';

  // Search history
  List<String> searchHistory = [];

  // Filters
  int? categoryIdFilter;
  double? minPriceFilter;
  double? maxPriceFilter;
  double? minRatingFilter;
  SortOrder sortOrder = SortOrder.relevance;

  // Debounce timer
  Timer? _debounceTimer;

  // Speech to text
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechInitialized = false;

  // Initialize speech to text
  Future<bool> initSpeech() async {
    if (_speechInitialized) return true;

    try {
      // Request microphone permission
      var status = await Permission.microphone.request();
      if (!status.isGranted) {
        error = 'Microphone permission denied';
        notifyListeners();
        return false;
      }

      _speechInitialized = await _speech.initialize(
        onError: (error) {
          this.error = 'Speech recognition error: $error';
          isListening = false;
          notifyListeners();
        },
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening = false;
            notifyListeners();
          }
        },
      );
      return _speechInitialized;
    } catch (e) {
      error = 'Failed to initialize speech recognition: $e';
      notifyListeners();
      return false;
    }
  }

  // Text search with debouncing
  void onSearchChanged(String query) {
    searchQuery = query;

    // Cancel previous timer
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      searchResults = [];
      filteredResults = [];
      notifyListeners();
      return;
    }

    // Debounce search
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      search(query);
    });
  }

  // Immediate search using API Service
  Future<void> search(String query) async {
    if (query.isEmpty) return;

    isLoading = true;
    error = null;
    searchQuery = query;
    notifyListeners();

    try {
      final response = await ProductApiService.searchProducts(query);

      if (response.success && response.data != null) {
        searchResults = response.data!;
      } else {
        searchResults = [];
        error = response.error;
      }

      // Apply filters to results
      _applyFilters();

      // Add to search history
      _addToHistory(query);
    } catch (e) {
      error = 'Search failed: $e';
      searchResults = [];
      filteredResults = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Voice search
  Future<void> startVoiceSearch() async {
    if (!await initSpeech()) return;

    if (!_speechInitialized) {
      error = 'Speech recognition not available';
      notifyListeners();
      return;
    }

    isListening = true;
    error = null;
    notifyListeners();

    try {
      await _speech.listen(
        onResult: (result) {
          final text = result.recognizedWords;
          if (text.isNotEmpty) {
            searchQuery = text;
            if (result.finalResult) {
              isListening = false;
              search(text);
            } else {
              notifyListeners();
            }
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US',
        onSoundLevelChange: (_) {},
        cancelOnError: true,
        listenMode: stt.ListenMode.search,
      );
    } catch (e) {
      isListening = false;
      error = 'Voice search failed: $e';
      notifyListeners();
    }
  }

  // Stop voice search
  Future<void> stopVoiceSearch() async {
    if (isListening) {
      await _speech.stop();
      isListening = false;
      notifyListeners();
    }
  }

  // Clear search
  void clearSearch() {
    _debounceTimer?.cancel();
    searchQuery = '';
    searchResults = [];
    filteredResults = [];
    error = null;
    notifyListeners();
  }

  // Add to search history
  void _addToHistory(String query) {
    if (query.isEmpty) return;

    // Remove if already exists (move to top)
    searchHistory.remove(query);

    // Add to beginning
    searchHistory.insert(0, query);

    // Keep only last 10 searches
    if (searchHistory.length > 10) {
      searchHistory = searchHistory.sublist(0, 10);
    }

    notifyListeners();
  }

  // Remove from history
  void removeFromHistory(String query) {
    searchHistory.remove(query);
    notifyListeners();
  }

  // Clear history
  void clearHistory() {
    searchHistory = [];
    notifyListeners();
  }

  // Set category filter
  void setCategoryFilter(int? categoryId) {
    categoryIdFilter = categoryId;
    _applyFilters();
    notifyListeners();
  }

  // Set price range filter
  void setPriceRange(double? min, double? max) {
    minPriceFilter = min;
    maxPriceFilter = max;
    _applyFilters();
    notifyListeners();
  }

  // Set minimum rating filter
  void setMinRating(double? rating) {
    minRatingFilter = rating;
    _applyFilters();
    notifyListeners();
  }

  // Set sort order
  void setSortOrder(SortOrder order) {
    sortOrder = order;
    _applyFilters();
    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    categoryIdFilter = null;
    minPriceFilter = null;
    maxPriceFilter = null;
    minRatingFilter = null;
    sortOrder = SortOrder.relevance;
    _applyFilters();
    notifyListeners();
  }

  // Apply filters and sorting
  void _applyFilters() {
    filteredResults = List.from(searchResults);

    // Category filter
    if (categoryIdFilter != null) {
      filteredResults = filteredResults
          .where((p) => p.categoryId == categoryIdFilter)
          .toList();
    }

    // Price filter
    if (minPriceFilter != null) {
      filteredResults = filteredResults.where((p) {
        final price = double.tryParse(p.price) ?? 0;
        return price >= minPriceFilter!;
      }).toList();
    }

    if (maxPriceFilter != null) {
      filteredResults = filteredResults.where((p) {
        final price = double.tryParse(p.price) ?? 0;
        return price <= maxPriceFilter!;
      }).toList();
    }

    // Rating filter
    if (minRatingFilter != null) {
      filteredResults = filteredResults.where((p) {
        final rating = p.rating ?? 0;
        return rating >= minRatingFilter!;
      }).toList();
    }

    // Sorting
    switch (sortOrder) {
      case SortOrder.priceLowToHigh:
        filteredResults.sort((a, b) {
          final priceA = double.tryParse(a.price) ?? 0;
          final priceB = double.tryParse(b.price) ?? 0;
          return priceA.compareTo(priceB);
        });
        break;
      case SortOrder.priceHighToLow:
        filteredResults.sort((a, b) {
          final priceA = double.tryParse(a.price) ?? 0;
          final priceB = double.tryParse(b.price) ?? 0;
          return priceB.compareTo(priceA);
        });
        break;
      case SortOrder.rating:
        filteredResults.sort((a, b) {
          final ratingA = a.rating ?? 0;
          final ratingB = b.rating ?? 0;
          return ratingB.compareTo(ratingA);
        });
        break;
      case SortOrder.newest:
        // Assuming id is sequential, higher = newer
        filteredResults.sort((a, b) {
          final idA = a.id ?? 0;
          final idB = b.id ?? 0;
          return idB.compareTo(idA);
        });
        break;
      case SortOrder.relevance:
        // Keep original order from API
        break;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _speech.cancel();
    super.dispose();
  }
}
