import 'package:hive/hive.dart';

part 'anime.g.dart';

@HiveType(typeId: 0)
class Anime extends HiveObject {
  @HiveField(0)
  final int malId;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final int? episodes;

  @HiveField(4)
  final double score;

  @HiveField(5)
  final int rank;

  @HiveField(6)
  final String? imageUrl;

  Anime({
    required this.malId,
    required this.title,
    required this.type,
    this.episodes,
    required this.score,
    required this.rank,
    this.imageUrl,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      malId: json['mal_id'] ?? 0,
      title: json['title'] ?? 'Unknown',
      type: json['type'] ?? 'N/A',
      episodes: json['episodes'],
      score: (json['score'] ?? 0.0).toDouble(),
      rank: json['rank'] ?? 0,
      imageUrl: json['images']?['jpg']?['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mal_id': malId,
      'title': title,
      'type': type,
      'episodes': episodes,
      'score': score,
      'rank': rank,
      'imageUrl': imageUrl,
    };
  }
}
