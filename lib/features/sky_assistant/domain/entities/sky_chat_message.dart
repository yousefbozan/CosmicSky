class SkyChatMessage {
  final String id;
  final String text;
  final bool fromUser;
  final DateTime createdAt;

  const SkyChatMessage({
    this.id = '',
    required this.text,
    required this.fromUser,
    required this.createdAt,
  });

  String get role => fromUser ? 'user' : 'assistant';
}
