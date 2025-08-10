import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _baseUrl = 'http://192.168.1.4/kari/api';
  static User? _currentUser;

  static User? get currentUser => _currentUser;

  static Future<User?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true && responseData['user'] != null) {
          _currentUser = User.fromJson(responseData['user']);

          // Sauvegarde locale de l'utilisateur
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('currentUser', jsonEncode(responseData['user']));

          return _currentUser;
        } else {
          print('Erreur de connexion : ${responseData['message']}');
          return null;
        }
      } else {
        print('Erreur login: code ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Erreur login: $e');
      return null;
    }
  }

  static Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
  }

  static Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('currentUser');
    if (jsonString != null) {
      final jsonData = jsonDecode(jsonString);
      _currentUser = User.fromJson(jsonData);
      return _currentUser;
    }
    return null;
  }
}

class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String role;
  final String telephone;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    required this.telephone,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'],
      role: json['role'],
      telephone: json['telephone'] ?? '',
    );
  }

  String get fullName => '$prenom $nom';
}
