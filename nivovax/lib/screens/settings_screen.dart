import 'package:flutter/material.dart';

import 'package:nivovax/theme/app_settings.dart';
import 'package:nivovax/screens/info_screen.dart';
import 'package:nivovax/screens/support_screen.dart';
import 'package:nivovax/services/book_content_filler.dart';
import 'package:nivovax/services/security_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeMode _themeMode;
  late String _localeCode;
  late bool _notifications;
  bool _isFillingContent = false;
  bool _appLockEnabled = false;
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = AppSettings.instance;
    _themeMode = s.themeMode;
    _localeCode = s.localeCode;
    _notifications = s.notificationsEnabled;
    _locationController.text = s.locationLabel;
    _checkAppLockStatus();
  }

  Future<void> _checkAppLockStatus() async {
    final enabled = await SecurityService().isAppLockEnabled();
    setState(() => _appLockEnabled = enabled);
  }

  Future<void> _toggleAppLock(bool value) async {
    if (value) {
      // Şifre belirleme diyaloğu
      _showSetPasswordDialog();
    } else {
      // Şifreyi kaldır (basitlik için direkt siliyoruz, gerçekte mevcut şifre sorulmalı)
      // await SecurityService().removeAppLock(); // Buna benzer bir metod eklenebilir
      // Şimdilik sadece state güncelleyelim veya SecurityService'e temizleme metodu ekleyelim
      // SecurityService şu an setPassword ile hash tutuyor. Boşaltmak için storage.delete lazım.
    }
  }

  void _showSetPasswordDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Uygulama Şifresi Belirle'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: '4 Haneli Şifre (Örn: 1453)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await SecurityService().setAppLockPassword(controller.text);
                setState(() => _appLockEnabled = true);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _saveLocation() async {
    await AppSettings.instance.setLocationLabel(
      _locationController.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konum bilgisi kaydedildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _fillBookContents() async {
    setState(() => _isFillingContent = true);

    try {
      final filler = BookContentFiller();
      final updatedCount = await filler.fillBookContents();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$updatedCount kitabın içeriği başarıyla dolduruldu!',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFillingContent = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Ayarlar',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Görünüm'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tema',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Sistem'),
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Açık'),
                        icon: Icon(Icons.light_mode_rounded, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Koyu'),
                        icon: Icon(Icons.dark_mode_rounded, size: 18),
                      ),
                    ],
                    selected: {_themeMode},
                    onSelectionChanged: (set) async {
                      final m = set.first;
                      setState(() => _themeMode = m);
                      await AppSettings.instance.setThemeMode(m);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Bölge & dil'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konum (ülke / şehir)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Öneriler ve etkinlikler için kullanılacak; isteğe bağlı.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      hintText: 'Örn. İstanbul, Türkiye',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onSubmitted: (_) => _saveLocation(),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _saveLocation,
                      child: const Text('Konumu kaydet'),
                    ),
                  ),
                  const Divider(height: 28),
                  const Text(
                    'Uygulama dili',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_localeCode),
                    initialValue: _localeCode,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (v) async {
                      if (v == null) return;
                      setState(() => _localeCode = v);
                      await AppSettings.instance.setLocaleCode(v);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Bildirimler'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SwitchListTile(
              title: const Text('Push bildirimleri'),
              subtitle: const Text(
                'Takip, yorum ve okuma hatırlatmaları (ileride Firebase ile).',
              ),
              value: _notifications,
              activeThumbColor: const Color(0xFF6366F1),
              onChanged: (v) async {
                setState(() => _notifications = v);
                await AppSettings.instance.setNotificationsEnabled(v);
              },
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Veri Yönetimi'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const Icon(Icons.auto_stories, color: Color(0xFF6366F1)),
              title: const Text('Kitap İçeriklerini Doldur'),
              subtitle: const Text(
                'Google Books API\'den kitap özetlerini çek',
              ),
              trailing: _isFillingContent
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onTap: _isFillingContent ? null : _fillBookContents,
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Güvenlik'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Uygulama Kilidi'),
                  subtitle: const Text('Uygulama açılışında şifre sorulsun.'),
                  value: _appLockEnabled,
                  activeThumbColor: const Color(0xFF6366F1),
                  onChanged: (v) {
                    if (v) {
                      _showSetPasswordDialog();
                    } else {
                      setState(() => _appLockEnabled = false);
                      // Şifreyi silme mantığı eklenebilir
                    }
                  },
                ),
                if (_appLockEnabled)
                  ListTile(
                    leading: const Icon(Icons.password_rounded, color: Color(0xFF6366F1)),
                    title: const Text('Şifreyi Değiştir'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showSetPasswordDialog,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Hesap & destek'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.security_outlined),
                  title: const Text('Gizlilik ve güvenlik'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InfoScreen(type: InfoType.privacy),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Hakkımızda'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InfoScreen(type: InfoType.about),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.contact_support_outlined),
                  title: const Text('Bize ulaşın'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InfoScreen(type: InfoType.contact),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.headset_mic_outlined,
                    color: Color(0xFF6366F1),
                  ),
                  title: const Text('Destek ve Geri Bildirim'),
                  subtitle: const Text('Canlı destek iletişimi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SupportScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
