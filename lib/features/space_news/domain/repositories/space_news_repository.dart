import 'package:stardust/features/space_news/domain/entities/space_news_article.dart';

abstract class SpaceNewsRepository {
  /// Fetch articles (cached offline or fresh network updates)
  Future<List<SpaceNewsArticle>> getLatestNews();

  /// Retrieve the user's bookmarked space articles
  Future<List<SpaceNewsArticle>> getBookmarkedNews();

  /// Bookmark/save an article
  Future<void> bookmarkArticle(String articleId);

  /// Unbookmark/remove a saved article
  Future<void> unbookmarkArticle(String articleId);
}
