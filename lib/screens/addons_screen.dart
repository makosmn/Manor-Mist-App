import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/screens/booking_summary_screen.dart';

class AddonsScreen extends StatefulWidget {
  final Map<String, dynamic> hall;
  final String date;
  final String timeSlot;

  const AddonsScreen({
    super.key,
    required this.hall,
    required this.date,
    required this.timeSlot,
  });

  @override
  State<AddonsScreen> createState() => _AddonsScreenState();
}

class _AddonsScreenState extends State<AddonsScreen> {
  final List<Map<String, dynamic>> _addons = [
    {'name': 'Stage', 'price': 350.0, 'selected': true},
    {'name': 'Videographer', 'price': 600.0, 'selected': true},
    {'name': 'Decoration', 'price': 400.0, 'selected': true},
  ];

  double get _totalPrice {
    double base = widget.hall['price'] as double;
    double addonsTotal = _addons
        .where((a) => a['selected'] == true)
        .fold(0.0, (sum, a) => sum + (a['price'] as double));
    return base + addonsTotal;
  }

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
        title: Text('Select Add-On Service',
            style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Addons list
            Expanded(
              child: ListView.builder(
                itemCount: _addons.length,
                itemBuilder: (context, index) {
                  final addon = _addons[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border:
                      Border.all(color: const Color(0xFFE8DDD5)),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: addon['selected'],
                          activeColor: AppTheme.accent,
                          onChanged: (v) => setState(
                                  () => _addons[index]['selected'] = v),
                        ),
                        Expanded(
                          child: Text(addon['name'],
                              style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: AppTheme.textDark)),
                        ),
                        Text(
                          'RM ${(addon['price'] as double).toStringAsFixed(2)}',
                          style: GoogleFonts.montserrat(
                              fontSize: 13, color: AppTheme.textDark),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Running total
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE8DDD5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your Total Price:',
                      style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark)),
                  Text('RM ${_totalPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.accent)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Proceed button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingSummaryScreen(
                      hall: widget.hall,
                      date: widget.date,
                      timeSlot: widget.timeSlot,
                      selectedAddons: _addons
                          .where((a) => a['selected'] == true)
                          .toList(),
                      totalPrice: _totalPrice,
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                ),
                child: Text('Proceed',
                    style: GoogleFonts.montserrat(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}