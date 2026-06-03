import 'dart:math';
import 'package:flutter/material.dart';
import '../models/wisata_model.dart';
import '../services/wisata_service.dart';
import '../services/sensor_service.dart';
import '../services/api_wisata_service.dart';
import 'detail_wisata_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WisataService wisataService = WisataService();
  final SensorService sensorService = SensorService();
  final ApiWisataService apiService = ApiWisataService();
  final searchController = TextEditingController();

  List<WisataModel> wisataList = [];
  List<WisataModel> apiWisataList = [];

  String selectedCategory = 'Semua';
  bool loadingApi = false;

  final categories = ['Semua', 'Alam', 'Sejarah', 'Kota', 'API'];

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

    loadAllWisata();

    sensorService.startShakeDetection(
      onShake: showRandomRecommendation,
    );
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

  Future<void> loadWisata() async {
    final data = await wisataService.getWisata(
      keyword: searchController.text.trim(),
      category: selectedCategory,
    );

    setState(() {
      wisataList = data;
    });
  }

  Future<void> loadAllWisata() async {
    setState(() {
      loadingApi = true;
    });

    try {
      final localData = await wisataService.getWisata(
        keyword: searchController.text.trim(),
        category: 'Semua',
      );

      final apiData = await apiService.getWisataAPI();

      if (!mounted) return;

      setState(() {
        apiWisataList = apiData;

        wisataList = [
          ...localData,
          ...apiData,
        ];

        loadingApi = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingApi = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengambil data wisata'),
        ),
      );
    }
  }

  Future<void> loadFromAPI() async {
    setState(() {
      loadingApi = true;
    });

    try {
      final data = await apiService.getWisataAPI();

      if (!mounted) return;

      setState(() {
        apiWisataList = data;
        wisataList = data;
        selectedCategory = 'API';
        loadingApi = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data wisata dari API berhasil dimuat'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingApi = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengambil data dari API'),
        ),
      );
    }
  }

  void searchApiData(String keyword) {
    final key = keyword.toLowerCase();

    setState(() {
      wisataList = apiWisataList.where((wisata) {
        return wisata.name.toLowerCase().contains(key) ||
            wisata.location.toLowerCase().contains(key);
      }).toList();
    });
  }

  void showRandomRecommendation() {
    if (wisataList.isEmpty) return;

    final random = Random();
    final wisata = wisataList[random.nextInt(wisataList.length)];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rekomendasi shake: ${wisata.name}'),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => goToDetail(wisata),
        ),
      ),
    );
  }

  void goToDetail(WisataModel wisata) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailWisataPage(wisata: wisata),
      ),
    );
  }

  Widget buildWisataImage(WisataModel wisata) {
    final imagePath = getLocalImage(wisata.name);

    if (imagePath == null) {
      return Container(
        width: 70,
        height: 70,
        color: Colors.grey.shade200,
        child: const Icon(Icons.place, color: Colors.grey),
      );
    }

    return Image.asset(
      imagePath,
      width: 70,
      height: 70,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 70,
          height: 70,
          color: Colors.grey.shade200,
          child: const Icon(Icons.image_not_supported, color: Colors.grey),
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    sensorService.stopShakeDetection();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Wisata'),
        actions: [
          IconButton(
            onPressed: loadingApi ? null : loadFromAPI,
            icon: loadingApi
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.cloud_download),
            tooltip: 'Ambil data wisata dari API',
          ),
          IconButton(
            onPressed: showRandomRecommendation,
            icon: const Icon(Icons.casino),
            tooltip: 'Rekomendasi Acak',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.vibration, color: Colors.green),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Goyangkan HP untuk rekomendasi acak. Klik icon cloud untuk mengambil data wisata dari API.',
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                if (selectedCategory == 'Semua') {
                  loadAllWisata();
                } else if (selectedCategory == 'API') {
                  searchApiData(value);
                } else {
                  loadWisata();
                }
              },
              decoration: InputDecoration(
                hintText: 'Cari wisata...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    onSelected: (_) async {
                      setState(() {
                        selectedCategory = category;
                      });

                      if (category == 'Semua') {
                        await loadAllWisata();
                      } else if (category == 'API') {
                        if (apiWisataList.isEmpty) {
                          await loadFromAPI();
                        } else {
                          setState(() {
                            wisataList = apiWisataList;
                          });
                        }
                      } else {
                        await loadWisata();
                      }
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: wisataList.isEmpty
                ? const Center(
                    child: Text('Data wisata tidak ditemukan'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: wisataList.length,
                    itemBuilder: (context, index) {
                      final wisata = wisataList[index];

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => goToDetail(wisata),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(14),
                                  bottomLeft: Radius.circular(14),
                                ),
                                child: buildWisataImage(wisata),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        wisata.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${wisata.category} • ${wisata.location}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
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