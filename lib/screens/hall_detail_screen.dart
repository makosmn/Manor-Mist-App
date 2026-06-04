import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/screens/date_time_screen.dart';

class HallDetailScreen extends StatelessWidget {
  final Map<String, dynamic> hall;

  const HallDetailScreen({super.key, required this.hall});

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
        title: Text(
          hall['name'],
          style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hall image
            Image.asset(
              hall['image'],
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                color: const Color(0xFFD7C4B0),
                child: const Center(
                    child: Icon(Icons.image_outlined,
                        size: 48, color: Color(0xFF8D6E63))),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hall name
                  Text(hall['name'],
                      style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 10),

                  Text('Capacity: ${hall['capacity']}',
                      style: GoogleFonts.montserrat(
                          fontSize: 14, color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  Text(
                      'Base Price: RM ${hall['price'].toStringAsFixed(2)}/hr',
                      style: GoogleFonts.montserrat(
                          fontSize: 14, color: AppTheme.textDark)),
                  const SizedBox(height: 20),

                  // Amenities
                  Text('Amenities:',
                      style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 8),
                  ...(hall['amenities'] as List).map(
                        (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.circle,
                              size: 6, color: AppTheme.accent),
                          const SizedBox(width: 8),
                          Text(a,
                              style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: AppTheme.textDark)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Proceed button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DateTimeScreen(hall: hall),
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
          ],
        ),
      ),
    );
  }
}