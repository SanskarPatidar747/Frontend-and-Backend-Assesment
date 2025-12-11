import 'package:flutter/material.dart';
import '../api/note_api_client.dart';
import '../models/note.dart';
import '../services/offline_storage_service.dart';

class NoteProvider extends ChangeNotifier {
  final NoteApiClient _noteApiClient = NoteApiClient();
  final OfflineStorageService _offlineStorage = OfflineStorageService();

  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  bool _isLoading = false;
  String? _error;
  bool _isFiltering = false;

  List<Note> get notes => _isFiltering ? _filteredNotes : _notes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // FIX: Added notifyListeners() to immediately update UI state (show spinner)
  void startFiltering() {
    _isFiltering = true;
    _filteredNotes = [];
    _error = null;
    _isLoading = true; // Set loading to true immediately for the spinner
    notifyListeners();
  }

  Future<void> fetchNotes(int userId) async {
    _isLoading = true;
    _error = null;
    _isFiltering = false;
    notifyListeners(); // Show loading indicator

    try {
      final response = await _noteApiClient.getNotes(userId);
      _notes = (response as List).map((note) => Note.fromJson(note)).toList();
      await _offlineStorage.saveNotes(_notes);
      _filteredNotes = [];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to fetch notes: ${e.toString()}. Loading from offline storage.';
      // Fallback to local notes on error
      _notes = _offlineStorage.getLocalNotes(); 
      _filteredNotes = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createNote(int userId, String title, String description, String colorTag, String? imageBase64) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _noteApiClient.createNote(userId, title, description, colorTag, imageBase64);
      final newNote = Note.fromJson(response);
      _notes.add(newNote);
      await _offlineStorage.saveNote(newNote);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to create note: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateNote(int userId, int noteId, String title, String description, String colorTag, String? imageBase64) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _noteApiClient.updateNote(userId, noteId, title, description, colorTag, imageBase64);
      final updatedNote = Note.fromJson(response);
      final index = _notes.indexWhere((note) => note.id == noteId);
      if (index != -1) {
        _notes[index] = updatedNote;
        await _offlineStorage.saveNote(updatedNote);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update note: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteNote(int userId, int noteId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _noteApiClient.deleteNote(userId, noteId);
      _notes.removeWhere((note) => note.id == noteId);
      await _offlineStorage.deleteNote(noteId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete note: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchNotes(int userId, String query) async {
    _isLoading = true;
    _error = null;
    _isFiltering = true;
    notifyListeners(); // Show loading indicator

    try {
      final response = await _noteApiClient.searchNotes(userId, query);
      _filteredNotes = (response as List).map((note) => Note.fromJson(note)).toList();
      if (_filteredNotes.isEmpty) _error = 'No notes found matching "$query".';
      else _error = null;
    } catch (e) {
      _error = 'Failed to search notes: ${e.toString()}';
      _filteredNotes = [];
    } finally {
      _isLoading = false;
      notifyListeners(); // Hide loading indicator and update list
    }
  }

  Future<void> filterByColor(int userId, String colorTag) async {
    // Note: _isFiltering, _filteredNotes, _error, and _isLoading 
    // are already set by startFiltering() which calls notifyListeners()
    // to show the loading spinner immediately.

    try {
      final response = await _noteApiClient.filterByColor(userId, colorTag);
      final filtered = (response as List).map((note) => Note.fromJson(note)).toList();
      if (filtered.isEmpty) {
        _error = 'No notes found with color "$colorTag".';
      }
      _filteredNotes = filtered;
    } catch (e) {
      _error = 'Failed to filter notes: ${e.toString()}';
      _filteredNotes = [];
    } finally {
      _isLoading = false;
      notifyListeners(); // Hide loading indicator and update list with results
    }
  }

  void clearFilter() {
    _isFiltering = false;
    _filteredNotes = [];
    _error = null;
    _isLoading = false; // Ensure loading is off when filter is cleared
    notifyListeners();
  }
}