import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mesaj gönder
  Future<void> sendMessage(String receiverId, String message) async {
    final String? currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) {
      debugPrint('sendMessage: kullanıcı oturumu yok');
      return;
    }

    // Sohbet ID'sini oluştur
    final chatRoomId = getChatId(currentUserId, receiverId);

    final docRef = _db
        .collection('sohbet_odaları')
        .doc(chatRoomId)
        .collection('messages')
        .doc(); // auto id

    final payload = {
      'senderId': currentUserId,
      'receiverId': receiverId,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    };

    // Ekle ve sohbet metadata'sını güncelle
    await docRef.set(payload);
    await _db.collection('sohbet_odaları').doc(chatRoomId).set({
      'katılımcılar': [currentUserId, receiverId]..sort(),
      'sonMesaj': message,
      'sonMesajZamanı': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Ensure the chat room document exists (creates participants + lastMessageTime)
  Future<void> ensureChatRoom(String userId, String otherUserId) async {
    try {
      List<String> ids = [userId, otherUserId];
      ids.sort();
      String chatRoomId = ids.join("_");

      await _db.collection('sohbet_odaları').doc(chatRoomId).set({
        'katılımcılar': ids,
        'sonMesajZamanı': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('ensureChatRoom failed: $e');
    }
  }

  // Mesajları getir (Stream)
  /// İki kullanıcı için alfabetik sıralı benzersiz chatId döndürür
  String getChatId(String userA, String userB) {
    final ids = [userA, userB]..sort();
    return ids.join('_');
  }

  /// Belirli bir sohbetin mesajlarını gerçek zamanlı olarak dinleyen Stream
  Stream<List<ChatMessage>> getMessages(String userId, String otherUserId) {
    try {
      final chatRoomId = getChatId(userId, otherUserId);
      return _db
          .collection('sohbet_odaları')
          .doc(chatRoomId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .handleError((e) {
            debugPrint('Chat stream error for $chatRoomId: $e');
          })
          .map((snap) {
            return snap.docs.map((d) => ChatMessage.fromDocument(d)).toList();
          });
    } catch (e) {
      debugPrint('Failed to create chat stream: $e');
      return const Stream.empty();
    }
  }
}
