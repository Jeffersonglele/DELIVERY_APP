class UserModel {
  final int id;
  final String nom;
  final String prenom;
  final int? age;
  final String email;
  final String sexe;
  final String role;
  final String? telephone;
  final String? localisation;

  UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    this.age,
    required this.email,
    required this.sexe,
    required this.role,
    this.telephone,
    this.localisation,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json["id"],
      nom: json["nom"] ?? '',
      prenom: json["prenom"] ?? '',
      age: json["age"],
      email: json["email"] ?? '',
      sexe: json["sexe"] ?? '',
      role: json["role"] ?? 'user',
      telephone: json["telephone"],
      localisation: json["localisation"],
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
      "role": role,
      "telephone": telephone,
      "localisation": localisation,
    };
  }
}
