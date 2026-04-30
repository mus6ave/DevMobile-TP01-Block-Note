import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Note>> getAllNotes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList
            .take(10)
            .map(
              (json) => Note(
            id: json['id'].toString(),
            titre: json['title'] as String,
            contenu: json['body'] as String,
            couleur: '#FFE082',
            dateCreation: DateTime.now(),
          ),
        )
            .toList();
      } else {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Impossible de charger les notes : $e');
    }
  }

  Future<Note?> createNote(String titre, String contenu) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'title': titre, 'body': contenu, 'userId': 1}),
      );

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body);
        return Note(
          id: json['id'].toString(),
          titre: json['title'] as String,
          contenu: json['body'] as String,
          couleur: '#90CAF9',
          dateCreation: DateTime.now(),
        );
      } else {
        throw Exception('Erreur création : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Impossible de créer la note : $e');
    }
  }

  Future<bool> deleteNote(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/posts/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}