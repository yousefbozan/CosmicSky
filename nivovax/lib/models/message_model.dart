import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String senderId;
  final String receiverId;
  final String text;
  final Timestamp timestamp;

  MessageModel({
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': timestamp,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    // Timestampleri farklı formatlarda alabiliriz; güvenli dönüşüm yap
    Object? rawTs = map['timestamp'] ?? map['time'];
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

    return MessageModel(
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? map['message'] ?? '',
      timestamp: ts,
    );
  }
}
