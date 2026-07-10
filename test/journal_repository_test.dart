import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/features/cosmic_journal/data/repositories/mock_journal_repository.dart';
import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';

void main() {
  test(
    'mock journal repository persists add, update, and delete operations',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = MockJournalRepository(preferences);

      final entry = JournalEntry(
        id: 'test-entry',
        userId: 'user-1',
        title: 'Saturn ring session',
        notes: 'Cassini division hinted during stable seeing.',
        targetsObserved: ['Saturn'],
        latitude: 41.0082,
        longitude: 28.9784,
        date: DateTime.utc(2026, 6, 9, 22),
        visibilityScore: 88,
        telescopeUsed: 'Dobsonian Reflector',
      );

      await repository.addEntry(entry);
      var entries = await repository.getEntries('user-1');
      expect(entries.any((item) => item.id == entry.id), isTrue);

      await repository.updateEntry(
        entry.copyWith(
          title: 'Saturn and Titan session',
          targetsObserved: ['Saturn', 'Titan'],
        ),
      );
      entries = await repository.getEntries('user-1');
      final updated = entries.singleWhere((item) => item.id == entry.id);
      expect(updated.title, 'Saturn and Titan session');
      expect(updated.targetsObserved, contains('Titan'));

      await repository.deleteEntry(entry.id);
      entries = await repository.getEntries('user-1');
      expect(entries.any((item) => item.id == entry.id), isFalse);
    },
  );
}
