import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';
import 'package:manor_mist/screens/manage_halls_screen.dart';
import 'package:manor_mist/screens/manage_users_screen.dart';
import 'package:manor_mist/screens/all_bookings_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _totalHalls = 0;
  int _activeBookings = 0;
  int _totalUsers = 0;
  List<Map<String, dynamic>> _recentUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final hallCount    = await DatabaseService.instance.getActiveHallCount();
    final bookingCount = await DatabaseService.instance.getActiveBookingCount();
    final userCount    = await DatabaseService.instance.getUserCount();
    final users        = await DatabaseService.instance.getAllUsers();

    setState(() {
      _totalHalls     = hallCount;
      _activeBookings = bookingCount;
      _totalUsers     = userCount;
      _recentUsers    = users;
      _isLoading      = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Admin Dashboard',
            style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.textDark),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/', (route) => false),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Stats card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8DDD5)),
              ),
              child: Column(
                children: [
                  Text('Total Halls',
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textMuted)),
                  Text('$_totalHalls',
                      style: GoogleFonts.montserrat(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatItem(
                        label: 'Active Bookings',
                        value: '$_activeBookings',
                      ),
                      Container(
                          width: 1,
                          height: 40,
                          color: const Color(0xFFE8DDD5)),
                      _StatItem(
                        label: 'Users',
                        value: '$_totalUsers',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Quick Actions ──
            Text('Quick Actions',
                style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: 'Manage Halls',
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ManageHallsScreen()),
                      );
                      _loadStats();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionButton(
                    label: 'Manage Users',
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ManageUsersScreen()),
                      );
                      _loadStats();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ActionButton(
              label: 'View Bookings',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AllBookingsScreen()),
                );
                _loadStats();
              },
            ),
            const SizedBox(height: 24),

            // ── Recent Users ──
            Text('Registered Users',
                style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8DDD5)),
              ),
              child: _recentUsers.isEmpty
                  ? Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text('No users yet',
                      style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: AppTheme.textMuted)),
                ),
              )
                  : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentUsers.length,
                separatorBuilder: (_, __) => const Divider(
                    height: 1, color: Color(0xFFE8DDD5)),
                itemBuilder: (context, index) {
                  final u = _recentUsers[index];
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFD7C4B0),
                      child: Icon(Icons.person_outline,
                          color: AppTheme.accent),
                    ),
                    title: Text(u['name'],
                        style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark)),
                    subtitle: Text(u['email'],
                        style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: AppTheme.textMuted)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: GoogleFonts.montserrat(
                fontSize: 12, color: AppTheme.textMuted)),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.montserrat(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark)),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _ActionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accent,
          shape: const StadiumBorder(),
        ),
        child: Text(label,
            style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ),
    );
  }
}