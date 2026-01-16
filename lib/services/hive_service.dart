import 'package:hive/hive.dart';
import '../models/anime.dart';
import 'package:flutter/foundation.dart';

class HiveService {
  static const String _favoritesBoxName = 'favorites';

  static Future<void> initHive() async {
    try {
      Hive.registerAdapter(AnimeAdapter());

      await Hive.openBox<Anime>(_favoritesBoxName);

      debugPrint('Hive initialized successfully');
    } catch (e) {
      debugPrint('Error initializing Hive: $e');
      throw Exception('Failed to initialize Hive: $e');
    }
  }

  /// Get favorites box
  static Box<Anime> getFavoritesBox() {
    return Hive.box<Anime>(_favoritesBoxName);
  }

  /// Add anime ke favorites
  static Future<void> addFavorite(Anime anime) async {
    try {
      final box = getFavoritesBox();
      await box.put(anime.malId, anime);
      debugPrint('Added ${anime.title} to favorites');
    } catch (e) {
      debugPrint('Error adding favorite: $e');
      throw Exception('Error adding favorite: $e');
    }
  }

  /// Remove anime dari favorites
  static Future<void> removeFavorite(int malId) async {
    try {
      final box = getFavoritesBox();
      await box.delete(malId);
      debugPrint('Removed anime from favorites');
    } catch (e) {
      debugPrint('Error removing favorite: $e');
      throw Exception('Error removing favorite: $e');
    }
  }

  /// Get semua favorites
  static List<Anime> getAllFavorites() {
    try {
      final box = getFavoritesBox();
      return box.values.toList();
    } catch (e) {
      debugPrint('❌ Error getting favorites: $e');
      return [];
    }
  }

  /// Check apakah anime sudah di favorites
  static bool isFavorite(int malId) {
    try {
      final box = getFavoritesBox();
      return box.containsKey(malId);
    } catch (e) {
      debugPrint('Error checking favorite: $e');
      return false;
    }
  }

  /// Clear semua favorites
  static Future<void> clearAllFavorites() async {
    try {
      final box = getFavoritesBox();
      await box.clear();
      debugPrint('All favorites cleared');
    } catch (e) {
      debugPrint('Error clearing favorites: $e');
      throw Exception('Error clearing favorites: $e');
    }
  }

  /// Close Hive 
  static Future<void> closeHive() async {
    try {
      await Hive.close();
      debugPrint('Hive closed');
    } catch (e) {
      debugPrint('Error closing Hive: $e');
    }
  }
}
