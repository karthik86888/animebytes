import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import '../../core/user_profile_provider.dart';
import '../../services/supabase_auth_service.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final SupabaseAuthService _authService = SupabaseAuthService();
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSignedIn = false;
  bool _isSignUpMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final result = await _authService.signIn(email, password);
    setState(() { _isLoading = false; });
    if (result == null) {
      final userProfile = await _authService.getCurrentUserProfile();
      if (userProfile != null) {
        // ignore: use_build_context_synchronously
        Provider.of<UserProfileProvider>(context, listen: false).setUserProfile(userProfile);
      }
      setState(() { _isSignedIn = true; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully signed in!'), backgroundColor: Colors.green),
      );
      await Future.delayed(const Duration(seconds: 2));
      Navigator.pushReplacementNamed(context, '/daily-feed-screen');
    } else {
      setState(() { _errorMessage = result; });
    }
  }

  Future<void> _signUp() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final result = await _authService.signUp(email, password);
    setState(() { _isLoading = false; });
    if (result == null) {
      final userProfile = await _authService.getCurrentUserProfile();
      if (userProfile != null) {
        // ignore: use_build_context_synchronously
        Provider.of<UserProfileProvider>(context, listen: false).setUserProfile(userProfile);
      }
      setState(() { _isSignedIn = true; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully signed up!'), backgroundColor: Colors.green),
      );
      await Future.delayed(const Duration(seconds: 2));
      Navigator.pushReplacementNamed(context, '/daily-feed-screen');
    } else {
      setState(() { _errorMessage = result; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_image.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Blurred header with opacity
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: kToolbarHeight + 24,
                  color: Colors.black.withOpacity(0.55),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pushReplacementNamed(context, '/daily-feed-screen'),
                      ),
                      const SizedBox(width: 8),
                      const Text('Authentication', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  padding: const EdgeInsets.only(left: 8, top: 16),
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 92.w,
              padding: EdgeInsets.symmetric(vertical: 3.2.h, horizontal: 4.5.w),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: Text(
                      _isSignUpMode ? 'Create Account' : 'Welcome!',
                      style: TextStyle(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.2.h),
                  if (!_isSignedIn) ...[
                    ElevatedButton.icon(
                      icon: Image.asset(
                        'assets/images/google_logo.png',
                        height: 24,
                        width: 24,
                      ),
                      label: const Text('Continue with Google'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        minimumSize: const Size(double.infinity, 48),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () async {
                              setState(() {
                                _isLoading = true;
                              });
                              await _authService.signInWithGoogle(context);
                              setState(() {
                                _isLoading = false;
                                _isSignedIn = true;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Successfully signed in!'), backgroundColor: Colors.green),
                              );
                              await Future.delayed(const Duration(seconds: 2));
                              Navigator.pushReplacementNamed(context, '/daily-feed-screen');
                            },
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Email',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.08),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.08),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 24),
                    if (_errorMessage != null) ...[
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                    ],
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[700],
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isLoading
                          ? null
                          : _isSignUpMode
                              ? _signUp
                              : _signIn,
                      child: _isLoading
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(_isSignUpMode ? 'Sign Up' : 'Sign In'),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                setState(() {
                                  _isSignUpMode = !_isSignUpMode;
                                  _errorMessage = null;
                                });
                              },
                        child: Text(
                          _isSignUpMode
                              ? 'Already have an account? Sign In'
                              : 'New user? Sign Up',
                          style: const TextStyle(color: Colors.orangeAccent),
                        ),
                      ),
                    ),
                  ] else ...[
                    const Icon(Icons.check_circle, color: Colors.green, size: 48),
                    const SizedBox(height: 16),
                    const Text('Successfully signed in!', style: TextStyle(color: Colors.green, fontSize: 18)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
