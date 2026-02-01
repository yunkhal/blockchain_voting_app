import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  // Getter to access the database
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  // Initialize the database
  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'voting.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Create Voters table
        await db.execute('''
          CREATE TABLE voters(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            voterHash TEXT UNIQUE,
            voterId TEXT UNIQUE,
            pinHash TEXT,
            hasVoted INTEGER DEFAULT 0
          )
        ''');

        // Create Blockchain table
        await db.execute('''
          CREATE TABLE blockchain(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            blockIndex INTEGER,
            timestamp TEXT,
            voterHash TEXT,
            candidate TEXT,
            previousHash TEXT,
            currentHash TEXT
          )
        ''');
      },
    );
  }

  // Optional: helper method to clear DB for testing
  static Future<void> clearDB() async {
    final db = await database;
    await db.delete('voters');
    await db.delete('blockchain');
  }
}
