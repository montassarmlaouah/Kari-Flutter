class Maison {
  final int id;
  final String titre;
  final String description;
  final double prixParNuit;
  final String typeLogement;
  final String adresse;
  final String ville;
  final String? codePostal;
  final int nombreChambres;
  final int nombreLits;
  final int nombreSallesBain;
  final int capaciteMax;
  final double? superficie;
  final String? imagePrincipale;
  final List<String>? images;
  final String? statut;
  final int? vues;
  final Map<String, bool> equipements;
  final int proprietaireId;
  final DateTime createdAt;

  Maison({
    required this.id,
    required this.titre,
    required this.description,
    required this.prixParNuit,
    required this.typeLogement,
    required this.adresse,
    required this.ville,
    this.codePostal,
    required this.nombreChambres,
    required this.nombreLits,
    required this.nombreSallesBain,
    required this.capaciteMax,
    this.superficie,
    this.imagePrincipale,
    this.images,
    this.statut,
    this.vues,
    required this.equipements,
    required this.proprietaireId,
    required this.createdAt,
  });

  factory Maison.fromJson(Map<String, dynamic> json) {
    return Maison(
      id: int.parse(json['id'].toString()),
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      prixParNuit: double.parse(json['prix_par_nuit'].toString()),
      typeLogement: json['type_logement'] ?? 'Appartement',
      adresse: json['adresse'] ?? '',
      ville: json['ville'] ?? '',
      codePostal: json['code_postal'],
      nombreChambres: int.parse(json['nombre_chambres'].toString()),
      nombreLits: int.parse(json['nombre_lits'].toString()),
      nombreSallesBain: int.parse(json['nombre_salles_bain'].toString()),
      capaciteMax: int.parse(json['capacite_max'].toString()),
      superficie: json['superficie'] != null ? double.parse(json['superficie'].toString()) : null,
      imagePrincipale: json['image_principale'],
      images: json['images'] != null ? List<String>.from(json['images']) : null,
      statut: json['statut'],
      vues: json['vues'] != null ? int.parse(json['vues'].toString()) : 0,
      equipements: {
        'wifi': json['wifi'] == 1 || json['wifi'] == true,
        'parking': json['parking'] == 1 || json['parking'] == true,
        'piscine': json['piscine'] == 1 || json['piscine'] == true,
        'climatisation': json['climatisation'] == 1 || json['climatisation'] == true,
        'chauffage': json['chauffage'] == 1 || json['chauffage'] == true,
        'cuisine': json['cuisine'] == 1 || json['cuisine'] == true,
        'machine_laver': json['machine_laver'] == 1 || json['machine_laver'] == true,
        'lave_vaisselle': json['lave_vaisselle'] == 1 || json['lave_vaisselle'] == true,
        'television': json['television'] == 1 || json['television'] == true,
        'balcon': json['balcon'] == 1 || json['balcon'] == true,
        'jardin': json['jardin'] == 1 || json['jardin'] == true,
        'animaux_autorises': json['animaux_autorises'] == 1 || json['animaux_autorises'] == true,
        'fumeur_autorise': json['fumeur_autorise'] == 1 || json['fumeur_autorise'] == true,
        'acces_handicapes': json['acces_handicapes'] == 1 || json['acces_handicapes'] == true,
      },
      proprietaireId: int.parse(json['proprietaire_id'].toString()),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'prix_par_nuit': prixParNuit,
      'type_logement': typeLogement,
      'adresse': adresse,
      'ville': ville,
      'code_postal': codePostal,
      'nombre_chambres': nombreChambres,
      'nombre_lits': nombreLits,
      'nombre_salles_bain': nombreSallesBain,
      'capacite_max': capaciteMax,
      'superficie': superficie,
      'image_principale': imagePrincipale,
      'images': images,
      'statut': statut,
      'vues': vues,
      'proprietaire_id': proprietaireId,
      'created_at': createdAt.toIso8601String(),
      ...equipements.map((key, value) => MapEntry(key, value ? 1 : 0)),
    };
  }
}