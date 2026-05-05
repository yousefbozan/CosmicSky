import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String message;
  final Timestamp timestamp;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  factory ChatMessage.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final rawTs = data['timestamp'];
    Timestamp ts;
    if (rawTs is Timestamp) {
      ts = rawTs;
    } else if (rawTs is int) {
      ts = Timestamp.fromMillisecondsSinceEpoch(rawTs);
    } else if (rawTs is double) {
      ts = Timestamp.fromMillisecondsSinceEpoch(rawTs.toInt());
    } else {
      ts = Timestamp.now();
    }

    return ChatMessage(
      id: doc.id,
      senderId: data['senderId']?.toString() ?? '',
      receiverId: data['receiverId']?.toString() ?? '',
      message: data['message']?.toString() ?? data['text']?.toString() ?? '',
      timestamp: ts,
      isRead: (data['isRead'] is bool) ? data['isRead'] as bool : false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }
}
