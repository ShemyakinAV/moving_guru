import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/voice_note.dart';

class VoiceNoteService {
  static const String _key = 'voice_notes';

  Future<List<VoiceNote>> getVoiceNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getStringList(_key) ?? [];
    
    return notesJson
        .map((json) => VoiceNote.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<List<VoiceNote>> getVoiceNotesForBox(String boxId) async {
    final notes = await getVoiceNotes();
    return notes.where((note) => note.boxId == boxId).toList();
  }

  Future<void> addVoiceNote(VoiceNote note) async {
    final notes = await getVoiceNotes();
    notes.add(note);
    await _saveVoiceNotes(notes);
  }

  Future<void> deleteVoiceNote(String id) async {
    final notes = await getVoiceNotes();
    final note = notes.firstWhere((n) => n.id == id);
    
    // Удаляем файл
    try {
      final file = File(note.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Игнорируем ошибки при удалении файла
    }
    
    notes.removeWhere((note) => note.id == id);
    await _saveVoiceNotes(notes);
  }

  Future<void> _saveVoiceNotes(List<VoiceNote> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = notes
        .map((note) => jsonEncode(note.toJson()))
        .toList();
    await prefs.setStringList(_key, notesJson);
  }

  Future<String> getAudioDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${appDir.path}/voice_notes');
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir.path;
  }
}

