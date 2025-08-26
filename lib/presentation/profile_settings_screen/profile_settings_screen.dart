import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:mime/mime.dart';
import '../../widgets/custom_icon_widget.dart';
import 'widgets/animated_thunder_streak.dart';
import '../../services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../profile_settings_screen/widgets/account_section_widget.dart';
import '../profile_settings_screen/widgets/app_preferences_widget.dart';
import '../profile_settings_screen/widgets/daily_streak_widget.dart';
import '../profile_settings_screen/widgets/feedback_section_widget.dart';
import '../profile_settings_screen/widgets/notification_settings_widget.dart';
import '../profile_settings_screen/widgets/personalization_section_widget.dart';
import '../profile_settings_screen/widgets/profile_header_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  // User Profile Data
  String _username = '';
  String _avatarUrl = '';
  int _currentStreak = 0;
  int _longestStreak = 0;
  DateTime? _lastStreakDate;
  bool _showStreakAnimation = false;
  int? _streakForAnimation;

  // Personalization Settings
  List<String> _selectedAnime = [];
  List<String> _selectedGenres = [];
  List<String> _selectedCharacters = [];

  // Notification Settings
  bool _pushAlertsEnabled = true;
  bool _trendingAlertsEnabled = true;
  bool _dailyDigestEnabled = true;
  String _digestTime = '8:00 AM';

  // App Preferences
  bool _darkModeEnabled = false;
  bool _autoPlayEnabled = true;
  double _readingSpeed = 1.0;

  // Account Data
  final String _referralCode = 'ANIME2024XYZ';
  final int _totalRewards = 1250;
  // Removed invite/friends logic

  // Daily Streak Data
  final int _nextBadgeProgress = 15;
  final int _nextBadgeTarget = 30;
  final List<Map<String, dynamic>> _badges = [
    {
      'name': 'Rookie',
      'emoji': '🌟',
      'requirement': 7,
      'unlocked': true,
    },
    {
      'name': 'Dedicated',
      'emoji': '🔥',
      'requirement': 14,
      'unlocked': true,
    },
    {
      'name': 'Champion',
      'emoji': '🏆',
      'requirement': 30,
      'unlocked': false,
    },
    {
      'name': 'Legend',
      'emoji': '👑',
      'requirement': 60,
      'unlocked': false,
    },
    {
      'name': 'Master',
      'emoji': '⚡',
      'requirement': 100,
      'unlocked': false,
    },
  ];

  int _currentBottomBarIndex = 2;

  @override
  void initState() {
    super.initState();
    _handleStreakOnAppOpen();
    _loadUserProfile();
    _loadSettings();
  }

  Future<void> _loadUserProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      setState(() {
        _username = 'Guest User';
        _avatarUrl = '';
      });
      return;
    }
    final response = await Supabase.instance.client
        .from('user_profiles')
        .select('full_name, avatar_url, daily_streak, longest_streak, last_streak_date')
        .eq('id', user.id)
        .single();
    setState(() {
      _username = response['full_name'] ?? user.email ?? 'Guest User';
      _avatarUrl = response['avatar_url'] ?? '';
      _currentStreak = response['daily_streak'] ?? 0;
      _longestStreak = response['longest_streak'] ?? 0;
      _lastStreakDate = response['last_streak_date'] != null ? DateTime.parse(response['last_streak_date']) : null;
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkModeEnabled = prefs.getBool('dark_mode') ?? false;
      _pushAlertsEnabled = prefs.getBool('push_alerts') ?? true;
      _trendingAlertsEnabled = prefs.getBool('trending_alerts') ?? true;
      _dailyDigestEnabled = prefs.getBool('daily_digest') ?? true;
      _digestTime = prefs.getString('digest_time') ?? '8:00 AM';
      _autoPlayEnabled = prefs.getBool('auto_play') ?? true;
      _readingSpeed = prefs.getDouble('reading_speed') ?? 1.0;
      _selectedAnime = prefs.getStringList('selected_anime') ?? [];
      _selectedGenres = prefs.getStringList('selected_genres') ?? [];
      _selectedCharacters = prefs.getStringList('selected_characters') ?? [];
      _currentStreak = prefs.getInt('current_streak') ?? 0;
      _longestStreak = prefs.getInt('longest_streak') ?? 0;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _darkModeEnabled);
    await prefs.setBool('push_alerts', _pushAlertsEnabled);
    await prefs.setBool('trending_alerts', _trendingAlertsEnabled);
    await prefs.setBool('daily_digest', _dailyDigestEnabled);
    await prefs.setString('digest_time', _digestTime);
    await prefs.setBool('auto_play', _autoPlayEnabled);
    await prefs.setDouble('reading_speed', _readingSpeed);
    await prefs.setStringList('selected_anime', _selectedAnime);
    await prefs.setStringList('selected_genres', _selectedGenres);
    await prefs.setStringList('selected_characters', _selectedCharacters);
    await prefs.setString('username', _username);
    await prefs.setString('avatar_url', _avatarUrl);
    await prefs.setInt('current_streak', _currentStreak);
    await prefs.setInt('longest_streak', _longestStreak);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: AppBar(
            title: Text(
              'Profile & Settings',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.maybePop(context);
              },
              icon: CustomIconWidget(
                iconName: 'arrow_back_ios',
                color: colorScheme.onSurface,
                size: 6.w,
              ),
            ),
            actions: [
              IconButton(
                onPressed: _showLogoutDialog,
                icon: CustomIconWidget(
                  iconName: 'logout',
                  color: colorScheme.error,
                  size: 6.w,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(4.w),
            child: Column(
              children: [
                ProfileHeaderWidget(
                  username: _username,
                  avatarUrl: _avatarUrl,
                  currentStreak: _currentStreak,
                  longestStreak: _longestStreak,
                  onEditAvatar: _onEditAvatar,
                  onEditName: _onEditName,
                ),
                SizedBox(height: 4.h),
                PersonalizationSectionWidget(
                  selectedAnime: _selectedAnime,
                  selectedGenres: _selectedGenres,
                  selectedCharacters: _selectedCharacters,
                  onAnimeChanged: (anime) {
                    setState(() {
                      _selectedAnime = anime;
                    });
                    _saveSettings();
                  },
                  onGenresChanged: (genres) {
                    setState(() {
                      _selectedGenres = genres;
                    });
                    _saveSettings();
                  },
                  onCharactersChanged: (characters) {
                    setState(() {
                      _selectedCharacters = characters;
                    });
                    _saveSettings();
                  },
                ),
                SizedBox(height: 4.h),
                NotificationSettingsWidget(
                  pushAlertsEnabled: _pushAlertsEnabled,
                  trendingAlertsEnabled: _trendingAlertsEnabled,
                  dailyDigestEnabled: _dailyDigestEnabled,
                  digestTime: _digestTime,
                  onPushAlertsChanged: (value) {
                    setState(() {
                      _pushAlertsEnabled = value;
                    });
                    _saveSettings();
                  },
                  onTrendingAlertsChanged: (value) {
                    setState(() {
                      _trendingAlertsEnabled = value;
                    });
                    _saveSettings();
                  },
                  onDailyDigestChanged: (value) {
                    setState(() {
                      _dailyDigestEnabled = value;
                    });
                    _saveSettings();
                  },
                  onDigestTimeChanged: (time) {
                    setState(() {
                      _digestTime = time;
                    });
                    _saveSettings();
                  },
                ),
                SizedBox(height: 4.h),
                AppPreferencesWidget(
                  darkModeEnabled: _darkModeEnabled,
                  autoPlayEnabled: _autoPlayEnabled,
                  readingSpeed: _readingSpeed,
                  onDarkModeChanged: (value) {
                    setState(() {
                      _darkModeEnabled = value;
                    });
                    _saveSettings();
                    _showThemeChangeSnackBar();
                  },
                  onAutoPlayChanged: (value) {
                    setState(() {
                      _autoPlayEnabled = value;
                    });
                    _saveSettings();
                  },
                  onReadingSpeedChanged: (speed) {
                    setState(() {
                      _readingSpeed = speed;
                    });
                    _saveSettings();
                  },
                ),
                SizedBox(height: 4.h),
                // Removed AccountSectionWidget (invite/friends logic)
                SizedBox(height: 4.h),
                DailyStreakWidget(
                  currentStreak: _currentStreak,
                  longestStreak: _longestStreak,
                  badges: _badges,
                  nextBadgeProgress: _nextBadgeProgress,
                  nextBadgeTarget: _nextBadgeTarget,
                ),
                SizedBox(height: 4.h),
                FeedbackSectionWidget(
                  onFeedbackSubmitted: () {
                    // Handle feedback submission
                  },
                ),
                SizedBox(height: 2.h), // Reduced bottom padding for navigation
              ],
            ),
          ),
          bottomNavigationBar: CustomBottomBar(
            currentIndex: _currentBottomBarIndex,
            onTap: (index) {
              setState(() {
                _currentBottomBarIndex = index;
              });
              _handleBottomNavigation(index);
            },
            variant: BottomBarVariant.standard,
            showLabels: true,
          ),
        ),
        if (_showStreakAnimation)
          Positioned.fill(
            child: AnimatedThunderStreak(
              streak: _streakForAnimation ?? _currentStreak,
            ),
          ),
      ],
    );
  }

  // Methods moved outside build method:  

  Future<void> _handleStreakOnAppOpen() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final response = await Supabase.instance.client
        .from('user_profiles')
        .select('daily_streak, longest_streak, last_streak_date')
        .eq('id', user.id)
        .single();
    int streak = response['daily_streak'] ?? 0;
    int longest = response['longest_streak'] ?? 0;
    DateTime? lastDate = response['last_streak_date'] != null ? DateTime.parse(response['last_streak_date']) : null;
    final today = DateTime.now().toUtc();
    bool incremented = false;
    if (lastDate == null || !_isSameDay(lastDate, today)) {
      if (lastDate != null && _isYesterday(lastDate, today)) {
        streak += 1;
        incremented = true;
      } else {
        streak = 1;
        incremented = true;
      }
      if (streak > longest) longest = streak;
      await Supabase.instance.client
          .from('user_profiles')
          .update({
            'daily_streak': streak,
            'longest_streak': longest,
            'last_streak_date': today.toIso8601String().substring(0, 10),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id);
    }
    setState(() {
      _currentStreak = streak;
      _longestStreak = longest;
      _lastStreakDate = today;
      if (incremented) {
        _showStreakAnimation = true;
        _streakForAnimation = streak;
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showStreakAnimation = false);
        });
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isYesterday(DateTime a, DateTime b) {
    final diff = b.difference(a).inDays;
    return diff == 1 || (diff == 0 && b.day != a.day);
  }
  Future<void> _onEditAvatar() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      final fileName = pickedFile.name;
      final ext = p.extension(fileName);
      final contentType = lookupMimeType(fileName) ?? 'application/octet-stream';

      // Upload to Supabase Storage (avatars bucket)
      final storagePath = 'avatars/${user.id}$ext';
      final storageResponse = await Supabase.instance.client.storage.from('avatars').uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(contentType: contentType, upsert: true),
      );
      // If uploadBinary does not throw, it's a success (returns String path)
      final publicUrl = Supabase.instance.client.storage.from('avatars').getPublicUrl(storagePath);
      await Supabase.instance.client
          .from('user_profiles')
          .update({'avatar_url': publicUrl, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', user.id);
      setState(() {
        _avatarUrl = publicUrl;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload avatar: $e')),
      );
    }
  }

  Future<void> _onEditName() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final controller = TextEditingController(text: _username);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await Supabase.instance.client
          .from('user_profiles')
          .update({'full_name': result, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', user.id);
      setState(() {
        _username = result;
      });
    }
  }

  void _handleBottomNavigation(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/daily-feed-screen');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/saved-stories-screen');
        break;
      case 2:
        // Current screen - do nothing
        break;
    }
  }

  void _showThemeChangeSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _darkModeEnabled
              ? 'Dark mode enabled! Restart app to see full changes.'
              : 'Light mode enabled! Restart app to see full changes.',
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Logout',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        content: Text(
          'Are you sure you want to logout? Your settings will be saved.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            child: Text(
              'Cancel',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
              _performLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Logout',
              style: theme.textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _performLogout() {
    // Clear user session and navigate to splash screen
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/splash-screen',
      (route) => false,
    );
  }
}

class AnimatedThunderStreak extends StatelessWidget {
  final int streak;

  const AnimatedThunderStreak({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Thunder bolt icon with animation
          AnimatedBuilder(
            animation: CurvedAnimation(
              parent: AnimationController(
                vsync: NavigatorState(),
                duration: const Duration(seconds: 1),
              )..repeat(reverse: true),
              curve: Curves.elasticInOut,
            ),
            builder: (context, child) {
              return Transform.scale(
                scale: 1.2,
                child: Icon(
                  Icons.flash_on,
                  color: Colors.yellowAccent,
                  size: 120,
                  shadows: [
                    Shadow(blurRadius: 32, color: Colors.yellow, offset: Offset(0, 0)),
                  ],
                ),
              );
            },
          ),
          // Current streak number with glow effect
          Positioned(
            bottom: 10,
            child: Text(
              '$streak',
              style: theme.textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(blurRadius: 10, color: Colors.black, offset: Offset(0, 2)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
