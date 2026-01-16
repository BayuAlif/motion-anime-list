import 'dart:async';
import 'package:get/get.dart';
import '../models/anime.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';
import 'package:flutter/foundation.dart';

class AnimeController extends GetxController {
  final animeList = <Anime>[].obs;
  final favorites = <Anime>[].obs;
  final searchResults = <Anime>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final favoriteIds = <int>{}.obs;
  
  Timer? _searchDebounce;  // ← TAMBAH INI

  @override
  void onInit() {
    super.onInit();
    fetchTopAnime();
    loadFavorites();
    debugPrint('✅ AnimeController initialized');
  }

  /// Fetch top anime dari API
  Future<void> fetchTopAnime({int page = 1}) async {
    try {
      isLoading(true);
      update();
      errorMessage('');

      debugPrint('🔄 Fetching anime...');
      final List<Anime> result = await ApiService.getTopAnime(page: page);

      animeList.assignAll(result);
      debugPrint('✅ Fetched ${result.length} anime');

      isLoading(false);
      update();
    } catch (e) {
      errorMessage('Failed to fetch anime: $e');
      debugPrint('❌ Error: $e');
      isLoading(false);
      update();
    }
  }

  /// Load favorites dari Hive
  void loadFavorites() {
    try {
      final List<Anime> favList = HiveService.getAllFavorites();
      favorites.assignAll(favList);
      
      favoriteIds.clear();
      favoriteIds.addAll(favList.map((a) => a.malId));
      
      update();
      debugPrint('✅ Loaded ${favList.length} favorites');
    } catch (e) {
      debugPrint('❌ Error loading favorites: $e');
    }
  }

  /// Add anime to favorites
  Future<void> addFavorite(Anime anime) async {
    try {
      favoriteIds.add(anime.malId);
      update();

      await HiveService.addFavorite(anime);
      loadFavorites();

      Get.snackbar(
        'Added',
        '${anime.title} added to favorites',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      debugPrint('❤️ Added: ${anime.title}');
    } catch (e) {
      favoriteIds.remove(anime.malId);
      update();
      Get.snackbar('Error', 'Failed to add favorite: $e');
      debugPrint('❌ Error: $e');
    }
  }

  /// Remove anime from favorites
  Future<void> removeFavorite(int malId) async {
    try {
      favoriteIds.remove(malId);
      update();

      await HiveService.removeFavorite(malId);
      loadFavorites();

      Get.snackbar(
        'Removed',
        'Removed from favorites',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      debugPrint('💔 Removed: $malId');
    } catch (e) {
      favoriteIds.add(malId);
      update();
      Get.snackbar('Error', 'Failed to remove favorite: $e');
      debugPrint('❌ Error: $e');
    }
  }

  /// Check apakah anime sudah di favorites
  bool isFavorite(int malId) {
    return favoriteIds.contains(malId);
  }

  /// Search anime
  void searchAnime(String query) {
    _searchDebounce?.cancel();

    if (query.isEmpty) {
      searchResults.clear();
      searchQuery('');
      return;
    }

    isLoading(true);
    update();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        errorMessage('');
        searchQuery(query);

        debugPrint('🔍 Searching for: $query');
        final List<Anime> results = await ApiService.searchAnime(query);
        searchResults.assignAll(results);

        debugPrint('🔍 Found ${results.length} results');
        isLoading(false);
        update();
      } catch (e) {
        errorMessage('Search failed: $e');
        debugPrint('❌ Search error: $e');
        isLoading(false);
        update();
      }
    });
  }

  /// Clear search
  void clearSearch() {
    _searchDebounce?.cancel();  
    searchQuery('');
    searchResults.clear();
    errorMessage('');
  }

  /// Clear all favorites
  Future<void> clearAllFavorites() async {
    try {
      await HiveService.clearAllFavorites();
      favoriteIds.clear();
      loadFavorites();

      Get.snackbar('Cleared', 'All favorites cleared');
      debugPrint('🗑️ All favorites cleared');
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear favorites: $e');
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel(); 
    debugPrint('❌ AnimeController closed');
    super.onClose();
  }
}
