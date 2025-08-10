import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../buttom_nav.dart';

// Define a custom color palette for a consistent look
const Color kPrimaryColor = Color(0xFF40E0D0); // Turquoise
const Color kBackgroundColor = Color(0xFFF0F8FF); // Alice Blue
const Color kTextColor = Color(0xFF333333);
const Color kErrorColor = Color(0xFFE57373);
const Color kSuccessColor = Color(0xFF81C784);

enum AlertType { success, error, info }

class User {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String telephone;
  final String role;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id'].toString()) ?? 0,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      telephone: json['telephone'] ?? '',
      role: json['role'] ?? 'Propriétaire de maison',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'prenom': prenom,
    'email': email,
    'telephone': telephone,
    'role': role,
  };

  User copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? email,
    String? telephone,
    String? role,
  }) {
    return User(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      role: role ?? this.role,
    );
  }
}

class ProfilPage2 extends StatefulWidget {
  const ProfilPage2({Key? key}) : super(key: key);

  @override
  _ProfilPageState2 createState() => _ProfilPageState2();
}

class _ProfilPageState2 extends State<ProfilPage2> {
  late User currentUser = User(
      id: 0,
      nom: '',
      prenom: '',
      email: '',
      telephone: '',
      role: 'Propriétaire de maison');
  late User originalUser;

  bool isEditing = false;
  bool isLoading = false;
  String? alertMessage;
  AlertType? alertType;
  int _selectedIndex = 3;

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nomController;
  late TextEditingController prenomController;
  late TextEditingController emailController;
  late TextEditingController telephoneController;
  late TextEditingController currentPasswordController;
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;

  static const String apiUrl = 'http://192.168.1.4/kari/api/users.php';

  @override
  void initState() {
    super.initState();
    _initControllers();
    _loadUserFromSession();
  }

  void _initControllers() {
    nomController = TextEditingController();
    prenomController = TextEditingController();
    emailController = TextEditingController();
    telephoneController = TextEditingController();
    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  Future<void> _loadUserFromSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('currentUser');

    if (userData != null) {
      final userJson = jsonDecode(userData);
      setState(() {
        currentUser = User.fromJson(userJson);
        originalUser = currentUser.copyWith();
        nomController.text = currentUser.nom;
        prenomController.text = currentUser.prenom;
        emailController.text = currentUser.email;
        telephoneController.text = currentUser.telephone;
      });
    } else {
      setState(() {
        alertMessage = 'Session invalide. Veuillez vous reconnecter.';
        alertType = AlertType.error;
      });
      await Future.delayed(const Duration(seconds: 2));
      logout();
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "user_id": currentUser.id,
        "nom": nomController.text.trim(),
        "prenom": prenomController.text.trim(),
        "telephone": telephoneController.text.trim(),
        "current_password": currentPasswordController.text,
        "new_password": newPasswordController.text,
        "confirm_password": confirmPasswordController.text
      }),
    );

    final result = jsonDecode(response.body);
    setState(() => isLoading = false);

    if (result['success']) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('currentUser', jsonEncode(result['user']));
      currentUser = User.fromJson(result['user']);
      originalUser = currentUser.copyWith();
      _toggleEditMode(false);
      _showSuccess('Profil mis à jour avec succès');
    } else {
      _showError(result['message'] ?? 'Erreur de mise à jour');
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: kSuccessColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: kErrorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleEditMode(bool enable) {
    setState(() {
      isEditing = enable;
    });
  }

  void cancelEditing() {
    setState(() {
      isEditing = false;
      nomController.text = originalUser.nom;
      prenomController.text = originalUser.prenom;
      telephoneController.text = originalUser.telephone;
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    // Assuming the login page route is '/login'
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget buildAlert() {
    if (alertMessage == null) return const SizedBox.shrink();
    Color bgColor;
    IconData icon;
    switch (alertType) {
      case AlertType.success:
        bgColor = kSuccessColor;
        icon = Icons.check_circle;
        break;
      case AlertType.error:
        bgColor = kErrorColor;
        icon = Icons.error;
        break;
      case AlertType.info:
      default:
        bgColor = kPrimaryColor;
        icon = Icons.info;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(alertMessage!, style: const TextStyle(color: Colors.white))),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => setState(() => alertMessage = null),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Mon Profil'),
        centerTitle: true,
        backgroundColor: kPrimaryColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildAlert(),
              _buildTextFormField(
                controller: nomController,
                label: 'Nom',
                enabled: isEditing,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: prenomController,
                label: 'Prénom',
                enabled: isEditing,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: emailController,
                label: 'Email',
                enabled: false,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: telephoneController,
                label: 'Téléphone',
                enabled: isEditing,
              ),
              if (isEditing) ...[
                const SizedBox(height: 30),
                const Divider(color: kPrimaryColor),
                const SizedBox(height: 10),
                const Text(
                  'Modifier le mot de passe',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: currentPasswordController,
                  label: 'Mot de passe actuel',
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: newPasswordController,
                  label: 'Nouveau mot de passe',
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: confirmPasswordController,
                  label: 'Confirmer le nouveau mot de passe',
                  obscureText: true,
                  validator: (value) {
                    if (newPasswordController.text !=
                        confirmPasswordController.text) {
                      return 'Les mots de passe ne correspondent pas';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 30),
              if (isEditing)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Enregistrer',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: cancelEditing,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: kPrimaryColor, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Annuler',
                            style: TextStyle(
                                color: kPrimaryColor, fontSize: 16)),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: () => _toggleEditMode(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Modifier le profil',
                          style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('Déconnexion'),
                            content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                            actions: <Widget>[
                              TextButton(
                                child: const Text('Annuler'),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                              TextButton(
                                child: const Text('Déconnexion'),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  logout();
                                },
                              ),
                            ],
                          );
                        },
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: kErrorColor, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Déconnexion',
                        style: TextStyle(color: kErrorColor, fontSize: 16),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    bool enabled = true,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      style: TextStyle(color: enabled ? kTextColor : Colors.grey),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: enabled ? kPrimaryColor : Colors.grey),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
      ),
      validator: validator ??
              (value) {
            if (enabled && (value == null || value.isEmpty)) {
              return 'Champ requis';
            }
            return null;
          },
    );
  }
}

