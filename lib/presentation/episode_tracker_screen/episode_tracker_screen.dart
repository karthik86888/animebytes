import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:sizer/sizer.dart';

import '../../models/anime_episode.dart';
import '../../services/anime_episode_service.dart';

class EpisodeTrackerScreen extends StatefulWidget {
  const EpisodeTrackerScreen({Key? key}) : super(key: key);

  @override
  State<EpisodeTrackerScreen> createState() => _EpisodeTrackerScreenState();
}

class _EpisodeTrackerScreenState extends State<EpisodeTrackerScreen> {
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final AnimeEpisodeService _service = AnimeEpisodeService();
  String? _userId;

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _fetchUserId();
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await _notifications.initialize(initializationSettings);
  }

  Future<void> _fetchUserId() async {
    final user = Supabase.instance.client.auth.currentUser;
    setState(() {
      _userId = user?.id;
    });
  }

  Future<void> _scheduleReminder(AnimeEpisode episode) async {
    await _notifications.zonedSchedule(
      episode.id.hashCode,
      'Episode Reminder: ${episode.animeTitle}',
      'Episode ${episode.episodeNumber} airs on ${episode.airDate}',
  tz.TZDateTime.from(episode.airDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'episode_reminders',
          'Episode Reminders',
          channelDescription: 'Reminders for upcoming anime episodes',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: false,
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
    await _service.updateReminder(episode.id, true);
  }

  Future<void> _cancelReminder(AnimeEpisode episode) async {
    await _notifications.cancel(episode.id.hashCode);
    await _service.updateReminder(episode.id, false);
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) {
      return Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: Colors.black,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(2.2.h)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: kToolbarHeight + 3.h,
                  color: Colors.black.withOpacity(0.55),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pushReplacementNamed(context, '/daily-feed-screen'),
                      ),
                      SizedBox(width: 2.w),
                      Text('Episode Tracker', style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
                    ],
                  ),
                  padding: EdgeInsets.only(left: 2.w, top: 2.h),
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 92.w,
              margin: EdgeInsets.symmetric(vertical: 2.5.h),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.orangeAccent.withOpacity(0.3), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orangeAccent.withOpacity(0.08),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.5.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_rounded, color: Colors.orangeAccent, size: 7.h),
                        SizedBox(height: 2.2.h),
                        Text(
                          'You are not logged in or your email is not confirmed.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                            decoration: TextDecoration.none,
                            shadows: [
                              Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.2.h),
                        Text(
                          'Please log in and confirm your email to use the Episode Tracker.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Episode Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Calendar View',
            onPressed: () {
              Navigator.pushNamed(context, '/episode-calendar');
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Episode',
            onPressed: _openAddEpisode,
          ),
        ],
      ),
      body: StreamBuilder<List<AnimeEpisode>>(
        stream: _service.subscribeToEpisodes(_userId!),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final episodes = snapshot.data!;
          if (episodes.isEmpty) {
            return const Center(child: Text('No upcoming episodes.'));
          }
          return ListView.builder(
            itemCount: episodes.length,
            itemBuilder: (context, index) {
              final episode = episodes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(episode.animeTitle, style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Text('Episode ${episode.episodeNumber} • Airs: ${episode.airDate}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: episode.isWatched,
                        onChanged: (val) => _service.updateWatched(episode.id, val ?? false),
                      ),
                      IconButton(
                        icon: Icon(
                          episode.reminderSet ? Icons.notifications_active : Icons.notifications_none,
                          color: episode.reminderSet ? Colors.green : null,
                        ),
                        tooltip: episode.reminderSet ? 'Cancel Reminder' : 'Set Reminder',
                        onPressed: () {
                          if (episode.reminderSet) {
                            _cancelReminder(episode);
                          } else {
                            _scheduleReminder(episode);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openAddEpisode() {
    Navigator.pushNamed(context, '/add-episode');
  }
}