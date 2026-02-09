import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

import 'screens/login_screen.dart';

import 'screens/register_screen.dart'; // Bu importu ekledim bro, hata vermesin diye.

void main() {
  runApp(const NivovaxApp());
}

class NivovaxApp extends StatelessWidget {
  const NivovaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Nivovax',

      theme: ThemeData(primarySwatch: Colors.purple),

      home: const WelcomeScreen(),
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
                    builder: (context) => const RegisterScreen(),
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
