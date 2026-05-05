import 'package:flutter/material.dart';

import 'package:nivovax/services/auth_service.dart';
import '../services/book_service.dart';
import '../l10n/app_localizations.dart';
import 'custom_drawer.dart';
import 'feed_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';
import 'chat_list_screen.dart';
import 'profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    AuthService().ensureUserDocument();
    BookService().seedInitialBooks();
  }

  void _openEndDrawer() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _navigateToExplore() {
    setState(() {
      _currentIndex = 1; // Keşfet tab index
    });
  }

  void _navigateToLibrary() {
    setState(() {
      _currentIndex = 2; // Kütüphanem tab index
    });
  }

  void _navigateToFeed() {
    setState(() {
      _currentIndex = 0; // Akış tab index
    });
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: CustomDrawer(
        onSelectTab: (index) => setState(() => _currentIndex = index),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          FeedScreen(onOpenEndDrawer: _openEndDrawer), // Akış
          HomeContent(onOpenEndDrawer: _openEndDrawer), // Keşfet
          LibraryScreen(
            onOpenEndDrawer: _openEndDrawer,
            onNavigateToExplore: _navigateToExplore,
          ), // Kütüphanem
          SearchScreen(), // Kullanıcı Ara
          ChatListScreen(), // Mesajlar
          ProfileScreen(
            onOpenEndDrawer: _openEndDrawer,
            onNavigateToLibrary: _navigateToLibrary,
            onNavigateToFeed: _navigateToFeed,
          ), // Profilim
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF6366F1),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dynamic_feed_rounded),
            label: 'Akış',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.auto_awesome_mosaic_rounded),
            label: 'Keşfet',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.collections_bookmark_rounded),
            label: 'Kütüphanem',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.search_rounded),
            label: 'Kullanıcı Ara',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: 'Mesajlar',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_rounded),
            label: 'Profilim',
          ),
        ],
      ),
    );
  }
}
