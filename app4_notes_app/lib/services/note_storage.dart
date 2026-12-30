import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class NoteStorage {
  static const key = 'notes_v1';
  static const backupKey = 'notes_v1_backup';

  /// Damaged entries are skipped, and the original text is backed up first.
  /// Throws if the device storage itself cannot be used.
  static Future<List<Note>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];

    final notes = <Note>[];
    final ids = <String>{};
    var damaged = false;
    try {
      for (final item in jsonDecode(raw) as List<dynamic>) {
        try {
          final note = Note.fromJson(item as Map<String, dynamic>);
          if (ids.add(note.id)) {
            notes.add(note);
          } else {
            damaged = true; // duplicate id
          }
        } catch (_) {
          damaged = true; // skip only this entry
        }
      }
    } catch (_) {
      damaged = true; // the text is not a JSON list
    }

    if (damaged && !await prefs.setString(backupKey, raw)) {
      throw StateError('Could not back up damaged notes');
    }
    return notes;
  }

  /// Returns false if the device did not accept the data.
  static Future<bool> save(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
    return prefs.setString(key, encoded);
  }
}
