import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _newChatController = TextEditingController();

  Future<void> _openNewChatDialog() async {
    final authService = AuthService();
    final currentUserId = authService.currentUid;
    if (currentUserId == null) return;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Yeni sohbet başlat'),
          content: TextField(
            controller: _newChatController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Kullanıcı e-posta adresi',
              hintText: 'ornek@ornek.com',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = _newChatController.text.trim();
                if (email.isEmpty) return;

                final query = await FirebaseFirestore.instance
                    .collection('users')
                    .where('email', isEqualTo: email)
                    .limit(1)
                    .get();

                Navigator.pop(context);
                _newChatController.clear();

                if (query.docs.isEmpty) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kullanıcı bulunamadı.')),
                    );
                  }
                  return;
                }

                final userDoc = query.docs.first;
                final otherUserId = userDoc.id;
                final otherName = userDoc.data()['username'] ?? 'Okur';

                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        receiverId: otherUserId,
                        receiverName: otherName,
                      ),
                    ),
                  );
                }
              },
              child: const Text('Başlat'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _newChatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final currentUserId = authService.currentUid;

    if (currentUserId == null) {
      return const Scaffold(body: Center(child: Text('Lütfen giriş yapın.')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text(
          'Mesajlar',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sohbet_odaları')
            .where('katılımcılar', arrayContains: currentUserId)
            .orderBy('sonMesajZamanı', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final error = snapshot.error.toString();
            print(snapshot.error);

            // Index URL'sini çıkar
            String? indexUrl;
            final urlRegex = RegExp(
              r'https://console\.firebase\.google\.com/[^\s]+',
            );
            final match = urlRegex.firstMatch(error);
            if (match != null) {
              indexUrl = match.group(0);
              print('🔗 FIRESTORE INDEX LINK: $indexUrl');
            }

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Hata oluştu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        error,
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (indexUrl != null) ...[
                      const SizedBox(height: 12),
                      const Text(
                        '🔗 Index oluşturmak için linke tıklayın:',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        indexUrl,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Henüz mesaj yok. Bir kullanıcıyla sohbet başlatabilirsiniz.',
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final participants = List<String>.from(
                data['katılımcılar'] ?? [],
              );
              final otherUserId = participants.firstWhere(
                (id) => id != currentUserId,
              );
              final lastMessage = data['sonMesaj'] ?? '';
              final lastMessageTime = data['sonMesajZamanı'] as Timestamp?;
              final timeStr = lastMessageTime != null
                  ? DateFormat('HH:mm').format(lastMessageTime.toDate())
                  : '';

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(otherUserId)
                    .get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) return const SizedBox.shrink();
                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>?;
                  final name = userData?['username'] ?? 'Okur';
                  final avatarUrl = userData?['avatarUrl'];

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFF6366F1).withAlpha(25),
                      backgroundImage: avatarUrl != null
                          ? NetworkImage(avatarUrl)
                          : null,
                      child: avatarUrl == null
                          ? Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF6366F1),
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: Text(
                      timeStr,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            receiverId: otherUserId,
                            receiverName: name,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'chat_fab',
        onPressed: _openNewChatDialog,
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.add_comment_rounded),
      ),
    );
  }
}
