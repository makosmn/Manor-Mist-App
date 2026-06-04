import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/screens/hall_detail_screen.dart';
import 'package:manor_mist/screens/my_bookings_screen.dart';
import 'package:manor_mist/services/database_service.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int? _minCapacity;
  int? _maxCapacity;
  String _amenityFilter = 'Any';

  List<Map<String, dynamic>> _allHalls = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHalls();
  }

  Future<void> _loadHalls() async {
    final halls = await DatabaseService.instance.getHalls();
    setState(() {
      _allHalls = halls.map((h) => {
        ...h,
        'amenities': (h['amenities'] as String).isEmpty
            ? <String>[]
            : (h['amenities'] as String).split(','),
      }).toList();
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _filteredHalls {
    return _allHalls.where((hall) {
      final matchesSearch = hall['name']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      final matchesMin =
          _minCapacity == null || hall['capacity'] >= _minCapacity!;
      final matchesMax =
          _maxCapacity == null || hall['capacity'] <= _maxCapacity!;
      final matchesAmenity = _amenityFilter == 'Any' ||
          (hall['amenities'] as List).contains(_amenityFilter);
      return matchesSearch && matchesMin && matchesMax && matchesAmenity;
    }).toList();
  }

  void _showFilterSheet() {
    showDialog(
      context: context,
      builder: (_) => _FilterDialog(
        minCapacity: _minCapacity,
        maxCapacity: _maxCapacity,
        amenity: _amenityFilter,
        onApply: (min, max, amenity) {
          setState(() {
            _minCapacity = min;
            _maxCapacity = max;
            _amenityFilter = amenity;
          });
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
        automaticallyImplyLeading: false,
        title: Image.asset('assets/images/logo.png',
            height: 36, fit: BoxFit.contain),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: AppTheme.textDark),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'Event Halls Booking',
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.montserrat(
                  fontSize: 13, color: AppTheme.textDark),
              decoration: InputDecoration(
                hintText: 'Search halls...',
                hintStyle: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textMuted),
                prefixIcon:
                const Icon(Icons.search, color: AppTheme.textMuted),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 12),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                  BorderSide(color: AppTheme.accent, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredHalls.isEmpty
                ? Center(
              child: Text('No halls available.',
                  style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppTheme.textMuted)),
            )
                : ListView.builder(
              padding:
              const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filteredHalls.length,
              itemBuilder: (context, index) {
                final hall = _filteredHalls[index];
                return _HallListTile(
                  hall: hall,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          HallDetailScreen(hall: hall),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MyBookingsScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Show My Bookings',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Hall list tile
// ─────────────────────────────────────────────
class _HallListTile extends StatelessWidget {
  final Map<String, dynamic> hall;
  final VoidCallback onTap;

  const _HallListTile({required this.hall, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE8DDD5)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                hall['image'],
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  color: const Color(0xFFD7C4B0),
                  child: const Icon(Icons.image_outlined,
                      color: Color(0xFF8D6E63)),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hall['name'],
                      style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  Text('Capacity: ${hall['capacity']}',
                      style: GoogleFonts.montserrat(
                          fontSize: 12, color: AppTheme.textMuted)),
                  Text(
                      'Price: RM ${(hall['price'] as num).toStringAsFixed(2)}/hr',
                      style: GoogleFonts.montserrat(
                          fontSize: 12, color: AppTheme.textMuted)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward,
                color: AppTheme.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Filter dialog — unchanged
// ─────────────────────────────────────────────
class _FilterDialog extends StatefulWidget {
  final int? minCapacity;
  final int? maxCapacity;
  final String amenity;
  final Function(int?, int?, String) onApply;

  const _FilterDialog({
    required this.minCapacity,
    required this.maxCapacity,
    required this.amenity,
    required this.onApply,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  late TextEditingController _minCtrl;
  late TextEditingController _maxCtrl;
  late String _selectedAmenity;

  final List<String> _amenities = [
    'Any',
    'Catering & Kitchen Facilities',
    'Furniture & Setup',
    'Event Coordinator',
    'Audio-Visual (AV) & Lighting',
  ];

  @override
  void initState() {
    super.initState();
    _minCtrl = TextEditingController(
        text: widget.minCapacity?.toString() ?? '');
    _maxCtrl = TextEditingController(
        text: widget.maxCapacity?.toString() ?? '');
    _selectedAmenity = widget.amenity;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter Halls',
                style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark)),
            const SizedBox(height: 16),
            Text('Minimum Capacity',
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            _filterField(_minCtrl, 'e.g. 100'),
            const SizedBox(height: 12),
            Text('Maximum Capacity',
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            _filterField(_maxCtrl, 'e.g. 500'),
            const SizedBox(height: 12),
            Text('Amenity',
                style: GoogleFonts.montserrat(
                    fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedAmenity,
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
              items: _amenities
                  .map((a) => DropdownMenuItem(
                  value: a,
                  child: Text(a,
                      style: GoogleFonts.montserrat(fontSize: 12))))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _selectedAmenity = v ?? 'Any'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      shape: const StadiumBorder(),
                      side: const BorderSide(
                          color: Color(0xFFD4C4B8)),
                    ),
                    child: Text('Cancel',
                        style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: AppTheme.textDark)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(
                        int.tryParse(_minCtrl.text),
                        int.tryParse(_maxCtrl.text),
                        _selectedAmenity,
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      shape: const StadiumBorder(),
                    ),
                    child: Text('Apply',
                        style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      style: GoogleFonts.montserrat(
          fontSize: 13, color: AppTheme.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.montserrat(
            fontSize: 13, color: AppTheme.textMuted),
        filled: true,
        fillColor: Colors.white,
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
    );
  }
}