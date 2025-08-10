class Reservation {
  final int id;
  final String dateDebut;
  final String dateFin;
  final String statut;
  final String maisonTitre;
  final String maisonAdresse;
  final String image;
  final double prixTotal; // 👈 Add the prixTotal property here

  Reservation({
    required this.id,
    required this.dateDebut,
    required this.dateFin,
    required this.statut,
    required this.maisonTitre,
    required this.maisonAdresse,
    required this.image,
    required this.prixTotal, // 👈 Add to the constructor
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: int.parse(json['id'].toString()),
      dateDebut: json['date_debut'],
      dateFin: json['date_fin'],
      statut: json['statut'],
      maisonTitre: json['maison_titre'] ?? '',
      maisonAdresse: json['maison_adresse'] ?? '',
      image: json['image'] ?? '',
      prixTotal: double.tryParse(json['prix_total'].toString()) ?? 0.0,
    );
  }
}