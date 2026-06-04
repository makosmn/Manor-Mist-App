import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/utils/booking_store.dart';
import 'package:manor_mist/services/database_service.dart';
import 'package:manor_mist/utils/session_store.dart';
import 'package:manor_mist/screens/my_bookings_screen.dart';

class BookingSummaryScreen extends StatelessWidget {
  final Map<String, dynamic> hall;
  final String date;
  final String timeSlot;
  final List<Map<String, dynamic>> selectedAddons;
  final double totalPrice;

  const BookingSummaryScreen({
    super.key,
    required this.hall,
    required this.date,
    required this.timeSlot,
    required this.selectedAddons,
    required this.totalPrice,
  });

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
        title: Text('Booking Summary',
            style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8DDD5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hall['name'],
                      style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 10),
                  _SummaryRow('Date:', date),
                  _SummaryRow('Time:', timeSlot),
                  const SizedBox(height: 10),
                  Text('Selected Service:',
                      style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  ...selectedAddons.map((a) => Text(
                    a['name'],
                    style: GoogleFonts.montserrat(
                        fontSize: 13, color: AppTheme.textMuted),
                  )),
                  const SizedBox(height: 10),
                  _SummaryRow('Final Price:',
                      'RM ${totalPrice.toStringAsFixed(2)}'),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showConfirmationPopup(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                ),
                child: Text('Confirm Booking',
                    style: GoogleFonts.montserrat(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _showConfirmationPopup(BuildContext context) async {
    final addonNames = selectedAddons
        .map((a) => a['name'] as String)
        .toList();
    final hallPrice = hall['price'] as double;

    // Save to SQLite database
    await DatabaseService.instance.addBooking(
      userId: SessionStore.userId ?? 0,
      hallName: hall['name'],
      date: date,
      time: timeSlot,
      addons: addonNames,
      totalPrice: totalPrice,
      hallPrice: hallPrice,
    );

    // Also save to local BookingStore for current session display
    BookingStore.addBooking(
      hall: hall['name'],
      date: date,
      time: timeSlot,
      addons: addonNames,
      total: totalPrice,
      hallPrice: hallPrice,
    );

    if (!context.mounted) return;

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
              Text('BOOKING CONFIRMED',
                  style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              const SizedBox(height: 12),
              Text(
                'Your booking for ${hall['name']} on $date, $timeSlot has been confirmed.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        side: const BorderSide(
                            color: Color(0xFFD4C4B8)),
                      ),
                      child: Text('OK',
                          style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: AppTheme.textDark)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const MyBookingsScreen()),
                              (route) => route.isFirst,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        shape: const StadiumBorder(),
                      ),
                      child: Text('Show My Bookings',
                          style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(label,
              style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark)),
          const SizedBox(width: 8),
          Text(value,
              style: GoogleFonts.montserrat(
                  fontSize: 13, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}