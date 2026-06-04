import 'package:flutter/material.dart';

import 'package:manor_mist/screens/guest_home_screen.dart';
import 'package:manor_mist/screens/venues_screen.dart';
import 'package:manor_mist/screens/login_screen.dart';
import 'package:manor_mist/screens/register_screen.dart';
import 'package:manor_mist/screens/user_home_screen.dart';
import 'package:manor_mist/screens/hall_detail_screen.dart';
import 'package:manor_mist/screens/booking_screen.dart';
import 'package:manor_mist/screens/my_bookings_screen.dart';
import 'package:manor_mist/screens/admin_dashboard_screen.dart';
import 'package:manor_mist/screens/info_screen.dart';
import 'package:manor_mist/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  runApp(const ManorMistApp());
}

class ManorMistApp extends StatelessWidget {
  const ManorMistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manor Mist',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/',
      routes: {
        '/':            (context) => const GuestHomeScreen(),
        '/venues':      (context) => const VenuesScreen(),
        '/login':       (context) => const LoginScreen(),
        '/register':    (context) => const RegisterScreen(),
        '/home':        (context) => const UserHomeScreen(),
        '/hall-detail': (context) => const HallDetailScreen(hall: {}),
        '/booking':     (context) => const BookingScreen(),
        '/my-bookings': (context) => const MyBookingsScreen(),
        '/admin':       (context) => const AdminDashboardScreen(),
        '/info':        (context) => const InfoScreen(),
      },
    );
  }
}