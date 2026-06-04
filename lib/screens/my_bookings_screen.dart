import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';
import 'package:manor_mist/utils/session_store.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  static const List<String> _timeSlots = [
    '10:00 AM - 12:00 PM',
    '12:00 PM - 2:00 PM',
    '2:00 PM - 4:00 PM',
    '4:00 PM - 6:00 PM',
    '7:00 PM - 9:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final userId = SessionStore.userId ?? 0;
    final bookings = await DatabaseService.instance.getUserBookings(userId);
    setState(() {
      _bookings = bookings;
      _isLoading = false;
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Upcoming':  return Colors.green;
      case 'Confirmed': return Colors.blue;
      case 'Cancelled': return Colors.red;
      default:          return AppTheme.textMuted;
    }
  }

  void _cancelBooking(int index) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Are you sure you want to\ncancel this booking?',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(fontSize: 14, color: AppTheme.textDark),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        final id = _bookings[index]['id'] as int;
                        await DatabaseService.instance.cancelBooking(id);
                        await _loadBookings();
                        _showCancelledSuccess();
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: const StadiumBorder()),
                      child: Text('YES',
                          style: GoogleFonts.montserrat(
                              color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: const StadiumBorder()),
                      child: Text('NO',
                          style: GoogleFonts.montserrat(
                              color: Colors.white, fontWeight: FontWeight.w600)),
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

  void _showCancelledSuccess() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Booking Cancelled',
                  style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              const SizedBox(height: 8),
              Text(
                'Your booking has been\ncancelled successfully.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(fontSize: 12, color: AppTheme.textMuted),
              ),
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
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editBooking(int index) {
    final booking = _bookings[index];
    final double hallPrice = (booking['hallPrice'] as num?)?.toDouble() ?? 0.0;

    // Parse existing date
    DateTime selectedDate = DateTime.now();
    String formattedDate = booking['date'] ?? '-';
    bool showCalendar = false;

    // Parse existing time slot
    String selectedTimeSlot = booking['time'] ?? _timeSlots[0];
    if (!_timeSlots.contains(selectedTimeSlot)) selectedTimeSlot = _timeSlots[0];

    final List<Map<String, dynamic>> editAddons = [
      {
        'name': 'Stage',
        'price': 350.0,
        'selected': (booking['addons'] as List).contains('Stage'),
      },
      {
        'name': 'Videographer',
        'price': 600.0,
        'selected': (booking['addons'] as List).contains('Videographer'),
      },
      {
        'name': 'Decoration',
        'price': 400.0,
        'selected': (booking['addons'] as List).contains('Decoration'),
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditBookingSheet(
        booking: booking,
        initialDate: formattedDate,
        initialTimeSlot: selectedTimeSlot,
        timeSlots: _timeSlots,
        addons: editAddons,
        hallPrice: hallPrice,
        onSave: (newDate, newTime, newAddons, newTotal) async {
          final id = booking['id'] as int;
          await DatabaseService.instance.updateBooking(id, {
            'date': newDate,
            'time': newTime,
            'addons': newAddons,
            'totalPrice': newTotal,
          });
          await _loadBookings();
        },
      ),
    );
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
        title: Text('My Bookings',
            style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: AppTheme.textDark),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/', (route) => false),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 60, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text('No bookings yet!',
                style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 8),
            Text('Book a hall to see it here.',
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textMuted)),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          final b = _bookings[index];
          final isCancelled = b['status'] == 'Cancelled';
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8DDD5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b['hall'] ?? b['hallName'] ?? '',
                    style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                const SizedBox(height: 4),
                Text('${b['date']}, ${b['time']}',
                    style: GoogleFonts.montserrat(
                        fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(height: 4),
                Text(
                    'Total: RM ${((b['total'] ?? b['totalPrice']) as num).toStringAsFixed(2)}',
                    style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accent)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(b['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    b['status'],
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(b['status']),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: isCancelled
                          ? null
                          : () => _editBooking(index),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16),
                        side: BorderSide(
                          color: isCancelled
                              ? Colors.grey[300]!
                              : AppTheme.accent,
                        ),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      child: Text('Edit',
                          style: GoogleFonts.montserrat(
                              fontSize: 12,
                              color: isCancelled
                                  ? Colors.grey
                                  : AppTheme.accent)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: isCancelled
                          ? null
                          : () => _cancelBooking(index),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16),
                        side: BorderSide(
                          color: isCancelled
                              ? Colors.grey[300]!
                              : Colors.red[300]!,
                        ),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      child: Text('Cancel',
                          style: GoogleFonts.montserrat(
                              fontSize: 12,
                              color: isCancelled
                                  ? Colors.grey
                                  : Colors.red)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Edit Booking Sheet — with Calendar + Time Dropdown
// ─────────────────────────────────────────────
class _EditBookingSheet extends StatefulWidget {
  final Map<String, dynamic> booking;
  final String initialDate;
  final String initialTimeSlot;
  final List<String> timeSlots;
  final List<Map<String, dynamic>> addons;
  final double hallPrice;
  final Function(String, String, List<String>, double) onSave;

  const _EditBookingSheet({
    required this.booking,
    required this.initialDate,
    required this.initialTimeSlot,
    required this.timeSlots,
    required this.addons,
    required this.hallPrice,
    required this.onSave,
  });

  @override
  State<_EditBookingSheet> createState() => _EditBookingSheetState();
}

class _EditBookingSheetState extends State<_EditBookingSheet> {
  late List<Map<String, dynamic>> _addons;
  late String _selectedDate;
  late String _selectedTimeSlot;
  bool _showCalendar = false;
  DateTime _focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _addons = widget.addons.map((a) => Map<String, dynamic>.from(a)).toList();
    _selectedDate = widget.initialDate;
    _selectedTimeSlot = widget.initialTimeSlot;
  }

  double get _total {
    final addonTotal = _addons
        .where((a) => a['selected'] == true)
        .fold(0.0, (sum, a) => sum + (a['price'] as double));
    return widget.hallPrice + addonTotal;
  }

  // Parse stored date string back to DateTime for calendar
  DateTime _parseDate(String dateStr) {
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (_) {}
    return DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final parsedDate = _parseDate(_selectedDate);

    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Hall name + price
            Text(widget.booking['hall'] ?? widget.booking['hallName'] ?? '',
                style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark)),
            const SizedBox(height: 4),
            Text('Hall Price: RM ${widget.hallPrice.toStringAsFixed(2)}',
                style: GoogleFonts.montserrat(
                    fontSize: 12, color: AppTheme.textMuted)),
            const SizedBox(height: 16),

            // ── Date — Calendar Picker ──
            Text('Date',
                style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => setState(() => _showCalendar = !_showCalendar),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0E8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD4C4B8)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDate,
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textDark),
                    ),
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppTheme.textMuted),
                  ],
                ),
              ),
            ),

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
                      lastDay: DateTime(2030),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (d) => isSameDay(d, parsedDate),
                      enabledDayPredicate: (day) {
                        final today = DateTime.now();
                        return !day.isBefore(
                            DateTime(today.year, today.month, today.day));
                      },
                      onDaySelected: (selected, focused) {
                        setState(() {
                          _focusedDay = focused;
                          _selectedDate =
                          '${selected.day}/${selected.month}/${selected.year}';
                          _showCalendar = false;
                        });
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
                        disabledTextStyle: GoogleFonts.montserrat(
                            fontSize: 12, color: Colors.grey[400]),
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

            const SizedBox(height: 12),

            // ── Time — Dropdown ──
            Text('Time Slot',
                style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedTimeSlot,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF5F0E8),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                  const BorderSide(color: Color(0xFFD4C4B8)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                  const BorderSide(color: Color(0xFFD4C4B8)),
                ),
              ),
              items: widget.timeSlots
                  .map((slot) => DropdownMenuItem(
                  value: slot,
                  child: Text(slot,
                      style: GoogleFonts.montserrat(fontSize: 13))))
                  .toList(),
              onChanged: (v) => setState(() => _selectedTimeSlot = v!),
            ),

            const SizedBox(height: 16),

            // ── Add-on Services ──
            Text('Add-on Services',
                style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 8),
            ..._addons.asMap().entries.map((entry) {
              final i = entry.key;
              final addon = entry.value;
              return Row(
                children: [
                  Checkbox(
                    value: addon['selected'],
                    activeColor: AppTheme.accent,
                    onChanged: (v) =>
                        setState(() => _addons[i]['selected'] = v),
                  ),
                  Expanded(
                      child: Text(addon['name'],
                          style: GoogleFonts.montserrat(
                              fontSize: 13, color: AppTheme.textDark))),
                  Text(
                      'RM ${(addon['price'] as double).toStringAsFixed(2)}',
                      style: GoogleFonts.montserrat(
                          fontSize: 13, color: AppTheme.textMuted)),
                ],
              );
            }),

            const Divider(height: 24),

            // ── Total ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Price',
                    style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark)),
                Text('RM ${_total.toStringAsFixed(2)}',
                    style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accent)),
              ],
            ),
            const SizedBox(height: 20),

            // ── Save Button ──
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  final selectedNames = _addons
                      .where((a) => a['selected'] == true)
                      .map((a) => a['name'] as String)
                      .toList();
                  await widget.onSave(
                    _selectedDate,
                    _selectedTimeSlot,
                    selectedNames,
                    _total,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    _showSavedSuccess(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                ),
                child: Text('Save Changes',
                    style: GoogleFonts.montserrat(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showSavedSuccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Changes Saved',
                  style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              const SizedBox(height: 8),
              Text(
                'Your booking has been\nupdated successfully.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    fontSize: 12, color: AppTheme.textMuted),
              ),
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
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}