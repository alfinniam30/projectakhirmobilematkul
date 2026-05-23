class WisataModel {
  final int? id;
  final String name;
  final String category;
  final String location;
  final String description;
  final String? imageUrl;
  final int point;
  final double latitude;
  final double longitude;

  WisataModel({
    this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.description,
    required this.point,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
  });

  factory WisataModel.fromMap(Map<String, dynamic> map) {
    return WisataModel(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      location: map['location'],
      description: map['description'],
      point: map['point'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      imageUrl: map['image_url'], // optional kalau dari DB
    );
  }
}