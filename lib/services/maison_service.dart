import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/maison.dart';

class MaisonService {
  static const String baseUrl = "http://192.168.1.4/kari/api/maison";

  // Alias method for ajouterMaison
  static Future<void> ajouterMaison(Maison maison, List<File> images) async {
    return createMaison(maison, images);
  }
  static Future<void> submitMaison(Maison maison, List<File> images) async {
    return createMaison(maison, images);
  }
  // Original method (kept for compatibility)
  static Future<void> createMaison(Maison maison, List<File> images) async {
    final uri = Uri.parse('$baseUrl/maisons');
    var request = http.MultipartRequest('POST', uri);

    request.fields['maison'] = jsonEncode(maison.toJson());

    for (var image in images) {
      var fileStream = http.ByteStream(image.openRead());
      var length = await image.length();
      var multipartFile = http.MultipartFile(
        'images',
        fileStream,
        length,
        filename: image.path.split('/').last,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);
    }

    var response = await request.send();
    if (response.statusCode != 201) {
      throw Exception('Erreur lors de la création de la maison');
    }
  }

  static Future<List<Maison>> getMaisonsByProprietaire(String proprietaireId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/maisons?proprietaire_id=$proprietaireId'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Maison.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des maisons');
    }
  }

  static Future<List<Maison>> getAllMaisons() async {
    final response = await http.get(Uri.parse('$baseUrl/maisons'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Maison.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des maisons');
    }
  }

  static Future<Maison> getMaisonById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/maisons/$id'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Maison.fromJson(data);
    } else {
      throw Exception('Maison introuvable');
    }
  }

  static Future<void> updateMaison(Maison maison, List<File> newImages) async {
    final uri = Uri.parse('$baseUrl/maisons/${maison.id}');
    var request = http.MultipartRequest('PUT', uri);

    request.fields['maison'] = jsonEncode(maison.toJson());

    for (var image in newImages) {
      var fileStream = http.ByteStream(image.openRead());
      var length = await image.length();
      var multipartFile = http.MultipartFile(
        'new_images',
        fileStream,
        length,
        filename: image.path.split('/').last,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);
    }

    var response = await request.send();
    if (response.statusCode != 200) {
      throw Exception('Erreur lors de la mise à jour de la maison');
    }
  }

  static Future<void> deleteMaison(String maisonId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/maisons/$maisonId'),
    );

    if (response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression de la maison');
    }
  }
}
