import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../services/auth_service.dart';
import '../l10n/app_localizations.dart';
import 'follow_list_screen.dart';
import 'chat_screen.dart';
import 'login_screen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final l10n = AppLocalizations.of(context);
    final isMe = authService.currentUid == uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l10n?.translate('profile') ?? 'Profil',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: authService.getUserStream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Kullanıcı bulunamadı.'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final name = data['username'] ?? 'Okur';
          final h = data['handle'] ?? 'okur';
          final handle = h.startsWith('@') ? h : '@$h';
          final bio = data['bio'] ?? '';
          final location = data['location'] ?? 'Batman';
          final avatarUrl = data['avatarUrl'] as String?;
          final stats = data['stats'] as Map<String, dynamic>? ?? {};

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildHeader(name, handle, location, bio, avatarUrl),
              const SizedBox(height: 24),
              if (!isMe) ...[
                _buildFollowButton(authService, uid, l10n),
                const SizedBox(height: 12),
                _buildMessageButton(context, authService, uid, name),
              ],
              const SizedBox(height: 24),
              _buildStatsRow(context, uid, stats, l10n),
              const SizedBox(height: 32),
              // Books and Badges would go here - simplified for now
              _buildSectionTitle(l10n?.translate('my_library') ?? 'Kütüphanem'),
              const Center(
                child: Text('Kitaplar Firestore entegrasyonu aşamasında...'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    String name,
    String handle,
    String location,
    String bio,
    String? avatarUrl,
  ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.1),
          backgroundImage: avatarUrl != null
              ? CachedNetworkImageProvider(avatarUrl)
              : null,
          child: avatarUrl == null
              ? Text(
                  name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6366F1),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(handle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        if (bio.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            bio,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
        const SizedBox(height: 8),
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
      ],
    );
  }

  Widget _buildMessageButton(
    BuildContext context,
    AuthService authService,
    String targetUid,
    String targetName,
  ) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          if (authService.isGuest) {
            _showGuestRestrictionDialog(context);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ChatScreen(receiverId: targetUid, receiverName: targetName),
              ),
            );
          }
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF6366F1),
          side: const BorderSide(color: Color(0xFF6366F1)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon: const Icon(Icons.mail_outline_rounded),
        label: const Text('Mesaj Gönder'),
      ),
    );
  }

  void _showGuestRestrictionDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Kayıt Olmanız Gerekiyor'),
        content: const Text('Mesaj göndermek için bir hesap oluşturmalısınız.'),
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

  Widget _buildFollowButton(
    AuthService authService,
    String targetUid,
    AppLocalizations? l10n,
  ) {
    return StreamBuilder<bool>(
      stream: authService.isFollowingStream(targetUid),
      builder: (context, snapshot) {
        final isFollowing = snapshot.data ?? false;
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              if (isFollowing) {
                authService.unfollowUser(targetUid);
              } else {
                authService.followUser(targetUid);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isFollowing
                  ? Colors.grey.shade200
                  : const Color(0xFF6366F1),
              foregroundColor: isFollowing ? Colors.black87 : Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: Icon(
              isFollowing
                  ? Icons.person_remove_rounded
                  : Icons.person_add_rounded,
            ),
            label: Text(
              isFollowing
                  ? (l10n?.translate('unfollow') ?? 'Takibi Bırak')
                  : (l10n?.translate('follow') ?? 'Takip Et'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    String uid,
    Map<String, dynamic> stats,
    AppLocalizations? l10n,
  ) {
    return Row(
      children: [
        _statBox(
          '📚',
          '${stats['totalBooks'] ?? 0}',
          l10n?.translate('stats_books') ?? 'Kitap',
          null,
        ),
        const SizedBox(width: 12),
        _statBox(
          '👥',
          '${stats['followers'] ?? 0}',
          l10n?.translate('stats_followers') ?? 'Takipçi',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    FollowListScreen(uid: uid, mode: FollowListMode.followers),
              ),
            );
          },
        ),
        const SizedBox(width: 12),
        _statBox(
          '🔗',
          '${stats['following'] ?? 0}',
          l10n?.translate('following_list') ?? 'Takip',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    FollowListScreen(uid: uid, mode: FollowListMode.following),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _statBox(
    String emoji,
    String value,
    String label,
    VoidCallback? onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
