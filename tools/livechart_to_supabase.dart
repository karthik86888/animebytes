
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:supabase/supabase.dart';

// Load Supabase credentials from env.json
Future<Map<String, dynamic>> loadEnv() async {
  final file = File('env.json');
  if (!await file.exists()) {
    throw Exception('env.json not found. Please create it in the project root.');
  }
  final content = await file.readAsString();
  return jsonDecode(content) as Map<String, dynamic>;
}

const livechartApiUrl = 'https://www.livechart.me/api/v1/anime';
// Set your Livechart.me API Bearer token here (see API docs or Swagger UI 'Authorize' button)
const livechartBearerToken = 'karthikprem504';


// Removed the getLivechartToken function as it's no longer needed

// Note: The token should be set directly in the livechartBearerToken constant.

Future<List<Map<String, dynamic>>> fetchEpisodesFromLivechart() async {
  final response = await http.get(
    Uri.parse('$livechartApiUrl?limit=100'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $livechartBearerToken',
    },
  );
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final items = data['items'] as List<dynamic>;
    // Map to your Supabase schema
    return items.map((item) => {
      'anime_title': item['romaji_title'] ?? item['english_title'] ?? '',
      'episode_number': item['episode_count'] ?? 0,
      'air_date': item['premiere_date'] ?? '',
      'is_watched': false,
      'user_id': null, // Set to null or a default user if public
      'reminder_set': false,
    }).toList();
  } else {
    throw Exception('Failed to fetch anime from Livechart.me');
  }
}

Future<void> syncEpisodesToSupabase(List<Map<String, dynamic>> episodes, String supabaseUrl, String supabaseKey) async {
  final client = SupabaseClient(supabaseUrl, supabaseKey);
  const batchSize = 25;
  for (var i = 0; i < episodes.length; i += batchSize) {
    final batch = episodes.sublist(i, (i + batchSize).clamp(0, episodes.length));
    try {
      await client.from('anime_episodes').upsert(batch, onConflict: 'anime_title,episode_number,air_date');
      print('Upserted batch ${i ~/ batchSize + 1} (${batch.length} episodes)');
    } catch (e) {
      print('Error upserting batch ${i ~/ batchSize + 1}: $e');
    }
  }
  print('Sync complete!');
}

Future<void> main() async {
  if (livechartBearerToken == 'YOUR_LIVECHART_BEARER_TOKEN') {
    print('Please set your Livechart.me Bearer token in livechart_to_supabase.dart');
    return;
  }
  final env = await loadEnv();
  final supabaseUrl = env['SUPABASE_URL'] as String?;
  final supabaseKey = env['SUPABASE_SERVICE_ROLE_KEY'] as String?;
  if (supabaseUrl == null || supabaseKey == null) {
    print('SUPABASE_URL or SUPABASE_ANON_KEY missing in env.json');
    return;
  }
  final episodes = await fetchEpisodesFromLivechart();
  print('Fetched episodes from Livechart.me:');
  for (final ep in episodes) {
    print(ep);
  }
  await syncEpisodesToSupabase(episodes, supabaseUrl, supabaseKey);
}
