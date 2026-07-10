import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/main.dart';

void main() {
  testWidgets('ilk açılış Türkçe onboarding ekranını gösterir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const StardustApp(),
      ),
    );
    await tester.pump();
    expect(find.text('Yapay Zekâ Gökyüzü Rehberi'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
  });
}
