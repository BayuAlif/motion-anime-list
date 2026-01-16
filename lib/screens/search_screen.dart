import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/anime_controller.dart';
import '../widgets/anime_card.dart';

class SearchScreen extends StatefulWidget {
  final AnimeController controller;
  final String? initialQuery;

  const SearchScreen({
    Key? key,
    required this.controller,
    this.initialQuery,
  }) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    
    // Jika ada initial query, langsung search
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      widget.controller.searchAnime(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    widget.controller.clearSearch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search anime...',
            hintStyle: TextStyle(color: Colors.black.withValues(alpha: 0.7)),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
          ),
          style: const TextStyle(color: Colors.black),
          onChanged: (query) {
            widget.controller.searchAnime(query);
          },
        ),
        elevation: 0,
      ),
      body: Obx(
        () {
          // Loading
          if (widget.controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error
          if (widget.controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${widget.controller.errorMessage.value}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      widget.controller.searchAnime(_searchController.text);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final results = widget.controller.searchResults;

          // No query
          if (widget.controller.searchQuery.value.isEmpty) {
            return const Center(
              child: Text(
                'Type something to search',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // No results
          if (results.isEmpty) {
            return Center(
              child: Text(
                'No results for "${widget.controller.searchQuery.value}"',
                style: const TextStyle(color: Colors.grey),
              ),
            );
          }

          // Results list
          return GridView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              childAspectRatio: 16 / 9,
            ),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final anime = results[index];

              return AnimeCard(
                anime: anime,
                isFavorite: widget.controller.isFavorite(anime.malId),
                onFavoriteTap: () {
                  if (widget.controller.isFavorite(anime.malId)) {
                    widget.controller.removeFavorite(anime.malId);
                  } else {
                    widget.controller.addFavorite(anime);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

