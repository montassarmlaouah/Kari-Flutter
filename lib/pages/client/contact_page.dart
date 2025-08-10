// contact_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../bottom_nav_bar.dart';

const Color primaryBlue = Color(0xFF00CED1);
const Color secondaryBlue = Color(0xFF40E0D0);

class ContactMessage {
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String sujet;
  final String message;
  final int? userId;

  ContactMessage({
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    required this.sujet,
    required this.message,
    this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'sujet': sujet,
      'message': message,
      'user_id': userId,
    };
  }
}

class ContactPage extends StatefulWidget {
  final Map<String, dynamic>? currentUser;

  const ContactPage({super.key, this.currentUser});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController telephoneController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  String selectedSujet = '';
  int _selectedIndex = 2;

  @override
  void initState() {
    super.initState();
    if (widget.currentUser != null) {
      nomController.text = widget.currentUser?['nom'] ?? '';
      prenomController.text = widget.currentUser?['prenom'] ?? '';
      emailController.text = widget.currentUser?['email'] ?? '';
      telephoneController.text = widget.currentUser?['telephone'] ?? '';
    }
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> envoyerMessage(ContactMessage message) async {
    const apiUrl = 'http://192.168.1.4/kari/api/contact.php';
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(message.toJson()),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Erreur HTTP ${response.statusCode}');
    }
  }

  Future<void> sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    final message = ContactMessage(
      nom: nomController.text.trim(),
      prenom: prenomController.text.trim(),
      email: emailController.text.trim(),
      telephone: telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
      sujet: selectedSujet,
      message: messageController.text.trim(),
      userId: widget.currentUser?['id'],
    );

    try {
      final result = await envoyerMessage(message);
      if (result['success'] == true) {
        setState(() {
          successMessage = "Message envoyé avec succès.";
        });
        _formKey.currentState?.reset();
        setState(() => selectedSujet = '');
      } else {
        setState(() {
          errorMessage = result['message'] ?? "Erreur inconnue.";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Erreur réseau : ${e.toString()}";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact"),
        backgroundColor: primaryBlue,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: (index) => setState(() => _selectedIndex = index),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (errorMessage != null)
              _buildAlert(errorMessage!, Colors.red),
            if (successMessage != null)
              _buildAlert(successMessage!, Colors.green),

            const Text(
              "Nous sommes là pour vous aider !",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(
                    controller: nomController,
                    label: "Nom",
                    isRequired: true,
                    icon: Icons.person,
                  ),

                  _buildTextField(
                    controller: prenomController,
                    label: "Prénom",
                    isRequired: true,
                    icon: Icons.person_outline,
                  ),

                  _buildTextField(
                    controller: emailController,
                    label: "Email",
                    isRequired: true,
                    keyboardType: TextInputType.emailAddress,
                    icon: Icons.email,
                  ),

                  _buildTextField(
                    controller: telephoneController,
                    label: "Téléphone",
                    isRequired: false,
                    keyboardType: TextInputType.phone,
                    icon: Icons.phone,
                  ),

                  _buildSujetDropdown(),

                  _buildTextField(
                    controller: messageController,
                    label: "Message",
                    isRequired: true,
                    maxLines: 5,
                    icon: Icons.message,
                  ),

                  const SizedBox(height: 20),

                  if (isLoading)
                    const CircularProgressIndicator()
                  else
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: sendMessage,
                            icon: const Icon(Icons.send),
                            label: const Text("Envoyer"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              _formKey.currentState?.reset();
                              setState(() => selectedSujet = '');
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text("Effacer"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryBlue,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required bool isRequired,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return 'Ce champ est requis';
          }

          if (label == 'Email' && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value ?? '')) {
            return 'Veuillez entrer un email valide';
          }

          if (label == 'Téléphone' && value!.isNotEmpty && !RegExp(r'^[0-9]{10}$').hasMatch(value)) {
            return 'Numéro invalide (10 chiffres requis)';
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: '$label${isRequired ? ' *' : ''}',
          border: const OutlineInputBorder(),
          prefixIcon: icon != null ? Icon(icon) : null,
        ),
      ),
    );
  }

  Widget _buildSujetDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          labelText: "Sujet *",
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.subject),
        ),
        value: selectedSujet.isNotEmpty ? selectedSujet : null,
        items: const [
          DropdownMenuItem(
            value: "question-generale",
            child: Text("Question générale"),
          ),
          DropdownMenuItem(
            value: "reservation",
            child: Text("Problème de réservation"),
          ),
          DropdownMenuItem(
            value: "paiement",
            child: Text("Problème de paiement"),
          ),
          DropdownMenuItem(
            value: "proprietaire",
            child: Text("Devenir propriétaire"),
          ),
          DropdownMenuItem(
            value: "technique",
            child: Text("Problème technique"),
          ),
          DropdownMenuItem(
            value: "autre",
            child: Text("Autre"),
          ),
        ],
        onChanged: (value) {
          setState(() {
            selectedSujet = value!;
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Veuillez sélectionner un sujet';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildAlert(String message, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.info, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
