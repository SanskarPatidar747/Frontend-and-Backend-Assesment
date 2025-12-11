import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

class OfflineStorageService {
  static final OfflineStorageService _instance = OfflineStorageService._internal();
  factory OfflineStorageService() => _instance;
  OfflineStorageService._internal();

  late Box<String> _notesBox;
  late Box<String> _userBox;
  late Box<String> _pendingSyncBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _notesBox = await Hive.openBox<String>('notes');
    _userBox = await Hive.openBox<String>('user');
    _pendingSyncBox = await Hive.openBox<String>('pending_sync');
  }

  // ------------------ USER STORAGE ------------------------

  Future<void> saveUser(int userId, String email, String fullName) async {
    await _userBox.put('userId', userId.toString());
    await _userBox.put('email', email);
    await _userBox.put('fullName', fullName);
  }

  Map<String, dynamic>? getCurrentUser() {
    final userId = _userBox.get('userId');
    final email = _userBox.get('email');
    final fullName = _userBox.get('fullName');

    if (userId == null || email == null || fullName == null) return null;

    return {
      'userId': int.parse(userId),
      'email': email,
      'fullName': fullName,
    };
  }

  Future<void> clearUser() async => _userBox.clear();

  // ------------------ NOTE STORAGE ------------------------

  Future<void> saveNotes(List<Note> notes) async {
    await _notesBox.clear();
    for (var n in notes) {
      await _notesBox.put(n.id.toString(), jsonEncode(n.toJson()));
    }
  }

  List<Note> getLocalNotes() {
    final List<Note> notes = [];
    for (var jsonStr in _notesBox.values) {
      try {
        final map = jsonDecode(jsonStr);
        notes.add(Note.fromJson(map));
      } catch (e) {
        debugPrint("Hive parse error: $e");
      }
    }
    return notes;
  }

  Future<void> saveNote(Note note) async {
    await _notesBox.put(note.id.toString(), jsonEncode(note.toJson()));
  }

  Future<void> deleteNote(int noteId) async {
    await _notesBox.delete(noteId.toString());
  }

  // ------------------ SYNC QUEUE (OFFLINE CHANGES) ------------------------

  Future<void> queueSyncAction(String type, Note note) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    await _pendingSyncBox.put(id, jsonEncode({
      'type': type, // create / update / delete
      'note': note.toJson(),
    }));
  }

  List<Map<String, dynamic>> getPendingSyncActions() {
  return _pendingSyncBox.values.map((jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{};
    } catch (e) {
      debugPrint('Failed to decode pending sync action: $e');
      return <String, dynamic>{};
    }
  }).toList();
}

  Future<void> clearSyncQueue() async => _pendingSyncBox.clear();
}
