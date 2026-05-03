class Service {
  final int id;
  final int providerId;
  final String nom;
  final String? description;
  final double prix;
  final String? categorie;
  final String? image;
  final String? providerName;
  final String? providerLogo;
  final String? createdAt;

  Service({
    required this.id,
    required this.providerId,
    required this.nom,
    this.description,
    required this.prix,
    this.categorie,
    this.image,
    this.providerName,
    this.providerLogo,
    this.createdAt,
  });

  // Conversion depuis JSON (API → Flutter)
  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: int.tryParse(json['id'].toString()) ?? 0,
      providerId: int.tryParse(json['provider_id'].toString()) ?? 0,
      nom: json['nom']?.toString() ?? '',
      description: json['description']?.toString(),
      prix: double.tryParse(json['prix'].toString()) ?? 0.0,
      categorie: json['categorie']?.toString(),
      image: json['image']?.toString(),
      providerName: json['provider_name']?.toString(),
      providerLogo: json['provider_logo']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  // Conversion vers JSON (Flutter → API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'nom': nom,
      'description': description,
      'prix': prix,
      'categorie': categorie,
      'image': image,
    };
  }

  // Copie avec modifications
  Service copyWith({
    int? id,
    int? providerId,
    String? nom,
    String? description,
    double? prix,
    String? categorie,
    String? image,
    String? providerName,
    String? providerLogo,
    String? createdAt,
  }) {
    return Service(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      prix: prix ?? this.prix,
      categorie: categorie ?? this.categorie,
      image: image ?? this.image,
      providerName: providerName ?? this.providerName,
      providerLogo: providerLogo ?? this.providerLogo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Service(id: $id, nom: $nom, prix: $prix, categorie: $categorie)';
  }
}
