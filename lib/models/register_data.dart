class RegisterData {
  int? id; // Identifiant optionnel
  String nom;
  String prenom;
  String email;
  String password;
  String role;
  String telephone;

  RegisterData({
    this.id,
    this.nom = '',
    this.prenom = '',
    this.email = '',
    this.password = '',
    this.role = '',
    this.telephone = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'password': password,
      'role': role,
      'telephone': telephone,
    };
  }

  factory RegisterData.fromJson(Map<String, dynamic> json) {
    return RegisterData(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      role: json['role'] ?? '',
      telephone: json['telephone'] ?? '',
    );
  }
}
