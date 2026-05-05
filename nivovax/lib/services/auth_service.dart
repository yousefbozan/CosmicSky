import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? get currentUid => _auth.currentUser?.uid;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  String get getDisplayName => _auth.currentUser?.isAnonymous == true
      ? 'Misafir Kullanıcı'
      : (_auth.currentUser?.displayName ??
            _auth.currentUser?.email?.split('@').first ??
            'Misafir');
  bool get isGuest => _auth.currentUser?.isAnonymous ?? true;

  // Misafir Girişi (Anonim)
  Future<User?> loginAnonymously() async {
    try {
      final cred = await _auth.signInAnonymously();
      debugPrint("Misafir girişi başarılı: ${cred.user?.uid}");
      return cred.user;
    } on FirebaseAuthException catch (e) {
      debugPrint("Firebase Auth Hatası (Misafir): ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      debugPrint("Beklenmedik Misafir Girişi Hatası: $e");
      rethrow;
    }
  }

  // Giriş Yap
  Future<User?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user;
  }

  // Kayıt Ol
  Future<User?> register(String email, String password, String username) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user != null) {
      await cred.user!.updateDisplayName(username);
      // Firestore dökümanı oluştur
      await _db.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'email': email,
        'username': username,
        'handle': username.toLowerCase().replaceAll(' ', '_'),
        'location': 'Batman',
        'avatarUrl': null,
        'bio': '',
        'stats': {
          'totalBooks': 0,
          'completedBooks': 0,
          'followers': 0,
          'following': 0,
        },
        'badges': [
          {
            'id': 'ilk_adim',
            'title': 'İlk Adım',
            'unlocked': true,
            'date': Timestamp.now(),
          },
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return cred.user;
  }

  // Çıkış Yap
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Kullanıcı Verisini Getir
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  // Kullanıcı Verisi Akışı (Stream)
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  // Kullanıcı dökümanı var mı kontrol et (Yoksa oluştur)
  Future<void> ensureUserDocument() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      await _db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'username': getDisplayName,
        'handle': getDisplayName.toLowerCase().replaceAll(' ', '_'),
        'location': 'Batman', // Varsayılan konum
        'avatarUrl': null,
        'bio': '',
        'stats': {
          'totalBooks': 0,
          'completedBooks': 0,
          'followers': 0,
          'following': 0,
        },
        'badges': [
          {
            'id': 'ilk_adim',
            'title': 'İlk Adım',
            'unlocked': true,
            'date': Timestamp.now(),
          },
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Kullanıcı profilini güncelle (Firestore)
  Future<void> updateUserProfile(
    String name,
    String handle, {
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await user.updateDisplayName(name);

    final updateData = {
      'username': name,
      'handle': handle.startsWith('@') ? handle.substring(1) : handle,
    };

    if (photoUrl != null) {
      updateData['avatarUrl'] = photoUrl;
    }

    await _db.collection('users').doc(user.uid).update(updateData);
  }

  // Kitap Kurdu Rozeti Kontrolü (10 Kitap Biten)
  Future<void> checkKitapKurduBadge(int completedCount) async {
    final user = _auth.currentUser;
    if (user == null || completedCount < 10) return;

    final userDoc = _db.collection('users').doc(user.uid);
    final snapshot = await userDoc.get();

    if (snapshot.exists) {
      final data = snapshot.data();
      List badges = [];
      if (data != null && data.containsKey('badges')) {
        try {
          badges = List.from(data['badges'] ?? []);
        } catch (e) {
          debugPrint("Badges alanı okuma hatası: $e");
        }
      }
      if (!badges.any((b) => b['id'] == 'kitap_kurdu')) {
        badges.add({
          'id': 'kitap_kurdu',
          'title': 'Kitap Kurdu',
          'unlocked': true,
          'date': Timestamp.now(),
        });
        await userDoc.update({'badges': badges});
      }
    }
  }

  // Konumu güncelle
  Future<void> updateLocation(String location) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).update({'location': location});
  }

  // --- TAKİP SİSTEMİ ---

  // Takip Et
  Future<void> followUser(String targetUid) async {
    final me = currentUid;
    if (me == null || me == targetUid) return;

    final batch = _db.batch();

    // Benim following listem
    batch.set(
      _db.collection('users').doc(me).collection('following').doc(targetUid),
      {'uid': targetUid, 'followedAt': FieldValue.serverTimestamp()},
    );

    // Onun followers listesi
    batch.set(
      _db.collection('users').doc(targetUid).collection('followers').doc(me),
      {'uid': me, 'followedAt': FieldValue.serverTimestamp()},
    );

    // Sayıları güncelle (Atomic)
    batch.update(_db.collection('users').doc(me), {
      'stats.following': FieldValue.increment(1),
    });
    batch.update(_db.collection('users').doc(targetUid), {
      'stats.followers': FieldValue.increment(1),
    });

    await batch.commit();
  }

  // Takibi Bırak
  Future<void> unfollowUser(String targetUid) async {
    final me = currentUid;
    if (me == null) return;

    final batch = _db.batch();

    batch.delete(
      _db.collection('users').doc(me).collection('following').doc(targetUid),
    );
    batch.delete(
      _db.collection('users').doc(targetUid).collection('followers').doc(me),
    );

    batch.update(_db.collection('users').doc(me), {
      'stats.following': FieldValue.increment(-1),
    });
    batch.update(_db.collection('users').doc(targetUid), {
      'stats.followers': FieldValue.increment(-1),
    });

    await batch.commit();
  }

  // Takip Durumu Akışı
  Stream<bool> isFollowingStream(String targetUid) {
    final me = currentUid;
    if (me == null) return Stream.value(false);
    return _db
        .collection('users')
        .doc(me)
        .collection('following')
        .doc(targetUid)
        .snapshots()
        .map((snap) => snap.exists);
  }

  // Takipçi Listesi Akışı
  Stream<QuerySnapshot> getFollowersStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('followers')
        .orderBy('followedAt', descending: true)
        .snapshots();
  }

  // Takip Edilenler Listesi Akışı
  Stream<QuerySnapshot> getFollowingStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('following')
        .orderBy('followedAt', descending: true)
        .snapshots();
  }
}
