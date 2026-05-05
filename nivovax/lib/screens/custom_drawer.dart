import 'package:flutter/material.dart';

import 'package:nivovax/data/book_categories.dart';
import 'package:nivovax/screens/category_detail_screen.dart';
import 'package:nivovax/screens/categories_screen.dart';
import 'package:nivovax/screens/login_screen.dart';
import 'package:nivovax/screens/settings_screen.dart';
import 'package:nivovax/screens/notifications_screen.dart';
import 'package:nivovax/screens/saved_items_screen.dart';
import 'package:nivovax/screens/info_screen.dart';
import 'package:nivovax/screens/chat_list_screen.dart';
import 'package:nivovax/screens/library_screen.dart';
import 'package:nivovax/services/DBHelper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nivovax/services/auth_service.dart';

/// Ana kabuk çekmecesi: sekmeler, tüm kitap kategorileri, ayarlar.
class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key, this.onSelectTab});

  /// Alt menü indeksi: 0 Akış, 1 Keşfet, 2 Kütüphanem, 3 Kullanıcı Ara, 4 Mesajlar, 5 Profilim
  final void Function(int tabIndex)? onSelectTab;

  void _goToTab(BuildContext context, int index) {
    Navigator.pop(context);
    onSelectTab?.call(index);
  }

  void _pushAfterPop(BuildContext context, Widget page) {
    final nav = Navigator.of(context);
    Navigator.pop(context);
    Future.microtask(() => nav.push(MaterialPageRoute(builder: (_) => page)));
  }

  @override
  Widget build(BuildContext context) {
    final user = DBHelper().currentUser;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFAD76FF), Color(0xFF6366F1)],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white24,
                  child: Text(
                    (user?['username']?[0] ?? 'N').toString().toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AuthService().getDisplayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        firebaseUser?.email ?? 'Hoş geldiniz.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              children: [
                _drawerItem(
                  icon: Icons.dynamic_feed_rounded,
                  title: 'Akış',
                  onTap: () => _goToTab(context, 0),
                ),
                _drawerItem(
                  icon: Icons.home_rounded,
                  title: 'Keşfet',
                  onTap: () => _goToTab(context, 1),
                ),
                _drawerItem(
                  icon: Icons.collections_bookmark_rounded,
                  title: 'Kütüphanem',
                  onTap: () => _goToTab(context, 2),
                ),
                _drawerItem(
                  icon: Icons.search_rounded,
                  title: 'Kullanıcı Ara',
                  onTap: () => _goToTab(context, 3),
                ),
                _drawerItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Mesajlar',
                  onTap: () => _goToTab(context, 4),
                ),
                _drawerItem(
                  icon: Icons.person_rounded,
                  title: 'Profilim',
                  onTap: () => _goToTab(context, 5),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(indent: 16, endIndent: 16),
                ),
                ExpansionTile(
                  title: const Text(
                    'Kitap kategorileri',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${allBookCategories.length} tür',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: allBookCategories.length,
                        itemBuilder: (context, i) {
                          final c = allBookCategories[i];
                          return ListTile(
                            dense: true,
                            leading: Text(
                              c.emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                            title: Text(c.title),
                            subtitle: Text(
                              c.tagline,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            onTap: () => _pushAfterPop(
                              context,
                              CategoryDetailScreen(category: c),
                            ),
                          );
                        },
                      ),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.grid_view_rounded,
                        color: Color(0xFF6366F1),
                      ),
                      title: const Text('Tüm kategoriler (ızgara)'),
                      onTap: () =>
                          _pushAfterPop(context, const CategoriesScreen()),
                    ),
                  ],
                ),
                const Divider(indent: 16, endIndent: 16),
                _drawerItem(
                  icon: Icons.notifications_active_outlined,
                  title: 'Bildirimler',
                  onTap: () =>
                      _pushAfterPop(context, const NotificationsScreen()),
                ),
                _drawerItem(
                  icon: Icons.bookmark_outline_rounded,
                  title: 'Kaydedilenler',
                  onTap: () => _pushAfterPop(context, const SavedItemsScreen()),
                ),
                _drawerItem(
                  icon: Icons.settings_outlined,
                  title: 'Ayarlar',
                  onTap: () => _pushAfterPop(context, const SettingsScreen()),
                ),
                _drawerItem(
                  icon: Icons.security_outlined,
                  title: 'Gizlilik ve güvenlik',
                  onTap: () => _pushAfterPop(
                    context,
                    const InfoScreen(type: InfoType.privacy),
                  ),
                ),
                _drawerItem(
                  icon: Icons.info_outline_rounded,
                  title: 'Hakkımızda',
                  onTap: () => _pushAfterPop(
                    context,
                    const InfoScreen(type: InfoType.about),
                  ),
                ),
                _drawerItem(
                  icon: Icons.contact_support_outlined,
                  title: 'Bize ulaşın',
                  onTap: () => _pushAfterPop(
                    context,
                    const InfoScreen(type: InfoType.contact),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                _drawerItem(
                  icon: Icons.logout_rounded,
                  title: 'Çıkış Yap',
                  iconColor: Colors.redAccent,
                  titleColor: Colors.redAccent,
                  onTap: () async {
                    await AuthService().logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? const Color(0xFF6366F1),
        size: 26,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? Colors.black87,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      trailing: titleColor == null
          ? const Icon(Icons.chevron_right_rounded, color: Colors.grey)
          : null,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      visualDensity: VisualDensity.compact,
    );
  }

  void _showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF6366F1),
      ),
    );
  }
}
