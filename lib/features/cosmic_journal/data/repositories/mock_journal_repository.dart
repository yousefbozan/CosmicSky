import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';
import 'package:stardust/features/cosmic_journal/domain/repositories/journal_repository.dart';
import 'package:stardust/core/localization/data_translations.dart';

class MockJournalRepository implements JournalRepository {
  final SharedPreferences _prefs;
  static const String _storageKey = 'stardust_journal_entries';

  final StreamController<List<JournalEntry>> _streamController =
      StreamController<List<JournalEntry>>.broadcast();

  MockJournalRepository(this._prefs) {
    // Push initial data
    _loadEntries().then((entries) {
      _streamController.add(entries);
    });
  }

  List<JournalEntry> _buildSeededEntries() {
    // Get the current device locale
    final String locale = WidgetsBinding.instance.window.locale.languageCode;
    final String langCode = locale == 'tr' ? 'tr' : 'en';

    return [
      JournalEntry(
        id: 'seed_1',
        userId: 'mock_uid_12345',
        title: DataTranslations.translate('journal_title_1', langCode),
        notes: DataTranslations.translate('journal_notes_1', langCode),
        targetsObserved: ['Orion Nebula', 'Betelgeuse', 'Rigel'],
        latitude: 37.7749,
        longitude: -122.4194,
        date: DateTime.now().subtract(const Duration(days: 3)),
        visibilityScore: 92.0,
        telescopeUsed: 'Celestron Reflector',
      ),
      JournalEntry(
        id: 'seed_2',
        userId: 'mock_uid_12345',
        title: DataTranslations.translate('journal_title_2', langCode),
        notes: DataTranslations.translate('journal_notes_2', langCode),
        targetsObserved: ['Mars', 'Moon'],
        latitude: 37.7749,
        longitude: -122.4194,
        date: DateTime.now().subtract(const Duration(days: 5)),
        visibilityScore: 84.0,
        telescopeUsed: 'Binoculars',
      ),
    ];
  }

  Future<List<JournalEntry>> _loadEntries() async {
    final rawJson = _prefs.getString(_storageKey);
    if (rawJson == null) {
      // Seed with some beautiful mock observations to look premium at first start
      final seeded = _buildSeededEntries();
      await _saveEntries(seeded);
      return seeded;
    }

    try {
      final List<dynamic> decoded = jsonDecode(rawJson) as List;
      return decoded
          .map((item) => JournalEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveEntries(List<JournalEntry> entries) async {
    // Sort chronologically (latest first)
    entries.sort((a, b) => b.date.compareTo(a.date));
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
    _streamController.add(entries);
  }

  @override
  Stream<List<JournalEntry>> watchEntries(String userId) {
    _loadEntries().then((e) => _streamController.add(e));
    return _streamController.stream;
  }

  @override
  Future<List<JournalEntry>> getEntries(String userId) async {
    return _loadEntries();
  }

  @override
  Future<void> addEntry(JournalEntry entry) async {
    final entries = await _loadEntries();
    entries.add(entry);
    await _saveEntries(entries);
  }

  @override
  Future<void> updateEntry(JournalEntry entry) async {
    final entries = await _loadEntries();
    final idx = entries.indexWhere((e) => e.id == entry.id);
    if (idx != -1) {
      entries[idx] = entry;
      await _saveEntries(entries);
    }
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    final entries = await _loadEntries();
    entries.removeWhere((e) => e.id == entryId);
    await _saveEntries(entries);
  }

  @override
  Future<void> syncWithFirebase(String userId) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock syncing duration
  }
}
