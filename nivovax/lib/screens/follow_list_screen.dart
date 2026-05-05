import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/auth_service.dart';
import '../l10n/app_localizations.dart';
import 'user_profile_screen.dart';

enum FollowListMode { followers, following }

class FollowListScreen extends StatelessWidget {
  const FollowListScreen({super.key, required this.uid, required this.mode});

  final String uid;
  final FollowListMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authService = AuthService();

    final title = mode == FollowListMode.followers
        ? (l10n?.translate('followers_list') ?? 'Takipçiler')
        : (l10n?.translate('following_list') ?? 'Takip Edilenler');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: mode == FollowListMode.followers
            ? authService.getFollowersStream(uid)
            : authService.getFollowingStream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Text(
                mode == FollowListMode.followers
                    ? (l10n?.translate('no_followers') ?? 'Henüz takipçin yok.')
                    : (l10n?.translate('no_following') ??
                          'Kimseyi takip etmiyorsun.'),
                style: TextStyle(color: Colors.grey.shade600),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final followData = docs[i].data() as Map<String, dynamic>;
              final targetUid = followData['uid'] as String;

              return FutureBuilder<Map<String, dynamic>?>(
                future: authService.getUserData(targetUid),
                builder: (context, userSnap) {
                  if (!userSnap.hasData) return const SizedBox.shrink();

                  final u = userSnap.data!;
                  final name = u['username'] ?? 'Okur';
                  final h = u['handle'] ?? 'okur';
                  final handle = h.startsWith('@') ? h : '@$h';
                  final avatar = u['avatarUrl'] as String?;

                  return Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            const Color(0xFF6366F1).withOpacity(0.1),
                        backgroundImage: avatar != null
                            ? CachedNetworkImageProvider(avatar)
                            : null,
                        child: avatar == null
                            ? Text(
                                name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF6366F1),
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(handle),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                UserProfileScreen(uid: targetUid),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
