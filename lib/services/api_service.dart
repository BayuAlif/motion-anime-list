import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/anime.dart';

class ApiService {
  // Base URL untuk Jikan API
  static const String _baseUrl = 'https://api.jikan.moe/v4';

  /// Fetch top anime dari API Jikan
  static Future<List<Anime>> getTopAnime({int page = 1}) async {
    try {
      final url = '$_baseUrl/top/anime?page=$page&limit=25';
      
      debugPrint('Fetching from: $url');

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        
        final List<dynamic> data = json['data'] ?? [];

        final animeList = data
            .map((anime) => Anime.fromJson(anime as Map<String, dynamic>))
            .toList();

        debugPrint('✓ Berhasil fetch ${animeList.length} anime');
        return animeList;
      } else {
        throw Exception(
          'Failed to load anime. Status: ${response.statusCode}'
        );
      }
    } catch (e) {
      debugPrint('✗ Error fetching anime: $e');
      throw Exception('Error: $e');
    }
  }

  /// Search anime berdasarkan query
  static Future<List<Anime>> searchAnime(String query) async {
    try {
      if (query.isEmpty) {
        return [];
      }

      final encodedQuery = Uri.encodeComponent(query);
      final url = '$_baseUrl/anime?q=$encodedQuery&limit=25';

      debugPrint('Searching: $url');

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'] ?? [];

        final animeList = data
            .map((anime) => Anime.fromJson(anime as Map<String, dynamic>))
            .toList();

        debugPrint('✓ Found ${animeList.length} anime');
        return animeList;
      } else {
        throw Exception('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('✗ Error searching anime: $e');
      throw Exception('Error: $e');
    }
  }

  /// Get detail anime berdasarkan MAL ID
  static Future<Anime> getAnimeDetail(int malId) async {
    try {
      final url = '$_baseUrl/anime/$malId';
      
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = json['data'] as Map<String, dynamic>;

        return Anime.fromJson(data);
      } else {
        throw Exception('Failed to load detail');
      }
    } catch (e) {
      debugPrint('✗ Error fetching detail: $e');
      throw Exception('Error: $e');
    }
  }
}
