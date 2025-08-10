import 'package:flutter/material.dart';
import 'dart:convert'; // Added for json.decode

import '../client/reservation_page.dart'; // Make sure this path is correct
import '../buttom_nav.dart';

class MaisonDetailPage2 extends StatefulWidget {
  final Map<String, dynamic> maison;

  const MaisonDetailPage2({super.key, required this.maison});

  @override
  _MaisonDetailPage2State createState() => _MaisonDetailPage2State();
}

class _MaisonDetailPage2State extends State<MaisonDetailPage2> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // You can add your navigation logic here based on the index
  }

  @override
  Widget build(BuildContext context) {
    final String imagePrincipale = widget.maison['image_principale'] ?? '';
    final List<dynamic> imagesSecondaires = widget.maison['images'] != null
        ? List<String>.from(
        widget.maison['images'] is String
            ? (json.decode(widget.maison['images'] as String) as List)
            .map((e) => e.toString())
            .toList()
            : widget.maison['images']
    )
        : [];

    final String titre = widget.maison['titre'] ?? 'Maison';
    final String ville = widget.maison['ville'] ?? 'Ville non précisée';
    final String description =
        widget.maison['description'] ?? 'Aucune description fournie.';
    final String prix = widget.maison['prix_par_nuit'] != null
        ? '${widget.maison['prix_par_nuit']} TND / nuit'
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
            )
                : Container(
              height: 250,
              color: Colors.grey[300],
              child:
              const Center(child: Icon(Icons.image_not_supported)),
            ),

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
                      Text(ville, style: const TextStyle(fontSize: 16)),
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
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(description, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 24),

                  const Text("Équipements",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: equipIcons.entries.map((entry) {
                      final bool isAvailable =
                          widget.maison[entry.key] == 1 || widget.maison[entry.key] == true;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? const Color(0xFFE0F7FA)
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(entry.value,
                                size: 20,
                                color: isAvailable ? Colors.teal : Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              _formatLabel(entry.key),
                              style: TextStyle(
                                color:
                                isAvailable ? Colors.teal : Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  // This is the correct place for the Reservation button

                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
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
        return key;
    }
  }
}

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