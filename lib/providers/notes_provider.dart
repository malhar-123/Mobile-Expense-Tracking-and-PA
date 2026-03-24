import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';

class NotesProvider extends ChangeNotifier {
  final List<NoteModel> _notes = [];

  List<NoteModel> get notes => _notes;

  Future<void> addNote(String title, String content, String section) async {
    final note = NoteModel(
      id: const Uuid().v4(),
      title: title,
      content: content,
      section: section,
    );
    _notes.add(note);
    await saveNotes();
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    saveNotes();
    notifyListeners();
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_notes.map((e) => e.toJson()).toList());
    await prefs.setString('notes', data);
  }

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('notes');
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      _notes.clear();
      _notes.addAll(decoded.map((e) => NoteModel.fromJson(e)).toList());
      notifyListeners();
    }
  }
}
