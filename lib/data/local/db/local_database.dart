import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart';

/// Local SQLite database for storing translation history offline.
class LocalDatabase {
  static Database? _database;
  static const String _dbName = 'linguabridge.db';
  static const String _tableName = 'translations';

  // In-memory mock for Web support
  static final List<Map<String, dynamic>> _webHistory = [];

  /// Get or create the database singleton.
  static Future<dynamic> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database?> _initDatabase() async {
    if (kIsWeb) return null;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    debugPrint('[LocalDB] Opening database at: $path');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            history_id TEXT UNIQUE NOT NULL,
            title TEXT,
            source_language TEXT NOT NULL,
            original_text TEXT NOT NULL,
            translated_text TEXT NOT NULL,
            translated_text_mr TEXT DEFAULT '',
            confidence REAL DEFAULT 0.0,
            processing_time_ms INTEGER DEFAULT 0,
            file_type TEXT DEFAULT 'image',
            is_starred INTEGER DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
        debugPrint('[LocalDB] Tables created successfully');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE $_tableName ADD COLUMN translated_text_mr TEXT DEFAULT ''");
          debugPrint('[LocalDB] Migrated DB to v2: added translated_text_mr column');
        }
      },
    );
  }

  /// Save a translation to history.
  static Future<Map<String, dynamic>> saveTranslation({
    required String historyId,
    required String sourceLanguage,
    required String originalText,
    required String translatedText,
    String translatedTextMr = '',
    double confidence = 0.0,
    int processingTimeMs = 0,
    String fileType = 'image',
    String? title,
  }) async {
    final now = DateTime.now().toIso8601String();
    final autoTitle = title ??
        (originalText.length > 30
            ? '${originalText.substring(0, 30)}...'
            : originalText);

    final record = {
      'history_id': historyId,
      'title': autoTitle,
      'source_language': sourceLanguage,
      'original_text': originalText,
      'translated_text': translatedText,
      'translated_text_mr': translatedTextMr,
      'confidence': confidence,
      'processing_time_ms': processingTimeMs,
      'file_type': fileType,
      'is_starred': 0,
      'created_at': now,
    };

    if (kIsWeb) {
      _webHistory.insert(0, record);
      debugPrint('[LocalDB] Saved translation (Web Mock): $historyId');
      return record;
    }

    final databaseInstance = await database;
    if (databaseInstance is Database) {
      await databaseInstance.insert(
        _tableName,
        record,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    debugPrint('[LocalDB] Saved translation: $historyId');
    return record;
  }

  /// Fetch translation history with pagination.
  static Future<Map<String, dynamic>> fetchHistory({
    int page = 1,
    int limit = 20,
    String? language,
    bool? starred,
  }) async {
    if (kIsWeb) {
      final items = _webHistory; // Simplified mock pagination
      return {
        'items': items.map((item) {
          final translated = item['translated_text']?.toString() ?? '';
          return {
            ...item,
            'preview_text': translated.length > 80
                ? '${translated.substring(0, 80)}...'
                : translated,
          };
        }).toList(),
        'total': items.length,
        'page': 1,
        'limit': limit,
      };
    }

    final db = await database as Database;
    final whereClause = <String>[];
    final whereArgs = <dynamic>[];

    if (language != null) {
      whereClause.add('source_language = ?');
      whereArgs.add(language);
    }
    if (starred != null) {
      whereClause.add('is_starred = ?');
      whereArgs.add(starred ? 1 : 0);
    }

    final where = whereClause.isNotEmpty ? whereClause.join(' AND ') : null;
    final offset = (page - 1) * limit;

    final countResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_tableName ${where != null ? "WHERE $where" : ""}',
      whereArgs.isNotEmpty ? whereArgs : null,
    );
    final total = Sqflite.firstIntValue(countResult) ?? 0;

    final items = await db.query(
      _tableName,
      where: where,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );

    // Add preview_text for display
    final itemsWithPreview = items.map((item) {
      final translated = item['translated_text']?.toString() ?? '';
      return {
        ...item,
        'preview_text': translated.length > 80
            ? '${translated.substring(0, 80)}...'
            : translated,
      };
    }).toList();

    return {
      'items': itemsWithPreview,
      'total': total,
      'page': page,
      'limit': limit,
    };
  }

  /// Fetch a specific translation by history ID.
  static Future<Map<String, dynamic>?> fetchHistoryDetail(
      String historyId) async {
    if (kIsWeb) {
      final match = _webHistory.cast<Map<String, dynamic>?>().firstWhere(
            (element) => element?['history_id'] == historyId,
            orElse: () => null,
          );
      if (match == null) return null;
      
      return {
        'title': match['title'],
        'source_language': match['source_language'],
        'pages': [
          {
            'original_text': match['original_text'],
            'translated_text': match['translated_text'],
            'translated_text_mr': match['translated_text_mr'] ?? '',
          }
        ],
        'total_pages': 1,
        'total_processing_time_ms': match['processing_time_ms'],
        'history_id': match['history_id'],
        'created_at': match['created_at'],
      };
    }

    final db = await database as Database;
    final results = await db.query(
      _tableName,
      where: 'history_id = ?',
      whereArgs: [historyId],
    );

    if (results.isEmpty) return null;

    final item = results.first;
    // Format as pages array for compatibility with result screen
    return {
      'title': item['title'],
      'source_language': item['source_language'],
      'pages': [
        {
          'original_text': item['original_text'],
          'translated_text': item['translated_text'],
          'translated_text_mr': item['translated_text_mr'] ?? '',
        }
      ],
      'total_pages': 1,
      'total_processing_time_ms': item['processing_time_ms'],
      'history_id': item['history_id'],
      'created_at': item['created_at'],
    };
  }

  /// Delete a translation from history.
  static Future<void> deleteHistory(String historyId) async {
    if (kIsWeb) {
      _webHistory.removeWhere((element) => element['history_id'] == historyId);
      return;
    }
    final db = await database as Database;
    await db.delete(
      _tableName,
      where: 'history_id = ?',
      whereArgs: [historyId],
    );
    debugPrint('[LocalDB] Deleted translation: $historyId');
  }

  /// Close the database.
  static Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
