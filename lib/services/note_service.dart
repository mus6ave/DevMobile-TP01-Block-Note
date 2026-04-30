import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NoteService extends ChangeNotifier {
  static const String _storageKey = 'notes_list';

  final SharedPreferences _prefs;
  List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  NoteService(this._prefs) {
    _loadNotes();
  }

  void _loadNotes() {
    final List<String>? rawList = _prefs.getStringList(_storageKey);
    if (rawList != null) {
      _notes = rawList.map((s) => Note.fromJsonString(s)).toList();
    }
    notifyListeners();
  }

  Future<void> _saveNotes() async {
    final List<String> rawList = _notes.map((n) => n.toJsonString()).toList();
    await _prefs.setStringList(_storageKey, rawList);
  }

  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
    await _saveNotes();
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      await _saveNotes();
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _saveNotes();
    notifyListeners();
  }
}
