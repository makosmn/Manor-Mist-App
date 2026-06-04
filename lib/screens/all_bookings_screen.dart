import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';

class AllBookingsScreen extends StatefulWidget {
  const AllBookingsScreen({super.key});

  @override
  State<AllBookingsScreen> createState() => _AllBookingsScreenState();
}

class _AllBookingsScreenState extends State<AllBookingsScreen> {
  final _searchCtrl    = TextEditingController();
  String _searchQuery  = '';
  String _selectedHall = 'Select Hall';
  bool _filterConfirmed = true;
  bool _filterUpcoming  = true;
  bool _filterCancelled = false;
  List<Map<String, dynamic>> _allBookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final bookings = await DatabaseService.instance.getAllBookings();
    setState(() {
      _allBookings = bookings;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    return _allBookings.where((b) {
      final hall = (b['hallName'] ?? b['hall'] ?? '').toString();
      final user = (b['user'] ?? b['userName'] ?? '').toString();
      final matchSearch =
          hall.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              user.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchStatus =
          (_filterConfirmed && b['status'] == 'Confirmed') ||
              (_filterUpcoming  && b['status'] == 'Upcoming') ||
              (_filterCancelled && b['status'] == 'Cancelled');
      return matchSearch && matchStatus;
    }).toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed': return Colors.blue;
      case 'Upcoming':  return Colors.orange;
      case 'Cancelled': return Colors.red;
      default:          return AppTheme.textMuted;
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              Text('Hall',
                  style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedHall,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                    const BorderSide(color: Color(0xFFD4C4B8)),
                  ),
                ),
                items: [
                  'Select Hall',
                  'Grand Glass House',
                  'Momentum Hall',
                  'Meadow Hall'
                ]
                    .map((h) => DropdownMenuItem(
                    value: h,
                    child: Text(h,
                        style:
                        GoogleFonts.montserrat(fontSize: 12))))
                    .toList(),
                onChanged: (v) => setModalState(
                        () => _selectedHall = v ?? 'Select Hall'),
              ),
              const SizedBox(height: 16),
              Text('Status',
                  style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
              const SizedBox(height: 8),
              _StatusCheckbox(
                  label: 'Confirmed',
                  value: _filterConfirmed,
                  onChanged: (v) => setModalState(
                          () => _filterConfirmed = v ?? true)),
              _StatusCheckbox(
                  label: 'Upcoming',
                  value: _filterUpcoming,
                  onChanged: (v) => setModalState(
                          () => _filterUpcoming = v ?? true)),
              _StatusCheckbox(
                  label: 'Cancelled',
                  value: _filterCancelled,
                  onChanged: (v) => setModalState(
                          () => _filterCancelled = v ?? false)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _filterConfirmed = true;
                          _filterUpcoming  = true;
                          _filterCancelled = false;
                          _selectedHall    = 'Select Hall';
                        });
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: Color(0xFFD4C4B8)),
                        shape: const StadiumBorder(),
                      ),
                      child: Text('Reset',
                          style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: AppTheme.textDark)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                        _showSimpleSuccess(
                            'Filter has successfully\nbeen applied.');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        shape: const StadiumBorder(),
                      ),
                      child: Text('Apply Filters',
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
      ),
    );
  }

  void _showBookingDetail(
      BuildContext context, Map<String, dynamic> booking) {
    final hall  = booking['hallName'] ?? booking['hall'] ?? '';
    final user  = booking['user'] ?? booking['userName'] ?? '';
    final total = (booking['totalPrice'] ?? booking['total'] ?? 0);

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Booking #${booking['id']}',
                  style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              Text(hall,
                  style: GoogleFonts.montserrat(
                      fontSize: 13, color: AppTheme.textMuted)),
              Text(user,
                  style: GoogleFonts.montserrat(
                      fontSize: 13, color: AppTheme.textMuted)),
              const SizedBox(height: 16),
              _detailField('Booking Payment:',
                  'RM ${total.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _detailField('Status:', booking['status']),
              const SizedBox(height: 8),
              _detailField('Date Of Event:', booking['date']),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showCancelConfirm(context, booking);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[300],
                        shape: const StadiumBorder(),
                      ),
                      child: Text('Cancel Booking',
                          style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showProceedConfirm(context, booking);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: const StadiumBorder(),
                      ),
                      child: Text('Proceed',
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

  void _showCancelConfirm(
      BuildContext context, Map<String, dynamic> booking) {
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
              Text(
                'Are you sure you want to\ncancel this booking?',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textDark),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final id = booking['id'] as int;
                        await DatabaseService.instance
                            .updateBookingStatus(id, 'Cancelled');
                        await _loadBookings();
                        if (context.mounted) {
                          Navigator.pop(context);
                          _showSimpleSuccess(
                              'Booking has successfully\nbeen cancelled.');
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

  void _showProceedConfirm(
      BuildContext context, Map<String, dynamic> booking) {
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
              Text(
                'Are you sure you want to\nproceed with this booking?',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textDark),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final id = booking['id'] as int;
                        await DatabaseService.instance
                            .updateBookingStatus(id, 'Confirmed');
                        await _loadBookings();
                        if (context.mounted) {
                          Navigator.pop(context);
                          _showSimpleSuccess(
                              'Booking has successfully\nbeen confirmed.');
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

  void _showSimpleSuccess(String message) {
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

  Widget _detailField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.montserrat(
                fontSize: 12, color: AppTheme.textMuted)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F0E8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD4C4B8)),
          ),
          child: Text(value,
              style: GoogleFonts.montserrat(
                  fontSize: 13, color: AppTheme.textDark)),
        ),
      ],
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
          icon: const Icon(Icons.arrow_back,
              color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('All Bookings',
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
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) =>
                      setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search Bookings',
                    hintStyle: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: AppTheme.textMuted),
                    prefixIcon: const Icon(Icons.search,
                        color: AppTheme.textMuted),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: Color(0xFFD4C4B8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: Color(0xFFD4C4B8)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _showFilterSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      shape: const StadiumBorder(),
                    ),
                    child: Text('Filter',
                        style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
              child: Text('No bookings found',
                  style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppTheme.textMuted)),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16),
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final b = _filtered[index];
                final hall = b['hallName'] ??
                    b['hall'] ?? '';
                final user = b['user'] ??
                    b['userName'] ?? '';
                return GestureDetector(
                  onTap: () =>
                      _showBookingDetail(context, b),
                  child: Container(
                    margin: const EdgeInsets.only(
                        bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(10),
                      border: Border.all(
                          color:
                          const Color(0xFFE8DDD5)),
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text('Booking #${b['id']}',
                                style:
                                GoogleFonts.montserrat(
                                    fontSize: 13,
                                    fontWeight:
                                    FontWeight.w700,
                                    color: AppTheme
                                        .textDark)),
                            Text(hall,
                                style:
                                GoogleFonts.montserrat(
                                    fontSize: 12,
                                    color: AppTheme
                                        .textMuted)),
                            Text(user,
                                style:
                                GoogleFonts.montserrat(
                                    fontSize: 12,
                                    color: AppTheme
                                        .textMuted)),
                            Text(b['date'],
                                style:
                                GoogleFonts.montserrat(
                                    fontSize: 11,
                                    color: AppTheme
                                        .textMuted)),
                          ],
                        ),
                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusColor(
                                b['status'])
                                .withOpacity(0.1),
                            borderRadius:
                            BorderRadius.circular(99),
                          ),
                          child: Text(b['status'],
                              style: GoogleFonts.montserrat(
                                  fontSize: 11,
                                  fontWeight:
                                  FontWeight.w600,
                                  color: _statusColor(
                                      b['status']))),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCheckbox extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _StatusCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
            value: value,
            activeColor: AppTheme.accent,
            onChanged: onChanged),
        Text(label,
            style: GoogleFonts.montserrat(
                fontSize: 13, color: AppTheme.textDark)),
      ],
    );
  }
}