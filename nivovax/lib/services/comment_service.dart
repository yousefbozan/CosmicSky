import '../models/comment_model.dart';

class CommentService {
  static List<CommentModel> comments = [
    CommentModel(
      userName: 'Ahmet Demir',
      userAvatar: 'https://i.pravatar.cc/150?img=3',
      date: '2025-01-19',
      comment:
          'Bilim kurgu severler için mükemmel bir başlangıç. Evrenin büyüklüğünü hissettiriyor.',
      likes: 32,
    ),
  ];

  static List<CommentModel> getComments() {
    return comments;
  }

  static void addComment(CommentModel comment) {
    comments.insert(0, comment);
  }

  static void likeComment(int index) {
    comments[index].likes++;
  }
}
