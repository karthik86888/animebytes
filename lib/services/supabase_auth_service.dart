import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/user_profile_provider.dart';
import '../models/user_profile.dart';

class SupabaseAuthService {
  Future<void> signInWithGoogle(BuildContext context) async {
    try {
  await supabase.auth.signInWithOAuth(OAuthProvider.google);
      // Wait for authentication to complete
      await Future.delayed(const Duration(seconds: 2));
      final userProfile = await getCurrentUserProfile();
      if (userProfile != null) {
        final provider = Provider.of<UserProfileProvider>(context, listen: false);
        provider.setUserProfile(userProfile);
        Navigator.pushNamedAndRemoveUntil(context, '/daily-feed-screen', (route) => false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google sign-in failed: $e'), backgroundColor: Colors.red),
      );
    }
  }
  Future<UserProfile?> getCurrentUserProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    final response = await supabase
        .from('user_profiles')
        .select()
        .eq('id', user.id)
        .single();
    if (response == null) return null;
    return UserProfile.fromJson(response);
  }
  final supabase = Supabase.instance.client;

  Future<String?> signUp(String email, String password) async {
    try {
      final response = await supabase.auth.signUp(email: email, password: password);
      if (response.user != null) {
        if (response.user!.confirmedAt == null) {
          return 'Sign up successful! Please check your email to confirm your account.';
        }
        return 'Sign up successful! You can now sign in.';
      }
      return 'Sign up failed.';
    } on AuthException catch (e) {
      if (e.message != null && e.message!.contains('already registered')) {
        return 'Email is already registered. Please sign in.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      final response = await supabase.auth.signInWithPassword(email: email, password: password);
      if (response.user != null) {
        if (response.user!.confirmedAt == null) {
          return 'Please confirm your email before signing in.';
        }
        return null; // Success
      }
      return 'Invalid login credentials.';
    } on AuthException catch (e) {
      if (e.message != null && e.message!.contains('Email not confirmed')) {
        return 'Please confirm your email before signing in.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  bool get isAuthenticated => supabase.auth.currentSession != null;
}
