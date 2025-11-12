import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/location_model.dart';

import '../models/session_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'tracking.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE locations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        accuracy REAL,
        altitude REAL,
        speed REAL,
        speed_accuracy REAL,
        heading REAL,
        time TEXT NOT NULL
      )
    ''');
  }

  // Sessions table operations
  Future<int> insertSession(Session session) async {
    Database db = await database;
    return await db.insert('sessions', session.toMap(true));
  }

  Future<List<Session>> getSessions() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('sessions');
    return maps.map((map) => Session.fromMap(map)).toList();
  }

  Future<int> updateSession(Session session) async {
    Database db = await database;
    return await db.update(
      'sessions',
      session.toMap(false),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }


  // Locations table operations
  Future<int> insertLocation(LocationData location) async {
    Database db = await database;
    return await db.insert('locations', location.toMap());
  }

  Future<List<LocationData>> getLocationsForSession(String sessionId) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'locations',
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
    return maps.map((map) => LocationData.fromMap(map)).toList();
  }

  // Get unsynced sessions and their locations
  Future<List<Session>> getUnsyncedSessions() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'sessions',
      where: 'synced = ?',
      whereArgs: [0],
    );
    return maps.map((map) => Session.fromMap(map)).toList();
  }

  // Mark session as synced
  Future<void> markSessionAsSynced(String sessionId) async {
    Database db = await database;
    await db.update(
      'sessions',
      {'synced': 1},
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
  }
}