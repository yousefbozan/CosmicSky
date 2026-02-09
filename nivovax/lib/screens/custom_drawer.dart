import 'package:flutter/material.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // Sol tarafı oval yapmak için
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // ================= DRAWER HEADER (Profil Alanı) =================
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

          // ================= MENÜ LİSTESİ =================
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              children: [
                _drawerItem(
                  icon: Icons.notifications_active_outlined,
                  title: 'Bildirimler',
                  onTap: () {},
                ),
                _drawerItem(
                  icon: Icons.bookmark_outline_rounded,
                  title: 'Kaydedilenler',
                  onTap: () {},
                ),
                _drawerItem(
                  icon: Icons.dark_mode_outlined,
                  title: 'Gece Modu',
                  onTap: () {},
                  isSwitch: true,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(indent: 20, endIndent: 20, thickness: 1),
                ),
                _drawerItem(
                  icon: Icons.security_outlined,
                  title: 'Gizlilik ve Güvenlik',
                  onTap: () {},
                ),
                _drawerItem(
                  icon: Icons.info_outline_rounded,
                  title: 'Hakkımızda',
                  onTap: () {},
                ),
                _drawerItem(
                  icon: Icons.contact_support_outlined,
                  title: 'Bize Ulaşın',
                  onTap: () {},
                ),
              ],
            ),
          ),

          // ================= ALT KISIM (ÇIKIŞ YAP) =================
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
              onTap: () {
                // Çıkış işlemleri buraya
                Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // Menü Elemanlarını Oluşturan Yardımcı Widget
  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSwitch = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6366F1), size: 26),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: Colors.black87,
        ),
      ),
      trailing: isSwitch
          ? Switch(
              value: false, // Burayı ileride bir değişkenle bağlayabilirsin
              onChanged: (v) {},
              activeColor: const Color(0xFF6366F1),
            )
          : const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
    );
  }
}
