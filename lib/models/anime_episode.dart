import 'package:meta/meta.dart';

class AnimeEpisode {
  final String id;
  final String animeTitle;
  final int episodeNumber;
  final DateTime airDate;
  final bool isWatched;
  final String userId;
  final bool reminderSet;

  AnimeEpisode({
    required this.id,
    required this.animeTitle,
    required this.episodeNumber,
    required this.airDate,
    required this.isWatched,
    required this.userId,
    required this.reminderSet,
  });

  factory AnimeEpisode.fromMap(Map<String, dynamic> map) {
    return AnimeEpisode(
      id: map['id'] as String,
      animeTitle: map['anime_title'] as String,
      episodeNumber: map['episode_number'] as int,
      airDate: DateTime.parse(map['air_date'] as String),
      isWatched: map['is_watched'] as bool,
      userId: map['user_id'] as String,
      reminderSet: map['reminder_set'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'anime_title': animeTitle,
      'episode_number': episodeNumber,
      'air_date': airDate.toIso8601String(),
      'is_watched': isWatched,
      'user_id': userId,
      'reminder_set': reminderSet,
    };
    if (id.isNotEmpty) {
      map['id'] = id;
    }
    return map;
  }

  AnimeEpisode copyWith({
    String? id,
    String? animeTitle,
    int? episodeNumber,
    DateTime? airDate,
    bool? isWatched,
    String? userId,
    bool? reminderSet,
  }) {
    return AnimeEpisode(
      id: id ?? this.id,
      animeTitle: animeTitle ?? this.animeTitle,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      airDate: airDate ?? this.airDate,
      isWatched: isWatched ?? this.isWatched,
      userId: userId ?? this.userId,
      reminderSet: reminderSet ?? this.reminderSet,
    );
  }
}
