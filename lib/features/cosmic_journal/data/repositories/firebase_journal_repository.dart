import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';
import 'package:stardust/features/cosmic_journal/domain/repositories/journal_repository.dart';

class FirebaseJournalRepository implements JournalRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _getCollection(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('observations');
  }

  @override
  Stream<List<JournalEntry>> watchEntries(String userId) {
    return _getCollection(
      userId,
    ).orderBy('date', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return JournalEntry.fromJson(data);
      }).toList();
    });
  }

  @override
  Future<List<JournalEntry>> getEntries(String userId) async {
    final snapshot = await _getCollection(
      userId,
    ).orderBy('date', descending: true).get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return JournalEntry.fromJson(data);
    }).toList();
  }

  @override
  Future<void> addEntry(JournalEntry entry) async {
    await _getCollection(entry.userId).doc(entry.id).set(entry.toJson());
  }

  @override
  Future<void> updateEntry(JournalEntry entry) async {
    await _getCollection(entry.userId).doc(entry.id).update(entry.toJson());
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    // Note: Deletion in production requires target userId to be resolved.
    // For general mapping, we can structure via matching document deletions.
    throw UnimplementedError(
      'Delete operation requires resolved target userId paths.',
    );
  }

  // Overloaded deletion with target userId path
  Future<void> deleteEntryWithUser(String userId, String entryId) async {
    await _getCollection(userId).doc(entryId).delete();
  }

  @override
  Future<void> syncWithFirebase(String userId) async {
    // Firestore handles cache replication in real-time when offline capabilities are enabled
  }
}
