import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/anime_episode.dart';

class AnimeEpisodeService {
  final supabase = Supabase.instance.client;

  Future<List<AnimeEpisode>> fetchUpcomingEpisodes(String userId) async {
    final data = await supabase
        .from('anime_episodes')
        .select()
        .eq('user_id', userId)
        .gte('air_date', DateTime.now().toIso8601String())
        .order('air_date', ascending: true);
    return (data as List<dynamic>).map((e) => AnimeEpisode.fromMap(e)).toList();
  }

  Future<void> updateWatched(String episodeId, bool watched) async {
    await supabase
        .from('anime_episodes')
        .update({'is_watched': watched})
        .eq('id', episodeId);
  }

  Future<void> updateReminder(String episodeId, bool reminderSet) async {
    await supabase
        .from('anime_episodes')
        .update({'reminder_set': reminderSet})
        .eq('id', episodeId);
  }

  Stream<List<AnimeEpisode>> subscribeToEpisodes(String userId) {
  return supabase
    .from('anime_episodes:user_id=eq.$userId')
    .stream(primaryKey: ['id'])
    .order('air_date', ascending: true)
    .map((data) => data.map((e) => AnimeEpisode.fromMap(e)).toList());
  }
}
