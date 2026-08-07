import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../utils/constants.dart';
import 'package:flutter/foundation.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegistering = false;
  final _usernameCtrl = TextEditingController();

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Future<void> _submit() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }

    bool success;
    if (_isRegistering) {
      final username = _usernameCtrl.text.trim();
      if (username.isEmpty) {
        _showError('Username is required');
        return;
      }
      success = await auth.register(email, username, password);
    } else {
      success = await auth.login(email, password);
    }

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      _showError(auth.error ?? 'Authentication failed');
    }
  }

  Future<void> _googleLogin() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        if (googleAuth.idToken != null) {
          final success = await auth.googleLogin(googleAuth.idToken!);
          if (!mounted) return;
          if (success) {
            Navigator.of(context).pushReplacementNamed('/home');
          } else {
            _showError(auth.error ?? 'Google login failed');
          }
        } else {
          if (mounted) _showError('Google Sign-In failed: No ID Token');
        }
      }
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      if (!mounted) return;
      if (e.toString().contains('MissingPluginException')) {
        _showError('Google Sign-In not configured properly. Please rebuild the app.');
      } else if (e.toString().contains('google-services.json') || e.toString().contains('ApiException')) {
        _showError('Configuration Missing: Add google-services.json from Firebase');
      } else {
        _showError('Google Sign-In Error: $e');
      }
    }
  }

  Widget _roundedField({required IconData icon, required String hint, required TextEditingController ctrl, bool obscure = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: kPrimaryGreen),
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset(kLogoPath, width: 64, height: 64),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EcoPoints', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: kNavy)),
                      Text('Smart Recycling Rewards', style: TextStyle(color: kDarkGreen, fontSize: 13)),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_isRegistering ? 'Create your account' : 'Welcome back', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(_isRegistering ? 'Start earning rewards for your campus recycling.' : 'Sign in and keep your EcoPoints growing.', style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _roundedField(icon: Icons.email_rounded, hint: 'Email', ctrl: _emailCtrl),
                      if (_isRegistering) _roundedField(icon: Icons.person_rounded, hint: 'Username', ctrl: _usernameCtrl),
                      _roundedField(icon: Icons.lock_rounded, hint: 'Password', ctrl: _passwordCtrl, obscure: true),
                      const SizedBox(height: 8),
                      if (auth.isLoading)
                        const CircularProgressIndicator(color: kPrimaryGreen)
                      else ...[
                        ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                          child: Text(_isRegistering ? 'Register' : 'Login'),
                        ),
                        const SizedBox(height: 8),
                        if (kIsWeb || Platform.isAndroid || Platform.isIOS)
                          OutlinedButton.icon(
                            onPressed: _googleLogin,
                            icon: const Icon(Icons.g_mobiledata, color: kNavy),
                            label: const Text('Continue with Google', style: TextStyle(color: Color(0xFF19D8D8))),
                            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () => setState(() => _isRegistering = !_isRegistering),
                          child: Text(_isRegistering ? 'Already have an account? Login' : 'Don\'t have an account? Register', style: const TextStyle(color: Colors.black54)),
                        )
                      ]
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
