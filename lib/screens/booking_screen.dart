import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _nameController    = TextEditingController();
  final _emailController   = TextEditingController();
  final _phoneController   = TextEditingController();
  String? _selectedEvent;
  bool _showDropdown = false;

  final List<String> _eventTypes = [
    'Birthday Party',
    'Wedding',
    'Conference',
    'Corporate Event',
    'Others',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset('assets/images/logo.png',
            height: 36, fit: BoxFit.contain),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: AppTheme.textDark),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Title
            Center(
              child: Text(
                'Book Your Hall',
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Name field
            _FieldLabel('Name'),
            _InputField(
              controller: _nameController,
              hint: 'Enter Your Name',
            ),
            const SizedBox(height: 16),

            // Email field
            _FieldLabel('Email'),
            _InputField(
              controller: _emailController,
              hint: 'Enter Your Email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // Phone field
            _FieldLabel('Phone Number'),
            _InputField(
              controller: _phoneController,
              hint: 'Enter Your Phone Number',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            // Event type dropdown
            _FieldLabel('Event Type'),
            GestureDetector(
              onTap: () => setState(() => _showDropdown = !_showDropdown),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD4C4B8)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedEvent ?? 'Event Type',
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: _selectedEvent == null
                            ? AppTheme.textMuted
                            : AppTheme.textDark,
                      ),
                    ),
                    Icon(
                      _showDropdown
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_right,
                      color: AppTheme.textMuted,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),

            // Dropdown items
            if (_showDropdown)
              Container(
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD4C4B8)),
                ),
                child: Column(
                  children: _eventTypes.map((type) {
                    return ListTile(
                      dense: true,
                      title: Text(type,
                          style: GoogleFonts.montserrat(
                              fontSize: 13, color: AppTheme.textDark)),
                      onTap: () => setState(() {
                        _selectedEvent = type;
                        _showDropdown = false;
                      }),
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: 32),

            // Proceed button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Validate fields
                  if (_nameController.text.isEmpty ||
                      _emailController.text.isEmpty ||
                      _phoneController.text.isEmpty ||
                      _selectedEvent == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please fill in all fields')),
                    );
                    return;
                  }
                  // Show login modal
                  _showLoginModal(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Proceed',
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Shows login modal when Proceed is tapped ──
void _showLoginModal(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => const _LoginModal(),
  );
}

class _LoginModal extends StatefulWidget {
  const _LoginModal();

  @override
  State<_LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<_LoginModal> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // Close button
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, size: 20),
              ),
            ),

            Text('WELCOME BACK',
                style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark)),
            const SizedBox(height: 4),
            Text('Log in to continue booking',
                style: GoogleFonts.montserrat(
                    fontSize: 12, color: AppTheme.textMuted)),
            const SizedBox(height: 20),

            // Email
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Email',
                  style: GoogleFonts.montserrat(
                      fontSize: 13, color: AppTheme.textDark)),
            ),
            const SizedBox(height: 6),
            _InputField(
                controller: _emailCtrl,
                hint: 'Enter Your Email',
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 14),

            // Password
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Password',
                  style: GoogleFonts.montserrat(
                      fontSize: 13, color: AppTheme.textDark)),
            ),
            const SizedBox(height: 6),
            _InputField(
                controller: _passwordCtrl,
                hint: 'Enter Your Password',
                obscure: true),
            const SizedBox(height: 20),

            // Log in button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/home');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('LOG IN',
                    style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 14),

            // Sign up link
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/register');
              },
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
    );
  }
}

// ─────────────────────────────────────────────
// Reusable field label
// ─────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: GoogleFonts.montserrat(
              fontSize: 13, color: AppTheme.textDark)),
    );
  }
}

// ─────────────────────────────────────────────
// Reusable input field
// ─────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final bool obscure;

  const _InputField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: GoogleFonts.montserrat(fontSize: 13, color: AppTheme.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.montserrat(
            fontSize: 13, color: AppTheme.textMuted),
        filled: true,
        fillColor: Colors.white,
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
      ),
    );
  }
}