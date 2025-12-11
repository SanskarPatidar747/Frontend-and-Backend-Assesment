import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class NoteApiClient {
  Future<Map<String, dynamic>> createNote(int userId, String title, String description, String colorTag, String? imageBase64) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.createNote(userId)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'description': description,
          'colorTag': colorTag,
          'imageBase64': imageBase64,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create note');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<dynamic>> getNotes(int userId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getNotes(userId)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch notes');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> getNoteById(int userId, int noteId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getNoteById(userId, noteId)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch note');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> updateNote(int userId, int noteId, String title, String description, String colorTag, String? imageBase64) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConstants.updateNote(userId, noteId)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'description': description,
          'colorTag': colorTag,
          'imageBase64': imageBase64,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update note');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<bool> deleteNote(int userId, int noteId) async {
    try {
      final response = await http.delete(
        Uri.parse(ApiConstants.deleteNote(userId, noteId)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to delete note');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<dynamic>> searchNotes(int userId, String query) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.searchNotes(userId, query)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to search notes');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<dynamic>> filterByColor(int userId, String colorTag) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.filterByColor(userId, colorTag)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to filter notes');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
