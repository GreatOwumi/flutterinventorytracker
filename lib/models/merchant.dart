class Merchant {
  const Merchant({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory Merchant.fromMap(Map<String, dynamic> row) => Merchant(
    id: row['id'] as String,
    name: row['name'] as String,
    address: row['address'] as String,
    latitude: (row['latitude'] as num).toDouble(),
    longitude: (row['longitude'] as num).toDouble(),
  );

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
}
