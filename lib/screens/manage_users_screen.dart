import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  static const List<String> _hallOptions = [
    '-', 'Grand Glass House', 'Momentum Hall', 'Meadow Hall'
  ];
  static const List<String> _paymentOptions = [
    '-', 'Paid', 'Pending', 'Refunded'
  ];
  static const List<String> _timeSlots = [
    '-',
    '10:00 AM - 12:00 PM',
    '12:00 PM - 2:00 PM',
    '2:00 PM - 4:00 PM',
    '4:00 PM - 6:00 PM',
    '7:00 PM - 9:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final users = await DatabaseService.instance.getAllUsers();
    setState(() {
      _users = users;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered => _users
      .where((u) => u['name']
      .toString()
      .toLowerCase()
      .contains(_searchQuery.toLowerCase()))
      .toList();

  Future<void> _openEditSheet(Map<String, dynamic> user) async {
    final userId = user['id'] as int;
    final bookings = await DatabaseService.instance.getUserBookings(userId);
    Map<String, dynamic>? latestBooking;
    for (final b in bookings) {
      if (b['status'] != 'Cancelled') {
        latestBooking = b;
        break;
      }
    }
    if (!mounted) return;
    _showEditUserSheet(user, latestBooking);
  }

  void _showEditUserSheet(
      Map<String, dynamic> user, Map<String, dynamic>? booking) {
    final nameCtrl  = TextEditingController(text: user['name'] ?? '');
    final emailCtrl = TextEditingController(text: user['email'] ?? '');

    final String existingDate = booking?['date'] ?? '-';
    final String existingTime = booking?['time'] ?? '-';
    final String existingHall =
        booking?['hallName'] ?? booking?['hall'] ?? '-';
    final List existingAddons = booking?['addons'] ?? [];
    final double existingTotal =
    (booking?['totalPrice'] ?? booking?['total'] ?? 0.0) is num
        ? (booking?['totalPrice'] ?? booking?['total'] ?? 0.0).toDouble()
        : 0.0;

    String formattedDate   = existingDate;
    bool showCalendar      = false;
    DateTime focusedDay    = DateTime.now();

    String selectedHall =
    _hallOptions.contains(existingHall) ? existingHall : '-';
    String selectedTimeSlot =
    _timeSlots.contains(existingTime) ? existingTime : '-';
    String selectedPayment = '-';

    final List<Map<String, dynamic>> editAddons = [
      {
        'name': 'Stage',
        'price': 350.0,
        'selected': existingAddons.contains('Stage'),
      },
      {
        'name': 'Videographer',
        'price': 600.0,
        'selected': existingAddons.contains('Videographer'),
      },
      {
        'name': 'Decoration',
        'price': 400.0,
        'selected': existingAddons.contains('Decoration'),
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          double hallPrice = 0;
          if (selectedHall == 'Grand Glass House') hallPrice = 5000;
          else if (selectedHall == 'Momentum Hall') hallPrice = 2500;
          else if (selectedHall == 'Meadow Hall')   hallPrice = 700;

          final addonTotal = editAddons
              .where((a) => a['selected'] == true)
              .fold(0.0, (sum, a) => sum + (a['price'] as double));
          final total = hallPrice > 0 ? hallPrice + addonTotal : existingTotal;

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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const CircleAvatar(
                    radius: 36,
                    backgroundColor: Color(0xFFD7C4B0),
                    child: Icon(Icons.person,
                        size: 36, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 12),
                  Text('Edit User Profile',
                      style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 16),

                  _fieldLabel('Full Name'),
                  _inputField(nameCtrl, 'Enter Name'),
                  const SizedBox(height: 12),

                  _fieldLabel('Email'),
                  _inputField(emailCtrl, 'Enter Email',
                      type: TextInputType.emailAddress),
                  const SizedBox(height: 12),

                  _fieldLabel('Hall Booking'),
                  _dropdownField(
                    value: selectedHall,
                    items: _hallOptions,
                    onChanged: (v) => setSheet(() => selectedHall = v!),
                  ),
                  const SizedBox(height: 12),

                  _fieldLabel('Date Booking'),
                  GestureDetector(
                    onTap: () =>
                        setSheet(() => showCalendar = !showCalendar),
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
                            formattedDate == '-'
                                ? 'Select Date'
                                : formattedDate,
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: formattedDate == '-'
                                  ? AppTheme.textMuted
                                  : AppTheme.textDark,
                            ),
                          ),
                          const Icon(Icons.calendar_today_outlined,
                              size: 18, color: AppTheme.textMuted),
                        ],
                      ),
                    ),
                  ),

                  if (showCalendar) ...[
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
                            focusedDay: focusedDay,
                            selectedDayPredicate: (d) =>
                            formattedDate != '-'
                                ? isSameDay(d, _parseDate(formattedDate))
                                : false,
                            enabledDayPredicate: (day) {
                              final today = DateTime.now();
                              return !day.isBefore(DateTime(
                                  today.year, today.month, today.day));
                            },
                            onDaySelected: (selected, focused) {
                              setSheet(() {
                                focusedDay = focused;
                                formattedDate =
                                '${selected.day}/${selected.month}/${selected.year}';
                                showCalendar = false;
                              });
                            },
                            calendarStyle: CalendarStyle(
                              selectedDecoration: const BoxDecoration(
                                  color: AppTheme.accent,
                                  shape: BoxShape.circle),
                              todayDecoration: BoxDecoration(
                                  color: AppTheme.accent.withOpacity(0.3),
                                  shape: BoxShape.circle),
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
                                      setSheet(() => showCalendar = false),
                                  child: Text('Cancel',
                                      style: GoogleFonts.montserrat(
                                          fontSize: 13,
                                          color: AppTheme.textMuted)),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () =>
                                      setSheet(() => showCalendar = false),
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

                  _fieldLabel('Time Slot'),
                  _dropdownField(
                    value: selectedTimeSlot,
                    items: _timeSlots,
                    onChanged: (v) => setSheet(() => selectedTimeSlot = v!),
                  ),
                  const SizedBox(height: 12),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Add-on Services',
                        style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark)),
                  ),
                  const SizedBox(height: 8),
                  ...editAddons.asMap().entries.map((entry) {
                    final i = entry.key;
                    final addon = entry.value;
                    return Row(
                      children: [
                        Checkbox(
                          value: addon['selected'],
                          activeColor: AppTheme.accent,
                          onChanged: (v) =>
                              setSheet(() => editAddons[i]['selected'] = v),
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

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Price',
                          style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark)),
                      Text('RM ${total.toStringAsFixed(2)}',
                          style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accent)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _fieldLabel('Payment Status'),
                  _dropdownField(
                    value: selectedPayment,
                    items: _paymentOptions,
                    onChanged: (v) => setSheet(() => selectedPayment = v!),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: const StadiumBorder(),
                          ),
                          child: Text('Cancel',
                              style: GoogleFonts.montserrat(
                                  fontSize: 13, color: Colors.red)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (booking != null) {
                              final id = booking['id'] as int;
                              final selectedAddonNames = editAddons
                                  .where((a) => a['selected'] == true)
                                  .map((a) => a['name'] as String)
                                  .toList();
                              await DatabaseService.instance.updateBooking(id, {
                                'date': formattedDate == '-'
                                    ? booking['date']
                                    : formattedDate,
                                'time': selectedTimeSlot == '-'
                                    ? booking['time']
                                    : selectedTimeSlot,
                                'hallName': selectedHall == '-'
                                    ? (booking['hallName'] ?? booking['hall'])
                                    : selectedHall,
                                'addons': selectedAddonNames,
                                'totalPrice': total,
                              });
                            }
                            if (ctx.mounted) {
                              Navigator.pop(context);
                              _showSuccessPopup(
                                  'User profile has\nsuccessfully been updated.');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accent,
                            shape: const StadiumBorder(),
                          ),
                          child: Text('Save Changes',
                              style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  DateTime _parseDate(String dateStr) {
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        return DateTime(int.parse(parts[2]), int.parse(parts[1]),
            int.parse(parts[0]));
      }
    } catch (_) {}
    return DateTime.now();
  }

  void _showDeleteConfirm(int userId, String name) {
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
              const Icon(Icons.warning_amber_rounded,
                  color: Colors.red, size: 40),
              const SizedBox(height: 12),
              Text(
                'Are you sure you want to\ndelete "$name"?',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    fontSize: 14, color: AppTheme.textDark),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await DatabaseService.instance.deleteUser(userId);
                        await _loadUsers();
                        if (context.mounted) {
                          Navigator.pop(context);
                          _showSuccessPopup(
                              'User has been\nsuccessfully deleted.');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: const StadiumBorder()),
                      child: Text('Yes',
                          style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: const StadiumBorder()),
                      child: Text('No',
                          style: GoogleFonts.montserrat(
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

  void _showSuccessPopup(String message) {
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
              const Icon(Icons.check_circle_outline,
                  color: Colors.green, size: 40),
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
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: GoogleFonts.montserrat(
              fontSize: 13, color: AppTheme.textDark)),
    ),
  );

  Widget _inputField(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text,
        bool obscure = false}) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        obscureText: obscure,
        style: GoogleFonts.montserrat(fontSize: 13, color: AppTheme.textDark),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.montserrat(
              fontSize: 13, color: AppTheme.textMuted),
          filled: true,
          fillColor: const Color(0xFFF5F0E8),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD4C4B8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD4C4B8)),
          ),
        ),
      );

  Widget _dropdownField({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) =>
      DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF5F0E8),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD4C4B8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD4C4B8)),
          ),
        ),
        items: items
            .map((item) => DropdownMenuItem(
            value: item,
            child: Text(item,
                style: GoogleFonts.montserrat(fontSize: 13))))
            .toList(),
        onChanged: onChanged,
      );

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
        title: Text('Manage Users',
            style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search Users',
                hintStyle: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textMuted),
                prefixIcon: const Icon(Icons.search,
                    color: AppTheme.textMuted),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 10),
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
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8DDD5)),
              ),
              child: _filtered.isEmpty
                  ? Center(
                child: Text('No users found',
                    style: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: AppTheme.textMuted)),
              )
                  : ListView.separated(
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const Divider(
                    height: 1, color: Color(0xFFE8DDD5)),
                itemBuilder: (context, index) {
                  final user = _filtered[index];
                  final userId = user['id'] as int;
                  final name = user['name'] as String;
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFD7C4B0),
                      child: Icon(Icons.person_outline,
                          color: AppTheme.accent),
                    ),
                    title: Text(name,
                        style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark)),
                    subtitle: Text(user['email'] ?? '',
                        style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: AppTheme.textMuted)),
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert,
                          color: AppTheme.textMuted, size: 20),
                      onSelected: (value) {
                        if (value == 'edit') {
                          _openEditSheet(user);
                        } else if (value == 'delete') {
                          _showDeleteConfirm(userId, name);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(children: [
                            const Icon(Icons.edit_outlined,
                                color: AppTheme.accent, size: 18),
                            const SizedBox(width: 8),
                            Text('Edit',
                                style: GoogleFonts.montserrat(
                                    fontSize: 13,
                                    color: AppTheme.accent)),
                          ]),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(children: [
                            const Icon(Icons.delete_outline,
                                color: Colors.red, size: 18),
                            const SizedBox(width: 8),
                            Text('Delete',
                                style: GoogleFonts.montserrat(
                                    fontSize: 13,
                                    color: Colors.red)),
                          ]),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}