import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';
import 'package:manor_mist/utils/session_store.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();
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

  Future<void> _register() async {
    final name     = _nameCtrl.text.trim();
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final confirm  = _confirmCtrl.text.trim();

    if (name.isEmpty || email.isEmpty ||
        password.isEmpty || confirm.isEmpty) {
      _showPopup('Please fill in all fields!');
      return;
    }

    if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(name)) {
      _showPopup('Full name must contain letters only!\nNo numbers allowed.');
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

    if (password != confirm) {
      _showPopup('Passwords do not match!\nPlease make sure both passwords are the same.');
      return;
    }

    setState(() => _isLoading = true);

    final error = await DatabaseService.instance.registerUser(
      name: name,
      email: email,
      password: password,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      _showPopup(error);
      return;
    }

    final user = await DatabaseService.instance.loginUser(
      email: email,
      password: password,
    );

    if (user != null) {
      SessionStore.setUser(user);
    }

    if (!mounted) return;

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
              const Icon(Icons.check_circle_outline,
                  color: Colors.green, size: 40),
              const SizedBox(height: 12),
              Text(
                'Account created successfully!\nWelcome to Manor Mist!',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textDark),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (route) => false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(double.infinity, 44),
                ),
                child: Text("Let's Go!",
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
                    Text('CREATE ACCOUNT',
                        style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark)),
                    const SizedBox(height: 4),
                    Text('Sign up to start booking your dream venue',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                            fontSize: 12, color: AppTheme.textMuted)),
                    const SizedBox(height: 24),
                    _buildLabel('Full Name'),
                    TextField(
                      controller: _nameCtrl,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z\s]')),
                      ],
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textDark),
                      decoration: _inputDecoration('Enter Your Full Name'),
                    ),
                    const SizedBox(height: 14),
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
                    const SizedBox(height: 14),
                    _buildLabel('Confirm Password'),
                    TextField(
                      controller: _confirmCtrl,
                      obscureText: true,
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textDark),
                      decoration: _inputDecoration('Confirm Your Password'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                            color: Colors.white)
                            : Text('SIGN UP',
                            style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.montserrat(
                              fontSize: 12, color: AppTheme.textMuted),
                          children: [
                            const TextSpan(text: 'Already have account? '),
                            TextSpan(
                              text: 'Log In',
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