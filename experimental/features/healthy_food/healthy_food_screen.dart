import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';

class FoodPlace {
  final String id;
  final String name;
  final String location;
  final String openHours;
  final String priceRange;
  final String imageUrl;
  final bool isRecommended;
  bool isSaved;
  final LatLng locationCoords;

  FoodPlace({
    required this.id,
    required this.name,
    required this.location,
    required this.openHours,
    required this.priceRange,
    required this.imageUrl,
    this.isRecommended = false,
    this.isSaved = false,
    required this.locationCoords,
  });
}

class LocalFoodScreen extends StatefulWidget {
  const LocalFoodScreen({super.key});

  @override
  State<LocalFoodScreen> createState() => _LocalFoodScreenState();
}

class _LocalFoodScreenState extends State<LocalFoodScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();

  int selectedFilterIndex = 0; // 0: Semua, 1: Rekomendasi, 2: Tersimpan
  String searchQuery = '';
  bool _isPickingPin = false;
  LatLng? _pickedCoords;

  static const LatLng _initialCenter = LatLng(-6.2805, 106.8050);

  final List<FoodPlace> places = [
    FoodPlace(
      id: '1',
      name: 'Greens & Grains Bar',
      location: 'Cipete Raya',
      openHours: 'Buka sd 20:00',
      priceRange: 'Rp 35rb - Rp 55rb',
      imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&q=80',
      isRecommended: true,
      isSaved: false,
      locationCoords: const LatLng(-6.2785, 106.8076),
    ),
    FoodPlace(
      id: '2',
      name: 'Depot Sayur Bu Trisno',
      location: 'Jl. Damai 4',
      openHours: 'Buka dari 06:00',
      priceRange: 'Mulai Rp 10rb',
      imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&q=80',
      isRecommended: false,
      isSaved: true,
      locationCoords: const LatLng(-6.2830, 106.8015),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  List<FoodPlace> get filteredPlaces {
    return places.where((place) {
      final matchesSearch =
          place.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          place.location.toLowerCase().contains(searchQuery.toLowerCase());

      if (!matchesSearch) return false;
      if (selectedFilterIndex == 1) return place.isRecommended;
      if (selectedFilterIndex == 2) return place.isSaved;
      return true;
    }).toList();
  }

  void _toggleSave(FoodPlace place) {
    setState(() {
      place.isSaved = !place.isSaved;
    });
  }

  void _showRouteSnackbar(FoodPlace place) {
    _mapController.move(place.locationCoords, 16);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka rute menuju ${place.name} (${place.location})'),
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showAddPinDialog({required LatLng coords}) async {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController(
      text:
          '${coords.latitude.toStringAsFixed(5)}, ${coords.longitude.toStringAsFixed(5)}',
    );
    final hoursCtrl = TextEditingController(text: 'Buka sd 21:00');
    final priceCtrl = TextEditingController(text: 'Rp 20rb - Rp 40rb');

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Tambah Pin Lokasi Baru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Tempat',
                  hintText: 'Contoh: Warung Sehat Nusantara',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: locCtrl,
                decoration: const InputDecoration(
                  labelText: 'Alamat / Jalan',
                  hintText: 'Contoh: Jl. Melawai No. 12',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: hoursCtrl,
                decoration: const InputDecoration(
                  labelText: 'Jam Operasional',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kisaran Harga',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              setState(() {
                places.add(
                  FoodPlace(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text.trim(),
                    location: locCtrl.text.trim().isEmpty
                        ? 'Lokasi Sekitar'
                        : locCtrl.text.trim(),
                    openHours: hoursCtrl.text.trim(),
                    priceRange: priceCtrl.text.trim(),
                    imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&q=80',
                    isRecommended: true,
                    isSaved: true,
                    locationCoords: coords,
                  ),
                );
                _pickedCoords = null;
              });
              Navigator.pop(ctx, true);
            },
            child: const Text('Simpan Pin'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    locCtrl.dispose();
    hoursCtrl.dispose();
    priceCtrl.dispose();

    if (added == true && mounted) {
      _mapController.move(coords, 16);
    } else if (mounted) {
      setState(() => _pickedCoords = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterLabels = [
      'Semua (${places.length})',
      'Rekomendasi',
      'Tersimpan',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Cari...',
                  hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(filterLabels.length, (index) {
                  final isSelected = selectedFilterIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filterLabels[index]),
                      selected: isSelected,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => selectedFilterIndex = index),
                      backgroundColor: const Color(0xFFF1F5F9),
                      selectedColor: AppColors.primaryBlue,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.textMuted,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),
            _buildMapCard(),
            const SizedBox(height: 20),
            const Text(
              'Daftar Pilihan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            if (filteredPlaces.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Tidak ada tempat yang sesuai filter.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...filteredPlaces.map(
                (place) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _buildPlaceCard(place),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildMapCard() {
    final markers = <Marker>[
      ...filteredPlaces.map(
        (place) => Marker(
          point: place.locationCoords,
          width: 44,
          height: 44,
          child: GestureDetector(
            onTap: () => _showRouteSnackbar(place),
            child: Icon(
              place.isSaved
                  ? Icons.bookmark_rounded
                  : Icons.location_on_rounded,
              color: AppColors.primaryBlue,
              size: 36,
            ),
          ),
        ),
      ),
      if (_pickedCoords != null)
        Marker(
          point: _pickedCoords!,
          width: 44,
          height: 44,
          child: const Icon(
            Icons.add_location_alt_rounded,
            color: Colors.red,
            size: 38,
          ),
        ),
    ];

    return Container(
      height: 260,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEBF5FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialCenter,
                initialZoom: 15,
                onTap: (tapPosition, point) {
                  if (!_isPickingPin) return;
                  setState(() {
                    _pickedCoords = point;
                    _isPickingPin = false;
                  });
                  _showAddPinDialog(coords: point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.staylive.mobile_app',
                ),
                MarkerLayer(markers: markers),
                SimpleAttributionLayer(
                  builder: (context) =>
                      const Text('OpenStreetMap contributors'),
                ),
              ],
            ),
            if (_isPickingPin)
              Positioned(
                top: 10,
                left: 12,
                right: 12,
                child: Material(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Tap di peta untuk menentukan titik pin',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 12,
              bottom: 12,
              child: ElevatedButton.icon(
                onPressed: () {
                  _mapController.move(_initialCenter, 15);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Memusatkan peta ke lokasi awal'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textDark,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(
                  Icons.my_location_rounded,
                  size: 16,
                  color: AppColors.primaryBlue,
                ),
                label: const Text(
                  'Lokasi Saat Ini',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() => _isPickingPin = !_isPickingPin);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isPickingPin
                      ? Colors.red
                      : AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: Icon(
                  _isPickingPin
                      ? Icons.close_rounded
                      : Icons.add_location_alt_outlined,
                  size: 16,
                ),
                label: Text(
                  _isPickingPin ? 'Batal Pilih' : 'Tambah Pin',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceCard(FoodPlace place) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (place.isRecommended)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softBlueBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: 14,
                    color: AppColors.primaryBlue,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Rekomendasi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            )
          else if (place.isSaved)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.tealBadgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Tersimpan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.tealText,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  place.imageUrl,
                  width: 78,
                  height: 78,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 78,
                    height: 78,
                    color: AppColors.softBlueBg,
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            place.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        if (!place.isRecommended && place.isSaved) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.primaryBlue,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        children: [
                          TextSpan(text: place.location),
                          const TextSpan(text: ' • '),
                          TextSpan(
                            text: place.openHours,
                            style: const TextStyle(
                              color: AppColors.tealText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      place.priceRange,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: () => _showRouteSnackbar(place),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 18),
                  label: const Text(
                    'Rute',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _toggleSave(place),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: place.isSaved
                        ? AppColors.softBlueBg
                        : const Color(0xFFF1F5F9),
                    foregroundColor: place.isSaved
                        ? const Color(0xFF334155)
                        : AppColors.textMuted,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    place.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                    color: place.isSaved
                        ? const Color(0xFF475569)
                        : AppColors.textMuted,
                  ),
                  label: Text(
                    place.isSaved ? 'Tersimpan' : 'Simpan',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
