import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'tripquest.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createTables,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        point INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE wisata (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        location TEXT NOT NULL,
        description TEXT NOT NULL,
        point INTEGER DEFAULT 10,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        wisata_id INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE feedback (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE score (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        score INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await _insertInitialWisata(db);
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS favorites (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          wisata_id INTEGER NOT NULL
        )
      ''');

      try {
        await db.execute('ALTER TABLE users ADD COLUMN point INTEGER DEFAULT 0');
      } catch (_) {}

      // ✅ TAMBAHAN LBS (WAJIB)
      try {
        await db.execute(
            'ALTER TABLE wisata ADD COLUMN latitude REAL DEFAULT -7.7956');
      } catch (_) {}

      try {
        await db.execute(
            'ALTER TABLE wisata ADD COLUMN longitude REAL DEFAULT 110.3695');
      } catch (_) {}

      await _insertInitialWisata(db);
    }
  }

  Future<void> _insertInitialWisata(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM wisata'),
    );

    if (count != null && count > 0) return;

    final data = [
      {
        'name': 'Pantai Parangtritis',
        'category': 'Alam',
        'location': 'Bantul, Yogyakarta',
        'description':
            'Pantai Parangtritis adalah tempat wisata alam yang terkenal dengan pemandangan laut, pasir hitam, dan suasana sunset yang indah.',
        'point': 10,
        'latitude': -8.0255,
        'longitude': 110.3297,
      },
      {
        'name': 'Candi Prambanan',
        'category': 'Sejarah',
        'location': 'Sleman, Yogyakarta',
        'description':
            'Candi Prambanan adalah wisata sejarah dan budaya yang memiliki arsitektur candi Hindu terbesar di Indonesia.',
        'point': 15,
        'latitude': -7.7520,
        'longitude': 110.4915,
      },
      {
        'name': 'Malioboro',
        'category': 'Kota',
        'location': 'Kota Yogyakarta',
        'description':
            'Malioboro adalah kawasan wisata kota yang cocok untuk belanja, kuliner, dan menikmati suasana Yogyakarta.',
        'point': 10,
        'latitude': -7.7928,
        'longitude': 110.3658,
      },
      {
        'name': 'Taman Sari',
        'category': 'Sejarah',
        'location': 'Kota Yogyakarta',
        'description':
            'Taman Sari adalah situs bekas taman kerajaan yang memiliki nilai sejarah, arsitektur unik, dan spot foto menarik.',
        'point': 15,
        'latitude': -7.8101,
        'longitude': 110.3592,
      },
      {
        'name': 'Hutan Pinus Mangunan',
        'category': 'Alam',
        'location': 'Bantul, Yogyakarta',
        'description':
            'Hutan Pinus Mangunan adalah tempat wisata alam dengan suasana sejuk, pepohonan pinus, dan area foto yang menarik.',
        'point': 10,
        'latitude': -7.9266,
        'longitude': 110.4303,
      },
    ];

    for (final item in data) {
      await db.insert('wisata', item);
    }
  }
}