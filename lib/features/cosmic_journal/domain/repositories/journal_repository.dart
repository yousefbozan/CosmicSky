import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';

abstract class JournalRepository {
  /// Stream of user journal entries sorted chronologically
  Stream<List<JournalEntry>> watchEntries(String userId);

  /// Fetch all entries once
  Future<List<JournalEntry>> getEntries(String userId);

  /// Create a new entry, caching locally and syncing to Firestore
  Future<void> addEntry(JournalEntry entry);

  /// Modify details of an existing log entry
  Future<void> updateEntry(JournalEntry entry);

  /// Delete a log entry from cache and database
  Future<void> deleteEntry(String entryId);

  /// Synchronize cached local edits with Firebase
  Future<void> syncWithFirebase(String userId);
}
