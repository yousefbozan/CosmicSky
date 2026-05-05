import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shimmer/shimmer.dart';
import '../widgets/feed_post_card.dart';
import '../widgets/empty_state.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../l10n/app_localizations.dart';
import 'quote_maker_screen.dart';
import '../screens/user_profile_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, this.onOpenEndDrawer});

  final VoidCallback? onOpenEndDrawer;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final PostService _postService = PostService();

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 60) return '${diff.inMinutes} dk';
      if (diff.inHours < 24) return '${diff.inHours} sa';
      return '${diff.inDays} gün';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.dynamic_feed_rounded, color: Color(0xFF6366F1)),
            const SizedBox(width: 10),
            Text(
              l10n?.translate('feed') ?? 'Akış',
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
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
          const SizedBox(width: 4),
        ],
      ),
      body: StreamBuilder<List<ConnectivityResult>>(
        stream: Connectivity().onConnectivityChanged,
        builder: (context, connSnapshot) {
          final results = connSnapshot.data ?? [];
          final isOffline =
              results.isEmpty || results.contains(ConnectivityResult.none);

          if (isOffline) {
            return const EmptyState(
              icon: Icons.wifi_off_rounded,
              title: 'İnternet Yok',
              subtitle: 'Akışı görmek için internete bağlanman gerekiyor.',
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: _postService.getFeedStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildShimmerFeed();
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return EmptyState(
                  icon: Icons.feed_outlined,
                  title: l10n?.translate('no_posts') ?? 'Henüz gönderi yok.',
                  subtitle:
                      'İlk alıntıyı sen paylaşarak akışı başlatmaya ne dersin?',
                );
              }

              final docs = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.only(
                  top: 8,
                  bottom: 80,
                ), // Space for FAB
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final postId = doc.id;
                  final uid = FirebaseAuth.instance.currentUser?.uid;
                  final likedBy = List.from(data['likedBy'] ?? []);
                  final liked = uid != null && likedBy.contains(uid);

                  // Yeni alanları kullan, yoksa geriye uyumluluk için eski alanları dene
                  final userName =
                      data['userName'] ?? data['authorName'] ?? 'Okur';
                  final userHandle =
                      '@${data['userName']?.toLowerCase().replaceAll(' ', '_') ?? data['authorHandle'] ?? 'okur'}';
                  final userImage = data['userImage'] ?? data['authorAvatar'];
                  final bookTitle = data['kitapAdi'] ?? data['bookTitle'];
                  final bookAuthor = data['yazar'] ?? data['bookAuthor'];
                  final quoteText = data['alintiMetni'] ?? data['quoteText'];
                  final timestamp = data['timestamp'] ?? data['createdAt'];
                  final authorUid = data['userUid'] ?? data['authorUid'];

                  return FeedPostCard(
                    kind: FeedPostKind.quoteCard,
                    userName: userName,
                    userHandle: userHandle,
                    timeLabel: _formatTimestamp(timestamp),
                    avatarUrl: userImage,
                    bookTitle: bookTitle,
                    bookAuthor: bookAuthor,
                    quoteText: quoteText,
                    bookCoverUrl: data['bookCoverUrl'],
                    likeCount: data['likeCount'] ?? 0,
                    commentCount: data['commentCount'] ?? 0,
                    liked: liked,
                    isFollowing: false,
                    onLike: () => _postService.toggleLike(postId),
                    onProfileTap: () {
                      if (authorUid != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                UserProfileScreen(uid: authorUid),
                          ),
                        );
                      }
                    },
                    onComment: () {
                      // Comment logic
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'feed_fab',
        onPressed: () {
          final auth = AuthService();
          if (auth.isGuest) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Paylaşım yapmak için giriş yapmalısın'),
                  backgroundColor: Color(0xFF6366F1),
                ),
              );
            }
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QuoteMakerScreen()),
          );
        },
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.add_comment_rounded, color: Colors.white),
        label: Text(
          l10n?.translate('share_quote') ?? 'Alıntı Paylaş',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerFeed() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: 5,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 200,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}
