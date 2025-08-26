import 'package:flutter/material.dart';
import '../presentation/story_detail_screen/story_detail_screen.dart';
import '../presentation/episode_tracker_screen/episode_tracker_screen.dart';
import '../presentation/episode_tracker_screen/add_episode_screen.dart';
import '../presentation/auth_screen/auth_screen.dart';
import '../presentation/auth_screen/sign_in_screen.dart';
import '../presentation/auth_screen/sign_up_screen.dart';
import '../presentation/profile_settings_screen/profile_settings_screen.dart';
import '../presentation/saved_stories_screen/saved_stories_screen.dart';
import '../presentation/onboarding_flow_screen/onboarding_flow_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/daily_feed_screen/daily_feed_screen.dart';
import '../presentation/episode_calendar_screen/episode_calendar_screen.dart';

class AppRoutes {
  static const String auth = '/auth';
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String addEpisode = '/add-episode';
  static const String episodeTracker = '/episode-tracker';
  static const String episodeCalendar = '/episode-calendar';
  // TODO: Add your routes here
  static const String initial = '/';
  static const String storyDetail = '/story-detail-screen';
  static const String profileSettings = '/profile-settings-screen';
  static const String savedStories = '/saved-stories-screen';
  static const String onboardingFlow = '/onboarding-flow-screen';
  static const String splash = '/splash-screen';
  static const String dailyFeed = '/daily-feed-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    storyDetail: (context) => const StoryDetailScreen(),
    profileSettings: (context) => const ProfileSettingsScreen(),
    savedStories: (context) => const SavedStoriesScreen(),
    onboardingFlow: (context) => const OnboardingFlowScreen(),
    splash: (context) => const SplashScreen(),
    dailyFeed: (context) => const DailyFeedScreen(),
    episodeTracker: (context) => const EpisodeTrackerScreen(),
    episodeCalendar: (context) => const EpisodeCalendarScreen(),
    addEpisode: (context) => const AddEpisodeScreen(),
  auth: (context) => const AuthScreen(),
  signIn: (context) => const SignInScreen(),
  signUp: (context) => const SignUpScreen(),
    // TODO: Add your other routes here
  };
}
