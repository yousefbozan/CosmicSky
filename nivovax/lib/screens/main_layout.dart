import 'package:flutter/material.dart';

import 'home_screen.dart';

import 'categories_screen.dart';

import 'profile_screen.dart';

import 'library_screen.dart'; // Yeni kütüphane sayfanı import etmeyi unutma bro

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // Sayfaları buraya kütüphaneyi de dahil ederek dizdik

  final List<Widget> _pages = [
    HomeContent(), // Index 0: Ana Sayfa

    const CategoriesScreen(), // Index 1: Kategoriler

    const LibraryScreen(), // Index 2: Kütüphanem (Yeni!)

    const ProfileScreen(), // Index 3: Profil
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],

      // Sağdan açılan çekmece (Güncellendi!)
      endDrawer: const CustomDrawer(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,

        selectedItemColor: const Color(0xFF6366F1),

        unselectedItemColor: Colors.grey,

        type: BottomNavigationBarType.fixed, // 4 item olduğu için fixed olmalı

        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),

            label: 'Keşfet',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.category_rounded),

            label: 'Kategoriler',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.collections_bookmark_rounded), // Kütüphane ikonu

            label: 'Kitaplığım',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),

            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ================= GÜNCELLENMİŞ CUSTOM DRAWER =================

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),

          bottomLeft: Radius.circular(30),
        ),
      ),

      child: Column(
        children: [
          // Drawer Header
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFAD76FF), Color(0xFF6366F1)],
              ),
            ),

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [
                const CircleAvatar(
                  radius: 35,

                  backgroundColor: Colors.white24,

                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    mainAxisAlignment: MainAxisAlignment.center,

                    children: const [
                      Text(
                        'NIVOVAX',

                        style: TextStyle(
                          color: Colors.white,

                          fontSize: 20,

                          fontWeight: FontWeight.w900,

                          letterSpacing: 1.5,
                        ),
                      ),

                      Text(
                        'Hoş geldin bro!',

                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Menü İçeriği
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),

              children: [
                _drawerItem(
                  Icons.notifications_active_outlined,

                  'Bildirimler',

                  () {},
                ),

                _drawerItem(
                  Icons.bookmark_outline_rounded,

                  'Kaydedilenler',

                  () {},
                ),

                _drawerItem(
                  Icons.dark_mode_outlined,

                  'Gece Modu',

                  () {},

                  isSwitch: true,
                ),

                const Divider(indent: 20, endIndent: 20),

                _drawerItem(
                  Icons.security_outlined,

                  'Gizlilik ve Güvenlik',

                  () {},
                ),

                _drawerItem(Icons.info_outline_rounded, 'Hakkımızda', () {}),

                _drawerItem(
                  Icons.contact_support_outlined,

                  'Bize Ulaşın',

                  () {},
                ),
              ],
            ),
          ),

          // Alt Kısım: Çıkış Yap
          Padding(
            padding: const EdgeInsets.all(20),

            child: ListTile(
              tileColor: Colors.red.shade50,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              leading: const Icon(
                Icons.logout_rounded,

                color: Colors.redAccent,
              ),

              title: const Text(
                'Çıkış Yap',

                style: TextStyle(
                  color: Colors.redAccent,

                  fontWeight: FontWeight.bold,
                ),
              ),

              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  // Menü Elemanı Oluşturucu

  Widget _drawerItem(
    IconData icon,

    String title,

    VoidCallback onTap, {

    bool isSwitch = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6366F1)),

      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),

      trailing: isSwitch
          ? Switch(
              value: false,

              onChanged: (v) {},

              activeColor: const Color(0xFF6366F1),
            )
          : const Icon(Icons.chevron_right_rounded, color: Colors.grey),

      onTap: onTap,
    );
  }
}
