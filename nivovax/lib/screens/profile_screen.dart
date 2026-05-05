import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

import '../services/DBHelper.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';
import '../widgets/profile_insights_widgets.dart';
import 'follow_list_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';
import '../l10n/app_localizations.dart';
import '../models/book.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.onOpenEndDrawer,
    this.onNavigateToLibrary,
    this.onNavigateToFeed,
  });

  final VoidCallback? onOpenEndDrawer;
  final VoidCallback? onNavigateToLibrary;
  final VoidCallback? onNavigateToFeed;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _future;
  final AuthService _authService = AuthService();
  final BookService _bookService = BookService();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    final db = DBHelper();
    final uid = _authService.currentUid;

    Map<String, dynamic>? firestoreUser;
    List<Book> userBooks = [];

    if (uid != null) {
      await _authService.ensureUserDocument();
      firestoreUser = await _authService.getUserData(uid);
      userBooks = await _bookService.fetchUserLibrary(uid);
    }

    final insights = await db.getProfileInsightsBundle();

    return {
      ...insights,
      'firestoreUser': firestoreUser,
      'userBooks': userBooks,
    };
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
  }

  Future<void> _updateProfileImage() async {
    final picker = ImagePicker();
    // Galeriden resim seç
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50, // Boyutu küçültmek için kaliteyi düşürelim
      maxWidth: 500,
    );

    if (pickedFile != null) {
      try {
        final uid = _authService.currentUid;
        if (uid == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Oturum açmanız gerekiyor.')),
            );
          }
          return;
        }

        if (_authService.isGuest) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Misafir kullanıcılar profil fotoğrafı ekleyemez.',
                ),
              ),
            );
          }
          return;
        }

        // 1. Firebase Storage'a yükle
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('user_avatars')
            .child('$uid.jpg');

        debugPrint('Fotoğraf yükleniyor: ${pickedFile.path}');
        await storageRef.putFile(File(pickedFile.path));
        debugPrint('Fotoğraf yüklendi');

        // 2. Yüklenen resmin URL'sini al
        final String downloadUrl = await storageRef.getDownloadURL();
        debugPrint('Download URL: $downloadUrl');

        // 3. Firestore'u güncelle
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'avatarUrl': downloadUrl,
        });
        debugPrint('Firestore güncellendi');

        // 4. Ekranı yenile
        _refresh();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil fotoğrafı güncellendi!')),
          );
        }
      } catch (e) {
        debugPrint('Fotoğraf yükleme hatası: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _showEditProfileSheet(
    BuildContext context,
    Map<String, dynamic>? user,
    String name,
    String handle,
    String bio,
  ) {
    if (_authService.isGuest) {
      _showGuestRestrictionDialog(context);
      return;
    }
    final nameController = TextEditingController(text: name);
    final handleController = TextEditingController(
      text: handle.replaceAll('@', ''),
    );
    final bioController = TextEditingController(text: bio);
    final l10n = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n?.translate('edit_profile') ?? 'Profili Düzenle',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: l10n?.translate('name') ?? 'İsim Soyisim',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: handleController,
              decoration: InputDecoration(
                labelText: l10n?.translate('username') ?? 'Kullanıcı Adı',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                prefixText: '@',
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: bioController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n?.translate('about_me') ?? 'Hakkımda',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final newName = nameController.text.trim();
                final newHandle = handleController.text.trim();
                final newBio = bioController.text.trim();
                if (newName.isNotEmpty) {
                  try {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(_authService.currentUid)
                        .update({
                          'username': newName,
                          'handle': newHandle,
                          'bio': newBio,
                        });
                    if (context.mounted) Navigator.pop(context);
                    _refresh();
                  } catch (e) {
                    debugPrint('Update Error: $e');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                l10n?.translate('save') ?? 'Kaydet',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGuestRestrictionDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Kayıt olmanız gerekiyor'),
        content: const Text(
          'Profilinizi düzenlemek için bir hesap oluşturmalısınız.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Vazgeç'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Kayıt Ol'),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = _authService.currentUid;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l10n?.translate('profile') ?? 'Profilim',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.menu_rounded,
              color: Colors.black87,
              size: 28,
            ),
            onPressed: widget.onOpenEndDrawer,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: const Color(0xFF6366F1),
        child: uid == null
            ? const Center(child: Text('Lütfen giriş yapın.'))
            : StreamBuilder<DocumentSnapshot>(
                stream: _authService.getUserStream(uid),
                builder: (context, userSnapshot) {
                  return FutureBuilder<Map<String, dynamic>>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting ||
                          !userSnapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF6366F1),
                          ),
                        );
                      }

                      final data = snapshot.data ?? {};
                      final fireUser =
                          userSnapshot.data!.data() as Map<String, dynamic>?;
                      final summary =
                          data['summary'] as Map<String, dynamic>? ?? {};
                      final stats =
                          fireUser?['stats'] as Map<String, dynamic>? ?? {};

                      final name =
                          fireUser?['username'] ?? _authService.getDisplayName;
                      final handleRaw = fireUser?['handle'] ?? '';
                      final handle = handleRaw.isEmpty
                          ? '@okur'
                          : (handleRaw.startsWith('@')
                                ? handleRaw
                                : '@$handleRaw');
                      final location = fireUser?['location'] ?? 'Batman';
                      final bio = fireUser?['bio'] ?? '';
                      final avatarUrl = fireUser?['avatarUrl'] as String?;

                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 32),
                        children: [
                          const SizedBox(height: 16),
                          _buildProfileHeader(
                            name,
                            handle,
                            location,
                            bio,
                            avatarUrl,
                            fireUser,
                            l10n,
                          ),
                          const SizedBox(height: 24),
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('akis')
                                .where('userUid', isEqualTo: uid)
                                .snapshots(),
                            builder: (context, quoteSnapshot) {
                              final quoteCount =
                                  quoteSnapshot.data?.docs.length ?? 0;
                              return _buildStatsRow(
                                uid,
                                summary['total'] ?? 0,
                                quoteCount,
                                stats['followers'] ?? 0,
                                stats['following'] ?? 0,
                                l10n,
                              );
                            },
                          ),
                          const SizedBox(height: 32),
                          _buildSectionTitle(
                            l10n?.translate('badges') ?? 'Rozetler',
                          ),
                          _buildBadgesSection(
                            fireUser?.containsKey('badges') == true
                                ? fireUser!['badges'] as List<dynamic>?
                                : null,
                          ),
                          const SizedBox(height: 32),
                          if (data['heatLevels'] != null) ...[
                            _buildSectionTitle(
                              l10n?.translate('reading_habit') ??
                                  'Okuma Alışkanlığı',
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: ReadingHeatMapGit(
                                levels: List<int>.from(data['heatLevels']),
                              ),
                            ),
                          ],
                          const SizedBox(height: 32),
                          _buildSectionTitle(
                            l10n?.translate('my_library') ?? 'Kütüphanem',
                          ),
                          _buildLibraryPreview(data['userBooks'] ?? []),
                        ],
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  Widget _buildBadgesSection(List<dynamic>? rawBadges) {
    if (rawBadges == null || rawBadges.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'İlk rozetini kazanmak için bir alıntı paylaş! 🚀',
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      );
    }

    try {
      final badges = rawBadges
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return ReadingBadgesRow(badges: badges);
    } catch (e) {
      debugPrint("Badges işleme hatası: $e");
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Rozetler yüklenirken hata oluştu.',
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      );
    }
  }

  Widget _buildProfileHeader(
    String name,
    String handle,
    String location,
    String bio,
    String? avatarUrl,
    Map<String, dynamic>? user,
    AppLocalizations? l10n,
  ) {
    final isBatman = location.toLowerCase().contains('batman');

    return Column(
      children: [
        GestureDetector(
          onTap: _updateProfileImage,
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF6366F1),
                      Color(0xFFAD76FF),
                      Color(0xFF3B82F6),
                    ],
                  ),
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: const Color(
                      0xFF6366F1,
                    ).withValues(alpha: 0.1),
                    backgroundImage: avatarUrl != null
                        ? CachedNetworkImageProvider(avatarUrl)
                        : null,
                    child: avatarUrl == null
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'K',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6366F1),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF6366F1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            if (isBatman) ...[
              const SizedBox(width: 8),
              Tooltip(
                message:
                    l10n?.translate('batman_member') ?? 'Batman Lansman Üyesi',
                child: const Icon(
                  Icons.verified_rounded,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
              ),
            ],
          ],
        ),
        Text(handle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        if (bio.isNotEmpty) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              bio,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: 14,
              color: Color(0xFF6366F1),
            ),
            const SizedBox(width: 4),
            Text(
              location,
              style: const TextStyle(
                color: Color(0xFF6366F1),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () =>
              _showEditProfileSheet(context, user, name, handle, bio),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          child: Text(l10n?.translate('edit_profile') ?? 'Profili Düzenle'),
        ),
      ],
    );
  }

  Widget _buildStatsRow(
    String uid,
    int totalBooks,
    int quotes,
    int followers,
    int following,
    AppLocalizations? l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              '📚',
              totalBooks.toString(),
              l10n?.translate('stats_books') ?? 'Kitap',
              null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              '✍️',
              quotes.toString(),
              l10n?.translate('stats_quotes') ?? 'Alıntı',
              widget.onNavigateToFeed,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              '👥',
              followers.toString(),
              l10n?.translate('stats_followers') ?? 'Takipçi',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FollowListScreen(
                      uid: uid,
                      mode: FollowListMode.followers,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              '🔗',
              following.toString(),
              l10n?.translate('following') ?? 'Takip',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FollowListScreen(
                      uid: uid,
                      mode: FollowListMode.following,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String emoji,
    String value,
    String label,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 9),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildLibraryPreview(List books) {
    if (books.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: Text('Henüz kitap yok.')),
      );
    }

    final displayBooks = books.take(3).toList();

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: displayBooks.length,
            itemBuilder: (context, index) {
              final b = displayBooks[index] as Book;
              return Container(
                width: 100,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: b.kapakResmi,
                          fit: BoxFit.cover,
                          memCacheHeight: 250,
                          memCacheWidth: 250,
                          placeholder: (context, url) => Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.book, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      b.kitapAdi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (books.length > 3)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextButton(
              onPressed: widget.onNavigateToLibrary,
              child: const Text(
                'Tümünü Gör',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
