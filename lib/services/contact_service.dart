import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact_message.dart';

class ContactService {
  static const String apiUrl = "http://192.168.1.4/kari/api/contact.php"; // Modifie selon ton IP locale

  static Future<Map<String, dynamic>> envoyerMessage(ContactMessage message) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(message.toJson()),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result;
    } else {
      throw Exception('Erreur serveur : ${response.statusCode}');
    }
  }
}
