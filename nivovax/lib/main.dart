import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'firebase_options.dart';
import 'theme/app_settings.dart';
import 'controllers/app_controller.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_layout.dart';
import 'services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'services/security_service.dart';
import 'screens/security/app_lock_screen.dart';

// AI servisleri
import 'services/ai/ai_chat_service.dart';
import 'services/ai/ai_memory_service.dart';
import 'core/ai/chat_engine.dart';
import 'core/ai/memory_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SecurityService().init();

  // Global Hata Yakalama (Kırmızı Ekran Yerine)
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 60,
              ),
              const SizedBox(height: 16),
              const Text(
                'Bir şeyler ters gitti.',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                details.exceptionAsString(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  };

  // Windows / Linux masaüstü için SQLite FFI
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint("✅ Firebase başarıyla başlatıldı.");
    }
  } catch (e) {
    if (e.toString().contains('duplicate-app')) {
      debugPrint("ℹ️ Firebase zaten başlatılmış, devam ediliyor.");
    } else {
      debugPrint("❌ Firebase başlatma hatası: $e");
    }
  }

  await AppSettings.instance.load();

  // AI servislerini başlat
  final chatEngine = ChatEngine();
  final memoryEngine = MemoryEngine();

  final aiChatService = AiChatService(chatEngine: chatEngine);
  final aiMemoryService = AiMemoryService(memoryEngine: memoryEngine);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AppSettings.instance),
        ChangeNotifierProvider(create: (_) => AppController()),
        Provider<AiChatService>.value(value: aiChatService),
        Provider<AiMemoryService>.value(value: aiMemoryService),
      ],
      child: const NivovaxApp(),
    ),
  );
}

class NivovaxApp extends StatelessWidget {
  const NivovaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Nivovax',
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: const [
            Locale('tr'),
            Locale('en'),
            Locale('fr'),
            Locale('es'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6366F1),
            ),
            useMaterial3: true,
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: CupertinoPageTransitionsBuilder(),
                TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              },
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6366F1),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: CupertinoPageTransitionsBuilder(),
                TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              },
            ),
          ),
          home: const AuthWrapper(),
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return FutureBuilder<bool>(
      future: SecurityService().isAppLockEnabled(),
      builder: (context, lockSnapshot) {
        if (lockSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final isLocked = lockSnapshot.data ?? false;

        return StreamBuilder<User?>(
          stream: AuthService().authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            Widget nextScreen;
            if (snapshot.hasData) {
              nextScreen = const MainLayout();
            } else {
              nextScreen = settings.hasSeenOnboarding
                  ? const LoginScreen()
                  : const OnboardingScreen();
            }

            if (isLocked) {
              return const AppLockScreen();
            }
            return nextScreen;
          },
        );
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,

        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,

            end: Alignment.bottomCenter,

            colors: [Color(0xFF8E24AA), Color(0xFF4A148C)],
          ),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(Icons.auto_awesome, size: 100, color: Colors.white),

            const SizedBox(height: 20),

            const Text(
              'NIVOVAX',

              style: TextStyle(
                fontSize: 32,

                fontWeight: FontWeight.bold,

                color: Colors.white,

                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Hikayeler burada yasiyor',

              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),

            const SizedBox(height: 50),

            // GIRIS YAP
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,

                foregroundColor: Colors.purple,

                minimumSize: const Size(250, 50),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),

              child: const Text('Giris Yap'),
            ),

            const SizedBox(height: 16),

            // KAYIT OL - GÜNCELLEDİĞİMİZ KISIM BURASI
            OutlinedButton(
              onPressed: () {
                // Bu kod satırı kullanıcıyı Kayıt Ol sayfasına uçurur

                Navigator.push(
                  context,

                  MaterialPageRoute(
                    // 'const' kelimesini siliyoruz
                    // 'const' kelimesini siliyoruz
                    builder: (context) => RegisterScreen(),
                  ),
                );
              },

              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white),

                foregroundColor: Colors.white,

                minimumSize: const Size(250, 50),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),

              child: const Text('Kayit Ol'),
            ),
          ],
        ),
      ),
    );
  }
}
