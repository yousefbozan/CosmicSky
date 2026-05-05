import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Akışta gösterilecek gönderi türleri (ileride Firestore ile eşlenecek).
enum FeedPostKind { activityProgress, quoteCard }

/// Nivovax akışı için tek bir gönderi kartı (ilerleme veya alıntı).
class FeedPostCard extends StatelessWidget {
  const FeedPostCard({
    super.key,
    required this.kind,
    required this.userName,
    required this.userHandle,
    required this.timeLabel,
    this.avatarUrl,
    this.bookTitle,
    this.bookAuthor,
    this.progressPercent,
    this.quoteText,
    this.bookCoverUrl,
    this.likeCount = 0,
    this.commentCount = 0,
    this.liked = false,
    this.isFollowing = false,
    this.onLike,
    this.onComment,
    this.onProfileTap,
    this.onFollow,
  });

  final FeedPostKind kind;
  final String userName;
  final String userHandle;
  final String timeLabel;
  final String? avatarUrl;

  final String? bookTitle;
  final String? bookAuthor;
  final int? progressPercent;

  final String? quoteText;
  final String? bookCoverUrl;

  final int likeCount;
  final int commentCount;
  final bool liked;
  final bool isFollowing;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onFollow;

  /// Avatar ve isim alanına basılınca (ör. kullanıcı profiline git).
  final VoidCallback? onProfileTap;

  static const Color _accent = Color(0xFF6366F1);
  static const Color _surface = Color(0xFFF8F9FE);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (kind == FeedPostKind.quoteCard) _quoteAccentBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _profileHeaderRow(context),
                  const SizedBox(height: 10),
                  if (kind == FeedPostKind.activityProgress)
                    _activityBody()
                  else
                    _quoteBody(),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  _actionChip(
                    icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    label: '$likeCount',
                    color: liked ? Colors.pinkAccent : Colors.grey.shade700,
                    onTap: onLike,
                  ),
                  _actionChip(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: commentCount > 0 ? '$commentCount' : 'Tavsiye sor',
                    color: Colors.grey.shade700,
                    onTap: onComment,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quoteAccentBar() {
    return Container(
      height: 4,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFAD76FF), _accent, Color(0xFF3B82F6)],
        ),
      ),
    );
  }

  Widget _profileHeaderRow(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _avatar(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Text(
                    timeLabel,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Text(
                userHandle,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (onFollow != null)
          InkWell(
            onTap: onFollow,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isFollowing ? Colors.grey.shade100 : _accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: isFollowing ? Border.all(color: Colors.grey.shade300) : null,
              ),
              child: Text(
                isFollowing ? 'Takip Ediliyor' : 'Takip Et',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isFollowing ? Colors.grey.shade700 : _accent,
                ),
              ),
            ),
          )
      ],
    );

    if (onProfileTap == null) return row;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onProfileTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: row,
        ),
      ),
    );
  }

  Widget _avatar() {
    final url = avatarUrl;
    return CircleAvatar(
      radius: 22,
      backgroundColor: _accent.withValues(alpha: 0.15),
      backgroundImage: url != null && url.isNotEmpty ? CachedNetworkImageProvider(url) : null,
      child: url == null || url.isEmpty
          ? Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : '?',
              style: const TextStyle(
                color: _accent,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            )
          : null,
    );
  }

  Widget _activityBody() {
    final title = bookTitle ?? 'Kitap';
    final pct = progressPercent ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 15,
              height: 1.35,
            ),
            children: [
              TextSpan(
                text: userName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: ', '),
              TextSpan(
                text: title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _accent,
                ),
              ),
              TextSpan(text: ' kitabında %$pct ilerleme kaydetti!'),
            ],
          ),
        ),
        if (bookAuthor != null && bookAuthor!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            bookAuthor!,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: (pct.clamp(0, 100)) / 100.0,
            minHeight: 8,
            backgroundColor: _surface,
            color: _accent,
          ),
        ),
      ],
    );
  }

  Widget _quoteBody() {
    final cover = bookCoverUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (cover != null && cover.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  cover,
                  width: 56,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 56,
                    height: 80,
                    color: _surface,
                    child: const Icon(Icons.menu_book_rounded, color: _accent),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (bookTitle != null)
                      Text(
                        bookTitle!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    if (bookAuthor != null && bookAuthor!.isNotEmpty)
                      Text(
                        bookAuthor!,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        if (cover != null && cover.isNotEmpty) const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Text(
            '“${quoteText ?? ''}”',
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.format_quote_rounded, size: 18, color: Colors.grey.shade400),
            const SizedBox(width: 4),
            Text(
              'Alıntı kartı',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionChip({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
