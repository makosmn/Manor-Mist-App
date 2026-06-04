import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manor_mist/utils/app_theme.dart';
import 'package:manor_mist/services/database_service.dart';

// ─────────────────────────────────────────────
// HallData — kept for dashboard count
// ─────────────────────────────────────────────
class HallData {
  static int activeCount = 3; // updated from DB
}

const List<String> _assetPhotos = [
  'assets/images/hall1.jpg',
  'assets/images/hall2.jpg',
  'assets/images/hall3.jpg',
  'assets/images/hall4.jpg',
  'assets/images/hall5.jpg',
  'assets/images/hall6.jpg',
  'assets/images/hall7.jpg',
];

const List<double> _priceOptions = [
  700, 1000, 1500, 2000, 2500, 3000, 3500, 4000, 4500, 5000, 5500, 6000,
];
const List<int> _capacityOptions = [
  100, 150, 200, 250, 300, 350, 400, 450, 500, 550, 600, 700, 800, 900,
];
const List<String> _amenityOptions = [
  'Catering & Kitchen Facilities',
  'Furniture & Setup',
  'Event Coordinator',
  'Audio-Visual (AV) & Lighting',
  'Stage',
  'Decoration',
  'Parking',
];
const List<String> _serviceOptions = [
  'Wedding',
  'Corporate Events',
  'Birthday Party',
  'Conference',
  'Meeting',
  'Gala Dinner',
  'Exhibition',
];
const List<String> _statusOptions = ['Available', 'Full'];

class ManageHallsScreen extends StatefulWidget {
  const ManageHallsScreen({super.key});

  @override
  State<ManageHallsScreen> createState() => _ManageHallsScreenState();
}

class _ManageHallsScreenState extends State<ManageHallsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  String _activeTab = 'ADD';
  List<Map<String, dynamic>> _halls = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHalls();
  }

  Future<void> _loadHalls() async {
    final halls = await DatabaseService.instance.getAllHalls();
    final count = await DatabaseService.instance.getActiveHallCount();
    setState(() {
      _halls = halls;
      HallData.activeCount = count;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _activeHalls => _halls
      .where((h) =>
  (h['archived'] == 0 || h['archived'] == false) &&
      h['name']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()))
      .toList();

  List<Map<String, dynamic>> get _archivedHalls => _halls
      .where((h) => h['archived'] == 1 || h['archived'] == true)
      .toList();

  Future<String?> _pickPhoto(
      BuildContext context, String currentImage) async {
    return showDialog<String>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Choose a Photo',
                  style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _assetPhotos.map((path) {
                  final isSelected = path == currentImage;
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, path),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.accent
                              : const Color(0xFFD4C4B8),
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(path,
                            width: 80, height: 80, fit: BoxFit.cover),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel',
                    style: GoogleFonts.montserrat(
                        fontSize: 13, color: AppTheme.textMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddHallSheet() {
    final nameCtrl      = TextEditingController();
    double selectedPrice    = 700;
    int selectedCapacity    = 100;
    String selectedAmenity  = _amenityOptions[0];
    String selectedService  = _serviceOptions[0];
    String selectedStatus   = 'Available';
    String selectedImage    = _assetPhotos[0];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                _badge('Hall Details'),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final picked =
                        await _pickPhoto(context, selectedImage);
                        if (picked != null) {
                          setSheet(() => selectedImage = picked);
                        }
                      },
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(selectedImage,
                                width: 80, height: 80, fit: BoxFit.cover),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppTheme.accent,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(6),
                                  bottomRight: Radius.circular(8),
                                ),
                              ),
                              child: const Icon(Icons.edit,
                                  size: 12, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _inputField(nameCtrl, 'Hall Name')),
                  ],
                ),
                const SizedBox(height: 12),
                _dropdownLabel('Price Per Hour'),
                _dropdownField<double>(
                  value: selectedPrice,
                  items: _priceOptions,
                  display: (v) => 'RM ${v.toStringAsFixed(0)}/hr',
                  onChanged: (v) => setSheet(() => selectedPrice = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Capacity Per Hall'),
                _dropdownField<int>(
                  value: selectedCapacity,
                  items: _capacityOptions,
                  display: (v) => '$v pax',
                  onChanged: (v) =>
                      setSheet(() => selectedCapacity = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Amenities'),
                _dropdownField<String>(
                  value: selectedAmenity,
                  items: _amenityOptions,
                  display: (v) => v,
                  onChanged: (v) =>
                      setSheet(() => selectedAmenity = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Services'),
                _dropdownField<String>(
                  value: selectedService,
                  items: _serviceOptions,
                  display: (v) => v,
                  onChanged: (v) =>
                      setSheet(() => selectedService = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Status'),
                _dropdownField<String>(
                  value: selectedStatus,
                  items: _statusOptions,
                  display: (v) => v,
                  onChanged: (v) =>
                      setSheet(() => selectedStatus = v!),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (nameCtrl.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Please enter a hall name')));
                            return;
                          }
                          await DatabaseService.instance.addHall({
                            'name': nameCtrl.text,
                            'capacity': selectedCapacity,
                            'price': selectedPrice,
                            'status': selectedStatus,
                            'image': selectedImage,
                            'amenities': selectedAmenity,
                            'services': selectedService,
                            'archived': 0,
                          });
                          await _loadHalls();
                          if (context.mounted) {
                            Navigator.pop(context);
                            _successPopup(
                                'Your Hall has been added successfully.');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          shape: const StadiumBorder(),
                        ),
                        child: Text('Add Hall',
                            style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 10),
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
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditSheet(Map<String, dynamic> hall) {
    final nameCtrl = TextEditingController(text: hall['name']);
    double selectedPrice =
    (hall['price'] as num).toDouble();
    int selectedCapacity = (hall['capacity'] as num).toInt();
    String selectedAmenity = hall['amenities'] as String;
    String selectedService  = hall['services'] as String;
    String selectedStatus   = hall['status'] as String;
    String selectedImage    = hall['image'] as String;

    if (!_priceOptions.contains(selectedPrice))
      selectedPrice = _priceOptions.first;
    if (!_capacityOptions.contains(selectedCapacity))
      selectedCapacity = _capacityOptions.first;
    if (!_amenityOptions.contains(selectedAmenity))
      selectedAmenity = _amenityOptions.first;
    if (!_serviceOptions.contains(selectedService))
      selectedService = _serviceOptions.first;
    if (!_assetPhotos.contains(selectedImage))
      selectedImage = _assetPhotos.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                Text(hall['name'],
                    style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () async {
                      final picked =
                      await _pickPhoto(context, selectedImage);
                      if (picked != null) {
                        setSheet(() => selectedImage = picked);
                      }
                    },
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(selectedImage,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover),
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.accent,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(6),
                                bottomRight: Radius.circular(8),
                              ),
                            ),
                            child: const Icon(Icons.edit,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _inputField(nameCtrl, 'Hall Name'),
                const SizedBox(height: 10),
                _dropdownLabel('Price Per Hour'),
                _dropdownField<double>(
                  value: selectedPrice,
                  items: _priceOptions,
                  display: (v) => 'RM ${v.toStringAsFixed(0)}/hr',
                  onChanged: (v) => setSheet(() => selectedPrice = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Capacity'),
                _dropdownField<int>(
                  value: selectedCapacity,
                  items: _capacityOptions,
                  display: (v) => '$v pax',
                  onChanged: (v) =>
                      setSheet(() => selectedCapacity = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Amenities'),
                _dropdownField<String>(
                  value: selectedAmenity,
                  items: _amenityOptions,
                  display: (v) => v,
                  onChanged: (v) =>
                      setSheet(() => selectedAmenity = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Services'),
                _dropdownField<String>(
                  value: selectedService,
                  items: _serviceOptions,
                  display: (v) => v,
                  onChanged: (v) =>
                      setSheet(() => selectedService = v!),
                ),
                const SizedBox(height: 10),
                _dropdownLabel('Status'),
                _dropdownField<String>(
                  value: selectedStatus,
                  items: _statusOptions,
                  display: (v) => v,
                  onChanged: (v) =>
                      setSheet(() => selectedStatus = v!),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Color(0xFFD4C4B8)),
                          shape: const StadiumBorder(),
                        ),
                        child: Text('Cancel',
                            style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: AppTheme.textDark)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final id = hall['id'] as int;
                          await DatabaseService.instance.updateHall(
                              id, {
                            'name': nameCtrl.text,
                            'price': selectedPrice,
                            'capacity': selectedCapacity,
                            'amenities': selectedAmenity,
                            'services': selectedService,
                            'status': selectedStatus,
                            'image': selectedImage,
                          });
                          await _loadHalls();
                          if (context.mounted) {
                            Navigator.pop(context);
                            _successPopup(
                                'Your Hall has successfully been edited.');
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
        ),
      ),
    );
  }

  void _showDeleteConfirm(Map<String, dynamic> hall) {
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
                  'Are you sure you want to\ndelete "${hall['name']}"?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                      fontSize: 14, color: AppTheme.textDark)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await DatabaseService.instance
                            .deleteHall(hall['id'] as int);
                        await _loadHalls();
                        if (context.mounted) {
                          Navigator.pop(context);
                          _successPopup(
                              'Your Hall has been successfully deleted.');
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

  void _showArchiveConfirm(Map<String, dynamic> hall) {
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
                  'Are you sure you want to\narchive "${hall['name']}"?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                      fontSize: 14, color: AppTheme.textDark)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await DatabaseService.instance
                            .archiveHall(hall['id'] as int, true);
                        await _loadHalls();
                        if (context.mounted) {
                          Navigator.pop(context);
                          _successPopup(
                              'Your Hall has been successfully archived.');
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

  void _showUnarchiveConfirm(Map<String, dynamic> hall) {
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
                  'Unarchive "${hall['name']}"?\nIt will be visible again.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                      fontSize: 14, color: AppTheme.textDark)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await DatabaseService.instance
                            .archiveHall(hall['id'] as int, false);
                        await _loadHalls();
                        if (context.mounted) {
                          Navigator.pop(context);
                          _successPopup(
                              'Hall has been successfully unarchived.');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          shape: const StadiumBorder()),
                      child: Text('Unarchive',
                          style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Color(0xFFD4C4B8)),
                          shape: const StadiumBorder()),
                      child: Text('Cancel',
                          style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: AppTheme.textDark)),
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

  void _successPopup(String message) {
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

  Widget _sheetHandle() => Center(
    child: Container(
      width: 40, height: 4,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );

  Widget _badge(String label) => Container(
    padding: const EdgeInsets.symmetric(
        horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: AppTheme.accent,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(label,
        style: GoogleFonts.montserrat(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w600)),
  );

  Widget _dropdownLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(label,
        style: GoogleFonts.montserrat(
            fontSize: 13, color: AppTheme.textDark)),
  );

  Widget _dropdownField<T>({
    required T value,
    required List<T> items,
    required String Function(T) display,
    required ValueChanged<T?> onChanged,
  }) =>
      DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF5F0E8),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 10),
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
        items: items
            .map((item) => DropdownMenuItem<T>(
            value: item,
            child: Text(display(item),
                style: GoogleFonts.montserrat(fontSize: 13))))
            .toList(),
        onChanged: onChanged,
      );

  Widget _inputField(TextEditingController ctrl, String hint) =>
      TextField(
        controller: ctrl,
        style: GoogleFonts.montserrat(
            fontSize: 13, color: AppTheme.textDark),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.montserrat(
              fontSize: 13, color: AppTheme.textMuted),
          filled: true,
          fillColor: const Color(0xFFF5F0E8),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12),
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
      );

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
        title: Text('Manage Halls',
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
                    hintText: 'Search halls',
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TabChip(
                        label: '+ ADD HALL',
                        active: _activeTab == 'ADD',
                        onTap: () {
                          setState(() => _activeTab = 'ADD');
                          _showAddHallSheet();
                        },
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'EDIT',
                        active: _activeTab == 'EDIT',
                        onTap: () => setState(
                                () => _activeTab = 'EDIT'),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'ARCHIVE',
                        active: _activeTab == 'ARCHIVE',
                        onTap: () => setState(
                                () => _activeTab = 'ARCHIVE'),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: 'DELETE',
                        active: _activeTab == 'DELETE',
                        onTap: () => setState(
                                () => _activeTab = 'DELETE'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ..._activeHalls.map((hall) {
                  return _HallAdminTile(
                    hall: hall,
                    mode: _activeTab,
                    onEdit: () => _showEditSheet(hall),
                    onDelete: () => _showDeleteConfirm(hall),
                    onArchive: () => _showArchiveConfirm(hall),
                  );
                }),
                if (_archivedHalls.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12),
                    child: Row(
                      children: [
                        const Expanded(
                            child: Divider(
                                color: Color(0xFFD4C4B8))),
                        Padding(
                          padding:
                          const EdgeInsets.symmetric(
                              horizontal: 8),
                          child: Text('ARCHIVED',
                              style: GoogleFonts.montserrat(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMuted,
                                  letterSpacing: 1.5)),
                        ),
                        const Expanded(
                            child: Divider(
                                color: Color(0xFFD4C4B8))),
                      ],
                    ),
                  ),
                  ..._archivedHalls.map((hall) {
                    return _ArchivedHallTile(
                      hall: hall,
                      onUnarchive: () =>
                          _showUnarchiveConfirm(hall),
                    );
                  }),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HallAdminTile extends StatelessWidget {
  final Map<String, dynamic> hall;
  final String mode;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onArchive;

  const _HallAdminTile({
    required this.hall,
    required this.mode,
    required this.onEdit,
    required this.onDelete,
    required this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor = hall['status'] == 'Available'
        ? Colors.green
        : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
              width: 60, height: 60, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                  width: 60, height: 60,
                  color: const Color(0xFFD7C4B0)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hall['name'],
                    style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                Text('Capacity: ${hall['capacity']}',
                    style: GoogleFonts.montserrat(
                        fontSize: 11, color: AppTheme.textMuted)),
                Text(
                    'Price: RM ${(hall['price'] as num).toStringAsFixed(0)}/hr',
                    style: GoogleFonts.montserrat(
                        fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(hall['status'],
                    style: GoogleFonts.montserrat(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusColor)),
              ),
              const SizedBox(height: 6),
              if (mode == 'EDIT')
                GestureDetector(
                  onTap: onEdit,
                  child: const Icon(Icons.edit_outlined,
                      size: 20, color: AppTheme.accent),
                ),
              if (mode == 'DELETE')
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.delete_outline,
                      size: 20, color: Colors.red),
                ),
              if (mode == 'ARCHIVE')
                GestureDetector(
                  onTap: onArchive,
                  child: const Icon(Icons.archive_outlined,
                      size: 20, color: AppTheme.textMuted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArchivedHallTile extends StatelessWidget {
  final Map<String, dynamic> hall;
  final VoidCallback onUnarchive;

  const _ArchivedHallTile({
    required this.hall,
    required this.onUnarchive,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.5,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
              child: Image.asset(hall['image'],
                  width: 60, height: 60, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                      width: 60, height: 60,
                      color: const Color(0xFFD7C4B0))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hall['name'],
                      style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  Text('Archived',
                      style: GoogleFonts.montserrat(
                          fontSize: 11, color: AppTheme.textMuted)),
                ],
              ),
            ),
            GestureDetector(
              onTap: onUnarchive,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: AppTheme.accent),
                ),
                child: Text('Unarchive',
                    style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accent)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabChip(
      {required this.label,
        required this.active,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.accent : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active
                ? AppTheme.accent
                : const Color(0xFFD4C4B8),
          ),
        ),
        child: Text(label,
            style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppTheme.textDark)),
      ),
    );
  }
}