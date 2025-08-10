import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../buttom_nav.dart'; // Assuming this is your custom bottom navigation bar

// 1. Configuration centralisée des URLs
const String baseUrl = "http://192.168.1.4/kari/api";
const String reservationsEndpoint = "$baseUrl/reservations.php";

// 2. Modèle de données corrigé
class Reservation {
  final int id;
  final String maisonTitre;
  final String clientPrenom;
  final String clientNom;
  final String dateDebut;
  final String dateFin;
  final String statut;
  final String? images;

  Reservation({
    required this.id,
    required this.maisonTitre,
    required this.clientPrenom,
    required this.clientNom,
    required this.dateDebut,
    required this.dateFin,
    required this.statut,
    this.images,
  });

  String get clientFullName => "$clientPrenom $clientNom";

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      maisonTitre: json['maison_titre'] ?? 'Sans nom',
      clientPrenom: json['client_prenom'] ?? '',
      clientNom: json['client_nom'] ?? '',
      dateDebut: json['date_debut'] ?? '',
      dateFin: json['date_fin'] ?? '',
      statut: json['statut'] ?? 'Inconnu',
      images: json['images'],
    );
  }
}

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  List<Reservation> allReservations = [];
  List<Reservation> filteredReservations = [];
  String selectedStatus = 'toutes';
  bool isLoading = true;
  bool isUpdating = false;

  // Placeholder for bottom navigation bar state
  int _selectedIndex = 1; // You'll need to manage this state if you use CustomBottomNav

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  // Placeholder for bottom navigation bar tap
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      // Handle navigation based on the index here
      // Example: if (index == 0) Navigator.pushReplacementNamed(context, '/home');
    });
  }

  Future<void> _loadReservations() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(Uri.parse(reservationsEndpoint))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['success'] == true) {
          final List<dynamic> jsonData = data['reservations'];
          setState(() {
            allReservations = jsonData.map((r) => Reservation.fromJson(r)).toList();
            _applyFilter();
          });
        } else {
          _showError(data['message'] ?? "Erreur inconnue");
        }
      } else {
        _showError("Erreur serveur: ${response.statusCode}");
      }
    } catch (e) {
      _showError("Connexion échouée: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _applyFilter() {
    setState(() {
      filteredReservations = selectedStatus == 'toutes'
          ? allReservations
          : allReservations.where((r) => r.statut.toLowerCase() == selectedStatus).toList();
    });
  }

  Future<void> _updateStatus(int id, String newStatus) async {
    setState(() => isUpdating = true);

    try {
      final response = await http.put(
        Uri.parse(reservationsEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': id, 'statut': newStatus}),
      );

      if (response.statusCode == 200) {
        await _loadReservations(); // Rafraîchir les données
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Statut mis à jour: ${newStatus.toUpperCase()}")),
        );
      } else {
        _showError("Échec de mise à jour: ${response.body}");
      }
    } catch (e) {
      _showError("Erreur réseau: ${e.toString()}");
    } finally {
      setState(() => isUpdating = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildStatusButton(String status, String label) {
    final isSelected = selectedStatus == status;
    return Padding( // Added Padding for better spacing between buttons
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? const Color(0xFF00CED1) : Colors.grey.shade200,
          foregroundColor: isSelected ? Colors.white : Colors.black,
        ),
        onPressed: () => setState(() {
          selectedStatus = status;
          _applyFilter();
        }),
        child: Text(label),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmée': return Colors.green;
      case 'annulée': return Colors.red;
      case 'en attente': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Réservations"),
        backgroundColor: const Color(0xFF00CED1),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatusButton('toutes', 'Toutes'),
                  _buildStatusButton('en attente', 'En attente'),
                  _buildStatusButton('confirmée', 'Confirmée'),
                  _buildStatusButton('annulée', 'Annulée'),
                ],
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredReservations.isEmpty
                ? const Center(child: Text("Aucune réservation trouvée"))
                : RefreshIndicator(
              onRefresh: _loadReservations,
              child: ListView.builder(
                itemCount: filteredReservations.length,
                itemBuilder: (context, index) {
                  final r = filteredReservations[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: r.images != null && r.images!.isNotEmpty
                          ? Image.network(
                        r.images!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 40), // Fallback for broken images
                      )
                          : const Icon(Icons.home, size: 40),
                      title: Text(
                        r.maisonTitre,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.clientFullName),
                          Text("${r.dateDebut} - ${r.dateFin}"),
                        ],
                      ),

                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min, // Keep mainAxisSize.min for the Column
                        children: [
                          Text(
                            r.statut.toUpperCase(),
                            style: TextStyle(
                              color: _getStatusColor(r.statut),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (r.statut.toLowerCase() == 'en attente' && !isUpdating)
                          // Wrap the Row with Expanded
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min, // This mainAxisSize.min is for the Row
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.check, color: Colors.green),
                                    onPressed: () => _updateStatus(r.id, 'confirmée'),
                                    iconSize: 18,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close, color: Colors.red),
                                    onPressed: () => _updateStatus(r.id, 'annulée'),
                                    iconSize: 18,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      ),
                    );

                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}