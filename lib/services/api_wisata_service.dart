import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wisata_model.dart';

class ApiWisataService {
  final String apiKey =
      '5ae2e3f221c38a28845f05b6e82fb272f5d04bcae7d1e761377a9244';

  Future<List<WisataModel>> getWisataAPI() async {
    final url = Uri.parse(
      'https://api.opentripmap.com/0.1/en/places/radius'
      '?radius=20000'
      '&lon=110.3695'
      '&lat=-7.7956'
      '&kinds=interesting_places,cultural,historic,natural,architecture'
      '&rate=2'
      '&format=json'
      '&limit=1000'
      '&apikey=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data wisata dari API');
    }

    final List data = jsonDecode(response.body);

    List<WisataModel> result = [];

    for (final item in data) {
      final name = item['name'] == null || item['name'].toString().isEmpty
          ? 'Tempat Wisata'
          : item['name'].toString();

      // 🔥 FILTER AGAR BUKAN TEMPAT RANDOM
      final lowerName = name.toLowerCase();

      if (lowerName.contains('mushola') ||
          lowerName.contains('masjid') ||
          lowerName.contains('mosque') ||
          lowerName.contains('bank') ||
          lowerName.contains('atm') ||
          lowerName.contains('hotel') ||
          lowerName.contains('parking')) {
        continue;
      }

      final point = item['point'];

      result.add(
        WisataModel(
          id: null,
          name: name,
          category: 'API',
          location: 'Sekitar Yogyakarta',
          description:
              'Data tempat wisata ini diambil dari OpenTripMap API.',
          point: 10,
          latitude: (point['lat'] as num).toDouble(),
          longitude: (point['lon'] as num).toDouble(),
        ),
      );
    }

    return result;
  }
}