import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Use localhost when running as web (Chrome), otherwise use Android emulator host.
  static final String baseUrl = kIsWeb ? 'https://backendfreelance-2-g23q.onrender.com/api' : 'https://backendfreelance-2-g23q.onrender.com/api';
  static final String authUrl = '$baseUrl/auth';
  static final String notesUrl = '$baseUrl/notes';

  // Auth endpoints
  static final String signup = '$authUrl/signup';
  static final String login = '$authUrl/login';
  static final String logout = '$authUrl/logout';

  // Notes endpoints
  static String createNote(int userId) => '$notesUrl/create/$userId';
  static String getNotes(int userId) => '$notesUrl/$userId';
  static String getNoteById(int userId, int noteId) => '$notesUrl/$userId/note/$noteId';
  static String updateNote(int userId, int noteId) => '$notesUrl/update/$userId/$noteId';
  static String deleteNote(int userId, int noteId) => '$notesUrl/delete/$userId/$noteId';
  static String searchNotes(int userId, String query) => '$notesUrl/search/$userId?query=$query';
  static String filterByColor(int userId, String colorTag) => '$notesUrl/filter/$userId/$colorTag';
}
