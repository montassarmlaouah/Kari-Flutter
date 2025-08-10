import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../services/auth_service.dart'; // Import du service d'authentification

class ReservationPage extends StatefulWidget {
  final Map<String, dynamic> maison;

  const ReservationPage({super.key, required this.maison});

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _telCtrl = TextEditingController();
  final TextEditingController _msgCtrl = TextEditingController();

  DateTime? dateDebut;
  DateTime? dateFin;
  int voyageurs = 1;
  int? _currentClientId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final currentUser = await AuthService.getCurrentUser();
      if (currentUser != null && currentUser.id != null) {
        setState(() {
          _currentClientId = int.tryParse(currentUser.id.toString());
        });
      }
    } catch (e) {
      print("Erreur chargement utilisateur: $e");
    }
  }

  Future<void> _submitReservation() async {
    if (!_formKey.currentState!.validate() || dateDebut == null || dateFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    if (_currentClientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez vous connecter pour réserver")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final url = Uri.parse("http://192.168.1.4/kari/api/reservations.php");
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "client_id": _currentClientId, // Utilise l'ID du client connecté
          "maison_id": widget.maison['id'],
          "date_debut": DateFormat('yyyy-MM-dd').format(dateDebut!),
          "date_fin": DateFormat('yyyy-MM-dd').format(dateFin!),
          "nombre_voyageurs": voyageurs,
          "nom_complet": _nomCtrl.text,
          "email": _emailCtrl.text,
          "telephone": _telCtrl.text,
          "message": _msgCtrl.text
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Réservation créée (#${data['id']}) pour ${data['prix_total']} DT"),
            backgroundColor: Colors.green, // This line sets the background color to green
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${data['message']}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur réseau: ${e.toString()}")),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: isStart ? DateTime.now() : DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          dateDebut = picked;
          // Réinitialiser la date de fin si elle est antérieure
          if (dateFin != null && dateFin!.isBefore(picked)) {
            dateFin = null;
          }
        } else {
          dateFin = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Réserver"),
          backgroundColor: const Color(0xFF46B3B7)
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text("Maison: ${widget.maison['titre']}", style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickDate(true),
                      child: Text(dateDebut == null
                          ? "Date début"
                          : DateFormat('dd/MM/yyyy').format(dateDebut!)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickDate(false),
                      child: Text(dateFin == null
                          ? "Date fin"
                          : DateFormat('dd/MM/yyyy').format(dateFin!)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: voyageurs,
                decoration: const InputDecoration(labelText: "Voyageurs"),
                onChanged: (value) => setState(() => voyageurs = value ?? 1),
                items: List.generate(10, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
              ),
              TextFormField(
                  controller: _nomCtrl,
                  decoration: const InputDecoration(labelText: "Nom complet"),
                  validator: (v) => v!.isEmpty ? "Obligatoire" : null
              ),
              TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: "Email"),
                  validator: (v) => v!.isEmpty || !v.contains("@")
                      ? "Email invalide"
                      : null
              ),
              TextFormField(
                  controller: _telCtrl,
                  decoration: const InputDecoration(labelText: "Téléphone"),
                  validator: (v) => v!.isEmpty ? "Obligatoire" : null,
                  keyboardType: TextInputType.phone
              ),
              TextFormField(
                  controller: _msgCtrl,
                  decoration: const InputDecoration(labelText: "Message (optionnel)"),
                  maxLines: 3
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitReservation,
                icon: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.send),
                label: Text(_isSubmitting ? "Traitement..." : "Envoyer la réservation"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF46B3B7),
                    padding: const EdgeInsets.symmetric(vertical: 15)
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}