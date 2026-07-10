import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stardust/core/localization/stardust_localizations.dart';
import 'package:stardust/core/navigation/router.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  await initializeDateFormatting('tr_TR');

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const StardustApp(),
    ),
  );
}

class StardustApp extends ConsumerWidget {
  const StardustApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final languageCode = ref.watch(appLanguageCodeProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.text('appTitle'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: Locale(languageCode),
      supportedLocales: StardustLocalizations.supportedLocales,
      localizationsDelegates: const [
        StardustLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
