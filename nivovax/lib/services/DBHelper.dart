import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:nivovax/services/auth_service.dart';
import 'package:nivovax/services/security_service.dart';

import 'package:nivovax/data/profile_radar_categories.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Map<String, dynamic>? currentUser;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  static String slugHandle(String? name) {
    if (name == null || name.trim().isEmpty) return 'okur';
    var h = name
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (h.isEmpty) h = 'okur';
    return h;
  }

  Future<Database> initDb() async {
    await SecurityService().init();
    String path = join(await getDatabasesPath(), "nivovax.db");

    return await openDatabase(
      path,
      version: 7,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT,
          email TEXT,
          password TEXT,
          handle TEXT,
          avatarUrl TEXT
        )
        ''');

        await db.execute('''
        CREATE TABLE books(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId INTEGER,
          title TEXT,
          author TEXT,
          imageUrl TEXT,
          progress INTEGER,
          notes TEXT,
          colorValue INTEGER,
          category TEXT,
          completedAt INTEGER
        )
        ''');

        await _createSocialTables(db);
        await _createProfileAnalyticsTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          try {
            await db.execute("ALTER TABLE books ADD COLUMN imageUrl TEXT");
          } catch (_) {}
        }
        if (oldVersion < 4) {
          try {
            await db.execute("ALTER TABLE books ADD COLUMN notes TEXT");
          } catch (_) {}
        }
        if (oldVersion < 5) {
          try {
            await db.execute('ALTER TABLE users ADD COLUMN handle TEXT');
          } catch (_) {}
          try {
            await db.execute('ALTER TABLE users ADD COLUMN avatarUrl TEXT');
          } catch (_) {}
          await _createSocialTables(db);
          await _backfillUserHandles(db);
          await _backfillBookUserIds(db);
        }
        if (oldVersion < 6) {
          try {
            await db.execute('ALTER TABLE books ADD COLUMN category TEXT');
          } catch (_) {}
          try {
            await db.execute('ALTER TABLE books ADD COLUMN completedAt INTEGER');
          } catch (_) {}
          await _createProfileAnalyticsTables(db);
          await db.rawUpdate(
            "UPDATE books SET category = 'diger' WHERE category IS NULL OR category = ''",
          );
        }
        if (oldVersion < 7) {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS post_comments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            postId INTEGER NOT NULL,
            userId INTEGER NOT NULL,
            commentText TEXT NOT NULL,
            createdAt INTEGER NOT NULL
          )
          ''');
        }
      },
    );
  }

  static Future<void> _createSocialTables(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS follows(
      followerId INTEGER NOT NULL,
      followingId INTEGER NOT NULL,
      PRIMARY KEY (followerId, followingId)
    )
    ''');
    await db.execute('''
    CREATE TABLE IF NOT EXISTS feed_posts(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER NOT NULL,
      kind INTEGER NOT NULL,
      bookTitle TEXT,
      bookAuthor TEXT,
      progress INTEGER,
      quoteText TEXT,
      bookCoverUrl TEXT,
      createdAt INTEGER NOT NULL,
      likeCount INTEGER NOT NULL DEFAULT 0,
      commentCount INTEGER NOT NULL DEFAULT 0
    )
    ''');
    await db.execute('''
    CREATE TABLE IF NOT EXISTS post_likes(
      postId INTEGER NOT NULL,
      userId INTEGER NOT NULL,
      PRIMARY KEY (postId, userId)
    )
    ''');
    await db.execute('''
    CREATE TABLE IF NOT EXISTS post_comments(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      postId INTEGER NOT NULL,
      userId INTEGER NOT NULL,
      commentText TEXT NOT NULL,
      createdAt INTEGER NOT NULL
    )
    ''');
    await db.execute('''
    CREATE TABLE IF NOT EXISTS wishlist(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER NOT NULL,
      title TEXT NOT NULL,
      author TEXT NOT NULL,
      imageUrl TEXT
    )
    ''');
  }

  static Future<void> _createProfileAnalyticsTables(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS reading_daily(
      userId INTEGER NOT NULL,
      date TEXT NOT NULL,
      pages INTEGER NOT NULL DEFAULT 0,
      minutes INTEGER NOT NULL DEFAULT 0,
      nightPages INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (userId, date)
    )
    ''');
    await db.execute('''
    CREATE TABLE IF NOT EXISTS badge_unlocks(
      userId INTEGER NOT NULL,
      badgeId TEXT NOT NULL,
      unlockedAt INTEGER NOT NULL,
      PRIMARY KEY (userId, badgeId)
    )
    ''');
  }

  static Future<void> _backfillUserHandles(Database db) async {
    final rows = await db.query('users');
    for (final u in rows) {
      final h = u['handle'] as String?;
      if (h != null && h.isNotEmpty) continue;
      final name = u['username'] as String? ?? 'okur';
      var base = slugHandle(name);
      var unique = base;
      var n = 1;
      while (true) {
        final c = await db.rawQuery(
          'SELECT COUNT(*) as n FROM users WHERE handle = ? AND id != ?',
          [unique, u['id']],
        );
        final count = Sqflite.firstIntValue(c) ?? 0;
        if (count == 0) break;
        unique = '${base}_${n++}';
      }
      await db.update(
        'users',
        {'handle': unique},
        where: 'id = ?',
        whereArgs: [u['id']],
      );
    }
  }

  static Future<void> _backfillBookUserIds(Database db) async {
    final firstId = Sqflite.firstIntValue(
      await db.rawQuery('SELECT MIN(id) FROM users'),
    );
    if (firstId == null) return;
    await db.rawUpdate(
      'UPDATE books SET userId = ? WHERE userId IS NULL',
      [firstId],
    );
  }

  int? get _currentUserId => currentUser?['id'] as int?;

  // --- Kullanıcı ---

  Future<int> saveUser(Map<String, dynamic> user) async {
    final db = await database;
    final name = user['username'] as String? ?? '';
    var handle = slugHandle(name);
    var n = 1;
    while (true) {
      final c = await db.rawQuery(
        'SELECT COUNT(*) as n FROM users WHERE handle = ?',
        [handle],
      );
      if ((Sqflite.firstIntValue(c) ?? 0) == 0) break;
      handle = '${slugHandle(name)}_${n++}';
    }
    final withMeta = Map<String, dynamic>.from(user)
      ..['handle'] = handle
      ..['password'] = user['password'] != null ? SecurityService().encryptData(user['password']) : null
      ..putIfAbsent('avatarUrl', () => null);
    return await db.insert('users', withMeta);
  }

  Future<Map<String, dynamic>?> loginCheck(
    String email,
    String password,
  ) async {
    final db = await database;
    final encryptedPassword = SecurityService().encryptData(password);
    List<Map<String, dynamic>> res = await db.query(
      "users",
      where: "email = ? AND password = ?",
      whereArgs: [email, encryptedPassword],
    );

    if (res.isNotEmpty) {
      currentUser = res.first;
      return res.first;
    }
    currentUser = null;
    return null;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    if (currentUser != null) return currentUser;
    final db = await database;
    List<Map<String, dynamic>> results = await db.query('users', limit: 1);
    if (results.isNotEmpty) {
      currentUser = results.first;
      return currentUser;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final r = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty) return null;
    return r.first;
  }

  void logout() {
    currentUser = null;
  }

  Future<bool> updateUserPassword(String emailOrPhone, String newPassword) async {
    final db = await database;
    // Email olarak kontrol ediyoruz. Telefon numarası veritabanında yok ama simülasyon için email sütununda arayacağız.
    final result = await db.query('users', where: 'email = ?', whereArgs: [emailOrPhone]);
    if (result.isNotEmpty) {
      await db.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [result.first['id']],
      );
      return true;
    }
    return false;
  }

  Future<void> updateUserProfile(int id, String name, String handle, String? avatarUrl) async {
    final db = await database;
    Map<String, dynamic> updateData = {
      'username': name,
      'handle': handle,
    };
    if (avatarUrl != null) {
      updateData['avatarUrl'] = avatarUrl;
    }
    await db.update('users', updateData, where: 'id = ?', whereArgs: [id]);
    
    if (currentUser?['id'] == id) {
      currentUser = await getUserById(id);
    }
  }

  // --- Yorumlar ---

  Future<List<Map<String, dynamic>>> getPostComments(int postId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.*, u.username, u.handle, u.avatarUrl
      FROM post_comments c
      JOIN users u ON c.userId = u.id
      WHERE c.postId = ?
      ORDER BY c.createdAt DESC
    ''', [postId]);
    
    return rows.map((r) {
      return {
        ...r,
        'timeLabel': formatFeedTime(r['createdAt'] as int),
      };
    }).toList();
  }

  Future<void> addComment(int postId, String text) async {
    final uid = _currentUserId;
    if (uid == null) return;
    final db = await database;
    
    await db.insert('post_comments', {
      'postId': postId,
      'userId': uid,
      'commentText': text,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
    
    // Yorum sayısını güncelle
    await db.rawUpdate(
      'UPDATE feed_posts SET commentCount = commentCount + 1 WHERE id = ?',
      [postId]
    );
  }

  // --- Topluluk seed (demo yazarlar + örnek gönderiler) ---

  static const int _demoUserStart = 10001;

  Future<void> ensureSocialSeedData() async {
    final db = await database;

    final demoCount = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM users WHERE id >= ?',
            [_demoUserStart],
          ),
        ) ??
        0;

    if (demoCount < 3) {
      final demos = [
        {
          'id': 10001,
          'username': 'Zeynep',
          'email': 'zeynep@demo.nivovax',
          'password': '',
          'handle': 'zeynep_okur',
          'avatarUrl': 'https://i.pravatar.cc/150?img=5',
        },
        {
          'id': 10002,
          'username': 'Can',
          'email': 'can@demo.nivovax',
          'password': '',
          'handle': 'can_kitap',
          'avatarUrl': 'https://i.pravatar.cc/150?img=12',
        },
        {
          'id': 10003,
          'username': 'Elif',
          'email': 'elif@demo.nivovax',
          'password': '',
          'handle': 'elif_sayfa',
          'avatarUrl': 'https://i.pravatar.cc/150?img=8',
        },
      ];
      for (final d in demos) {
        await db.insert(
          'users',
          d,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }

    final postCount =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM feed_posts')) ??
            0;
    if (postCount == 0) {
      final now = DateTime.now().millisecondsSinceEpoch;
      const cover =
          'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=400&auto=format&fit=crop';
      final seeds = [
        {
          'userId': 10001,
          'kind': 0,
          'bookTitle': 'Sessizliğin Şiirleri',
          'bookAuthor': 'Nazım Hikmet',
          'progress': 64,
          'quoteText': null,
          'bookCoverUrl': null,
          'createdAt': now - 7200000,
          'likeCount': 24,
          'commentCount': 3,
        },
        {
          'userId': 10002,
          'kind': 1,
          'bookTitle': '1984',
          'bookAuthor': 'George Orwell',
          'progress': null,
          'quoteText':
              'Büyük Birader seni izliyor — ama sen yine de okumaya devam et.',
          'bookCoverUrl': cover,
          'createdAt': now - 18000000,
          'likeCount': 108,
          'commentCount': 0,
        },
        {
          'userId': 10003,
          'kind': 0,
          'bookTitle': 'Suç ve Ceza',
          'bookAuthor': 'Dostoyevski',
          'progress': 12,
          'quoteText': null,
          'bookCoverUrl': null,
          'createdAt': now - 86400000,
          'likeCount': 7,
          'commentCount': 1,
        },
      ];
      for (final p in seeds) {
        await db.insert('feed_posts', p);
      }
    }
  }

  // --- Akış ---

  static String formatFeedTime(int createdAtMs) {
    final diff = DateTime.now().millisecondsSinceEpoch - createdAtMs;
    final sec = diff ~/ 1000;
    if (sec < 45) return 'şimdi';
    final min = sec ~/ 60;
    if (min < 60) return '$min dk';
    final h = min ~/ 60;
    if (h < 24) return '$h sa';
    final d = h ~/ 24;
    if (d < 7) return '$d gün';
    return '${d ~/ 7} hf';
  }

  Future<List<Map<String, dynamic>>> getFeedPosts() async {
    final db = await database;
    final uid = _currentUserId ?? -1;
    final rows = await db.rawQuery('''
      SELECT 
        p.id as postId,
        p.userId as authorUserId,
        p.kind,
        p.bookTitle,
        p.bookAuthor,
        p.progress,
        p.quoteText,
        p.bookCoverUrl,
        p.createdAt,
        p.likeCount,
        p.commentCount,
        u.username as authorName,
        u.handle as authorHandle,
        u.avatarUrl as authorAvatar,
        (SELECT COUNT(1) FROM post_likes l 
         WHERE l.postId = p.id AND l.userId = ?) as likedByMe
      FROM feed_posts p
      JOIN users u ON u.id = p.userId
      ORDER BY p.createdAt DESC
    ''', [uid]);

    return rows.map((row) {
      final liked = (row['likedByMe'] as int? ?? 0) > 0;
      final handle = row['authorHandle'] as String? ?? 'okur';
      return {
        ...row,
        'likedByMe': liked,
        'displayHandle': handle.startsWith('@') ? handle : '@$handle',
        'timeLabel': formatFeedTime(row['createdAt'] as int),
      };
    }).toList();
  }

  Future<void> togglePostLike(int postId) async {
    final uid = _currentUserId;
    if (uid == null) return;
    final db = await database;
    final ex = await db.query(
      'post_likes',
      where: 'postId = ? AND userId = ?',
      whereArgs: [postId, uid],
    );
    final postRow = await db.query(
      'feed_posts',
      columns: ['likeCount'],
      where: 'id = ?',
      whereArgs: [postId],
    );
    if (postRow.isEmpty) return;
    var lc = postRow.first['likeCount'] as int? ?? 0;

    if (ex.isEmpty) {
      await db.insert('post_likes', {'postId': postId, 'userId': uid});
      lc += 1;
    } else {
      await db.delete(
        'post_likes',
        where: 'postId = ? AND userId = ?',
        whereArgs: [postId, uid],
      );
      lc = (lc - 1).clamp(0, 1 << 30);
    }
    await db.update(
      'feed_posts',
      {'likeCount': lc},
      where: 'id = ?',
      whereArgs: [postId],
    );

    final auth = await db.query(
      'feed_posts',
      columns: ['userId'],
      where: 'id = ?',
      whereArgs: [postId],
    );
    if (auth.isNotEmpty) {
      await _recomputeBadges(db, auth.first['userId'] as int);
    }
  }

  // --- Takip ---

  Future<int> getFollowerCount(int userId) async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM follows WHERE followingId = ?',
            [userId],
          ),
        ) ??
        0;
  }

  Future<int> getFollowingCount(int userId) async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM follows WHERE followerId = ?',
            [userId],
          ),
        ) ??
        0;
  }

  Future<bool> isFollowing(int followingId) async {
    final uid = _currentUserId;
    if (uid == null) return false;
    final db = await database;
    final r = await db.query(
      'follows',
      where: 'followerId = ? AND followingId = ?',
      whereArgs: [uid, followingId],
    );
    return r.isNotEmpty;
  }

  Future<void> followUser(int followingId) async {
    final uid = _currentUserId;
    if (uid == null || uid == followingId) return;
    final db = await database;
    await db.insert(
      'follows',
      {'followerId': uid, 'followingId': followingId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> unfollowUser(int followingId) async {
    final uid = _currentUserId;
    if (uid == null) return;
    final db = await database;
    await db.delete(
      'follows',
      where: 'followerId = ? AND followingId = ?',
      whereArgs: [uid, followingId],
    );
  }

  // --- Kitaplar (oturum kullanıcısına göre) ---

  Future<int> addBook(
    String title,
    String author,
    String imageUrl, {
    String category = 'diger',
  }) async {
    final db = await database;
    return await db.insert('books', {
      'userId': _currentUserId,
      'title': title,
      'author': author,
      'imageUrl': imageUrl,
      'progress': 0,
      'notes': "",
      'colorValue': 0xFF6366F1,
      'category': category,
      'completedAt': null,
    });
  }

  Future<int> deleteBook(int id) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return 0;
    return await db.delete(
      'books',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, uid],
    );
  }

  Future<int> updateProgress(int id, int progress) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return 0;
    final rows = await db.query(
      'books',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, uid],
    );
    if (rows.isEmpty) return 0;
    final oldP = rows.first['progress'] as int? ?? 0;
    final delta = progress - oldP;
    if (delta > 0) {
      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final hour = now.hour;
      final isNightWindow = hour >= 0 && hour < 6;
      final minutesAdd = (delta * 2).clamp(1, 240);
      await _mergeReadingDaily(
        db,
        uid,
        dateStr,
        pages: delta,
        minutes: minutesAdd,
        nightPages: isNightWindow ? delta : 0,
      );
    }
    final Map<String, dynamic> updateMap = {'progress': progress};
    if (progress >= 100 && oldP < 100) {
      updateMap['completedAt'] = DateTime.now().millisecondsSinceEpoch;
    }
    final r = await db.update(
      'books',
      updateMap,
      where: 'id = ? AND userId = ?',
      whereArgs: [id, uid],
    );
    await _recomputeBadges(db, uid);

    // Firestore Rozet Kontrolü (Kitap Kurdu)
    if (progress >= 100 && oldP < 100) {
      final summary = await getLibrarySummary();
      final completedCount = summary['completed'] as int? ?? 0;
      AuthService().checkKitapKurduBadge(completedCount);
    }
    return r;
  }

  static Future<void> _mergeReadingDaily(
    Database db,
    int userId,
    String dateStr, {
    required int pages,
    required int minutes,
    required int nightPages,
  }) async {
    await db.rawInsert('''
      INSERT INTO reading_daily (userId, date, pages, minutes, nightPages)
      VALUES (?, ?, ?, ?, ?)
      ON CONFLICT(userId, date) DO UPDATE SET
        pages = pages + excluded.pages,
        minutes = minutes + excluded.minutes,
        nightPages = nightPages + excluded.nightPages
    ''', [userId, dateStr, pages, minutes, nightPages]);
  }

  static Future<void> _unlockBadge(
    Database db,
    int userId,
    String badgeId,
    int unlockedAt,
  ) async {
    await db.insert(
      'badge_unlocks',
      {'userId': userId, 'badgeId': badgeId, 'unlockedAt': unlockedAt},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  static Future<void> _recomputeBadges(Database db, int userId) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    final nightSum =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT IFNULL(SUM(nightPages), 0) FROM reading_daily WHERE userId = ?',
            [userId],
          ),
        ) ??
        0;
    if (nightSum >= 50) {
      await _unlockBadge(db, userId, 'gece_kusu', now);
    }

    final thirtyDaysAgo = DateTime.now()
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;
    final completedMonth =
        Sqflite.firstIntValue(
          await db.rawQuery(
            '''
            SELECT COUNT(*) FROM books WHERE userId = ? AND progress = 100
            AND IFNULL(completedAt, 0) >= ?
            ''',
            [userId, thirtyDaysAgo],
          ),
        ) ??
        0;
    if (completedMonth >= 4) {
      await _unlockBadge(db, userId, 'kitap_kurdu', now);
    }

    final quoteLikes =
        Sqflite.firstIntValue(
          await db.rawQuery(
            '''
            SELECT COUNT(*) FROM post_likes pl
            INNER JOIN feed_posts fp ON fp.id = pl.postId
            WHERE fp.userId = ? AND fp.kind = 1
            ''',
            [userId],
          ),
        ) ??
        0;
    if (quoteLikes >= 10) {
      await _unlockBadge(db, userId, 'sosyal_okur', now);
    }

    // --- HAFTALIK ROZETLER ---
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch;

    // Haftanın Okuru: Son 7 günde 100+ sayfa okuma
    final last7Days = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: i));
      return "'\${d.year}-\${d.month.toString().padLeft(2, '0')}-\${d.day.toString().padLeft(2, '0')}'";
    });
    final datesStr = last7Days.join(',');
    final weeklyPages = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT IFNULL(SUM(pages), 0) FROM reading_daily WHERE userId = ? AND date IN (\$datesStr)',
            [userId],
          ),
        ) ?? 0;
    if (weeklyPages >= 100) {
      await _unlockBadge(db, userId, 'haftanin_okuru', now);
    }

    // Haftanın Filozofu: Son 7 günde 2+ alıntı paylaşımı
    final weeklyQuotes = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM feed_posts WHERE userId = ? AND kind = 1 AND createdAt >= ?',
            [userId, sevenDaysAgo],
          ),
        ) ?? 0;
    if (weeklyQuotes >= 2) {
      await _unlockBadge(db, userId, 'haftanin_filozofu', now);
    }
  }

  Future<List<String>> getUserBadges(int userId) async {
    final db = await database;
    final rows = await db.query('badge_unlocks', where: 'userId = ?', whereArgs: [userId]);
    return rows.map((r) => r['badgeId'] as String).toList();
  }

  // Get Reading Streak
  Future<int> getReadingStreak(int userId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT date FROM reading_daily WHERE userId = ? ORDER BY date DESC',
      [userId],
    );
    
    if (rows.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    for (int i = 0; i < rows.length; i++) {
      final dateStr = rows[i]['date'] as String;
      final parsedDate = DateTime.parse(dateStr);
      final normalizedParsedDate = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
      
      final diff = checkDate.difference(normalizedParsedDate).inDays;
      
      if (i == 0) {
        if (diff > 1) break; // Missed yesterday, streak is 0
        if (diff == 1) {
            streak++;
            checkDate = normalizedParsedDate;
        } else if (diff == 0) {
            streak++;
            checkDate = normalizedParsedDate;
        }
      } else {
        if (diff == 1) {
            streak++;
            checkDate = normalizedParsedDate;
        } else {
            break;
        }
      }
    }
    return streak;
  }

  // Get Last 7 Days Reading Stats
  Future<List<Map<String, dynamic>>> getLast7DaysReadingStats(int userId) async {
    final db = await database;
    List<Map<String, dynamic>> stats = [];
    
    for (int i = 6; i >= 0; i--) {
      final d = DateTime.now().subtract(Duration(days: i));
      final dateStr = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      
      final pages = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT SUM(pages) FROM reading_daily WHERE userId = ? AND date = ?',
          [userId, dateStr],
        )
      ) ?? 0;
      
      stats.add({
        'day': '${d.day}/${d.month}',
        'pages': pages,
      });
    }
    return stats;
  }

  // Get User's Favorite Categories based on their library
  Future<List<String>> getUserFavoriteCategories() async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return [];
    
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT category, COUNT(*) as count FROM books WHERE userId = ? GROUP BY category ORDER BY count DESC LIMIT 3',
      [uid]
    );
    
    return maps.map((m) => m['category'] as String).toList();
  }

  Future<int> updateBookNotes(int id, String notes) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return 0;
    return await db.update(
      'books',
      {'notes': notes},
      where: 'id = ? AND userId = ?',
      whereArgs: [id, uid],
    );
  }

  Future<List<Map<String, dynamic>>> getBooks({
    String query = "",
    int? isCompleted,
  }) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return [];

    String whereString = "userId = ?";
    List<dynamic> whereArgs = [uid];

    if (query.isNotEmpty) {
      whereString += " AND (title LIKE ? OR author LIKE ?)";
      whereArgs.addAll(['%$query%', '%$query%']);
    }

    if (isCompleted != null) {
      if (isCompleted == 1) {
        whereString += " AND progress = ?";
        whereArgs.add(100);
      } else {
        whereString += " AND progress < ?";
        whereArgs.add(100);
      }
    }

    return await db.query(
      'books',
      where: whereString,
      whereArgs: whereArgs,
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getBooksByStatus(int status) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return [];

    if (status == 1) {
      return await db.query(
        'books',
        where: 'userId = ? AND progress = ?',
        whereArgs: [uid, 100],
        orderBy: 'id DESC',
      );
    }
    return await db.query(
      'books',
      where: 'userId = ? AND progress < ?',
      whereArgs: [uid, 100],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getBooksForUser(int userId) async {
    final db = await database;
    return await db.query(
      'books',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
      limit: 50,
    );
  }

  Future<int> countBooksForUser(int userId) async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM books WHERE userId = ?',
            [userId],
          ),
        ) ??
        0;
  }

  Future<Map<String, dynamic>> getLibrarySummary() async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) {
      return {'total': 0, 'completed': 0, 'average': 0};
    }

    var totalCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM books WHERE userId = ?',
        [uid],
      ),
    );
    var completedCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM books WHERE userId = ? AND progress = 100',
        [uid],
      ),
    );
    var avgProgress = await db.rawQuery(
      'SELECT AVG(progress) as average FROM books WHERE userId = ?',
      [uid],
    );

    double average = (avgProgress.first['average'] as num?)?.toDouble() ?? 0.0;

    return {
      'total': totalCount ?? 0,
      'completed': completedCount ?? 0,
      'average': average.round(),
    };
  }

  // --- İstek listesi ---

  Future<List<Map<String, dynamic>>> getWishlist() async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return [];
    return await db.query(
      'wishlist',
      where: 'userId = ?',
      whereArgs: [uid],
      orderBy: 'id DESC',
    );
  }

  Future<int> addWishlistItem({
    required String title,
    required String author,
    String imageUrl = '',
  }) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return 0;
    return await db.insert('wishlist', {
      'userId': uid,
      'title': title,
      'author': author,
      'imageUrl': imageUrl,
    });
  }

  Future<int> removeWishlistItem(int id) async {
    final db = await database;
    final uid = _currentUserId;
    if (uid == null) return 0;
    return await db.delete(
      'wishlist',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, uid],
    );
  }

  // --- Profil analitikleri ---

  Future<int> countCurrentlyReadingBooks() async {
    final uid = _currentUserId;
    if (uid == null) return 0;
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            '''
            SELECT COUNT(*) FROM books WHERE userId = ? AND progress > 0 AND progress < 100
            ''',
            [uid],
          ),
        ) ??
        0;
  }

  Future<int> countQuoteLinesInNotes() async {
    final uid = _currentUserId;
    if (uid == null) return 0;
    final db = await database;
    final rows = await db.query(
      'books',
      columns: ['notes'],
      where: 'userId = ?',
      whereArgs: [uid],
    );
    var n = 0;
    for (final r in rows) {
      final text = r['notes'] as String? ?? '';
      for (final line in text.split(RegExp(r'[\n\r]+'))) {
        if (line.trim().length >= 12) n++;
      }
    }
    return n;
  }

  Future<int> sumReadingMinutes() async {
    final uid = _currentUserId;
    if (uid == null) return 0;
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT IFNULL(SUM(minutes), 0) FROM reading_daily WHERE userId = ?',
            [uid],
          ),
        ) ??
        0;
  }

  static int pagesToHeatLevel(int pages) {
    if (pages <= 0) return 0;
    if (pages <= 4) return 1;
    if (pages <= 14) return 2;
    if (pages <= 29) return 3;
    return 4;
  }

  Future<List<int>> getHeatMapLevelsLastYear(int userId) async {
    final db = await database;
    final rows = await db.query(
      'reading_daily',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    final map = <String, int>{};
    for (final r in rows) {
      map[r['date'] as String] = r['pages'] as int? ?? 0;
    }
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 364));
    final out = <int>[];
    for (var i = 0; i < 365; i++) {
      final d = start.add(Duration(days: i));
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      out.add(pagesToHeatLevel(map[key] ?? 0));
    }
    return out;
  }

  Future<List<double>> getRadarValuesNormalized(int userId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT category, COUNT(*) as c FROM books WHERE userId = ? GROUP BY category',
      [userId],
    );
    final counts = <String, int>{};
    for (final r in rows) {
      final k = (r['category'] as String?)?.trim();
      final key = (k == null || k.isEmpty) ? 'diger' : k;
      counts[key] = (counts[key] ?? 0) + (r['c'] as int? ?? 0);
    }
    const main5 = ['roman', 'bilim_kurgu', 'tarih', 'yazilim', 'siir'];
    var other = 0;
    counts.forEach((k, v) {
      if (!main5.contains(k)) other += v;
    });
    final raw = <double>[
      (counts['roman'] ?? 0).toDouble(),
      (counts['bilim_kurgu'] ?? 0).toDouble(),
      (counts['tarih'] ?? 0).toDouble(),
      (counts['yazilim'] ?? 0).toDouble(),
      (counts['siir'] ?? 0).toDouble(),
      other.toDouble(),
    ];
    final maxV = raw.fold<double>(0, (a, b) => a > b ? a : b);
    if (maxV <= 0) {
      return List<double>.filled(profileRadarAxes.length, 0);
    }
    return raw
        .map((e) => (e / maxV * 10).clamp(0, 10).toDouble())
        .toList();
  }

  Future<List<Map<String, dynamic>>> getBadgeDisplayList(int userId) async {
    final db = await database;
    final unlockedRows = await db.query(
      'badge_unlocks',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    final unlocked = {
      for (final r in unlockedRows) r['badgeId'] as String,
    };

    return [
      {
        'id': 'gece_kusu',
        'title': 'Gece Kuşu',
        'description':
            'Gece yarısı sonrası (00:00–06:00) kayıtlı toplam 50+ sayfa ilerlemesi.',
        'unlocked': unlocked.contains('gece_kusu'),
      },
      {
        'id': 'kitap_kurdu',
        'title': 'Kitap Kurdu',
        'description': 'Son 30 günde 4 kitabı tamamladın.',
        'unlocked': unlocked.contains('kitap_kurdu'),
      },
      {
        'id': 'sosyal_okur',
        'title': 'Sosyal Okur',
        'description': 'Alıntı gönderilerine toplam 10+ beğeni geldi.',
        'unlocked': unlocked.contains('sosyal_okur'),
      },
    ];
  }

  Future<Map<String, dynamic>> getProfileInsightsBundle() async {
    final uid = _currentUserId;
    if (uid == null) return {};
    final db = await database;
    await _recomputeBadges(db, uid);
    final summary = await getLibrarySummary();
    final followers = await getFollowerCount(uid);
    final following = await getFollowingCount(uid);
    final readingNow = await countCurrentlyReadingBooks();
    final quoteLines = await countQuoteLinesInNotes();
    final readingMinutes = await sumReadingMinutes();
    final heatLevels = await getHeatMapLevelsLastYear(uid);
    final radarValues = await getRadarValuesNormalized(uid);
    final badges = await getBadgeDisplayList(uid);
    return {
      'summary': summary,
      'followers': followers,
      'following': following,
      'readingNow': readingNow,
      'quoteLines': quoteLines,
      'readingMinutes': readingMinutes,
      'heatLevels': heatLevels,
      'radarValues': radarValues,
      'badges': badges,
    };
  }

  Future<List<Map<String, dynamic>>> getFollowersList(int userId) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT u.* FROM users u
      INNER JOIN follows f ON f.followerId = u.id
      WHERE f.followingId = ?
      ORDER BY u.username COLLATE NOCASE
      ''',
      [userId],
    );
  }

  Future<List<Map<String, dynamic>>> getFollowingUsersList(int userId) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT u.* FROM users u
      INNER JOIN follows f ON f.followingId = u.id
      WHERE f.followerId = ?
      ORDER BY u.username COLLATE NOCASE
      ''',
      [userId],
    );
  }
}
