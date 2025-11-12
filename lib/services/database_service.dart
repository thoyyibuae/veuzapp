import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/session_model.dart';
import '../models/location_model.dart';
import '../models/tracking_session_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), 'location_tracker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT UNIQUE NOT NULL,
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
        timestamp TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (session_id) REFERENCES sessions (session_id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_locations_session_id ON locations(session_id)
    ''');
  }

  // Session operations
  Future<int> insertSession(TrackingSession session) async {
    final db = await database;
    return await db.insert('sessions', session.toMap());
  }

  Future<List<TrackingSession>> getSessions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('sessions');
    return List.generate(maps.length, (i) => TrackingSession.fromMap(maps[i]));
  }

  Future<int> updateSession(TrackingSession session) async {

    print("The line 76 :${session.endTime}");
    final db = await database;
    return await db.update(
      'sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  // Location operations
  Future<int> insertLocation(LocationData location) async {
    final db = await database;
    return await db.insert('locations', location.toMap());
  }

  Future<List<LocationData>> getLocationsForSession(String sessionId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'locations',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp ASC',
    );
    return List.generate(maps.length, (i) => LocationData.fromMap(maps[i]));
  }

  Future<List<LocationData>> getUnsyncedLocations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'locations',
      where: 'synced = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => LocationData.fromMap(maps[i]));
  }

  Future<List<TrackingSession>> getUnsyncedSessions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sessions',
      where: 'synced = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => TrackingSession.fromMap(maps[i]));
  }

  Future<void> markLocationAsSynced(int locationId) async {
    final db = await database;
    await db.update(
      'locations',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [locationId],
    );
  }

  Future<void> markSessionAsSynced(int sessionId) async {
    final db = await database;
    await db.update(
      'sessions',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }
}