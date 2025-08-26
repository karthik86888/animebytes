
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:table_calendar/table_calendar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/anime_episode.dart';
import '../../services/anime_episode_service.dart';

class EpisodeCalendarScreen extends StatefulWidget {
  const EpisodeCalendarScreen({Key? key}) : super(key: key);

  @override
  State<EpisodeCalendarScreen> createState() => _EpisodeCalendarScreenState();
}

class _EpisodeCalendarScreenState extends State<EpisodeCalendarScreen> {
  final AnimeEpisodeService _service = AnimeEpisodeService();
  String? _userId;
  bool _emailConfirmed = false;
  Map<DateTime, List<AnimeEpisode>> _episodesByDate = {};
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String _searchQuery = '';
  bool _showOnlyUnwatched = false;

  @override
  void initState() {
    super.initState();
    _getUserId();
  }

  Future<void> _getUserId() async {
    final user = Supabase.instance.client.auth.currentUser;
    setState(() {
      _userId = user?.id;
      _emailConfirmed = user?.emailConfirmedAt != null;
    });
    if (_userId != null && _emailConfirmed) {
      _fetchEpisodes();
    }
  }

  Future<void> _fetchEpisodes() async {
    final episodes = await _service.fetchUpcomingEpisodes(_userId!);
    final byDate = <DateTime, List<AnimeEpisode>>{};
    for (final ep in episodes) {
      final date = DateTime(ep.airDate.year, ep.airDate.month, ep.airDate.day);
      byDate.putIfAbsent(date, () => []).add(ep);
    }
    setState(() {
      _episodesByDate = byDate;
    });
  }

  List<AnimeEpisode> _getEpisodesForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    var episodes = _episodesByDate[date] ?? [];
    if (_searchQuery.isNotEmpty) {
      episodes = episodes.where((ep) => ep.animeTitle.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    if (_showOnlyUnwatched) {
      episodes = episodes.where((ep) => !ep.isWatched).toList();
    }
    return episodes;
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null || !_emailConfirmed) {
      return Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.85),
                    Colors.orange.withOpacity(0.18),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.orangeAccent.withOpacity(0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orangeAccent.withOpacity(0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_rounded, color: Colors.orangeAccent, size: 54),
                  const SizedBox(height: 18),
                  Text(
                    'You are not logged in or your email is not confirmed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                      shadows: [
                        Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Please log in and confirm your email to use the Episode Tracker.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Episode Calendar')),
      body: Column(
        children: [
          TableCalendar<AnimeEpisode>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEpisodesForDay,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarStyle: const CalendarStyle(
              markerDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search by anime title',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Checkbox(
                  value: _showOnlyUnwatched,
                  onChanged: (val) {
                    setState(() {
                      _showOnlyUnwatched = val ?? false;
                    });
                  },
                ),
                const Text('Unwatched'),
              ],
            ),
          ),
          Expanded(
            child: _selectedDay == null
                ? const Center(child: Text('Select a date to see episodes.'))
                : ListView(
                    children: _getEpisodesForDay(_selectedDay!).map((ep) => Card(
                      child: ListTile(
                        title: Text('${ep.animeTitle} (Ep ${ep.episodeNumber})'),
                        subtitle: Text('Airs: ${ep.airDate}'),
                        trailing: Checkbox(
                          value: ep.isWatched,
                          onChanged: (val) async {
                            await _service.updateWatched(ep.id, val ?? false);
                            _fetchEpisodes();
                          },
                        ),
                      ),
                    )).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
