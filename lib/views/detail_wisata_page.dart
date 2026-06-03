import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/wisata_model.dart';
import '../services/auth_service.dart';
import '../services/wisata_service.dart';
import '../services/location_service.dart';

class DetailWisataPage extends StatefulWidget {
  final WisataModel wisata;

  const DetailWisataPage({
    super.key,
    required this.wisata,
  });

  @override
  State<DetailWisataPage> createState() => _DetailWisataPageState();
}

class _DetailWisataPageState extends State<DetailWisataPage> {
  final AuthService authService = AuthService();
  final WisataService wisataService = WisataService();
  final LocationService locationService = LocationService();

  bool favorite = false;
  int? userId;
  String distanceText = 'Belum dihitung';

  final Map<String, String> imageMap = {
    'vredeburg': 'assets/vredeburg.jpg',
    'taman pintar': 'assets/taman_pintar.jpg',
    'taman budaya': 'assets/taman_budaya.jpg',
    'planetarium': 'assets/planetarium.jpg',
    'malioboro': 'assets/malioboro.jpg',
    'prambanan': 'assets/prambanan.jpg',
    'parangtritis': 'assets/parangtritis.jpg',
    'hutan': 'assets/hutan.jpg',
    'gembira': 'assets/gembira.jpg',
    'taman sari': 'assets/tamansari.jpg',
  };

  @override
  void initState() {
    super.initState();
    loadFavorite();
  }

  String? getLocalImage(String name) {
    final lower = name.toLowerCase();

    for (final key in imageMap.keys) {
      if (lower.contains(key)) {
        return imageMap[key];
      }
    }

    return null;
  }

  Widget buildHeaderImage(WisataModel wisata) {
    final imagePath = getLocalImage(wisata.name);

    if (imagePath == null) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.image_not_supported, size: 70, color: Colors.grey),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        imagePath,
        width: double.infinity,
        height: 220,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 220,
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(Icons.image_not_supported, size: 70),
            ),
          );
        },
      ),
    );
  }

  Future<void> loadFavorite() async {
    userId = await authService.getUserId();

    if (userId == null || widget.wisata.id == null) return;

    final result = await wisataService.isFavorite(userId!, widget.wisata.id!);

    setState(() {
      favorite = result;
    });
  }

  Future<void> toggleFavorite() async {
    if (userId == null || widget.wisata.id == null) return;

    await wisataService.toggleFavorite(userId!, widget.wisata.id!);

    setState(() {
      favorite = !favorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          favorite
              ? 'Wisata ditambahkan ke favorit'
              : 'Wisata dihapus dari favorit',
        ),
      ),
    );
  }

  Future<void> completeQuest() async {
    if (userId == null) return;

    await wisataService.addPointToUser(userId!, widget.wisata.point);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Quest selesai! Kamu mendapat ${widget.wisata.point} poin.',
        ),
      ),
    );
  }

  Future<void> calculateDistance() async {
    setState(() {
      distanceText = 'Mengambil lokasi...';
    });

    final position = await locationService.getCurrentLocation();

    if (position == null) {
      setState(() {
        distanceText = 'Lokasi tidak aktif / izin lokasi ditolak';
      });
      return;
    }

    final distance = locationService.calculateDistanceInKm(
      startLatitude: position.latitude,
      startLongitude: position.longitude,
      endLatitude: widget.wisata.latitude,
      endLongitude: widget.wisata.longitude,
    );

    setState(() {
      distanceText = '${distance.toStringAsFixed(2)} km dari lokasimu';
    });
  }

  Future<void> openGoogleMaps() async {
    final latitude = widget.wisata.latitude;
    final longitude = widget.wisata.longitude;

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka Google Maps')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wisata = widget.wisata;

    return Scaffold(
      appBar: AppBar(
        title: Text(wisata.name),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          buildHeaderImage(wisata),

          const SizedBox(height: 20),

          Text(
            wisata.name,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.category, size: 18),
              const SizedBox(width: 6),
              Text(wisata.category),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.location_on, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(wisata.location)),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.map, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Lat: ${wisata.latitude}, Long: ${wisata.longitude}',
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Deskripsi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            wisata.description,
            textAlign: TextAlign.justify,
          ),

          const SizedBox(height: 24),

          Card(
            child: ListTile(
              leading: const Icon(Icons.near_me),
              title: const Text('Jarak dari Lokasi Pengguna'),
              subtitle: Text(distanceText),
              trailing: IconButton(
                onPressed: calculateDistance,
                icon: const Icon(Icons.my_location),
              ),
            ),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: openGoogleMaps,
            icon: const Icon(Icons.map),
            label: const Text('Lihat Lokasi di Google Maps'),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(Icons.stars),
              title: const Text('Reward Quest'),
              subtitle: Text('${wisata.point} poin'),
            ),
          ),

          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: completeQuest,
            icon: const Icon(Icons.flag),
            label: const Text('Selesaikan Quest Wisata'),
          ),
        ],
      ),
    );
  }
}