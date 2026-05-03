class Delivery {
  final int id;
  final String nom;
  final String prenom;
  final int? age;
  final String email;
  final String sexe;
  final String? telephone;
  final String? vehiculeType;
  final String? zone;

  Delivery({
    required this.id,
    required this.nom,
    required this.prenom,
    this.age,
    required this.email,
    required this.sexe,
    this.telephone,
    this.vehiculeType,
    this.zone,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: json["id"] ?? 0,
      nom: json["nom"] ?? '',
      prenom: json["prenom"] ?? '',
      age: json["age"] != null ? int.tryParse(json["age"].toString()) : null,
      email: json["email"] ?? '',
      sexe: json["sexe"] ?? '',
      telephone: json["telephone"],
      vehiculeType: json["vehicule_type"],
      zone: json["zone"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "nom": nom,
      "prenom": prenom,
      "age": age,
      "email": email,
      "sexe": sexe,
      "telephone": telephone,
      "vehicule_type": vehiculeType,
      "zone": zone,
    };
  }
}
