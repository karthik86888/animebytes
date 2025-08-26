import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:app_links/app_links.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_export.dart';
import 'package:provider/provider.dart';
import 'core/user_profile_provider.dart';
import '../widgets/custom_error_widget.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Supabase with environment variables
  await SupabaseService.initialize();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    ChangeNotifierProvider(
      create: (_) => UserProfileProvider(),
      child: AuthGate(child: MyApp()),
    ),
  );
}
// AuthGate widget waits for Supabase session and updates UserProfileProvider before showing the app
class AuthGate extends StatefulWidget {
  final Widget child;
  const AuthGate({required this.child});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null && session.user != null) {
      final userProfile = await AuthService().getCurrentUserProfile();
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Provider.of<UserProfileProvider>(context, listen: false).setUserProfile(userProfile);
          }
        });
      }
    } else {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Provider.of<UserProfileProvider>(context, listen: false).clearUserProfile();
          }
        });
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return widget.child;
  }
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;
  late final StreamSubscription<AuthState> _authSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      if (session != null) {
        // User is signed in (including after OAuth)
        final userProfile = await Supabase.instance.client
            .from('user_profiles')
            .select()
            .eq('id', session.user.id)
            .single();
        if (mounted) {
          // Optionally update provider here if using Provider
          Navigator.of(context).pushNamedAndRemoveUntil('/daily-feed-screen', (route) => false);
        }
      }
    });
  }

  void _initDeepLinks() async {
    _appLinks = AppLinks();
    // Listen for incoming app links
    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        _handleIncomingLink(uri);
      }
    }, onError: (err) {
      // Handle error
    });

    // Handle cold start
    final initialUri = await _appLinks.getInitialAppLink();
    if (initialUri != null) {
      _handleIncomingLink(initialUri);
    }
  }

  void _handleIncomingLink(Uri uri) {
    // Example: animebytes://confirm-email?token=xyz
    if (uri.host == 'confirm-email' && uri.queryParameters['token'] != null) {
      final token = uri.queryParameters['token'];
      // Navigate to a confirmation screen or handle token
      Navigator.of(context).pushNamed(
        AppRoutes.signIn, // Or a dedicated confirmation route
        arguments: {'token': token},
      );
    }
    // Add more deep link handling as needed
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          title: 'animebytes',
          theme: AppTheme.darkTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(1.0),
              ),
              child: child!,
            );
          },
          debugShowCheckedModeBanner: false,
          routes: AppRoutes.routes,
          initialRoute: AppRoutes.initial,
        );
      },
    );
  }
}
