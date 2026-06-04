import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';
import 'package:manor_mist/utils/session_store.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading     = false;

  void _showPopup(String message, {bool isError = true}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: isError ? Colors.red : Colors.green,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                      fontSize: 13, color: AppTheme.textDark)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(double.infinity, 44),
                ),
                child: Text('OK',
                    style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showPopup('Please fill in all fields!');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showPopup('Please enter a valid email address!');
      return;
    }

    if (password.length < 6) {
      _showPopup('Password must be at least 6 characters!');
      return;
    }

    setState(() => _isLoading = true);

    final user = await DatabaseService.instance.loginUser(
      email: email,
      password: password,
    );

    setState(() => _isLoading = false);

    if (user == null) {
      _showPopup('Incorrect email or password!\nPlease try again.');
      return;
    }

    SessionStore.setUser(user);

    if (!mounted) return;

    if (user['role'] == 'admin') {
      Navigator.pushNamedAndRemoveUntil(
          context, '/admin', (route) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(
          context, '/home', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          Container(color: Colors.black.withOpacity(0.4)),

          // ── Back button top left ──
          Positioned(
            top: 48,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/', (route) => false),
            ),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('WELCOME BACK',
                        style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark)),
                    const SizedBox(height: 4),
                    Text('Log in to continue booking',
                        style: GoogleFonts.montserrat(
                            fontSize: 12, color: AppTheme.textMuted)),
                    const SizedBox(height: 24),
                    _buildLabel('Email'),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textDark),
                      decoration: _inputDecoration('Enter Your Email'),
                    ),
                    const SizedBox(height: 14),
                    _buildLabel('Password'),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textDark),
                      decoration: _inputDecoration('Enter Your Password'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                            color: Colors.white)
                            : Text('LOG IN',
                            style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/register'),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.montserrat(
                              fontSize: 12, color: AppTheme.textMuted),
                          children: [
                            const TextSpan(text: "Don't have account? "),
                            TextSpan(
                              text: 'Sign up',
                              style: GoogleFonts.montserrat(
                                  color: AppTheme.accent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: GoogleFonts.montserrat(
              fontSize: 13, color: AppTheme.textDark)),
    ),
  );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.montserrat(
        fontSize: 13, color: AppTheme.textMuted),
    filled: true,
    fillColor: const Color(0xFFF5F0E8),
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFD4C4B8)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFD4C4B8)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppTheme.accent, width: 1.5),
    ),
  );
}