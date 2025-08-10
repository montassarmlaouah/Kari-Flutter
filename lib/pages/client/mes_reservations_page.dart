import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/reservation.dart';
import '../../services/auth_service.dart';
import '../bottom_nav_bar.dart'; // Vérifie que le chemin est correct

class MesReservationsPage extends StatefulWidget {
  const MesReservationsPage({super.key});

  @override
  State<MesReservationsPage> createState() => _MesReservationsPageState();
}

class _MesReservationsPageState extends State<MesReservationsPage> {
  List<Reservation> reservations = [];
  bool isLoading = true;
  String? _currentClientId;
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    _initializeReservations();
  }

  Future<void> _initializeReservations() async {
    try {
      final currentUser = await AuthService.getCurrentUser();
      if (!mounted) return;

      if (currentUser != null && currentUser.id != null) {
        setState(() {
          _currentClientId = currentUser.id.toString();
        });
        await fetchReservations();
      } else {
        setState(() => isLoading = false);
        _showError("Veuillez vous connecter pour voir vos réservations");
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showError("Erreur de chargement des données utilisateur: $e");
    }
  }

  Future<void> fetchReservations() async {
    if (_currentClientId == null) {
      setState(() => isLoading = false);
      return;
    }

    const String baseUrl = "http://192.168.1.4/kari/api";
    final url = Uri.parse("$baseUrl/reservations.php");

    try {
      final response = await http.get(url);
      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception("Statut HTTP ${response.statusCode}");
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          reservations = (data['reservations'] as List)
              .map((json) => Reservation.fromJson(json))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          reservations = [];
          isLoading = false;
        });
        _showError(data['message'] ?? 'Réponse API invalide');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        reservations = [];
      });
      _showError("Erreur réseau: ${e.toString()}");
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Réservations"),
        backgroundColor: const Color(0xFF46B3B7),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF46B3B7)),
        ),
      )
          : _currentClientId == null
          ? const Center(child: Text("Veuillez vous connecter"))
          : reservations.isEmpty
          ? const Center(child: Text("Aucune réservation trouvée"))
          : RefreshIndicator(
        onRefresh: fetchReservations,
        child: ListView.builder(
          itemCount: reservations.length,
          itemBuilder: (context, index) {
            final r = reservations[index];

            return Card(
              margin: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                title: Text(
                  r.maisonTitre,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text("Adresse: ${r.maisonAdresse}"),
                    const SizedBox(height: 2),
                    Text(
                        "Du: ${_formatDate(r.dateDebut)} au ${_formatDate(r.dateFin)}"),
                    const SizedBox(height: 2),
                    // ➡️ Adding the total price here
                    if (r.prixTotal != null)
                      Text(
                        "Prix total: ${r.prixTotal} DT",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text("Statut: "),
                        Text(
                          r.statut,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(r.statut),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: r.statut == 'En attente'
                    ? IconButton(
                  icon: const Icon(Icons.cancel,
                      color: Colors.red),
                  onPressed: () =>
                      _cancelReservation(r.id),
                )
                    : null,
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Confirmée':
        return Colors.green;
      case 'Annulée':
        return Colors.red;
      case 'En attente':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date);
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    } catch (e) {
      return date;
    }
  }

  Future<void> _cancelReservation(int id) async {
    try {
      const baseUrl = "http://192.168.1.4/kari/api";
      final url = Uri.parse("$baseUrl/reservation.php");

      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': id}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          await fetchReservations();
          _showSuccess("Réservation annulée avec succès");
        } else {
          throw Exception(data['message'] ?? 'Échec de l\'annulation');
        }
      } else {
        throw Exception("Statut HTTP ${response.statusCode}");
      }
    } catch (e) {
      _showError("Échec de l'annulation: ${e.toString()}");
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }
}