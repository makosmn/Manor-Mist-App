import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/screens/addons_screen.dart';

class DateTimeScreen extends StatefulWidget {
  final Map<String, dynamic> hall;

  const DateTimeScreen({super.key, required this.hall});

  @override
  State<DateTimeScreen> createState() => _DateTimeScreenState();
}

class _DateTimeScreenState extends State<DateTimeScreen> {
  DateTime _selectedDay = DateTime.now();
  String? _selectedSlot;
  bool _showCalendar = false;

  final List<String> _timeSlots = [
    '10:00 AM - 12:00 PM',
    '12:00 PM - 2:00 PM',
    '2:00 PM - 4:00 PM',
    '4:00 PM - 6:00 PM',
    '7:00 PM - 9:00 PM',
  ];

  String get _formattedDate =>
      '${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}';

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
        title: Text('Date & Time',
            style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date row with calendar icon
            GestureDetector(
              onTap: () => setState(() => _showCalendar = !_showCalendar),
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
                    Text(_formattedDate,
                        style: GoogleFonts.montserrat(
                            fontSize: 14, color: AppTheme.textDark)),
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppTheme.textMuted),
                  ],
                ),
              ),
            ),

            // Calendar popup
            if (_showCalendar) ...[
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD4C4B8)),
                ),
                child: Column(
                  children: [
                    TableCalendar(
                      firstDay: DateTime.now(),
                      lastDay: DateTime.now()
                          .add(const Duration(days: 365)),
                      focusedDay: _selectedDay,
                      selectedDayPredicate: (d) =>
                          isSameDay(d, _selectedDay),
                      onDaySelected: (selected, focused) {
                        setState(() => _selectedDay = selected);
                      },
                      calendarStyle: CalendarStyle(
                        selectedDecoration: const BoxDecoration(
                          color: AppTheme.accent,
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        defaultTextStyle: GoogleFonts.montserrat(
                            fontSize: 12, color: AppTheme.textDark),
                        weekendTextStyle: GoogleFonts.montserrat(
                            fontSize: 12, color: AppTheme.textDark),
                      ),
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () =>
                                setState(() => _showCalendar = false),
                            child: Text('Cancel',
                                style: GoogleFonts.montserrat(
                                    fontSize: 13,
                                    color: AppTheme.textMuted)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () =>
                                setState(() => _showCalendar = false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accent,
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20),
                            ),
                            child: Text('OK',
                                style: GoogleFonts.montserrat(
                                    fontSize: 13, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),
            Text('Select Your Time Slot',
                style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 12),

            // Time slots
            Expanded(
              child: ListView.builder(
                itemCount: _timeSlots.length,
                itemBuilder: (context, index) {
                  final slot = _timeSlots[index];
                  final isSelected = slot == _selectedSlot;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedSlot = slot),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.accent
                              : const Color(0xFFD4C4B8),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(slot,
                              style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: AppTheme.textDark)),
                          if (isSelected)
                            const Icon(Icons.check,
                                size: 18, color: AppTheme.accent),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Proceed button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _selectedSlot == null
                    ? null
                    : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddonsScreen(
                      hall: widget.hall,
                      date: _formattedDate,
                      timeSlot: _selectedSlot!,
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  disabledBackgroundColor:
                  AppTheme.accent.withOpacity(0.4),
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