import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'services/hive_service.dart';
import 'controllers/anime_controller.dart';
import 'widgets/anime_card.dart';
import 'screens/search_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.initHive();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Motion Anime List',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _searchController;
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AnimeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Motion Anime List'),
        elevation: 0,
        actions: [
          // Favorites button
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Get.to(
                () => FavoritesScreen(controller: controller),
                transition: Transition.rightToLeft,
                duration: const Duration(milliseconds: 400),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main list
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${controller.errorMessage.value}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => controller.fetchTopAnime(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final animes = controller.animeList;

            if (animes.isEmpty) {
              return const Center(child: Text('No anime found'));
            }

            return GridView.builder(
              padding: const EdgeInsets.only(
                top: 80,
                bottom: 16,
                left: 0,
                right: 0,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 16 / 9,
              ),
              itemCount: animes.length,
              itemBuilder: (context, index) {
                final anime = animes[index];

                return AnimeCard(
                  anime: anime,
                  isFavorite: controller.isFavorite(anime.malId),
                  onFavoriteTap: () {
                    if (controller.isFavorite(anime.malId)) {
                      controller.removeFavorite(anime.malId);
                    } else {
                      controller.addFavorite(anime);
                    }
                  },
                );
              },
            );
          }),

          // Search Box
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search anime...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                      onChanged: (query) {
                        setState(() {}); // Update UI

                        // === DEBUG ===
                        debugPrint('Search query: $query');
                      },
                      onSubmitted: (query) {
                        if (query.isNotEmpty) {
                          controller.searchAnime(query);

                          Get.to(
                            () => SearchScreen(
                              controller: controller,
                              initialQuery: query,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        controller.clearSearch();
                        setState(() {});
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  final AnimeController controller;

  const FavoritesScreen({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: Obx(() {
        final favorites = controller.favorites;

        if (favorites.isEmpty) {
          return const Center(child: Text('No favorites yet'));
        }

        return GridView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 1,
            childAspectRatio: 16 / 9,
          ),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final anime = favorites[index];

            return AnimeCard(
              anime: anime,
              isFavorite: true,
              onFavoriteTap: () {
                controller.removeFavorite(anime.malId);
              },
            );
          },
        );
      }),
    );
  }
}
