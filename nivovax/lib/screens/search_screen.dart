import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/auth_service.dart';
import '../l10n/app_localizations.dart';
import 'user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final AuthService _authService = AuthService();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l10n?.translate('search_users') ?? 'Kullanıcı Ara',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) =>
                  setState(() => _searchQuery = val.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText:
                    l10n?.translate('search_placeholder') ??
                    'Kullanıcı adı veya isim yaz...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF6366F1)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          Expanded(
            child: _searchQuery.isEmpty
                ? _buildInitialView(l10n)
                : _buildSearchResults(l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialView(AppLocalizations? l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search_rounded,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            l10n?.translate('search_placeholder') ??
                'Yeni okurlar keşfetmeye başlayın.',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(AppLocalizations? l10n) {
    return StreamBuilder<QuerySnapshot>(
      // Firestore case-sensitive search using \uf8ff trick for prefix search
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('handle', isGreaterThanOrEqualTo: _searchQuery)
          .where('handle', isLessThanOrEqualTo: '$_searchQuery\uf8ff')
          .limit(20)
          .snapshots(),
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
              l10n?.translate('no_users_found') ??
                  'Böyle bir kullanıcı bulunamadı.',
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final userData = docs[index].data() as Map<String, dynamic>;
            final uid = userData['uid'] as String;

            // Don't show current user in results
            if (uid == _authService.currentUid) return const SizedBox.shrink();

            final name = userData['username'] ?? 'Okur';
            final h = userData['handle'] ?? 'okur';
            final handle = h.startsWith('@') ? h : '@$h';
            final location = userData['location'] ?? 'Batman';
            final avatar = userData['avatarUrl'] as String?;

            return _buildUserCard(uid, name, handle, location, avatar, l10n);
          },
        );
      },
    );
  }

  Widget _buildUserCard(
    String uid,
    String name,
    String handle,
    String location,
    String? avatar,
    AppLocalizations? l10n,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UserProfileScreen(uid: uid)),
        ),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.1),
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
        title: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            if (location.toLowerCase().contains('batman'))
              const Icon(
                Icons.verified_rounded,
                color: Color(0xFF6366F1),
                size: 16,
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              handle,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 12,
                  color: Color(0xFF6366F1),
                ),
                const SizedBox(width: 4),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6366F1),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: StreamBuilder<bool>(
          stream: _authService.isFollowingStream(uid),
          builder: (context, followSnap) {
            final isFollowing = followSnap.data ?? false;
            return ElevatedButton(
              onPressed: () {
                if (isFollowing) {
                  _authService.unfollowUser(uid);
                } else {
                  _authService.followUser(uid);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowing
                    ? Colors.grey.shade100
                    : const Color(0xFF6366F1),
                foregroundColor: isFollowing ? Colors.black87 : Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                minimumSize: const Size(80, 36),
              ),
              child: Text(
                isFollowing
                    ? (l10n?.translate('unfollow') ?? 'Takip')
                    : (l10n?.translate('follow') ?? 'Takip Et'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
