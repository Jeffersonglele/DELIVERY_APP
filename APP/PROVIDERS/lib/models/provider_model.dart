class ProviderModel {
  final int id;
  final int userId;
  final String entreprise;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? localisation;
  final String? logo;
  final DateTime createdAt;

  ProviderModel({
    required this.id,
    required this.userId,
    required this.entreprise,
    this.description,
    this.latitude,
    this.longitude,
    this.localisation,
    this.logo,
    required this.createdAt,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: json['id'],
      userId: json['user_id'],
      entreprise: json['entreprise'],
      description: json['description'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      localisation: json['localisation'],
      logo: json['logo'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'entreprise': entreprise,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'localisation': localisation,
      'logo': logo,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
