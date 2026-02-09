class CommentModel {
  final String userName;
  final String userAvatar;
  final String date;
  final String comment;
  int likes;

  CommentModel({
    required this.userName,
    required this.userAvatar,
    required this.date,
    required this.comment,
    this.likes = 0,
  });
}
