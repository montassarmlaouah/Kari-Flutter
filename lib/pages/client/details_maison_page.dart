import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../bottom_nav_bar.dart';
import '../client/reservation_page.dart';

class MaisonDetailPage extends StatefulWidget {
  final Map<String, dynamic> maison;

  const MaisonDetailPage({super.key, required this.maison});

  @override
  State<MaisonDetailPage> createState() => _MaisonDetailPageState();
}

class _MaisonDetailPageState extends State<MaisonDetailPage> {
  List<dynamic> _reviews = [];
  Map<String, dynamic> _reviewStats = {};
  bool _loadingReviews = true;
  bool _errorLoadingReviews = false;
  double _currentRating = 0.0;
  int _selectedIndex = 0; // Index for bottom navigation

  TextEditingController _reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchReviews();
  }

  Future<void> _fetchReviews() async {
    setState(() {
      _loadingReviews = true;
      _errorLoadingReviews = false;
    });

    try {
      final response = await http.get(Uri.parse(
          'http://192.168.1.4/kari/api/avis.php?maison_id=${widget.maison['id']}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _reviews = data['avis'] ?? [];
            _reviewStats = data['stats'] ?? {};
          });
        } else {
          setState(() {
            _errorLoadingReviews = true;
          });
        }
      } else {
        setState(() {
          _errorLoadingReviews = true;
        });
      }
    } catch (e) {
      setState(() {
        _errorLoadingReviews = true;
      });
    } finally {
      setState(() {
        _loadingReviews = false;
      });
    }
  }

  void _showReviewDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Laisser un avis'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Votre note :'),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _currentRating = (index + 1).toDouble();
                            });
                          },
                          child: Icon(
                            index < _currentRating
                                ? Icons.star
                                : Icons.star_border,
                            color: index < _currentRating
                                ? Colors.amber
                                : Colors.grey,
                            size: 40,
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _reviewController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'Votre commentaire (optionnel)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: _currentRating > 0
                      ? () async {
                    Navigator.pop(context);
                    await _submitReview();
                  }
                      : null,
                  child: Text('Publier l\'avis'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    // The actual navigation will be handled by CustomBottomNavBar
  }
  Future<void> _submitReview() async {
    if (_currentRating == 0) {
      // Gérer le cas où aucune note n'a été sélectionnée
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez sélectionner une note.')),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://192.168.1.4/kari/api/avis.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'maison_id': widget.maison['id'],
          'user_id': 20,
          'note': _currentRating.toInt(),
          'commentaire': _reviewController.text,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Avis publié avec succès!')),
          );
          // Reset dialog-related state and fetch new reviews
          _reviewController.clear();
          _currentRating = 0;
          _fetchReviews();
        } else {
          // Utiliser le message d'erreur spécifique du serveur
          final String errorMessage = data['message'] ?? 'Erreur inconnue';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $errorMessage')),
          );
        }
      } else {
        // Afficher le statut code si ce n'est pas 200
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur serveur: Statut ${response.statusCode}')),
        );
      }
    } catch (e) {
      // Capturer les erreurs de connexion et les afficher
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de connexion: $e')),
      );
    }
  }

  // Fonction utilitaire pour convertir les valeurs en entier
  String _safeIntToString(dynamic value) {
    if (value == null) return '0';
    if (value is int) return value.toString();
    if (value is String) return (int.tryParse(value) ?? 0).toString();
    return '0';
  }

  @override
  Widget build(BuildContext context) {

    final String imagePrincipale = widget.maison['image_principale'] ?? '';

    // Gestion des images secondaires
    List<String> imagesSecondaires = [];
    if (widget.maison['images'] != null) {
      if (widget.maison['images'] is String) {
        String imagesStr = widget.maison['images'] as String;
        if (imagesStr.contains('[')) {
          imagesSecondaires = imagesStr
              .replaceAll(RegExp(r'[\[\]"]'), '')
              .split(',')
              .where((img) => img.isNotEmpty)
              .map((img) => img.trim())
              .toList();
        } else {
          imagesSecondaires = [imagesStr];
        }
      } else if (widget.maison['images'] is List) {
        imagesSecondaires = List<String>.from(widget.maison['images']);
      }
    }

    final String titre = widget.maison['titre'] ?? 'Maison';
    final String ville = widget.maison['ville'] ?? 'Ville non précisée';
    final String description =
        widget.maison['description'] ?? 'Aucune description fournie.';

    // Formatage du prix
    final dynamic prixValue = widget.maison['prix_par_nuit'];
    final String prix = prixValue != null
        ? '${double.tryParse(prixValue.toString())?.toStringAsFixed(2) ?? prixValue.toString()} TND / nuit'
        : 'Prix non disponible';

    final Map<String, IconData> equipIcons = {
      'wifi': Icons.wifi,
      'parking': Icons.local_parking,
      'piscine': Icons.pool,
      'climatisation': Icons.ac_unit,
      'chauffage': Icons.fireplace,
      'cuisine': Icons.kitchen,
      'machine_laver': Icons.local_laundry_service,
      'lave_vaisselle': Icons.local_laundry_service,
      'television': Icons.tv,
      'balcon': Icons.balcony,
      'jardin': Icons.park,
      'animaux_autorises': Icons.pets,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(titre),
        backgroundColor: const Color(0xFF46B3B7),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            imagePrincipale.isNotEmpty
                ? Image.network(
              'http://192.168.1.4/kari/$imagePrincipale',
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 250,
                color: Colors.grey[300],
                child: const Center(child: Icon(Icons.image_not_supported)),
              ),
            )
                : Container(
              height: 250,
              color: Colors.grey[300],
              child: const Center(child: Icon(Icons.image_not_supported)),
            ),

            // Carrousel images secondaires
            if (imagesSecondaires.isNotEmpty)
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: imagesSecondaires.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.all(8.0),
                      width: 160,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          'http://192.168.1.4/kari/${imagesSecondaires[index]}',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image),
                              ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Section infos clés (CORRECTION des noms de colonnes)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _InfoItem(
                        icon: Icons.bed,
                        label: 'Chambres',
                        value: _safeIntToString(widget.maison['nombre_chambres']), // CORRIGÉ
                      ),
                      _InfoItem(
                        icon: Icons.bathtub,
                        label: 'Salles de bain',
                        value: _safeIntToString(widget.maison['nombre_salles_bain']), // CORRIGÉ
                      ),
                      _InfoItem(
                        icon: Icons.group,
                        label: 'Voyageurs',
                        value: _safeIntToString(widget.maison['capacite_max']), // CORRIGÉ
                      ),
                      _InfoItem(
                        icon: Icons.square_foot,
                        label: 'Surface',
                        value: '${_safeIntToString(widget.maison['superficie'])} m²', // CORRIGÉ
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Infos générales
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${widget.maison['adresse'] ?? ''}, $ville${widget.maison['code_postal'] != null ? ' ${widget.maison['code_postal']}' : ''}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(prix,
                      style: const TextStyle(
                          fontSize: 18,
                          color: Colors.teal,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  const Text("Description",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(description, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 24),

                  // Équipements
                  const Text("Équipements",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 3.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: equipIcons.entries.map((entry) {
                      final dynamic value = widget.maison[entry.key];
                      final bool isAvailable = value == 1 ||
                          value == '1' ||
                          value == true ||
                          value == 'true';

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? const Color(0xFFE0F7FA)
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isAvailable ? Icons.check_box : Icons.check_box_outline_blank,
                              color: isAvailable ? Colors.teal : Colors.grey,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _formatLabel(entry.key),
                                style: TextStyle(
                                  color: isAvailable ? Colors.teal : Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  // Bouton réserver
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ReservationPage(maison: widget.maison),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check, color: Colors.white),
                      label: const Text("Réserver cette maison", style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF46B3B7),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SECTION AVIS
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header section avis
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "Avis des voyageurs",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal[800],
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          _showReviewDialog();
                        },
                        icon: Icon(Icons.add, size: 18, color: Colors.white),
                        label: Text("Laisser un avis", style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF46B3B7),
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Statistiques avis
                  if (_loadingReviews)
                    Center(child: CircularProgressIndicator())
                  else if (_errorLoadingReviews)
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.error, color: Colors.red, size: 40),
                          SizedBox(height: 10),
                          Text(
                            "Erreur de chargement des avis",
                            style: TextStyle(color: Colors.red),
                          ),
                          SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _fetchReviews,
                            child: Text("Réessayer"),
                          ),
                        ],
                      ),
                    )
                  else
                    _buildReviewStats(),

                  SizedBox(height: 30),

                  // Liste des avis
                  if (!_loadingReviews && !_errorLoadingReviews && _reviews.isNotEmpty)
                    ..._reviews.map((review) => _buildReviewItem(review)).toList(),

                  if (!_loadingReviews && !_errorLoadingReviews && _reviews.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.comment, size: 60, color: Colors.grey[400]),
                          SizedBox(height: 16),
                          Text(
                            "Aucun avis pour le moment",
                            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Soyez le premier à laisser un avis !",
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar( // Placé correctement ici
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildReviewStats() {
    final avgRating = double.tryParse(_reviewStats['note_moyenne']?.toString() ?? '0') ?? 0;
    final totalReviews = int.tryParse(_reviewStats['total_avis']?.toString() ?? '0') ?? 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text(
                  avgRating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[700],
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < avgRating.round() ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 24,
                    );
                  }),
                ),
                SizedBox(height: 8),
                Text(
                  "$totalReviews avis",
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            if (totalReviews > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 5; i >= 1; i--)
                    _buildRatingBar(
                      i,
                      int.tryParse(_reviewStats['note_$i']?.toString() ?? '0') ?? 0,
                      totalReviews,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingBar(int stars, int count, int totalReviews) {
    // CORRECTION : Conversion explicite en double
    final double percentage = totalReviews > 0 ? (count / totalReviews).toDouble() : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text("$stars ★", style: TextStyle(fontSize: 14)),
          SizedBox(width: 8),
          Container(
            width: 100,
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage, // Maintenant c'est un double
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.teal,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Text(
            "$count",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  Widget _buildReviewItem(Map<String, dynamic> review) {
    final date = DateTime.tryParse(review['date_creation'] ?? '') ?? DateTime.now();
    final formattedDate = "${date.day}/${date.month}/${date.year}";
    final userName = "${review['prenom'] ?? 'Anonyme'} ${review['nom'] ?? ''}".trim();
    final userInitial = userName.isNotEmpty ? userName[0] : 'A';
    final rating = int.tryParse(review['note']?.toString() ?? '0') ?? 0;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.teal[100],
                      child: Text(
                        userInitial.toUpperCase(),
                        style: TextStyle(color: Colors.teal[800]),
                      ),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName.isNotEmpty ? userName : 'Utilisateur anonyme',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          formattedDate,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 20,
                    );
                  }),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (review['commentaire'] != null && review['commentaire'].toString().isNotEmpty)
              Text(
                review['commentaire'].toString(),
                style: TextStyle(fontSize: 15),
              ),
          ],
        ),
      ),
    );
  }

  String _formatLabel(String key) {
    switch (key) {
      case 'wifi':
        return 'WiFi gratuit';
      case 'parking':
        return 'Parking gratuit';
      case 'piscine':
        return 'Piscine';
      case 'climatisation':
        return 'Climatisation';
      case 'chauffage':
        return 'Chauffage';
      case 'cuisine':
        return 'Cuisine équipée';
      case 'machine_laver':
        return 'Lave-linge';
      case 'lave_vaisselle':
        return 'Lave-vaisselle';
      case 'television':
        return 'Télévision';
      case 'balcon':
        return 'Balcon/Terrasse';
      case 'jardin':
        return 'Jardin';
      case 'animaux_autorises':
        return 'Animaux autorisés';
      default:
        return key.replaceAll('_', ' ');
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}

// Widget réutilisable pour info principale (chambres, etc.)
class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.teal, size: 28),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}