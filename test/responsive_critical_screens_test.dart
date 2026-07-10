import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/providers/repository_providers.dart';
import 'package:stardust/core/providers/service_providers.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/features/ar_observation/presentation/screens/ar_observation_screen.dart';
import 'package:stardust/features/cosmic_journal/presentation/screens/journal_screen.dart';
import 'package:stardust/features/dashboard/presentation/screens/dashboard_screen.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  Future<SharedPreferences> prefs() async {
    SharedPreferences.setMockInitialValues({'stardust_language_code': 'tr'});
    return SharedPreferences.getInstance();
  }

  testWidgets('320x568 Panel görüş kartı ve AI balonu taşmaz', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final preferences = await prefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          userProfileProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('GÖRÜŞ PUANI'), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320x568 Günlük İstatistikler sekmesi taşmaz', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final preferences = await prefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journalEntriesStreamProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const JournalScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('İstatistikler'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Toplam Oturum'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320x568 AR üst ve alt kontrolleri taşmaz', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orientationStreamProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const ArObservationScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Şimdi Değil'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PUSULA YÖNÜ'), findsOneWidget);
    expect(find.text('KALİBRE ET'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
